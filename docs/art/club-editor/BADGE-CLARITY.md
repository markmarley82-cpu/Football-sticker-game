# Custom badge clarity

The custom editor's older centre icons used 13-column pixel art, which showed square steps even when the badge itself was sampled at higher resolution. This revision smooths their outlines and blends edge coverage for transparent 2D mounts without requiring EditableImage, a setting change, uploads, or new Roblox assets. It keeps the existing numeric design and display names. The built-in club badge atlases are not involved.

Badge.mount serves the editor, HUD, world badge surfaces and the wearable shirt's SurfaceGui. Badge.rects is unchanged for the block-based 3D match view, flags and other legacy providers, so those can still look blocky at close range. This change is not a 3D rendering rewrite.

Offline: 28 presets/classic selections, 308 old/new mount comparisons at 21–280 px, and 112 old/new 3D-grid equivalence cases. Old and current badge key formats still decode; the mount does not mutate saved designs. Paint grouping and a per-mount budget bound frame count. In the mock, the maximum across the sampled combinations was 1,497 new vs 2,301 old; the revised renderer does create more frames for some previously low-res simple presets. No FPS or memory estimate should be treated as a Studio measurement.

Studio acceptance: reload an already-saved custom badge with nondefault colours; check a rounded and sharp-edged preset in the editor, header, worn shirt, centre circle, entrance, stands and screen. Check both nearby and other-player views in a populated private server and monitor frame time while changing palettes on a lower-memory phone. Existing A–F league badges and match fallback must remain as before. The offline JPG shows six examples built from the old and new renderer output, not a screenshot.
