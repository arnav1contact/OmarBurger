# Alley Oop AI guide

Use this guide with Codex or any coding assistant. [AGENTS.md](../AGENTS.md) defines the repo rules. [UPDATES.md](UPDATES.md) is where each session hands off to the next developer.

The [game brief](../GAME_DESIGN.md) is flexible. Try your own mechanics and implementation as long as they serve a fun, reliable 2–8 player co-op game. Share the reasoning and test results in your handoff when the project takes a new direction.

## Start a session

1. Check `git status --short --branch` and the latest handoff. Start from current `main` for new work. Preserve local changes and check with the other developer before touching a system they are changing.
2. Pick one small task from the handoff or [roadmap](../ROADMAP.md). Check the relevant part of the [game design](../GAME_DESIGN.md) or [architecture](../ARCHITECTURE.md) before changing a gameplay or networking decision.
3. Establish one observable result and the quickest check that proves it. Keep the task small enough to finish or leave a clear checkpoint in one session.

Paste this into a fresh session:

> Read `AGENTS.md`, `Alley Oop/AI.md`, and the newest entry in `Alley Oop/UPDATES.md`. Check the branch and working tree. My task is **[one task]**. Inspect the relevant files, make the smallest working change, run the check that proves it, and add a handoff entry with the next action.

## Hand off

1. Record what changed and what actually ran. Include the command or a short manual repro. For multiplayer, include player count and say whether you tested local instances, LAN, or separate internet connections.
2. Add one concise entry under **Latest updates** in [UPDATES.md](UPDATES.md). Include any blocker and one concrete next action. Link an issue or PR for work in progress and call out any setup a fresh clone needs. Keep useful decisions in the relevant design or architecture doc.
3. Commit the handoff with the change. If two updates collide, keep both entries, newest first. Check for incoming changes before pushing. Push directly to `main` only when the repo owner has authorized it. Otherwise use a branch or a fork and open a pull request.

Summarize results and briefly quote only the errors needed to reproduce them. Keep credentials, personal information, raw chat transcripts, and local logs out of the public repo.
