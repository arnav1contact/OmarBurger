# Alley Oop updates

Newest entry first. Add one entry per meaningful session, including unfinished work someone else may need to pick up. See the [AI guide](AI.md) for the session workflow.

## Latest updates

### 2026-12-08 — Help the crew find a live Pickleback

- **Changed:** During cooking, the HUD names the room containing the recipe-spawned Pickleback and reminds the crew it drops a Brine Heart. The room cue clears when Pickleback falls and the dropped heart takes over.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, and `tests/breakout_smoke.gd` passed with the multiplayer fixtures using two simulated cooks in one offline process. The recipe test moved Pickleback to the Break Room, replaced the summon notice at the Order Window, and checked that the location still appeared for both cooks and cleared after the kill.
- **Next:** On separate machines, have one cook lead Pickleback out of the kitchen while the other uses the HUD to find the fight and collect the heart afterward.

### 2026-12-08 — Keep the Brine Heart location visible during cooking

- **Changed:** After Pickleback drops a Brine Heart, cooks outside pickup range can see its room even after later station messages appear. In range, they see the pickup prompt. Once someone banks the heart, the location clears.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, and `tests/breakout_smoke.gd` passed. Both fixtures used two simulated cooks in one offline process. The recipe test defeated Pickleback, replaced the original drop message with an Order Window interaction, and checked the location and pickup prompts before and after collection.
- **Next:** On separate machines, have one cook defeat Pickleback while the other is in another room. Keep cooking and see whether the second cook can find and bank the heart using the HUD.

### 2026-12-08 — Explain when the crew uses the last Brine Heart

- **Changed:** If a teammate uses the last available Brine Heart before a queued gear-up pickle press resolves, the cook at the pickle bench gets a private notice and keeps their Classic and cash.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, and `tests/breakout_smoke.gd` passed. With two simulated cooks in one offline process, the first cook finished a Brine King and only the second cook saw why their pickle purchase was canceled. The duplicate finish test also passed.
- **Next:** In a two-machine playtest, have one cook add the final heart as the other orders pickles for a second burger. Compare the prompts and inventory on both screens.

### 2026-12-08 — Prep pickles while a teammate recovers the heart

- **Changed:** During gear-up, the pickle bench lets cooks prepare a Classic while a Brine Heart is on the floor or in the pantry. Adding pickles to a lettuce-topped Classic during gear-up leaves it ready for the heart.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, and `tests/breakout_smoke.gd` passed. With two simulated cooks in one offline process, one cook paid for pickles without summoning Pickleback during gear-up. The other collected the heart, and the stocked heart finished the Brine King at the pantry.
- **Next:** In a two-machine playtest, split up after shift close to prep the Classic and retrieve the heart, then bring the finished meal into breakout.

### 2026-12-08 — Keep gear-up purchase results clear

- **Changed:** If a weapon purchase spends the cash before a queued Brine King finish, the cook at the pickle bench keeps their burger and gets a private notice. The crew still sees the weapon equip confirmation.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, and `tests/breakout_smoke.gd` passed. With two simulated cooks in one offline process, a bat purchase and a pickle request reached the same host update. The host spent the till once and sent the denial only to the cook at the bench. After the fixture replenished the till, fresh presses finished and shared the burger.
- **Next:** On separate machines, have one cook buy the last affordable weapon while the other presses Finish at the pickle bench. Compare the confirmation, denial, and burger on both screens.

### 2026-12-08 — Show the pickle shortfall during gear-up

- **Changed:** The Dill Pickles bench shows how much cash the crew is short when finishing a Brine King. When cash becomes available, the cook makes a fresh press to finish the burger.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, and `tests/breakout_smoke.gd` passed. Two simulated cooks in one offline process checked a one-dollar shortfall. The blocked press left the burger and cash intact after the till was replenished. A fresh press finished the meal, which the crew shared during breakout.
- **Next:** In a multiplayer playtest, replenish the till with a departing cook's gear refund while another cook waits at the pickle bench. Check that the shortfall changes to the finish prompt and a fresh press completes the meal.

### 2026-12-08 — Let the crew use a Brine Heart recovered at the last moment

- **Changed:** If a guest recovers the loose Brine Heart just before the host's confirmation is handled, gear-up stays open. The host gets a private prompt to check the pantry and Pass Tray before starting.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, and `tests/breakout_smoke.gd` passed. Two simulated cooks in one offline process queued the pickup and confirmation for the same host update. The heart reached the pantry, the countdown stayed closed, and the crew finished and shared a Brine King. Deliberate starts without a loose heart pickup still passed.
- **Next:** On separate machines, have the guest pick up the heart as the host confirms the start. Check that the new prompt gives the crew a chance to finish the recipe.

### 2026-12-08 — Confirm before leaving a loose Brine Heart behind

- **Changed:** If a Brine Heart is still on the floor and the crew has no Brine King ready, the host gets a warning before starting breakout. The crew can retrieve the heart, or the host can press E again at the window to start without it.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, and `tests/breakout_smoke.gd` passed. In one offline process with two simulated cooks, two queued presses left the heart on the floor. The crew recovered it and finished and shared a Brine King. A separate attempt confirmed that a fresh press after the warning could start without the heart.
- **Next:** On two machines, have the host press start while the guest tracks down a loose Brine Heart. Check that the warning gives the guest time to collect it and finish the meal.

### 2026-12-08 — Let a plain Classic start a Brine King during gear-up

- **Changed:** A cook holding a plain Classic can use a stocked Brine Heart at the Loot Pantry after shift close, then finish the Brine King with Dill Pickles before breakout.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, and `tests/breakout_smoke.gd` passed. In one offline process with two simulated cooks, the pantry offered a heart for a plain Classic and used one from shared stock. The cook added pickles during gear-up, then the crew shared the burger to heal during breakout. The pickles-first order also passed.
- **Next:** On two machines, have one cook recover a Brine Heart after shift close while the other brings a plain Classic to the pantry. Finish the burger and share it after a bite.

### 2026-12-08 — Compare breakout clears with the previous best

- **Changed:** After a successful replay, the recap shows the previous best fight time alongside the new time. The best belongs to the current shift and only records runs that ended in an escape.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_rehearsal_smoke.gd`, and `tests/breakout_smoke.gd` passed. One offline rehearsal cook cleared in 3.0, 4.0, and 3.5 seconds in simulated combat. The last two recaps both showed 3.0 seconds as the previous best. The regular breakout suite used two simulated cooks in one offline process.
- **Next:** On two separate machines, replay a breakout clear and compare the previous best on both screens with the new fight time and rescue bonus.

### 2026-12-08 — Let the crew replay a successful breakout

- **Changed:** After the crew escapes, the host can replay from the Order Window with the same weapons and till. Replay restores the starting health and saved Brine King.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. Two simulated cooks in one offline process escaped and saw the replay prompt. The guest's attempt left the result intact. The host's window press started the new countdown with restored supplies and cleared rally progress. Rehearsal used one offline cook.
- **Next:** Play two clears on separate machines using the same gear and starting positions. Compare the fight time, rescue bonus, and time left after replay.

### 2026-12-08 — Report how long the crew took to clear the mutants

- **Changed:** After the crew clears the mutants, the recap shows elapsed fight time separately from the escape clock. It includes the gaps between waves and excludes the countdown and Stockroom rally.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_rehearsal_smoke.gd`, and `tests/breakout_smoke.gd` passed. One offline rehearsal cook recorded a 3.0-second clear after three simulated waves and an extra second spent on the rally. Two simulated cooks in one offline process saw their clear time after a rally timeout. A retry that timed out during combat omitted the clear time.
- **Next:** Compare mutant clear time, rescue seconds, and time left across two runs with the same loadout in a two-machine playtest.

### 2026-12-08 — Show rescue time in the breakout recap

- **Changed:** The breakout recap shows how many seconds teammate rescues earned for the crew. Only rescues that awarded time contribute to the total.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. With two simulated cooks in one offline process, three first rescues and one repeat rescue produced a six-second total on both views. A retry without a rescue omitted the total. Rehearsal used one offline cook.
- **Next:** In a two-machine playtest, compare time left and rescue time across two clears with the same loadout.

### 2026-12-08 — Count counter hits in the breakout recap

- **Changed:** The breakout recap shows how many bonus counter hits the crew landed in that attempt. Retries and solo replays start the count at zero.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/breakout_rehearsal_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, one claimed opening and one expired opening produced a count of one. A retry without counters showed zero. One offline rehearsal cook also saw zero after clearing with ordinary swings. Mutation Lab used one offline cook.
- **Next:** Compare the seconds remaining and counter hits from a fast spiked-bat clear and a dodge-focused clear in solo rehearsal, then try both approaches with the crew.

### 2026-12-08 — Replay a successful solo breakout rehearsal

- **Changed:** After escaping in solo rehearsal, the cook can press E at the Order Window to replay from the first wave. The replay restores the starting Brine King and keeps the equipped weapon and remaining till.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_rehearsal_smoke.gd`, and `tests/breakout_smoke.gd` passed. One offline rehearsal cook bought a bat, shared a Brine King, cleared all three mutants, rallied to the exit, and replayed with the same bat and balance and a restored meal. The regular breakout suite used two simulated cooks in one offline process.
- **Next:** Use rehearsal to compare a fast clear with the spiked bat against a run focused on dodges and counters, then take those timings into the crew playtest.

### 2026-12-08 — Clear old combat notices when retrying

- **Changed:** A breakout retry clears personal combat notices from the previous attempt. The fresh countdown shows the restored Brine King and starting health without repeating the old heal confirmation.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/breakout_rehearsal_smoke.gd`, and `tests/brine_king_smoke.gd` passed. With two simulated cooks in one offline process, the host shared a Brine King, the guest was knocked out before the heal notice expired, and an immediate retry restored the meal and starting health. The notice cleared on the host and in the replayed snapshot. Rehearsal used one offline cook, and Brine King used two simulated cooks in one offline process.
- **Next:** During a two-machine playtest, share a Brine King just before a late knockout, retry right away, and compare both countdowns.

### 2026-12-08 — Explain when a knockout ends the breakout

- **Changed:** The breakout recap tells the crew when a knockout penalty used up their remaining time. Fight and rally timeouts still report where the clock expired.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/breakout_rehearsal_smoke.gd`, and `tests/brine_king_smoke.gd` passed. In one offline process with two simulated cooks, a bite knocked out the guest with two seconds left and both views showed the knockout recap. The fixture also checked ordinary fight and rally timeouts. Brine King used two simulated cooks in one offline process, and rehearsal used one offline cook.
- **Next:** In a two-machine playtest, compare the recap after a late knockout with the recap after a run that times out naturally.

### 2026-12-08 — Start weapon recovery on the first click

- **Changed:** A swing click now puts the reticle into recovery immediately. A second click before the host processes the swing leaves the first attack and animation intact.
- **Verified:** Godot 4.5.1 headless startup, `tests/hit_marker_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. With two simulated cooks in one offline process, the reticle fixture queued only one swing for two clicks before a host update, then landed a fresh swing after recovery. Breakout used two simulated cooks in one offline process, and rehearsal used one offline cook.
- **Next:** On two machines, have the guest double-click the spiked bat and watch for one animation. Follow up when the reticle returns to ready and check for a confirmed hit.

### 2026-12-08 — Keep weapon clicks in sync with recovery

- **Changed:** Clicking while a tool is recovering no longer restarts the swing animation, flashes the flamethrower, or submits another attack. The input uses the same recovery status as the reticle.
- **Verified:** Godot 4.5.1 headless startup, `tests/hit_marker_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. The reticle fixture reproduced the extra queued swing before the fix and then confirmed that the cooldown click left the input queue and animation intact. Reticle and breakout checks each used two simulated cooks in one offline process. The lab used one offline cook.
- **Next:** On two machines, have the guest click during a spiked bat's recovery and again as the reticle returns to ready. Check that the next swing plays and can land.

### 2026-12-08 — Pause the room during solo practice

- **Changed:** Opening the menu pauses the room simulation in Mutation Lab and solo breakout rehearsal. Closing it resumes the current bite, countdown, or attempt. The crew's normal kitchen keeps running while menus are open.
- **Verified:** Godot 4.5.1 headless startup, `tests/lab_smoke.gd`, `tests/breakout_rehearsal_smoke.gd`, and `tests/breakout_smoke.gd` passed. A solo lab cook paused a Jawbreaker mid-windup and countered after resuming. A solo rehearsal cook paused and resumed the breakout countdown. The regular breakout fixture used two simulated cooks in one offline process.
- **Next:** Use the lab to practice the Jawbreaker dodge, then try the same cue with a teammate during the two-machine breakout playtest.

### 2026-12-08 — Practice breakout counters in Mutation Lab

- **Changed:** Mutation Lab specimens now wind up their bites and open a counter on a miss with the same timing and prompts as the breakout. Landed practice bites still leave the cook unharmed.
- **Verified:** Godot 4.5.1 headless startup, `tests/lab_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/brine_king_smoke.gd` passed. One offline lab cook dodged a Jawbreaker bite and dealt one bonus damage with a spatula. The lab also checked harmless bites from all eight specimens. Breakout and Brine King checks each used two simulated cooks in one offline process.
- **Next:** Practice dodging the Jawbreaker in the lab, then try the same cue with a teammate on two separate machines during breakout.

### 2026-12-08 — Show what a counter earns

- **Changed:** When a mutant misses a bite, the breakout HUD tells the crew that the first counter hit deals one extra damage. The prompt clears with the marker when someone lands that hit or the opening expires.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/breakout_rehearsal_smoke.gd`, and `tests/hit_marker_smoke.gd` passed. With two simulated cooks in one offline process, both briefings showed the bonus during the opening and cleared after the guest claimed it. On another miss, the guest prompt and marker expired locally without a fresh snapshot. Rehearsal used one offline cook, and the reticle test used two simulated cooks in one offline process.
- **Next:** In a two-machine playtest, have the guest watch the HUD while the host dodges. Check whether the prompt is readable in time to land the bonus hit.

