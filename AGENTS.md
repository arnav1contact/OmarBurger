# Codex working guide

- Start with [Alley Oop/AI.md](Alley%20Oop/AI.md), the latest entry in [Alley Oop/UPDATES.md](Alley%20Oop/UPDATES.md), and the current milestone in `ROADMAP.md`. Read the relevant sections of `GAME_DESIGN.md` and `ARCHITECTURE.md` before changing gameplay or networking.
- Work in small, playable increments. Inspect the code you need, reuse existing systems, and prefer simple scenes, typed GDScript where useful, and data-driven content. Add dependencies only for a concrete need and document pinned versions once verified.
- Multiplayer is foundational. Clients request actions. The host owns shared gameplay state and validates requests, including competing interactions with the same item.
- Favor a runnable check over a long explanation. For multiplayer changes, record the topology you tested: local instances, separate machines on a LAN, or separate internet connections. Record player count and distinguish implemented behavior from verified behavior.
- Keep `main` playable once the first game build exists. End each meaningful session with a handoff entry in `Alley Oop/UPDATES.md`. Update the other docs when their decisions or commands change.
- Keep credentials, personal information, local saves, and generated builds out of commits. Use original or properly licensed art and audio.
