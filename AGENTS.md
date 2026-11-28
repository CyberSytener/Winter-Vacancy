# Winter Vacancy — agent instructions

Start with [the knowledge index](docs/INDEX.md). Open only the documents for the task.

- Reference research: consult [coverage](docs/RESEARCH_COVERAGE.md) and [source and evidence conventions](docs/reference/INDEX.md). For poses, expressions, animation, maps and interiors, start with the sibling local library `../reference-library/Winter-Memories-RU-1.08/index.html`. Its `manifest.json` locates the installed sources. Build reference material outside the clone.
- Original art: read [art direction](docs/ART_DIRECTION.md) and the relevant [contract](docs/INDEX.md#winter-vacancy). For work on the opening lobby, also check `docs/LOBBY.md` and `docs/PORTRAIT-STYLE.md` when present. Check the active renderer and asset before generating to a specified size.
- Gameplay and story: start with [game design](docs/GAME_DESIGN.md). Read the [world bible](docs/WORLD_BIBLE.md) and [cast notes](docs/CHARACTERS.md) when changing setting or character behavior.
- Research changes: give substantial claims an evidence status, version, source, method, limitations and date. Keep reference findings, general principles and project proposals in their own sections or documents. Update coverage and record the checks that ran.

- Ship a standalone Godot 4 game, not an editor or generic platform. No runtime AI, paid API or credentials.
- Keep narrative event IDs stable and state changes deterministic. Navigation and reading are free; confirmed actions cost time exactly once.
- Preserve originals and accepted character identity. Keep art source separate from runtime derivatives. Never import unapproved images or third-party game assets.
- Use stable JSON contracts; validate references, reachable outcomes, saves and reloads. Do not invent passing test results.
- Work in small changes with acceptance criteria. Run python tests/test_events.py and Godot headless import/smoke when available. Report unavailable tools.
- Public repository: no private notes, personal data, secrets, or uncleared artwork.
