# Architecture

## Prototype foundation

Godot 4.5.1 stable, GDScript, Compatibility renderer, and no add-ons. `game/main.tscn` runs the kitchen and menu in `game/room.gd`. `game/player.gd` handles the first-person view, body, and movement. The test uses Godot's built-in ENet transport over UDP port `26042` with one host and up to seven clients. Steam lobbies, relay, and invitations are still options to evaluate.

## Authority and synchronization

Clients send movement intent. The host simulates movement and broadcasts positions at 20 Hz. Clients interpolate toward those positions. The host removes players on disconnect. When shared interactions are added, keep item ownership, orders, money, and mutation decisions on the host too.

## Persistence and voice

Use a versioned local host save between shifts. Each player stores their own settings and cosmetic choices locally. Plan voice alongside transport, with distance attenuation, push-to-talk, and individual mute. Test voice on two separate machines while gameplay is running. Use an existing capture and codec solution after confirming compatibility.
