# Validation record

Build date: 2026-12-22. Release source: 0.1.0.

## Executed in the build environment

- Pinned Luau compiler: source, types, examples, tests and standalone distribution compile.
- StyLua formatting check for modular source, examples and tests.
- Luau type analysis for public structural types and a typed consumer.
- Deterministic build comparison for standalone Luau and Studio model XML.
- Headless execution of the actual distribution, full showcase, quickstart and native test function using an API model.
- Profile roundtrips preserving false, zero, empty strings/selections, color opacity, and binding mode; rejection of malformed/incompatible values before mutation; obsolete Id handling.
- Callback deduplication, silent updates, same-control reentrancy guard, dynamic options, popup open/dismiss, mode capture/cancel, hold release, typing suppression, theme updates, independent windows, repeated destruction.
- Popup listener counts return to their prior level after repeated opening; global input listeners and pending timers are released after unload.
- Release archive CRC and expected file presence checked.

Exact check counts and compiled file totals are printed by scripts/check.py; use that output as the current count rather than a stale documentation number.

## Requires native Roblox verification

No Roblox Studio/client runtime was available. The Studio XML entry path, real rendering, font metrics, layout/automatic sizing, layering and focus on the engine, touch event propagation, physical keyboard/mouse paths, image permissions, clipboard facilities, optional filesystem host integration and blur appearance have not been independently exercised in the engine.

The included Studio integration function is runnable in Play mode. Its execution under the headless API model is not a Studio run. No screenshots of the actual Revenge runtime are included, and visual/pixel correctness is not claimed. Follow development.md and previews.md to complete those checks before publishing a runtime-verified release.

## Practical limits

- This is an initial source release. Test it in the exact client and input environment you support.
- Default compact controls need scale adjustments for larger touch targets.
- Profile persistence in Studio requires an application adapter; session storage is the default.
- Filesystem writes are not transactional. See profiles.md for rename/write recovery.
- Full Roblox-aware strict checking of implementation internals is not part of this environment's checks.
- Custom attachment counts, localization and extremely small viewports still need application-specific visual review.
- The remote owner/name is intentionally unset until configured by the publisher.
