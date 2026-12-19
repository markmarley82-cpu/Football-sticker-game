# FCG League matchday streets

Art for review. The 36-second film is an offline render using the model geometry. The stadium shell, road, crossing, confetti and captions are preview scenery. Studio import, live behaviour and mobile performance remain untested.

## Model library

Import each RBXMX as a separate model in an empty Studio scene. Keep the originals in storage and clone the individual named children. All 939 parts are anchored with collision, touch and query disabled. There are no scripts.

- Supporters holds 12 figures including Paddy in a flat cap, Nia and Finn, Jules the superfan and Rocket the fox.
- StreetProps holds ten pieces including food carts, merchandise, gates, flags and the trophy photo spot. The four transparent PNG icons are optional artwork for menus or stall signs.
- Vehicles holds two coaches and an open-top bus. The vehicles drive along negative X. The figures and signs face positive Z.

The origin in models.json is the authored ground anchor in the source file. Subtract it from each authored part position before placing the model. If Studio moves the whole library on import, compensate for that shift too. The default bounding-box centre can differ from the ground anchor.

## Club colours and movement

Map part suffixes _Home and _Trim to the home kit colours and _Away and _AwayTrim to the visitors. Keep other materials fixed. ClubBadge parts mark positions for the saved club crest. The examples use simple colour blocks and generic badges. Live kit patterns and crest application need builder support.

Each motion.json track gives a model, duration in seconds, ordered group/part paths and 16 evenly spaced looping poses. Each pose entry gives the group name, XYZ position relative to the ground anchor, then three XYZ basis columns for CFrame.fromMatrix. Match entries to paths by index. Interpolate to the next frame and wrap to frame zero. Move the ground anchor separately for walking. Use different starting phases for neighbours. These are pose data for the builder, not published animation IDs.

## Staging

placement.json gives example positions for an empty forecourt. Leave the central lane free. Face arriving groups towards negative Z and reverse direction after the game. The preview shows both win and defeat reactions. Use the existing attendance factor to scale street numbers. The four example counts are art direction only. Limit animated figures to nearby groups and profile on mobile before increasing density.

- With Tea Hut active, omit the right-hand shop and photo stand or relocate them. With Club Shop active, omit the left food row and vendors or move them outside its footprint. Check flags against both roofs and artwork against each ground variant.
- Replace the existing arrival coach when using the new away coach. Reserve the team coach for major fixtures. Keep the parade lane clear of both coaches.
- For a cup win, attach the deck group to OpenTop using the local offsets and apply the cheer tracks. The trophy has its own scale. Trigger confetti separately.
