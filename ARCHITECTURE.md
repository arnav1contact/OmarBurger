# Architecture

## Foundation decisions to verify

Godot 4 with GDScript is the initial candidate. Pin the exact version when the starter project launches and can run headless checks. Start with one main scene, a lightweight lobby, and a test room. Choose the prototype transport after checking the installed engine and validating a path to same-session play over the internet. Evaluate Steam lobby, relay, and invitation support early. Record each dependency and its verified version here.

## Authority and synchronization

Use a host-authoritative model for private lobbies up to eight players. Clients send intent. The host validates requests and owns item ownership, cooking, finished burgers, mutations, enemy AI, damage, orders, cash, and day state. Sync discrete events separately from movement. Interpolate remote movement as needed. Handle disconnect cleanup and concurrent pickup attempts before layering in cooking.

## Persistence and voice

Use a versioned local host save between shifts. Each player stores their own settings and cosmetic choices locally. Plan voice alongside transport, with distance attenuation, push-to-talk, and individual mute. Test voice on two separate machines while gameplay is running. Use an existing capture and codec solution after confirming compatibility.
