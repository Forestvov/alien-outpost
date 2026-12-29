# Crash site defense • classic mode

The [0.7.9 expedition guide](EXPEDITION.md) covers the default game. The following tuning applies to the classic scene.

## The decision loop

An emergency gun buys time to inspect two rings of six sockets around a wreck. The first manual structure costs nothing. The outer ring intercepts packs near the spawn lanes. Inner towers can cover multiple approaches. Spend salvage on additional towers, tower levels or ship damage and range. Use temporary modules to specialize. Increase enemy rewards and risk in the laboratory when defenses can handle more pressure. Defeat converts the run into access points for the next expedition.

The intended tone is absurd frontier science fiction. A parcel carrier has crashed beside a no-parking sign. The top-hatted Crater Director wants the fine paid even if the wildlife eats every parcel. The [art notes](ART.md) cover the illustrated floor, original procedural models and palette.

## Encounter tuning

The main gun starts at 1 damage, 310 range and a 0.55 s firing interval. Damage is sampled on impact. The starting hull has 100 HP. All distances are in simulation pixels. A wave needs eight kills times its number. Survivors stay in play. New waves reduce the spawn interval, down to 0.28 s. The HP curve gets steeper after wave four.

| Threat | Entry | Behavior | Counterplay |
| --- | --- | --- | --- |
| Crawler | Wave 1 | Approaches the hull directly | Cover lanes with fast direct fire |
| Runner | Wave 2 | Sprints for the final 0.6 s of a 3.2 s cycle | Slow the approach before a rush |
| Shell | Wave 3 | Absorbs the first two points of damage | Use heavy hits and exploit clustering |
| Crater Director | Waves 5, 20, 35, … | Armored boss with a rush and heavy contact damage | Keep firing through the escort. The next wave waits for the boss to die |

### Customs patrol

The Director charges a nine-point fine. At wave 10 the Sorter releases four small runners. At wave 15 the Inspector disables up to three nearby turrets for three seconds or deals six damage when no turret is present. The rotation repeats. A 2.4 s cast is interrupted by 12% of maximum HP in damage, rounded up with a minimum of four. Armor loss counts. Interruption stuns for 0.8 s. The next cast starts after five seconds of recovery. The wave cannot end before its boss appears.

Every fifth wave starting at wave three opens with a Shell captain. It heals its group every three seconds and pays 15 extra salvage. From wave four every ninth regular arrival alternates between sprint and armor. These elites pay six extra salvage. The laboratory roster and IDs stay unchanged.

### Transmissions

Each even wave draws one optional signal from a shuffled bag of seven. Consecutive bags cannot repeat the last signal immediately. Reading pauses combat. Closing with E or Esc retains the offer until the wave ends. Declining gives 5 salvage once. Unanswered offers expire without payment.

| Signal | Benefit | Cost |
| --- | --- | --- |
| Redshift | 40% faster fire | 25% faster enemies |
| Heavy air | 40% slower enemies | 20% slower fire |
| Storm | 9 damage to all enemies every 6 seconds | 3 hull damage per discharge |
| Living ore | New spawns pay 4 more salvage | New spawns gain 3 armor |
| Strip for parts | 65 salvage | Pay 16 hull, must survive |
| Unmarked parcel | One additional regular module draft if available | 45 salvage |
| Stowaways | Repair up to 35 hull | Immediately spawn ten crawlers |

The first four affect the rest of the wave. Ore applied on spawn stays on surviving enemies. The final three are one-time transactions. Storm damage follows ordinary barrier and revival rules. Hull payments bypass those protections.

### Laboratory

Each adult kill, including the boss, yields one permanent sample. Samples are thresholds and are never spent. Unlocking a species gives the player the option to add or remove it. Every third scheduled spawn brings an extra enemy from the enabled species in rotation. The three core species remain on their normal schedule.

| Optional species | Lifetime samples | Behavior | Counterplay |
| --- | ---: | --- | --- |
| Stitcher | 4 | Restores 2 HP within 150 px every 3 s | Burst down injured groups |
| Nesting doll | 12 | Splits into two fast 1 HP hatchlings worth 2 salvage each and no samples | Catch the second rush with a flame cone |
| Spitter | 24 | Stops 150 px out and shoots every 1.6 s | Extend coverage beyond the hull |
| Skipper | 45 | Jumps up to 54 px every 3 s | Slow it before the jump |

