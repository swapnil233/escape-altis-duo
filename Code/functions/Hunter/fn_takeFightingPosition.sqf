/* Drops the old orders, or the leader would walk off to his last waypoint in the middle of the fight.
   Roaming squads that are far away close in first, and squads that attack the other army go closer
   still. fn_resumeOrders gives the orders back later. */
params ["_group", "_enemyPosition"];

private _leader = leader _group;
private _isRoaming = (_group getVariable ["a3e_homeMarker", "noMarker"]) == "noMarker";
private _isAttacking = ([_group] call A3E_fnc_GetTaskState) == "ATTACK";
private _fightingDistance = [220, 120] select _isAttacking;
private _closerPosition = _enemyPosition getPos [_fightingDistance, _enemyPosition getDir _leader];
private _isClosingIn = (_isRoaming || _isAttacking)
	&& {(_leader distance2D _enemyPosition) > (_fightingDistance + 80)}
	// They would swim after players in a boat
	&& {!surfaceIsWater _closerPosition};
private _isAlreadyHolding = _group getVariable ["DUO_holding", false];

if (_isClosingIn || {!_isAlreadyHolding}) then {
	// A new order, so that A3E_fnc_occupyBuilding does not send them into a house in the middle of the fight
	_group setVariable ["A3E_orderNumber", (_group getVariable ["A3E_orderNumber", 0]) + 1];
	if (count waypoints _group <= 1) then {
		_group addWaypoint [getPosATL _leader, 0];
	};
	private _waypointIndex = ((count waypoints _group) - 1) min 1;
	private _waypoint = [_group, _waypointIndex];

	private _fightingPosition = getPosATL _leader;
	private _waypointType = "HOLD";
	if (_isClosingIn) then {
		_fightingPosition = [_closerPosition, 60, _enemyPosition] call DUO_fnc_findCover;
		_waypointType = "MOVE";
	};

	_waypoint setWaypointPosition [_fightingPosition, 0];
	_waypoint setWaypointType _waypointType;
	// A waypoint with its own behaviour would put flankers back into slow combat movement
	_waypoint setWaypointBehaviour "UNCHANGED";
	_waypoint setWaypointSpeed "UNCHANGED";
	_waypoint setWaypointTimeout [0, 0, 0];
	_waypoint setWaypointStatements ["true", ""];
	_group setCurrentWaypoint _waypoint;
};

_group setVariable ["DUO_holding", !_isClosingIn];
_group setVariable ["DUO_resume", true];
