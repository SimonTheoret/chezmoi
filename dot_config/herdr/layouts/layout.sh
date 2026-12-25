#!/bin/sh
# Herdr ports of ~/.config/zellij/layouts/{ed,v}.kdl.
#   layout.sh apply <ed|v>  fill an empty workspace and launch the programs missing from a filled one:
#                           the new one in a hook, all of them at startup, else the current one
#   layout.sh new <ed|v>    open a workspace in the current directory, the hook then fills it
set -eu

herdr=${HERDR_BIN_PATH:-herdr}
mode=$1
layout=$2
next=$HERDR_PLUGIN_STATE_DIR/next-layout
poll_seconds=0.5
max_polls=120
agent_start_ms=10000
max_launches=3
stale_lock_minutes=3
relaunch_idle_polls=10 # a launch is lost once the shell sat idle this long after it

case $layout in
ed | v) ;;
*)
	echo "unknown layout: $layout" >&2
	exit 1
	;;
esac

if [ "$mode" = new ]; then
	cwd=$("$herdr" pane get "$HERDR_PANE_ID" | jq -r '.result.pane | .foreground_cwd // .cwd')
	printf '%s' "$layout" >"$next"
	"$herdr" workspace create --cwd "$cwd" --focus >/dev/null || {
		rm -f "$next"
		exit 1
	}
	exit 0
fi

# A shell that is still starting is in the foreground too, but has drawn no prompt yet
has_output() {
	"$herdr" pane read "$1" | grep -q '[^[:space:]]'
}

# After a restart herdr itself resumes the agents whose session it saved
will_be_resumed() {
	[ "${HERDR_PLUGIN_EVENT:-}" = startup ] &&
		"$herdr" pane get "$1" | jq -e .result.pane.agent_session >/dev/null
}

# Prints nothing if the pane is gone, else running, idle (only the shell is in the foreground) or busy (anything else, e.g. direnv)
give_pane_state() {
	"$herdr" pane process-info --pane "$1" 2>/dev/null | jq -r --arg program "$2" '
		.result.process_info
		| .shell_pid as $shell
		| .foreground_processes
		| if any(.[]; .name == $program or ((.argv[0] // "") | split("/") | last) == $program) then "running"
		  elif length > 0 and all(.[]; .pid == $shell) then "idle"
		  else "busy" end'
}

# Launches a program in a pane unless it runs already, again if a starting shell swallowed the command
launch() {
	ws=$1 pane=$2 program=$3
	idle_polls=0
	needed_idle_polls=1
	polls=0
	launches=0
	while [ "$polls" -lt "$max_polls" ]; do
		state=$(give_pane_state "$pane" "$program")
		case $state in
		running | "") return 0 ;;
		idle) ! has_output "$pane" || idle_polls=$((idle_polls + 1)) ;;
		*) idle_polls=0 ;;
		esac
		if [ "$idle_polls" -ge "$needed_idle_polls" ]; then
			[ "$launches" -lt "$max_launches" ] || break
			launches=$((launches + 1))
			if [ "$program" = claude ]; then
				# Named per workspace since agent names are unique. They must be lowercase but
				# workspace ids go past w9 to wA, wB... A failure is retried by the next polls.
				"$herdr" agent start "claude-$(printf '%s' "$ws" | tr '[:upper:]' '[:lower:]')" --kind claude --pane "$pane" --timeout "$agent_start_ms" >/dev/null || true
			else
				"$herdr" pane run "$pane" "$program" >/dev/null
			fi
			idle_polls=0
			needed_idle_polls=$relaunch_idle_polls
		fi
		polls=$((polls + 1))
		sleep "$poll_seconds"
	done
	echo "$program did not start in pane $pane" >&2
	return 1
}

