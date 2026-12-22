# Themes

Each window owns a Theme manager. No theme state is shared between windows.

```lua
window.Theme:Preset("Ocean")
window.Theme:Set({Accent="9A8CFF", Scale=1.1, ReducedMotion=true})
window.Theme:Reset()
Revenge:BuildAppearance(appearanceTab)
```

Presets: Violet, Ocean, Mint, Rose, Ember, Slate. Every preset starts from defaults; choosing a preset resets comfort/motion tokens as well as colors. `Set` applies a partial patch. Unknown tokens and invalid types/ranges are rejected before mutation.

| Token | Default | Accepted values |
| --- | --- | --- |
| Background | 101115 | Six-digit HEX |
| Sidebar | 0C0D11 | Six-digit HEX |
| Panel | 17181E | Six-digit HEX |
| Surface | 1D1F27 | Six-digit HEX |
| Border | 292C36 | Six-digit HEX |
| Text | ECEEF4 | Six-digit HEX |
| Secondary | A0A5B5 | Six-digit HEX |
| Muted | 737A8B | Six-digit HEX |
| Accent | 9A8CFF | Six-digit HEX |
| Success / Warning / Error | 79D5AA / EAC584 / F18D9A | Six-digit HEX |
| Font | Gotham | Gotham, SourceSans, Arial, RobotoMono |
| Scale | 1 | 0.6–1.8 |
| Density | 38 | 30–56 logical px minimum row height |
| Motion | 0.15 | 0–1 seconds |
| Transparency | 0 | 0–0.6, window background only |
| ReducedMotion | false | Boolean |
| Blur | false | Boolean |

Bindings update widget surfaces first, then state-dependent visuals and application theme subscribers. Existing controls and open popups update immediately. Code blocks retain a monospace font. User color swatches retain their chosen colors. Highlighted buttons use dark text on the accent/destructive fill; normal text stays light. Custom theme colors can reduce contrast, so check your own combinations.

The Appearance panel exposes all color tokens plus font, scale, row density, animation duration, reduced motion, window transparency, background blur, and confirmed reset. Tokens are included in profile JSON; the panel controls themselves are transient.

Reduced motion makes state transitions immediate and freezes spinners. Blur owns a local Lighting BlurEffect, disabled while hidden and removed on destruction. It affects the local game view; keep it optional. Density controls row minimum height, not every control's hitbox. Increase scale for larger physical targets.
