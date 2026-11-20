# Design Document — *NookNook's Subs & Pubs*

**Engine:** Godot 4.7.2
**Genre:** Underwater exploration / submarine pirate RPG
**Status:** Draft (initial)
**Repo:** NookNooks_SubsAndPubs

---

## 1. Premise & Setting

A post-apocalyptic, flooded world. Nuclear war melted the ice caps and drowned the old
continents; what remains are scattered islands, sunken cities, and the wrecks of a
thousand ships. The only surviving economy is piracy: submarines prowl the deep,
hunting ships and each other for gold, then spending it on rum at the rare islands
that still host a pub.

The player is a submarine pirate captain. Their goal: explore the ocean, survive
the depths, amass gold, and find islands with pubs where rum can be traded for
gold (and gold spent on weapons and upgrades).

## 2. Core Loop

1. **Start / identity** — pick a Pirate Name and a Vessel Name.
2. **Dive** — navigate underwater scenes between islands.
3. **Encounter** — fight or evade monsters; loot wrecks and treasure chests.
4. **Island found** — discover whether it is a *pub island* or a *trap cove*.
5. **Pub island** — trade rum ⇄ gold; buy torpedoes / nuke missiles / parrot.
6. **Trap cove** — fight rival pirate subs; win loot or lose gold/ship.
7. **Repeat** — push deeper, find rarer islands, bigger hauls.

## 2.5 Title Screen & Main Menu

The first thing the player sees is a **main menu / title screen**:

- **Background scene:** a pirate scene of a **treasure chest on a deserted island**
  at sunset — palm trees, sand, waves, a half-buried chest overflowing with gold
  coins, parrots, and a distant wrecked submarine on the reef. Subtle animated
  details: swaying palms, lapping waves, glinting coins, a crab scuttling.
- **Music:** a **good pirate tune** — upbeat shanty with accordion, fiddle,
  concertina, and sea-chanty vocals; loops seamlessly; volume ducks under UI
  clicks. A separate, quieter ambient version plays on save-select / settings.
- **Menu options:** New Game, Continue (load slot), Settings (audio, controls,
  accessibility), Credits, Quit.
- **New Game** transitions into the Pirate Name + Vessel Name entry (see §3),
  then a short "setting sail" cutscene into the first underwater scene.

## 3. Player Identity

On first launch (and on new game) the player must choose:

- **Pirate Name** — the captain's handle (e.g. "Black Barnaby", "Salt-Tooth Sara").
  Shown in UI, leaderboards, and dialogue. Must be unique per save slot.
- **Vessel Name** — the submarine's name (e.g. "The Rusty Eel"). Shown on the
  hull, minimap, and death screen.

Both names are editable only at new-game; renaming later is a paid/quest service
at a pub island (costs gold).

## 4. Navigation & Underwater Scenes

- The world is a chain/region of **underwater scenes** (Godot scenes) stitched by
  a world map / region graph. Travel between nodes consumes fuel and time.
- Each scene is a 2D (or 2.5D) side-scrolling / top-down underwater level with:
  - Parallax water, light shafts, bubbles, debris.
  - Randomly spawned **monsters** and **treasure**.
  - Depth bands: shallow (cheap loot, easy mobs), mid, deep (rich loot, deadly).
- Navigation uses submarine physics: buoyancy, thrust, ballast. Collisions with
  terrain damage the hull.

## 5. Monsters (random encounters)

Spawned per scene based on depth and biome:

- **Sharks** — fast, ramming attackers; attracted to blood/loot drops.
- **Squids** — tentacle grabs; can drag the sub off course; ink clouds blind sonar.
- **Skeleton pirates** — walk on the sea floor; throw harpoons; sometimes carry
  small loot.
- **Kraken** — boss-tier; guards high-value treasure chests; multi-phase.
- **Deep-sea diver pirate** — boss-tier; old brass diving suit; slow but heavily
  armored; guards wreck-treasure.

Monster stats scale with region depth. Some are passive until provoked.

## 6. Treasure

- **Treasure chests** on the sea floor, often guarded by a Kraken or a deep-sea
  diver pirate. Contents: gold, rum, ammo, upgrades, cosmetic hull parts.
- **Wrecks / destroyed ships** yield gold and scrap (for repairs).
- **Captured sub pirates** (defeated in combat) drop their gold and cargo.

Loot is physical: must be hauled aboard, costing cargo space and weight.

## 7. Islands

### 7.1 Pub islands (safe-ish)
When found, these provide:

- **Rum ↔ Gold trade** — the core economy. Rum is found/looted; gold is the
  universal currency. Exchange rates vary per island and over time.
