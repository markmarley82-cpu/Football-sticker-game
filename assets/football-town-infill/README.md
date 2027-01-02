# FCG Football Town

The playable layout comes from `src/TownArt.lua` and the plot lifecycle in `src/StickerServer.lua`. The PNG and layout.json show the original visual concept. Neither is loaded by the game.

## Playing

- Visit any gold number outside the eight permanent shops and use the prompt. The first stamp starts the clock. Each new shop counts once. Follow the suggested shop or choose any route. The eighth stamp shows the time and personal best for this session. The first full lap of each UTC day offers **100 coins or one Matchday Pack**. Choose one before midnight UTC. Missed the card? Use any post again after three seconds, even after rejoining. Once claimed, repeat laps are for time only.
- Follow the Five Shots sign through a vacant neighbourhood to its training green. Use the gold spot to shoot, then move to the next lit spot. The fifth goal gives a time and a personal best for that pitch. The spot resets after 12 seconds of inactivity. A new stadium ends any run on that site.
- Both activities are free. The server checks eight distinct stops and saves the offer day and claim day with the normal balances. Older profiles start without a claim. Five Shots is for time only.

## Studio checks before publishing

Sync TownArt to ReplicatedStorage, StickerServer to ServerScriptService and the existing StickerBook LocalScript together. The reward card uses Notice and ClubAction. No additional assets, remotes or save migration are required.

1. Join solo and check the five neighbourhoods. Walk the main road, both stadium streets, crossings and side streets. Check the view from the manager camera and the gate of an upgraded ground.
2. Try the gold prompts on phone, tablet and gamepad. Check that the next-shop tip remains legible while sprinting. Repeat a shop. Let the prize card time out, rejoin, use a post and claim. Check that a repeat lap cannot pay again. Test the other choice with the second account.
3. With two clients, try the same pitch and leave a run idle. Join another manager during a shot. Visitors on the changing site should land at its street link and other players should stay put.
4. With six grounds, confirm the eight shop stops remain available. Leave and rejoin to check the green returns and clears cleanly. Check frame rate on a phone in the one-manager case.

Automated coverage is in tests/streets.lua, tests/plots.lua and tests/sessionlock.lua. The Luau stand-ins do not measure Roblox rendering, input or device performance.
