# GitHub Copilot Code Review Instructions

Read [`AGENTS.md`](../AGENTS.md) as the source of truth for project-specific architectural invariants before reviewing any Pull Request.

## Review Checklist

1. **Architecture & Boundaries:**
   - Keep domain/business logic pure and decoupled from UI, storage drivers, and external HTTP clients.
   - Check that breaking schema or contract changes include an updated ADR in `docs/adr/`.
2. **Correctness & Error Handling:**
   - Flag swallowed exceptions (empty `catch` / bare `except`), missing edge-case validation, or duplicated logic.
   - Verify that bug fixes are accompanied by a regression unit test.
3. **Security & Hygiene:**
   - Reject hardcoded API keys, tokens, `.env` files, database dumps, or binary artifacts.
   - Ensure all external inputs are validated at trust boundaries.
4. **Standards & Quality Gates:**
   - Enforce strict static typing, repository formatting/linting rules, and docstrings/doc comments on public symbols.
   - Verify PR title follows Conventional Commits and references an Issue (`Closes #N` / `Refs #N`).
