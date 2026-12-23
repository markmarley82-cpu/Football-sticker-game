# FCG League · Six art packages

60 regions across 10 original PNG sheets. [Earlier six matchday pieces in PR 86](https://github.com/markmarley82-cpu/Football-sticker-game/pull/86) are separate.

![All 60 extractions in alphabetical order](contact-sheet.jpg)

## Studio handoff

Use the [atlas manifest](atlas.json). Source pixels start at the top left. Each region gives x, y, width and height for ImageRectOffset and ImageRectSize. Check imported dimensions before assigning offsets, especially the 2172 px advertising sheet. Scale coordinates to the actual texture and preserve proportions. Use the PNG sheets, never the contact sheet.

- **Atmosphere** — Tint stands with club colours. Swap fans-rest and fans-cheer at key moments. The two poses are separate illustrations. Keep existing dugouts, flag holders and supporter assets. Add the four fictional sponsor boards to the rotation. Use the light effect for floodlights.
- **Broadcast** — Pair tv with press/lineup and PR 86. Add live names, score and badges in Studio. Keep existing bookings and goal overlays until a replacement is selected. Avoid doubling up. Test long names on a small phone.
- **Packs** — Use walkouts behind the live card, tear1 through tear3 as a short foil accent and press/complete for album completion. Tint smoke, layer rays and use the existing PackShow timing. Use a static reveal in reduced motion.
- **History** — Use heritage and awards for earned milestones. Overlay actual names, stats, dates and player art. Use final-whistle for season summaries.
- **Humour** — Pair terrace-comedy with howler for occasional news or stoppage cutaways. Use offside only where it matches the actual match event.
- **Stadium progression** — Grounds are six upgrade illustrations. They do not replace the playable 3D stadium. Match the tier to the real upgrade before display.

## Sheet index

### [grounds.png](grounds.png) · 1536 × 1024

grassroots · amateur · semi-pro · professional · elite · world-class

![grounds.png](grounds.png)

### [walkouts.png](walkouts.png) · 1254 × 1254

tunnel · floodlights · legendary · classic

![walkouts.png](walkouts.png)

### [stands.png](stands.png) · 1774 × 887

flag-wave · flag-cross · drape-scallop · drape-stripe · mosaic-rays · mosaic-check · fans-rest · fans-cheer

![stands.png](stands.png)

### [heritage.png](heritage.png) · 1254 × 1254

cabinet · historic-xi · promotion · legends

![heritage.png](heritage.png)

### [awards.png](awards.png) · 1254 × 1254

boot · glove · cup · star · hat-trick · milestone · legend-frame · result-frame · album

![awards.png](awards.png)

### [terrace-comedy.png](terrace-comedy.png) · 1536 × 1024

dinner · bottle · hats · mascot · pigeons · offside

![terrace-comedy.png](terrace-comedy.png)

### [tv.png](tv.png) · 1254 × 1254

ident · score · goal · yellow · red · motm

![tv.png](tv.png)

### [effects.png](effects.png) · 1254 × 1254

tear1 · tear2 · tear3 · light · smoke · sparks · silhouette · confetti · rays

![effects.png](effects.png)

### [press.png](press.png) · 1254 × 1254

lineup · final-whistle · howler · complete

![press.png](press.png)

### [sponsors.png](sponsors.png) · 2172 × 724

pie · var · shin · thyme

![sponsors.png](sponsors.png)

## Checks

All 60 regions extracted and inspected at thumbnail scale. Some effects have soft edges. Check texture filtering, tint, transparent edges, readability and atlas scaling on device. No Roblox uploads, animation wiring, performance test or game script changes in this package.
