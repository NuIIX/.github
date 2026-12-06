# AI Assistant Engineering Invariants (`AGENTS.md`)

This document defines universal rules and project-specific invariants for AI coding assistants (`Google Antigravity`, `Claude Code`, `Cursor`, `GitHub Copilot`) working in this repository.

---

## 1. Universal Rules (All `NuIIX` Repositories)

1. **Git & Branch Discipline:**
   - Never commit directly to `main` (or `master`). Work in short-lived task branches: `<type>/issue-<N>-<slug>` or `<type>/<slug>`.
   - Follow **Conventional Commits** (`<type>(<scope>): <imperative lowercase description>`), English headers, no trailing period, `<= 100` chars.
2. **Architecture & ADR Discipline:**
   - Record significant architectural, algorithmic, or schema decisions in `docs/adr/NNNN-title.md` using `docs/adr/0000-template.md`.
   - Maintain strict separation of concerns (Domain / Business Logic decoupled from Data / Infrastructure / UI).
3. **Security & Secret Hygiene:**
   - Never hardcode API keys, tokens, credentials, or commit `.env`, database dumps (`*.sqlite`, `*.db`), or model checkpoints (`*.pt`, `*.onnx`).
   - Validate all external inputs at trust boundaries; never silently swallow exceptions.
4. **Verification Gate (Mandatory Before Completion):**
   - Never leave `TODO` stubs or unimplemented branches.
   - Run all project linters, formatters, static type-checkers, and test suites after the final edit and confirm exit code `0`.

---

## 2. Project-Specific Context (`[PROJECT-SPECIFIC]`)

<!-- Replace this section during project initialization -->

- **Project:** `<PROJECT_NAME>`
- **Primary Stack:** `<STACK>`
- **Key Invariants:**
  - `P0-1`: ...
  - `P0-2`: ...
- **Required Verification Commands:**
  - `<LINT_CMD>`
  - `<TYPECHECK_CMD>`
  - `<TEST_CMD>`
