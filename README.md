# Revenge

A self-contained Roblox Luau interface library: compact dark surfaces, violet accents, responsive columns, inline attachments, live themes, and named profiles. Original UI code; no framework, build step, or icon download.

Repository: [nosniy-games/revenge](https://github.com/nosniy-games/revenge)

Exactly three files:

| File | Purpose |
| --- | --- |
| `library.lua` | Complete library; returns the Revenge API. |
| `example.lua` | Interactive showcase of every public component and method. |
| `README.md` | Setup, API, coverage, limitations, and MIT license. |

## Start in Studio

1. In **StarterPlayer → StarterPlayerScripts**, create a **ModuleScript** named **library**. Paste the contents of `library.lua` into it.
2. Create a **LocalScript** beside it. Paste this quickstart, or paste the complete `example.lua` showcase instead.
3. Press **Play**. This is client UI; a server Script cannot display it for a local player.

```lua
local Revenge = require(script.Parent:WaitForChild("library"))
local window = Revenge:CreateWindow({
    Title = "Revenge",
    Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"),
})
local tab = window:CreateTab({ Name = "Home" })
local section = tab:CreateSection({ Name = "Preview" })
section:AddToggle({
    Id = "preview.enabled",
    Label = "Enable preview",
    Default = false,
    Callback = function(value, source)
        window:SetStatus(tostring(value) .. " / " .. source)
    end,
})
```

**Insert** toggles the most recently interacted-with window. Drag the titlebar, resize from the bottom-right corner, minimize with **−**, and hide with **×**. Hiding does not destroy the window. The titlebar **≡** switches the navigation rail. The showcase Settings tab includes an independent window with show/hide/minimize/restore actions.

### Optional HTTP loading

Only runtimes that explicitly provide both `loadstring` and permission to call `game:HttpGet` can use this form. Standard Studio LocalScripts use the ModuleScript setup above. No universal runtime compatibility is claimed.

```lua
local Revenge = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/nosniy-games/revenge/main/library.lua"
))()
local window = Revenge:CreateWindow({ Title = "Revenge" })
window:CreateTab({ Name = "Home" }):CreateSection({ Name = "Hello" })
    :AddLabel({ Label = "Ready" })
```

The full showcase supports the same optional environment:

```lua
loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/nosniy-games/revenge/main/example.lua"
))()
```

There is one loading block in the example. It first looks for a sibling `library` ModuleScript and otherwise attempts the capability-dependent HTTP route. The library itself never fetches code.

## Explore the showcase

| Tab | What to try |
| --- | --- |
| Overview | Resize/recolor the sample card, edit its caption, try all three attachments on one row, disconnect the change observer. |
| Components | Action variants, toggles, checkbox, radio, segmented selector, single/multi dropdowns, disabled/loading/empty states. |
| Components → Inputs | Integer/decimal/range values, direct numeric editing, validation, color/opacity, keybind modes/conflicts, text and code. |
| Components → Data | Search/sort/select/filter project rows, empty state, progress, spinner, fit/crop images and missing-image fallback. |
| Components → Overlays | Semantic notifications, action/duration/progress, confirmations, modals, context menu, anchored popover, live restyling. |
| Layouts | One/two columns, collapsible section/sidebar, long label, dynamic label/visibility, destroy/recreate a component. |
| Appearance | All appearance tokens, presets, defaults, font, scale, density, motion, transparency, blur. |
| Profiles | Memory availability, save/load/overwrite/rename/delete, JSON, autosave, explicit autoload, malformed JSON example. |
| Settings | Silent/normal updates, clipboard availability, footer, watermark, active keybinds, menu key, independent windows, unload/recreate. |

The preview is benign GUI content. No gameplay changes, remote interception, or special runtime facilities are needed to render the library.

## API conventions

Use colon syntax for all methods. Unless specified otherwise, methods return nothing. Methods and options are case-sensitive. Options are ordinary tables. Luau exports include `WindowOptions`, `CommonOptions`, `Control`, `TabHandle`, `SectionHandle`, `WindowHandle`, `ProfileHandle`, `PopupHandle`, `NotificationHandle`, `ColorValue`, `Binding`, `RangeValue`, `ChangeSource`, `Storage`, and `Subscription`.

`Revenge.Version` is the version string (`"1.0.0"`). Public methods are the methods documented below; fields and methods beginning with `_`, instance internals, and implementation tables are not API. `GetElement()` is the supported escape hatch for custom child GUI content and anchors; do not rename or reparent the control's root.

### Values and callbacks

| Operation | Behavior |
| --- | --- |
| Construction | Valid default values are installed silently. Application `Callback` and change observers do not run. |
| User edit | Validate; store only a changed value; call `Callback(value, "user")`, then `OnChanged` observers. |
| `SetValue(value)` | Same validation; emit with source `"programmatic"`. |
| `SetValue(value, true)` | Update stored value and control visuals; suppress application callbacks/observers. Application preview content is therefore not updated by those callbacks. |
| Same normalized value | No callback or observer event. |
| Invalid value | Return `false, error`; keep previous value and show a validation error. |
| Profile load | Validate first; apply all accepted values silently; notify changed IDs in sorted order with source `"profile"`, unless the load is silent. |
| Recursive callback update | State may update, but nested callback emission is suppressed to prevent recursion. |

Values passed to callbacks and returned by `GetValue` are copied tables where appropriate. `false`, `0`, `""`, and `{}` are preserved. User callback errors are caught and reported with a `[Revenge callback]` warning. Configuration errors such as duplicate IDs and invalid theme tokens raise useful errors.

`OnTriggered(active)` is the separate keybind activation callback. It responds to an activation transition rather than a binding value edit. Construction and silent binding value changes suppress it. Destroying an active binding releases it with `false`.

### Shared component options

| Option | Default | Meaning |
| --- | --- | --- |
| `Id: string?` | none | Unique within a window. Gives a value-bearing control profile persistence. Duplicate/nonempty-invalid IDs raise an error. Transient popup controls are excluded from profiles. |
| `Label: string` | component kind | Visible label and search text. Long row labels truncate; use a `Tooltip` for a full explanation. |
| `Default` | component-specific | Initial value; see component table. |
| `Callback: function?` | none | Value controls: `(value, source)`; buttons: no arguments. |
| `Disabled: boolean` | false | Suppresses normal interaction and dims text. |
| `Visible: boolean` | true | Includes/excludes the row from layout. |
| `Tooltip: string?` | none | Delayed hover explanation. Touch users should receive essential instructions in a paragraph or label as well. |

Give persistent IDs to application values rather than action buttons, labels, or decorative content. Use stable IDs across versions of your application.

## Window and navigation

### `Revenge:CreateWindow(options?) → WindowHandle`

| Option | Default | Details |
| --- | --- | --- |
| `Title`, `Subtitle` | `"Revenge"`, version caption | Titlebar text. |
| `Parent: Instance?` | LocalPlayer's PlayerGui | Explicit GUI parent; client execution required when omitted. |
| `Width`, `Height` | 820, 560 | Logical pixels; requested size is clamped to the viewport. Minimum requested size is 340×260, reduced for smaller viewports. |
| `MenuKey: Enum.KeyCode` | Insert | Toggles the active window when not typing/capturing. |
| `User`, `Status` | `"@Revenge"`, `"Ready"` | Footer details. |
| `Namespace`, `Project` | `"Revenge"`, `"Default"` | Profile storage isolation. |
| `Theme: table?` | default tokens | Initial partial theme override. |
| `Storage: Storage?` | session memory | Application-supplied `Read(key)` / `Write(key, json)` adapter. |
| `Autoload: string?` | none | Configures a profile name; call `GetProfiles():Autoload()` after creating all persistent controls. |

Each window owns its UI, input connections, tasks, tween handles, keybinds, and popup. Multiple windows can be created from the same returned module.

| Method / signature | Parameters, defaults, and result | Small usage example |
| --- | --- | --- |
| `window:CreateTab(options) → TabHandle` | `Name="Tab"`, `Columns=2`. Adds sidebar navigation; first tab opens automatically. | `window:CreateTab({ Name="Home" })` |
| `window:AddCategory(name)` | String heading inserted at the current sidebar position; headings hide in the rail. | `window:AddCategory("Tools")` |
| `window:SetVisible(visible)` | Boolean; hiding closes popups and releases dragging. | `window:SetVisible(false)` |
| `window:SetMinimized(minimized)` | Boolean; keeps the 44px titlebar for restoration. | `window:SetMinimized(true)` |
| `window:SetSidebarCollapsed(collapsed)` | Boolean; narrow windows independently enforce the rail. | `window:SetSidebarCollapsed(true)` |
| `window:SetMenuKey(key)` | `Enum.KeyCode`; refreshes keybind conflict indications. | `window:SetMenuKey(Enum.KeyCode.F7)` |
| `window:SetStatus(text)` | Footer status string. | `window:SetStatus("Saved")` |
| `window:SetUser(text)` | Footer user string. | `window:SetUser("@Studio")` |
| `window:SetWatermark(text, visible?)` | String; `visible=true` unless explicitly false. | `window:SetWatermark("My app", true)` |
| `window:SetKeybindPanel(visible)` | Boolean; shows active, enabled binds. | `window:SetKeybindPanel(true)` |
| `window:Search(query) → {Control}` | Case-insensitive literal search of labels/IDs; opens clickable results. Empty string clears search results. | `window:Search("preview")` |
| `window:Destroy()` | Idempotent unload; disposes all owned UI, popup, notifications, listeners, tasks, tweens and optional blur. | `window:Destroy()` |
| `tab:Select()` | Opens tab or secondary tab and selects its parent navigation. | `tab:Select()` |
| `tab:CreateSubTab(options) → TabHandle` | `Name` string, `Columns=2`. One secondary level; nesting it again is rejected. Parent tab remains usable. | `tab:CreateSubTab({ Name="Inputs" })` |
| `tab:SetColumns(count)` | `1` or `2`; narrow viewports stack sections in creation order regardless. | `tab:SetColumns(1)` |
| `tab:CreateSection(options) → SectionHandle` | `Name="Section"`, `Column` alternates 1/2, `Collapsed=false`. | `tab:CreateSection({ Name="Preview", Column=1 })` |
| `section:SetCollapsed(collapsed)` | Boolean; the header also toggles collapse. | `section:SetCollapsed(true)` |

Search result selection opens the owning tab, expands its section, scrolls to the row, and highlights it briefly. Hidden controls and transient popup content are excluded. Keyboard traversal uses visible, enabled buttons and text fields; selection has a visible border. Sliders also accept Left/Right, with Shift editing the first range handle. Native keyboard text editing remains available.

## Components

Each `section:Add…(options)` below returns a `Control`. Shared options apply unless the row is decorative. For a one-line example, use `section:AddToggle({ Label="Enabled", Default=true })`; replace the constructor and options using this table.

| Constructor / signature | Extra options and defaults | Value, callback, and usage |
| --- | --- | --- |
| `section:AddButton(o)` | `Variant="standard"`: `standard`, `accent`, `destructive`, `icon`. `Icon="+"` for icon variant; supply a text/line glyph, not an asset requirement. `Loading=false`. `Confirm=false` or confirmation text. | Action `Callback()`; no stored value. `section:AddButton({Label="Save",Variant="accent",Callback=save})`. |
| `section:AddToggle(o)` | `Default=false`. | Boolean; `section:AddToggle({Label="Enabled",Default=true})`. |
| `section:AddCheckbox(o)` | `Default=false`. | Boolean; `section:AddCheckbox({Label="Remember"})`. |
| `section:AddRadio(o)` | `Options={}`, `Default=""`. | One option string, or empty selection. `section:AddRadio({Label="Align",Options={"Left","Right"},Default="Left"})`. |
| `section:AddSegmented(o)` | `Options={}`, `Default=""`. Keep a small number of short options. | One option string. `section:AddSegmented({Label="Mode",Options={"Soft","Square"}})`. |
| `section:AddSlider(o)` | `Min=0`, `Max=100`, `Step=1`, `Default=Min`, `Unit=""`. Bounds/step finite; Min < Max; Step > 0. | Number; clamped and snapped relative to Min. `section:AddSlider({Label="Size",Min=10,Max=20,Step=0.5,Default=12,Unit="pt"})`. Editable numeric field. |
| `section:AddRangeSlider(o)` | Same numeric options; `Default={Min,Max}`. | `{lower,upper}`; inverted inputs rejected. Drag nearest handle; editable `lower : upper` field. `section:AddRangeSlider({Label="Range",Default={20,80}})`. |
| `section:AddTextbox(o)` | `Default=""`, `Placeholder="Enter text…"`, `Multiline=false`, `MaxLength=20000` bytes, `Validate=function(text) → boolean, error?`, `OnSubmit=function(text)`. | String committed on focus loss. Enter also invokes `OnSubmit` after successful validation. Multiline uses native newline editing. `section:AddTextbox({Label="Name",Default="Revenge"})`. |
| `section:AddDropdown(o)` | `Options={}`, `Multi=false`, `Default=""` or `{}` for multi. | String or ordered string array. Popup has search, scrolling, clear, multi select-all and empty state. Multi values follow option order, not click order. `section:AddDropdown({Label="Tags",Multi=true,Options={"A","B"}})`. |
| `section:AddColorPicker(o)` | `Default={Hex="9A8CFF",Alpha=1}`, optional `Presets={hex,…}`. Six recent colors per window. | `{Hex="RRGGBB",Alpha=0..1}`. HEX accepts # and three digits; RGB input accepts `R,G,B` integers 0–255. Hue, saturation/value, opacity, presets, recent colors, copy/paste. `section:AddColorPicker({Label="Tint"})`. |
| `section:AddKeybind(o)` | `Default={Key="None",Mode="toggle"}`, `OnTriggered=function(active)`. | Binding `{Key=string,Mode=string}`; value callback on binding edits, activation callback on state transitions. `section:AddKeybind({Label="Preview",Default={Key="P",Mode="hold"}})`. |
| `section:AddLabel(o)` | `Label` text. | Decorative single line; update via `SetLabel`. `section:AddLabel({Label="Ready"})`. |
| `section:AddParagraph(o)` | `Label` wrapped text, `Height=72`. Choose enough height for your content. | Decorative text. `section:AddParagraph({Label="Instructions",Height=84})`. |
| `section:AddDivider(o?)` | No required options. | Thin section separator. `section:AddDivider()`. |
| `section:AddCode(o)` | `Code=""`, `Height=130`. | Read-only multiline code field with copy action. Styling uses a code font; no syntax highlighting is advertised. `section:AddCode({Code="print(1)"})`. |
| `section:AddProgress(o)` | `Default=0`. | Number clamped to 0..1; label shows percent. `section:AddProgress({Label="Ready",Default=0.4})`. |
| `section:AddSpinner(o)` | `Label` text. | Owned tween animation; stops with reduced motion / zero Animation. No value. `section:AddSpinner({Label="Preparing"})`. |
| `section:AddImage(o)` | `Image=""`, `Height=140`, `Crop=false`, optional `AspectRatio`, `Fallback="Image unavailable"`. | Fit by default; optional crop/aspect constraint. Text fallback while unavailable/not loaded. `section:AddImage({Image="rbxassetid://YOUR_AUTHORIZED_ID",AspectRatio=16/9})`. |
| `section:AddTable(o)` | `Columns={"Name","Value"}`, `Rows={}`, `Height=260`, `Default=""`. Rows are arrays of printable string/number cells; first cell is a unique stable ID. | Selected first-cell ID as a string. Search all cells; click a header to toggle numeric/string sort. `section:AddTable({Columns={"Name","Count"},Rows={{"Atlas",7}}})`. |

Options lists must contain unique strings. Empty selections are represented as `""` / `{}`. `SetOptions` removes values that no longer exist; `SetRows` clears a missing selected row. Empty controls display an explanation.

### Color alpha

Public alpha is **opacity**: `0` invisible, `1` opaque. For your own Roblox GUI content use:

```lua
Callback = function(value)
    preview.BackgroundColor3 = Color3.fromHex(value.Hex)
    preview.BackgroundTransparency = 1 - value.Alpha
end
```

The color-picker swatch uses the same conversion. Alpha is independent of the window surface transparency setting.

### Keybind behavior

| Mode | Activation |
| --- | --- |
| `toggle` | Matching input toggles active state. |
| `hold` | Matching press activates; matching release deactivates, even if focus changed while held. |
| `always` | Active while enabled, independent of a key. |

Tap/click a binding for **Rebind**, the three modes, and **Clear**. Right-click also offers mode actions. After choosing Rebind, Escape cancels, Backspace/Delete clears, and the next supported keyboard or MouseButton1/2/3 input sets the key. Modes and clear are accessible without right-click. Key capture and typing suppress other shortcuts. Popups suppress new activation; existing hold releases still work. Conflicts with another binding or the menu key show a warning **!**. Conflict indication does not silently change another binding.

### Control methods

| Method / signature | Behavior and return | Small usage example |
| --- | --- | --- |
| `control:SetValue(value, silent?, source?) → boolean, error?` | Value-bearing controls only. `silent=false`, source `"programmatic"`; optional source is `"user"`, `"programmatic"`, or `"profile"`. See callback rules. | `toggle:SetValue(true, true)` |
| `control:GetValue() → any` | Defensive copy of current value; decorative/action controls return nil. | `local enabled = toggle:GetValue()` |
| `control:GetElement() → GuiObject` | Control root for custom children/overlay anchoring. Root stays owned by the library. | `local anchor = button:GetElement()` |
| `control:SetDisabled(disabled)` | Boolean; blocks row interaction; active binding is released when disabled. | `toggle:SetDisabled(true)` |
| `control:SetVisible(visible)` | Boolean; updates layout participation. | `label:SetVisible(false)` |
| `control:SetLabel(text)` | Updates row/action text and future search matches. | `label:SetLabel("Saved")` |
| `control:OnChanged(fn) → Subscription` | Subscribe to `(value, source)`; no initial call. Value changes only. | `local sub = toggle:OnChanged(function(v) print(v) end)` |
| `subscription:Disconnect()` | Idempotently removes that observer. | `sub:Disconnect()` |
| `control:SetOptions(options)` | Dropdown, Radio, Segmented only; unique string array. Reconciles missing selections. | `dropdown:SetOptions({"A","C"})` |
| `control:SetRows(rows)` | Table only; row arrays with unique first-column IDs. Rebuilds visible rows and validates current selection. | `tableControl:SetRows({{"Atlas",8}})` |
| `control:SetLoading(loading)` | Boolean. Blocks interaction; buttons show "Working…". | `button:SetLoading(true)` |
| `control:SetError(message?)` | Shows inline validation/application error; nil clears it. | `textbox:SetError("Name required")` |
| `control:AddKeybind(options) → Control` | Inline keybind using the same options/semantics as AddKeybind. | `toggle:AddKeybind({Label="Shortcut"})` |
| `control:AddColorPicker(options) → Control` | Inline color swatch with full picker. | `toggle:AddColorPicker({Label="Tint"})` |
| `control:AddSettings(build) → Control` | Inline settings action. `build(section)` runs when opened; controls are transient. | `toggle:AddSettings(function(s) s:AddLabel({Label="Settings"}) end)` |
| `control:Destroy()` | Idempotently removes the control, ID, observers, owned input work, and attachments. | `temporary:Destroy()` |

Inline attachments are intended for compact row controls such as toggles/checkboxes. They may be combined on a row. The row reserves their width and stacks the attachments below the label if space is tight. Attachments cannot themselves own attachments. A parent disabled state blocks its row and attachments. Use the individual returned attachment handles for values and observers.

## Overlays and notifications

Only one popup is open per window. Opening another disposes the previous one. Popups live above scrolling content, are clamped to the viewport, scroll when needed, and close on Escape/outside input. Close paths restore the previous selected object when it still exists. Moving/resizing the window or viewport closes anchored popups. Dragging owns pointer updates until release, temporarily suspends tab scrolling, and is released on destruction.

| Method / signature | Options, defaults, and result | Small usage example |
| --- | --- | --- |
| `window:ClosePopup()` | Closes the window's current popup and releases its owned work. | `window:ClosePopup()` |
| `window:Confirm(o)` | `Title="Confirm"`, `Text="Continue?"`, `ConfirmText="Confirm"`, `Callback(confirmed)`. Explicit confirm/cancel calls true/false; Escape/outside dismiss does not call it. | `window:Confirm({Text="Reset?",Callback=function(yes) if yes then reset() end end})` |
| `window:Modal(o) → PopupHandle` | `Title="Details"`, `Text=""`, `Width=360`, `Height=260`, optional `Build(section)`. Modal backdrop blocks underlying UI. | `local modal = window:Modal({Title="About",Text="Hello"})` |
| `window:Popover(anchor, o) → PopupHandle` | GuiObject anchor. `Title="Settings"`, `Width=280`, `Height=260`, optional `Build(section)`. | `window:Popover(button:GetElement(),{Build=function(s) s:AddLabel({Label="Hi"}) end})` |
| `popup:Close()` | Closes only the popup that returned this handle; stale handles do nothing. | `modal:Close()` |
| `window:ContextMenu(o)` | Optional `Anchor`; otherwise centered. `Title="Actions"`, `Items={{Label,Callback,Disabled?},…}`. Selected action closes before callback. | `window:ContextMenu({Items={{Label="Save",Callback=save}}})` |
| `window:Notify(o) → NotificationHandle` | `Title="Notification"`, `Text=""`, `Type="info"` (`info/success/warning/error`), `Duration=4` seconds (`0` indefinite), optional `Progress=0..1`, optional `Action={Label,Callback}`. Five notices maximum; oldest is dismissed. | `local n = window:Notify({Title="Saved",Type="success"})` |
| `notification:SetProgress(value)` | Finite number clamped to 0..1. For manually driven progress, construct with `Progress` to disable the countdown fill. | `n:SetProgress(0.8)` |
| `notification:Dismiss()` | Idempotently disposes notification UI/timer/tween/action listeners. | `n:Dismiss()` |

Popup `Build` callbacks receive a Section with the same component constructors. Persistent IDs created there are temporary and removed at close. Do not use a popup build to hold application state that must survive dismissal.

## Themes

| Method / signature | Behavior | Small usage example |
| --- | --- | --- |
| `window:GetTheme() → table` | Copied current token map. | `local accent = window:GetTheme().Accent` |
| `window:SetTheme(changes)` | Validated partial override; updates existing controls and open overlays. Invalid input raises before applying. | `window:SetTheme({Accent="72B9F8",Scale=1.1})` |
| `window:GetThemePresets() → {string}` | Ordered names: Violet, Ocean, Sage, Rose, Graphite. | `local names = window:GetThemePresets()` |
| `window:ApplyTheme(name)` | Resets to defaults plus the selected coherent preset. | `window:ApplyTheme("Sage")` |
| `window:ResetTheme()` | Restores the full default token set. | `window:ResetTheme()` |
| `window:CreateAppearancePanel(tab) → SectionHandle` | Ready-made controls for presets and editable appearance tokens; reset action. | `window:CreateAppearancePanel(appearanceTab)` |

| Token | Default | Valid values |
| --- | --- | --- |
| `Window` / `Sidebar` | `101115` / `0C0D11` | HEX string or Color3; normalized to six-digit HEX. |
| `Section` / `Control` | `17181E` / `1D1F27` | HEX / Color3. |
| `Border` | `292C36` | HEX / Color3. |
| `Text` / `Secondary` / `Muted` | `ECEEF4` / `A0A5B5` / `737A8B` | HEX / Color3. |
| `Accent` | `9A8CFF` | HEX / Color3. |
| `Danger` / `Success` / `Warning` | `F07586` / `70CBA5` / `E9BB70` | HEX / Color3; semantic feedback colors. |
| `Font` | `Gotham` | `Gotham`, `SourceSans`, `Code`. |
| `Scale` | 1 | 0.65–1.5; scales layout and pointer coordinate conversion. |
| `Density` | 1 | 0.85–1.25; adjusts component row height. |
| `Animation` | 0.15 | 0–0.3 seconds; zero disables transitions/spinner motion. Roblox Reduced Motion also disables these animations. |
| `Transparency` | 0 | 0–0.35 Roblox surface transparency. Independent of color opacity. |
| `Blur` | 0 | 0–24; creates an owned Lighting BlurEffect only when enabled. |

Appearance controls synchronize with live token changes. Semantic colors can be edited with SetTheme. Code blocks retain the code font initially; changing the global Font also restyles text fields. Your custom preview GUI content is application-owned; update its colors in your own callback as the showcase does.

## Profiles and storage

### `window:GetProfiles() → ProfileHandle`

The default storage is functional **session memory**, shared by windows using the same module instance, Namespace and Project. It survives destroying/recreating a window within that module session. It is not disk persistence. The ready-made panel explains availability visibly.

`Storage` is optional and application-supplied:

```lua
local adapter = {
    Read = function(key)
        return appStorage[key] -- string JSON or nil; use your own authorized client bridge
    end,
    Write = function(key, json)
        appStorage[key] = json
    end,
}
local window = Revenge:CreateWindow({
    Namespace = "MyApp", Project = "Editor", Storage = adapter,
})
```

Functions receive no implicit `self`. The storage key is `Revenge/<Namespace>/<Project>`. Implement a trusted adapter for your application; client UI code does not directly use DataStoreService. Optional runtime filesystem availability is reported by `GetCapabilities`; no disk access is attempted automatically. Clipboard and filesystem absence do not block rendering or memory profiles. Adapter failures are reported; current values remain available in session memory. Treat adapters as trusted code and avoid storing secrets in exported profiles.

| Method / signature | Defaults, behavior, and result | Small usage example |
| --- | --- | --- |
| `profiles:List() → {string}` | Sorted profile names. | `local names = profiles:List()` |
| `profiles:Save(name, overwrite?) → boolean, error?` | Captures persistent values and full theme. `overwrite=false`; an existing name opens confirmation and returns false with explanation. Explicit `true` skips the prompt. | `profiles:Save("Studio")` |
| `profiles:Load(name, silent?) → boolean, warningsOrError?` | `silent=false`. On success second result is a warnings array; on failure an error string. Invalid individual values and unknown IDs are skipped with warnings; invalid theme aborts before applying. | `local ok, warnings = profiles:Load("Studio")` |
| `profiles:Rename(old, new) → boolean, error?` | No overwrite; updates configured autoload/autosave names. | `profiles:Rename("Studio","Editing")` |
| `profiles:Delete(name, confirmed?) → boolean, error?` | `confirmed=false`; opens delete confirmation. Explicit true deletes immediately; unsets matching autosave/autoload. | `profiles:Delete("Editing")` |
| `profiles:Export(name?) → string?, error?` | One profile if named, otherwise all profiles; versioned JSON. | `local json = profiles:Export()` |
| `profiles:Import(json, overwrite?) → boolean, error?` | `overwrite=false`. Validates schema, namespace/project, records, known values and theme tokens before merging. Duplicate names require explicit overwrite. Up to 1 MiB input and 100 profiles. | `profiles:Import(json, true)` |
| `profiles:SetAutosave(name?, seconds?)` | nil disables; debounce defaults to 0.6s, minimum 0.1s. Changed non-silent persistent values schedule saving to this name; profile loads do not recursively autosave. | `profiles:SetAutosave("Studio",0.6)` |
| `profiles:SetAutoload(name?)` | Configures a name for this window; nil disables. Configuration itself does not load anything. | `profiles:SetAutoload("Studio")` |
| `profiles:Autoload(silent?) → boolean, warningsOrError?` | Explicitly loads configured name. Call after all IDs exist. | `profiles:Autoload()` |
| `window:CreateProfilesPanel(tab) → SectionHandle` | Ready-made named profile, JSON, autosave and autoload controls with status text. | `window:CreateProfilesPanel(profileTab)` |

Profile names are 1–64 printable bytes. Namespaces/projects are 1–64 printable bytes without `/`; choose them in your application and keep them stable. Autosave/autoload configuration is per window; pass `Autoload` or call `SetAutoload` on each new window when needed. Autosave is triggered by changed persistent control values, not by standalone theme edits; use Save after theme-only changes.

Schema 1:

```json
{
  "Schema": 1,
  "Namespace": "MyApp",
  "Project": "Editor",
  "Profiles": {
    "Studio": {
      "Values": {
        "preview.enabled": false,
        "preview.size": 0,
        "preview.caption": "",
        "preview.tags": []
      },
      "Theme": { "Accent": "9A8CFF" }
    }
  }
}
```

Save produces a complete theme map; imported theme records may be partial. Unknown IDs are retained in imported JSON and skipped during load. Missing dropdown options or invalid values retain the current control value and produce load warnings. JSON cannot contain NaN/infinities. Binding activation itself, popup controls, and decorative UI are not serialized.

## Capabilities and clipboard

| Method / signature | Return / behavior | Small usage example |
| --- | --- | --- |
| `window:GetCapabilities() → table` | `Clipboard` / `Paste`: optional functions present; `Filesystem`: optional readfile/writefile present; `Loadstring`: dynamic-code function present; `Persistence`: adapter supplied; `Storage`: readable availability string. Capability presence does not guarantee permission/success. | `local caps = window:GetCapabilities()` |
| `window:Copy(text) → boolean` | Uses optional setclipboard, catches failure; if unavailable, explains manual copy with a notification. | `window:Copy("Hello")` |
| `window:Paste() → string?, error?` | Uses optional getclipboard; returns an explanation when unavailable/failed. Users may paste into text fields manually. | `local text, err = window:Paste()` |

## Public API and feature coverage

The following is the explicit inventory used to reconcile the implementation, showcase and documentation. Ready-made Appearance/Profiles panels are instantiated in the showcase and their actions are interactive demonstrations.

| Public surface / feature | Showcase section or labeled action |
| --- | --- |
| `Revenge.Version`, `Revenge:CreateWindow` | Startup; Settings → Copy sample text; companion and recovery windows. |
| `window:CreateTab`, `window:AddCategory`, `tab:CreateSubTab`, `tab:CreateSection`, `tab:Select` | Startup navigation; Overview → Explore components; Components secondary tabs. |
| `tab:SetColumns`, `section:SetCollapsed` | Layouts → One column / Two columns / Collapse section / Expand section. |
| `window:SetVisible`, `window:SetMinimized` | Settings → Open independent control window → Hide/Show/Minimize/Restore main. |
| `window:SetSidebarCollapsed` | Layouts → Collapse sidebar to icons / Restore labeled sidebar. |
| `window:SetMenuKey`, `window:SetStatus`, `window:SetUser` | Settings → menu-key buttons / Set user, status, watermark; table/category feedback. |
| `window:SetWatermark`, `window:SetKeybindPanel` | Settings → Watermark / Active-keybind panel. |
| `window:Search` | Overview → Find preview controls; global search field. |
| `window:Destroy` | Settings → Unload main / open recreation window; companion destroy. |
| `section:AddButton` + standard/accent/destructive/icon/disabled/loading/confirmation variants | Components → Actions; Toggle loading / disabled states. |
| `section:AddToggle`, `section:AddCheckbox` | Overview → Enable preview; Components → Show sample caption. |
| `section:AddRadio`, `section:AddSegmented` | Components → Caption alignment / Card style. |
| `section:AddSlider`, `section:AddRangeSlider` + integer/decimal/units/editing/validation | Overview → Preview width; Inputs → Caption size / Accepted range / Validate an inverted range. |
| `section:AddTextbox` + placeholder/validation/submit/multiline | Inputs → Display name / Show validation error / Multiline notes. |
| `section:AddDropdown` + single/multi/search/clear/select-all/dynamic/empty | Components → Sample category / Visible tags / Change available options / Empty dropdown. |
| `section:AddColorPicker` + HSV/alpha/HEX/RGB/presets/recent/copy/paste | Inputs → Caption color; Overview → Preview tint attachment. |
| `section:AddKeybind` + capture/cancel/clear/toggle/hold/always/conflict | Inputs → Hold shortcut / Always active / Conflict example / Set or clear binding; tap binding for modes/capture. |
| `section:AddLabel`, `section:AddParagraph`, `section:AddDivider`, tooltips | Overview → welcome/preview feedback; Layouts → long label; hover Enable preview. |
| `section:AddCode` | Inputs → Code example, manual selection / Copy code. |
| `section:AddProgress`, `section:AddSpinner`, `section:AddImage` + fit/crop/fallback | Data → Feedback & media. |
| `section:AddTable` + search/sort/select/filter/empty | Data → Projects / Filter category / Show empty table state / Restore rows. |
| `control:SetValue`, `control:GetValue` | Components → Read values; Settings → Silent value update / Normal value update; Inputs validation actions. |
| `control:GetElement` | Overview custom preview; Overlays → anchored popover / context menu. |
| `control:SetDisabled`, `control:SetLoading`, `control:SetError` | Components → Toggle loading / disabled states; Inputs → Set / clear explicit error. |
| `control:SetVisible`, `control:SetLabel` | Layouts → Set label / toggle visibility; Settings → Rename / disable preview control. |
| `control:OnChanged`, `subscription:Disconnect` | Overview → Changes observed / Disconnect change observer. |
| `control:SetOptions`, `control:SetRows` | Components → Change available options / Populate empty dropdown; Data filters/empty/restore. |
| `control:AddKeybind`, `control:AddColorPicker`, `control:AddSettings`, combined attachments | Overview → Enable preview has all three; settings popover changes card radius. |
| `control:Destroy` | Layouts → Destroy / recreate component. |
| `window:Notify`, `notification:SetProgress`, `notification:Dismiss` | Overlays → all semantic types / action / persistent progress / set progress / dismiss. |
| `window:Confirm`, `window:Modal`, `window:Popover`, `popup:Close` | Overlays → Confirmation dialog / General modal / Anchored popover, each handle-close action. |
| `window:ContextMenu`, `window:ClosePopup` | Overlays → Open context menu → Close all popups. |
| `window:GetTheme`, `window:GetThemePresets`, `window:SetTheme` | Appearance → Read theme / preset names / Set accent directly. |
| `window:ApplyTheme`, `window:ResetTheme`, `window:CreateAppearancePanel` | Appearance presets / Reset appearance / Reset default theme; Overlays → Restyle an open modal. |
| `window:GetProfiles`, `window:CreateProfilesPanel` | Profiles → instantiated panel and baseline actions. |
| `profiles:List`, `profiles:Save`, `profiles:Load` | Profiles panel → Saved profiles / Save, overwrite / Load selection; baseline and silent load. |
| `profiles:Rename`, `profiles:Delete` + overwrite/delete confirmation | Profiles panel → Rename selection / Delete selection / Save an existing name. |
| `profiles:Export`, `profiles:Import` + malformed/overwrite | Profiles panel → Export JSON / Import JSON / Import and overwrite; Malformed JSON example. |
| `profiles:SetAutosave`, `profiles:SetAutoload`, `profiles:Autoload` | Profiles panel → Autosave to name / Autoload selection / Run autoload. |
| `window:GetCapabilities`, `window:Copy`, `window:Paste` | Settings → availability text / Copy sample text / Paste and report availability. |
| Responsive layout, drag, resize, focus, ownership and lifecycle | Layouts instructions; titlebar/corner; Tab/Shift+Tab; Overlays; Settings companion and unload/recreate. |

## Validation and troubleshooting

Validation status is deliberately limited to checks actually performed:

- Both delivered Lua files parse and compile with the official Luau compiler.
- Headless tests with simulated Roblox APIs verify value/state transitions, validation, profile round trips, opacity conversion, popup disposal, independent windows, and repeated destruction without connection growth.
- The complete example is constructed under the same simulation; safe action and complex-popup sweeps run without callback errors, followed by cleanup checks.
- The three-file inventory and API/example/documentation coverage are checked statically.
- **Roblox Studio is unavailable in the build environment. Actual rendering, engine type checking, touch/keyboard behavior, clipping, asset loading, and in-engine performance remain unverified.** The simulation is not a rendering test. No fabricated screenshots or runtime compatibility claims are included.

| Symptom | Check |
| --- | --- |
| Nothing appears | Use Play with a LocalScript; place the ModuleScript beside it and name it exactly `library`; check the Output window. |
| Menu disappeared | Use the active window's menu key (Insert by default), or the companion's Show main action. × hides; it does not unload. |
| Shortcut does nothing | Finish typing, close a popup, leave binding capture, inspect its mode and conflict warning; click the intended window before its menu key. |
| Values change but custom preview does not | A silent update intentionally suppresses application callbacks; apply a normal update or synchronize application content yourself. |
| Profiles disappear after restarting Roblox | Default memory storage is session-only. Supply a Storage adapter or export JSON. |
| Profile load warns about a dropdown | Options changed; invalid saved selections are skipped, preserving current value. Update the saved profile. |
| JSON import rejected | Schema, Namespace and Project must match. Existing names need deliberate overwrite. Input <=1 MiB; <=100 profiles. |
| Clipboard unavailable | Use text-field selection and your platform's normal copy/paste. Studio does not expose the optional functions. |
| Image fallback remains visible | Verify asset permission/content availability; use your own authorized Image ID. Built-in placeholder paths may differ between engine versions. |
| Dense custom content clips | Adjust Paragraph/Code/Image/Table Height, use short segmented options, fewer attachments or one column. Validate in your target Roblox viewport. |

Use your target client and Studio version to visually inspect the showcase before integrating it into production. This repository is an implemented initial release, with the engine validation limitations above.

## Design references and attribution

The five supplied screenshots were opened and visually inspected before design or implementation. They were used as visual references only; no source code, logos, or screenshot assets are bundled.

| Reference | Exact screenshot | Observed ideas used |
| --- | --- | --- |
| CompKiller | [Screenshot](https://github.com/user-attachments/assets/2e419f51-4305-4be4-955e-ef75be85b183) | Sidebar labels, paired sections, compact right-aligned attachments. |
| Dummy UI | [Screenshot](https://github.com/user-attachments/assets/5a2c887e-a10b-4d8c-82b4-9a651491e0fe) | Rounded action rows, clear text hierarchy, separate numeric input. |
| MacLib | [Screenshot](https://github.com/user-attachments/assets/991cd465-8a61-4753-9fa6-dfd590bc4322) | Section rhythm, two columns, grouped navigation. |
| Millenium | [Screenshot](https://raw.githubusercontent.com/i77lhm/Libraries/main/Images/Millenium.png) | Secondary navigation and multiple attachments per row. |
| Monolith | [Screenshot](https://raw.githubusercontent.com/i77lhm/Libraries/main/Images/monolith.png) | Optional icon rail and aligned compact controls. |

Revenge uses original locally drawn navigation marks and Roblox's built-in fonts. It deliberately avoids the references' bright cyan, tiny dense text, and clipped paragraphs. No third-party UI framework is incorporated.

## MIT License

Copyright (c) 2026 nosniy-games

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