Each optional adult pays 3 additional salvage. Each non-boss species gains access to three reversible mutation ranks at 6, 18 and 36 samples above its discovery threshold. Core species start at threshold zero. Each rank adds 20% of original size, 50% of wave-adjusted HP and 3 salvage. Round HP up once. Changes only affect new spawns.

After the first spawn at 1 s the base interval is `max(0.28, 1.28 × 0.82^(wave − 1))` seconds. Density adds a core enemy every third or second scheduled spawn. The lure attracts six additional enemies from one flank every 18 s on demand. It draws from enabled optional species and defaults to crawlers. These extras can advance the wave quota sooner.

### Arsenal

| Defense | Salvage | Base range | Interval | Impact |
| --- | ---: | ---: | ---: | --- |
| Machine gun | 25 | 205 | 0.44 s | 1 damage to one target |
| Mortar | 40 | 260 | 1.90 s | 3 damage in an 85 px radius |
| Cryo turret | 30 | 215 | 1.10 s | 1 damage and 60% slow for 2.4 s in a 60 px radius |
| Arc coil | 42 | 190 | 1.05 s | 2 damage to up to three targets in a chain |
| Railgun | 55 | 310 | 1.70 s | 4 damage along a 36 px wide line |
| Flamethrower | 35 | 153 | 0.64 s | 1 damage in a cone and burning for 2.1 s |
| Disc launcher | 38 | 198 | 0.92 s | 2 damage to up to two targets and knockback against non-bosses |
| Harpoon | 60 | 390 | 2.25 s | 7 damage to the target with the highest combined HP and armor |

Each tower has three levels. A level adds one damage and 20% of the original fire rate. The first upgrade costs the normal purchase price, the second costs 15 more. Ship upgrades remain independent. Normal kills pay 5 salvage. The director pays 30.

From level two, a tower can switch freely between standard fire, rapid fire (+35% rate, −35 range) and long range (+75 range, −18% rate). Feedback displays armor absorbed in cyan, HP lost in white and lethal HP loss in gold. Excess damage is discarded. The overlay retains up to 96 hits and 64 beam traces.

### Tower evolutions

Manual promotion to level three opens a choice and pauses the simulation. Esc leaves a functional level-three tower. Drone promotions leave the choice pending without pausing. Each pad can take one free form until restart. Players can build two towers of the same type and choose a different form for each. Calibration remains independent.

| Defense | A | B |
| --- | --- | --- |
| Machine gun | Minigun gains 25% fire rate per volley up to double. Missing a target on a firing attempt resets spin | Explosive rounds add 2 splash damage within 65 px |
| Mortar | Cluster bombs add three 53 px explosions for 3 damage each at 0.20, 0.29 and 0.38 s | Black hole draws targets within 130 px toward the impact at 105 px/s for 1.4 s |
| Cryo turret | Ice shards hit up to three other enemies within 145 px for 3 damage and 2.4 s of slow | Absolute zero stops movement, attacks and abilities in the blast area for 1 s, reduced to 0.3 s on bosses |
| Arc coil | Chain lightning reaches six distinct enemies with 205 px jumps | Electric field adds three pulses of 1 damage within 94 px over 1.5 s |
| Railgun | Laser holds a fixed line for 0.8 s with three extra pulses of 2 damage | Triple shot fires three piercing rays in a fan. Each target takes one direct hit per fan |
| Flamethrower | Napalm adds a 74 px pool for 2.4 s. It refreshes burn on enemies inside | Plasma cannon replaces the cone with a projectile, +80 range, 6 direct and 3 splash damage within 65 px |
| Disc launcher | Seeker disc flies between up to five distinct targets with 210 px jumps | Circular saw adds three 2-damage pulses within 64 px at the first contact |
| Harpoon | Winch draws the target up to 105 px toward the tower and slows it for 2 s | Explosive harpoon deals 6 splash damage within 105 px |

Bosses resist displacement. Pulls cannot cross the hull. Direct hits retain the normal critical cadence. Blast and field damage is secondary. A shot already in flight retains its original form. The original gun level still determines its damage at impact. Field timers use the arena clock and clear on restart.

### Weapon synergies

