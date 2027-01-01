# Escape Duo compared with co10 Escape

What this fork changes in [co10 Escape](https://github.com/CaptainPStar/co10_Escape), and what it leaves alone. `DUO.md` is the short version for players.

Compared with co10's `master` at commit `f006a4c` (21 December 2026). "co10" below means that version. Numbers for Escape Duo come from `Code/duo_config.sqf`.

## At a glance

| | co10 Escape | Escape Duo |
|---|---|---|
| Maps and mods | More than 20 maps, many mod sets | Altis, with RHS and ACE or without mods |
| Players | Up to 10 | Up to 10, tuned for 2 |
| What the enemy reacts to | Radio reports of players it has seen | Sightings, gunshots, explosions and bodies |
| Hunting squads | Sent one by one to the same kind of search | Each has a role: follow, cut off or sweep |
| Helicopters, drones, trucks | On random timers | When somebody reports you, heavier as the alert rises |
| In a fight | Arma's standard behaviour | Squads pin, flank, fall back and regroup |
| Aim and awareness | One number for both | Set separately |
| War-torn mode | The armies shoot each other but hunt you together | Two separate armies and a three-way war |
| View when you are down | Free camera by default | First person by default |
| Online statistics | Sent to co10's website by default | Removed |

## What stays the same

The mission itself: break out of the prison, find a map, hack a communications centre, reach the extraction point and call for pickup with smoke. Ammo depots, motor pools, mortar sites, crash sites, roadblocks, intel, traps, civilians, weather and local statistics are all still there.

## How the enemy finds you

| | co10 Escape | Escape Duo |
|---|---|---|
| Radio report | 10 seconds. Kill the soldier on the radio to stop it | 12 seconds, with the same counter |
| Without a radio report | The sighting stays with that squad | Squads within 300 m hear the shouting and join in, but don't pass it on |
| Gunshots | Nearby soldiers may notice, but headquarters never hears of it | Heard as far as the weapon is loud, then reported with an error that grows with distance |
| Suppressors | No special handling | About a tenth of the noise: roughly 65 m instead of 650 m for a 5.56 rifle |
| Bodies | Never reported | Found and reported |
| Where it searches | A fixed circle of 400 m around the latest report | A guess based on your last heading. It widens over time, up to 450 m |
| Memory | 10 minutes | 7 minutes |
| Level of alarm | None | An alert that rises with each report and fades when nobody finds you. It decides how many squads hunt and what support comes |

No squad or aircraft is given your real position. In co10, the leaflet drone and the civilian car full of enemies were.

## Squads

**Hunting.** co10 sends the nearest roaming squad within 1,300 m to a reported position, then another about every 30 seconds while more squads patrol than search. In Escape Duo a commander hands out roles: one squad follows your trail, one waits in ambush ahead of you, one sweeps the other side. They search likely hiding places. A team that splits up is hunted in several places.

**Fighting.** co10 leaves this to Arma. In Escape Duo part of a squad pins you while the rest goes round the side that hides them best. Small squads team up, and a beaten squad throws smoke, falls back and joins another.

**Skill.** co10's "Enemy Skill" sets one number (0.1 to 0.5) for aiming, spotting and commanding. Escape Duo keeps aim low (0.06 to 0.28) while tactics stay good at every level. On "Easy", the default, aim is 0.10 instead of 0.20.

## Helicopters, drones and trucks

| Support | co10 Escape | Escape Duo |
|---|---|---|
| Airdrop | First after 5 to 65 minutes for each army, then again within 45 | High alert |
| Drone | First after 5 to 35 minutes | Medium alert |
| Truck of soldiers | First after 10 to 40 minutes, then again after up to 45 | Medium alert |
| Armoured vehicle | First after 20 to 80 minutes | High alert |
| Search helicopter | Flies whenever there is a report to search, with breaks to refuel | High alert |
| Attack helicopter | First after 45 to 75 minutes, whatever the team size | Highest alert only, never in the first 30 minutes. The host can limit or switch it off |
| Leaflet drone | Follows a random player | Removed |
| Civilian car with enemies inside | Drives around near you | Drives ordinary roads, or towards your last reported position |
| Routine flyover | None | Now and then, without any alert |

In co10, most of these wait for a report once their time has come, and the airdrops don't even do that. In Escape Duo:

- Only one comes at a time for two players, up to three for ten.
- They search where the enemy thinks you are, follow new reports and leave when the trail is cold.
- Destroying one keeps that kind away for 30 minutes.
- Aircrews really look for you. Lying down, keeping still, trees and darkness all help you hide.

Mortar and jet strikes work as in co10: they follow once the enemy has kept track of you for a while.

## War-torn mode

Both versions have it in the lobby, off by default. In co10 the setting only makes the two armies hostile to each other. They still share one search leader, so a sighting by one sends squads from both.

In Escape Duo:

- Each army has its own headquarters, alert, mortars and reinforcements, and learns nothing from the other.
- The armies attack each other near you, hold different villages and fight over some of them.
- A squad that sees both you and its rivals turns on whoever is closer.
- Shots and bodies in or near a battle don't give you away.
- Guns and mortars are crewed by the army that holds the place.

In our test runs, 12 to 16 soldiers died in the war in 12 minutes without mods, against 5 in 10 minutes before we reworked the mode. With RHS and ACE it was 2 to 6 in 12 minutes, against 1 in 8.

## Going down and reviving

The idea is co10's: you go down instead of dying, a teammate revives you, and the mission ends when everybody is down.

- **With ACE it works the same way.** co10 relies on settings that current ACE versions no longer have, and threw a script error when a player went down. Here you never die of wounds or wake up by yourself. Reviving takes 6 seconds.
- **Treatment is open to everybody**, because a small team has no spare medic.
- **Nobody reports a downed player,** so no squads or helicopters come for somebody waiting for help.
- **The view is a lobby setting** with three choices: first person only (default), first and third person, or co10's free camera. co10 has no first-person-only choice.

## Number of players

Both versions match squad size to the team by default. co10 keeps everything else fixed. Escape Duo scales it, also when somebody joins or leaves:

| | co10 | 2 players | 10 players |
|---|---|---|---|
| Roaming squads | 15 | 6 | 12 |
| Military vehicles on the roads | 3 | 2 | 4 |
| Patrol boats off the coast | One per area, but none on Altis | 1 | 2 |
| Squads hunting at once | No fixed limit | 3 | 7 |
| Places the enemy keeps track of | No limit | 3 | 5 |
| Support at once | No limit | 1 | 3 |
| Break after a fight without new roaming squads | None | 4 minutes | 1 minute |
| Before armour roams, unless somebody carries a launcher | No wait | 20 minutes | 10 minutes |

Villages hold at most two squads, where co10 adds more the larger the village is.

## RHS

- Items that no longer exist in current RHS were replaced.
- RHS rifles have much lower noise values than the base game's, which left the enemy nearly deaf. Loudness now also depends on the power of the bullet.

## Lobby settings

- **New:** "Attack helicopters" (never, teams of four or more, everyone but rare).
- **Changed:** "View when you are down", with three choices.
- **Removed:** "Send statistics at mission end".

## Bugs of co10 fixed here

- Enemies were four to five times as accurate on your second visit to a place, whatever the lobby setting.
- Prison guards and the gunners of fixed guns never followed the lobby setting at all.
- Squads on your trail were deleted about 900 m from their village.
- The main army never patrolled villages.
- A squad that had been sent into a building could freeze later, in the middle of a hunt.
- Civilians ignored shots or ran towards them, and could never report war criminals.
- Civilians killed by the enemy counted as your war crimes.
- Escaping with a war crime record could still show the normal win.
- One piece of intel could be spent twice on the same place.
- Roadblocks on dead-end roads were left half built, and the roadblock settings did nothing.
- Traps could hang the game far out at sea.
- Patrol boats never appeared on Altis, because the script skipped all 43 areas there. Now they do. They appear out of sight, with soldiers only at the wheel and the guns, and aim follows the lobby setting.
- Smoke or flares used by the enemy near the extraction point could call the pickup.
- Support vehicles, traffic and gun crews near a mortar or jet strike were ordered to patrol like a squad on foot.

## Performance and code

- **Less code:** the scripts in `Code/` went from about 25,700 lines to 15,300, including the new enemy AI. Functions that nothing called are gone, and extraction, supply crates, patrols and radio reports exist once instead of in several copies.
- **Fewer things running:** one loop replaces 642 map triggers, and squads in buildings no longer leave scripts behind.
- **Faster start:** without mods, ammo depots are ready in about 1.5 seconds instead of 5.
- **Frame rate:** not compared, so we make no claim about it.
- **Building:** `build.py` runs on Mac, Windows and Linux. co10's `compile.py` is made for Windows.
- **Testing:** `Tests/run.sh` has 18 test scenarios that run in the real game, all but one of them automatic. co10 has no automatic tests.

## Limits of this fork

- Only the two Altis missions are built and tested. Files for other maps and mods are still in the repository, but haven't been played with the new code.
- As of 1 January 2027, a hosted game has been tested with one real player and the normal mode. The war-torn mode has only been tested automatically, and a game with two real players hasn't been tested.
- Later changes in co10 take more work to merge, because many shared files were rewritten.
