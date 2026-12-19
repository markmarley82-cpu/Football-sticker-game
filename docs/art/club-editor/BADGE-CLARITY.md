# FCG custom crest redesign

This replaces the earlier smoothing experiment. Twenty-four original illustrated emblems, sixteen silhouette options, sixteen field options, six rims, and six plate options build the same saved club choices from new layered artwork. Fixed ink and highlights sit above or below the editable colours as appropriate. No real club marks are used. League crest sheets A–F are untouched; old numeric keys, emblem order and the intentional None choice (17) remain intact.

## Studio setup

1. Upload all nine 1024×1024 transparent atlases under the game's creator account. Files are in assets/ui/custom-crest. Leave them out of published gameplay until checked.
2. On the BadgeDesigner ModuleScript in ReplicatedStorage, put the numeric ID (or rbxassetid string) for each CustomCrestBases, CustomCrestFieldsA–D and CustomCrestRimsA–B asset into attributes named CrestBases, CrestFieldsA–D and CrestRimsA–B. Set CrestEmblemsA and CrestEmblemsB to the IDs for emblems-a.png and emblems-b.png. The checked-in code does not contain invented IDs. No EditableImage or permission toggle is required.
3. Test recolouring all five colour channels; saved name/shape/id after rejoin; editor, menu, worn kit, both sides of stadium entrance, pitch centre, stands and scoreboard. Check phone at gameplay zoom. The unchanged block renderer is still used for 3D match models and flags. Without imported texture IDs the game uses its original crest rendering, not missing squares.

Offline: 1,536 shell configurations and label/crop behaviour exercised through the real mount function with mocked Roblox UI; 112 unconfigured 2D and 112 raw 3D fallback equality cases. All 448 shell cells and all emblem slots preserve crop boundaries and reserved transparency. The included contact sheet is composited from the actual atlas bytes, not a Studio capture. The two Python source generators are editable. Nothing has been installed, published or tested in Roblox Studio here.
