# Portable 22.20

- Fixed the still-missing straight lower border on rounded controls such as the Alliance badge and reorder-list rows.
- The lower border is now anchored only left/right and receives an explicit 2 px minimum height, so WoW UI-scale pixel snapping can no longer collapse it to zero pixels.
- Kept all window sizes, spacing, Teleport/Portal actions, sorting logic, Hearthstone behavior, and localization unchanged.

# Portable 22.19

- Fixed the two remaining rounded-border gaps marked in the screenshot: the Alliance badge and reorder-list rows now render their full lower horizontal border between both rounded corners.
- Reworked all straight rounded-border strips to use explicit rectangular anchors instead of same-edge anchors plus `SetHeight`/`SetWidth`, preventing the bottom strip from collapsing at certain UI scales.
- The fix applies consistently to buttons, destination cards, badges, list rows, and other rounded panels without changing their sizes or spacing.
- No changes to Teleport/Portal actions, sorting behavior, Hearthstone behavior, saved settings, or localization.

# Portable 22.18

- Fixed the actual cause of the transparent/empty strip at the bottom of the main and reorder windows: the rounded background renderer anchored its lower center strip to the wrong corner point, giving that strip zero height.
- Rounded backgrounds now fill all the way to the lower frame edge, including the main window, reorder dialog, destination cards, list rows, and other rounded panels.
- Restored a small 8 px bottom margin below the final destination row so the cards are no longer pressed directly against the frame.
- Reduced the main resize grip to 16 px so it stays clear of the lower-right card.
- Kept the reorder footer compact at 40 px with a 5 px lower button margin, avoiding both the previous transparent gap and the over-tight 2 px layout.
- Improved scrollbar cleanup by supporting both modern ScrollBar child fields and legacy global names, preventing stray up/down arrow buttons from showing.
- No changes to Teleport/Portal spell actions, destination order logic, Hearthstone behavior, saved settings, or localization strings.

# Portable 22.17

- Removed the remaining visible empty strip below the final destination-card text in the main window.
- Reduced the main window bottom padding from 14 px to 2 px, so the frame now ends almost directly below the last card row.
- The change only affects the lower frame spacing; destination cards, Hearthstone, sorting, resize behavior, and spell actions are unchanged.

# Portable 22.16

- Removed the dedicated bottom footer strip from the main window; this strip was the visible empty area highlighted in the screenshots.
- The main frame now ends directly below the final destination row with only a small 14 px outer padding.
- Moved the regular Hearthstone utility into the header next to the Sort button so it no longer consumes vertical space below the cards.
- Removed the redundant Solo/Group footer hint because every destination card already shows its current left/right-click actions.
- Tightened the reorder window bottom controls to a 34 px footer reserve with 30 px buttons, leaving only 2 px of spacing at the lower edge.
- No changes to Teleport/Portal spell IDs, secure click actions, destination order, automatic WoW icons, or resize behavior.

# Portable 22.15

- Removed the fake oversized shadow frame behind the main Portable window. The shadow extended 6 px below the real frame and visually looked like empty padding under the footer text.
- Removed the same oversized shadow from the spell-order window, where it extended 10 px below the real dialog.
- No changes to footer spacing, destination cards, Hearthstone layout, resizing, sorting, or Teleport/Portal spell actions.

# Portable 22.14

- Fixed the visible empty strip below the bottom text in the main window.
- Footer text and Hearthstone utility now sit close to the lower frame edge.
- Reduced the bottom padding below the action buttons in the reorder window.
- No changes to destination cards, spell actions, resize behavior, or ordering logic.

# Portable Changelog

## 22.13
- Fixed the startup error caused by the missing `GRID_BOTTOM_GAP` layout constant in ModernUI.lua.
- Defined the bottom grid spacing explicitly so the main window height/content anchors use the same value.
- Audited the other modern/reorder layout constants used by the 22.x UI and confirmed they are locally defined.
- No spell, Teleport/Portal click, sorting, or saved-setting behavior was changed in this hotfix.

