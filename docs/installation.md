# Installation

## Studio model (fastest)

Insert `dist/Revenge.rbxmx` into ReplicatedStorage with Studio's **Insert from File**. It contains a root Revenge ModuleScript, modular children, and an Examples folder. In a LocalScript under StarterPlayerScripts:

```lua
local module = game:GetService("ReplicatedStorage"):WaitForChild("Revenge")
local Revenge = require(module)
require(module.Examples.Showcase)(Revenge)
-- Or: require(module.Examples.Quickstart)(Revenge)
```

Call the returned window's `Destroy()` before replacing that window. Requiring a ModuleScript uses Roblox's module cache; constructing multiple independent windows is supported.

## Explicit GUI parent

```lua
local parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local window = Revenge:CreateWindow({Parent=parent, Title="My app"})
```

Without Parent, Revenge uses the local player's PlayerGui. It never requires CoreGui access. A server Script is not a supported UI entry point. No HTTP or asset permission is required by the built-in interface.

## Modular source / Rojo

With an existing Rojo installation, run `rojo serve default.project.json` and connect the Studio Rojo plugin. The project mounts source under ReplicatedStorage.Revenge and includes example modules. Create the same client LocalScript shown above. Rojo is optional, separately installed, and was not run in the build environment.

Alternatively, create a root ModuleScript using `src/init.luau` and place every other source module inside it, using filename stems as names. Examples are functions that accept the required library table.

## Standalone distribution

`dist/Revenge.luau` returns the library and contains every runtime module. It is generated from source by a deterministic Python build. Hosts exposing Roblox client APIs, local `readfile` and `loadstring` can use the README's local loader. The distribution performs no remote fetches itself.

For remote hosting, first set `repository.json` with `scripts/configure.py --owner YOUR_GITHUB_USERNAME`, publish the repository, then use the exact raw URL printed by that script. Those URLs are not live or verified until you publish. Pin a release commit for reproducible loading rather than following a mutable branch.

## Optional facilities

| Facility | Required? | Fallback |
| --- | --- | --- |
| PlayerGui or explicit Parent | Yes | Clear client/parent error |
| Filesystem | No | Named profiles in session memory |
| Clipboard writer | No | HEX and exported JSON remain available in editable fields |
| HTTP / loadstring | Only for host-specific remote loading | Studio require or local distribution |
| Image asset permissions | Only for your image controls | Fallback text while image is unavailable |
| Build toolchain | Only for contributors | Use the included distribution/model |

Filesystem capability requires all Read/Write/IsFile/IsFolder/MakeFolder/List/Delete functions. A partial filesystem is treated as unavailable. You can inject capabilities through CreateWindow({Capabilities={Clipboard=function(text) ... end, Filesystem={...}}}) or provide a profiles storage adapter. Adapter functions are documented separately.