### 2026-12-08 — Give the crew longer to counter a missed bite

- **Changed:** A missed breakout bite now gives the crew 0.45 seconds to land a counter. The mutant holds still through the opening, and the first hit still earns one bonus damage.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/breakout_rehearsal_smoke.gd`, and `tests/hit_marker_smoke.gd` passed. With two simulated cooks in one offline process, a hit 0.34 seconds after a miss earned the bonus, a second hit dealt normal damage, and the next unclaimed cue expired locally. Rehearsal used one offline cook, and the reticle test used two simulated cooks in one offline process.
- **Next:** On separate machines, have one cook bait a bite and the other react to the COUNTER marker. Check whether 0.45 seconds is enough to land the hit without swinging early.

### 2026-12-08 — Show the active mutant's health during breakout

- **Changed:** The breakout HUD shows the active mutant's name and current and maximum health beside the remaining mutant count. Incoming alerts and the Stockroom rally take over that line between fights and after the final mutant falls.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/breakout_rehearsal_smoke.gd`, `tests/brine_king_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, host and guest briefings agreed after a hit, health stayed visible alongside the rescue confirmation, and the previous mutant's health cleared before the next spawn. Rehearsal and Mutation Lab each used one offline cook.
- **Next:** In a two-machine playtest, give one cook a spatula and the other a spiked bat. Compare the health readout after both tools land and through the next spawn.

### 2026-12-08 — Confirm whose Brine King stayed in hand

- **Changed:** When two cooks try to load the Pass Tray during the countdown or combat, the cook whose Brine King stays in hand now sees why their handoff was declined.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/brine_king_smoke.gd`, and `tests/lab_smoke.gd` passed. In one offline process with two simulated cooks, competing requests put one Brine King on the tray and left the other with its carrier. Only that cook saw the notice in the replayed snapshot. The first meal still healed the crew once. Mutation Lab used one offline cook.
- **Next:** On separate machines, have both cooks try to load a Brine King during the countdown. Compare their prompts and inventory, then share the saved meal after a bite.

### 2026-12-08 — Show how to swap in a stowed Brine King

- **Changed:** If an ordinary item occupies the Pass Tray, the cook with a stowed Brine King gets a reminder to select it with Tab and swap it in at the tray. The reminder works during gear-up, the countdown, and combat.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/brine_king_smoke.gd`, and `tests/lab_smoke.gd` passed. In one offline process with two simulated cooks, only the cook with the stowed meal got the reminder. Selecting it brought up the swap prompt, and swapping preserved the ordinary burger and saved the Brine King for the crew. Mutation Lab used one offline cook.
- **Next:** In a two-machine playtest, put an ordinary burger on the tray and have the guest follow the reminder during the countdown. Confirm both cooks see the Brine King on the tray and the ordinary burger in the guest's hand.

### 2026-12-08 — Remind the host about a stowed Brine King

- **Changed:** During gear-up with an empty Pass Tray, the host gets a reminder to select their stowed Brine King before starting the breakout. Selecting it brings up the prompt to load the meal and start at the Order Window.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/brine_king_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, only the host carrying a stowed Brine King saw the reminder. After the host selected it and pressed E at the Order Window, the guest's snapshot showed the exact meal on the Pass Tray and the countdown underway. Mutation Lab used one offline cook.
- **Next:** In a two-machine playtest, have the host pocket a Brine King before shift close. Check that the reminder appears during gear-up and that both cooks see the meal on the tray when the host starts the breakout.

### 2026-12-08 — Keep patty purchases at the selected crate

- **Changed:** A patty purchase stays with the crate and inventory slot selected when the cook pressed E. Moving to the other crate leaves the till intact, and a slot switch prompts that cook to press again.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, a queued Ground Beef press bought Mystery Meat after moving between crates before the fix. Afterward, both a crate change and a switch between empty slots preserved the till. A fresh press bought one Mystery Meat patty in the new slot. Mutation Lab used one offline cook.
- **Next:** During the two-machine kitchen playtest, have the guest press E while moving from Ground Beef toward Mystery Meat. Check the selected slot and till on both screens before making a fresh purchase.

### 2026-12-08 — Keep competing tool purchases clear during cooking

- **Changed:** When two cooks try to buy the last tool the till can cover during cooking, the crew keeps seeing the equip confirmation. The cook who missed out gets a private patty reserve notice at the Weapon Rack.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/brine_king_smoke.gd`, and `tests/lab_smoke.gd` passed. In one offline process with two simulated cooks, a burger sale funded one flamethrower. The host processed both purchases in one update, left the patty reserve, and sent the shared confirmation and private denial in the snapshot. The denial disappeared from the guest's briefing away from the rack. Mutation Lab used one offline cook.
- **Next:** On separate machines, have two cooks try to buy a flamethrower just after a sale brings the till to $20. Compare both prompts, then have the denied cook step away from the rack and check that $2 remains.

### 2026-12-08 — Show equipped tools correctly during cooking

- **Changed:** The Weapon Rack shows the buyer that their tool is already equipped while teammates still see what it would cost them to buy one.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/brine_king_smoke.gd`, and `tests/lab_smoke.gd` passed. In the breakout fixture, two simulated cooks shared one offline process. The guest's queued burger sale made the flamethrower affordable, a fresh press left exactly the patty reserve, and the snapshot showed the buyer's equipped status and the teammate's shortfall. Mutation Lab used one offline cook.
- **Next:** Repeat the sale and purchase with two cooks on separate machines. Compare the rack prompts on both screens and check the remaining till.

### 2026-12-07 — Show the patty reserve at the Weapon Rack

- **Changed:** During cooking, the rack shows the shortfall after setting aside cash for a patty. If another cook's sale makes the tool affordable, equipping it takes a fresh press.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/brine_king_smoke.gd`, and `tests/lab_smoke.gd` passed. In the breakout fixture with two simulated cooks in one offline process, a rack press during a shortfall left a simulated incoming payout untouched. A fresh press equipped the bat and left exactly the patty reserve. Mutation Lab used one offline cook.
- **Next:** On two machines, have one cook watch the rack shortfall while the other serves a burger. Check that the prompt switches to Equip and that a fresh purchase leaves the reserve in the till.

### 2026-12-07 — Keep competing rack purchases clear

- **Changed:** When two cooks try to spend the last gear-up cash, the equipped tool confirmation stays visible to the crew. The cook whose purchase was declined sees the shortfall notice at the rack, and a successful purchase clears it.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/brine_king_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. The breakout fixture queued both cooks' purchases for one host update in a single offline process and checked the two HUDs after snapshot replay. The rehearsal used one offline cook.
- **Next:** On two machines, have both cooks try to buy a bat when the till covers one. Compare the confirmation and denial, then check that the denied cook stops seeing the notice after stepping away from the rack.

### 2026-12-07 — Take a fresh rack press after a refund

