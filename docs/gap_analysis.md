# Gap Analysis — *NookNook's Subs & Pubs* (Updated)

## Implemented
- Monster contact damage, hull repair, fuel/oxygen refill, defeat/stranded respawn at last pub
- Full upgrade application: engine speed, multi-torpedo salvo & damage, nuke capacity, hull armor, sonar range, cargo space, parrot tier
- Active submarine sonar ping (Tab / Q / HUD button) with expanding sonar pulse ring, synthesized sonar ping SFX (`sfx_sonar.wav`), and real-time contact & island detection
- Parrot sonar hints integrated with active sonar scan and candidate island detection
- Expanded pub shop upgrades, nuke capacity enforcement, and captain rename service
- Cargo capacity enforcement on loot and on-screen cargo management (rum jettison)
- Multi-slot save selection UI on main menu (`SLOT 1..3`) with per-slot persistence
- Real-time multi-wave trap cove combat with captain boss
- Boss phase transitions (Phase 2 enrage at 50% HP) for Kraken and deep-sea diver pirate
- SFX for torpedoes, depth charges, explosions, damage, and sonar ping without interrupting background music
- Animated sprites for submarine, shark, kraken, squid, skeleton, diver, and treasure chest
- 3D water shader backdrops, explosion particles, bubbles, light shafts
- 100% unit & fuzz test coverage across all core modules and zero GDScript LSP warnings/errors

## Remaining Gaps
Phase 9 improvement steps (see `docs/roadmap.md`):

1. Interactive world-map / region travel UI.
2. Deeper monster AI and depth scaling.
3. Expanded economy and loot (wrecks, captured pirates, scrap repairs, cosmetics).
4. Pub island depth (variable rates, unified upgrades, vessel rename, parrot tiers, fog-of-war).
5. Combat depth (homing torpedoes, ramming, decoys, telegraphs, nuke AoE/cooldown, trap-cove respawn).
6. UI/UX screens (pause, map, inventory, death screen, sonar minimap).
7. Persistence of discovered islands, region progress, settings, last pub.
8. Data-driven content (JSON/Resource definitions).
9. Presentation polish (animated title island, audio ducking, audio settings).
10. Quality pass (torpedo cleanup, leak audit, integration tests, LSP re-check).
