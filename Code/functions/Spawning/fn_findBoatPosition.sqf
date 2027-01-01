/* Where a new patrol boat can appear: near the players, but where none of them can see it. Returns [] if
   there is no such place right now. */
private _players = call A3E_fnc_GetPlayers;
DUO_patrolBoatDistance params ["_minimumDistance", "_maximumDistance"];

private _isInRange = {
	params ["_position"];
	private _nearestDistance = selectMin (_players apply {_x distance2D _position});
	_nearestDistance >= _minimumDistance && _nearestDistance <= _maximumDistance
};
private _isHidden = {
	params ["_position"];
	private _bridge = [_position # 0, _position # 1, 3];
	(_players findIf {([vehicle _x, "VIEW"] checkVisibility [eyePos _x, _bridge]) > 0}) < 0
};
private _nearbyAreas = DUO_patrolBoatAreas select {
	_x params ["_centre", "_halfWidth", "_halfHeight"];
	private _reach = sqrt (_halfWidth ^ 2 + _halfHeight ^ 2);
	(_players findIf {(_x distance2D _centre) < (_maximumDistance + _reach)}) >= 0
};

private _result = [];
{
	private _candidate = [_x] call DUO_fnc_findDeepWater;
	if (_candidate isNotEqualTo [] && {[_candidate] call _isInRange} && {[_candidate] call _isHidden}) exitWith {
		_result = _candidate;
	};
} forEach (_nearbyAreas call BIS_fnc_arrayShuffle);
_result
