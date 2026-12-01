# Murder at Omar's Burger

A first-person Windows co-op comedy-horror game for up to eight players. Run a questionable burger joint, fill orders, and fight the burgers that mutate when you cut corners on ingredients.

## Run the prototype

Use [Godot 4.5.1 stable](https://godotengine.org/download/archive/4.5.1-stable/), standard edition. Import `project.godot` and press **F5**. From the repo root, `godot --path .` does the same when `godot` points to the engine executable.

1. Click **Host kitchen** in one instance. Open a second instance and click **Join kitchen** with `127.0.0.1`. Use the host's LAN address when trying separate machines on the same network.
2. Use **WASD** and the mouse to walk and look around. **Esc** opens the menu. The menu lets you leave and host or join again.

The prototype is a movement and connection test. Cooking, internet play, and packaging are later milestones.

## Quick checks

Run `godot --headless --path . --quit-after 30` to smoke-test project startup. For the two-process movement test, run these in separate terminals from the repo root, host first:

```text
godot --headless --path . --script res://tests/room_smoke.gd -- host
godot --headless --path . --script res://tests/room_smoke.gd -- join
```

## Contributing

- Start in **Alley Oop**. Read the [AI session guide](Alley%20Oop/AI.md) and the latest [handoff](Alley%20Oop/UPDATES.md) before picking a task. Leave a new entry there when you finish.
- Open an issue for a small feature, bug, or playtest finding. Check [ROADMAP.md](ROADMAP.md) for the current milestone. Collaborators can work from a branch, and public contributors can fork and open a pull request. Keep changes focused and list what you tested, including the number of clients for multiplayer changes.
- [AGENTS.md](AGENTS.md) contains the repo rules. [GAME_DESIGN.md](GAME_DESIGN.md) and [ARCHITECTURE.md](ARCHITECTURE.md) hold gameplay and technical decisions.
- Use original or properly licensed assets and record third-party asset attribution. Use test data in issues, screenshots, and logs.
