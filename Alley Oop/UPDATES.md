# Alley Oop updates

Newest entry first. Add one entry per meaningful session, including unfinished work someone else may need to pick up. See the [AI guide](AI.md) for the session workflow.

## Latest updates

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
