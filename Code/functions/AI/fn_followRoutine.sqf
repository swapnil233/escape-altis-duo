/* One step of a group's daily routine. It walks to a random spot at home or into a building nearby,
   waits there, and then starts the next step. Routines: "PATROL", "GUARD" and "STROLL" (civilians). */
params ["_group", "_routine", ["_homeMarker", "noMarker"], ["_buildingChance", -1]];

// The commander has this group
if ((_group getVariable ["DUO_role", ""]) != "" || {time < (_group getVariable ["DUO_fallBackUntil", 0])}) exitWith {};

private _routines = createHashMapFromArray [
	// Name       next step           building %  formation  wait outside  wait inside (seconds: min, mid, max)
	["PATROL",   ["A3E_fnc_Patrol",   25,         "COLUMN",  [0, 15, 30],  [10, 20, 30]]],
	["GUARD",    ["A3E_fnc_Guard",    35,         "COLUMN",  [0, 6, 20],   [10, 30, 60]]],
	["STROLL",   ["A3E_fnc_Stroll",   25,         "LINE",    [0, 30, 60],  [30, 60, 300]]]
];
(_routines get _routine) params ["_nextStep", "_usualBuildingChance", "_formation", "_waitOutside", "_waitInside"];
if (_buildingChance < 0) then {
	_buildingChance = _usualBuildingChance;
};

[_group, _routine] call A3E_fnc_SetTaskState;
// They would stare for ever at the place where they once heard a shot
(units _group) doWatch objNull;
if (_homeMarker == "noMarker") then {
	_homeMarker = _group getVariable ["a3e_homeMarker", "noMarker"];
} else {
	_group setVariable ["a3e_homeMarker", _homeMarker];
};

private _building = objNull;
if (random 100 <= _buildingChance) then {
	_building = [getPosATL leader _group] call A3E_fnc_findBuildingNearby;
};

private _chooseSpot = {
	if (_homeMarker != "noMarker") exitWith {
		[_homeMarker] call A3E_fnc_RandomMarkerPos
	};
	// Without a home it stays around the place where it started, and never drifts towards the players
	private _area = _group getVariable ["DUO_area", getPosATL leader _group];
	_group setVariable ["DUO_area", _area];
	_area getPos [700 * sqrt (random 1), random 360]
};

private _destination = [];
if (isNull _building) then {
	for "_attempt" from 1 to 50 do {
		_destination = call _chooseSpot;
		if (!surfaceIsWater _destination) exitWith {};
	};
} else {
	_destination = getPosATL _building;
};

private _waypoint = [_group, _destination, "MOVE", _formation, "LIMITED", "SAFE", format ["[group this] spawn %1", _nextStep]] call A3E_fnc_move;
_waypoint setWaypointTimeout ([_waitOutside, _waitInside] select (!isNull _building));
if (!isNull _building) then {
	[_group, _building, _group getVariable "A3E_orderNumber"] spawn A3E_fnc_occupyBuilding;
};
