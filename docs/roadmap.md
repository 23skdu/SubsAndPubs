# Roadmap — *NookNook's Subs & Pubs*

## Phase 0 — Foundation
- [x] Create `project.godot` (Godot 4.7.2)
- [x] Set up folder structure (`scenes/`, `scripts/`, `assets/`, `data/`, `tests/`)
- [x] Autoloads: `GameState`, `Economy`, `SaveSystem`
- [x] New-game flow: Pirate Name + Vessel Name entry
- [x] Title screen: deserted-island treasure-chest scene + pirate shanty music

## Phase 1 — Core Navigation
- [x] Underwater scene template with parallax + physics
- [x] Submarine controller (thrust, ballast, buoyancy, collisions)
- [x] World map / region graph between scenes
- [x] Fuel & oxygen systems

## Phase 2 — Combat & Monsters
- [x] Monster spawner with depth-based tables
- [x] Sharks, squids, skeleton pirates
- [x] Bosses: Kraken, deep-sea diver pirate
- [x] Torpedo & nuke missile weapons

## Phase 3 — Islands & Economy
- [x] Pub island scenes & shop UI
- [x] Rum ⇄ Gold trade
- [x] Armory (torpedoes, nuke missiles, parrot)
- [x] Trap cove islands & pirate fights
- [x] Loot hauling / cargo system

## Phase 4 — Progression & Polish
- [x] Upgrades (hull, engine, sonar, cargo, parrot tiers)
- [x] Save/load per slot
- [x] Audio, VFX, juice
- [x] Balancing pass

## Phase 6 — Sprite Art & Animation (10 steps)
- [x] Generate base sprite set for submarine, monsters, treasure, islands, torpedoes
- [x] Create sprite sheets with idle/move/attack/death animation frames
- [x] Replace ColorRect placeholders with AnimatedSprite2D nodes
- [x] Add parallax water, light shafts, bubbles, and debris VFX
- [x] Implement boss animation states (Kraken tentacles, diver suit)
- [x] Add UI icons for gold, rum, ammo, upgrades, parrot
- [x] Integrate sprite animations with gameplay events (damage, loot, victory)
- [x] Add particle effects for explosions, splashes, and smoke
- [x] Optimize sprite atlases and import settings for web export
- [x] Produce trailer/store promotional image and final media assets

## Phase 5 — Release
- [x] Playtest & bug bash
- [x] Export builds
- [x] Store page & trailer

## Phase 7 — Gap Fixes
- [x] Make monsters damage the submarine on contact
- [x] Add submarine damage flash and hull repair at pubs
- [x] Refill fuel and oxygen at pub islands
- [x] Apply purchased upgrades to submarine stats
- [x] Add parrot sonar hints to underwater HUD
- [x] Expand pub shop with all upgrades and rename service
- [x] Add defeat consequences and respawn at last pub
- [x] Implement multi-wave trap cove combat
- [x] Enforce cargo capacity when collecting loot
- [x] Add SFX for torpedoes, depth charges, damage, and UI
- [x] Add save slot selection UI
- [x] Add accessibility and mobile control options
- [x] Add procedural region generation and travel UI
- [x] Add animated sprites for squid, skeleton, diver, treasure
- [x] Upgrade main menu and game to full 3D scenes
- [x] Improve store page and trailer media

## Phase 8 — Remaining Gap Fixes
- [x] Implement real-time trap cove combat waves
- [x] Apply hull, sonar, cargo, and parrot upgrades to gameplay
- [x] Integrate parrot with sonar detection and hints
- [x] Add loot hauling UI and cargo management
- [x] Add save slot selection UI
- [x] Add accessibility and mobile control options
- [x] Upgrade main menu and game to full 3D
- [x] Add animated sprites for treasure chest and bosses
- [x] Implement boss phases for Kraken and diver pirate
- [x] Improve store page and trailer media
- [x] Add submarine active sonar ping with sound effects (`sfx_sonar.wav`), expanding wave VFX, and contact detection
- [x] Achieve 100% unit/fuzz test coverage and zero LSP diagnostics

## Gap Analysis (current)

Compared against `docs/design.md`, the core loop is playable end-to-end, but the
following areas remain shallow and are targeted by Phase 9:

- **Navigation** — region graph exists (`WorldMap`, `RegionGenerator`) but is not
  surfaced as an interactive travel UI; transitions are hard-wired to fixed
  pub/cove buttons.
- **Monsters** — AI is generic (move-toward-target); no squid grabs/ink, skeleton
  harpoons, passive mobs, depth-scaled stats, or boss-only treasure guards.
- **Economy/Loot** — no wreck scavenging, captured-pirate drops, scrap-based
  repairs, cosmetic hull parts, or varied chest loot tables.
- **Pub islands** — rum↔gold rate is fixed; shop lacks a unified upgrades menu,
  vessel rename, parrot-tier effects, and fog-of-war discovery feedback.