Two combinations work with starter weapons. The other three require at least one evolution. Press C to pause, see the [guide](synergies.png) and compare the current run's reactions. Each row selects a pair by the sum of its effective ranges minus the distance between its centers. Calibration and modules count. Coverage suggests a shared firing lane. Actual contacts determine whether a reaction triggers.

| Reaction | Trigger | Extra damage |
| --- | --- | --- |
| Thermal Shock | Apply heat or cold while both burning and chilled, in either order | 4 to each enemy within 86 px |
| Conduction | Hit a chilled enemy with a coil, chain lightning or electric field | 3 to the target and each of up to three nearest neighbors within 150 px |
| Collapse | A different mortar lands a shell inside an existing black hole | Consume the well and deal 7 within 130 px of its center |
| Shatter | A rail shot, triple shot or laser pulse hits an enemy frozen by Absolute Zero | 6 to the target and 5 to each of up to four nearest neighbors within 155 px |
| Napalm Detonation | A coil discharge or electric field hits an enemy standing in napalm | Consume the pool and deal 6 within 110 px of its center |

Cryo hits, splash, shards and the ship's ice pulse apply chill. Spore and winch slows cannot substitute for cold. Flame cones and napalm apply heat. Plasma and periodic burn damage cannot trigger Thermal Shock by themselves. Reactions preserve burning, chill and remaining freeze time.

A reaction blocks the same type within 100 px for 0.8 s of simulation time. Other types and distant groups remain independent. Successful field triggers immediately retire one zone. Reactions resolve after the volley, even when the triggering shot kills its target. A trigger can score zero if no targets survive. Reaction damage cannot crit, apply elements or start a critical chain. Normal kill rewards apply once.

The [combat overlay](synergy_battle.png) shows up to eight reaction labels. Orange and cyan dots indicate burning and chill. With more than 32 hit markers active, each 90 × 75 px area shows the four newest ordinary numbers plus critical and lethal markers. The guide counts all triggers and sums armor and HP actually removed by reactions. Restart clears these counters.

### Critical volleys and chains

The ship and each tower count volleys independently. Every sixth volley doubles direct damage after skill bonuses and before armor. A split volley shares its multiplier and muzzle flash. A projectile keeps the critical flag from launch and samples damage at impact. A canceled shot still consumes its volley. Secondary splash, burning, pulse and reflected damage cannot crit. The ship meter turns pink after its fifth volley and clears on the sixth.

Critical kills schedule a blast at the death location after 0.10 s. It deals 2 damage within 78 px. Each enemy killed by the blast can start the next generation, up to three generations per chain. Blasts resolve before movement. They can overlap. New blasts wait until a later tick. All kills go through normal rewards once.

Pink critical text overrides the usual HP color. Armor remains cyan. Salvage fragments reach the ship in 0.70 s. Players can spend the reward immediately. Visual budgets cap muzzle reports, acid splashes and salvage at 48 each, and explosions at 24. Older effects lose detail during mass kills. Reducing the visual load never drops damage or rewards.

### Audio and motion

The 14 mono WAVs in `audio/sfx/` are original edits of a Sound-generated effects reel. The edits use isolated transients, pitch changes, layering, gain adjustments and fades. The bank covers the onboard gun, eight defense types, ordinary hits, alien deaths, detonations, collection and critical hits. Each cue has one voice and a short retrigger delay. Pitch variation is independent of gameplay randomness. Headless checks load the same files without starting playback.

The 0.6.4 mix reuses this bank. Boss telegraphs and resolutions take priority over hull alarms and shield blocks, followed by critical hits. The selected voice gains 3 dB while the others drop by 9 dB for warnings or 4 dB for criticals. Windows last 340 or 170 ms respectively, with a 100 ms release. Salvage trades and hull purchases do not trigger damage alerts.

[Impact stars](effects.png) track the target body separately from floating damage numbers. Up to 16 can coexist. Fragments depend on the species. Blue segments around the ship indicate absorption, red segments indicate hull damage. The attack pose follows the contact timer with a 220 ms windup before repeat attacks, a forward lunge for melee and recoil for spitters. V also reduces these poses, card motion, shockwave motion and smoke detail.

The gun assembly recoils independently of the mount. Camera kick shifts the projected world and combat overlay together, leaving controls stationary. Sound and shake default to enabled. Both toggles survive a new run and reset when the application closes.

### Run modules

