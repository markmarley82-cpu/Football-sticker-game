# Round 2: card clarity and player level art

High Kick shows the kick in profile with the boot connected to the leg and both
visible hands away from it. Backflip has a bigger diagonal, tucked mid-air
silhouette and a rotation arc. Both use the real match-player geometry and the
existing appearance resolver; only the collectible illustrations change. Keep
the original move keys and their existing match animations.

The five level badges are transparent 128×128 PNGs, from bronze to diamond.
The numeral and silhouette identify the level even without the colour.
Use the current level field, not XP or a separate unlock. Target the existing
sticker ribbon slot; leave room for rating, player name, crest and card art.
Don't change XP, price, player stats, card tiers or who can earn levels.
Keep an accessible level label and the current text ribbon as a missing-asset
fallback. The live card ribbon is only shown when that screen would already
show a level; this art does not change that behavior.

Compare in the same picker at 66px on phone, and check the badge at 32px
against both standard and rare card art. Offline checks: decoded 4/4
replacement PNGs at 512×512 and 5/5 badge PNGs at 128×128; alpha corners
verified, both card revisions compared at 66 px and all five badges at 32 px.
The old IDs in bindings.json are for locating the two runtime fields, not new
uploads. No Roblox Studio import or device test was run by this art PR.
