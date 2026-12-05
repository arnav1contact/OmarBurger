# Architecture

## Prototype foundation

Godot 4.5.1 stable, GDScript, Compatibility renderer, and no add-ons. `game/main.tscn` runs the kitchen and menu in `game/room.gd`. `game/player.gd` handles the cameras, body, and movement. `game/shift.gd` runs the shift and station rules. `game/mutant.gd` implements eight enemy variants. The game uses Godot's built-in ENet transport over UDP port `26042` with one host and up to seven clients. Steam lobbies, relay, and invitations are still options to evaluate.

## Authority and synchronization

Clients send movement intent and reliable action requests. The host checks station range and held items, owns grill slots and cash, and runs mutations, damage, and shift outcomes. It broadcasts player positions and the small shift state at 20 Hz. Clients interpolate positions. The host removes player state on disconnect. Each shift starts with fresh hands, health, and finances.

`game/ingredients.gd` lists ingredient names, prices, topping payouts, and mutation odds. Finished burgers carry a compact topping mask per player. The host rejects duplicate toppings, charges the till, decides any mutation, and advances the special after a matching burger is served. `game/props.gd` caches procedural food textures and builds the same ingredient models for the stations, grill, and player hands.

The host processes grounded jump requests, three-slot inventory, and the single shared pass tray. Stored items and the tray carry an item ID and topping mask together. Using an occupied tray with a held item swaps the two in one host action during cooking or gear-up. Tray requests carry the revision the cook saw. The host rejects a request if another action has changed the tray, including when the same burger has since returned. Only the item in hand and shared tray appear in the common snapshots. The host sends stowed slots to their owner when selections or shifts change. The front-facing camera is local and uses a wall ray to keep the view inside the room. Mutants use doorway waypoints to follow players into the three rooms off the dining area.

The host recognizes the Pickleback recipe when a Classic gets both Dill Pickles and Shredded Lettuce. It marks that specific mutant as eligible to drop a Brine Heart. The heart has its own loot slot and stays on the floor for the shift, so it can coexist with pest loot. The host resolves competing pickups and adds the heart to the shared pantry. The Brine King is identified by its base and topping mask, which already travel through snapshots, inventory, and the pass tray.

Pass Tray input is sent as a tray action. The host checks tray range when it processes the request, so moving away before then cannot redirect the press to another station. Breakout meal sharing also checks the tray revision. A press from before the meal arrived leaves the meal available and prompts that cook to press again after checking the tray. Pass Tray confirmations and retry prompts are kept per cook in the host snapshot for 2.5 seconds. Shared station and combat updates can continue during that window. Confirmations follow the cook as they leave the tray, and retry prompts appear within reach of the tray.

During cooking and post-shift prep, the host recovers Brine Kings from a departing cook's hand and pockets. A cooking-shift knockout also recovers a held Brine King and keeps the existing respawn and till penalty. Recovered burgers refill the Pass Tray as it clears, in order, with their toppings intact. The host keeps the queue for the shift and sends its count for the tray sign and gear-up HUD. With an empty tray, any cook can load a held Brine King from the Order Window during gear-up. The host's window interaction also starts the breakout. Any cook can load the crew's first meal at the window during the countdown or fight. While that meal slot is open, a departure can also fill it with the first Brine King in the cook's hand or pockets. The host records the meal for retries and uses that record to keep the slot spent after sharing.

After a win, the crew can spend the remaining till on weapons in the Break Room. The host resolves purchases against the shared balance. The patty reserve applies only during the cooking shift. When the host uses the Order Window, the rack closes and a three-second countdown appears for the crew. The same room and shift retain weapons, health, and the Pass Tray. When the countdown ends, the host spawns the first mutant and starts the full 60-second clock. A Brine King saved on the tray can be shared once to heal the crew. When all three mutants are down, the host takes the roster of connected cooks for the Stockroom rally. Departures leave that roster. Late arrivals can follow the crew and join the next attempt. Snapshots carry the required and arrived cook IDs so the HUD and recap keep the same headcount.

The room uses the breakout phase and remaining mutant count to show the Stockroom exit sign on the dining-room side, route cooks from the Break Room and Cold Storage through dining, and point cooks in the basement up the ramp. Non-colliding floor chevrons mark the turn from the dining room through the Stockroom doorway during the rally.

The host keeps a copy of the health and Pass Tray contents from the first breakout start. After a timeout, the host can use the Order Window to restore those resources and reset the wave and countdown. Cooks keep their current positions and equipped weapons, and the till stays at its post-prep balance. A fresh shift clears the stored starting state.

On escape or timeout, the host puts the attempt recap in the existing snapshot message. It uses the wave progress, the knockout count for that attempt, and the rally membership at the end of the clock. The knockout count resets on retry.

During the breakout, the host locks a mutant's bite to one cook for a 0.6-second windup. Snapshots carry the target and remaining windup. Clients use that time for the jaw pose, the exclamation mark above the mutant, and the targeted cook's HUD warning. They expire the cues locally if the next snapshot is missed. At the end of the windup, the host checks that the same cook is still within reach, in front of the mutant, and visible to it. Defeating the mutant cancels the pending bite.

The host stamps each cook's most recent confirmed hit on a mutant or pest in the snapshot. The local reticle flashes only when that cook's stamp advances. Clients use the stamp to recognize a new hit and time the flash locally.

A slide request carries the move direction from the key press. The host checks the direction, grounded state, and recovery timer, then runs the burst with a shorter collision capsule. A wall ends the burst early. If a ceiling blocks standing, the cook can walk out at crouch speed. Position snapshots carry the active slide or crouch posture for the camera and avatar.

`game/lab.tscn` opens a fresh offline instance of the room and shift scripts. Lab hotkeys only run in that scene and never send network commands. The normal shift snapshots include the active mutant's variant and attack pose so all players see the same creature. `game/shack_decor.gd` builds the window scenery, lighting, stains, and signs separately from collision and station logic.

The title's solo breakout rehearsal uses the normal room with an offline peer. It starts at the won shift with a solo gear budget and a Brine King on the Pass Tray. The rehearsal uses the regular breakout rules. The pause menu during gear-up can start a route drill from the cook's current position. The drill skips the mutant wave and uses the regular countdown, clock, exit signs, and rally check. Repeating a completed or timed-out drill restores the cook's starting position and look direction before a fresh countdown. Starting over in rehearsal restores the gear-up stage, and returning to the title clears the rehearsal state.

`game/crew_creator.gd` edits three named presets stored by `game/crew_profiles.gd` in `user://crew_presets.cfg`. `game/crew_avatar.gd` builds the same model for the preview and gameplay. The client submits its selected preset on connect. The host validates and distributes the small appearance roster via reliable RPCs outside the movement snapshots.

Shirt, pants, and skin selections use stable catalog IDs with opaque colors defined in `crew_profiles.gd`. Existing saves with raw colors migrate on read. The host accepts catalog IDs from peers and falls back on unrecognized choices. The catalog can support reward or pass availability checks later. Right now every listed cosmetic is selectable and cosmetic choices do not affect gameplay.

## Persistence and voice

`game/scavenge.gd` schedules one optional pest or loose find at a time and owns the weighted drop tables. `game/pest.gd` implements room-bound pursuit and textured models. Loot enters the host's shared pantry. The host owns pantry counts, loadouts, damage, prices, and sale proceeds.

Use a versioned local host save between shifts. Each player stores their own settings and cosmetic choices locally. Plan voice alongside transport, with distance attenuation, push-to-talk, and individual mute. Test voice on two separate machines while gameplay is running. Use an existing capture and codec solution after confirming compatibility.
