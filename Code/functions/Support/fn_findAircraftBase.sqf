/* Where aircraft come from and go back to: the main airfield, or anywhere out of sight when players
   are too close to it. */
private _airfield = getMarkerPos "drn_searchChopperStartPosMarker";
private _players = call A3E_fnc_GetPlayers;
private _isFarFromPlayers = {
	params ["_position"];
	(_players findIf {(_x distance2D _position) < DUO_aircraftSpawnDistance}) < 0
};
if ([_airfield] call _isFarFromPlayers) exitWith {_airfield};

// The corners of Altis are so far away that the trail would be cold before an aircraft arrived
private _nearbyPosition = [];
for "_attempt" from 1 to 30 do {
	private _candidate = (selectRandom _players) getPos [DUO_aircraftSpawnDistance + 50 + random 1000, random 360];
	_candidate set [2, 0];
	_candidate params ["_east", "_north"];
	private _isOnMap = _east > 0 && _north > 0 && _east < worldSize && _north < worldSize;
	if (_isOnMap && {[_candidate] call _isFarFromPlayers}) exitWith {
		_nearbyPosition = _candidate;
	};
};
if (_nearbyPosition isNotEqualTo []) exitWith {_nearbyPosition};

private _edgePositions = [
	[0, 0, 0],
	[worldSize, 0, 0],
	[0, worldSize, 0],
	[worldSize, worldSize, 0]
] select {
	[_x] call _isFarFromPlayers
};
selectRandom _edgePositions
