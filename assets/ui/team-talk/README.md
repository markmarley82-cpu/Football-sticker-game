# FCG League Round 13: Team Talk

35 transparent PNG assets for the pre-match and half-time talk, plus contact sheets. This is art only: no script edits, Roblox imports, or Studio checks.

| Files | Size | Use |
| --- | --- | --- |
| style-attack.png, style-passing.png, style-defend.png | 512×512 | Charging boot, passing triangle, shield. NEUTRAL maps to PASSING. Checked with 48px previews. |
| style-ring-theirs.png, style-ring-yours.png | 512×512 | Transparent red opponent ring and green player ring. Mount over the same icon; label sides in the UI too. |
| counter-wheel.png | 1024×1024 | ATTACK → PASSING → DEFEND → ATTACK. Each arrow points from winner to the style it beats. |
| formation-[name].png, formation-empty.png | 512×384 | Nine white-dot 11-player boards, plus a blank board. Attack up, goalkeeper bottom. |
| coach-pointing.png, coach-fist-pump.png, coach-thinking.png | 768×1024 | Three poses of one original coach, transparent. Keep the same bounding frame at placement. |
| vs-badge.png | 512×512 | Centre badge for the matchup. |
| counter-burst.png | 1024×512 | Static, non-flashing confirmation when counter is tapped. |
| tip-*.png | 480×320 | Seven text-free situations with two perspectives each. Teal dots = you, coral dots = them, gold arrows = movement. |

Use the player's side and opponent from the current fixture, including away fixtures. Use live formation, coach position, and labels from the current screen: the cards are decoration, not input targets. Only show the wheel as a teaching image, not as a gate before Play. Formation dots are already printed white on the nine convenience boards. To recolour just the dots, use the blank board with the 11 positions in formation-dots.json; do not tint the whole board or add a second set of dots. Report actual phone render scale and one tap for the counter control at both team talks, separately from this offline proof.

## Round 13 corrections for kick-off and half-time

See [the updated proof](FCG-Team-Talk-Corrections.jpg) for the current wheel and tips. It supersedes those sections of the original contact sheets.

If the first batch was imported, replace counter-wheel.png, tip-pin-wing-backs.png and tip-back-five-soaks-it-up.png. Add tip-open-flank-left.png and the seven -theirs.png variants. Reuse the other IDs.

Use manifest.json → tip_by_note_subject at both talks. Select the team the note is about (first named club in the current engine strings). The "you" entry is for the player's club and "them" for its opponent, regardless of venue. Teal always marks the user's team. Coral always marks their opponent. The arrows describe movement, including pressure against the subject. Do not tint the boards. Fall back to coach-pointing if the subject or situation is ambiguous.

- Back five uses the defending team as the subject. Pinning uses the attacking team. Both boards show five defenders.
- Select the flank from the attacking wing, never from the missing full-back. Right wing uses the original filename. Left wing uses the new mirrored board. Both attack upwards.
- Present the wheel at the largest available square in How It Works. Use the same counter mapping at half-time. Keep the kick-off and second-half controls reachable. Check both match phases, both subjects, both wings and Reduced Motion on phone and desktop in Studio.
