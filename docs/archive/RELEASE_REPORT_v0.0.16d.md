# v0.0.16d — Infrastructure & Fortification

## Scope and base
Cumulative local project v0.0.15 + v0.0.16 + v0.0.16b + v0.0.16c. Deliver only the differential against v0.0.16c. This is a Graphic Lab update, not the Autonomy & Collection milestone. No new gameplay, no save-schema change, no changed map/plot coordinates.

## Art
- **B04 — Porte / poste d’entrée** : timber gate with low roof, reinforced metal checkpoint with guardrooms (full gate), then reinforced concrete checkpoint with observation platforms. Both wall axes, full and compact spans, closed/open poses; 24 runtime PNGs.
- **B05 — Enceinte** : rough timber palisade, riveted armor and catwalk, reinforced concrete and reclaimed masonry with buttresses and parapet. 54 runtime PNGs (three levels, two axes, three lengths, three visual variants), exact original projected spans and ground alignment.
- **B06 — Point d’eau** : small canvas collector, larger cistern, network of elevated tanks. Three separate painted sprites.
- **B07 — Filtration** : modest barrel-filter shelter, purification station, advanced facility. Three separate painted sprites; third visual tier remains provisional and does not add a gameplay tier to the GDD.
- **B08 — Réserve** : small open storehouse, larger warehouse, specialized depot with hoist. Three separate painted storage illustrations, manually masked to remove their presentation background and ground art; no labels or borders in runtime sprites.
- **B09 — Couvées d’insectes** : small open rack shed, heated manufacture, industrial complex. Three reconstructed silhouettes using the original SOUPIR insect-house illustration (the final tier retains the complete original architecture). Not three wholly independent new drawings.

The 12 ordinary building sprites use the same nominal 116-unit render width and 2x2 logical plots. Visible widths in the 500px transparent canvas: B06 300/390/480; B07 280/385/470; B08 285/385/465; B09 270/390/475. Independent heights, fixed bottom margin and horizontal centering. The defenses use the exact game projection and original logical spans, with higher and thicker silhouettes at each tier. Painted architecture approximates the shared angle of B10; visual review in Godot remains required.

The source illustrations/crops and offline preparation scripts are outside the Godot runtime. Defense materials sample existing painted textures and a masonry/roof texture crop; actual runtime geometry is rendered offline, not taken from a presentation board. B01–B03, B10, B22 and the four approved families B24/B27/B32/B39 are not modified. No modifications to the simulation, generator, save system, navigation, world fog, or view code other than the displayed version in main.gd.

## Checks
833 static/independent checks PASS / 0 FAIL, some overlapping. 127 targeted checks include real catalogue/defense texture identity, mirrored axes, span endpoints, transparency, open/closed central corridor, increasing dimensions and protected approved artwork. See CHECKS_v0.0.16d.txt. Runtime smoke-test coverage is extended to the four additional placeable families. Godot not available here; no runtime execution or local visual validation is claimed.

## Installation and review
Close Godot. Extract the differential ZIP into the existing v0.0.16c directory containing game/, accept replacement, let Godot reimport the PNGs, launch F5. Check full gate opening and closing, wall segments and mixed upgrades; inspect B06–B09 on a free plot at levels I/II/III, compare scale with inhabitants and orientation with B10. Run TESTS_WINDOWS.bat locally. Next artistic order B10–B15; B10 remains a style/orientation reference, not a fully approved three-tier family. Autonomy & Collection remains the next gameplay milestone.
