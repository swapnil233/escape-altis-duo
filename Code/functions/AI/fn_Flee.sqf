/* A squad runs somewhere and goes back to its routine afterwards. For DUO_strikeFleeTime it neither
   fights nor hunts on its way. */
params ["_group", "_position"];

private _nextSteps = createHashMapFromArray [
	["VEHICLEPATROL", "A3E_fnc_MilitaryTrafficPatrol"],
	["GUARD", "A3E_fnc_Guard"]
];
private _nextStep = _nextSteps getOrDefault [[_group] call A3E_fnc_GetTaskState, "A3E_fnc_Patrol"];

[_group, "FLEE"] call A3E_fnc_SetTaskState;
_group setVariable ["DUO_fleeUntil", time + DUO_strikeFleeTime];
// Hunters plan anew afterwards, and a squad that meets the players then drops this order
_group setVariable ["DUO_moveUntil", 0];
_group setVariable ["DUO_holding", false];
[_group, _position, "MOVE", "LINE", "FULL", "AWARE", format ["[group this] spawn %1", _nextStep]] call A3E_fnc_move;
