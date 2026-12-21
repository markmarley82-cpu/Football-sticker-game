# FCG Boot Room

![Eight colourways and the shop bundle](contact.jpg)

## Runtime setup

Load Looks and LooksShop in ReplicatedStorage and LooksServer in ServerScriptService together. Until the OBJ is imported, shop tiles, the featured strip and the avatar use matching studded boots built from native parts. No old block preview is used. Test the PLAYER tab, BOOT ROOM bundle, TRY expiry, USE, removal and respawn on R6 and R15.

For the full artwork, import FCG_Boot.obj as a centred MeshPart called FCG_Boot directly in ReplicatedStorage. Use a clean template without descendants. Add string attributes to that MeshPart using the exact texture filename stems (for example bootsCherry) and the matching uploaded texture URI as each value (rbxassetid:// followed by the numeric image ID). Check the mesh on both feet before adding preview attributes. For each uploaded preview, prefix the filename stem with preview_ (for example preview_bootsCherry and preview_bundleBoots). These attributes also take full image URIs. The bundle image is used only when all eight texture attributes are set. Check asset permissions in the experience before shipping.

## Art for the builder

Use FCG_Boot.obj as a single symmetric MeshPart on each foot. One boot has 984 vertices and 1,752 triangles after triangulation. Y points up, the toe points toward negative Z. Import as one object and centre the pivot on the bounds. Keep the UVs. Apply the matching textures/<item key>.png as TextureID with white part colour. The 128 × 32 palette textures contain the club-independent colours from FootballData plus contrast trim. Leave the avatar's kit untouched.

Fit the collar over the ankle. In source units the bounds are 1.38 × 1.318 × 3.099 and the collar centre sits about 0.77 toward positive Z from the bounds centre. Move the centred mesh forward by about a quarter of its scaled length. Align stud tips with the ground. Check both feet for clipping and adjust per rig. Keep LooksBoot cleanup, massless welds and collision settings in LooksServer.dressBoots. Preserve the existing light for Glow Aqua and Glow Lime only. Check the dark trim under Neon before accepting. These cosmetics belong to the walking avatar.

Import previews/<item key>.png for the eight pairs and bundleBoots (480 × 320 each). The bundle shows eight choices, one equipped at a time. Switch LooksShop.PREVIEWS only once the same mesh is visible in TRY and EQUIP. Until then use the live 3D preview. Test R6 and R15 idle, walk, respawn, try expiry and removal on both feet. Check shop readability on phone and desktop. No purchase or catalogue changes.

## Review of the existing shop

![Existing source art in audit order](current.jpg)

Read audit.csv in image order, left to right. All 61 keys matched FootballData, LooksShop.PREVIEWS and the 19 December import log on main at 631c974. Inspected the 61 source PNGs on art/looks-product-guide. Nine locked entries are intentional. Six frame diagrams show thin borders despite the separate FRAME_ART overlays. Compare enlarged corners against the real cards. The stadium diagrams show placement poorly, particularly lights, paint and roof effects. The six mascot portraits remain distinct. These observations concern shop art. Studio rendering and purchases were not tested.

Only the boot assets are replacements in this delivery. The contact sheets and CSV are review files.
