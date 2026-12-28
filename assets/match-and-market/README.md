## FCG · Match and market

Art only. Import icons.png once for all 12 illustrations. The 512 × 512 individual PNGs are alternatives for single imports. contact.jpg and examples.jpg are review mockups with sample text, not Studio captures.

The sheet is 1024 × 768. Each cell is 256 × 256 including transparent padding. Set ImageRectOffset to the pair below and ImageRectSize to (256,256). Use Fit, a transparent background and a noninteractive image. Keep live messages, team names, crests, controls and existing fallbacks.

| File stem | Offset | Placement in StickerBook |
|---|---|---|
| shootout | 0,0 | Above the shootout headline on the opening cut only |
| sudden-death | 256,0 | Above the sudden headline when the shootout is level after the scheduled kicks |
| penalty-result | 512,0 | Winner only on the penalties result card, outside the score and team wells |
| rematch | 768,0 | DuelAsk with info.again or next to REMATCH |
| rematch-accepted | 0,256 | Optional transition only when the server starts the agreed rematch |
| rematch-wait | 256,256 | During ASKING... only. Clear on timeout, refusal or start |
| trade-history | 512,256 | Empty trade history above its existing help |
| trade-complete | 768,256 | Optional alternative to the success handshake after server confirmation only |
| no-spares | 0,512 | Empty spare inventory in the market or your trade album |
| no-offers | 256,512 | Empty offers list. Keep Refresh available |
| trophy-empty | 512,512 | Empty trophy collection hint only. Hide when a trophy exists |
| coins-short | 768,512 | Insufficient coins message. Keep the existing earn-coins advice |

### Layout checks

DuelAsk uses a 440 × 148 canvas. Keep the 202 × 46 actions at (14,92) and (224,92). Keep the expiry timer. With short text, reserve the first 76 px for art. With long player and club names, use a smaller icon beside the title or omit it before reducing the body copy. Do not apply the rematch art to ticket or skip prompts.

Keep shootout images off the pitch during kicks. Preserve time, camera, live kick markers and reduced motion. Do not add a new acceptance dialog or delay. Use the acceptance artwork only if the transition is identifiable. Use empty-state illustrations in the free area above or below the message. In short 40–44 px rows keep text first and omit art if space runs out. No duplicate trade-success overlays.

Studio checks pending. Try a two-client rematch, timeout and decline, level shootout, both result sides, long names, empty and populated lists, controller focus, phone and desktop.
