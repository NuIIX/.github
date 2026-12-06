# Git Workflow Standard (`GIT_WORKFLOW.md`)

All repositories follow **Trunk-Based Development** with short-lived task branches, **Conventional Commits**, **Squash & Merge**, and automatic issue/milestone lifecycle tracking.

---

## 1. End-to-End Lifecycle

```text
[Milestone (v0.1.0 / v0.2.0 / v1.0.0)]
       |
       v
[GitHub Issue #N]  (labels: type:*, priority:*, status:*, size:*)
       |
       v
[Task Branch: <type>/issue-<N>-<slug>]  (branched from origin/main with --no-track)
       |
       v
[Atomic Commits: <type>(<scope>): <description>]
       |
       v
[Pull Request]  (Conventional title + "Closes #N" + CI + pr_compliance.yml)
       |
       v
[Squash & Merge into main]  -->  Auto-close Issue #N + Auto-delete branch
```

---

## 2. Branch Naming Rules

- **Protected branch:** `main` (direct pushes, force pushes, and deletion are disabled).
- **Task branches:** `<type>/issue-<N>-<slug>` (preferred) or `<type>/<slug>`.
- **Allowed `<type>` prefixes:** `feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `style`, `build`, `ci`, `chore`, `hotfix`.
- **Format:** lowercase ASCII `kebab-case` (`[a-z0-9-]`), `<= 50` characters.

```bash
git fetch origin
git switch -c feat/issue-1-initial-architecture --no-track origin/main
```

---

## 3. Conventional Commits

Header format:

```text
<type>(<scope>): <description>
```

- **Language:** English.
- **Mood & Case:** imperative present tense (`add`, `fix`, `update`, `refactor`, `remove`), lowercase first letter, no trailing period, `<= 100` chars.
- **Footer:** `Refs #N` or `Closes #N`; `BREAKING CHANGE: <details>` if public contracts break.

---

## 4. Merge & Release Strategy

- **Merge mode:** `Squash and merge` only (linear history on `main`).
- **Branch cleanup:** `delete_branch_on_merge = true`.
- **Milestones:** automatically closed by `milestone_closer.yml` when all linked issues are closed.
