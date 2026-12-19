# FCG League • Robux looks

Cosmetic art only. See manifest.csv for filenames, pixel dimensions, triangle counts and matching icons. Use icons/ for shop tiles. The three pack icons show a sample of each six-shirt set.

## Kits and boots

- kits/panels.json mirrors the kits-and-badges chest panel format. Each rectangle gives centre X, centre Y, width and height as fractions of the chest, then optional rotation in degrees. Origin is the middle, Y points up. Apply the trim colour over the shirt. The matching 256×256 PNGs are white alpha masks, an alternative to drawing the panels. Do not apply both.
- swatches/ contains four finish samples. The preview colours are cosmetic. Use the club palette independently.
- boots/ maps the long face of the 1.12 × 0.45 boot block from heel at left to toe at right. Mirror for the opposite side and keep the model sole and studs. Use the two emission masks as separate luminous overlays for glow-aqua and glow-lime. Texture alone does not emit light.

## Cards and effects

- frames/ contains the six 512×768 runtime overlays. Fit edge to edge above a 2:3 sticker. source/ is for offline compositing only at the original CARD_IMAGE.png dimensions (1024×1536). Do not upload source/ as runtime art.
- effects/ contains white 256×256 sprites with intensity in alpha. Tint particles at runtime. Smoke puff, bolt and confetti are goal effects. Smoke flare and firework are stadium effects.

## Meshes and ground

Import each OBJ as a single mesh with Y up, front at negative Z, one coordinate unit per stud. Meshes use flat geometry and take a material colour. Icon shading is illustrative. Disable collision on cosmetic geometry.

- hair/ uses head-centred coordinates for a 1.20 × 1.05 × 1.20 block head. Preserve the origin or offset by the bounding box centre if the importer recentres. Scale by the actual head dimensions divided by these reference dimensions. Check face clearance and attachment in Studio for each supported head.
- stadium/legend-plinth.obj has its base at Y=0, top at 2.60. The front plaque is blank for the LEGEND label. entrance-arch.obj has ground-level origin, an open passage and a blank front sign. Use independent collision boxes on the posts if needed.
- Stand surfaces, flag and scarf are tintable. Centre a badge inside the middle 400×400 pixels of tifo.png. Keep text between X=180 and X=844 on ad-board and banner. Use light type on the board and dark type on the banner.

Offline art checks only. Studio import, glow, final avatar fit and live UI sizing remain with the builder.