- **Changed:** During gear-up, pressing E while the rack shows a cash shortfall leaves the till alone. If a refund makes the tool affordable, the rack shows the equip prompt and waits for a fresh press.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/brine_king_smoke.gd`, `tests/breakout_rehearsal_smoke.gd`, and `tests/lab_smoke.gd` passed. The breakout fixture used two simulated cooks in one offline process and verified that a press before the refund kept the money available, then a fresh press equipped the bat and the crew took it and the rescued Brine King into the countdown. Rehearsal and Lab each used one offline cook.
- **Next:** On two machines, have the host press E while the rack shows a shortfall and the guest leaves with a paid tool and a Brine King. Confirm that the refund stays in the till until the host sees the equip prompt and presses again.

### 2026-12-07 — Announce both recoveries when a cook leaves

- **Changed:** Gear-up reports the tool refund and the saved Brine King together when a departing cook leaves both behind.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/brine_king_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. With two simulated cooks in one offline process, the breakout test checked both notices after snapshot replay and started the countdown with the recovered meal and the bat bought with the refund. The rehearsal used one offline cook.
- **Next:** On two machines, have the guest leave gear-up while holding a Brine King and carrying the last tool the till could afford. Check both notices on the host's screen, then take the meal and the replacement tool into the breakout.

### 2026-12-07 — Return a departing cook's gear budget

- **Changed:** During gear-up, a departing cook's equipped tool returns its price to the shared till. The remaining crew can spend that money at the rack before starting the breakout.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/brine_king_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. In one offline process with two simulated cooks, the breakout test replayed the host snapshot after a duplicate departure callback, checked that the till received exactly one refund, and spent it at the rack. A departure during combat kept the till steady and preserved the crew meal. The rehearsal used one offline cook.
- **Next:** On two machines, spend the last gear-up cash on the guest's tool, have the guest leave, and check that the host can use the refund to equip a tool before starting the breakout.

### 2026-12-07 — Show the odds before adding a risky topping

- **Changed:** When a cook can add a stocked risky topping, the bench or Loot Pantry HUD names the mutant it can summon and shows the odds. During a fight, it instead says mutation is blocked while a mutant is loose.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, the guest view showed the Moldy Cheese and Arch's Vodka odds at both the benches and pantry, then updated when McSkitter appeared. Mutation Lab used one offline cook.
- **Next:** On two machines, have the guest browse a stocked risky topping while the host summons and defeats a mutant. Compare the prompt before, during, and after the fight.

### 2026-12-07 — Keep risky toppings on the selected burger

- **Changed:** The Moldy Cheese and Arch's Vodka stations now check the slot and burger from the cook's press. A slot switch preserves the burgers and the stocked topping until a fresh press.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, the tests switched between identical Classics at both stations and saw only the requesting cook get a retry prompt. A fresh press used one topping on the selected burger. Mutation Lab used one offline cook.
- **Next:** On two machines, have the guest switch between identical Classics at the Moldy Cheese station while another cook keeps the mutant busy. Confirm the stock and both burgers stay intact until the guest presses again.

### 2026-12-07 — Keep Mystery Meat when the mutation risk changes

- **Changed:** If a cook presses E at Buns while a mutant is loose and the fight ends before the press resolves, the Mystery Meat stays in hand. The cook sees the new risk and can choose whether to press again.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, the Buns test queued a press during the fight, defeated McSkitter before resolving it, and saw the held patty and private retry prompt. A fresh press used the patty with the updated risk. Mutation Lab used one offline cook.
- **Next:** On two machines, have the guest press E at Buns as the host lands the finishing hit. Compare the guest's prompt and held patty before making a fresh press.

### 2026-12-07 — Show the Mystery Meat risk at Buns

- **Changed:** Cooks holding cooked Mystery Meat can see whether adding a bun will summon McSkitter, has a one-in-three mutation chance, or will skip mutation because a mutant is already loose.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. Two simulated cooks in one offline process checked all three Buns prompts through a serialized guest view and verified that the guaranteed summon still happens. Mutation Lab used one offline cook.
- **Next:** On two machines, have the guest hold cooked Mystery Meat at Buns while the host summons and defeats McSkitter. Compare the guest's prompt before, during, and after the fight.

### 2026-12-07 — Keep the Buns press on the selected patty

- **Changed:** Switching slots before a queued Buns press resolves keeps both patties in inventory and gives only the cook who pressed E a retry prompt.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, a queued press switched from beef to Mystery Meat and summoned McSkitter before the fix. Afterward the stale press kept both patties, and a fresh press used the newly selected Mystery Meat. Mutation Lab used one offline cook.
- **Next:** On two machines, have the guest switch from cooked beef to cooked Mystery Meat at Buns. Check the private retry prompt before making a fresh press to summon McSkitter.

### 2026-12-07 — Keep Grill presses on the action the cook saw

- **Changed:** If a cook presses to scrape the Grill just before another patty becomes ready, both patties stay where they are and only that cook sees a retry prompt. A fresh press can collect the ready patty.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, the queued scrape collected the new patty before the fix. Afterward it preserved both patties. Fresh presses collected the ready patty and scraped the remaining scrap. Mutation Lab used one offline cook.
- **Next:** On two machines, have the guest press Scrape just as the second patty finishes cooking. Check the retry prompt, then have both cooks use fresh presses.

### 2026-12-07 — Show what the next Grill press will do

- **Changed:** The Grill prompt tells cooks when they can place or collect a patty, scrape burnt food, or wait for a slot. The prompt and host action use the same order when choosing a patty.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. In one offline process, the host and serialized guest view offered collection with a ready patty beside burnt beef. The prompt switched to scraping after collection, then to empty after the second cook removed the scrap. Mutation Lab used one offline cook.
- **Next:** On two machines, have both cooks watch the Grill as one patty becomes ready beside a burnt one. Alternate presses and compare the prompts after each action.

### 2026-12-07 — Collect ready patties before burnt scraps

- **Changed:** An empty-handed press at the Grill takes a ready patty first. If no patty is ready, the press can still scrape off a burnt one to make room.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, one collected ready Mystery Meat from beside burnt beef and the other scraped off the beef without receiving an item. The old behavior scraped first. Mutation Lab used one offline cook.
- **Next:** On two machines, stagger two patties so one burns while the other is ready. Have one cook collect the ready patty and the other clear the scrap.

### 2026-12-07 — Keep a queued Grill press on the selected slot

- **Changed:** The Grill checks the cook's slot and held item before placing or collecting a patty. A slot switch takes a fresh press, and walking away leaves the request at the Grill.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, switching between identical raw patties kept both in inventory. Moving to the beef crate after a collect press left the cooked patty and till intact. Fresh presses cooked and collected the patty. Mutation Lab used one offline cook.
- **Next:** On two machines, have the guest switch between raw patties at the Grill, then move toward the beef crate while trying to collect. Check that the selected slot, grill, and till agree across both screens.

### 2026-12-07 — Keep a queued Weapon Rack purchase on the selected tool

- **Changed:** A Weapon Rack press still equips the selected tool if a drop appears nearby before the host handles the request. A fresh press can collect the ingredient.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/brine_king_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, a late Brine Heart stayed on the floor while the bat purchase spent the last of the till. The next press banked the heart, and only one cook equipped the bat. Mutation Lab used one offline cook.
- **Next:** On two machines, have a guest equip a tool near a dropped ingredient and check that the gear purchase and pickup each take their own press before the breakout.

### 2026-12-07 — Keep late drops from taking over a topping press

- **Changed:** Pickles, Lettuce, and Loot Pantry recipe presses stay with the selected topping if a Brine Heart or scavenged ingredient drops nearby after the cook presses E.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. Two simulated cooks in one offline process checked competing pantry requests, a Pickleback summon, and a gear-up recipe finish with late drops. The pantry regression picked up the egg instead of crafting before the fix. Mutation Lab used one offline cook.
- **Next:** On two machines, have one cook finish a burger at the Loot Pantry as a find drops nearby. Check that the selected topping is applied and the other cook can collect the find separately.

### 2026-12-07 — Keep food drops from interrupting Pass Tray swaps

- **Changed:** A queued Pass Tray handoff still resolves at the tray if a Brine Heart or scavenged ingredient drops nearby. Picking up the drop takes a separate press.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. With two simulated cooks in one offline process, both requested the same swap before a Brine Heart and Basement Egg appeared. One handoff won, the other cook saw the tray retry prompt, and separate presses stocked both finds. Rehearsal used one offline cook.
- **Next:** On two machines, have one cook finish Pickleback beside the Pass Tray while the other passes a burger. Check that both the handoff and the heart can be collected in their own presses.

### 2026-12-07 — Keep a claimed pickup from serving an order

- **Changed:** A press to pick up a scavenged ingredient stays a pickup if another cook gets there first. The cook must press again to use the nearby station.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, both reached for a Basement Egg next to the Order Window. The egg stocked once and the cook holding the closing order kept their burger until a fresh press. The regression sold the burger before the fix. Mutation Lab used one offline cook.
- **Next:** On two machines, compete for a dropped ingredient beside a busy station and check that the losing cook keeps the item they were holding.

### 2026-12-07 — Keep the closing order when Pickleback appears mid-press

- **Changed:** If a serve becomes a shift-clearing sale that would lose a live Pickleback's Brine Heart, the Order Window holds the burger until the cook makes a fresh press with the warning visible.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, the recipe check queued a closing offer before the teammate summoned Pickleback. The cook kept the burger and got a private retry prompt. A fresh press accepted the risk and closed the shift once. Mutation Lab used one offline cook.
- **Next:** On two machines, have the guest press Serve just as the host summons Pickleback. After the retry prompt, defeat Pickleback before serving and check that the loose Brine Heart stays available during gear-up.

### 2026-12-07 — Warn cooks before closing on a live Pickleback

- **Changed:** A shift-clearing offer at the Order Window warns the cook if serving now would forfeit the Brine Heart from a live Pickleback. Once the heart drops, it remains collectible during gear-up.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. Two simulated cooks in one offline process saw the warning on the host and serialized guest view only for a closing offer while Pickleback was alive. The warning cleared after the fight. Mutation Lab used one offline cook.
- **Next:** On two machines, have one cook hold the closing order while the other fights Pickleback. Compare the Order Window prompt before and after the drop, then finish the Brine King in gear-up.

### 2026-12-07 — Count down the incoming mutant at its spawn point

- **Changed:** The in-world spawn marker shows the seconds until the first mutant and the time remaining between mutants. Guest markers count down between snapshots during the breather, and the mutant appears when the host spawns it.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/breakout_rehearsal_smoke.gd`, and `tests/hit_marker_smoke.gd` passed. Two simulated cooks in one offline process saw the first countdown and both inter-wave warnings. The guest timer reached its deadline without spawning anything and cleared on the host's spawn snapshot. Rehearsal used one offline cook.
- **Next:** On two machines, finish a mutant while one cook is near the Pass Tray. Use the next marker to time a meal share and clear the spawn before the next mutant appears.

### 2026-12-07 — Make the breakout countdown hold attacks

- **Changed:** Attack clicks during the breakout countdown leave the tool idle. A fresh click when the first mutant arrives animates the swing and sends the attack request.
- **Verified:** Godot 4.5.1 headless startup, `tests/hit_marker_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, the input regression caught the premature animation and queued request before the fix, then verified that both start on a fresh combat click. Mutation Lab used one offline cook.
- **Next:** On two machines, click through the last second of the countdown with the Flamethrower and check that its first burst takes a fresh click after combat opens.

### 2026-12-07 — Show swing recovery in the reticle

- **Changed:** In first person, the reticle shrinks to a dot while the equipped tool recovers, then returns to a plus when the next swing is ready. Confirmed hits still flash over either state.
- **Verified:** Godot 4.5.1 headless startup, `tests/hit_marker_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. Two simulated cooks in one offline process checked a missed swing, the return to ready without a new snapshot, and a confirmed hit taking priority over the recovery dot. Rehearsal used one offline cook.
- **Next:** On two machines, compare the reticle after hits and misses with the Spiked Bat and Flamethrower, and check how closely the ready cue matches the next confirmed swing.

### 2026-12-07 — Show when a rescue swing is still recovering

- **Changed:** During a breakout bite windup, a cook who reaches an open lane while their tool is on cooldown sees a recovery cue. The guest view clears the cue locally when the time reported by the host runs out.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/hit_marker_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. With two simulated cooks in one offline process, the breakout check missed a flamethrower swing behind a wall, saw the recovery cue in the serialized guest view, waited for it to expire without a new snapshot, and landed the rescue. Rehearsal used one offline cook.
- **Next:** On two machines, miss a rescue swing and move into an open lane. Check the recovery cue with a fast tool and the Spiked Bat, then compare when the next hit lands.

### 2026-12-07 — Call out a blocked rescue swing

- **Changed:** During a breakout bite windup, a teammate within weapon reach sees a clear-path prompt if a wall blocks their swing. Cooks beyond reach still see the move-closer cue.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/breakout_rehearsal_smoke.gd`, and `tests/hit_marker_smoke.gd` passed. With two simulated cooks in one offline process, the breakout check confirmed the guest cue behind a Break Room wall, rejected the blocked flamethrower hit, then landed the rescue from an open lane. Rehearsal used one offline cook.
- **Next:** On two machines, bait a bite in Dining near the Break Room. Have the other cook approach through the doorway and check that the clear-path cue clears before the rescue hit.

### 2026-12-07 — Show when a rescue swing is out of reach

- **Changed:** During a breakout bite windup, a teammate outside their equipped tool's reach sees a prompt to move closer. The cook targeted by the bite still sees the dodge cue.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/breakout_rehearsal_smoke.gd`, and `tests/hit_marker_smoke.gd` passed. With two simulated cooks in one offline process, the guest view showed the range prompt beyond the flamethrower's reach. A hit from three metres interrupted the bite and added two seconds to the crew clock. Rehearsal used one offline cook.
- **Next:** On two machines, have one cook bait a bite while the other approaches from outside reach. Compare when the move-closer cue clears with the Spiked Bat and Flamethrower.

### 2026-12-07 — Show how the tools fight before buying

- **Changed:** Browsing the Weapon Rack shows the selected tool's damage, reach, and cooldown alongside its price, so cooks can compare how the tools play before spending the shared till.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/breakout_rehearsal_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, the breakout check compared the bat and flamethrower in the serialized guest view and retained the equipped and short-on-cash notices. Rehearsal and Mutation Lab used one offline cook each.
- **Next:** On two machines, compare a bat and a longer-range tool at the rack, then see whether one cook can cover the other during a breakout bite.

### 2026-12-07 — Keep Pass Tray handoffs on the selected slot

- **Changed:** If a cook switches between identical burgers before the host handles a Pass Tray handoff, the burgers stay put and only that cook gets a retry prompt.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. Two simulated cooks in one offline process checked queued Tab and E with identical Brine Kings during gear-up and combat. A fresh press still swapped the held burger and the tray item. The gear-up check swapped too early before the fix. Rehearsal used one offline cook.
- **Next:** On two machines, have the guest switch between matching Brine Kings at an occupied Pass Tray, then use a fresh press to load the meal and share it after a bite.

### 2026-12-07 — Keep Order Window presses on the selected burger

- **Changed:** Switching slots between identical burgers before an Order Window press resolves keeps both burgers in the inventory. The cook gets a private retry prompt before a sale, meal delivery, or breakout start can use the new selection.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. Two simulated cooks in one offline process verified that queued Tab and E with identical Brine Kings left the sale and breakout start pending until a fresh press. The gear-up case started prematurely before the fix. Rehearsal used one offline cook.
- **Next:** On two machines, have the guest switch between identical burgers at the Order Window during cooking. Then have the host do the same with matching Brine Kings during gear-up and use a fresh press to start the breakout.

### 2026-12-07 — Show where the missing cooks are during the rally

- **Changed:** The Stockroom rally's waiting list shows the room for each cook who still needs to reach the ring. Guests see the room from the latest host position, even while the cook's model is still moving toward it.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, `tests/brine_king_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. The two-cook breakout check reported Dining on the host and Cold Storage when the simulated guest view had a newer position. The eight-cook fixture kept all seven missing cooks on the list. These fixtures used one offline process, and rehearsal used one cook.
- **Next:** On two machines, have one cook reach the ring while the other heads out of Cold Storage through Dining. Check that the waiting list follows their route and clears when the crew escapes.

### 2026-12-07 — Put the final five seconds on the exit sign

- **Changed:** During the last five seconds of a Stockroom rally, the sign above the ring shows the time left beneath the crew count.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. The eight-cook fixture in one offline process checked that the warning stayed off above five seconds and that the host and serialized guest views agreed when it appeared. It then checked the final second and the timeout. The regular breakout used two offline cooks, and rehearsal used one.
- **Next:** On two machines, hold one cook at the Stockroom doorway until the warning comes on, compare the sign on both screens, then enter the ring together.

### 2026-12-07 — Show the crew count over the exit ring

- **Changed:** When the Stockroom rally opens, the sign above the exit ring shows how many required cooks are inside. It updates as cooks step out or disconnect.
- **Verified:** Godot 4.5.1 headless startup, `tests/breakout_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. In one offline process, the host and serialized guest views agreed on the two-cook count as a late arrival entered and a required cook stepped out. The eight-cook fixture verified that a departure reduced the count required to escape. Rehearsal used one offline cook.
- **Next:** On two machines, have one cook step into and back out of the ring while the other watches from the Stockroom doorway. Then enter together to finish the breakout.

### 2026-12-07 — Keep the shared meal status visible during breakout

