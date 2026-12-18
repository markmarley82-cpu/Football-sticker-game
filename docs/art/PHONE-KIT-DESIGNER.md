# Compact phone Kit Designer

This is the Kit Designer work Mark asked to retain and implement. The crowded
phone **match** screen is a different job; this change does not touch it.

## Import
- Bring the updated `src/StickerBook.lua` LocalScript into the private test place
  in **StarterPlayer → StarterPlayerScripts**. Keep the current server and save logic.
- Upload [KIT_STUDIO_BG.jpg](../../assets/ui/KIT_STUDIO_BG.jpg) as a Roblox image
  for this experience. On the StickerBook LocalScript, create or set the
  **String** attribute `KitStudioImage` to the real `rbxassetid://...` Roblox
  returns. The generated dressing room is a background only; the current
  CardPlayer ViewportFrame still renders the current kit and custom badge.
  With no valid ID the panel intentionally uses its existing plain navy background.
  No placeholder asset ID or external image URL is used.

## What changes
On phones there is no desktop sidebar in the editor. Home / Away / Keeper
tabs are always visible. The overview shows only Colours, Pattern & collar
and Sponsor. The chosen subpanel scrolls independently when needed. Save
All Kits stays on the footer. Existing server-reported save messages are used
verbatim; applying a kit is not treated as proof of persistence. Switching
tabs, redrawing or a denied save keep the draft. Back from a subpanel retains
the draft; leaving the overview asks before discarding unsaved edits.
Desktop keeps the existing controls; the background appears only if configured.

## Checked offline
Full StickerBook compiled with Luau. A local mock called the actual kit-editor
callbacks using the repository's FootballData in two phone-sized layouts.
Checked all three kit tabs, colour/pattern/collar/sponsor choices, draft through
a redraw and a rejected save, successful response, discarding without loss
of the saved style, both art ID paths and the 29 desktop controls.
Not a Roblox runtime/device test.

## Studio proof still needed
On a narrow/notched phone in landscape both ways, check the eight settings
on all three kits (24 edits), both subpanel and full-menu Back, scroll, a rejected
save (matching kit colours), successful save and rejoin, and a live 3D preview
with the actual custom badge. Confirm the dressing-room asset renders with the
model lined up on the plinth after changing kits and reopening the editor.
Check desktop layout and repeat one save on tablet. #11 remains open for the
other menu/controller changes. No Roblox publication from this PR alone.
