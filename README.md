
<h1 align="center">🍔 Murder at Omar's Burger</h1>

<p align="center">
  <img width="1145" height="672" alt="image" src="https://github.com/user-attachments/assets/7f574112-8b59-4ebc-8bac-dee685409efd" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Godot-4.5.1-478CBF?logo=godotengine&logoColor=white" />
  <img src="https://img.shields.io/badge/Platform-Windows-0078D6" />
  <img src="https://img.shields.io/badge/Multiplayer-1–8_Players-orange" />
  <img src="https://img.shields.io/badge/Status-In_Development-yellow" />
</p>

<p align="center">
  <b>Cook burgers. Cut corners. Fight the consequences.</b>
</p>

<p align="center">
  A first-person co-op comedy-horror game for up to eight players.
  Run a questionable burger joint, fill orders, and fight the
  burgers that mutate when you cut corners on ingredients.
</p>

---

## 🍔 About the Game

Running a burger joint shouldn't be this dangerous.

Work together with your friends to prepare orders, manage ingredients,
earn money, and survive whatever comes crawling off the grill.

- **1–8 player co-op** — work together or become a workplace hazard.
- **Chaotic cooking** — prepare burgers, experiment with ingredients, and fulfill orders.
- **Mutant burgers** — questionable ingredients have questionable consequences.
- **Character customization** — create your own questionable employee.
- **Comedy-horror** — an ordinary shift can go horribly wrong.

## 📸 Gameplay

<table>
  <tr>
    <td width="50%">
      <img width="100%" alt="Gameplay screenshot 1" src="https://github.com/user-attachments/assets/17a56eee-bd7a-4ad5-996f-3f51ba9708eb" />
    </td>
    <td width="50%">
      <img width="100%" alt="Gameplay screenshot 2" src="https://github.com/user-attachments/assets/51f5d4e1-5129-4220-b8db-b8ce542a4c80" />
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img width="100%" alt="Gameplay screenshot 3" src="https://github.com/user-attachments/assets/ae566eb7-f763-41d3-8441-cfaaf95fc148" />
    </td>
    <td width="50%">
      <img width="100%" alt="Gameplay screenshot 4" src="https://github.com/user-attachments/assets/bd98e81c-f05e-434e-a506-99009e180fce" />
    </td>
  </tr>
</table>

## 🎮 Getting Started

### Installation

