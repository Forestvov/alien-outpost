# Crash site defense

## The decision loop

An emergency gun buys time to inspect six sockets around a wreck. The first manual structure costs nothing. Early choices determine which approach gets covered and which threats reach the hull. Salvage buys immediate firepower. Defeat converts the run into access points for the next expedition.

The intended tone is absurd frontier science fiction. The top-hatted Crater Director is collecting a parking fee from a wreck. The insurance terminal blames local wildlife. All geometry, characters and interfaces are original procedural work in this repository.

## Encounter tuning

The main gun starts at 1 damage, 310 range and a 0.55 s firing interval. Damage is sampled on impact. The starting hull has 100 HP. All distances are in simulation pixels. A wave needs eight kills times its number. Survivors stay in play. New waves reduce the spawn interval, down to 0.28 s. The HP curve gets steeper after wave four.

| Threat | Entry | Behavior | Counterplay |
| --- | --- | --- | --- |
| Crawler | Wave 1 | Approaches the hull directly | Cover lanes with fast direct fire |
| Runner | Wave 2 | Sprints for the final 0.6 s of a 3.2 s cycle | Slow the approach before a rush |
| Shell | Wave 3 | Absorbs the first two points of damage | Use heavy hits and exploit clustering |
| Crater Director | Every fifth wave | Armored boss with a rush and heavy contact damage | Keep firing through the escort. The next wave waits for the boss to die |

| Defense | Salvage | Base range | Interval | Impact |
| --- | ---: | ---: | ---: | --- |
| Machine gun | 25 | 205 | 0.44 s | 1 damage to one target |
| Mortar | 40 | 260 | 1.90 s | 3 damage in an 85 px radius |
| Cryo turret | 30 | 215 | 1.10 s | 1 damage and 60% slow for 2.4 s in a 60 px radius |

Each tower has three levels. A level adds one damage and 20% of the original fire rate. The first upgrade costs the normal purchase price, the second costs 15 more. Ship upgrades remain independent. Normal kills pay 5 salvage. The director pays 30.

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

Example builds to playtest:

- **Cold front** combines cryo coverage, toxin and the freezing pulse. Test whether slowing a lane gives the ship time to intercept runners.
- **Salvage crew** combines cheaper purchases with automated upgrades and mortars. Test how early it fills all six sockets.
- **Last hull** combines retaliation, repairs and a backup hull with close-range guns. Test whether taking hits intentionally is viable.

Defeat pays 1 point plus one per two waves reached and one per 20 kills, plus any boss research bonus. Salvage recovery requires the economy capstone during the lost run. The profile stores unlocks, selections, access points and one-use salvage. A live run is never serialized. Closing mid-run forfeits its pending rewards.

## Prototype limits

Only one field and one boss archetype are implemented. The current meta progression is finite. Tune choices with external players before expanding the graph. The 3D models are procedural prototypes. Animation, lighting, sound, translations and longer survival balance still need production passes.
