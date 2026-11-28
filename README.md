# Winter Vacancy

A winter narrative RPG / visual novel about seasonal work at a small mountain inn in Japan.

*You came here for a job. You stayed for something else.*

## Scope
- Godot 4, GDScript; Windows first.
- First milestone: a 15–25 minute playable chapter, "First Shift".
- Work shifts, limited free time, character schedules and visible consequences.
- Original adult characters and original art; no borrowed game assets.
- Offline runtime; AI tools are development-time assistants.

## Project layout
- `game/` — standalone Godot project.
- `docs/` — game design, world, characters, art and roadmap.
- `game/data/` — versioned narrative events and schedules.
- `game/assets/` — accepted runtime artwork.
- `art_source/` — source artwork and provenance (when cleared for publication).
- `tests/` — validation and regression tests.

Open `game/project.godot` in Godot 4.3 and press F6 on the lobby scene or F5 to run the game.

First Shift opens in the lobby. Help the innkeeper prepare the guest room, or follow Kaede to the boiler room to restore heat. Visiting either location is free. Each confirmed task spends one of the two work periods. The [opening scene specification](docs/LOBBY.md) describes the routes and controls.
