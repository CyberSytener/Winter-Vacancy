# Winter Vacancy — agent instructions
Read docs/GAME_DESIGN.md, WORLD_BIBLE.md, CHARACTERS.md and ART_DIRECTION.md before changing gameplay or art.
- Ship a standalone Godot 4 game, not an editor or generic platform. No runtime AI, paid API or credentials.
- Keep narrative event IDs stable and state changes deterministic. Navigation and reading are free; confirmed actions cost time exactly once.
- Preserve originals and accepted character identity. Keep art source separate from runtime derivatives. Never import unapproved images or third-party game assets.
- Use stable JSON contracts; validate references, reachable outcomes, saves and reloads. Do not invent passing test results.
- Work in small changes with acceptance criteria. Run python tests/test_events.py and Godot headless import/smoke when available. Report unavailable tools.
- Public repository: no private notes, personal data, secrets, or uncleared artwork.
