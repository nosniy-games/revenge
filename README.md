# Revenge

A dark Roblox UI library with violet accents, responsive sections, inline controls, themes, and configs. One library file. No build tools or dependencies to install.

## Run the example

After uploading these files to `nosniy-games/revenge`, run this in a Roblox executor supporting HTTP and loadstring:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/nosniy-games/revenge/main/Example.lua"))()
```

## Use it in your script

```lua
local Revenge = loadstring(game:HttpGet("https://raw.githubusercontent.com/nosniy-games/revenge/main/Library.lua"))()
local Window = Revenge:CreateWindow({Title = "Revenge", MenuKey = Enum.KeyCode.Insert})
local Main = Window:CreateTab({Name = "Main", Icon = "home"})
local Section = Main:CreateSection({Name = "General"})

local Toggle = Section:AddToggle({
    Id = "enabled", Label = "Enabled", Default = false,
    Callback = function(Value) print(Value) end,
})
Toggle:SetValue(true)
```

## Roblox Studio

1. Create a **ModuleScript** named **Revenge** in **ReplicatedStorage**. Paste `Library.lua` into it.
2. Create a **LocalScript** in **StarterPlayer → StarterPlayerScripts**. Paste `Example.lua` into it.
3. Press **Play**. The example automatically uses the ModuleScript in Studio; no HTTP or loadstring required.

For your own Studio script, replace the remote-loading line with:

```lua
local Revenge = require(game:GetService("ReplicatedStorage"):WaitForChild("Revenge"))
```

## Controls

`AddToggle`, `AddCheckbox`, `AddButton`, `AddSlider`, `AddRange`, `AddTextbox`, `AddDropdown`, `AddRadio`, `AddSegmented`, `AddColorPicker`, `AddKeybind`, `AddLabel`, `AddParagraph`, `AddDivider`, `AddCode`, `AddProgress`, `AddSpinner`, `AddImage`, `AddTable`.

See `Example.lua` for their options. Inline attachments: `Toggle:AttachColor(...)`, `Toggle:AttachKeybind(...)`, `Toggle:AttachSettings(...)`.

Value controls expose `GetValue()`, `SetValue(value, silent?)`, `SetDisabled(bool)`, `SetVisible(bool)`, `SetLabel(text)`, `OnChanged(callback)`, and `Destroy()`. OnChanged returns a disconnectable subscription. No callbacks fire on construction; equal values do not notify. Keybind activation is separate from binding value changes.

Colors use `{Hex = "9A8CFF", Alpha = 1}`; Alpha is **opacity**. Keybinds use `{Key = Enum.KeyCode.P, Mode = "Toggle"}`; string names and MouseButton1/2/3 also work. Escape cancels capture, Backspace clears. Use unique `Id` values for settings you want saved.

## Themes & configs

```lua
Window.Theme:Preset("Mint") -- Violet, Ocean, Mint, Rose, Ember, Slate
Window.Theme:Set({Accent = "9A8CFF", Scale = 1, ReducedMotion = false})

local Profiles = Window:CreateProfiles({Application = "MyApp", Project = "Default"})
Profiles:Save("Default")
Profiles:Load("Default")
```

The example includes Appearance and Configs pages. Configs use optional host filesystem functions when available; otherwise they remain in session memory. Clipboard is optional. `Window:Destroy()` unloads the window and its handlers. Insert hides/shows the menu by default.

This is a **Roblox** library. Its `.lua` files use Lua 5.1-compatible syntax, but displaying the interface requires Roblox client APIs. Studio and HTTP-loading entry paths were exercised with API doubles; native rendering and individual executor environments still require runtime testing. The remote examples become available after these files are pushed to GitHub.

MIT licensed. Original implementation and bundled line icons; visual inspiration from CompKiller, Dummy UI, MacLib, Millenium, and Monolith. No reference-library code or assets are included.
