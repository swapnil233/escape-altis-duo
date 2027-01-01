/* One group's turn to think. It fights the closest enemy it sees, hunts if it was given a role, and
   otherwise carries on with its patrol. */
params ["_group"];

private _ableSoldiers = [_group] call DUO_fnc_ableSoldiers;
if (_ableSoldiers isEqualTo []) exitWith {};

private _leader = leader _group;
if !(_leader in _ableSoldiers) then {
	_leader = _ableSoldiers # 0;
	_group selectLeader _leader;
};
if (isNil {_group getVariable "DUO_strength"}) then {
	_group setVariable ["DUO_strength", count _ableSoldiers];
};

private _isFallingBack = (_group getVariable ["DUO_fallBackUntil", 0]) > 0;
if (_isFallingBack) exitWith {
	[_group, _ableSoldiers] call DUO_fnc_regroup;
};

// Their own mortars or jets are about to hit the area
private _isFleeing = time < (_group getVariable ["DUO_fleeUntil", 0]);
if (_isFleeing) exitWith {};

([_group, _leader, _ableSoldiers] call DUO_fnc_findKnownPlayer) params ["_enemy", "_enemyPosition"];
if (!isNull _enemy) then {
	DUO_lastFight = time;
};
([_group, _leader] call DUO_fnc_findKnownRival) params ["_rival", "_rivalPosition"];
if (!isNull _rival) then {
	[getPosATL _leader] call DUO_fnc_noteBattle;
	private _isRivalCloser = isNull _enemy || {(_leader distance2D _rivalPosition) < (_leader distance2D _enemyPosition)};
	if (_isRivalCloser) then {
		_enemy = _rival;
		_enemyPosition = _rivalPosition;
	};
};
if (!isNull _enemy) exitWith {
	[_group, _ableSoldiers, _enemy, _enemyPosition] call DUO_fnc_fight;
};

[_group, _leader] call DUO_fnc_checkForBodies;

private _hasOrdersToResume = _group getVariable ["DUO_resume", false];
if (_hasOrdersToResume) then {
	_hasOrdersToResume = !([_group] call DUO_fnc_resumeOrders);
};

private _hasRole = (_group getVariable ["DUO_role", ""]) != "";
if (_hasRole && {!_hasOrdersToResume}) then {
	[_group, _ableSoldiers] call DUO_fnc_hunt;
};
