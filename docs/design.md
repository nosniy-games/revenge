# Design references and original implementation

All five supplied screenshot references were retrieved and visually examined during this build. No reference source, image or asset was copied into the distributed library. No compatibility with those libraries' APIs is implied.

| Reference | Observed in supplied screenshot | Revenge response |
| --- | --- | --- |
| CompKiller | Labeled sidebar, paired panels, inline swatch/keybind/settings, compact row composition | Inline attachment API, paired sections, persistent Ids per child |
| Dummy UI | Near-black backdrop, readable labels, self-contained rounded rows, clear numeric fields | Restrained palette, optional descriptions, editable slider values, consistent controls |
| MacLib | Generous two-column rhythm, quiet panel borders, simple typography, unobtrusive sidebar/footer | Shared spacing/radius tokens, balanced panels and understated footer |
| Millenium | Secondary navigation, subtle purple selection, section columns, integrated configuration panels | Secondary tabs, violet accent, ready-made Appearance/Profiles pages |
| Monolith | Compact icon rail, dense rows and small inline controls | Collapsible rail, original line icons, density/scale controls |

The supplied MacLib screenshot contained application-specific content unrelated to the library; only the layout and visual principles informed the design. Revenge's showcase contains UI demonstrations only.

Sources supplied with the specification:

- CompKiller [screenshot](https://github.com/user-attachments/assets/2e419f51-4305-4be4-955e-ef75be85b183), [interface documentation](https://cat-sus.gitbook.io/compkiller/documents/interface).
- Dummy UI [screenshot](https://github.com/user-attachments/assets/5a2c887e-a10b-4d8c-82b4-9a651491e0fe), [archive](https://github.com/x2Swiftz/UI-Library).
- MacLib [screenshot](https://github.com/user-attachments/assets/991cd465-8a61-4753-9fa6-dfd590bc4322), [repository](https://github.com/biggaboy212/Maclib).
- Millenium [screenshot](https://raw.githubusercontent.com/i77lhm/Libraries/main/Images/Millenium.png), [example](https://github.com/i77lhm/Libraries/blob/main/Millenium/Example.lua).
- Monolith [screenshot](https://raw.githubusercontent.com/i77lhm/Libraries/main/Images/monolith.png), [example](https://github.com/i77lhm/Libraries/blob/main/Monolith/Example.lua).

The archive spells Millenium with one n. The web text reader could not retrieve several image/raw links; direct public image retrieval succeeded for all five screenshots. The CompKiller interface documentation and available repository/example pages were also consulted. No claim is made that every reference library was executed.

Revenge's identity is its original R/slash wordmark, charcoal surface hierarchy, restrained violet accent, original geometric line icons, and a small shared component API. The specification's initial 12/8/6 px radius hierarchy and 820 × 560 desktop proportions are retained. Active filled buttons use dark foreground text for contrast; normal rows use light text on dark surfaces.
