# Contributing Guide (`NuIIX`)

Thank you for contributing to projects under **`@NuIIX`**. This guide defines the default Git, branching, commit, and Pull Request workflow inherited across repositories without a local `CONTRIBUTING.md`.

---

## 1. Branching Model

All repositories use **Trunk-Based Development** targeting `main` (or `master` in legacy repositories):

1. Sync your local default branch before starting work:
   ```bash
   git fetch origin
   git switch -c <type>/issue-<N>-<slug> --no-track origin/main
   ```
2. Allowed branch prefixes:
   `feat/`, `fix/`, `refactor/`, `perf/`, `test/`, `docs/`, `style/`, `build/`, `ci/`, `chore/`, `hotfix/`.
3. Use lowercase `kebab-case` (`[a-z0-9-]`), e.g. `feat/issue-12-add-label-sync`.
4. Never commit directly to `main` or force-push shared branches.

---

## 2. Commit Messages (Conventional Commits)

All commits and Pull Request titles must follow **Conventional Commits**:

```text
<type>(<scope>): <imperative lowercase description without trailing period>
```

- **Allowed types:** `feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `style`, `build`, `ci`, `chore`, `revert`.
- **Imperative mood:** use `add`, `fix`, `update`, `refactor`, `remove` (not `added`, `fixed`, `updating`).
- **Length:** header `<= 100` characters (recommended `<= 72`).
- **Footers:** link issues with `Refs #N` or `Closes #N`, and mark breaking changes with `BREAKING CHANGE: <details>`.

---

## 3. Pull Request Requirements

1. Follow the **`1 Issue = 1 Branch = 1 PR`** principle.
2. Link the target issue in the PR body using `Closes #N`, `Fixes #N`, `Resolves #N`, or `Refs #N`.
3. Ensure all repository checks (linters, formatters, static type checks, unit tests, and secret scans) pass locally before requesting review.
4. Pull Requests are integrated via **Squash and merge**, and feature branches are deleted automatically after merge.
