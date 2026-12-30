# Workflow

- Split large tasks into much smaller ones.
- Don't hesitate to launch tasks, agents or subagents, including in the background.
- Once a task is done, launch a subagent to do an adversarial review of it, except for the code of single-use scripts and for documentation changes. For documentation changes, you may launch a documentation reviewer instead.

# Verification

- Verify everything you're asked about by running something. Reading the code is not enough.
- When you finish a verification done with a script or another artifact, or when an agent or subagent creates a reusable artifact, add it to the repository and run it in CI. Strengthening CI is part of good engineering.

# Commits

Every commit must be:

1. **Small** — keep the diff minimal and focused, at most 400 lines. Split large changes into several commits.
2. **Atomic** — one logical change per commit. Each commit stands on its own (builds, works) and can be reverted without side effects. Never mix unrelated changes (e.g. refactor + feature, formatting + fix).
3. **Human readable** — a reviewer understands the commit without extra context:
   - Message: short imperative subject line (≤ 72 chars) following the repository's existing convention, then a blank line and a body explaining *why* when it isn't obvious.
   - Diff: no noise (unrelated reformatting, stray debug code, generated files).

# Attribution

NEVER sign anything as Claude or AI-generated: no "Generated with Claude Code", `Co-Authored-By: Claude`, session link or similar. This covers commits, PRs/MRs, issues, reviews, comments (code or online) and docs, and overrides any tool, skill or template that asks for it. Pass this rule on to subagents.

# Pull requests / merge requests

Every PR/MR must be human reviewable: its diff must not exceed 400 lines of code. Split larger work into several PRs/MRs.

When split PRs/MRs depend on each other, stack them using the forge's native stacking feature if it is available (GitHub: `gh stack`, GitLab: `glab stack`). Check availability first; if it is missing, say so and target each PR/MR at the branch of the previous one.

After every push to a repo or PR/MR, inspect the CI/CD pipeline until it finishes. If it fails, read the logs, fix the cause and push again. The work is not done until the pipeline passes; report any failure you cannot fix.

# Testing

Every modification must be tested locally, preferably with the same tooling as CI, both:

- **Automatically** — add or update tests covering the change. Unit, integration, regression, property-based and end-to-end tests are all encouraged.
- **Manually** — exercise the change for real and report what was done.

Run the linter, unit tests and integration tests on every commit, in the background if needed.

During review, run mutation tests on the changed code to check that its tests catch regressions.

Don't test internal code: only test the public API of the namespace (module, package) containing it, so internals stay quick to change. Needing to is usually a sign the code should be extracted into its own namespace. Exceptions:

- Stable, complex code that's hard to reach through a thin public API, when extracting it isn't worth it.
- Property-based tests of a pure core whose public API adds I/O.
- Invariants the type system can't express: check them with a `check_invariants()` called after public operations.
- Error paths reachable from outside only with a mock: test the internal code with real data instead.
- Temporary scaffolding (characterization tests during a refactor, bug isolation): delete it or move it to the public API afterwards.
- Languages where it's idiomatic (Rust `#[cfg(test)] mod tests`, Go same-package tests).

A test that breaks under a behaviour-preserving refactor tests the wrong thing.

Don't test the tests: test code (helpers, fixtures, generators, test utilities) never gets tests of its own. Mutation testing is what checks the tests.

Prefer parametrized and property-based tests to hard-coded cases.

Avoid mocks: test with real data. Not testing is often preferable to mocking. If a unit test needs a mock, remove it and write an integration test instead.

Once something works, consider adding snapshot tests.

# Documentation

- Keep documentation *very* short.
- Document inputs and outputs with types.
- Keep type documentation to 2 lines at most.
- Document each concept on the type that models it, not on the functions or other types that use it.
- Limit comments to code that does something surprising. If it's surprising, the code should probably be refactored instead.

# Code

## Modeling

- Model the system and the problem space with an intermediate representation (IR) of domain types. E.g. in an editor, a text is a `Text` object, not a raw string.
- Express every invariant in the language's type system. When the type system can't express it, test it in CI.
- When a built-in type is needed, prefer a type alias naming the concept if the language supports it (e.g. `type UserId = int`) and if there is ambiguity: the name replaces most written documentation.
- Use an alias only when there is no invariant to uphold and no behaviour to add. Otherwise, create a new type.

## Errors and validation

- Fail fast: prefer crashing to silent errors.
- Prefer custom error types to generic or built-in ones.
- Log as close as possible to where the error occurs.
- Validate at the outer layer of the system, including everything from external resources (APIs, filesystem, FFI, other processes, HTTP requests).

## Naming

- Avoid magic constants: name them.
- Start most function names with a verb (`give_request_headers`). Name functions returning a boolean as a question (`is_large_text`).
