# Football town • empty stadium sites

![Target view](FCG-Football-Town.png)

Mark wants one connected town from the screenshot viewpoint. This is concept art and layout data for Claude to implement in Studio. Keep the existing HUD, stadium, main road, crosses and League Arch. The picture illustrates density rather than exact geometry.

## Placement

The JSON gives world X/Z centres and footprint sizes in studs for all six sites. Coordinates already account for the south row. Use only vacant sites. Roads start at |Z| = 28 where TownArt's street links finish. Join footways around bends, add crossings and keep the central sightline clear. Continuous grass beneath vacant sites must cover the grey checkerboard even when the place floor is not named Ground. Check actual site boundaries and heights against Studio before placing parts.

Reuse TownArt townhouse and shop details. Face front and rear rows toward the cross street and side rows toward their lanes. Use terraced runs, navy roofs, warm brick, teal striped awnings, benches and grouped trees. Keep training greens decorative and avoid fake interaction prompts. Use low-detail merged rows at distance, anchored non-colliding decorative parts and no new per-frame scripts.

## Lifecycle and acceptance

In StickerServer coordinate with claimPlot and freePlot. Remove a site's scenery before building its stadium. Restore only if it remains vacant after waiting players get their plots. Handle delayed initial town creation and retries without duplicating scenery. Keep paths traversable and players clear of new structures. Test 1, 3 and 6 owners, a departure and immediate reassignment. Compare phone performance and the original camera view. No overlapping stadiums or blocked exits.
