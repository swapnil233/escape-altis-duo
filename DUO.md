# Escape Duo

A fork of [co10 Escape](https://github.com/CaptainPStar/co10_Escape) on Altis, built for RHS and ACE, with a new enemy AI. It is tuned for two players and takes up to ten. This is not the official mission, so please don't report its problems to the co10 authors.

## What is different

This is the short version. [DIFFERENCES.md](DIFFERENCES.md) compares the two point by point.

**The enemy only knows what it has seen, heard or been told.**

- A squad that spots you needs time on the radio. Kill the man calling it in and only squads within shouting distance find out.
- Gunshots carry by how loud the weapon really is. Suppressed and subsonic weapons barely carry at all.
- Bodies left in the open get found, and raise the alarm.
- The commander guesses where you went from your last heading. The guess gets worse with time, so breaking contact and changing direction works.

**Squads have roles.** One follows your trail, one gets ahead of you and lies in wait, one sweeps the other side. They search likely hiding places, not your real position.

**Helicopters and trucks come because of you, not on a timer.** When somebody has seen you and lives to report it, the commander calls for help. The more alarmed the enemy is, the heavier the help: a drone or a truck of soldiers first, then a search helicopter, a squad dropped ahead of you or an armoured vehicle. They search where the enemy thinks you are, follow new reports and go home when the trail is cold. Shoot one down and that kind stays away for half an hour.

- Aircrews can really spot you, but only in clear view. Lying down, keeping still, staying under trees and moving at night all help.
- Attack helicopters come only at the highest alert and never in the first half hour. The lobby setting "Attack helicopters" can limit them to teams of four or more, or turn them off.
- Now and then an aircraft passes on a routine flight, or a civilian car turns out to be full of enemies.
- Nobody reports a player who is down.

**An armed patrol boat may be off the coast.** Its crew calls in what it sees, like any squad. Two players meet one at a time, with at least a quarter of an hour between two new ones. Larger teams can meet two, and sooner.

**Squads fight as squads.** Part of a squad pins you while the rest goes round the side that hides them best. Small squads team up. A beaten squad throws smoke, falls back and joins another.

**Clever does not mean deadly.** Aim and tactics are set separately, so a higher difficulty does not turn everyone into a sniper.

**Tuned for two, scales to ten.** Two players meet fewer and smaller groups, no new patrols in the middle of a fight or just after one, and no roaming armour early on unless somebody carries a launcher. With every player who joins, squads get bigger, more of them roam and hunt, and reinforcements come sooner. A team that splits up is hunted in several places. It adapts during the game when somebody joins or leaves. ACE treatment is open to everybody.

**Going down works as in co10, with ACE as well.** Anything that would kill you puts you on the ground instead. You cannot be hurt there, the enemy ignores you, and you stay down until your teammate revives you, which takes 6 seconds next to you. If everybody is down, the mission is over. The lobby setting "View when you are down" picks first person only (the default), first and third person, or co10's free camera.

**War-torn mode is a three-way war.** Switch it on in the lobby, and the two enemy armies fight each other as well as you.

- Each army has its own commander, alert level, mortars and reinforcements. What one of them sees or hears, the other never learns.
- They send squads to attack each other near you, hold different villages and fight over some of them.
- A squad that sees both you and its rivals goes for whoever is closer. Hunters from both armies can run into each other on your trail.
- In and around a battle your shots and the bodies you leave don't stand out. That makes it a good moment to slip past.
- Together they send one more hunting squad than in the normal mode (three more with ten players), and never more helicopters and trucks at the same time.

**Old bugs are fixed.** These came with co10's version:

- Prison guards and the gunners of fixed guns ignored the lobby setting for skill, and so did everybody when you came back to a place. They were several times as accurate. Aim now always follows the setting.
- Squads on your trail vanished when you got about 900 m away from their village. Now they keep coming.
- The main army never patrolled villages, only the local forces did.
- Civilians ignored shots or ran towards them, never managed to report war criminals, and counted as your victims when the enemy killed them.
- Enemy smoke or flares near the extraction point could call the pickup before you got there.
- Escaping with a war crime record could still end as a normal win.

All the numbers are in `Code/duo_config.sqf`.

## Building

`./build.py --install` builds the missions and copies them into Arma 3's `MPMissions` folder. It needs only Python 3 and works on Mac, Windows and Linux.

`Tests/run.sh` plays an automatic scenario in the real game on a Mac and prints what the enemy did, along with any script errors.

## Playing

Everybody needs the same version of Arma 3 and, for the RHS and ACE version, the same mods from the Steam Workshop: CBA_A3, ace, RHSAFRF, RHSUSAF, RHSGREF and RHSSAF.

- **Windows:** tick the mods in the Arma 3 Launcher.
- **Mac:** there is no launcher, so the mods go in Steam's launch options as `-mod=folder;folder`. Use the Intel version of the game.

The host needs the mission file in `MPMissions`. The others download it on joining.

## Licence and credits

Released under the [APL-SA licence](https://www.bohemia.net/community/licenses/arma-public-license-share-alike), like co10 Escape: non-commercial, Arma only, same licence for anything built on it.

Original mission by Engima of Östgöta Ops. Ported to Arma 3 by Vormulac and HyperZ. co10 Escape by Captain P. Star (NeoArmageddon) and Scruffy; see `readme.md` for the full list of contributors.