- **Armory** — buy torpedoes (standard) and, if enough gold, **nuke missiles**
  (area devastation, one-shot most bosses, very expensive, limited stock).
- **Upgrades menu** — spend gold to upgrade the submarine: faster engines
  (speed/thrust), multi-torpedo launch (fire several torpedoes at once),
  nuke warhead capacity (carry/launch nuke missiles), plus hull armor, sonar
  range, cargo space, torpedo capacity, and parrot tier. Upgrades persist to
  the save slot.
- **Parrot** — a navigation aid that makes finding pub islands easier (reveals
  hints / reduces fog of war / marks candidate nodes). One-time purchase or
  upgradeable.
- **Repairs & refuel** — hull repair, oxygen, fuel.
- **Rename service** — rename captain or vessel for gold.

### 7.2 Trap islands (pirate coves)
Some "islands" are actually pirate coves:

- Ambush on approach: rival pirate subs attack.
- Combat encounter with named pirate captains and crews.
- Rewards: large gold hauls, unique loot, sometimes a captured parrot/map.
- Risk: lose gold, cargo, or the vessel (game over / respawn at last pub).

Discovery feedback should be ambiguous until committed (fog of war, rumors), so
the player can't trivially avoid traps — but parrot hints and sonar reduce risk.

## 8. Economy

| Item | Source | Use |
|------|--------|-----|
| Gold | Loot, trade, combat | Currency |
| Rum | Loot, pub trade | Traded for gold at pubs; morale/crew buff |
| Torpedoes | Pub armory | Standard weapon ammo |
| Nuke missiles | Pub armory (high gold) | Heavy weapon, boss/area |
| Parrot | Pub (gold) | Navigation aid |
| Scrap | Wrecks | Hull repairs |
| Fuel/Oxygen | Pub | Travel & survival |

## 9. Combat

- Submarine combat: torpedoes (homing/straight), nuke missiles (AoE), ramming,
  decoys (ink, noise makers).
- Enemies telegraph attacks; positioning and depth matter.
- Pirate cove fights are multi-wave with a captain boss.

## 10. Progression

- Gold banked at pubs is safe; loose cargo is lost on death.
- Upgrades (purchased at pub upgrade menus): hull armor, engine speed, torpedo
  capacity, multi-torpedo launch, nuke warhead capacity, sonar range, cargo
  space, parrot tier.
- Unlockable regions with tougher mobs and richer loot.

## 11. UI / UX

- HUD: health/hull, oxygen, fuel, ammo (torpedoes/missiles), gold, rum, cargo.
- Sonar minimap with fog of war; parrot reveals pub-island hints.
- Menus: new game (name captain + vessel), pause, map, inventory, shop.
- Death screen: vessel name, gold lost, restart from last pub.

## 12. Technical Notes (Godot 4.7.2)

- Project lives at repo root; Godot project file `project.godot` to be created.
- Scenes: `scenes/world/`, `scenes/underwater/`, `scenes/islands/`, `scenes/ui/`.
- Scripts: `scripts/` (GDScript). Autoloads for `GameState`, `Economy`, `SaveSystem`.
- Data: JSON/Resource files for monsters, loot tables, island definitions.
- Save system: per-slot saves storing captain name, vessel name, gold banked,
  upgrades, discovered islands, region progress.
- Testing: `tests/` for unit tests of economy/combat math (GUT or gdUnit4).
- Assets: `assets/` for sprites, audio, tilesets.

## 13. Open Questions

- Top-down vs side-scrolling underwater view?
- Multiplayer (co-op convoys) or single-player only?
- Permadeath option?
- Procedural vs hand-authored regions?
- Nuke missile scarcity / cooldown balance.

## 14. Implemented Core Systems (Godot 4.7.2)

Pure, unit-tested logic lives in `scripts/core/`:

- `MonsterSpawn` — depth-banded monster pools, spawn counts, treasure bosses.
- `LootTable` — wreck, chest, and defeated-pirate loot rolls.
- `IslandGenerator` — pub vs trap island generation with parrot hints.
- `Combat` — damage, torpedoes, nukes, defeat checks.
- `Navigation` — fuel cost, oxygen drain, depth limits.
- `Upgrades` — upgrade levels and torpedo/nuke capacity.
- `Cargo` — cargo weight handling.
- `PubShop` — rum→gold trade and purchases.
- `Hull` — repairs and armor damage.
- `Sonar` — island detection range.
- `PirateCove` — trap encounter waves and rewards.
- `Parrot` — pub island finding and hints.

All are covered by GUT tests in `tests/unit/`.

## 15. Roadmap

See `docs/roadmap.md`.
