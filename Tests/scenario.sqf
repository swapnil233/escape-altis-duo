waitUntil {!isNil "DUO_enabled" && {!isNull player}};
"commander started" call DUO_test_note;
waitUntil {sleep 0.5; player getVariable ["A3E_PlayerInitializedServer", false]};
sleep 3;
player allowDamage false;
{
	if (_x != player) then {
		deleteVehicle _x;
	};
} forEach units group player;

call compile preprocessFileLineNumbers "Tests\class_names.sqf";

// --- Setup: out of the prison, onto open ground, with three squads at different distances ---
A3E_EscapeHasStarted = true;
private _openGround = [getPosATL player, 600, 1500, 5, 0, 0.2] call BIS_fnc_findSafePos;
player setPosATL [_openGround # 0, _openGround # 1, 0];
sleep 1;
player setCaptive false;

private _spawnSquad = {
	params ["_distance", "_direction", "_soldierCount"];
	private _position = [_openGround getPos [_distance, _direction], 0, 80, 3, 0, 0.5] call BIS_fnc_findSafePos;
	private _squad = [[_position # 0, _position # 1, 0], A3E_VAR_Side_Opfor, _soldierCount] call A3E_fnc_spawnPatrol;
	[_squad] call A3E_fnc_Patrol;
	_squad
};
DUO_test_squads = [
	[350, 0, 5] call _spawnSquad,
	[700, 120, 4] call _spawnSquad,
	[900, 240, 4] call _spawnSquad
];

DUO_test_shots = 0;
{
	{
		_x addEventHandler ["FiredMan", {
			DUO_test_shots = DUO_test_shots + 1;
		}];
	} forEach units _x;
} forEach DUO_test_squads;

private _isEnemy = {
	alive _this && {(side group _this) in DUO_enemySides}
};

private _noteFlankers = {
	params ["_squad"];
	private _livingFlankers = (_squad getVariable ["DUO_flankers", []]) select {
		alive _x
	};
	_livingFlankers apply {
		(expectedDestination _x) params [["_goal", getPosATL _x]];
		private _metresToGo = round (_x distance2D _goal);
		format ["flanker bearing=%1 speed=%2 togo=%3 m", round (player getDir _x), round speed _x, _metresToGo]
	}
};

private _noteState = {
	params ["_stage"];
	private _squadStates = [];
	{
		if (!isNull _x) then {
			private _distance = round ((leader _x) distance2D player);
			private _ableCount = count ([_x] call DUO_fnc_ableSoldiers);
			_squadStates pushBack format ["%1:%2/%3/%4m/%5", _forEachIndex, _x getVariable ["DUO_role", ""], _x getVariable ["DUO_tactic", ""], _distance, _ableCount];
			if (_distance < 300) then {
				_squadStates append ([_x] call _noteFlankers);
			};
		};
	} forEach DUO_test_squads;

	private _enemyCount = {_x call _isEnemy} count allUnits;
	(format ["%1 alert=%2 contacts=%3 enemies=%4 fps=%5 shots=%6 :: %7", _stage, round (DUO_test_headquarters get "alert"), count (DUO_test_headquarters get "contacts"), _enemyCount, round diag_fps, DUO_test_shots, _squadStates joinString "  "]) call DUO_test_note;
};

DUO_test_recordSighting = A3E_fnc_recordSighting;
A3E_fnc_recordSighting = {
	params ["_reporter", "_reported"];
	private _view = [_reporter, "VIEW"] checkVisibility [eyePos _reporter, eyePos _reported];
	(format ["reported by %1, %2 m away, view=%3, knowledge=%4", typeOf _reporter, round (_reporter distance _reported), _view toFixed 1, (group _reporter) knowsAbout (vehicle _reported)]) call DUO_test_note;
	_this call DUO_test_recordSighting;
};

if (DUO_test_phase != "fight") then {
	call compile preprocessFileLineNumbers "Tests\hearing.sqf";

	// --- A shot is heard, then called in ---
	[getPosATL player, 800] call DUO_fnc_reactToNoise;
	sleep 15;
	private _nearbyOnFoot = {
		_x call _isEnemy && {isNull objectParent _x} && {(_x distance2D player) < 2000}
	} count allUnits;
	(format ["enemies on foot within 2 km=%1", _nearbyOnFoot]) call DUO_test_note;
	for "_step" from 1 to 4 do {
		sleep 8;
		["heard"] call _noteState;
	};

	// --- The player slips away: does the search follow the trail without knowing where he is? ---
	private _hidingPlace = [(getPosATL player) getPos [420, 270], 0, 100, 3, 0, 0.5] call BIS_fnc_findSafePos;
	player setPosATL [_hidingPlace # 0, _hidingPlace # 1, 0];
	for "_step" from 1 to 6 do {
		sleep 10;
		["hidden"] call _noteState;
	};
};

// --- Open fight, on the main runway so nobody can hide in the grass ---
DUO_test_squads params ["_fightingSquad", "_supportingSquad"];
player setPosATL [14470, 16270, 0];
sleep 2;
private _fightStart = player getPos [140, 90];
{
	_x setPosATL (_fightStart getPos [random 8, random 360]);
	_x setDir (_x getDir player);
	_x doWatch player;
} forEach units _fightingSquad;
{
	_x setPosATL ((player getPos [230, 40]) getPos [random 8, random 360]);
} forEach units _supportingSquad;
[_supportingSquad] call A3E_fnc_Patrol;

// The squad is already walking to an old search point 500 m the other way: it must drop that and fight
[DUO_test_headquarters, _fightStart getPos [500, 90], 60, "SOUND"] call DUO_fnc_reportContact;
private _oldContact = (DUO_test_headquarters get "contacts") select ((count (DUO_test_headquarters get "contacts")) - 1);
_fightingSquad setVariable ["DUO_role", "TRACK"];
_fightingSquad setVariable ["DUO_contact", _oldContact get "id"];
_fightingSquad setVariable ["DUO_orderTime", -1];
[_fightingSquad, [_fightingSquad] call DUO_fnc_ableSoldiers] call DUO_fnc_hunt;
private _leaderStart = getPosATL leader _fightingSquad;
(format ["orders before contact: %1 m away", round ((waypointPosition [_fightingSquad, 1]) distance2D leader _fightingSquad)]) call DUO_test_note;

_fightingSquad reveal [player, 4];
private _frameRates = [];
for "_step" from 1 to 9 do {
	sleep 5;
	_frameRates pushBack diag_fps;
	["fight"] call _noteState;
};
private _leaderMoved = round ((leader _fightingSquad) distance2D _leaderStart);
(format ["leader moved %1 m, waypoint=%2", _leaderMoved, waypointType [_fightingSquad, 1]]) call DUO_test_note;
(format ["fps lowest=%1 average=%2", round selectMin _frameRates, round (_frameRates call BIS_fnc_arithmeticMean)]) call DUO_test_note;

// --- A beaten squad breaks off ---
{
	if (_forEachIndex > 1) then {
		_x setDamage 1;
	};
} forEach units _fightingSquad;
_fightingSquad setVariable ["DUO_nextTactic", 0];
for "_step" from 1 to 5 do {
	sleep 8;
	["beaten"] call _noteState;
};

// --- Nobody alive: the spawn scripts must not trip over the empty player list ---
private _getPlayers = A3E_fnc_GetPlayers;
A3E_fnc_GetPlayers = {[]};
call A3E_fnc_AmbientPatrols;
call A3E_fnc_CivilianCommuters;
call A3E_fnc_MilitaryTraffic;
private _spawnPosition = [800, 1500, "ROAD"] call A3E_fnc_GetCircularSpawnPos;
(format ["nobody alive: players=%1 spawn position=%2", count (call A3E_fnc_GetPlayers), _spawnPosition]) call DUO_test_note;
A3E_fnc_GetPlayers = _getPlayers;

// --- A roadblock at a dead end, where the road has only one neighbour ---
private _deadEnds = ((getPosATL player) nearRoads 3000) select {
	count (roadsConnectedTo _x) == 1
};
if (_deadEnds isNotEqualTo []) then {
	DUO_test_deadEnd = getPos (_deadEnds # 0);
	private _getSpawnPosition = A3E_fnc_GetCircularSpawnPos;
	A3E_fnc_GetCircularSpawnPos = {DUO_test_deadEnd};
	A3E_MaxNumberOfRoadblocks = 1000;
	A3E_MinRoadblockDistance = 0;
	private _zonesBefore = count A3E_Zones;
	call A3E_fnc_RoadBlocks;
	A3E_fnc_GetCircularSpawnPos = _getSpawnPosition;
	(format ["dead end roadblock: %1 dead ends, zones %2 -> %3", count _deadEnds, _zonesBefore, count A3E_Zones]) call DUO_test_note;
};

"scenario finished" call DUO_test_note;
