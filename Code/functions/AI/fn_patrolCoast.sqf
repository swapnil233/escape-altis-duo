/* One leg of a patrol boat's rounds: to a random place in its area that it can reach over open water. */
params ["_crew"];
if ((units _crew) findIf {alive _x} < 0) exitWith {};

// Without their boat they swim ashore and go on as a squad on foot
if (isNull objectParent leader _crew) exitWith {
	[_crew] call A3E_fnc_Patrol;
};

private _start = getPosATL leader _crew;
private _isOpenWater = {
	params ["_destination"];
	private _direction = _start getDir _destination;
	private _isOpen = true;
	for "_metres" from 50 to (_start distance2D _destination) step 50 do {
		if (getTerrainHeightASL (_start getPos [_metres, _direction]) > -DUO_patrolBoatDepth / 2) exitWith {
			_isOpen = false;
		};
	};
	_isOpen
};
private _destination = [];
for "_attempt" from 1 to 10 do {
	private _candidate = [_crew getVariable "DUO_patrolArea"] call DUO_fnc_findDeepWater;
	if (_candidate isNotEqualTo [] && {[_candidate] call _isOpenWater}) exitWith {
		_destination = _candidate;
	};
};
if (_destination isEqualTo []) exitWith {
	[_crew] spawn {
		params ["_crew"];
		sleep 30;
		[_crew] call DUO_fnc_patrolCoast;
	};
};

private _waypoint = [_crew, _destination, "MOVE", "COLUMN", "LIMITED", "AWARE", "[group this] spawn DUO_fnc_patrolCoast"] call A3E_fnc_move;
_waypoint setWaypointCompletionRadius 50;
[_crew, "BOATPATROL"] call A3E_fnc_SetTaskState;
