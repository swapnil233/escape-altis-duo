// Starts the escape and hides the player, so that only the test decides what happens.
waitUntil {!isNil "DUO_enabled" && {!isNull player}};
waitUntil {sleep 0.5; player getVariable ["A3E_PlayerInitializedServer", false]};
sleep 3;
A3E_EscapeHasStarted = true;
// The mission makes everybody visible half a second after the escape starts
sleep 2;
player allowDamage false;
player setCaptive true;

// How much of a circle is water, from 0 to 1
DUO_test_waterShare = {
	params ["_centre", "_radius"];
	private _points = [_centre];
	for "_direction" from 0 to 345 step 15 do {
		{
			_points pushBack (_centre getPos [_radius * _x, _direction]);
		} forEach [0.25, 0.5, 0.75, 1];
	};
	({surfaceIsWater _x} count _points) / (count _points)
};
// A place with only water (1) or only land (0) around it: one of the given places, or else any on the map.
// Returns [] if there is none
DUO_test_findPlace = {
	params ["_suggestedPlaces", "_radius", "_wantedWaterShare"];
	private _result = [];
	private _tries = 0;
	while {_result isEqualTo [] && _tries < 2000} do {
		private _place = [_radius + random (worldSize - 2 * _radius), _radius + random (worldSize - 2 * _radius), 0];
		if (_tries < count _suggestedPlaces) then {
			_place = _suggestedPlaces # _tries;
		};
		if (([_place, _radius] call DUO_test_waterShare) == _wantedWaterShare) then {
			_result = _place;
		};
		_tries = _tries + 1;
	};
	_result
};
