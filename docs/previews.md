# Capture genuine preview media

The wordmark is original branding. No Roblox runtime screenshot or video was produced in the build environment. Do not relabel an illustration or a browser mockup as the actual UI.

1. Insert dist/Revenge.rbxmx in Studio, add the README LocalScript and enter Play mode.
2. Hide Studio tool panels or use the client viewport. Use the Overview tab with the default Violet theme and the 820 × 560 window.
3. Capture the client viewport as `assets/showcase-desktop.png`. Keep enough margin to show the complete window. Use the appearance and Components pages for further captures.
4. Capture a narrow viewport in Device Emulator as `assets/showcase-narrow.png`. Check long-label wrapping, attachments, popup clamping and keyboard focus before capturing.
5. For animation, record a short client video switching themes, opening dropdowns, resizing and unloading. Keep the file small or attach it through GitHub.
6. Add this below the wordmark in README after the screenshots exist:

```markdown
![Revenge showcase in Roblox Studio](assets/showcase-desktop.png)
```

Include viewport dimensions, device/input path and library version in the PR/release. Keep screenshots free of unrelated private information. If you change the UI, refresh the media rather than retaining a stale preview.