Earn a pick on the fourth kill and on each wave completion until all 30 modules are accounted for. Pending choices queue. Reopening the panel preserves the offer of up to three distinct unowned modules. The first pick favors universal modules. Each card rolls among remaining tiers with weights 55/28/13/4. The first card after a boss wave guarantees epic or better while available. Two rerolls per run preserve that guarantee and change at least one card. All picks expire at restart.

| Module IDs | Effect in listed order |
| --- | --- |
| `overdrive`, `lens`, `repeater` | +25% fire rate, +60 tower range, second target every third tower shot |
| `fuse`, `frostbite`, `capacitor` | +50% mortar and cryo radius, +2 direct damage to slowed enemies, two more arc targets and double rail width |
| `ricochet`, `smelter`, `shrapnel` | Two more disc hits and stronger knockback, triple burn damage, machine gun and harpoon splash |
| `salvager`, `repair`, `hunter` | +2 salvage per kill, restore 35 hull now and 5 per wave, double direct damage against bosses and mutants |

| `bounce`, `genes`, `orbit`, `doom` | Bank ship and machine-gun hits off the field edge into a different enemy, recruit every eighth ordinary adult for 12 s, strike a sampled cluster every 9 s, deal 35 to all enemies every 100th kill |
| `tax`, `grant_run`, `market`, `exchange` | Multiply every tenth target payout by five, receive 15 salvage now and per wave, spend 12 nonlethal hull on a ship upgrade from M, gain three rerolls |
| `budget`, `insurance`, `repairbot`, `magnet` | +1% firing speed per missing hull, survive a lethal hit with 25 hull after any research rescue, repair 6 per 15 kills, shorten lure cooldown to 10 s |
| `first`, `borer`, `ember`, `crit` | +2 direct damage to intact targets, +3 against armor, +2 against burning targets, crit every fourth volley |
| `winterfall`, `honey` | Chilling burst on frozen deaths, +2 s chill on primary cryo hits |

The defeat report measures active time, gross salvage earned and armor plus HP spent. Pads own direct hits, splash, fields, burns and bank shots. Synergies have separate rows. The residual includes ship fire, reflected damage, critical chains and support. Version 1 profiles store best wave, kills and damage in an optional records section.

## Persistent research

The 24-node starter tree has six branches. The foundation costs 1 point, each mode costs 2, and the capstone costs 4. Unlocking either mode makes the capstone available. Both modes can be learned, one can be equipped per branch. Switching an unlocked mode costs nothing. The run takes a snapshot of the active choices on launch.

| Branch | Foundation | Choose one mode | Capstone |
| --- | --- | --- | --- |
| Weapons | Extra target every fourth shot | Fragments or low-HP execution | Extra target every second shot |
| Hull | Wave repair | Absorb first hit or retaliate | Survive one lethal hit |
| Economy | Wave delivery | Cheaper construction or fifth-kill bounty | Carry 20% of salvage, capped at 40 |
| Abilities | Manual pulse | Freeze or full-map coverage | Kills shorten cooldown |
| Automation | Deploy every third wave | Mortar or cryo blueprint | Upgrade a low-level defense each wave |
| Alien technology | Heal every tenth kill | Hurt slowed enemies or spread slow on death | Boss kills heal and grant extra research |

## Builds to playtest

- **Cold front** combines cryo coverage, toxin and the freezing pulse. Test whether slowing a lane gives the ship time to intercept runners.
- **Salvage crew** combines cheaper purchases with automated upgrades and mortars. Test how early it fills all 12 sockets.
- **Big game** combines long-range harpoons, the hunter module and increased mutation ranks. Test when attracting additional packs becomes sustainable.
- **Last hull** combines retaliation, repairs and a backup hull with close-range guns. Test whether taking hits intentionally is viable.

Defeat pays 1 point plus one per two waves reached and one per 20 kills, plus any boss research bonus. Salvage recovery requires the economy capstone during the lost run. The profile stores unlocks, selections, samples, laboratory settings, access points and one-use salvage. A live run is never serialized. Closing mid-run keeps samples and forfeits pending defeat rewards.

## Prototype limits

One field and three boss archetypes are implemented. The current meta progression is finite. Tune choices with external players before expanding the graph. The 3D models are procedural prototypes. Animation, lighting, sound, translations and longer survival balance still need production passes.
