// Escape Duo: every number that shapes the enemy AI, in one place. Server only.

// --- Scaling with the number of players -----------------------------------------------
// Each setting moves evenly from its first value to its second as the team grows.
// Squad size is not in here: the lobby setting "Enemy Squadsize" already follows the team.
DUO_scalingRange = [2, 10];
DUO_scaledSettings = [
	// Name                          2 players  10 players
	["A3E_MaxAmbientAIGroups",       6,         12],     // roaming squads
	["A3E_MaxMilitaryTrafficGroups", 2,         4],      // military vehicles on the roads
	["DUO_maxPatrolBoats",           1,         2],      // armed boats off the coast
	["DUO_patrolBoatPause",          900,       450],    // seconds between two new patrol boats
	["DUO_maxInfantry",              36,        90],     // no roaming squad spawns above this many enemies within 2 km
	["DUO_quietAfterFight",          240,       60],     // seconds without new roaming squads after a fight
	["DUO_armorGrace",               1200,      600],    // seconds before armour may roam if nobody carries a launcher
	["DUO_maxHunterGroups",          3,         7],      // squads hunting the players at once
	["DUO_maxContacts",              3,         5],      // places the enemy can keep track of
	["DUO_reinforcementSize",        4,         8],      // soldiers in a truck or an airdrop
	["DUO_maxSupport",               1,         3],      // aircraft and vehicles called to the hunt at once
	["DUO_supportCooldown",          480,       180],    // seconds between two calls for support
	["DUO_supportSearchTime",        360,       600],    // seconds aircraft and armour search after they arrive
	["DUO_gunshipCooldown",          2700,      1200]    // seconds between two gunships
];
call DUO_fnc_scaleToPlayers;

// --- Population -----------------------------------------------------------------------
DUO_maxVillageSquads = 2;
A3E_MinSpawnCircleDistance = 900;
A3E_MaxSpawnCircleDistance = 1500;
DUO_patrolBoatDistance = [1000, 1600]; // metres between players and a new patrol boat, which also has to be out of sight
DUO_patrolBoatDepth = 3;               // metres of water that patrol boats look for

// --- Shared picture of the players ----------------------------------------------------
DUO_contactLifetime = 420;             // seconds until an old sighting is forgotten
DUO_maxSearchRadius = 450;             // metres
DUO_alertPerReport = createHashMapFromArray [["SIGHT", 35], ["SOUND", 14], ["BODY", 22]];
DUO_alertDecay = 0.15;                 // alert points lost per second...
DUO_alertHold = 75;                    // ...starting this long after the last report
// Alert needed for each hunting squad. Two players use the first three, larger teams also the rest
DUO_alertSteps = [6, 35, 70, 20, 50, 85, 95];

// --- Hunting --------------------------------------------------------------------------
DUO_recruitRange = 1300;               // roaming groups answer a call within this distance
DUO_zoneReach = 350;                   // garrison groups only leave their area by this much
DUO_ambushTime = [70, 110, 160];       // how long a cut-off group lies in wait
DUO_strikeFleeTime = 75;               // seconds that squads only run when their own side shells the place

// --- Support --------------------------------------------------------------------------
// What the commander can call for, and the alert each needs. The strongest available goes first
DUO_supportTypes = [
	["DRONE", 35],
	["TRUCK", 35],
	["SEARCH_HELICOPTER", 70],
	["AIRDROP", 70],
	["ARMOUR", 70],
	["GUNSHIP", 95]
];
DUO_sightingLifetime = 120;            // seconds a sighting stays good enough to call support for
DUO_supportLossCooldown = 1800;        // seconds without a type of support after one was destroyed
DUO_gunshipEarliest = 1800;            // seconds before the first gunship can come
DUO_searchTimePerPlace = 40;           // seconds aircraft and armour spend on one hiding place
DUO_aircraftViewDistance = 700;        // metres at which aircrews can no longer make out people
DUO_spottingChance = 0.4;              // chance per look, every 3 seconds, to spot somebody in the open at 100 m
DUO_aircraftSpawnDistance = 3000;      // metres between players and a new aircraft
DUO_aircraftRemovalDistance = 2500;    // metres between players and a leaving aircraft before it is deleted
DUO_vehicleRemovalDistance = 1200;     // the same for trucks, armour and cars
DUO_unloadingDistance = 300;           // metres short of the players' supposed position where trucks stop
DUO_longestJourney = 900;              // seconds until a vehicle that never arrives gives up
DUO_longestDrive = 420;                // seconds until a squad gets out wherever it is
DUO_dropHeight = 180;                  // metres above ground for parachute drops

