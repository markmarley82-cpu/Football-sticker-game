# Audio sources

Every recorded sound in the game, where it came from and its licence, so any of them can be swapped later.
CC BY ones must also be in the game's AUDIO CREDITS list. That list is MatchSounds.CREDITS (src/MatchSounds.lua), shown on SHOP > CREDITS.

## In use (or waiting for Mark to import)

| Game sound | Tune / what | Source | Credit | Licence |
|---|---|---|---|---|
| crowd_loop | terrace bed (St. Pauli v Bochum) | https://pixabay.com/sound-effects/people-soccer-stadium-game-fcsp-vs-buchum-25743/ | Pixabay | Pixabay Content Licence |
| crowd_cheer (old, kept as a fallback id in MatchSounds) | big arena goal | https://pixabay.com/sound-effects/city-football-game-in-a-big-arena-31575/ | Pixabay | Pixabay Content Licence |
| crowd_groan | disappointment | https://pixabay.com/sound-effects/people-crowd-disappointment-reaction-352718/ | Pixabay | Pixabay Content Licence |
| crowd_ooh (old, kept as a fallback id in MatchSounds) | shocked gasp | https://pixabay.com/sound-effects/people-crowd-shocked-reaction-352766/ | Pixabay | Pixabay Content Licence |
| crowd_applause | applause | https://pixabay.com/sound-effects/people-sound-effect-crowd-applause-and-cheering-237756/ | Pixabay | Pixabay Content Licence |
| fcg_chant_saints = crowd_chant (99139892594217) | When the Saints, Southampton v Hull, St Mary's | https://freesound.org/people/Quistard/sounds/237677/ | Quistard | CC BY 3.0 |
| fcg_uk_goal = crowd_cheer (117061136188916) | home goal, St Mary's | https://freesound.org/people/Quistard/sounds/237678/ | Quistard | CC BY 3.0 |
| fcg_uk_ooh = crowd_ooh (107351855816718) | near-miss ooh, St Mary's | https://freesound.org/people/Quistard/sounds/237682/ | Quistard | CC BY 3.0 |
| fcg_uk_miss = crowd_miss (127568510437194) | free-kick near miss, Griffin Park | https://freesound.org/people/paulw2k/sounds/196464/ | paulw2k | CC BY 4.0 |
| fcg_uk_final_roar = crowd_final_roar (119930519264607) | large crowd roar, Wimbledon | https://freesound.org/people/Dan_AudioFile/sounds/654085/ | Dan_AudioFile | CC BY 4.0 |

## Club chants: not used, and why

ChatGPT's issue #37 lists leads for 21 terrace tunes. Apart from When the Saints, every lead is a YouTube video or a
FanChants.com track with an unknown or paid licence, and most of the songs themselves are still in copyright
(You'll Never Walk Alone, Blue Moon, Hala Madrid, Blue Is the Colour, Go West, Seven Nation Army, Sweet Caroline,
Amarillo, Que Sera Sera, Can't Take My Eyes Off You, Fields of Athenry, Heigh-Ho...). Claude won't rip those
recordings into the game: it would put someone else's recordings on Mark's Roblox account, which can bring a
copyright strike. So the club puns go on the tunes we have free recordings for (When the Saints so far) and a
club's line flashes up while that crowd sings. Swap in a licensed recording any time by adding a row above.

## Chants (20 Dec 2026, Mark: download the YouTube clips; his call on rights)
Cut with ffmpeg to about 20 s (loudness -18 LUFS, fades), files in assets/audio/chants/.
| File | Source | From |
|---|---|---|
| chant_amarillo.ogg | https://www.youtube.com/watch?v=myBbOIdwUGo (Scotland fans, Euro 2024; maratoni fussball shop) | 1:27 |
| chant_sweet_caroline.ogg | https://www.youtube.com/watch?v=jPkNBo4_rpM (Northern Ireland fans, Lyon, Euro 2016; Franz Elsass) | 0:44 |
| chant_sailing.ogg | https://www.youtube.com/watch?v=lpCoH7IUAzY (No One Likes Us / Sailing, Millwall away at Reading) | 0:07 |
| chant_blue_is_the_colour.ogg | https://www.youtube.com/watch?v=WeCSADzcsRc (Mark's link) | 0:16 |
| chant_hi_ho_silver_lining.ogg | https://www.youtube.com/watch?v=ArXxAkFnDmY (Wolves fans, Mark's link) | 0:04 |
| chant_who_ate_all_the_pies.ogg | https://www.youtube.com/watch?v=UP0ozXF2VMY (Mark's link) | 0:07 |
Not got: Liquidator (https://www.youtube.com/watch?v=0tI_nXgROw0): YouTube refused the download (403, then no format).
