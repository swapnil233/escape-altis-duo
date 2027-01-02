/* Squads close enough to hear the shouting join in a few seconds later. */
params ["_group", "_enemy"];

// A squad that was called itself does not pass the shout on, or it would travel from squad to squad
if (time < (_group getVariable ["DUO_calledUntil", 0])) exitWith {};

private _leader = leader _group;
private _friendlySides = ([side _group] call DUO_fnc_findHeadquarters) get "sides";
private _squadsInEarshot = ([_friendlySides] call DUO_fnc_enemyGroups) select {
	private _isAlreadyFighting = (time - (_x getVariable ["DUO_tacticTime", -1e6])) < 60;
	_x != _group && {!_isAlreadyFighting} && {((leader _x) distance2D _leader) < DUO_shoutRange}
};

{
	_x setVariable ["DUO_calledUntil", time + DUO_shoutPause];
	[_x, _enemy] spawn {
		params ["_squad", "_enemy"];
		sleep (3 + random 4);
		if (isNull _squad || {!alive _enemy}) exitWith {};

		if ((behaviour leader _squad) in ["CARELESS", "SAFE"]) then {
			_squad setBehaviour "AWARE";
		};
		_squad setSpeedMode "NORMAL";
		_squad reveal [_enemy, 1.8];
		{
			_x doWatch _enemy;
		} forEach units _squad;
	};
} forEach _squadsInEarshot;
