/* Armed boats that patrol the coast near the players, in the areas from Island\PatrolBoatMarkers.sqf.
   Takes the place of the script by Emperor in co10, which skipped every area on Altis. */
if (isNil "DUO_patrolBoatAreas") then {
	// In the format of the command "inArea"
	DUO_patrolBoatAreas = (missionNamespace getVariable ["a3e_patrolBoatMarkers", []]) apply {
		_x params ["_centre", "_direction", "_shape", "_size"];
		[_centre, _size # 0, _size # 1, _direction, _shape == "RECTANGLE"]
	};
};

private _maximum = DUO_maxPatrolBoats;
if ((missionNamespace getVariable ["a3e_arr_AquaticPatrols", []]) isEqualTo []) then {
	_maximum = 0;
};
private _maySpawn = {
	time >= (missionNamespace getVariable ["DUO_nextPatrolBoat", 0]) && {call DUO_fnc_canSpawnPatrol}
};
["DUO_patrolBoatCrews", _maximum, DUO_fnc_findBoatPosition, _maySpawn, DUO_fnc_spawnPatrolBoat] call A3E_fnc_maintainRoamingGroups;
