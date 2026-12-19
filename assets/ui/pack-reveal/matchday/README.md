# FCG League Matchday Pack logo

Art-only update for Mark's request that every pack show the FCG League logo. Uses the existing teal artwork from `assets/ui/STICKER_PACK.png` and the unmodified official `assets/ui/FCG_LOGO.png` at smaller scale. The logo sits below the existing football on the body and remains visible once the seal is removed. Silver, Gold and Legendary already have separate branded art; this change only adds Matchday assets.

| Asset | Dimensions | Builder placement |
| --- | ---: | --- |
| matchday-pack.png | 512 × 768 RGBA | Matchday sealed image (`PACK_IMAGE`) |
| matchday-wrapper-open.png | 512 × 768 RGBA | Matchday wrapper (`PACK_ART.wrapper`) |
| matchday-tear-strip.png | 512 × 121 RGBA | Matchday seal (`PACK_ART.strip`); same top-left as wrapper |

The tear line follows the existing irregular edge. Offline checks: dimensions of all three PNGs, non-overlapping masks and reassembly pixel for pixel, logo retained on wrapper, and phone/reveal proof at 141 × 212 and 232 × 348. See the preview in the PR. No Roblox upload, code changes or Studio test.
