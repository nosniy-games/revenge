# Contributing

Keep changes original, small enough to review, and consistent with the default visual system. Use named theme tokens for colors. Own every event connection, timer, animation and Instance through an appropriate scope. Maintain the state model rather than duplicating control values in widgets.

1. Run `python3 scripts/bootstrap.py` once.
2. Change modular files in `src/`, not generated files in `dist/`.
3. Format with `.tools/stylua src examples tests` (Windows: `.tools/stylua.exe`).
4. Run `python3 scripts/build.py` and `python3 scripts/check.py`.
5. For UI/input changes, run the Studio integration module and inspect the showcase at wide and narrow viewport sizes. Include real screenshots and describe the device/input paths exercised.

Add meaningful regression coverage for state, serialization or cleanup changes. Do not add tests that merely restate a constant. Update types, examples and docs alongside public APIs. Describe the concrete behavior changed, validation performed, and runtime checks still outstanding in your pull request.
