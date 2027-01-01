/* Deletes a leaving vehicle and its crew, but never where a player could see it happen. */
params ["_support"];

private _vehicle = _support get "vehicle";
private _group = _support get "group";
private _isAbandoned = ((crew _vehicle) findIf {alive _x}) < 0;
if (_isAbandoned) exitWith {
	// Nobody is left to drive it home, so the players may keep it. Without the crew on the list of
	// roaming squads, nothing would ever tell them what to do or delete them
	if (!isNull _group) then {
		[_group, "TRACK", _support get "contactId"] call DUO_fnc_releaseToCommander;
	};
	_support set ["isFinished", true];
};

private _removalDistance = DUO_vehicleRemovalDistance;
if (_vehicle isKindOf "Air") then {
	_removalDistance = DUO_aircraftRemovalDistance;
};
private _playerNearby = (call A3E_fnc_GetPlayers) findIf {
	(_x distance2D _vehicle) < _removalDistance
};
if (_playerNearby >= 0) exitWith {};

deleteVehicleCrew _vehicle;
deleteVehicle _vehicle;
{
	deleteVehicle _x;
} forEach units _group;
deleteGroup _group;
_support set ["isFinished", true];
