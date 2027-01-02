# FCG Football Town

The playable layout comes from `src/TownArt.lua` and the plot lifecycle in `src/StickerServer.lua`. The PNG and layout.json show the original visual concept. Neither is loaded by the game.

## Playing

- Visit any gold number outside the eight permanent shops and use the prompt. The first stamp starts the clock. Each new shop counts once. Follow the suggested shop or choose any route. The eighth stamp shows the time and personal best for this session. Wait three seconds to start another lap.
- Follow the Five Shots sign through a vacant neighbourhood to its training green. Use the gold spot to shoot, then move to the next lit spot. The fifth goal gives a time and a personal best for that pitch. The spot resets after 12 seconds of inactivity. A new stadium ends any run on that site.
- Both activities are free. They change no inventory, currency, progression or saved data.

## Studio checks before publishing

Sync TownArt to ReplicatedStorage and StickerServer to ServerScriptService together. Keep the existing Notice event and StickerBook client. No additional assets, remotes or save migration are required.

1. Join solo and check the five neighbourhoods. Walk the main road, both stadium streets, crossings and side streets. Check the view from the manager camera and the gate of an upgraded ground.
2. Try the gold prompts on phone, tablet and gamepad. Check that the next-shop tip remains legible while sprinting. Repeat a shop and finish a second lap.
3. With two clients, try the same pitch and leave a run idle. Join another manager during a shot. Visitors on the changing site should land at its street link and other players should stay put.
4. With six grounds, confirm the eight shop stops remain available. Leave and rejoin to check the green returns and clears cleanly. Check frame rate on a phone in the one-manager case.

Automated coverage is in tests/streets.lua and tests/plots.lua. The Luau stand-ins do not measure Roblox rendering, input or device performance.
