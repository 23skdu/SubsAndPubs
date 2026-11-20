# Gap Analysis — *NookNook's Subs & Pubs*

Comparison of `docs/design.md` vs current implementation.

## Implemented
- Project scaffold, autoloads, scene routing
- Title screen, name entry, underwater scene
- Submarine controller (basic), survival systems
- Monster/treasure/torpedo actors and spawning
- Pub/trap island scenes and shop UI (basic)
- Core systems with unit tests (combat, loot, islands, upgrades, cargo, pub shop, hull, sonar, pirate cove, parrot)
- Save/load, upgrades, progression basics
- Web export + GitHub Pages workflow

## Gaps
1. Visuals are placeholders (ColorRects); no sprite art or animations.
2. Monster AI is minimal; no boss phases (Kraken, diver pirate).
3. Combat is auto-resolve in trap coves; no real-time submarine combat.
4. Loot hauling/cargo weight not enforced in gameplay.
5. Fuel/oxygen not fully integrated with travel and pub refill.
6. Upgrades not applied to submarine stats (engine speed, sonar, cargo).
7. Parrot navigation not integrated into world map/sonar UI.
8. Pub shop lacks full upgrade menu and rename service.
9. Trap coves lack multi-wave combat and defeat consequences.
10. No SFX/VFX/juice, parallax, bubbles, light shafts.
11. No procedural region generation or world map travel UI.
12. Only one save slot; no leaderboards/permanent progression.
13. No accessibility options or mobile controls.
14. No dead-code/coverage scripts (Skully-style verification).
15. No real trailer/store media assets.
