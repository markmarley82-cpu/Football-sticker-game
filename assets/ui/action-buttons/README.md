# FCG League action buttons

Art-only review pack. Import the ten PNGs. The JPGs show offline samples. The labels, balances, counts and teams in those samples are illustrative. Keep the current live captions, price sources, restrictions, callbacks, button names and tutorial targets. This pack does not add a purchase option or change rewards.

## Files

- action-icons.png is a 960 × 960 transparent sheet with 21 icons. layout.json maps each action to a source rectangle in pixels [left, top, width, height]. The four spare cells are empty. Use ImageRectOffset and ImageRectSize with a square display.
- gold and teal PNGs are 320 × 96 backplates for default, highlight, pressed and disabled states. Match the existing StickerBook skin with ScaleType Slice and SliceCenter (24,24,296,72). Cap SliceScale at 0.5 and reduce to button height divided by 96 on short rows. Preserve visible controller focus. Disabled artwork alone does not block input.
- club-accent.png is a 128 × 16 white tint mask. Use the club shirt and trim as small adjacent bars below the kit and sticker controls. Use the actual two club colours under Play Tie.
- layout.json supplies sample desktop and phone dimensions and reference captions. Keep the live layout responsive. Review all states in desktop-states.jpg and phone-states.jpg.

## Placement

Keep the existing whole tap target. Place a square icon about 80% of the button height, capped at 30% of width, five pixels from the left. Centre live text in the remaining space with eight pixels of right padding. Use navy on gold and white on teal. For pressed move contents from 46.5% to 51.4% of height. On disabled use muted white and half icon opacity.

Centre formation arrows alone and keep their accessible labels. Next uses the double arrow at the right. Play Tie uses both actual fixture crests either side of its caption instead of an atlas cell. Hide missing crests rather than using the sample clubs. For long prices, locked messages, SOLD, OFFERED or DONE, preserve the correct live wording and hide conflicting icons first. Keep the existing text-only fallback during loading.

Offline checks covered 22 actions at two sample sizes and four states. Test text fitting with Roblox fonts, actual prices, long localised labels, narrow phones, controller focus and interaction in Studio before release.
