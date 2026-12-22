<p align="center"><img src="assets/revenge.svg" width="560" alt="Revenge — Interface, considered." /></p>
<p align="center">An original, open-source Roblox Luau UI library.<br/>One visual language. Every control.</p>

Revenge pairs charcoal surfaces and a quiet violet accent with responsive sections, composable controls, live themes, and versioned profiles. MIT licensed. No runtime packages, external icon atlas, analytics, or remote assets are required.

**Preview status:** a Roblox screenshot has not been captured in this build environment. The wordmark above is branding, not a runtime screenshot. Open the included showcase to see the actual interface; [capture instructions](docs/previews.md) are included. Headless tests exercise the implementation, but cannot verify Roblox rendering, touch behavior, or operating-system clipboard access.

## Open the showcase — no build tools needed

1. Download or extract this repository.
2. In Roblox Studio, right-click **ReplicatedStorage → Insert from File** and select `dist/Revenge.rbxmx`. This creates a ModuleScript named `Revenge` with its modules and examples.
3. Add a **LocalScript** under **StarterPlayer → StarterPlayerScripts**:

```lua
local Module = game:GetService("ReplicatedStorage"):WaitForChild("Revenge")
local Revenge = require(Module)
local window, profiles = require(Module.Examples.Showcase)(Revenge)
```

Press **Play**, then use **Insert** to hide or show the window. Use the top-right minus to minimize and restore; the close button hides it. The Settings page includes a confirmed unload action. Use a client LocalScript, not a server Script.

## Your first window

```lua
local Revenge = require(game:GetService("ReplicatedStorage"):WaitForChild("Revenge"))
local window = Revenge:CreateWindow({ Title = "My application" })
local tab = window:CreateTab({ Name = "Home", Icon = "home" })
local section = tab:CreateSection({ Name = "Preferences" })

local toggle = section:AddToggle({
    Id = "preview.enabled",
    Label = "Enable preview",
    Default = false,
    Callback = function(enabled)
        print("Preview:", enabled)
    end,
})

toggle:SetValue(true)
toggle:SetValue(false, true) -- silent update; still renders
```

For a standalone Luau host with `loadstring` and local file access, put `dist/Revenge.luau` in its workspace:

```lua
local Revenge = assert(loadstring(readfile("Revenge.luau")))()
local window = Revenge:CreateWindow({ Title = "My application" })
```

The host must provide Roblox client APIs. This is a UI library, not a standalone desktop application. Studio does not need or use `loadstring`. [Installation details](docs/installation.md).

## Included

| Area | Features |
| --- | --- |
| Window | Drag, resize, viewport clamping, minimize, visibility, menu key, independent windows |
| Navigation | Categories, icon rail, tabs, secondary tabs, search that reveals controls, collapsible sections |
| Inputs | Toggle, checkbox, radio, segments, stepped slider, range, validated text, searchable single/multi dropdown |
| Composition | Inline color, keybind and settings attachments; adaptive long-label rows |
| Color | HSV area, hue, opacity, HEX/RGB entry, presets, six recent colors, optional clipboard copy |
| Keybinds | Keyboard/mouse, capture/cancel/clear, hold/toggle/always modes, conflicts, active panel |
| Feedback | Buttons, confirmation, modal, popover, context menu, bounded notifications and progress |
| Content | Labels, paragraphs, code, divider, progress, spinner, image fallback, searchable/sortable/selectable table |
| Appearance | Six presets, all color tokens, font, scale, density, motion, transparency, optional blur |
| Profiles | Namespaced/versioned JSON, validate-before-apply, named profiles, import/export, rename, autoload, autosave |
| Integration | Studio model, modular source, generated single file, typed API, custom persistence adapter |

Default colors: `#101115` window, `#0C0D11` sidebar, `#17181E` panels, `#9A8CFF` accent. Original line icons are bundled. Two columns merge below 710 logical pixels; the sidebar becomes a rail below 580. Controls adapt independently to available width.

## Documentation

- [Installation & runtimes](docs/installation.md)
- [API & lifecycle](docs/api.md)
- [Components & examples](docs/components.md)
- [Themes](docs/themes.md)
- [Profiles & adapters](docs/profiles.md)
- [Input & accessibility](docs/input.md)
- [Troubleshooting](docs/troubleshooting.md)
- [Development & verification](docs/development.md)
- [Release & publishing](docs/releases.md)
- [Design references](docs/design.md)
- [Validation record & remaining runtime checks](docs/validation.md)

## Develop and publish

Python 3.10+ is sufficient for building. Development checks additionally use pinned Luau and StyLua tools:

```sh
python3 scripts/bootstrap.py
python3 scripts/build.py
python3 scripts/check.py
```

The first command downloads checksum-verified development binaries into `.tools/`. Runtime consumers can skip these commands entirely. `default.project.json` also supports a local Rojo workflow.

Set the repository owner once before publishing:

```sh
python3 scripts/configure.py --owner YOUR_GITHUB_USERNAME
```

`repository.json` is the source for repository owner/name/branch. The command prints the resulting remote and remote-loading example; it does not create or publish a repository. Push to your own GitHub repository, then tag `v0.1.0` to run the included release workflow. Run the Studio checks and capture a real preview before calling a release runtime-verified.
