/* A beaten group throws smoke and runs for the nearest friends instead of dying in place. */
params ["_group", "_ableSoldiers", "_enemyPosition"];

private _leader = leader _group;
private _friendlyGroups = ([[side _group]] call DUO_fnc_enemyGroups) select {
	private _friendlyLeader = leader _x;
	// Above 0 means the friends are in the same direction as the enemy
	private _isTowardsEnemy = cos ((_leader getDir _friendlyLeader) - (_leader getDir _enemyPosition));

	_x != _group
	&& {(_friendlyLeader distance2D _leader) < 900}
	&& {(_friendlyLeader distance2D _enemyPosition) > 150}
	&& {_isTowardsEnemy < 0.3}
	&& {time > (_x getVariable ["DUO_fallBackUntil", 0])}
};
_friendlyGroups = [_friendlyGroups, [], {(leader _x) distance2D _leader}, "ASCEND"] call BIS_fnc_sortBy;
private _groupToJoin = _friendlyGroups param [0, grpNull];

private _destination = [];
if (isNull _groupToJoin) then {
	private _positionAway = [getPosATL _leader, 280, _enemyPosition getDir _leader] call DUO_fnc_findLandPosition;
	_destination = [_positionAway, 80, _enemyPosition] call DUO_fnc_findCover;
} else {
	_destination = getPosATL leader _groupToJoin;
};

[_leader, _enemyPosition] call DUO_fnc_throwSmoke;

_group setVariable ["DUO_role", ""];
_group setVariable ["DUO_contact", -1];
_group setVariable ["DUO_tactic", "FALLBACK"];
_group setVariable ["DUO_groupToJoin", _groupToJoin];
_group setVariable ["DUO_fallBackUntil", time + 90];
_group enableAttack false;
_group setCombatMode "GREEN";
_group setBehaviour "AWARE";
[_group, _destination, "MOVE", "COLUMN", "FULL", "AWARE", ""] call A3E_fnc_move;

{
	_x disableAI "AUTOCOMBAT";
	_x disableAI "TARGET";
	_x disableAI "AUTOTARGET";
	_x disableAI "SUPPRESSION";
	_x setCombatBehaviour "AWARE";
	_x setUnitPos "UP";
	_x doWatch objNull;
	_x doMove (_destination getPos [random 8, random 360]);
} forEach _ableSoldiers;
[_group, "FLEE"] call A3E_fnc_SetTaskState;