create_tabs() {
	ws=$1
	tab=$2
	main=$("$herdr" pane list --workspace "$ws" | jq -r 'first(.. | .pane_id? | strings)')

	"$herdr" tab rename "$tab" editor >/dev/null

	# ed adds three panes stacked in a column right of the editor, v keeps it alone
	if [ "$layout" = ed ]; then
		right=$("$herdr" pane split "$main" --direction right --ratio 0.65 --no-focus | jq -r .result.pane.pane_id)
		middle=$("$herdr" pane split "$right" --direction down --ratio 0.33 --no-focus | jq -r .result.pane.pane_id)
		"$herdr" pane split "$middle" --direction down --ratio 0.5 --no-focus >/dev/null
	fi

	# One tab per tool labelled <program>-<tab number>, term stays a plain shell
	for name in "term-2" "claude-3" "yazi-4" "lazygit-5" "lazydocker-6"; do
		"$herdr" tab create --workspace "$ws" --label "$name" --no-focus >/dev/null
	done
}

# Herdr restores tabs after a restart but not the programs in them, so filled workspaces are launched too.
# Runs in a subshell so the trap releases the lock that keeps a hook and an action from both launching.
fill() (
	ws=$1
	lock=$HERDR_PLUGIN_STATE_DIR/$ws.lock
	[ -z "$(find "$lock" -prune -mmin "+$stale_lock_minutes" 2>/dev/null)" ] || rmdir "$lock"
	mkdir "$lock" || return 0
	trap 'rmdir "$lock"' EXIT

	info=$("$herdr" workspace get "$ws")
	if [ "$(printf '%s' "$info" | jq '.result.workspace | .tab_count == 1 and .pane_count == 1')" = true ]; then
		create_tabs "$ws" "$(printf '%s' "$info" | jq -r .result.workspace.active_tab_id)"
	fi

	panes=$("$herdr" pane list --workspace "$ws")
	tabs=$("$herdr" tab list --workspace "$ws" |
		jq -r '.result.tabs[] | select((.label // "") | test("^(claude|yazi|lazygit|lazydocker)-[0-9]+$")) | "\(.tab_id)=\(.label)"')
	pids=
	for tab in $tabs; do
		program=${tab#*=}
		program=${program%-*}
		first=
		running=false
		for pane in $(printf '%s' "$panes" | jq -r --arg tab "${tab%%=*}" '.result.panes[] | select(.tab_id == $tab) | .pane_id'); do
			first=${first:-$pane}
			[ "$(give_pane_state "$pane" "$program")" != running ] || running=true
		done
		if [ "$running" = false ] && [ -n "$first" ] && ! will_be_resumed "$first"; then
			launch "$ws" "$first" "$program" &
			pids="$pids $!"
		fi
	done
	wait_all "$pids"
)

# Waits for every pid, then fails if any of them failed
wait_all() {
	failed=0
	for pid in $1; do
		wait "$pid" || failed=1
	done
	return "$failed"
}

# The server creates its first workspace before plugins run, so no workspace.created hook fills it
if [ "${HERDR_PLUGIN_EVENT:-}" = startup ]; then
	# A shutdown can leave locks behind
	rm -rf "$HERDR_PLUGIN_STATE_DIR"/*.lock
	ids=$("$herdr" workspace list | jq -r '.result.workspaces[].workspace_id')
	fills=
	for id in $ids; do
		fill "$id" &
		fills="$fills $!"
	done
	wait_all "$fills"
	exit 0
fi

# Event hooks name the new workspace in their payload; actions run in the current one.
if [ -n "${HERDR_PLUGIN_EVENT_JSON:-}" ]; then
	ws=$(printf '%s' "$HERDR_PLUGIN_EVENT_JSON" | jq -r 'first(.. | .workspace_id? | strings)')
	# A recent `new` picked the layout of the workspace it just created
	if [ -f "$next" ]; then
		[ -z "$(find "$next" -mmin -1)" ] || layout=$(cat "$next")
		rm -f "$next"
	fi
else
	ws=${HERDR_WORKSPACE_ID:-}
fi
[ -n "$ws" ] || {
	echo "no workspace id" >&2
	exit 1
}
fill "$ws"
