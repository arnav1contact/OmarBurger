# Alley Oop updates

Newest entry first. Add one entry per meaningful session, including unfinished work someone else may need to pick up. See the [AI guide](AI.md) for the session workflow.

## Latest updates

### 2026-11-30 — First complete shift

- **Changed:** Added a three-minute, restartable shift. Buy beef or mystery meat, share a two-slot grill, build burgers, serve orders, and hit a shared cash target. The first mystery burger turns into a mutant with chase, melee damage, and a cleanup reward. Cooks can respawn with a cash penalty.
- **Verified:** `room_smoke.gd` and `shift_smoke.gd` passed with a separate host and client process on `127.0.0.1`. Tested replicated movement, cooking, mutation, combat, payouts, victory, restart, timeout, and departure. Eight local processes also passed the room capacity check. The editor imported the project and the Windows game opened in Compatibility mode.
- **Status:** Playable from the Godot project. The eight-player check covered lobby capacity. Full shifts across separate computers, balance, Steam connectivity, voice, and an exported Windows build are pending.
- **Next:** Play a shift with a friend on another machine. Note where the kitchen flow slows down and whether the first mutation feels readable before adding more recipes or enemies.

### 2026-11-30 — First playable test kitchen

- **Changed:** Replaced the design spec with a flexible 2–8 player brief. Added a Godot 4.5.1 test kitchen, first-person controls, and direct-address host/join with server-controlled movement. See `game/main.tscn` and `game/room.gd`.
- **Verified:** Editor import, a headless startup, and a graphical Compatibility launch on Windows. `tests/room_smoke.gd` passed in two separate Godot processes on `127.0.0.1`: both players spawned, the client's movement replicated, and the host removed the client after it left. Commands are in the README.
- **Status:** Two local players tested. LAN, internet, and an eight-player session are pending. Cooking, voice, and Steam integration are still open.
- **Next:** Have two developers run the same build from separate machines and verify internet connectivity before layering in shared ingredient pickup.

### 2026-11-30 — Collaboration setup

- **Changed:** Added the Alley Oop guide and handoff log. Linked the workflow from the contributor README, `AGENTS.md`, and `PROGRESS.md`.
- **Verified:** `git diff --check` passed, and all 17 relative Markdown links in the changed docs resolve. Engine launch and multiplayer checks are pending.
- **Status:** Phase 0 is ready to start. Godot version and prototype transport are pending verification.
- **Next:** Check available Godot tooling, pin the engine version, and launch the smallest project. Record the exact launch and headless check commands in the README.

## Entry template

```markdown
### YYYY-MM-DD — Short task name

- **Changed:** What landed, key files, and an issue or PR if useful.
- **Verified:** Command or manual steps and result. Name important checks still pending.
- **Status:** What remains, blockers, or setup the next developer needs.
- **Next:** One concrete action a fresh session can pick up.
```
