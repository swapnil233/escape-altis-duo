/* A random place in a patrol area where the water is deep enough for a boat, or [] if none was found. */
params ["_area"];
_area params ["_centre", "_halfWidth", "_halfHeight"];

private _reach = sqrt (_halfWidth ^ 2 + _halfHeight ^ 2);
private _result = [];
for "_attempt" from 1 to 30 do {
	private _candidate = _centre getPos [_reach * sqrt (random 1), random 360];
	if (_candidate inArea _area && {getTerrainHeightASL _candidate < -DUO_patrolBoatDepth}) exitWith {
		_result = [_candidate # 0, _candidate # 1, 0];
	};
};
_result
