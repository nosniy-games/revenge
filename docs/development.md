# Development and checks

Requirements: Python 3.10+, internet access for the optional tool bootstrap, and an x86-64 Linux/Windows or Intel/Apple Silicon macOS development host. Runtime consumers need only Roblox Studio or an appropriate Roblox client host.

From the repository root:

```sh
python3 scripts/bootstrap.py
python3 scripts/build.py
python3 scripts/check.py
```

On Windows, use `python` instead of `python3` if appropriate. Bootstrap installs pinned Luau 0.751 and StyLua 2.3.1 into `.tools/` and verifies recorded SHA-256 checksums. It does not install globally. The tool binaries are excluded from release archives. The checks find local tools first; environment variables LUAU, LUAU_COMPILE, LUAU_ANALYZE and STYLUA can override them.

Format after edits:

```sh
.tools/stylua src examples tests
python3 scripts/build.py
python3 scripts/check.py
```

On Windows use `.tools/stylua.exe`. Run from the repository root so the supplied formatting configuration is used.

## Verification layers

1. StyLua checks source/examples/tests formatting.
2. Every Luau file, including the generated distribution, is parsed/compiled by Luau.
3. The structural public types and a typed consumer are checked with luau-analyze.
4. Generated distribution bytes are compared against a fresh in-memory build.
5. The actual distribution, quickstart, showcase and Studio integration module execute in Luau with a small Roblox API model, exercising behavior and resource ownership.
6. The Studio model XML is generated from the same modules and examples.

The model is an API double, not the Roblox engine. Its JSON codec uses real JSON but does not attempt to reproduce every HttpService edge case (for example engine-specific empty-array/object serialization). It cannot verify rendered geometry, touch event propagation, asset permissions, camera/safe-area behavior or physical keyboard integration. The harness runs the same Studio test function, but a printed `Studio integration checks passed` line inside headless output does **not** mean Roblox Studio was launched.

## Native Roblox verification

Insert the model as described in installation.md, and run this LocalScript in Play mode:

```lua
local module = game:GetService("ReplicatedStorage"):WaitForChild("Revenge")
local Revenge = require(module)
require(module.Examples.RuntimeTests)(Revenge)
require(module.Examples.Showcase)(Revenge)
```

Then inspect the showcase: wide/narrow resizing; long labels; attachment wrap; empty dropdown; color field validation; selection, focus, scrolling and popup dismissal; live themes; each input device; repeated unload/recreate; config roundtrip. Use Device Emulator plus at least one real touch device for event propagation and physical targets. Record Output and screenshots before marking a release runtime-verified.

## Structure

| Path | Purpose |
| --- | --- |
| src/Core.luau | Copy/equality, protected callbacks, signals, scopes |
| src/State.luau | Value validators, deduplication, silent/reentrant writes |
| src/Theme.luau | Tokens, presets, binding-before-observer updates |
| src/UI.luau | Scoped GUI factory, transitions, bundled icon drawing |
| src/Window.luau | Window, navigation, focus, drag and overlay ownership |
| src/Controls.luau | Components and inline composition |
| src/Profiles.luau | Schema validation, persistence, configuration UI |
| src/Types.luau | Structural public API |
| src/Icons.luau | Original vector segments |
| src/init.luau | Library entry point and appearance panel |
| scripts/build.py | Single-file bundler and Studio XML exporter |
| tests/ | Headless API model, integration suite, typed consumer, Studio test function |

Source modules use only local ModuleScript requires. The bundler rewrites those specific require expressions to a lazy local module registry. Generated files have no timestamps, network loaders or runtime dependencies. The root Studio ModuleScript retains modular children including Types, Icons and Examples.
