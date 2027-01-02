/* The drop aircraft's turn: fly in, drop the squad, wait until it has landed, go home. */
params ["_support"];

private _aircraft = _support get "vehicle";
private _passengers = _support get "passengers";
if ([_aircraft] call DUO_fnc_isAircraftLost) exitWith {
	[_support] call DUO_fnc_writeOff;
};

switch (_support get "state") do {
	case "INBOUND": {
		private _isOverTarget = (_aircraft distance2D (_support get "destination")) < 300;
		// Shot up on the way, or held up for too long. Without this the squad would wait inside for ever
		private _isStranded = !canMove _aircraft || {time > (_support get "searchUntil")};
		if (_isOverTarget || _isStranded) then {
			_support set ["state", "DROPPING"];
			_support set ["landedBy", time + 90];
			private _isLanding = !canMove _aircraft && {((getPosATL _aircraft) # 2) < 50};
			if (_isLanding) then {
				[_aircraft, _passengers] call DUO_fnc_unload;
			} else {
				[_aircraft, _passengers] spawn DUO_fnc_dropSquad;
			};
		};
	};
	case "DROPPING": {
		private _stillInTheAir = (units _passengers) findIf {
			alive _x && {!isNull objectParent _x || {!isTouchingGround _x}}
		};
		if (_stillInTheAir < 0 || {time > (_support get "landedBy")}) then {
			[_passengers, "CUTOFF", _support get "contactId"] call DUO_fnc_releaseToCommander;
			_support set ["passengers", grpNull];
			[_support] call DUO_fnc_sendHome;
		};
	};
	case "LEAVING": {
		[_support] call DUO_fnc_removeWhenFar;
	};
};
