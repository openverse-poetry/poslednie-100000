# Design and technical roadmap

## Product vision

**ПОСЛЕДНИЕ 100 000** is a persistent-world survival sandbox set in 2089. The fiction begins with roughly 100,000 surviving humans and a world overrun by infected. The long-term player fantasy is to survive, build a settlement, organize a faction, and eventually found and govern a state.

These population figures are worldbuilding premises, not a promise to simulate billions of independent agents simultaneously.

## Core pillars

1. **Survival first** — health, hunger, thirst, fatigue, exposure, injuries and scarce supplies.
2. **Readable world** — recognizable regions, weather, day/night, abandoned infrastructure and dangerous travel.
3. **People matter** — named survivors with needs, skills, relationships, trust, memory and personal goals.
4. **Build to endure** — shelters, workshops, farms, power, defenses, storage and settlement logistics.
5. **Society emerges** — groups, leadership, laws, diplomacy, trade, alliances and conflict.
6. **Persistent shared world** — authoritative servers, durable storage, moderation, backups and recovery.
7. **Cross-platform** — Windows, Linux and macOS clients, with dedicated server builds where supported.

## Scale and simulation strategy

A literal simulation of 8.2 billion active infected or 100,000 fully detailed NPCs is not technically practical for a normal client. The intended approach is hierarchical simulation:

- Nearby actors: full navigation, perception, combat and individual AI.
- Regional actors: lower-frequency decisions and simplified movement/needs.
- Distant population: aggregate counts, migration pressure, infection spread and resource demand.
- Server: authoritative state, persistence, anti-cheat validation and interest management.

The fiction can describe a planetary population while each server only simulates the actors and regions that matter.

## Planned gameplay progression

### Milestone A — reliable single-player foundation
- Stable movement, camera and interaction.
- Inventory with item definitions, stack limits and equipment.
- Survival needs, injuries and clear feedback.
- Loot containers, crafting, construction placement and dismantling.
- Save slots, versioned save data and safe loading.
- Zombie archetypes, telegraphed attacks and spawn director.

### Milestone B — settlement sandbox
- Building pieces, snapping, structural rules and repair.
- Storage, workbenches, farming, water and power.
- Recruitable survivors with names, skills and schedules.
- Assignable jobs, morale, needs and settlement incidents.
- Faction identity and editable settlement/state name.

### Milestone C — world simulation
- Region-based world streaming and procedural points of interest.
- Climate and regional hazards.
- Trade routes, migration, infection pressure and faction territory.
- Server-side persistence and world recovery tools.

### Milestone D — multiplayer
- Dedicated authoritative server.
- Authentication and character ownership.
- Server-side combat/inventory validation.
- Replication, relevance filtering and reconnect recovery.
- Admin tools, moderation, backups and anti-cheat strategy.
- Load tests before increasing player caps.

## Technical constraints and quality gates

- Keep gameplay systems modular; avoid a single monolithic scene script as the project grows.
- Use data resources for items, weapons, recipes, zombie types and NPC profiles.
- Add automated headless project validation to every change.
- Test Windows and Linux exports on CI; validate macOS export and signing on macOS runners.
- Track frame time, memory, save size, server tick time and network bandwidth.
- Use only original or appropriately licensed models, textures, audio and fonts.
- Do not inflate package size with dummy files. Large downloads must contain real, documented game content.

## Current prototype status

The repository currently contains a small Godot 4 procedural 3D prototype. It is not yet a full game, MMO, planetary simulation or production-ready cross-platform release. The current gameplay is intended to validate the survival loop before the architecture is expanded.
