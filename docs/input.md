# Input and accessibility

- Mouse: click, drag title bar, drag resize handle, slider knobs/tracks, and picker surfaces.
- Touch: tap controls and drag the same surfaces. The shared drag manager tracks one touch identity so unrelated touches cannot move the active control.
- Keyboard: Tab/Shift+Tab cycles visible selectable controls in the current page or popup; Enter/Space invokes a selected button, Enter focuses a selected textbox. Slider knobs accept Left/Right steps.
- Menu: Insert by default; customizable through SetMenuKey. Normal hotkeys suspend while a TextBox has focus and while capturing a binding. Escape closes a popup or cancels binding capture.
- Keybind capture: accepts keyboard and mouse buttons 1–3; Backspace/Delete clears. Hold bindings release even if input becomes processed or a popup opens before release.

Focus strokes use the accent. Tab navigation follows GUI descendant order, which follows construction order; build sections/controls in a sensible reading order. Hidden page/section descendants are excluded. Popup dismissal restores prior selected GUI focus. Roblox's native selection/gamepad behavior may also be available, but gamepad support is not specifically validated in this release.

Desktop density is the default. Raise Scale and Density for touch use. The default 28–32 logical pixel buttons are compact and do not claim universal accessibility conformance. Physical target sizing, safe areas, long localized strings, and device keyboard behavior require checks on your target devices.

Nested scrolling and drag ownership use one active drag per window. Popups open above scrolling containers and consume the outside area. Opening another popup replaces the prior popup; closing a popup ends an active drag. Destroying a window clears input ownership and disconnects its global listeners.

Hover tooltips are pointer-oriented. Put essential instructions in Labels/Paragraphs or a settings popover so they remain available to keyboard and touch users. ReducedMotion makes transitions immediate and freezes decorative spinners.
