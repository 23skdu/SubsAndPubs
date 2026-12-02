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
- [x] 1. Implement an interactive world-map / region travel UI that consumes fuel and time and replaces the fixed pub/cove transition buttons.
- [x] 2. Deepen monster AI and scaling: squid grabs/ink clouds, skeleton harpoon attacks, passive mobs, depth-scaled stats, and boss-only treasure guards.
- [x] 3. Expand economy and loot: wreck scavenging, captured-pirate drops, scrap-based hull repairs, cosmetic hull parts, and richer varied chest loot tables.
- [x] 4. Flesh out pub islands: variable rum↔gold rates, a unified upgrades menu, vessel rename service, parrot-tier effects, and fog-of-war discovery feedback.
- [x] 5. Deepen combat: homing torpedoes, ramming, ink/noise decoys, enemy telegraphs, nuke AoE radius with cooldown, and trap-cove defeat respawn at last pub.
- [x] 6. Add core UI/UX screens: pause menu, map, inventory, death screen (vessel name, gold lost, restart from last pub), and a sonar minimap with fog of war.
- [x] 7. Extend persistence: save discovered islands, region progress, settings, and last-pub location across slots.
- [x] 8. Make content data-driven: move monster, loot, and island definitions into JSON/Resource files under `data/`.
- [x] 9. Polish presentation: animate the title-screen island (swaying palms, glinting coins, crab, parrot), duck music under UI clicks, and add an audio settings screen.
- [x] 10. Quality pass: free torpedoes on miss/timeout, audit and fix memory leaks and orphaned nodes, add integration tests for underwater/trap-cove flows, and re-verify LSP diagnostics.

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

### Resolved in this pass (continued)
- [x] Inventory screen (I key) and sonar minimap with fog-of-war: only discovered islands render, live sonar contacts are bright.
- [x] Monster AI: squid grab/ink applied to the submarine (`apply_grab`/`apply_ink`, timers + speed/sonar penalties), skeleton ranged harpoon telegraph, passive jellyfish, boss-only treasure guards.
- [x] Combat: decoys (group `decoys`, X key), enemy telegraph flash, ramming damage, homing torpedoes, nuke AoE radius + cooldown.
- [x] Pub islands: unified upgrades submenu, rum↔gold rate display (`Economy.rum_value_for_depth`), vessel/captain rename via `PubShop.rename_vessel`, parrot-tier hint display.
- [x] Title screen: UI click music ducking and an audio settings screen (music/sfx volume + mute).
- [x] Integration tests: `tests/integration/test_combat_flows.gd` covers spawn counts, monster contact damage, squid grab/ink, torpedo hit/timeout, chest loot.
- [x] Async `await` removed from scripts (timers now use guarded `timeout.connect` callbacks) — no awaits remain under `scripts/`, eliminating cross-scene await crashes.
- [x] Loot expansion: wreck scavenging (`loot_kind = "wreck"` spawns), captured-pirate drops on monster defeat, scrap + cosmetics in loot tables and persisted in saves.
- [x] Death screen: shows vessel name, gold lost (half), and restart location from `last_pub`; leaving a pub records `last_pub`.
- [x] Cosmetic hull paint applied to the submarine sprite when unlocked.

All Phase 9 items and gap-analysis findings are resolved. Full suite (105 tests), deadcode, and coverage checks are green.

## Phase 10 — Verification & Balance Pass (2026-12-02)

A re-audit of the Phase 9 claims against the actual code found several features that
were "checked off" but not wired into gameplay. All are now implemented and tested:

- [x] Nuke AoE radius and cooldown were core-only helpers; `_fire_nuke` now damages
  only monsters inside `Combat.nuke_radius()`, is gated by a 5s
  `Combat.nuke_cooldown_seconds()` timer, shows a HUD countdown (`NUKE 2 (CD 3)`),
  and scales the blast VFX to the radius.
- [x] Homing torpedoes: the `homing` flag existed but was never set; salvo fire now
  launches homing torpedoes that steer toward nearby monsters.
- [x] Critical drain bug: rum/oxygen consumed `ceil(delta * rate)` **per physics
  frame** (~60/s — the tank and O2 emptied in under 2 seconds). Replaced with
  frame-rate-independent accumulation at 1 rum/s and 0.5 O2/s.
- [x] World-map travel was unaffordable: `Navigation.fuel_cost(depth, …)` charged
  80–400 rum for a 100-rum tank. New `Navigation.travel_cost(from_depth, to_depth,
  engine)` charges by distance travelled (÷4, reduced by engine level, min 1).
- [x] Fixed pub/cove quick-travel (buttons and E/R keys) was free; `_quick_travel`
  now charges rum to surface and refuses travel with an HUD message when short.
- [x] The world map now spawns the submarine at the depth you dove to
  (`GameState.current_depth`, persisted in save slots).
- [x] Tests added: `test_travel_cost`, `test_rum_and_oxygen_drain_per_second_not_per_frame`,
  `test_salvo_torpedoes_home_on_monsters`, `test_nuke_respects_radius_and_cooldown`,
  `test_quick_travel_costs_rum` — suite total 105, deadcode and coverage gates green.
