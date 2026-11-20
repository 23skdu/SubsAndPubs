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
- [ ] Add save slot selection UI
- [ ] Add accessibility and mobile control options
- [x] Add procedural region generation and travel UI
- [x] Add animated sprites for squid, skeleton, diver, treasure
- [ ] Upgrade main menu and game to full 3D scenes
- [ ] Improve store page and trailer media

## Phase 8 — Remaining Gap Fixes
- [ ] Implement real-time trap cove combat waves
- [ ] Apply hull, sonar, cargo, and parrot upgrades to gameplay
- [ ] Integrate parrot with sonar detection and hints
- [ ] Add loot hauling UI and cargo management
- [ ] Add save slot selection UI
- [ ] Add accessibility and mobile control options
- [ ] Upgrade main menu and game to full 3D
- [ ] Add animated sprites for treasure chest and bosses
- [ ] Implement boss phases for Kraken and diver pirate
- [ ] Improve store page and trailer media