- **Changed:** After the crew shares a Brine King, the breakout HUD keeps that status visible through the rest of the attempt. A retry shows the restored meal and the regular share prompt.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/breakout_rehearsal_smoke.gd` passed. With two simulated cooks in one offline process, both HUDs kept the status after the personal heal notices expired. The cook carrying a spare saw the status at the Order Window, and the retry offered the restored meal again. Rehearsal used one offline cook.
- **Next:** On two machines, share the Brine King after a bite, then have the cook carrying a spare check their HUD at the Order Window. Retry after a timeout and check that both cooks see the restored meal.

### 2026-12-07 — Point cooks to the last Brine King ingredient

- **Changed:** During gear-up, a cook holding a pickled Classic gets directions to the Loot Pantry when a Brine Heart is in stock. Holding a Brine Heart Classic points them to Dill Pickles at the kitchen topping bench. An empty pantry says it is out of hearts.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, and `tests/breakout_smoke.gd` passed. With two simulated cooks in one offline process, the recipe check compared both cooks' HUDs from a serialized snapshot, checked the empty pantry and nearby rack prompts, then finished and shared the meal.
- **Next:** On two machines, have each cook hold a Classic missing a different ingredient and follow the gear-up directions. Save one finished Brine King and share it after a breakout bite.

### 2026-12-07 — Keep Pickleback summons on the selected burger

- **Changed:** During cooking, the Pickles and Lettuce stations check the slot the cook had selected when they pressed E. If the cook switches between identical Classics before the host handles the press, the topping is held back and only that cook sees a retry prompt.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, queuing Tab and E at Pickles with identical lettuce Classics summoned Pickleback before the fix. Afterward both burgers and the till stayed intact until a fresh press summoned one Pickleback and charged once. Mutation Lab used one offline cook.
- **Next:** On two separate machines, have the guest switch between two lettuce Classics at Pickles, then make a fresh press and fight Pickleback. Use its heart to finish the crew meal and share it during the breakout.

### 2026-12-07 — Keep gear-up Pickles on the selected burger

- **Changed:** If a cook switches between Brine Heart Classics before the Dill Pickles station handles their gear-up press, both burgers stay intact and the till stays full. The cook gets a private prompt to press again.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd` passed. With two simulated cooks in one offline process, queuing Tab and E with identical Brine Heart Classics spent the cash before the fix and preserved it afterward. Fresh presses charged once, and the finished Brine King healed the crew in the breakout. Mutation Lab used one offline cook.
- **Next:** On two separate machines, check the guest's slot switch at the Loot Pantry, then repeat at Dill Pickles with two Brine Heart Classics and share the finished meal during the breakout.

### 2026-12-07 — Keep the Brine Heart when cooks switch between identical burgers

- **Changed:** The Loot Pantry checks the slot the cook was holding when they pressed E. Switching slots before the host handles the press keeps the shared ingredient in stock, even when both burgers have the same toppings. Only the cook who pressed E gets the retry prompt.
- **Verified:** Godot 4.5.1 headless startup, `tests/brine_king_smoke.gd`, `tests/breakout_smoke.gd`, and `tests/lab_smoke.gd`. With two simulated cooks in one offline process, the recipe check queued Tab and E together during gear-up with two identical pickled Classics. It confirmed both burgers and the stocked heart were preserved, then finished the newly selected Brine King with a fresh press. Before the fix, the same regression spent the heart. Mutation Lab used one offline cook.
- **Next:** On two separate machines, have the guest switch between two pickled Classics at the Loot Pantry. Check the stock and both slots, then use a fresh press and carry the finished meal into the breakout.

### 2026-12-06 — Keep the Brine Heart for the selected burger

- **Changed:** Loot Pantry presses carry the burger in hand, including its toppings. If the cook changes their selection before the host handles the press, the ingredient stays in the pantry and that cook gets a retry prompt.
- **Verified:** Godot 4.5.1 startup and `brine_king_smoke.gd`, `breakout_smoke.gd`, and `lab_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the gear-up check queued Tab and a Brine Heart press together. Both burgers and the one stocked heart stayed put. A fresh press finished the selected Brine King, and the cooking check still resolved competing requests for one heart. Mutation Lab used one offline cook.
- **Next:** On two separate machines, have the guest switch between two pickled Classics at the Loot Pantry. Compare the stock and held burgers before a fresh press finishes the crew meal.

### 2026-12-06 — Keep Pickles and Lettuce on the selected burger

- **Changed:** Pickles and Lettuce presses during cooking carry the station and the selected burger. If the cook changes slots before the host handles the press, only that cook sees a prompt to check their hands and press again.
- **Verified:** Godot 4.5.1 startup and `brine_king_smoke.gd`, `breakout_smoke.gd`, and `lab_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the recipe check queued Pickles before moving to Lettuce and confirmed the burger and till stayed put. It then queued Tab and E together and saw both burgers preserved. A fresh Pickles press summoned one Pickleback and charged once. Mutation Lab used one offline cook.
- **Next:** On two separate machines, have the guest switch between a plain and a lettuce-topped Classic at Pickles. Compare the held burgers and till before a fresh summon.

### 2026-12-06 — Show what still blocks a Pickleback summon

- **Changed:** The topping station names the active mutant or tells the cook where to collect the loose Brine Heart before another Pickleback summon. If a press is blocked, the cook gets a private confirmation that they kept their burger.
- **Verified:** Godot 4.5.1 startup and `brine_king_smoke.gd`, `breakout_smoke.gd`, and `lab_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the serialized guest view showed the active mutant, confirmed the blocked press without a charge, then pointed to the Brine Heart in the Kitchen. The summon prompt returned after pickup. Mutation Lab used one offline cook.
- **Next:** On two separate machines, have both cooks attempt the finishing topping, then have one fight while the other watches the station prompt change from the active mutant to the loose heart.

### 2026-12-06 — Mark the counter opening above the mutant

- **Changed:** A COUNTER marker appears above a breakout mutant while cooks can still claim the bonus hit after a missed bite.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `hit_marker_smoke.gd`, and `lab_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the breakout check saw the marker in the host and serialized guest views, cleared it after the bonus hit, and let a later marker expire locally without another snapshot. The reticle check used two offline cooks, and Mutation Lab used one.
- **Next:** On two separate machines, alternate baiting and countering the Jawbreaker. Check whether the marker gives both cooks time to recognize and use the opening.

### 2026-12-06 — Reward a swing after a missed bite

- **Changed:** The first swing that lands on a breakout mutant during missed-bite recovery deals one extra damage. The attacker gets a counter-hit confirmation.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `hit_marker_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the breakout check saw one boosted hit against the Jawbreaker, normal damage from a second cook in the same opening, and normal damage after another opening expired. The reticle check used two offline cooks, and rehearsal used one.
- **Next:** On two separate machines, alternate which cook dodges a bite and which takes the counter. Check whether the opening is long enough to use reliably.

### 2026-12-06 — Give cooks an opening after a dodge

- **Changed:** When a breakout bite misses, the mutant stays in place for the rest of its snap animation. The crew has a brief opening to move or counter before the chase resumes.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the breakout check dodged a bite and saw the mutant hold position in the serialized guest view. The pursuit cue and movement returned after the recovery. Rehearsal used one offline cook.
- **Next:** On two separate machines, have one cook dodge a bite and the other use the opening to close in and swing.

### 2026-12-06 — Follow the open lane at the counter

- **Changed:** When a mutant and its target are both clear of the same counter end, the mutant follows the open lane directly.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `lab_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the breakout check confirmed direct pursuit on both open lanes and a turn around the counter when it blocked the path. McSkitter reached bite range in all four cases. Mutation Lab used one offline cook.
- **Next:** On two separate machines, lead McSkitter down an open counter lane and have the other cook intercept it as it closes in.

### 2026-12-06 — Take the shorter route around the counter

- **Changed:** When a mutant circles the kitchen counter, it picks the end with less sideways travel from its own position and the cook's position.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `lab_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the breakout check placed McSkitter just across the counter's centerline from a cook. It checked both directions and confirmed the mutant took the shorter route and reached bite range on the kitchen side. Mutation Lab used one offline cook.
- **Next:** On two separate machines, bait McSkitter from each end of the counter while the other cook stays out of sight, then circle back to stop its bite.

### 2026-12-06 — Show when you have the mutant's attention

- **Changed:** The breakout HUD tells a cook when a mutant is pursuing them. The notice follows a change of target, and the dodge cue takes over on the targeted cook's HUD during a bite windup.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the serialized HUD notice stayed with the original cook during a near tie, moved when the guest drew the mutant away, and cleared when neither cook could be pursued. The bite check still showed the dodge cue. Rehearsal used one offline cook.
- **Next:** On two separate machines, have one cook draw the mutant off the other, then compare the pursuit and dodge cues through the handoff.

### 2026-12-06 — Keep the chase steady when cooks cross paths

- **Changed:** A breakout mutant sticks with its visible target when another visible cook is only a little closer. A cook who gets clearly closer or steps into bite range can still draw it away.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the breakout check saw the mutant stay on the host when the guest moved 0.25 metres closer, then switch to the guest at a 0.5-metre advantage. The same check covered pursuit through the Cold Storage doorway. Rehearsal used one offline cook.
- **Next:** On two separate machines, cross paths with a mutant on one cook, then have the second step closer to draw it away and set up a rescue.

### 2026-12-06 — Chase the cook in sight

- **Changed:** Breakout mutants pursue the nearest visible cook. When everyone is out of sight, they still pursue the closest cook through the restaurant's doorway routes.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the breakout check used the Cold Storage wall to hide the closer cook. The serialized mutant position moved toward the visible cook in Dining. With both cooks hidden, it moved toward the doorway. Rehearsal used one offline cook.
- **Next:** On two separate machines, split up at Cold Storage. Have the visible cook draw the mutant away from the doorway and give the other cook a chance to circle back and interrupt a bite.

### 2026-12-06 — Preview the rescue bonus during a bite windup

- **Changed:** The teammate interrupt prompt shows the two-second reward during an eligible bite. Once the crew earns that mutant's bonus, later prompts still call for cover.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `hit_marker_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the room HUD showed the offer, the serialized target view showed only the dodge cue, and the offer expired with the windup. The serialized teammate view showed the offer on the first windup, dropped it after the bonus was earned, and showed a fresh offer for the next mutant. The reticle check used two offline cooks, and rehearsal used one.
- **Next:** On two separate machines, trade off baiting bites. Check that whoever can interrupt sees the offer before the first rescue and still sees the cover cue on a later bite.

### 2026-12-06 — Buy the crew time by stopping a bite

- **Changed:** The first teammate rescue against each breakout mutant adds two seconds to the crew clock. Both cooks see the bonus in their rescue confirmations.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `hit_marker_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the breakout check verified the bonus once per mutant, no extra time for a repeated rescue, and 14 seconds to rally when the final mutant fell to a first rescue with one second left. The reticle check used two offline cooks, and rehearsal used one.
- **Next:** On two separate machines, stop two bites from the same mutant and compare the crew clock after each. Check whether the first bonus makes taking turns covering each other worthwhile.

### 2026-12-06 — Confirm when a teammate stops a bite

- **Changed:** The cook who stops a bite and the cook they save each get a personal HUD confirmation, including when the rescue hit defeats the mutant.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `hit_marker_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the serialized HUD views showed the correct confirmation after a nonlethal rescue and cleared it after expiry. A lethal rescue kept both confirmations visible when the next mutant spawned. The reticle check used two offline cooks, and rehearsal used one.
- **Next:** On separate machines, have one cook bait a bite and a teammate stop it with the finishing hit. Compare the two confirmations while the next mutant spawns.

### 2026-12-06 — Call out who needs cover during a mutant bite

- **Changed:** When a mutant winds up a bite in the breakout, teammates see the targeted cook's crew name in their interrupt prompt. The targeted cook still sees the dodge cue.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `hit_marker_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in an offline process, the breakout check saw the guest's name in the room HUD and the dodge cue in the serialized guest view. The room's named cue cleared after the dodge. The reticle check used two offline cooks, and rehearsal used one.
- **Next:** On separate machines, have one cook bait a bite and a teammate interrupt it. Compare who each HUD names and how quickly the cue clears.

### 2026-12-06 — Keep retry presses from loading a held meal

- **Changed:** Presses made to retry a timed-out breakout only request a retry. If the host is holding a Brine King and starts with an empty tray, loading it takes a fresh press during the new countdown.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the breakout check queued two retry presses at the window and confirmed the held burger stayed in inventory. A fresh countdown press loaded it. The check also rejected a guest retry and a distant host retry. Rehearsal used one offline cook.
- **Next:** On two separate machines, have the host double-press **E** to retry with a Brine King in hand and an empty tray. Compare both views before and after the fresh load press.

### 2026-12-06 — Show what the crew meal restored in the breakout recap

- **Changed:** The breakout recap shows how much health the crew recovered from the Brine King after an escape or timeout. Each retry starts its own total.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the serialized recap reported 3 health after an escape, 1 after a timeout, and 1 after sharing on the retry. A run without a heal showed no meal line. Rehearsal used one offline cook.
- **Next:** On two separate machines, compare both recaps after sharing the Brine King. Retry and compare again after saving the meal through the end of the attempt.

### 2026-12-06 — Load the first Brine King at the empty tray

