/* Keeps a number of groups on the move around the players: removes the ones left behind and adds
   at most one new group per call. Called every few seconds by the scheduler. _positionMode is a mode of
   A3E_fnc_GetCircularSpawnPos, or code that returns a position itself. */
params ["_listName", "_maximum", "_positionMode", "_maySpawn", "_spawnGroup"];

// With everybody dead there is no position to spawn around
if ((call A3E_fnc_GetPlayers) isEqualTo []) exitWith {};

private _groups = missionNamespace getVariable [_listName, []];
missionNamespace setVariable [_listName, _groups];
[_groups] call A3E_fnc_removeDistantGroups;
if (count _groups >= _maximum || {!(call _maySpawn)}) exitWith {};

private _minimumDistance = missionNamespace getVariable ["A3E_MinSpawnCircleDistance", 800];
private _maximumDistance = missionNamespace getVariable ["A3E_MaxSpawnCircleDistance", 1500];
private _isMissionStart = time < 10;
if (_isMissionStart) then {
	_minimumDistance = _minimumDistance / 2;
	_maximumDistance = _maximumDistance / 2;
};
private _position = [];
if (_positionMode isEqualType {}) then {
	_position = [] call _positionMode;
} else {
	_position = [_minimumDistance, _maximumDistance, _positionMode] call A3E_fnc_GetCircularSpawnPos;
};
if (_position isEqualTo []) exitWith {};

private _group = [_position] call _spawnGroup;
_groups pushBack _group;
[_listName + ": group created", ["Spawning"], [_group, _position, count units _group]] call A3E_fnc_log;
