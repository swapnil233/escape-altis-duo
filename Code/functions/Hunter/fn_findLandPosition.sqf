/* A place on land at a distance from a starting point, as close to the wanted direction as the coast
   allows. Returns the starting point when there is only water that way. */
params ["_start", "_distance", "_direction"];

private _positions = [0, 40, -40, 80, -80] apply {
	_start getPos [_distance, _direction + _x]
};
private _index = _positions findIf {!surfaceIsWater _x};
if (_index < 0) exitWith {
	_start
};
_positions # _index
