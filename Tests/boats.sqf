// Patrol boats: whether every area has water for them, where they appear, who is on board, whether they
// keep moving, and when they go away.
call compile preprocessFileLineNumbers "Tests\prepare_war.sqf";
waitUntil {sleep 1; !isNil "DUO_patrolBoatAreas" || {time > 90}};

private _dryAreas = [];
{
	if (([_x] call DUO_fnc_findDeepWater) isEqualTo []) then {
		_dryAreas pushBack _forEachIndex;
	};
} forEach DUO_patrolBoatAreas;
(format ["%1 areas (43 on Altis), without deep water: %2 (few or none)", count DUO_patrolBoatAreas, _dryAreas]) call DUO_test_note;

// --- Where boats appear for players on the coast ---
private _findFromLand = {
	params ["_area"];
	_area params ["_centre"];
	private _land = [_centre, 0, 1800, 3, 0, 0.5] call BIS_fnc_findSafePos;
	player setPosATL [_land # 0, _land # 1, 0];
	sleep 1;
	private _found = [];
	private _tries = 0;
	while {_found isEqualTo [] && _tries < 60} do {
		_tries = _tries + 1;
		_found = call DUO_fnc_findBoatPosition;
	};
	[_found, _tries]
};
private _notes = [];
private _goodPlace = [];
{
	([_x] call _findFromLand) params ["_found", "_tries"];
	if (_found isEqualTo []) then {
		_notes pushBack "none";
	} else {
		_goodPlace = getPosATL player;
		_notes pushBack format ["%1 m away, %2 m deep, after %3 tries", round (player distance2D _found), round -(getTerrainHeightASL _found), _tries];
	};
} forEach (((+DUO_patrolBoatAreas) call BIS_fnc_arrayShuffle) select [0, 10]);
(format ["positions out of sight, seen from ten coasts (1000 to 1600 m, at least 3 deep, none is fine on flat coasts): %1", _notes joinString " | "]) call DUO_test_note;
if (_goodPlace isEqualTo []) exitWith {
	"no boat position found, so there is no boat to test" call DUO_test_note;
	"scenario finished" call DUO_test_note;
};

// --- The real thing, one call after the other as the scheduler does it ---
private _callManager = {
	isNil {
		private _canSpawnPatrol = DUO_fnc_canSpawnPatrol;
		DUO_fnc_canSpawnPatrol = {true};
		call DUO_fnc_patrolBoats;
		DUO_fnc_canSpawnPatrol = _canSpawnPatrol;
	};
};
player setPosATL _goodPlace;
DUO_nextPatrolBoat = 0;
private _crews = missionNamespace getVariable ["DUO_patrolBoatCrews", []];
private _startedAt = time;
waitUntil {
	call _callManager;
	sleep 0.5;
	_crews isNotEqualTo [] || {time - _startedAt > 40}
};
if (_crews isEqualTo []) exitWith {
	"the manager made no boat in 40 s" call DUO_test_note;
	"scenario finished" call DUO_test_note;
};
private _crew = _crews # 0;
private _boat = _crew getVariable ["A3E_groupVehicle", objNull];
sleep 2;
private _accuracies = (units _crew) apply {
	_x skill "aimingAccuracy"
};
private _highestAllowed = 1.15 * ((DUO_skillLevels # A3E_Param_EnemySkill) # 0);
(format ["boat: %1 of side %2, %3 m away, on water=%4 (true), driver=%5 (true), gunner=%6 (true), %7 on board of %8, highest accuracy=%9", typeOf _boat, side _crew, round (_boat distance2D player), surfaceIsWater getPosATL _boat, alive driver _boat, alive gunner _boat, {objectParent _x == _boat} count units _crew, count units _crew, (selectMax _accuracies) toFixed 2]) call DUO_test_note;
(format ["accuracy allowed at most %1, next boat in %2 s (about %3)", _highestAllowed toFixed 2, round (DUO_nextPatrolBoat - time), DUO_patrolBoatPause]) call DUO_test_note;

DUO_nextPatrolBoat = 0;
call _callManager;
(format ["another call: boats=%1 (at most %2)", count _crews, DUO_maxPatrolBoats]) call DUO_test_note;

// --- Does it keep moving? ---
setAccTime 4;
private _legs = [_crew getVariable ["A3E_orderNumber", 0]];
private _lastPosition = getPosATL _boat;
private _stages = [];
for "_stage" from 1 to 8 do {
	sleep 30;
	_stages pushBack format ["%1 m at %2 km/h over %3 m of water", round (_boat distance2D _lastPosition), round speed _boat, round -(getTerrainHeightASL getPosATL _boat)];
	_lastPosition = getPosATL _boat;
};
setAccTime 1;
_legs pushBack (_crew getVariable ["A3E_orderNumber", 0]);
(format ["every 30 s: %1", _stages joinString " | "]) call DUO_test_note;
(format ["legs started: %1, damage=%2, crew on board=%3", (_legs # 1) - (_legs # 0) + 1, (damage _boat) toFixed 1, {objectParent _x == _boat} count units _crew]) call DUO_test_note;

// --- The players leave the coast ---
private _inland = [[14470, 15600, 0], [5000, 16000, 0]] select (player distance2D [14470, 15600, 0] < 6000);
player setPosATL _inland;
sleep 8;
call _callManager;
sleep 1;
(format ["player %1 m away: boat gone=%2 (true)", round (_inland distance2D _lastPosition), isNull _boat]) call DUO_test_note;
"scenario finished" call DUO_test_note;