// Routine traffic, without any alert
DUO_flyoverInterval = 2400;            // seconds between two flyovers, on average
DUO_civilianCarInterval = 1800;        // seconds between two civilian cars with enemies inside, on average
DUO_civilianCarTime = 1200;            // seconds such a car drives around

// --- Hearing --------------------------------------------------------------------------
DUO_radioDelay = 12;                   // seconds to call something in; kill them first to stop it
DUO_hearingFactor = 18;                // metres per point of loudness: a 5.56 rifle carries about 650 m
DUO_loudnessPerHit = 4;                // minimum loudness per point of bullet damage, for mods with quiet settings
DUO_maxLoudnessFromPower = 50;         // stops shotguns and rockets from being heard across the map
DUO_suppressedLoudness = 0.1;          // share of the noise left with a suppressor: 5.56 about 65 m
DUO_minHearingRange = 40;
DUO_maxHearingRange = 1400;
DUO_explosionHearingRange = 900;
{
	publicVariable _x;
} forEach [
	"DUO_hearingFactor",
	"DUO_loudnessPerHit",
	"DUO_maxLoudnessFromPower",
	"DUO_suppressedLoudness",
	"DUO_explosionHearingRange",
	"DUO_minHearingRange",
	"DUO_maxHearingRange"
];
DUO_shoutRange = 300;                  // squads this close to a fight join it without needing the radio
DUO_shoutPause = 180;                  // seconds in which a squad that was called does not call others itself
DUO_hearingError = 0.22;               // metres of error per metre of distance to a shot

// --- War-torn mode: the two enemy sides also fight each other --------------------------
DUO_hunterShareAtWar = 0.67;           // each army sends this share of the usual hunting squads after the players
DUO_contestedVillageChance = 0.35;     // chance that both armies are fighting over a village
DUO_attackInterval = 300;              // seconds between two attacks of one army on the other, on average
DUO_attackRange = 1500;                // metres to the players and between the squads for such an attack
DUO_attackLegs = 8;                    // legs of 300 m that an attacking squad marches before it gives up
DUO_restAfterAttack = 600;             // seconds until the same squad can be sent again
DUO_garrisonAttackReach = 800;         // metres a squad may leave its village or camp for an attack
DUO_rivalFightDistance = 600;          // metres at which a squad turns to fight the other army
DUO_battleRadius = 300;                // metres around a battle in which shots and bodies do not stand out...
DUO_battleMemory = 90;                 // ...for this many seconds after the last shot

// --- Going down ------------------------------------------------------------------------
DUO_reviveTime = 6;                    // seconds to hold the action, the same as co10's own revive
publicVariable "DUO_reviveTime";

// --- Marksmanship and wits are set separately: clever, not aimbots ---------------------
// [aimingAccuracy, aimingShake, aimingSpeed, spotDistance, spotTime] per Enemy Skill setting
DUO_skillLevels = [
	[0.06, 0.10, 0.20, 0.30, 0.30],
	[0.10, 0.16, 0.30, 0.38, 0.40],
	[0.15, 0.22, 0.38, 0.45, 0.50],
	[0.21, 0.30, 0.48, 0.52, 0.60],
	[0.28, 0.40, 0.60, 0.60, 0.70]
];
