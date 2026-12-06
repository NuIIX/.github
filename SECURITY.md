# Security Policy (`NuIIX/.github`)

This default security policy applies across public repositories owned by **`@NuIIX`** unless overridden by a repository-specific `SECURITY.md`.

---

## 1. Security Baseline & Secret Hygiene

- **Zero Secrets in Git:** Never commit `.env` files, API tokens, private keys (`PEM`, `PKCS`), database dumps (`*.sqlite`, `*.db`), or credentials in code, issues, or pull requests.
- **Automated Guards:** Repositories use `gitleaks`, secret-scanning pre-commit hooks, and dependency updates (`Dependabot`) to catch accidental credential leaks and supply-chain vulnerabilities early.
- **Least Privilege:** GitHub Actions workflows declare explicit minimal `permissions:` blocks and pin third-party actions carefully.

---

## 2. Reporting a Vulnerability (Coordinated Vulnerability Disclosure)

> [!CAUTION]
> **Do not open public GitHub Issues, Pull Requests, or Discussions to report security vulnerabilities.**

Please report vulnerabilities confidentially through one of the following channels:

1. **GitHub Private Vulnerability Reporting (Preferred):**
   Use the repository's **Security -> Advisories -> Report a vulnerability** button.
2. **Direct Maintainer Contact:**
   Send an email to **[maksimabramov858@gmail.com](mailto:maksimabramov858@gmail.com)** (`@NuIIX`) with the subject:
   `[SECURITY][<repo-name>] <Short summary>`

### What to Include in Your Report

- Affected repository, module, or file path
- Step-by-step reproduction instructions or a minimal Proof-of-Concept (PoC)
- Expected vs. actual behavior and potential security/privacy impact

---

## 3. Response Timeline (SLA)

| Stage | Target SLA | Action |
| :--- | :---: | :--- |
| **Acknowledgment** | `<= 48 hours` | Confirm receipt and begin initial triage |
| **Triage & Verification** | `<= 3 business days` | Reproduce issue and assess severity |
| **Remediation (Critical / High)** | `<= 7–14 days` | Develop regression test, patch, and publish advisory |
| **Remediation (Medium / Low)** | `<= 30 days` | Address in the next scheduled release |
