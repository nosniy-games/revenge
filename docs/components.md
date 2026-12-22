# Components

Each constructor is `section:AddName(options)`. All use the common lifecycle in the API guide.

| Constructor | Value / important options | Additional methods |
| --- | --- | --- |
| AddButton | Text/Icon, Style (`Normal`, `Accent`, `Destructive`), Width, Loading, Confirm, OnClick (or Callback) | SetLoading(boolean) |
| AddToggle | Boolean, default false | Inline attachments supported |
| AddCheckbox | Boolean, default false | Same state contract as toggle |
| AddRadio | String, Options array | Full-width radio rows |
| AddSegmented | String, Options array | Horizontal; reflows vertically on narrow rows |
| AddSlider | Number; Min=0, Max=100, Step=1, Unit | Editable number, arrows when knob selected |
| AddRange | `{low, high}`; same bounds/step | Editable `low, high`, two drag handles |
| AddTextbox | String; Placeholder, Multiline, MaxLength=4096, Live, Validate, OnSubmit | Validation message below field |
| AddDropdown | String or ordered string array; Options, Multi | SetOptions(array) |
| AddColorPicker | `{Hex="9A8CFF", Alpha=1}`; Presets | HEX/RGB, HSV, opacity, recents |
| AddKeybind | `{Key="P", Mode="Toggle"}`; OnActivated | OnActivated(fn), SetActive(boolean), GetConflicts() |
| AddLabel | Label | SetLabel(text) |
| AddParagraph | Label, Text | SetText(text) |
| AddDivider | Optional common config | Decorative separator |
| AddCode | Label, Text | SetText(text), optional clipboard Copy |
| AddProgress | Number 0–1 | SetValue(progress) |
| AddSpinner | Label | Destroy to stop; reduced motion freezes rotation |
| AddImage | Image asset string, Height=120, AspectRatio, Fallback | SetImage(asset) |
| AddTable | Columns string array, Rows array of arrays, Height=170 | SetRows(rows), GetValue() selected row |

## Values and validation

```lua
local range = section:AddRange({Label="Window", Min=0, Max=100, Step=0.5, Default={20,80}})
local text = section:AddTextbox({
    Label="Name", Default="Untitled",
    Validate=function(value)
        return #value >= 3, "Use at least three characters"
    end,
    OnSubmit=function(value) print("Submitted",value) end,
})
```

Numbers must be finite; slider values clamp to bounds and snap to steps anchored at Min. Range handles normalize into ascending order. Progress rejects values outside 0–1. Text validates on focus loss by default. `Live=true` validates on each edit. Rejected text stays visible with an error while the stored value remains unchanged. Enter invokes OnSubmit after successful validation. Multiline editing uses normal Roblox TextBox behavior; focus loss still commits.

Options must be unique strings. Multi-selection order always follows Options order; duplicate selections normalize away. Empty string means an unselected single dropdown; `{}` means an empty multi-selection. `SetOptions` retains still-valid selections, drops removed values, notifies only if selection changes, and dismisses the open popup. Search, clear and multi-select-all actions are built in. Radio/segments use a fixed Options list; recreate them to change the list.

Color Alpha is **opacity**: 0 invisible, 1 opaque. Convert to Roblox transparency with `1 - value.Alpha`. HEX is six digits, with an optional leading # accepted on input, uppercase without # returned. RGB entry is `0–255, 0–255, 0–255`. Copy exports HEX; paste into the HEX/RGB field normally. Recents are session-only and added with **Use color**; they keep the six most recently chosen HEX colors, without alpha.

Key names use Roblox KeyCode names or MouseButton1/2/3; `None` is unbound. Click to capture, Escape to cancel, Backspace/Delete to clear. Mode cycles Toggle → Hold → Always. OnChanged reports binding/mode configuration; OnActivated reports active/inactive transitions. Always activates at construction. A `!` shows another control or the menu using the same key. `GetConflicts()` returns persistent/internal control Ids and/or `window.menu`.

Table columns use equal widths, truncate long cells, sort by clicking headers, and filter by text across all cells. Numeric columns sort numerically; other values sort as strings. SetRows copies input rows; selection does not automatically follow row deletion. Empty rows show an empty-state label.

## Inline composition

```lua
local enabled = section:AddToggle({Id="preview", Label="Preview", Default=true})
enabled:AttachColor({Id="preview.color",Default={Hex="9A8CFF",Alpha=0.75}})
enabled:AttachKeybind({Id="preview.key",Default={Key="P",Mode="Hold"}})
enabled:AttachSettings(function(frame,scope)
    window.UI:Text(frame,"Extra settings",nil,nil,scope)
end)
```

Attachment widths are reserved before label wrapping; narrow rows place the controls below the label. Disabling the parent disables its child color and keybind controls. An attachment's label remains useful in global search and configuration diagnostics. Attachments wrap onto additional lines when their combined width exceeds the panel. For the clearest touch layout, keep only a few attachments per row.

The showcase demonstrates every constructor. Focused subscription and adapter examples live under `examples/advanced/`.