- **Changed:** During the countdown or fight, a cook can load the first Brine King directly onto an empty Pass Tray. Cooks in reach see how to select a stowed Brine King and load it there.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, competing tray requests loaded one Brine King and the next combat press healed the guest. The other cook kept their burger when trying to refill the tray after sharing. Retry restored the first meal. Rehearsal used one offline cook.
- **Next:** On two separate machines, have the guest load a Brine King onto an empty tray during combat. Compare the load and heal prompts on both HUDs, then try a spare after sharing.

### 2026-12-06 — Save the crew meal after combat starts

- **Changed:** Cooks can swap a held Brine King for an ordinary item on the Pass Tray after the first mutant spawns. A separate press shares the meal once it's on the tray.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the breakout check ran competing swaps during the countdown and again during combat. Both preserved the displaced burger, left the second Brine King with its cook, and healed only on a fresh share press. A retry restored the reserved meal. Rehearsal used one offline cook.
- **Next:** On two separate machines, wait for the first mutant to spawn, have the guest swap in a Brine King, and confirm both screens leave the meal on the tray until someone presses again.

### 2026-12-06 — Save the crew meal during the countdown

- **Changed:** A cook holding a Brine King can swap it for an ordinary item on the Pass Tray during the breakout countdown. The cook keeps the displaced item, and a fresh press during combat shares the meal.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, competing countdown swaps reserved one Brine King and preserved the other burger and the displaced item. Combat sharing healed the guest, and retry restored the reserved meal. Rehearsal used one offline cook.
- **Next:** On two separate machines, start the countdown with an ordinary burger on the tray. Have the guest swap in the Brine King and verify that the swap and later heal agree on both screens.

### 2026-12-06 — Spot a blocked crew meal before the breakout

- **Changed:** During gear-up, the HUD names any ordinary item on the Pass Tray and tells the crew they can swap in a Brine King for a crew heal.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the host saw the Mystery Burger from the Order Window and the serialized guest HUD showed how to swap at the tray. The swap preserved the Mystery Burger and its pickles, cleared the cue, and let the crew carry the Brine King into combat. Rehearsal used one offline cook.
- **Next:** On two separate machines, leave an ordinary burger on the tray while the host gears up. Have the guest swap in the Brine King and confirm both HUDs show it ready before starting.

### 2026-12-06 — Check your loadout before the breakout

- **Changed:** The gear-up HUD keeps each cook's equipped weapon next to the shared till. At the Weapon Rack, the selected item shows whether it's already equipped or how much the crew is short.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `breakout_rehearsal_smoke.gd`, and `lab_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the host spent the final shared dollars on a Spiked Bat. The host saw it marked equipped, the serialized guest view showed the shortfall, and each cook's weapon was still visible at the Order Window. The rehearsal and lab checks each used one offline cook.
- **Next:** On two separate machines, spend the final shared dollars at the Weapon Rack and compare both gear-up HUDs. Start the breakout and compare the heal preview after each cook takes a bite.

### 2026-12-06 — Keep weapon requests at the rack

- **Changed:** A Weapon Rack press requires the cook to still be in rack range when the host processes it. A delayed equip press keeps gear-up open if the host has since moved to the Order Window.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, `breakout_rehearsal_smoke.gd`, and `lab_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the breakout check queued an equip at the rack and moved the host to the window before processing it. The serialized view kept the balance, weapon, and gear-up state. A fresh rack press equipped the Spiked Bat and charged once. Rehearsal and Mutation Lab each used one offline cook.
- **Next:** On two separate machines, compare the equipment and shared till after gear-up. Start the breakout and compare both heal previews after each cook takes a bite.

### 2026-12-06 — Preview the crew's total heal before sharing

- **Changed:** During the breakout, the HUD shows how much health the Brine King would restore across the injured crew. The share prompt stays at the Pass Tray so cooks can call out the payoff from anywhere in the room.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the host and serialized guest HUDs agreed at +2 and then +3 as a second cook took a bite. Sharing restored those three points and cleared the preview. Rehearsal used one offline cook.
- **Next:** On two separate machines, compare the preview after each cook takes a bite, then see whether the displayed total helps the crew decide when to share.

### 2026-12-06 — Keep the crew meal when a bite lands after the press

- **Changed:** Pressing **E** at the Pass Tray while the HUD shows the crew at full health keeps the Brine King for later, even if someone gets bitten before the host processes the input.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. With two simulated cooks in one offline process, the breakout check pressed **E** at full health, landed two bites on the guest before processing input, and checked the saved meal in the serialized guest view. A fresh share press and a competing request healed both cooks using one burger. Rehearsal used one offline cook.
- **Next:** On two separate machines, have the guest press **E** at the tray while the host baits a bite. Compare both HUDs, then press again once the share prompt appears.

### 2026-12-06 — Show when the crew can share the Brine King

- **Changed:** The breakout countdown shows each cook's health. When the crew has a Brine King on the Pass Tray and someone is injured, cooks within reach see when they can press **E** to share it.
- **Verified:** Godot 4.5.1 startup and `breakout_smoke.gd`, `brine_king_smoke.gd`, and `breakout_rehearsal_smoke.gd` passed headlessly. The breakout check compared the host HUD with a serialized guest HUD for two simulated cooks in one offline process. A press queued in the last tenth of a second preserved the injured cook's health and the meal at combat start. A fresh press shared the burger. The rehearsal used one offline cook.
- **Next:** On two separate machines, compare both HUDs when an injured guest presses at the Pass Tray just before combat. Have the guest press again once the share prompt appears and confirm the heal on both screens.

### 2026-12-05 — Share the crew meal only on a combat press

- **Changed:** A Pass Tray press made before combat can't turn into a Brine King share when the countdown ends. Sharing takes a fresh press during combat.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd` and `brine_king_smoke.gd` with two simulated cooks in offline processes, and `breakout_rehearsal_smoke.gd` with one offline cook. The breakout check queued a tray press during a retry countdown and processed it after the mutant spawned. The meal stayed on the tray and the injured cook's health stayed the same until a fresh press shared it.
- **Next:** On separate machines, have an injured guest press at the tray just before the countdown ends and compare both HUDs before someone shares the meal during combat.

### 2026-12-05 — Swap the burger the cook selected

- **Changed:** Pass Tray requests during cooking and gear-up check the selected item and toppings as well as the tray state. If the cook changes slots before the host handles the press, their items and the tray stay put. Only that cook sees the retry prompt.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, and `breakout_rehearsal_smoke.gd` with one offline cook. The recipe test queued **Tab** and **E** during gear-up and confirmed that all three Brine Kings kept their places. A fresh press swapped the Moldy Cheese burger onto the tray and both views showed its extra topping.
- **Next:** On separate machines, have the guest cycle between two Brine Kings while swapping at an occupied tray. Compare both HUDs after a fresh press and when the chosen burger carries into combat.

### 2026-12-05 — Show the extra toppings on the crew meal

- **Changed:** The shared HUD names any extra toppings on the Brine King in the Pass Tray during gear-up, the countdown, and combat. Cooks can tell which burger the crew saved even when they are across the room.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd` and `brine_king_smoke.gd` with two simulated cooks in offline processes, and `breakout_rehearsal_smoke.gd` with one offline cook. The breakout check delivered a Brine King with Shredded Lettuce and saw the extra in host and serialized guest views. The line cleared after sharing and stayed hidden for a standard Brine King.
- **Next:** On separate machines, swap two Brine Kings with different extra toppings at the Pass Tray, then compare both HUDs as the chosen burger carries into combat.

### 2026-12-05 — Deliver the Brine King the cook selected

- **Changed:** Order Window presses for the breakout carry the selected item and toppings. If a cook switches before the host handles the press, the tray stays as it was and the cook gets a prompt to try again. The host can confirm the new choice with a fresh press to start with that meal.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, and `breakout_rehearsal_smoke.gd` with one offline cook. The recipe check queued **Tab** and **E** together during gear-up, then verified that the newly selected burger only loaded on a fresh press. The breakout check verified the private retry prompt during the countdown and successful delivery during combat.
- **Next:** On separate machines, have the guest switch between two Brine Kings with different toppings at the Order Window. Compare which burger reaches the tray before and after the countdown.

### 2026-12-05 — Serve the burger the cook actually selected

- **Changed:** Order Window requests carry the selected burger and toppings along with the displayed payout. If the selection changes before the host processes the order, the cook keeps the burgers and gets a prompt to check the current order.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, and `lab_smoke.gd` with one offline cook. The recipe check queued **Tab** and **E** together while a Brine King and a topped Mystery Burger each paid $53. The queued serve left both burgers in inventory. A fresh press sold the selected Mystery Burger at $53.
- **Next:** On separate machines running the same build, have a guest switch between equally priced burgers while pressing **E** and verify that only a fresh serve sells the selection they see.

### 2026-12-05 — Keep the burger when its offer changes

- **Changed:** If the Order Window payout changes while a serve is queued, the cook keeps their burger and sees the updated offer. Only that cook gets the prompt to check the offer and press **E** again.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, and `lab_smoke.gd` with one offline cook. The recipe check queued two orders together. The guest's pickled Classic claimed the special and the host kept their Brine King as its quote moved from $53 to $48. The retry prompt appeared only for the host, and a fresh press sold it at $48.
- **Next:** On separate machines, queue two orders for the same special. Have the cook with the Brine King choose whether to accept the new offer or carry it into the breakout.

### 2026-12-05 — Preview what a burger earns at the window

- **Changed:** The Order Window shows the payout for the burger in hand, including toppings and current bonuses, and indicates when that sale would clear the shift. Cooks can use the preview to decide which burger to serve and which to keep for the breakout.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, and `lab_smoke.gd` with one offline cook. The recipe check matched a $55 Brine King preview to its actual payout and compared both cooks' previews before a $19 Classic cleared the shift and left the Brine King in hand.
- **Next:** On separate machines, compare the window previews while a teammate serves the current special. Check whether the updated preview helps the crew choose which burger to save.

### 2026-12-05 — Save the second burger on the final order

- **Changed:** The sale that fills the till closes the cooking shift immediately. If another serve is queued in the same host update, that cook keeps their burger for gear-up.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, and `lab_smoke.gd` with one offline cook. The recipe check queued two serves together. A Classic filled the till and the host kept the Brine King with its extra topping. A fresh press loaded that burger onto the Pass Tray and began the countdown.
- **Next:** On separate machines, have one cook serve a Classic and the other bring a Brine King as the till approaches its target. Check that the later request keeps the burger and that both screens show gear-up before the host starts.

### 2026-12-05 — Keep serving separate from starting the breakout

- **Changed:** An Order Window press made during the cooking shift can serve an order while the cook is still in range. If the shift has already cleared, that press leaves gear-up open so the host can start the fight when the crew is ready.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, and `lab_smoke.gd` with one offline cook. The recipe check queued an Order Window press before moving the cook to Lettuce and another before a teammate served the final order. The first left the burger untouched, the second left gear-up open, and a fresh press started the countdown.
- **Next:** On separate machines, bring two finished burgers to the window on the last order and compare the held burgers and gear-up HUD as the host chooses when to start.

### 2026-12-05 — Keep a heart pickup from starting the fight

- **Changed:** Pressing **E** on a loose Brine Heart requests a pickup. If another cook takes it first or the requesting cook moves out of range, the press ends there. Starting the breakout still takes a fresh Order Window press.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, and `breakout_rehearsal_smoke.gd` with one offline cook. The recipe check queued two presses beside the Order Window during gear-up, banked one heart, and kept the countdown off. It also checked a delayed press after moving out of range and a fresh window press.
- **Next:** On separate machines, defeat Pickleback near the Order Window and have both cooks reach for the heart as gear-up begins. Check the shared pantry count and that the host can choose when to start.

### 2026-12-05 — Tell gear-up cooks where the heart dropped

- **Changed:** The gear-up HUD names the room where an unclaimed Brine Heart is lying. When a cook gets within reach, the HUD offers the usual pickup prompt. The location clears for everyone once the heart reaches the pantry.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, and `breakout_rehearsal_smoke.gd` with one offline cook. The recipe check compared a host view at the Order Window and a serialized guest view from the Break Room. Both identified the Kitchen drop, the nearby view offered pickup, and both location cues cleared after collection.
- **Next:** On separate machines, have Pickleback follow a cook into a side room before it drops the heart. Clear the shift and see whether the other cook can find it from the room cue.

### 2026-12-05 — Keep Pickleback's drop through gear-up

- **Changed:** A Brine Heart on the floor survives the last order and can still be collected for the crew's meal during gear-up. The world prompt shows the pickup until the crew collects it or starts the breakout.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, plus `breakout_rehearsal_smoke.gd` with one offline cook. The recipe check defeated a crafted Pickleback, served the last order, and saw the heart at the same location in a serialized snapshot. It tested a distant pickup and two competing pickups, then used the single stocked heart in gear-up.
- **Next:** On separate machines, have one cook win the shift while the other leaves Pickleback's heart on the floor. Compare the pickup prompt and pantry count as both reach it during gear-up.

### 2026-12-05 — Add the last pickles during gear-up

- **Changed:** After the shift clears, a cook holding a Classic that already has a Brine Heart can add Dill Pickles at their usual station for $2. The gear-up HUD offers the finish there.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, plus `breakout_rehearsal_smoke.gd` with one offline cook. The recipe check confirmed that a plain Classic kept its toppings, repeat presses paid once, and a delayed Pickles press could not start the breakout at the window. The finished burger healed the host in combat.
- **Next:** With two cooks on separate machines, carry one Classic with pickles and another with a heart into gear-up. Finish them at their respective stations, decide which one goes on the tray, and compare the two HUDs.

### 2026-12-05 — Finish the Brine King during gear-up

- **Changed:** After the shift clears, a cook carrying a Classic with Dill Pickles can select a stocked Brine Heart at the Loot Pantry to finish the crew's meal before the breakout.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, plus `breakout_rehearsal_smoke.gd` with one offline cook. The recipe check reserved the heart when the burger lacked pickles, preserved an alternate find, and used the finished burger to heal the host during combat.
- **Next:** On two separate machines, split the cooking so one cook clears the last order while the other holds a pickled Classic. Finish the Brine King in gear-up and compare both pantry and tray HUDs before starting the fight.

### 2026-12-05 — Tell the cook who missed the last Brine Heart

- **Changed:** If the Brine Heart runs out before a cook's pantry request is processed, only that cook sees the out-of-stock notice near the pantry. It stays visible for 2.5 seconds while the shared kitchen feed can show the successful craft and other actions.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, and `lab_smoke.gd` with one offline cook. The recipe check queued both requests in one host update and replayed the resulting snapshot. It checked that another station update did not erase the notice, that the notice stayed near the pantry, and that it expired.
- **Next:** On two separate machines, race for the last Brine Heart while another cook works at a station. Check what each cook reads before leaving the pantry.

### 2026-12-05 — Keep a pantry press tied to the pantry

- **Changed:** Pressing **E** at the Loot Pantry carries the selected ingredient and the station to the host. The cook must still be in pantry range when the host processes it, so a delayed press cannot apply another station's topping after the cook moves.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, and `lab_smoke.gd` with one offline cook. The recipe check replayed a pantry press after the cook moved to Lettuce and saw no mutation or charge. It also queued two requests for the last Brine Heart in one host update and confirmed through a serialized snapshot that only one cook used it and the other topping stayed stocked.
- **Next:** On separate machines, have both cooks request the last heart, then have one repeat while walking away. Compare both burgers, the pantry count, and the out-of-stock message.

### 2026-12-05 — Browse stocked ingredients first

- **Changed:** The Loot Pantry's arrow keys skip empty slots when anything is stocked. A completely empty pantry still shows the full catalog, as does Mutation Lab. A cook's current selection stays in place if someone uses the last of that ingredient, so pressing **E** still requests the item shown.
- **Verified:** Godot 4.5.1 passed `brine_king_smoke.gd` and `breakout_smoke.gd` with two simulated cooks in offline processes, and `lab_smoke.gd` with one offline cook. The recipe check used the room's arrow-key input to reach the only stocked Brine Heart, wrap between it and a Basement Egg, and craft the Brine King. A repeated **E** after the heart was spent left the egg untouched.
- **Next:** On two separate machines, split the Pickleback fight and the recipe handoff. Have both cooks select the last Brine Heart, then check that the second cook keeps their chosen slot and the crew uses only one heart.

### 2026-12-05 — Drop a bite target who disconnects

- **Changed:** A cook who disconnects during a breakout bite windup immediately stops being the target. If the mutant picks another cook, it starts a fresh warning before it can bite.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd`, `hit_marker_smoke.gd`, and `brine_king_smoke.gd` with two simulated cooks in offline processes. The breakout check invoked the host departure handler during the guest's windup and replayed a snapshot with the old warning cleared. A nearby host then got a full windup, and the guest's stowed meal still recovered to the tray.
- **Next:** In a separate-machine playtest with three cooks, disconnect the targeted cook during a Bunshee windup and have the remaining two compare which nameplate is marked next.

