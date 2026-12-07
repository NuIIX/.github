# GitHub Copilot Code Review Instructions

When reviewing Pull Requests in `NuIIX/.github`, enforce the following checks:

1. **Reusable Workflows & Permissions:**
   - Ensure reusable workflows (`workflow_call`) declare explicit minimal `permissions:` in caller workflows and avoid shell injection via untrusted `${{ github.event.* }}` interpolation (pass via `env:` instead).
   - Keep `dependabot[bot]`, `release-please[bot]`, and `github-actions[bot]` exemptions intact in `pr_compliance.yml`.
2. **Community & Standards Consistency:**
   - Verify `.github/labels.yml` keeps the canonical `category: name` format with a single space after the colon.
   - Verify `scripts/new-repo.ps1` remains idempotent, never persists tokens into `.git/config`, and updates `standards/` without breaking template placeholders.
3. **Commit & PR Hygiene:**
   - Conventional Commits titles (`<type>(<scope>): <imperative lowercase description>`), no trailing period, and linked issue (`Closes #N` / `Refs #N`) when applicable.