## 22.12
- Fixed the real cause of the large empty area below the destination grid.
- The grid size is now calculated from the actual non-Hearthstone mage destinations instead of a derived/stale button count.
- Added a defensive final height pass so a phantom fourth row can no longer remain reserved.
- Reworked the Hearthstone area into a full-width footer strip so it no longer looks like a stray miniature card.
- The Hearthstone remains the only supported item and stays outside the sortable mage destination list.
- Reorder destination count now uses the same actual mage-destination count as the main window.

# Portable 22.11

- Fixed the large empty area at the bottom of the main window by removing the Hearthstone from the Mage destination grid.
- The 18 Mage teleport/portal destinations now form the grid by themselves, so a 6-column layout closes cleanly after exactly three rows.
- Moved the regular Hearthstone into a compact fixed utility button in the footer; it remains the only supported item and still works with left or right click.
- The Hearthstone bind location is shown directly in the footer utility.
- Removed the Hearthstone from the destination sorting window because it is not a Mage teleport/portal destination.
- Existing saved orders are normalized automatically so the Hearthstone stays outside the sortable Mage destination order.
- Learning-order mode now learns only the 18 Mage destinations and leaves the Hearthstone fixed.
- Kept Mage spell IDs, automatic WoW spell icons, Teleport/Portal click behavior, rounded-card styling, and resize behavior unchanged.

# Portable 22.10

- Removed the oversized empty footer area below the destination grid.
- Reduced the main-window footer reserve from 34 px to 22 px and moved the mode hint closer to the bottom edge.
- Reduced the reorder window's bottom control reserve from 62 px to 48 px and moved OK/Apply/Cancel closer to the lower edge.
- Kept the card grid, rounded-frame renderer, resize behavior, spell icons, and Teleport/Portal click logic unchanged.

# Portable 22.9

- Rebuilt rounded borders so the background fill and border line are drawn as separate layers instead of two overlapping rounded fills.
- Added a dedicated rounded border-corner texture, preventing top edges from looking clipped or partially covered.
- Separated the main header and destination grid into independent child containers/frame levels.
- Separated the reorder header and scrollable list area into independent child containers/frame levels.
- Increased the reorder list top padding so the first row stays fully inside the scrollable viewport.
- Kept Teleport/Portal click behavior, spell data, automatic WoW icons, resizing behavior, and saved settings unchanged.

# Portable 22.8

- Separated the main header and destination grid with a dedicated 14 px content gap so the first card row can no longer sit underneath the header controls.
- Reduced card height slightly to keep the overall window height stable despite the new header spacing.
- Added explicit top padding inside the reorder scroll list so the first row's rounded border is never clipped by the scroll frame.
- Increased the reorder header/content separation to keep the title/help area visually independent from the list panel.
- Kept the Teleport/Portal secure-click implementation and spell/icon data unchanged.

# Portable 22.7

- Replaced the forced Arial Narrow UI font with Blizzard's active `GameFontNormal` font so Portable follows WoW's native typography and locale-specific glyph selection.
- Removed font outlines/shadows and kept all modern UI font sizes on integer pixels for cleaner rendering.
- Increased readability of destination status text, header/subtitle/footer text, and reorder-list text.
- Replaced the custom three-stroke resize mark with Blizzard's native chat-frame resize grip artwork.
- Kept window resizing, card layout, and Teleport/Portal secure-click behavior unchanged.

# Portable 22.6

