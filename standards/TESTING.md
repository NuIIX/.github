# Testing Strategy (`TESTING.md`)

1. **Test Pyramid:**
   - **Unit tests:** fast, deterministic, isolated from network/disk side effects.
   - **Integration tests:** verify component boundaries, persistence, and serialization contracts.
   - **Regression tests (TDD):** every bug fix starts with a failing test reproducing the defect (Red), followed by the minimal fix (Green).
2. **ML & Data Integrity:** Never mix train, validation, and test splits; enforce chronological or group-aware splits and freeze scalers/statistics on training data only.
3. **CI Enforcement:** Pull requests cannot merge unless all test suites and coverage thresholds pass cleanly with zero skipped assertions.
