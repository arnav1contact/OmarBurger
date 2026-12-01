<img width="1140" height="667" alt="image" src="https://github.com/user-attachments/assets/0133cb1e-ff21-49a9-8e43-991e41ca8acd" /># Murder at Omar's Burger

A first-person Windows co-op comedy-horror game for up to eight players. Run a questionable burger joint, fill orders, and fight the burgers that mutate when you cut corners on ingredients.

<img width="1146" height="672" alt="image" src="https://github.com/user-attachments/assets/17a56eee-bd7a-4ad5-996f-3f51ba9708eb" />
<img width="1148" height="672" alt="image" src="https://github.com/user-attachments/assets/51f5d4e1-5129-4220-b8db-b8ce542a4c80" />
<img width="1140" height="667" alt="image" src="https://github.com/user-attachments/assets/ae566eb7-f763-41d3-8441-cfaaf95fc148" />
<img width="1127" height="667" alt="image" src="https://github.com/user-attachments/assets/bd98e81c-f05e-434e-a506-99009e180fce" />

## Play the first shift

Use [Godot 4.5.1 stable](https://godotengine.org/download/archive/4.5.1-stable/), standard edition. Import `project.godot` and press **F5**. From the repo root, `godot --path .` does the same when `godot` points to the engine executable.

<img width="1137" height="677" alt="image" src="https://github.com/user-attachments/assets/2e687906-7d2b-4a35-bc7c-992f363c9b5b" />
<img width="1148" height="677" alt="image" src="https://github.com/user-attachments/assets/4a8b993c-d3b8-48d9-8f5c-5878136fa62c" />
<img width="806" height="392" alt="image" src="https://github.com/user-attachments/assets/82d1df2f-de05-4f7e-ba6f-88da9ee03b79" />

1. Click **Host kitchen**. Friends enter the host's LAN address and choose **Join kitchen**. For two copies on the same PC, use `127.0.0.1`. Pick a character in the wardrobe and confirm to enter. The host presses **R** once everyone is in. Solo hosting works for practice.
2. Walk with **WASD**, look with the mouse, and jump with **Space**. **C** switches between first person and a view of your character from the front. **F** toggles the flashlight. Press **E** near Ground Beef or Omar's Mystery Meat to buy a patty. Place it on the grill and collect it when it says **READY**. Press **E** at **BUNS** to finish the base burger.
3. Serve the burger at the **ORDER WINDOW**, or take it to the side bench first and press **E** to add toppings. Each topping can go on a burger once. The HUD shows the current special. Serving a burger with its topping pays an extra **$5** and reveals the next special.
4. Fill the shared till before the three-minute timer ends. Mystery meat, Moldy Cheese, and Arch's Vodka can turn a burger into a mutant. Dill Pickles and Shredded Lettuce are safe extras. Aim and **left-click** to swing the spatula. The host can press **R** after a win or loss to try again. **Esc** opens the menu.

**Tab** cycles through three inventory slots. **E** uses the selected slot, and **Q** tosses its contents. Use **E** at the **Pass Tray** to leave one item for a teammate or retrieve it with an empty slot. Toppings stay attached to the burger. The Break Room, Cold Storage, and Stockroom are through the doors off the dining area.

This build uses direct-address multiplayer over UDP `26042`. A Steam relay and a packaged Windows download are future milestones.

## Crew wardrobe

<img width="1142" height="677" alt="image" src="https://github.com/user-attachments/assets/ef0c4a76-8abb-4ac4-833a-9099ac115533" />
<img width="1146" height="673" alt="image" src="https://github.com/user-attachments/assets/59eb4bee-f683-4cbe-8c1a-9a315a86fc6c" />
<img width="1456" height="847" alt="image" src="https://github.com/user-attachments/assets/cd04ba46-51f7-411a-ae01-46e904b8ada8" />

Choose **Customize character** from the title screen or open the wardrobe automatically through **Host kitchen** or **Join kitchen**. Use the left and right arrows to independently cycle through eight shirt colors, six pants styles, and eight skin tones. The accessory menu includes aviators, a booger, and a spinning propeller cap. The preview updates as you edit. Each of the three named slots saves a cosmetic outfit and has no effect on gameplay. Confirming a host or join also saves the selected slot and shows its name in the lobby and above your character.

Presets are stored locally on your PC and the selected appearance is shared with the crew when you connect.

## Mutation Lab

Choose **Mutation Lab · solo practice** at the title screen to explore a separate practice kitchen. You have unlimited health, free supplies, and no shift timer. Mutants still chase and bite so you can practice combat. Release one live specimen at a time:

- **1** McSkitter, an eight-legged burger with twitchy eyes.
- **2** The Jawbreaker, a slow, toothy heavyweight.
- **3** Slopwich, a green burger that oozes as it moves.
- **4** The Bunshee, a fast, floating ghost burger.
- **5** Stack Attack, a towering triple stack.
- **6** Sear-Scream, a speedy charred burger with glowing eyes.
- **7** Pickleback, a cyclops with pickle spines.
- **8** Cheddar Wrecker, a heavy cheese-armored brawler.

Aim and **left-click** to fight. **0** clears the specimen, **R** resets practice, and **Esc → Back to title** returns to the regular host/join menu. Spawns and progress stay inside the lab.

## Quick checks

Run `godot --headless --path . --quit-after 30` to smoke-test project startup. For the two-process movement test, run these in separate terminals from the repo root, host first:

```text
godot --headless --path . --script res://tests/room_smoke.gd -- host
godot --headless --path . --script res://tests/room_smoke.gd -- join
```

Use `shift_smoke.gd` in place of `room_smoke.gd` to test the full shift, including topping sync, duplicate protection, and special payouts. Run only one pair at a time so the hosts don't compete for the same port.

Run `godot --headless --path . --script res://tests/lab_smoke.gd` to check the front camera, three new walkable rooms, eight specimens, ingredient handling, and return to title.

## Contributing

- Start in **Alley Oop**. Read the [AI session guide](Alley%20Oop/AI.md) and the latest [handoff](Alley%20Oop/UPDATES.md) before picking a task. Leave a new entry there when you finish.
- Open an issue for a small feature, bug, or playtest finding. Check [ROADMAP.md](ROADMAP.md) for the current milestone. Collaborators can work from a branch, and public contributors can fork and open a pull request. Keep changes focused and list what you tested, including the number of clients for multiplayer changes.
- [AGENTS.md](AGENTS.md) contains the repo rules. [GAME_DESIGN.md](GAME_DESIGN.md) and [ARCHITECTURE.md](ARCHITECTURE.md) hold gameplay and technical decisions.
- Use original or properly licensed assets and record third-party asset attribution. Use test data in issues, screenshots, and logs.