- Reworked live resizing so the selected card-column layout stays stable while dragging.
- Removed repeated rounded-border re-anchoring during resize; rounded surfaces now follow their parent frame anchors naturally, fixing disappearing/misaligned borders.
- Pixel-aligned frame, container, card widths and positions to avoid half-pixel geometry after arbitrary window resizing.
- Removed Portable's hidden automatic down-scaling based on screen height; the configured UI scale is now the only scale used.
- Tightened the vertical layout so the normal 5/6-column interface fits common screens at true 1.0 scale.
- Switched modern UI text to the sharper ARIALN font with subtle shadow instead of small outlined FRIZQT text.
- Replaced the `<>` resize button with a clean, unobtrusive three-stroke corner resize handle.
- Kept the proven Teleport/Portal secure-click implementation unchanged.

# Portable 22.5

- Fixed a startup error in the rounded UI color helper: numeric `_inset` / `_radius` metadata is no longer treated as a Texture region.
- Made mode/faction badge refresh safe while the main UI is still being constructed, preventing `modeBadge` nil errors from early WoW events.
- Kept the 22.4 layout, resize behavior, reorder window, and teleport/portal click logic otherwise unchanged.

# Portable 22.4

- Made the spell-order window a true modal overlay above the main Portable frame with its own shadow and dimmed background.
- Centered the spell-order window over Portable whenever it is opened from the main window.
- Raised the spell-order window to `FULLSCREEN_DIALOG` so it can no longer visually merge with or fall behind the main frame.
- Reworked rounded-frame geometry so borders/corners are explicitly recalculated after every responsive size change.
- Anchored the main card container to both left and right edges to keep the grid aligned after resizing.
- Locked the active UI scale while dragging the width handle to stop cards and borders jumping during resize.
- Throttled live resize updates for smoother layout changes.
- Replaced the diagonal resize marks with a compact rounded horizontal resize button.
- Kept the working 22.2/22.3 Teleport/Portal secure-click logic unchanged.

# Portable 22.3

- Rebuilt the main window as a responsive layout that cannot extend past the available WoW UI width.
- Added a bottom-right horizontal resize grip and saved preferred window width.
- Increased the default window width and made card widths fluid.
- Replaced hard square panel styling with reusable rounded UI surfaces.
- Redesigned destination cards with rounded action tiles and status pills.
- Completely redesigned the spell-order window to match the modern main UI, including spell icons and a slim scrollbar.
- Made Portable and all Portable subcategories clearly visible in Blizzard Settings.
- Kept the proven 22.2 teleport/portal click implementation unchanged.

# Portable 22.2

- Fixed Teleport/Portal cards not casting spells after the 22.x UI redesign.
- Restored Portable's proven click-action model: `InsecureActionButtonTemplate`, button-down clicks, `pressAndHoldAction`, shared `type=spell`, and `spell1/spell2`.
- Left-click and right-click once again cast the configured Teleport/Portal actions directly.
- The regular Hearthstone keeps working as the only item through a secure macro action.
- Redesigned destination cards again: substantially larger cards and spell icons, bigger destination names, clearer status, and more spacing while keeping automatic WoW spell artwork.
- Limited the layout to 4-6 cards per row so the larger design stays readable.

# Portable 22.1

- Fixed a Midnight 12.x startup error caused by registering the removed `LEARNED_SPELL_IN_TAB` event.
- Portable now refreshes learned Mage teleports/portals through `SPELLS_CHANGED`.
- Added `PLAYER_ENTERING_WORLD` refresh so spell availability and the Hearthstone state are rebuilt after login/reload.

# Portable 22.0

- Completely redesigned the main Portable window with a modern card-based UI.
- Destination icons are now loaded automatically from WoW with `C_Spell.GetSpellTexture()`.
- The regular Hearthstone icon is loaded automatically with `C_Item.GetItemIconByID(6948)`.
- Removed the old manually maintained destination artwork (`Artwork/`).
- Added clear READY / LOCKED states and contextual left/right click hints.
- Solo mode keeps Teleport on left-click and Portal on right-click.
- Group mode keeps Portal on left-click and Teleport on right-click.
- Modernized the spell reorder window and Data Broker tooltip.
- Simplified the addon options to settings relevant to the new interface.
- Map pins now also prefer the dedicated spell texture API.