1. Download [Godot 4.5.1 stable](https://godotengine.org/download/archive/4.5.1-stable/) — standard edition.
2. Clone or download this repository.
3. Import `project.godot` into Godot.
4. Press **F5** to launch the game.

Alternatively, run the following from the repository root:

```bash
godot --path .
```

### Multiplayer Setup

<table>
  <tr>
    <td width="50%" valign="top">
      <img width="100%" alt="Game screenshot" src="https://github.com/user-attachments/assets/2e687906-7d2b-4a35-bc7c-992f363c9b5b" />
    </td>
    <td width="50%" valign="top">
      <b>Starting a session</b>
      <ol>
        <li>Click <b>Host kitchen</b>.</li>
        <li>Friends enter the host's LAN address and select <b>Join kitchen</b>.</li>
        <li>Choose a character in the wardrobe.</li>
        <li>Confirm to enter the kitchen.</li>
        <li>The host presses <b>R</b> once everyone is ready.</li>
      </ol>
      For two copies on the same PC, use <code>127.0.0.1</code>.
      Solo hosting also works for practice.
    </td>
  </tr>
</table>

## 🍳 Play the First Shift

<table>
  <tr>
    <td width="50%">
      <img width="100%" alt="Kitchen gameplay" src="https://github.com/user-attachments/assets/4a8b993c-d3b8-48d9-8f5c-5878136fa62c" />
    </td>
    <td width="50%">
      <img width="100%" alt="Shift gameplay" src="https://github.com/user-attachments/assets/82d1df2f-de05-4f7e-ba6f-88da9ee03b79" />
    </td>
  </tr>
</table>

### Cook, Serve & Survive

1. **Buy a patty** — interact with Ground Beef or Omar's Mystery Meat.
2. **Cook it** — place the patty on the grill and collect it when it says **READY**.
3. **Build the burger** — interact with the **BUNS** station.
4. **Add toppings** — use the side bench to customize your burger. Each topping can be added once.
5. **Serve the order** — deliver the burger to the **ORDER WINDOW**.
6. **Survive the shift** — fill the shared till before the three-minute timer ends.

The HUD displays the current special. Serving a burger with its
requested topping earns an additional **$5** and reveals the next special.

### Ingredients

| Ingredient | Mutation Risk |
| :--- | :--- |
| Ground Beef | Safe base ingredient |
| Omar's Mystery Meat | Can cause mutations |
| Moldy Cheese | Can cause mutations |
| Arch's Vodka | Can cause mutations |
| Dill Pickles | Safe topping |
| Shredded Lettuce | Safe topping |

When a burger mutates, fight it using your spatula.

### Controls

| Input | Action |
| :--- | :--- |
| `W A S D` | Move |
| Mouse | Look around |
| `Space` | Jump |
| `E` | Interact / use selected item |
| `Q` | Toss selected item |
| `Tab` | Cycle through three inventory slots |
| `Left Click` | Swing spatula |
| `F` | Toggle flashlight |
| `C` | Switch between first-person and front-facing camera |
| `R` | Start or restart shift (host only) |
| `Esc` | Open menu |

### Working Together

Use the **Pass Tray** to leave an item for a teammate or retrieve
an item with an empty inventory slot. Toppings remain attached
to their burgers.

Explore additional rooms through the doors off the dining area:

- Break Room
- Cold Storage
- Stockroom

The Stockroom ramp leads to the basement. At most one roaming pest or loose ingredient is active at a time. Giant Rats favor the Break Room, Immortal Roaches favor storage, and Vengeful Chickens favor the basement. Press **E** to collect finds into the shared Loot Pantry in Cold Storage. Browse the pantry with **← / →**. Higher-rarity toppings earn higher payouts.

Browse the **Weapon Rack** in the Break Room with **← / →**. Press **E** to buy and equip a machete, spiked bat, flamethrower, plunger, or frying pan from the shared till. Everyone starts with a free spatula.

## 👕 Crew Wardrobe

<table>
  <tr>
    <td width="33%">
      <img width="100%" alt="Character customization 1" src="https://github.com/user-attachments/assets/ef0c4a76-8abb-4ac4-833a-9099ac115533" />
    </td>
    <td width="33%">
      <img width="100%" alt="Character customization 2" src="https://github.com/user-attachments/assets/59eb4bee-f683-4cbe-8c1a-9a315a86fc6c" />
    </td>
    <td width="33%">
      <img width="100%" alt="Character customization 3" src="https://github.com/user-attachments/assets/cd04ba46-51f7-411a-ae01-46e904b8ada8" />
    </td>
  </tr>
</table>

Every questionable burger joint needs equally questionable employees.

Choose **Customize character** from the title screen, or access
the wardrobe automatically when hosting or joining a kitchen.

| Customization | Available Options |
| :--- | :--- |
| Shirts | 8 colors |
| Pants | 6 styles |
| Skin tones | 8 options |
| Accessories | Aviators, booger, spinning propeller cap |
| Outfit presets | 3 named save slots |

Use the left and right arrows to cycle through options.
The character preview updates as you edit.

Outfits are entirely cosmetic and have no effect on gameplay.
Presets are saved locally, and your selected appearance is synchronized
with the crew when you connect.

Confirming a host or join saves the selected slot and displays its
name in the lobby and above your character.

## 🧪 Mutation Lab

Choose **Mutation Lab · solo practice** from the title screen
to experiment with live specimens in a separate practice kitchen.

The lab provides unlimited health, free supplies, and no shift
timer. Mutants still chase and bite, allowing you to practice combat.

### Specimen Directory

| Key | Specimen | Description |
| :---: | :--- | :--- |
| `1` | **McSkitter** | An eight-legged burger with twitchy eyes. |
| `2` | **The Jawbreaker** | A slow, toothy heavyweight. |
| `3` | **Slopwich** | A green burger that oozes as it moves. |
| `4` | **The Bunshee** | A fast, floating ghost burger. |
| `5` | **Stack Attack** | A towering triple stack. |
| `6` | **Sear-Scream** | A speedy charred burger with glowing eyes. |
| `7` | **Pickleback** | A cyclops with pickle spines. |
| `8` | **Cheddar Wrecker** | A heavy cheese-armored brawler. |

Release one live specimen at a time.

- **Left Click** — attack.
- **0** — clear the current specimen.
- **R** — reset practice.
- **Esc → Back to title** — return to the regular menu.

Spawns and progress remain inside the lab.

The rack is free in the lab. **F5–F7** spawn the three pests, and **F8** places sample loot.

## 🌐 Multiplayer & Development Status

The game is currently in active development, with multiplayer
as its primary focus.

| Feature | Status |
| :--- | :--- |
| Direct-address multiplayer | Implemented |
| LAN hosting and joining | Implemented |
| Character synchronization | Implemented |
| Cooperative cooking | Implemented |
| Mutant combat | Implemented |
| Mutation Lab | Implemented |
| Steam integration and relay | Planned |
| Proximity voice chat | Planned |
| Packaged Windows release | Planned |

The current build uses direct-address multiplayer over UDP port `26042`.

The long-term goal is a multiplayer-first Windows game released on Steam.

## 🛠️ Development & Testing

### Startup Smoke Test

```bash
godot --headless --path . --quit-after 30
```

### Multiplayer Movement Test

Run these commands in separate terminals from the repository root,
starting with the host.

**Terminal 1 — Host**

```bash
godot --headless --path . --script res://tests/room_smoke.gd -- host
```

**Terminal 2 — Client**

```bash
godot --headless --path . --script res://tests/room_smoke.gd -- join
```

### Full Shift Test

Use `shift_smoke.gd` instead of `room_smoke.gd` to test:

- Full shift gameplay
- Topping synchronization
- Duplicate protection
- Special payouts

Run only one host/client pair at a time to avoid port conflicts.

### Mutation Lab Test

```bash
godot --headless --path . --script res://tests/lab_smoke.gd
```

Checks the front camera, three new walkable rooms, eight specimens,
ingredient handling, and return-to-title functionality.

## 📚 Project Documentation

| Document | Purpose |
| :--- | :--- |
| [ROADMAP.md](ROADMAP.md) | Current milestones and future development |
| [GAME_DESIGN.md](GAME_DESIGN.md) | Gameplay and design decisions |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Technical architecture |
| [AGENTS.md](AGENTS.md) | Repository development rules |
| [AI.md](Alley%20Oop/AI.md) | AI development session guide |
| [UPDATES.md](Alley%20Oop/UPDATES.md) | Development updates and handoffs |
| [AUTOCODE_UPDATES.md](AUTOCODE_UPDATES.md) | Verified changes published by Codex Nightly |

### Nightly control

To stop Codex Nightly, add `EMERGENCY STOP AUTO AUTOMATION` on its own line anywhere in this README and commit to `main`. Remove that line to allow the next scheduled run. Put your game-development priorities between these markers.

<!-- NIGHTLY-CONTROL:START -->
<!-- NIGHTLY-CONTROL:END -->

## 🤝 Contributing

1. Start in **Alley Oop** and read the AI session guide and latest handoff.
2. Check the roadmap before selecting a task.
3. Open an issue for a feature, bug, or playtest finding.
4. Work from a branch or fork and submit a pull request.
5. Keep changes focused and document what was tested.
6. Include the number of clients tested for multiplayer changes.
7. Leave a new handoff entry when your work is complete.

Use original or properly licensed assets and record third-party
asset attribution. Use test data in issues, screenshots, and logs.

---

<p align="center">
  <b>🍔 Welcome to Omar's Burger.</b>
  <br />
  Employee survival is not guaranteed.
</p>