### 2026-12-05 — Show which cook is about to get bitten

- **Changed:** During a breakout bite windup, teammates see an amber exclamation mark on the targeted cook's nameplate. The warning clears when the bite is interrupted, resolves, or expires on the receiving screen.
- **Verified:** Godot 4.5.1 passed `hit_marker_smoke.gd`, `breakout_smoke.gd`, and `crew_movement_smoke.gd` in offline two-cook fixtures. Snapshot playback checked the target's nameplate, local expiry without another snapshot, and immediate clearing when the host snapshot cleared the bite.
- **Next:** With a crew on separate machines, have nearby cooks draw the Bunshee's attention and check whether the nameplate lets the helper identify the target in time to interrupt.

### 2026-12-05 — Give a rescued cook room to back away

- **Changed:** A teammate who interrupts a breakout bite staggers the mutant in place for 0.4 seconds. The mutant then resumes pursuit, with its bite cooldown already running.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd` and `brine_king_smoke.gd` with two simulated cooks in one offline process, and `breakout_rehearsal_smoke.gd` with one offline cook. After the rescue hit, the breakout check moved the target away, confirmed the mutant stayed put in the serialized snapshot, then confirmed that pursuit resumed and the canceled bite did no damage.
- **Next:** On separate machines, trade rescue hits against the Bunshee and see whether the pause gives the targeted cook enough room to turn a corner or reach the Pass Tray.

### 2026-12-05 — Knock a mutant off your teammate

- **Changed:** During a breakout bite windup, a landed hit from a different cook interrupts the bite and gives the target time to move. The target still gets the dodge cue, and the rest of the crew sees the interrupt prompt.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd` and `brine_king_smoke.gd` with two simulated cooks in one offline process, and `breakout_rehearsal_smoke.gd` with one offline cook. The breakout check used two nonlethal spatula hits. The targeted host's hit left the windup active, and the guest's hit cleared it in the serialized snapshot. The host took no damage when the original bite would have landed.
- **Next:** On separate machines, trade off drawing and interrupting bites against the Bunshee to see whether the windup gives the helper enough time to react.

### 2026-12-05 — Call out the next mutant and its landmark

- **Changed:** During the countdown and between enemies, the HUD names the next mutant and its spawn landmark. A cook in a side room can use the callout to decide where to regroup even when the amber marker is out of sight.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd` with two simulated cooks in one offline process and `breakout_rehearsal_smoke.gd` with one offline cook. The host HUD and a guest view restored from a serialized snapshot agreed on all three callouts, including from a guest position in the Break Room. The callout cleared when the mutant arrived and stayed off in the exit drill.
- **Next:** On two separate machines, have one cook read the callout from a side room while the other uses the marker in Dining, then compare whether they reach the same spot during the pause.

### 2026-12-05 — Mark where the next mutant will arrive

- **Changed:** An amber **MUTANT INCOMING** sign marks the next spawn during the breakout countdown and the pause between enemies. It clears when the mutant arrives, so cooks can use the pause to reposition.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd` with two simulated cooks in one offline process, plus `breakout_rehearsal_smoke.gd` with one offline cook. The breakout check compared the host marker with a guest view restored from a serialized snapshot, checked the next two spawn positions, and confirmed the marker cleared when enemies arrived and when the rally opened. The solo exit drill stayed clear of spawn warnings.
- **Next:** In a two-machine playtest, approach the next spawn from opposite sides of Dining and check that both cooks can locate the marker during the short pause.

### 2026-12-05 — Count a Stockroom escape at the buzzer

- **Changed:** If the final required cook reaches the ring on the host update that takes the rally clock to zero, the crew escapes.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd` and `breakout_rehearsal_smoke.gd` in offline processes. The two-cook breakout walked the guest across the ring on the final update and replayed a successful 2/2 recap at 0.0 seconds while a late joiner remained outside. An eight-cook fixture with missing cooks and a solo drill that waited outside still timed out.
- **Next:** On two separate machines, have the guest sprint or jump through the ring just as time expires and compare both HUDs with the final recap.

### 2026-12-05 — Match rally arrivals to the floor ring

- **Changed:** The Stockroom rally uses the floor ring's footprint to count arrivals. A cook jumping or sliding through the ring counts as inside while their horizontal position stays within it.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd` and `breakout_rehearsal_smoke.gd`. The eight-cook fixture in one offline process counted a cook above the inside edge and removed them just beyond it at the same height. The two-cook breakout and one-cook timed exit drill also passed.
- **Next:** On two separate machines, have one cook jump through the Stockroom ring near the deadline while another is already inside. Compare both HUDs as the crew clears the breakout.

### 2026-12-05 — Put the first exit turn on the rally HUD

- **Changed:** Once the Stockroom rally opens, cooks in the Break Room or Cold Storage see a reminder to go through Dining. Cooks below the Stockroom see a reminder to take the ramp. The extra line clears as they leave those areas.
- **Verified:** Godot 4.5.1 passed `breakout_rehearsal_smoke.gd` with one offline cook and `breakout_smoke.gd` with two simulated cooks in one offline process. The solo check saw the basement and side-room cues during the timed walks and saw the side-room cue clear in Dining. The breakout check used a serialized host snapshot to compare a late cook in a side room with a cook already in Dining.
- **Next:** In a two-machine breakout, have one cook finish the fight while the other faces away from the sign in a side room. Check whether the HUD cue gets both cooks to the Stockroom within the rally clock.

### 2026-12-05 — Practice the twelve-second escape

- **Changed:** Solo **Practice exit route** now uses the same twelve seconds a close fight leaves the crew. The countdown tells the cook how long they have to follow the signs to the Stockroom.
- **Verified:** Godot 4.5.1 passed `breakout_rehearsal_smoke.gd` with one offline cook and `breakout_smoke.gd` with two simulated cooks in one offline process. The solo check walked the basement, Break Room, and Cold Storage routes within twelve seconds, then confirmed that repeating a drill resets the clock and waiting in place times out at the deadline.
- **Next:** With two cooks on separate machines, finish the real fight near the deadline with one cook in a side room, then see whether both can read the route and reach the Stockroom together under pressure.

### 2026-12-05 — Give close fights time to reach the exit

- **Changed:** Defeating the final mutant gives the crew at least 12 seconds to reach the Stockroom exit. Crews that finish the fight faster keep whatever time is left above that minimum.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd` and `brine_king_smoke.gd` with two simulated cooks in one offline process, plus `breakout_rehearsal_smoke.gd` with one offline cook. The breakout check raised a two-second clock to twelve on both HUDs and completed the rally. The eight-cook rally fixture kept an existing 30-second clock and still timed out when the crew stayed split.
- **Next:** With two cooks on separate machines, finish the fight near the deadline with one cook in a side room. Check whether twelve seconds gives both cooks enough time to read the route and reach the Stockroom together.

### 2026-12-05 — Confirm each cook's Brine King heal

- **Changed:** After the crew shares a Brine King during combat, each healed cook sees how much health they recovered. The confirmation follows them away from the tray for 2.5 seconds while the fight continues.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd` and `brine_king_smoke.gd` with two simulated cooks in one offline process, plus `breakout_rehearsal_smoke.gd` with one offline cook. Serialized snapshots showed one point recovered for the host and two for the guest. Repeat tray presses and a follow-up bite left both confirmations visible until they expired.
- **Next:** In a two-machine breakout, share while cooks are missing different amounts of health, then move away from the tray and compare both confirmations during combat.

### 2026-12-05 — Save the crew meal when a cook disconnects

- **Changed:** If the crew still has an empty meal slot during the countdown or fight, a departing cook's Brine King goes onto the Pass Tray with its toppings intact. The host checks the cook's hand and then their pockets. The rescued burger becomes the meal for that attempt and its retries.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd` and `brine_king_smoke.gd` with two simulated cooks in one offline process, plus `breakout_rehearsal_smoke.gd` with one offline cook. The breakout check used the host's departure handler during combat and verified stowed toppings, an uninterrupted clock, healing, and retry restoration. A later departure left the spent meal slot alone.
- **Next:** In a two-machine playtest, compare the injured-cook HUDs after a delivery, then repeat with the guest disconnecting before delivery to check the recovery cue.

### 2026-12-05 — Show when the crew can use its meal

- **Changed:** During the fight, the Brine King HUD tells cooks when the crew is at full health and shows how many cooks are injured as bites land. The share prompt appears at the Pass Tray when someone can heal.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd` and `brine_king_smoke.gd` with two simulated cooks in one offline process, and `breakout_rehearsal_smoke.gd` with one offline cook. The breakout test compared the host HUD with a guest view restored from a serialized snapshot, then checked the full-health, one-injury, two-injury, and spent-meal states.
- **Next:** On two separate machines, deliver the meal during a fight and compare when both HUDs show the first injury and when the cook at the tray sees the share prompt.

### 2026-12-05 — Keep a delivered meal safe from delayed tray presses

