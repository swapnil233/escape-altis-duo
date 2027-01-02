/* The routine flight's turn: reach the passing point, then go home. */
params ["_support"];

private _aircraft = _support get "vehicle";
if ([_aircraft] call DUO_fnc_isAircraftLost) exitWith {
	private _group = _support get "group";
	if (!isNull _group) then {
		[_group, "TRACK", -1] call DUO_fnc_releaseToCommander;
	};
	_support set ["isFinished", true];
};
if ((_support get "state") == "LEAVING") exitWith {
	[_support] call DUO_fnc_removeWhenFar;
};

[_aircraft, _support get "group"] call DUO_fnc_lookForPlayers;
private _hasPassed = (_aircraft distance2D (_support get "destination")) < 400;
if (_hasPassed || {time > (_support get "searchUntil")}) then {
	[_support] call DUO_fnc_sendHome;
};
