# Guide for AI agents

Escape Duo is a fork of [co10 Escape](https://github.com/CaptainPStar/co10_Escape), a co-op mission for Arma 3. Players break out of a prison on Altis, find a map, hack a communications centre and reach extraction. This fork adds a new enemy AI, scales from 2 to 10 players, and is built for the RHS and ACE mods. `DUO.md` describes what players notice, and `DIFFERENCES.md` compares the fork with co10. Update them when a change affects what they say. This file is about working on the code.

Work happens on the `duo` branch. `upstream` is co10 Escape.

## Rules of the design

Check every change against these:

1. **The enemy only knows what it has seen, heard or been told.** Never give a group, aircraft or vehicle a player's real position. Go through the contacts of its headquarters (`DUO_fnc_findHeadquarters`) and `DUO_fnc_estimatePlayerPosition`. Real positions are fine for spawning out of sight and for deleting things nobody can see.
2. **Every group has one boss.** The commander (`fn_updateCommander.sqf`) hands out roles. Don't start a second script that moves the same group. Set `DUO_exempt` on a group while something else controls it.
3. **Tuned for two players, scaled to ten.** A limit that should grow with the team belongs in `DUO_scaledSettings`, and its two-player value matters most.
4. **Clever, not deadly.** Tactics and aim are set separately. Don't make the enemy harder by improving its aim.
5. **Players who are down are left alone.** They are captive, cannot be hurt, and are not reported.
6. **A headquarters only knows what its own sides know.** Normally both enemy sides share one. In the war-torn mode (`DUO_isWarTorn`) each has its own, and the two are at war. Never loop over all enemy groups to share information: pass the sides of the headquarters to `DUO_fnc_enemyGroups`.

## Where things are

| Path | What it is |
|---|---|
| `Code/` | The mission itself, shared by every version |
| `Code/duo_config.sqf` | Every number that shapes the enemy |
| `Code/functions/Hunter/` | Headquarters, commander, squads, hearing, fighting, and the war between the enemy sides |
| `Code/functions/Support/` | Helicopters, drones, trucks, airdrops, routine traffic |
| `Code/functions/Down/` | Going down and being revived with ACE |
| `Code/functions/Server/` | Start-up (`fn_initServer.sqf` is the overview), places on the map, extraction |
| `Code/functions/Zones/`, `Spawning/` | Villages and camps that wake when players are near, and roaming groups |
| `Code/functions/AI/` | Orders and daily routines of squads and civilians |
| `Code/functions/SearchLeader/` | Sighting reports by radio, which feed the commander, and mortar and jet strikes |
| `Code/include/params.hpp` | Settings the host picks in the lobby |
| `Code/cba_settings.sqf` | Forced ACE settings |
| `Code/Revive/` | Git submodule with co10's revive. Don't edit it here |
| `Mods/RHS d/`, `Mods/Vanilla/` | Class names of units, weapons and vehicles for the two versions built here |
| `Configs/Duo.json` | The missions that `build.py` makes |
| `Tests/` | Automatic scenarios that run in the real game |

Functions starting with `DUO_fnc_` belong to this fork, `A3E_fnc_` to co10. Changes inside co10's files carry an `// Escape Duo:` comment that says why, which helps when merging from upstream.

## Build and test

```
git submodule update --init       # once, after cloning
./build.py                        # both missions, into Build/
./build.py --only rhs --install   # one of them, copied into Arma 3's MPMissions folder
Tests/run.sh vanilla fight        # version without mods
Tests/run.sh rhs fight "-mod=@cba;@ace;@rhsafrf;@rhsusaf;@rhsgref;@rhssaf"
```

`build.py` needs only Python 3. `compile.py` is co10's own Windows tool and isn't used here.

`Tests/run.sh` needs a Mac with Arma 3 and, for `rhs`, the mods. The names after `-mod=` are folders or links inside the Arma 3 folder. It opens a game window, runs one phase, prints what happened and puts the player's settings back. If you can't run it, say so and don't claim a change was tested.

| Phase | Checks |
|---|---|
| `fight` | Pinning, flanking, retreating, old orders, no living players, dead-end roads |
| `all` | The same, plus hearing ranges, radio reports and following a trail |
| `down` | Going down, being revived, everybody down |
| `scale` | Limits for 1 to 10 players, and hunting a team that splits up |
| `support` | Which aircraft comes at which alert, where it searches, when it leaves |
| `vehicles` | Trucks, airdrops, armour, rules for attack helicopters |
| `routine` | Flyovers and civilian cars |
| `zones` | Places on a second visit, hunters that leave their village, which sides patrol |
| `civilians` | Reactions to shots, war crimes, civilians who report players |
| `extraction` | Endings, and being picked up by helicopter, boat and car |
| `world` | Start-up time, how camps are spread out, what the crates hold |
| `health` | Whether scripts, triggers or groups pile up over ten minutes of play |
| `edges` | Ambush times, own strikes, the coast, aircraft, interrupted radio calls, stranded support, shouts, charges and ACE grenades, aim of guards and gunners. Every line says what to expect |
| `boats` | Patrol boats: whether every area has water, where they appear, who is on board, whether they keep moving, when they go away |
| `war` | War-torn mode: which army knows what, bodies and noise, gun crews, support and strikes of each army |
| `clash` | War-torn mode: squads that meet, an ordered attack, a player between both armies |
| `battles` | War-torn mode over twelve minutes: how often and how near the armies meet, and that nobody blames the players |
| `host` | A hosted game. Somebody has to pick the "TEST Escape Duo" mission by hand |

- Only one game can run at a time. Run phases one after the other, and wait until the game has closed.
- `T<seconds>|` lines are results. Any `ERR|` line is a script error and has to be fixed.
- Most phases print measurements without judging them. Read the numbers: a run without errors can still show a squad that never moves.
- Test both versions when you change shared code.
- The `missing` lines name classes that don't exist in the loaded mods.

## Common changes

- **New function:** add `fn_name.sqf` to a folder in `Code/functions/` and its `class name {};` to `Code/include/functions.hpp`. Without that entry the function is undefined.
- **New number:** put it in `duo_config.sqf` with its unit in a comment. That file runs on the server only, so use `publicVariable` if players' machines need the value.
- **New lobby setting:** add a class to `params.hpp` and read it as `A3E_Param_Name`.
- **New kind of support:** add it to `DUO_supportTypes`, `fn_isSupportPossible.sqf` and `fn_callSupport.sqf`.
- **New behaviour:** add a check to the matching test, or a new phase in `Tests/duo_test.sqf`, `Tests/run.sh` and `build.py`.

## Things that have gone wrong before

- **RHS and base game numbers differ.** RHS rifles have a much lower `audibleFire`, so the enemy was nearly deaf. Compare real values from both before relying on a config number.
- **A waypoint can undo unit orders.** One with its own behaviour put flankers back into slow combat movement. Use `"UNCHANGED"` when units have special orders.
- **Arma's soldiers stop to shoot whenever they have a target.** Flanking and retreating only work with targeting switched off. `fn_restoreNormalBehaviour.sqf` switches it back on.
- **ACE places charges and throws grenades (Shift+G) without firing them,** so `FiredMan` never sees them. `fn_clientInit.sqf` listens to ACE's own events for that.
- **Aircrews hardly ever notice people on foot.** `fn_lookForPlayers.sqf` makes up for that.
- **`stance` is `"UNDEFINED"` inside vehicles,** so conditions on it leave out crews.
- **The player list can be empty** when everybody is dead. Handle that before using a position from it.
- **`call someFunction` without arguments passes on the caller's `_this`.** Write `[] call someFunction` when it has optional parameters.
- **`exitWith` inside `if (...) then {...}` only leaves that block,** not the function. Squads used to get two orders at once because of this.
- **Waypoint statements run on every player's machine.** `A3E_fnc_move` wraps them so that only the server acts.
- **A script that waits for a soldier to arrive needs a way out.** He can die or get another order. Give it a time limit and check the group's `A3E_orderNumber`.
- **Units made with `createUnit` have Arma's default skill,** which is far deadlier than the lobby setting. Always call `DUO_fnc_setSoldierSkill`.
- **With ACE and without it, being down uses the same flag,** `AT_Revive_isUnconscious`. Check that one and not ACE's own.
- **Starting the escape makes everybody visible.** co10 clears the captive flag half a second after `A3E_EscapeHasStarted` is set. A test that hides the player has to wait until after that, or the enemy spots them fairly and it looks like cheating.
- **Copying an array of hash maps copies the hash maps too.** `+DUO_headquarters`, or a function that shuffles it, would return headquarters whose changes are lost. Loop over the original.
- **The gunners of a place have to be on its side.** In the war-torn mode they would shoot their own guards. Templates get the side as their last argument.
- **`moveInCargo` without a seat number can pick a door seat.** In the Mohawk, two soldiers then got out at the airfield. Use the seat numbers from `fullCrew`.
- **A waypoint's statement runs after its wait, not on arrival.** A time limit on the march has to include the wait, or ambushes end after a few seconds.
- **The sea is never far on Altis.** Check `surfaceIsWater` before sending anybody anywhere, or use `DUO_fnc_findLandPosition`. Squads used to swim after boats.
- **A waypoint that needs an exact position can be impossible to reach.** The spot may be inside a wall. Give it a generous completion radius.
- **Test squads need the right ground.** Two squads that ignored each other had a hangar between them, and one that crept along was swimming. Check `checkVisibility` and `surfaceIsWater` before blaming the AI. `DUO_test_findPlace` finds open sea or dry land.
- **Without a lobby, Arma fills the empty slots with soldiers** who fight on the players' side. Delete them in tests that count deaths or reports.
- **The Mac version writes no `.rpt` log.** Test results travel through the player profile, which `Tests/run.sh` restores.
- **Frame rates from tests are rough.** They depend on the display and on whatever else is running.

## Code style

- Write full syntax with brackets and one statement per line. No packed one-liners.
- Use long, clear names: `_enemyDistance`, not `_dist`.
- Put readability first. Split a long function by what its parts do.
- Comment only what the code can't say itself, such as a reason or a quirk of Arma.
- Change co10's code for a reason, such as a bug, a measured cost or code that exists twice. Ugly but working code can stay, which keeps merging possible.
- Other maps and mods in this repo share `Code/`. Don't rename functions or settings that their files use.

## Git

- Commit in logical groups while you work, not in one large commit at the end.
- Describe what changed and why, in plain words.
- Don't add attribution lines for AI tools to commits, pull requests or files.
- Never commit `Build/`, `.pbo` files or personal details.

## Licence

The mission is under [APL-SA](https://www.bohemia.net/community/licenses/arma-public-license-share-alike): non-commercial, Arma only, same licence for anything built on it. Keep the credits in `DUO.md` and `readme.md`, and keep it clear that this is not the official co10 Escape.