- **Changed:** During the fight, the host checks which Pass Tray state the cook saw before sharing a Brine King. If the tray changed, the affected cook gets a prompt to check it and press **E** again.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd` and `brine_king_smoke.gd` with two simulated cooks in one offline process, and `breakout_rehearsal_smoke.gd` with one offline cook. The breakout check delivered a stowed burger after crossing the countdown, replayed a press from when the tray was empty, and confirmed that the meal stayed on the tray and only the requesting cook saw the retry prompt. A fresh press shared the meal and cleared the prompt.
- **Next:** With two cooks on separate machines, compare the tray HUDs as one cook delivers during the fight and the other waits near the tray to share.

### 2026-12-05 — Let guests deliver the crew meal during gear-up

- **Changed:** Any cook can bring a selected Brine King to the Order Window during gear-up when the Pass Tray is empty. The crew sees the burger on the tray, and the host decides when to start the breakout.
- **Verified:** Godot 4.5.1 passed `breakout_smoke.gd` and `brine_king_smoke.gd` with two simulated cooks in one offline process, plus `breakout_rehearsal_smoke.gd` with one offline cook. The breakout smoke check covered guest delivery during gear-up, rejection out of range, and a stowed burger selected across the countdown and delivered during combat. The host and the guest's serialized snapshot showed the same tray meal.
- **Next:** On two separate machines, have the guest cycle to a stowed Brine King across the countdown, deliver it at the Order Window, and compare both HUDs before sharing it.

### 2026-12-04 — Unstow the crew's breakout meal

- **Changed:** Cooks can use Tab during the breakout countdown and fight. If the crew's first meal can still be loaded, a cook with a stowed Brine King gets a prompt to select it and deliver it at the Order Window.
- **Verified:** Godot 4.5.1 passed the breakout and Brine King smoke checks with two simulated cooks in one offline process. The breakout check selected a stowed burger during the countdown and after combat started, then exercised delivery, sharing, and retry.
- **Next:** With two cooks on separate machines, have the guest cycle to a stowed Brine King across the countdown boundary and check whether both HUDs show the same tray meal after delivery.

### 2026-12-04 — Deliver the first meal after the countdown

- **Changed:** Cooks can still bring the crew's first Brine King to the Order Window after combat starts. The clock keeps running. Sharing the burger uses up the attempt's meal slot, while a retry restores the loaded burger.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_smoke.gd` with two simulated cooks in one offline process. It loaded a guest's burger after the first mutant spawned, shared it, rejected a second burger, and restored the original on retry. Both HUDs used serialized host snapshots.
- **Next:** Test a delivery across the countdown boundary on separate machines and check that the crew sees and can share the same meal.

### 2026-12-04 — Last call for the breakout meal

- **Changed:** Any cook carrying a Brine King can load it at the Order Window during the countdown if the Pass Tray is empty. The timer keeps running, everyone sees when the burger is ready, and a retry restores it.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_smoke.gd` with two simulated cooks in one offline process. It rejected a load from across the room, moved one burger from the guest's hand to the tray at the window without resetting the timer, and showed the confirmation in both cooks' snapshot HUDs. The burger healed the crew after combat started.
- **Next:** Try the countdown handoff on separate machines and check that both cooks see confirmation before the fight.

### 2026-12-04 — Load the meal at the Order Window

- **Changed:** If the Pass Tray is empty, the host can hold a Brine King and press **E** at the Order Window to load it and start the breakout in one action. The countdown confirms the meal is ready. An occupied tray keeps its current item.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/brine_king_smoke.gd` with two simulated cooks in one offline process. The test moved a recovered burger from the host's hand into the tray and the retry's starting state, then used it to heal. A separate start kept both an occupied tray and the host's held burger intact.
- **Next:** In a separate-machine playtest, check that every cook sees the meal confirmation during the countdown.

### 2026-12-04 — Show recovered burgers waiting

- **Changed:** The Pass Tray sign flags recovered Brine Kings waiting behind the current item. Near the tray and throughout gear-up, the HUD shows how many are waiting and tells cooks to collect the tray item with an empty slot.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/brine_king_smoke.gd` with two simulated cooks in one offline process. Replayed snapshots showed the count after a different station replaced the recovery message, then stepped from two to one to zero as the tray cleared. Knockout recovery showed the same hint during cooking.
- **Next:** On separate machines, see whether the crew can find and load a recovered Brine King before the host starts the breakout.

### 2026-12-04 — Keep delayed handoffs at the tray

- **Changed:** A Pass Tray press still targets the tray if the cook moves while the action is queued. The host checks that the cook is still in range before using it.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/brine_king_smoke.gd` with two simulated cooks in one offline process. It queued normal tray input, moved the cook to Stock or the Order Window, and confirmed the press neither bought a patty nor started the breakout. Contested swaps and breakout meal sharing also passed.
- **Next:** On separate machines, race for the same tray item and walk away while comparing the handoff feedback.

### 2026-12-04 — Keep Pass Tray confirmations visible

- **Changed:** Each cook gets their own short Pass Tray confirmation alongside shared kitchen updates. A cook can read what they just collected or swapped while walking away. Retry prompts stay near the tray.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/brine_king_smoke.gd` with two simulated cooks in one offline process. An unrelated station update reached the snapshot before playback, and both cooks still saw the correct handoff outcome. The test also checked leaving the tray, expiration, and a successful retry.
- **Next:** Compare the two cooks' HUDs while they move away from the tray during a separate-machine playtest.

### 2026-12-04 — Pass Tray retry feedback

- **Changed:** When a handoff loses a race at the tray, only that cook sees the retry prompt. The successful cook sees the swap confirmation. The retry prompt clears after the cook tries again against the current tray or after 2.5 seconds.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/brine_king_smoke.gd` with two simulated cooks in one offline process. Replayed snapshots showed different feedback for each cook during cooking and gear-up. The check covered expiration and a successful retry with the correct burger.
- **Next:** On separate machines, compare how quickly the winner sees confirmation and the other cook sees the retry prompt.

### 2026-12-04 — Competing Pass Tray requests

- **Changed:** When two cooks use the same Pass Tray state, the first valid handoff goes through. The other cook keeps their item and gets a prompt to check the tray and press **E** again.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/brine_king_smoke.gd` with two simulated cooks in one offline process. Both requests reached the host in the same tick. The later request stayed invalid even after the original burger returned, and a fresh snapshot let the second cook swap successfully.
- **Next:** Check the retry prompt and item ownership on separate machines when two cooks use the tray together.

### 2026-12-04 — Swap items on the Pass Tray

- **Changed:** Press **E** at an occupied Pass Tray with an item in hand to swap the two. This works during cooking and gear-up, so a cook can leave a Brine King for the breakout while picking up the item already on the tray.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/brine_king_smoke.gd` with two simulated cooks in one offline process. It checked successive swaps, range validation, topping masks in serialized snapshots, and a swapped Brine King healing the crew.
- **Next:** Play a shift on separate machines and check how the swap feels when two cooks reach the tray together.

### 2026-12-04 — Save the burger after a knockout

- **Changed:** A cook who gets knocked out while holding a Brine King sends it to the Pass Tray with its toppings intact. If the tray is occupied, the burger appears when the crew clears it. The cook still respawns, the till loses $8, and stowed items stay in their slots.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/brine_king_smoke.gd` with two simulated cooks in one offline process. A real mutant bite sequence preserved the burger through an occupied tray and a serialized snapshot. The check also verified the respawn, till penalty, and untouched stowed burger.
- **Next:** Play a shift on separate machines and check that the crew can recover its breakout meal when the cook carrying it disconnects or gets knocked out.

### 2026-12-04 — Recover a departing cook's Brine King

- **Changed:** If a cook leaves during the shift or gear-up, their held and stowed Brine Kings go to the Pass Tray. An occupied tray keeps its current item. Recovered burgers appear as it clears, with their toppings intact.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/brine_king_smoke.gd` using two simulated cooks in one offline process. The host departure handler preserved an occupied tray, recovered held and stowed burgers once, and displayed them through serialized snapshots. A recovered burger healed the cook in the breakout.
- **Next:** In the separate-machine playtest, have a cook disconnect with a stowed Brine King and check that the remaining crew can retrieve and share it.

### 2026-12-04 — Stable Stockroom rally roster

- **Changed:** The host sets the rally roster when the Stockroom exit opens. A friend who connects during the rally can follow the crew without holding up the escape. A cook who disconnects drops off the required roster.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_smoke.gd`. In one offline process, two cooks reached the exit while a third joined late and stayed outside. An eight-cook fixture verified that a departure reduced the headcount, and the snapshot receiver used that headcount in the recap.
- **Next:** In a separate-machine playtest, join and disconnect during the final rally and compare the roster, prompts, and result on each screen.

### 2026-12-04 — Clear route past the Pass Tray

- **Changed:** The Stockroom chevrons now lead around the Pass Tray on the dining-room side. Arrows at the Break Room and Cold Storage doors lead into that lane.
- **Verified:** Godot 4.5.1 ran the solo rehearsal in Windows Compatibility mode with one offline cook. Moving captures showed the tray obscuring part of the original trail. After the move, the arrows stayed visible alongside the tray through the Stockroom turn. To capture the same views, run `godot --path . --script res://tests/breakout_rehearsal_smoke.gd -- <existing-output-folder>` with a display.
- **Next:** Compare regrouping with friends on separate machines, especially when cooks start from different rooms.

### 2026-12-04 — Stockroom floor arrows

- **Changed:** Bright floor chevrons lead across the dining room and turn through the Stockroom doorway when the rally opens. They appear during regular breakouts and solo exit drills.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_rehearsal_smoke.gd` with one offline cook. Walking from both side rooms, the test checked that the arrows ahead were in the first-person camera's view and clear of room collision, followed the marked turn, and confirmed the arrows went dark after escape.
- **Next:** Check rendered arrow and sign readability while moving, then compare regrouping with friends on separate machines.

### 2026-12-04 — Repeat the exit route

- **Changed:** After completing or timing out of a solo exit drill, choose **Repeat exit route** from the pause menu. The next attempt begins from the same position and look direction with a fresh countdown. **R** still returns to regular rehearsal prep so you can choose a different room.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_rehearsal_smoke.gd` with one offline cook. It walked from the Break Room and Cold Storage through dining to the Stockroom, repeated both routes from their original starting positions, and checked the repeat option after a timeout. The basement route also passed.
- **Next:** Check how readable the signs are while moving and compare regrouping in a separate-machine friend playtest.

### 2026-12-04 — Solo exit route drill

- **Changed:** During solo rehearsal gear-up, walk to any room and choose **Practice exit route** from the pause menu. The drill starts from that spot and opens the regular signed Stockroom rally after the countdown, with no mutant wave. **R** returns to regular rehearsal prep after the attempt.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_rehearsal_smoke.gd` with one offline cook. The test opened the drill from the basement, walked up the ramp into the Stockroom rally zone using the normal movement input, checked the route-only result, and reset prep.
- **Next:** Rehearse the other rooms and check sign readability during a separate-machine friend playtest.

### 2026-12-04 — Solo breakout rehearsal

- **Changed:** Choose **Breakout · solo rehearsal** at the title to skip to gear-up with a weapon budget and a Brine King on the Pass Tray. Start at the Order Window to practice the regular countdown, combat, and Stockroom rally. Retry at the window after a timeout or press **R** to reset the rehearsal budget and loadout.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_rehearsal_smoke.gd`. It opened rehearsal through the title button with one offline cook, equipped a weapon through the rack, checked the regular countdown and clock, retried after a timeout, reset prep, and returned to a clean title.
- **Next:** Rehearse spotting the exit signs from other rooms, then compare the route and combat cues in a friend playtest on separate machines.

### 2026-12-04 — Stockroom exit signs

- **Changed:** When the final mutant falls, the Stockroom doorway gets a bright exit sign visible from the dining room. Signs in the Break Room and Cold Storage point cooks through dining, and a basement sign directs them up the ramp.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_smoke.gd` with two simulated cooks in one offline process. The check showed the signs during the rally, hid them during combat and after escape, and checked clear lines of sight from all three room interiors. Visual readability still needs a playtest.
- **Next:** Play on separate machines and compare the recap with how quickly scattered cooks spot the exit signs and regroup.

### 2026-12-04 — Breakout recap

- **Changed:** At the end of a breakout, the crew sees how many mutants it defeated and how many knockouts it took. An escape shows the time left, and a timeout tells the crew whether it ran out of time fighting or while rallying at the Stockroom.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_smoke.gd`. Two simulated cooks in one offline process checked escape, timeout after a knockout, and a clean count on retry. An eight-cook fixture checked the rally timeout recap. Each result went through the serialized snapshot receiver.
- **Next:** Play the shift and breakout on separate machines. Use successive recaps to see whether crews get stuck in combat or at the exit, then compare that with what each cook saw.

### 2026-12-04 — Stockroom rally roster

