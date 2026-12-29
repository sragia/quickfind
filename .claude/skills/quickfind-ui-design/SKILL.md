---
name: quickfind-ui-design
description: QuickFind's UI design guidelines - its own look (colors, type, spacing, the brand gradient), rules for the search box and results, the options window, and how to use ExalityFrames without looking like ExalityUI. Use whenever anything a player sees in QuickFind is added, changed or reviewed - search, result rows, options, presets, settings, welcome window, dialogs, texts, textures - even if the request only says "make this look better".
---

# QuickFind UI design

QuickFind is a launcher: open it, type a few letters, press Enter, gone. The player looks at it for a second or two, many times a day.

1. **Speed first.** Nothing may slow down typing, reading the first result or pressing Enter.
2. **The name is the loudest thing.** Icon and name lead. Type, state and hints are quiet.
3. **One look everywhere.** Search, options and dialogs share the same surfaces, rows, colors and close button.
4. **Its own look.** Cool dark ink with one bright gradient from the logo. Not ExalityUI's warm brown and orange.

## Colors

Keep them in one theme table and use the names, never raw values in a frame's code.

| Token | Hex | Use |
| --- | --- | --- |
| `ink` | #0D0E13 | Input fields, deepest layer |
| `surface` | #14161E | Windows and the search panel, 97-100% opaque |
| `raised` | #212431 | Selected or hovered row, secondary button, key cap |
| `line` | #2F3446 | 1px borders and dividers |
| `text` | #F2F3F8 | Names, values, titles |
| `muted` | #9CA2B8 | Labels, descriptions |
| `faint` | #7F869F | Type label, hints, unavailable entries. The darkest color that is still readable on `surface` |
| `accent` | #D01C62 | The one primary button of a view, focus, switched-on state |
| `accentLight` / `accentDark` | #E63A7C / #A3124B | Hover / pressed |
| `violet` / `violetLight` / `violetDark` | #8418EC / #9B3BF5 / #6A12BF | Options only: switched-on state and the primary button, hover, pressed. Accent stays for focus and search |
| `navSelected` | #2B1A48 | Selected row of the options sidebar |
| `previewBackdrop` | #454C63 | Behind the search preview in Settings |
| `match` | #FF79AB | Letters that match the search |
| `danger` | #E5484D | Destructive hover and confirmation, errors |
| `success` | #4CB782 | Positive state |

**Brand gradient:** #3A28FF, #8418EC, #E21478, #FF2C34, as in the logo. Only as a thin line: under the search field or window header, and as a small mark at the left of the selected row. Never as a fill, on text or on borders (except Top Pick). It works because it is rare.

- Text needs a contrast of at least 4.5:1. Check new pairs.
- Entry types have no colors of their own; the icon already tells entries apart. State is never shown by color alone.
- Game colors (item quality, class) come from the game.

## Type

- Poppins, without `OUTLINE` on opaque surfaces. Outline only for text directly over the game world.
- Sizes: 18 title, 15 search input, 12 names, tabs and values, 10-11 labels and descriptions, 9 key hints. Nothing smaller than 9.
- Poppins has no Cyrillic, Chinese or Korean, and no arrow symbols. Fall back to the game's font for those locales; write "Tab", not an arrow character.
- Sentence case for text, Title Case for labels and buttons.

## Space and shape

- Steps of 4: 4, 8, 12, 16, 24. More space between groups than inside them.
- Corners: 10 for windows and the search panel, 6 for rows and buttons, 4 for key caps. Borders 1px.
- Text starts at the same x in every row. Nothing before the name may change its width.
- Clickable areas are at least 24 high.
- Textures are white and tinted in code, 9-slice for anything that stretches. Icons in one style (Lucide), 12-16.

## Search

