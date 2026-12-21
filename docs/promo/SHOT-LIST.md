# FCG League: promo shot list (for ChatGPT's trailer and store images)

Written by phone Claude, 21 Dec 2026, to go with the "PC PROMO CAPTURES FOR CHATGPT" job in JOBS.md.
Every shot is real gameplay of something that exists in the game today. How to reach each one is in the right column.

## Before recording (read first)
- **Names:** never show Mark's or the boys' Roblox names (Markiepoo9009, JohnathonClothingFan, Matthewpoo9009) or
  their real club names. Play on a test account in Studio's test stores, name the club something promo-friendly in
  CREATE YOUR CLUB (e.g. "Harbour Rovers"), and turn off the Roblox name tag / leaderboard / chat (Esc menu, or
  StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) in a test-only line that is NOT saved).
- **Clean screen:** no Studio window frames, Output, Explorer or the Device Simulator frame; no test overlays.
  1920x1080 (16:9). Daytime. Reduced Motion off. Sound on.
- **A good-looking save:** a team with a few shiny 4-5 star cards and a LEGEND (open Legendary packs on the test
  account), stands upgraded to level 4, a designed kit and badge, some matches played so the Hall of Fame, league table
  and achievements have something in them. All earned by playing in the test store: nothing faked or drawn in.
- **Video: the PC does it all, nothing for Mark.** Studio's MCP screenshots but doesn't record video, so record the
  screen from the PC's own shell with ffmpeg (install with winget install Gyan.FFmpeg if missing), e.g. while Studio
  plays full screen: `ffmpeg -f gdigrab -framerate 30 -i desktop -f dshow -i audio="Stereo Mix" -t 12 -c:v libx264
  -crf 26 -preset fast -pix_fmt yuv420p clip.mp4` (or `-i title="Roblox Studio"` to grab just that window; if there is
  no Stereo Mix device, record without sound and say so in the index). Trim with ffmpeg -ss/-t.
- **Files:** stills as PNG in docs/qa/pc-promo/. Video clips 6-12 s, H.264 MP4, keep each under ~10 MB (1080p, 30 fps,
  medium quality) so the repo doesn't get huge; anything bigger goes to Mark's Google Drive instead and the index
  says where. Index: docs/qa/pc-promo/INDEX.md (file, what it shows, build/version, anything not captured and why).

## Priority 1: the trailer moments (clips + stills)
| # | Shot | How to get it |
|---|---|---|
| 1 | **Free kick to goal to celebration** | Play a NORMAL match in 3D until a FREE KICK! choice comes up (foul 25 yards out), pick SHOOT, tap a top corner, stop the power bar in the green; goal, the 3D celebration (pick a showy one first: Club Studio > GOAL CELEBRATIONS), the GOAL card. Several tries may be needed. |
| 2 | **Pack opening in the world** | Open a Gold or Legendary pack from PACKS (window open, character standing in open space): pack rises over the player's head, strip tears, cards flip lowest to highest, a shiny / 5-star / LEGEND with beams. The sounds matter here. |
| 3 | **Arriving at the stadium** | Walk (or sprint: Shift) down the matchday street to your ground's gate before a home match: queue of fans in kits, stalls, freestyler doing keep-ups, the stadium with fans in the seats. A slow camera pan of the full stands (level 4). |

## Priority 2: every feature, one clip or still each
| # | Feature | How to get it |
|---|---|---|
| 4 | Create your club | New test save: CREATE YOUR CLUB wizard, name, badge, kit (turning preview), stadium name, "Your club is ready!" |
| 5 | Kit designer / badge studio | Club Studio > DESIGN TEAM KITS / DESIGN CLUB BADGE; then WEAR KIT so the avatar wears it in the world |
| 6 | Sticker book | STICKER BOOK: a page with shiny cards, the 3D player on a card, a completed page with its gold star |
| 7 | Squad and card levels | SQUAD: card details with LV ribbon and XP |
| 8 | Tactics | TACTICS: the real cards on the pitch, a red out-of-position card, AUTO PICK fixing it |
| 9 | Team talk | Before kick-off: THEM v YOU strip, COUNTER THEM button |
| 10 | Coin toss | HEADS / TAILS and the coin spin |
| 11 | Quick choices | A corner (NEAR / FAR / SHORT) card, then the delivery played out in 3D |
| 12 | Your shot / your save | YOUR SHOT (aim + power bar) and YOUR SAVE (keeper's view, dive) |
| 13 | Cards and the ref | A booking: the ref shows the card in 3D, BOOKED! headline |
| 14 | Subs | SUBS button mid-match, a sub coming on (the announcer) |
| 15 | Full time + Man of the Match | The full-time card with coins and the MAN OF THE MATCH panel |
| 16 | League | PLAY > LEAGUE: table, fixtures, PLAY NEXT FIXTURE |
| 17 | Cups and Champions League | CUPS & CHAMPIONS LEAGUE screens; a server cup needs 2+ players (Studio Test > Clients: 2); the League Arch with NEXT FINAL / LIVE |
| 18 | League Arch and the Hall of Fame | Walk to League Arch (or the TO LEAGUE ARCH pad): the arch, the tunnel, then inside the Hall of Fame (lit boards, photos, gold statue). Boards fill only from real matches, so play some first. Wire GPT's Round 17 art first if possible. |
| 19 | Scout and young prospects | MY CLUB > SCOUT: opponent report; send a scout, the prospect card and growth bar |
| 20 | Market and trading | MARKET: BUY list; TRADE & SELL; a face-to-face trade needs 2 players (Test > Clients: 2) |
| 21 | Stadium upgrades | YOUR GROUND: buy a stands level and see the ground rebuild bigger |
| 22 | Challenge / derby | Needs 2 players: walk to the other player's ground, Challenge: DERBY DAY |
| 23 | Rewards | Daily streak card, MISSIONS, ACHIEVEMENTS (a pop-up unlocking), GOAL CELEBRATIONS collection |
| 24 | The town | Wide shots of the town, the streets on a match day, the league TV |
| 25 | Phone | A few of the above in Studio's Device Simulator (iPhone, sideways) to show it works on phones |

## Not to show
- Anything not in the game (no mock-ups as gameplay), the Robux shop as a big feature (it's looks only; a brief look
  is fine), countdowns or "limited time" wording (there are none: keep it that way in the promo too), real players'
  names or the boys' accounts.