- **Changed:** Once the Stockroom exit opens, each cook sees whether they are inside the rally zone. The HUD names the cooks still outside, and stepping out puts a cook back on the list.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_smoke.gd` with two simulated cooks completing the breakout in one offline process. Serialized snapshots carried the host's rally membership. A separate eight-cook rally fixture checked that the roster listed all seven missing cooks across three lines.
- **Next:** Play the shift and breakout on separate machines. Check whether the rally roster helps the crew regroup and use retries to compare countdown, bite warnings, and hit feedback.

### 2026-12-04 — Retry the breakout

- **Changed:** After a breakout timeout, the host can press **E** at the Order Window to retry. The countdown and wave start fresh, and the crew gets back the health and Pass Tray contents it brought into the first attempt. Cooks keep their positions and weapons. **R** still opens a fresh shift.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_smoke.gd` with two simulated cooks in one offline process. The check spent the Brine King, cleared one mutant, timed out, and tested host-only retry at the window. Replayed snapshots showed restored health and meal, the same weapon and till, and a fresh wave and clock.
- **Next:** Play the two-part run on separate machines. Use retries to compare countdown, bite warning, and hit feedback timing across attempts.

### 2026-12-04 — Breakout countdown

- **Changed:** When the host starts the breakout at the Order Window, every cook sees a three-second countdown and draws their equipped weapon. The crew can move into position before the first mutant spawns and the full 60-second fight clock starts.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_smoke.gd` with two simulated cooks in one offline process. Serialized snapshots carried the countdown and equipped weapons to the receiver. Combat stayed inactive during the countdown, repeated start inputs left it running, and the transition began with the full fight clock. The hit marker, Brine King, Mutation Lab, slide, and crew movement checks also passed.
- **Next:** Play the two-part run on separate machines. Check whether the countdown gives everyone time to react, then assess bite warnings and hit feedback under lag.

### 2026-12-04 — Gear up after closing

- **Changed:** After winning the shift, cooks can spend the remaining till at the Break Room Weapon Rack. The prep HUD shows the shared balance and the selected weapon's price. The rack closes when the host starts the breakout, and each cook carries their equipped weapon into the fight.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_smoke.gd` with two simulated cooks in one offline process. It checked the cooking reserve, rack prompts, duplicate requests, two cooks competing for the last purchase, and the resulting loadout through escape. The check replayed serialized host snapshots locally. Live multiplayer playtesting is still pending.
- **Next:** Play the shift and breakout on separate machines. Check bite and hit feedback timing and see which weapons crews choose before tuning the encounter.

### 2026-12-04 — Confirmed weapon hits

- **Changed:** An amber × briefly replaces the attacking cook's reticle when the host confirms a hit on a mutant or pest. It also flashes in front-facing view. Misses, cooldown rejections, and teammates' hits leave the reticle alone.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/hit_marker_smoke.gd` with two simulated cooks in one offline process. Serialized snapshots went through the room receiver. The check covered attacker-only feedback, duplicate snapshots, cooldown, the finishing blow, both camera views, and the pause menu.
- **Next:** Play the shift and breakout on separate machines. Check bite warning and hit confirmation timing before tuning the encounter.

### 2026-12-04 — Shared breakout bite cue

- **Changed:** An exclamation mark appears above a mutant during its bite windup so teammates can see the opening. The targeted cook still gets the dodge prompt. The client ages both cues from the remaining windup in the last snapshot.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_smoke.gd` with two simulated cooks in one offline process. The check skipped the first windup snapshots, showed the cue from a later snapshot, and let the client expire it without receiving the resolution while damage remained host-owned. The Brine King, Mutation Lab, slide, and crew movement checks also passed. Live timing and visual readability still need a friend playtest.
- **Next:** Play the shift and breakout with friends on separate machines. Check how early each cook sees the cue before tuning the wave, clock, or heal.

### 2026-12-04 — Dodgeable breakout bites

- **Changed:** Breakout mutants stop and open their jaws for 0.6 seconds before snapping. The targeted cook gets a warning and can move or slide away. The bite stays aimed at that cook, and teammates can cancel it by finishing the mutant during the windup.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_smoke.gd` with two simulated cooks in one offline process. The check replayed serialized snapshots for the warning and jaw pose, walked a targeted cook out of reach, and checked that the bite missed even with another cook nearby. It also covered bites that landed, interruption on defeat, and the full breakout through escape and timeout. Live multiplayer timing remains unverified.
- **Next:** Play the two-part run with friends. Check whether the warning is readable under lag before tuning the wave, clock, and heal.

### 2026-12-04 — Stockroom breakout

- **Changed:** After a won shift, the host can press **E** at the Order Window to begin a 60-second breakout. The crew keeps its equipped weapons and fights three consecutive mutants, then rallies inside the marked Stockroom exit. Knockouts respawn the cook and cost the crew eight seconds.
- **Payoff:** Save a Brine King on the Pass Tray before starting. Once anyone is hurt, any cook can press **E** at the tray to share it and restore up to two health to each teammate, including themselves.
- **Verified:** Godot 4.5.1 passed `--headless --path . --script res://tests/breakout_smoke.gd` with two simulated cooks in one offline process and serialized snapshots through the client receiver. The check covered start authorization, weapons, competing requests to share the meal, combat, walking through the Stockroom doorway to rally, timeout, and restart. The Brine King, Mutation Lab, slide, and crew movement checks also passed. Live ENet, LAN, and internet play remain unverified for the breakout.
- **Next:** Play the two-part run with friends and tune the clock, wave pacing, and heal payoff.

### 2026-12-04 — Pickleback and the Brine King

- **Changed:** Add Dill Pickles and Shredded Lettuce to a Classic Burger to summon Pickleback. The topping prompt warns the cook before the last ingredient goes on. Defeat Pickleback and pick up its Brine Heart for the crew pantry. Add the heart and Dill Pickles to another Classic to craft the legendary Brine King. It can go through the pass tray or earn a $10 recipe bonus at the window on top of the usual topping and special payouts.
- **Verified:** Godot 4.5.1 passed headless startup and `--headless --path . --script res://tests/brine_king_smoke.gd`, plus the lab, slide, and crew movement smoke tests. Two simulated cooks in one offline process competed for the heart, handed off the burger, served it once, and finished the shift with ordinary Classics. Serialized host snapshots went through the client receiver. Live ENet, LAN, and internet play remain unverified for this slice.
- **Next:** Carry equipped weapons and a crafted Brine King into a short co-op breakout with an escape condition.

### 2026-12-02 — Crouch slide

- **Changed:** Tap **Ctrl** while moving on the floor to slide for up to 0.42 seconds, followed by 0.65 seconds of recovery. The host shortens the collision capsule for the slide, cuts the burst at a wall, and keeps the cook crouched until there is room to stand. Teammates see the lowered pose in position snapshots.
- **Verified:** Godot 4.5.1 passed `--headless --script res://tests/slide_smoke.gd`, `--headless --script res://tests/crew_movement_smoke.gd`, and `--headless --script res://tests/lab_smoke.gd`. The slide test used two players in one offline process and replayed authoritative positions and postures through the client receiver. Two-process ENet, LAN, and internet play remain unverified for the slide.
- **Next:** Prototype one intentional mutation with a distinctive drop and one legendary burger that uses it.

### 2026-12-02 — Crew walk and corner lean

- **Changed:** Cooks swing their arms and high-step as they move. Teammates show their wardrobe names and three health pips overhead. Hold **Z / X** to lean left or right in first person. A swept camera shape limits the lean at walls, and movement stays host-authoritative.
- **Verified:** Godot 4.5.1 passed `--headless --script res://tests/crew_movement_smoke.gd` and `--headless --script res://tests/lab_smoke.gd`. The crew check used two players in one offline process and replayed the host's shift snapshot through the client receiver. It checked the thin-wall sweep, lean around the corner, stride, wardrobe name, and health after damage and respawn. A Windows Compatibility render confirmed the name and health pips were legible at about three meters.
- **Status:** Collision-constrained camera lean is playable. A crouch slide and live transport verification remain open.
- **Next:** Prototype one intentional mutation with a unique drop and one legendary burger that uses it.

### 2026-12-02 — Scavenging and weapon rack

- **Changed:** Added a basement, three textured pests with weighted drops, six ingredient rarities, a shared pantry, and a five-weapon rack. Common staples remain purchasable.
- **Verified:** Two local processes bought a bat, walked down and up the basement ramp, fought a chicken, collected its egg, and served an egg-topped burger. The regular two-player shift passed. Reviewed Windows renders of the pests and rack.
- **Next:** Tune encounter cadence through a friend playtest. Make loot cues clearer, vary customer orders, and add focused sound feedback to the kitchen.

### 2026-11-30 — Expanded shack and crew handoffs

- **Changed:** Added a front-facing camera (`C` or the pause button), grounded jumping (`Space`), three inventory slots (`Tab`), and a one-item pass tray. Added the Break Room, Cold Storage, and Stockroom. The wardrobe now shows Skin Tone 1–8. Added Stack Attack, Sear-Scream, Pickleback, and Cheddar Wrecker to the lab and future mutation rolls within a shift.
- **Verified:** Two local processes saw the remote jump. In the full shift, the host stowed and passed a topped burger, and the guest collected it and earned the special payout. The Windows lab run checked the camera, all three doorways, a mutant chase into Stockroom, and eight working variants. Rechecked eight-player lobby capacity on loopback.
- **Next:** Playtest whether the extra carrying capacity and pass tray speed up real co-op shifts, then tune mutation frequency and how often players use the new rooms.

### 2026-11-30 — First ingredient catalog and topped orders

- **Changed:** Added named, textured food props for Ground Beef, Omar's Mystery Meat, buns, Moldy Cheese, Arch's Vodka, Dill Pickles, and Shredded Lettuce. The vodka comes in a clear bottle with blue lettering. Players can stack toppings on a burger and fill a rotating special for an extra $5. Moldy Cheese and vodka can turn a burger into a mutant.
- **Verified:** Two local processes ran a full shift and checked topping replication, duplicate prevention, the special payout, and the next special. The Windows lab run verified vodka as a topping, Slopwich from Moldy Cheese, and rendered the new props and placards.
- **Next:** Play a shift with friends and tune the risk and profit of each ingredient. Use the catalog when expanding orders and ingredient availability.

### 2026-11-30 — Independent wardrobe palettes

- **Changed:** Added arrow controls for eight shirts, six pants styles including Will, and eight skin tones. Any combination can be saved in each named slot. Added blue-and-gold Aviators, Booger, and a yellow-and-blue Propeller Cap with spinning white blades. Redrew the Will stain with wet-looking edges.
- **Verified:** `crew_smoke.gd` tested arrows, old preset migration, catalog validation, and different outfits across two loopback processes. Rendered and reviewed all three new accessories and the updated stain on Windows.
- **Next:** Use the catalog IDs when implementing cosmetic rewards or passes. Keep progression out of character roles and stats.

### 2026-11-30 — Will pants

- **Changed:** Added the Will pants option to the wardrobe, with dark navy fabric, pressed seams, and an oversized yellow stain. It can be saved in any of the three slots. Choosing a custom color switches back to plain pants.
- **Verified:** The Windows wardrobe preview rendered the stain. Two local processes passed the crew test, including save/reload and showing the correct pants style to the other player.

### 2026-11-30 — Crew wardrobe and named presets

- **Changed:** Host and Join open a character creator with a live 3D preview, shirt/pants/skin colors, six accessory options, and three named local presets. The selected name appears in the lobby and over the character in the kitchen.
- **Verified:** `crew_smoke.gd` saved and reloaded all three slots, exercised host/join confirmation, and checked both avatars and names across two separate local processes. Run with `-- host <temporary.cfg>` and `-- join <different-temporary.cfg>`. Checked the wardrobe in the Windows renderer. The movement, full-shift, and lab smoke tests also passed.
- **Next:** Have two players on separate machines try the wardrobe and a full night shift together.

### 2026-11-30 — Invincible lab playtest

- **Changed:** Mutation Lab now displays unlimited health. Mutants still chase, animate, and register bites, but the player keeps their health, held food, and position. Regular shifts still apply damage and respawn penalties.
- **Verified:** `lab_smoke.gd` checked all four attacks, constant health, retained food, and no respawn. The playable Windows launch was started separately from the timed checks, directly into the lab.
- **Next:** Use the lab to compare the four variants and tune their chase and bite pacing.

### 2026-11-30 — Night shift and Mutation Lab

- **Changed:** Dressed Omar's Burger Shack for midnight with maroon-and-black tile, sky views through cracked windows, webs, stains, and a flashlight. Added four animated mutants and an offline lab that reuses the real stations and combat with free supplies and no timer.
- **Verified:** The lab smoke test spawned all four specimens, observed each chase and bite, cleared them, used a station, and returned to a clean title screen. Reviewed in-engine Windows captures of the shack and every specimen. Two local Godot processes passed the existing movement and full-shift checks.
- **Status:** The regular shift still has one active mutant at a time. Its first mutation releases McSkitter, and later mutations cycle the variants. Lab number keys only work in the offline practice scene.
- **Next:** Try the new lighting and each variant with friends. Tune station readability and the chase behavior before adding more rooms or monsters.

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
