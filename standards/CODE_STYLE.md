# Code Style Standard (`CODE_STYLE.md`)

1. **Clarity & Modularity:** Keep functions small, cohesive, and single-purpose with shallow nesting and early returns. Extract shared logic instead of duplicating blocks.
2. **Type Safety:** Use strict static typing (`mypy --strict` for Python, strict Dart analyzer for Flutter, `-Wall -Wextra -Wpedantic -Werror` for C++).
3. **Documentation:** Document all public modules, classes, and functions using the language's idiomatic format (Google Style docstrings in Python, `///` DartDoc in Dart, Doxygen `///` in C++). Explain the non-obvious *why*, not the obvious *what*.
4. **Error Handling:** Never swallow exceptions with empty catch blocks. Propagate typed errors or log structured diagnostics.
5. **Formatting:** Always run the repository formatter (`ruff format`, `dart format`, `clang-format`) before committing.
