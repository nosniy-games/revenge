# Profiles and persistence

```lua
local profiles = window:CreateProfiles({Application="MyApp",Project="Editor"})
profiles:Save("Default")
profiles:Load("Default")
local json = profiles:Export()
local issues = profiles:Import(json, true) -- silent
profiles:Save("Default", true) -- explicit overwrite
profiles:Rename("Default","Working")
profiles:SetAutoload("Working")
profiles:SetAutosave("Working")
```

`List()` returns sorted names. `Delete(name)` removes a profile. `SetAutoload(nil)` disables startup loading; call `Autoload(silent?)` after constructing all controls. It returns false if no autoload is configured. `SetAutosave(nil)` disables debounced saving. Autosave defaults to 0.75 seconds (`Debounce` overrides it) and stops with a toast if writing fails. Use `BindControls()` after adding new persistent controls to bind autosave to them. The showcase does this after building its UI.

`BuildPanel(tab)` creates a full profile interface: names, overwrite/delete confirmation, rename, load, autosave/autoload, import/export. It catches storage errors and reports them. Lower-level methods throw errors so callers can choose their own feedback; wrap operations in pcall when integrating. A missing, malformed, incompatible, or oversized autoload is skipped by the showcase with a notification.

Names and application/project namespaces accept 1–64 letters, numbers, spaces, hyphens or underscores. Slashes and path traversal are rejected. `__autoload` is reserved for metadata. Names are case-sensitive in session memory; the storage filesystem may have different case semantics.

## Storage

Studio defaults to in-memory profiles for the current profiles-manager session. Optional host filesystem capabilities store JSON under `RevengeProfiles/<Application>/<Project>/`. Missing capabilities or failed folder setup fall back to memory. A complete filesystem is required; a read-only/partial host preserves the UI but does not enable file storage. Do not assume session memory persists after unload.

A custom Adapter has four functions, called without self:

```lua
local profiles = window:CreateProfiles({
    Application="MyApp", Project="Editor",
    Adapter={
        Read=function(name) return records[name] end, -- JSON or nil
        Write=function(name,json) records[name]=json end,
        Delete=function(name) records[name]=nil end,
        List=function()
            local names={}
            for name in pairs(records) do table.insert(names,name) end
            return names
        end,
    },
})
```

Adapters must preserve complete strings and report failures by raising errors. Network-backed adapters should manage authorization and durability in the owning application. Client code must not contain server secrets. `Persistent` indicates an external adapter is connected; it does not guarantee that a custom adapter is durable. The focused adapter example intentionally uses memory.

Default filesystem writes are direct file writes, not atomic transactions. Rename writes the destination before deleting the source; an I/O failure can leave both profiles. Recover by selecting the complete profile and deleting the extra copy. Autosave cannot guarantee a flush if the host terminates abruptly; Save explicitly for critical settings.

## Schema

```json
{
  "Version": 1,
  "Application": "MyApp",
  "Project": "Editor",
  "Values": {
    "preview.enabled": {"Kind":"Toggle","Value":false},
    "preview.color": {"Kind":"ColorPicker","Value":{"Hex":"9A8CFF","Alpha":0.5}},
    "preview.bind": {"Kind":"Keybind","Value":{"Key":"P","Mode":"Hold"}}
  },
  "Theme": {"Accent":"9A8CFF"}
}
```

Export includes the complete theme, not only the partial example above. Only explicit persistent Ids are saved. False, zero, empty strings and empty selections are preserved. Transient visibility, positions, selected tabs, popup state, recent colors and keybind activation are excluded. Functions and Instances are not serializable profile values.

Import accepts at most 1 MiB of JSON, checks Version/namespaces/record kinds/theme/values, then applies all validated control values silently before notifying changed controls in sorted Id order. Callbacks therefore observe the complete imported state. `Import(json,true)` / `Load(name,true)` suppress control callbacks; theme subscribers still run. Invalid records reject the import before state mutation. Unknown/obsolete Ids are skipped and reported as returned issue strings. Removed dropdown options are filtered (single selections clear); numeric values normalize to current bounds/steps.

Only Version 1 is supported. There is no automatic migration of other schemas; write a deliberate application migration before import. Keep Validators pure, so validation itself does not mutate application state.
