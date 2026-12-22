# API and lifecycle

Public structural types live in `src/Types.luau`, included as the Types child in the Studio model. Example:

```lua
local module = game:GetService("ReplicatedStorage"):WaitForChild("Revenge")
local Types = require(module.Types)
local Revenge: Types.Library = require(module)
```

The runtime source uses nonstrict Luau internally. The public types and a typed consumer are checked by Luau's analyzer; full Roblox-aware analysis of the internals requires Roblox tooling and is not claimed by the headless checks.

## Window and navigation

| Call | Behavior |
| --- | --- |
| `Revenge:CreateWindow(options?)` | New independent client window |
| `Revenge:BuildAppearance(tab)` | Ready-made theme editor in this tab |
| `window:CreateCategory(name)` | Sidebar category heading |
| `window:CreateTab({Name, Icon?, Description?})` | Sidebar tab; first one is selected |
| `tab:CreateSubTab({Name, Width?})` | Secondary page with independent sections |
| `tab:CreateSection({Name?, Column?})` | Panel; Column is `Left` or `Right` |
| `tab:Select()` | Reveal page, close current popup |
| `tab:SetVisible(boolean)` | Sidebar visibility; selects another visible tab if necessary |
| `section:SetCollapsed(boolean)` | Toggle body, preserve values |
| `section:SetVisible(boolean)` | Hide/reveal panel |
| `window:SetRail(boolean)` | Preferred icon-rail mode; narrow layout can force rail |
| `window:SetVisible(boolean)` | Window visibility; hidden windows can be restored with menu key |
| `window:SetMenuKey(keyName)` | Keyboard enum name, default Insert |
| `window:Minimize(boolean?)` | Set minimized state, or toggle when omitted |
| `window:SetStatus(text)` | Footer text |
| `window:Destroy()` | Release this window and all owned resources; safe to repeat |
| `tab:Destroy()` / `section:Destroy()` | Release descendants and registrations |

Window options: `Title`, `Parent`, `Width` (820), `Height` (560), `Footer`, `MenuKey` (`Insert`), `DisplayOrder` (50), `Theme`, `Capabilities`. Minimum manual resize is 340 × 300; viewport clamping can make the window smaller on very small screens. Coordinates and breakpoints are logical pixels before theme scaling.

Bundled icon names: `home`, `grid`, `layers`, `palette`, `folder`, `settings`. A custom Icon string falls back to text. Fonts lacking a supplied glyph may show a missing-character mark; bundled line icons avoid this.

## Shared component contract

All constructors accept a table. Common fields: `Label`, optional persistent `Id`, `Default`, `Disabled`, `Tooltip`, `Callback`. Action/display controls have specific options described in the component guide. Ids are unique per window; duplicate persistent Ids fail with the Id in the error. Controls without explicit Ids receive transient internal Ids and are excluded from profiles.

- `GetValue()` returns a defensive copy for tables.
- `SetValue(value, silent?)` validates and normalizes; returns whether the value changed. A silent update still redraws the widget.
- `OnChanged(fn)` returns a subscription with `Connected` and `Disconnect()`.
- `SetDisabled(boolean)`, `SetVisible(boolean)`, `SetLabel(text)`, `Tooltip(text)`, `Destroy()`.
- `AttachKeybind(options)`, `AttachColor(options)`, `AttachSettings(render)` add inline controls. Settings render receives `(frame, scope)`.

For value controls, construction never invokes Callback. A changed user/programmatic value invokes it once, synchronously, after state and UI update. Equal values do not notify. Silent writes suppress both Callback and OnChanged. Reentrant SetValue on the same control is ignored while its listeners run. Callback failures are caught and reported through warn, so other listeners remain usable. Listener order is unspecified. Keep callbacks short; spawn separate work for operations that yield. Cross-control feedback loops should use silent writes or application guards.

Button callbacks are actions, only invoked on activation. Keybind value changes and activation state are separate signals; `OnActivated` reports activity. Display-only controls can expose a nil value; use their dedicated setters rather than generic state writes.

## Feedback and overlays

```lua
local toast = window:Notify({
    Title="Saved", Text="Your profile is ready.", Kind="Success", Duration=4,
    Action={Label="Dismiss", Callback=function() print("dismissed") end},
})
toast:SetProgress(0.5)
toast:Destroy()

window:Confirm({Title="Delete?", Text="This removes the profile.", Destructive=true,
    OnConfirm=function() print("confirmed") end})
```

Kinds: `Accent`, `Success`, `Warning`, `Error`. Duration zero keeps a toast until dismissal; five are retained at most. `Modal` accepts the same confirmation options, plus Width/Height and optional `Render(frame, scope)` for custom content. `ConfirmText`, `CancelText`, `OnConfirm`, `OnCancel` are optional. Escape/outside dismissal does not invoke OnCancel; the explicit cancel button does.

`ContextMenu(anchorGui, {{Label, Callback}, ...})` builds an anchored menu. `Popover(anchorGui, render)` opens a custom anchored surface. `ClosePopup()` dismisses it. Use `window.UI` helpers with the supplied scope when rendering custom popup content, or attach your cleanup via `scope:Give(...)`.

One popup per window is allowed; opening another replaces it. Popups sit above scrolling content, clamp to screen edges, dismiss on outside click/Escape, and restore prior selected GUI focus when it still exists. Ordinary toasts do not replace a popup. Hover tooltips are passive and disappear on pointer exit.

`Watermark(text)` returns `{SetText, Destroy}`. `KeybindPanel()` returns a destroyable panel showing active bindings. The window owns their final cleanup.