- **Combat** — torpedoes are straight only (no homing/ramming/decoys), enemies
  do not telegraph, nukes have no AoE radius/cooldown, and trap-cove defeat
  sends the player to the main menu instead of respawning at the last pub.
- **UI/UX** — no pause menu, map, inventory, death screen, or sonar minimap
  with fog of war.
- **Persistence** — saves omit discovered islands, region progress, settings,
  and last-pub location.
- **Data** — monster/loot/island definitions are hard-coded rather than data-driven.
- **Presentation** — title screen lacks animated island details (swaying palms,
  coins, crab, parrot), UI volume ducking, and an audio settings screen.
- **Quality** — torpedoes are never freed on miss (accumulation), and
  trap-cove/underwater flows lack integration tests.

## Phase 9 — Improvement Steps (10)
- [ ] 1. Implement an interactive world-map / region travel UI that consumes fuel and time and replaces the fixed pub/cove transition buttons.
- [ ] 2. Deepen monster AI and scaling: squid grabs/ink clouds, skeleton harpoon attacks, passive mobs, depth-scaled stats, and boss-only treasure guards.
- [ ] 3. Expand economy and loot: wreck scavenging, captured-pirate drops, scrap-based hull repairs, cosmetic hull parts, and richer varied chest loot tables.
- [ ] 4. Flesh out pub islands: variable rum↔gold rates, a unified upgrades menu, vessel rename service, parrot-tier effects, and fog-of-war discovery feedback.
- [ ] 5. Deepen combat: homing torpedoes, ramming, ink/noise decoys, enemy telegraphs, nuke AoE radius with cooldown, and trap-cove defeat respawn at last pub.
- [ ] 6. Add core UI/UX screens: pause menu, map, inventory, death screen (vessel name, gold lost, restart from last pub), and a sonar minimap with fog of war.
- [ ] 7. Extend persistence: save discovered islands, region progress, settings, and last-pub location across slots.
- [ ] 8. Make content data-driven: move monster, loot, and island definitions into JSON/Resource files under `data/`.
- [ ] 9. Polish presentation: animate the title-screen island (swaying palms, glinting coins, crab, parrot), duck music under UI clicks, and add an audio settings screen.
- [ ] 10. Quality pass: free torpedoes on miss/timeout, audit and fix memory leaks and orphaned nodes, add integration tests for underwater/trap-cove flows, and re-verify LSP diagnostics.

## Deep Gap Analysis Findings

### Resolved in this pass
- [x] Economy inversion: gold now buys rum; rum powers the submarine (fuel alias retained for compatibility).
- [x] Torpedo hit detection was disconnected (Area2D signals never wired); torpedoes now damage monsters on contact.
- [x] Monster death could emit `defeated` multiple times; guarded with a `_dead` flag.
- [x] Async `await` frees (treasure chest, explosion, submarine flash) could run on freed instances; added `is_instance_valid` guards.
- [x] Explosion VFX could be parented to the wrong/missing node; now parents to the projectile's parent.
- [x] Torpedo/depth-charge cleanup on miss/timeout retained (lifetime + queue_free).
- [x] Deadcode check passes; coverage check passes (17 core modules, 100%).
- [x] Persistence extended: discovered islands, region progress, settings, last-pub location.
- [x] Monster depth-scaled stats added (`MonsterSpawn.stats_for`).
- [x] Parrot tier-aware hints (`Parrot.hint_for` tier param).
- [x] Nuke AoE radius and cooldown exposed (`Combat.nuke_radius`, `nuke_cooldown_seconds`).
- [x] Scrap-based repair cost helper (`Hull.repair_cost`).
- [x] Richer chest loot scaling by depth (`LootTable.roll_chest` depth param).
- [x] Variable rum/gold exchange rate by depth (`Economy.rum_value_for_depth`).
- [x] Trap-cove defeat now respawns at pub island with refilled hull/rum/oxygen.
- [x] Data-driven monster pools via `data/monsters.json` and `ContentDB`.

### Open findings to resolve
- [ ] No pause menu, map, inventory, death screen, or sonar minimap with fog of war.
- [ ] No interactive world-map/region travel UI consuming fuel (rum) and time.
- [ ] Monster AI is generic move-toward-target; missing squid grabs/ink, skeleton harpoons, passive mobs, boss guards.
- [ ] Economy/loot lacks wreck scavenging, captured-pirate drops, cosmetics.
- [ ] Pub islands lack unified upgrades menu, vessel rename, fog-of-war feedback.
- [ ] Combat lacks homing torpedoes, ramming, decoys, enemy telegraphs.
- [ ] Content partially data-driven; extend JSON/Resource coverage to loot and islands.
- [ ] Title screen lacks animated island details, UI volume ducking, and audio settings.
- [ ] Integration tests for underwater/trap-cove flows remain shallow (no combat assertions).