- Input and results are one connected panel, not separate floating bars.
- A row is: icon, name, and one quiet text at the right, which is the type ("Spell", "Toy", "Mount", "Item", "Script") or, if it can't be used, the reason.
- Highlight the matching letters in the name. When only a search word matched, show that word quietly, so the result makes sense.
- The best usable result is preselected. Entries that can't be used now come after usable ones, are never preselected while a usable one exists, and say why: "Not learned", "Not in bags", "Ready in 4:12".
- Exactly one row looks selected. Mouse and keyboard move the same selection.
- Rows never change height or move while the player reads them (except Top Pick).
- Long names are cut with "..." before they reach the text at the right.
- Show Enter, Tab and Esc as quiet hints. The compact style may drop them.
- Empty states help: before typing, what can be found; without results, repeat the search text and name the next step.
- The compact style is the same design with smaller sizes, not a second look.
- Looks with a panel are defined in `Finder/Looks.lua` (sizes, colors, art). Default and Compact stay as they are.
- Spellbook and Delve Card use the game's art and font (`STANDARD_TEXT_FONT`) and colors from their own tables.
- Top Pick is the one exception where the selected row grows (0.15 s, order and total height stay the same) and where the brand gradient is a fill.
- Art that must stretch goes through `stretched()` in `Finder/Looks.lua`.
- Opening and closing take at most 0.15 s, and typing works from the first frame. Moving the selection has no animation (except Top Pick).

## Options

- One window with a sidebar: Everything, My entries, the preset switches, Hidden and Settings. Opaque, so the game doesn't show through.
- The page in the game's own settings only has a button that opens this window. It uses the game's fonts and button, as it sits in Blizzard's window.
- One search covers the existing entries and what can be added.
- Editing happens in a panel that slides in from the right. Selecting an entry must not push the rest of the list away.
- Ask for things as players know them: name, spellbook, bags, mount journal, icon picker, drag and drop. IDs stay possible, but are not the only way. Show icon and name as soon as an ID is valid, and an error next to the field when it isn't.
- Name fields by purpose: "Search Words", not "Tags".
- Adding is done from the search, with an Add button on each result. "Delete" is quiet, away from the primary button, and asks first.
- Show where an entry comes from (own or preset) and how to undo changes to a preset.
- Changes apply at once. Settings that affect search show their effect.
- The result of adding something shows as a notice inside the window (`options-toast`), in every view. Never only as small text in the footer.
- The welcome window says one thing: which key opens QuickFind. It must not cover or stay behind the other windows.

## ExalityFrames

Use it for the options: window, inputs, dropdowns, toggles, ranges, buttons, keybind, dialogs, scrolling. The search panel and its rows are QuickFind's own frames; the options list reuses those rows.

- Needs version 2.x (`SetTheme`, `icon-input`). 1.0.1 has none of it.
- Pass the colors with `EXFrames:SetTheme` and font and logo with `EXFrames:Configure`, before any widget is created.
- `SetTheme` does not reach everything. The window background and header and the active tab have ExalityUI's colors painted into the textures. For the window, replace the textures after `Create`; use own tabs.
- `edit-box-input` has no default height. Give inputs in one row the same height, about 42 with the label.
- `spell-id-input` edits a list of IDs and needs a spell index from the host addon, so it doesn't fit a single spell.
- `frame-input-lua` errors on the first text (`EditBox:GetStringHeight` doesn't exist). The script editor is QuickFind's own.
- `ApplyDialogArt` uses 200x200 art, which the game shrinks on smaller frames, so borders vanish. Use `widgets:Box`. Sliced art must be smaller than the smallest frame that uses it.
- Adjust from QuickFind's side first. A change that belongs in the library must not alter how ExalityUI looks; ask the user before making it. Never edit the copy in `QuickFind/ExalityFrames`.

## Limits of the game

- Result rows are secure buttons and Enter is an override binding. Neither can change in combat: search closes when combat starts and doesn't open during it. Say so instead of doing nothing.
- Cooldowns can be secret. Check with `issecretvalue` before calculating with them, and show no time when they are.
- Everything works on Retail and Forever. What Forever does not have is left out or replaced there: `QF.IsForever()` in code, `retailOnly` on a preset.

## Before finishing

- [ ] With a one-second look, the eye lands on the selected name.
- [ ] Checked: no results, one, the maximum, a very long name, an unusable first match, compact style, scale 0.5 and 3.
- [ ] Usable with the keyboard alone, and Escape closes every window.
- [ ] Hover, selected, disabled and focus are visible and look the same in search and options.
- [ ] Texts 40% longer still fit.
- [ ] Looked at pictures from `mecha shot`, over a bright background too (`--background`), and told the user what to check in the game.
