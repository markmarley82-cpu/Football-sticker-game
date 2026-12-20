# FCG League Round 13: Team Talk

27 transparent PNG assets for the pre-match and half-time talk, plus contact sheets. This is art only: no script edits, Roblox imports, or Studio checks.

| Files | Size | Use |
| --- | --- | --- |
| style-attack.png, style-passing.png, style-defend.png | 512×512 | Charging boot, passing triangle, shield. NEUTRAL maps to PASSING. Checked with 48px previews. |
| style-ring-theirs.png, style-ring-yours.png | 512×512 | Transparent red opponent ring and green player ring. Mount over the same icon; label sides in the UI too. |
| counter-wheel.png | 1024×1024 | ATTACK → PASSING → DEFEND → ATTACK. Each arrow points from winner to the style it beats. |
| formation-[name].png, formation-empty.png | 512×384 | Nine white-dot 11-player boards, plus a blank board. Attack up, goalkeeper bottom. |
| coach-pointing.png, coach-fist-pump.png, coach-thinking.png | 768×1024 | Three poses of one original coach, transparent. Keep the same bounding frame at placement. |
| vs-badge.png | 512×512 | Centre badge for the matchup. |
| counter-burst.png | 1024×512 | Static, non-flashing confirmation when counter is tapped. |
| tip-*.png | 480×320 | Six text-free board illustrations. Teal dots = you, coral dots = them, gold arrows = movement. |

Use the player's side and opponent from the current fixture, including away fixtures. Use live formation, coach position, and labels from the current screen: the cards are decoration, not input targets. Only show the wheel as a teaching image, not as a gate before Play. Formation dots are already printed white on the nine convenience boards. To recolour just the dots, use the blank board with the 11 positions in formation-dots.json; do not tint the whole board or add a second set of dots. Report actual phone render scale and one tap for the counter control at both team talks, separately from this offline proof.
