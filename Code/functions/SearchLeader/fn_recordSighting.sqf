/* A report about a player has come through. The headquarters of whoever sent it now knows the position. */
params ["_reporter", "_reported"];

// Escape Duo: look up the vehicle, or players in vehicles are reported at a bogus position (upstream #146)
private _knowledge = _reporter targetKnowledge (vehicle _reported);
private _seenAt = _knowledge # 6;
private _error = _knowledge # 5;
if (_seenAt isEqualTo [0, 0, 0]) then {
	_error = 60;
	// Only roughly, because nobody is ever told where the players really are
	_seenAt = _reported getPos [random _error, random 360];
};

private _headquarters = [side group _reporter] call DUO_fnc_findHeadquarters;
[_headquarters, _seenAt, _error] call A3E_fnc_createKnownPosition;
[_headquarters, _seenAt, (_error max 8) min 150, "SIGHT"] call DUO_fnc_reportContact;
[_headquarters] spawn {
	params ["_headquarters"];
	sleep 60;
	[_headquarters] call A3E_fnc_PlayerDetection;
};
