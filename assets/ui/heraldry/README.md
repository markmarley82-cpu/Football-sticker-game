**[Heritage Studio and four fictional Belfast clubs](HERITAGE.md)**

**[Badge Studio Plus and the new interchangeable layers](STUDIO.md)**

![Example club identities](FCG-Finishes.png)

[Names, years, ribbons and laurels](FINISHES.md)

**[Full collection of 108 designs and A–Z initials](EXPANSION.md)**

# Traditional football heraldry

![Preset examples](FCG-Heraldry.png)

Nine original football crest designs, in manifest order. No lettering or licensed club marks. The shield, oval, roundel, stars and bars are decorative. The contact sheet is for review.

## Import

Import Heraldry.png (1020 × 1020 RGBA) once. Each 340 × 340 white alpha mask has padding. Use ImageRectOffset from manifest.csv (zero-based x,y), ImageRectSize 340 × 340, Fit and default smooth sampling. The symbol column is a suggested ImageColor3. The individual symbols/ PNGs are identical 340 × 340 alternatives. The nine 512 × 512 crests/ PNGs are standalone full-colour options for fixed presets. Use the white masks for editable club designs.

## Builder handoff

Keep the numeric badge IDs in the manifest. Use the matching sprite in BadgeDesigner.drawMark before the badge > 32 text path and StickerBook BADGES tab 11 in place of the matching emoji. Preserve initials 33, all unmapped options, the existing field, border and lettering controls and existing saves. Tint the symbol with the user's logo colour. For a busy backdrop, offer a contrasting plate. Keep the current fallback until the atlas is imported.

Badge.rects is a separate low-resolution path. StickerBook requests 12, 14 or 24 samples on some shirts. The PNGs cannot fix that grid on their own. For large shirt previews use a textured crest on the shirt surface where supported. Avoid generating hundreds of extra parts. Verify the picker, edited crest, home screen, both kits, scoreboard and ground after rejoining. Studio import and checks pending.
