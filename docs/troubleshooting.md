# Troubleshooting

| Symptom | Check |
| --- | --- |
| Window never appears | Use a LocalScript, run Play, put the model in ReplicatedStorage; verify the client Output panel |
| Parent/client assertion | Supply a valid GUI Parent or run after LocalPlayer exists |
| `script.Parent` require failure | Preserve the model hierarchy; src/init is the root ModuleScript and other source modules are its children |
| Studio rejects loadstring/HttpGet | Use ModuleScript require; those host facilities are not the Studio integration path |
| Menu disappeared | Press Insert/the configured menu key; top-right × hides; Settings Unload destroys |
| Insert does nothing while typing | Click outside the TextBox first; hotkeys suspend during text editing |
| Keybind shows `!` | Another binding or menu uses that key; call GetConflicts or rebind |
| Callback prints twice | Inspect your own duplicate subscriptions or cross-control feedback; equal SetValue calls are deduplicated |
| Config rejects a value | Match Id/kind/namespace; validate types; Alpha is opacity, not transparency |
| Profile vanishes on unload | Studio uses session memory by default; connect a persistence adapter |
| Filesystem unavailable | Every required filesystem function must exist; session storage remains usable |
| Image placeholder stays | Asset unavailable, empty, restricted or still loading; supply an accessible asset |
| URL 404 | Publish your own repository before using generated remote URLs |
| Build checks show stale dist | Run scripts/build.py after editing source/examples/Studio tests |
| Tiny controls on mobile | Raise Scale/Density, reduce attachments per row, inspect in Device Emulator |

Callbacks are protected and report failures with `[Revenge callback]` in Output. Profile panel operations report errors as toasts. Direct API validation errors are deliberate exceptions. Do not suppress all Output errors while developing.

When reporting a bug, include the library version, integration path, client Output error, device/viewport/input type, and a small reproducible example. Rendering screenshots should be real Studio/client captures.
