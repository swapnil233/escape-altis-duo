/* The types in a list that a headquarters can call for. In the war-torn mode these are only the
   vehicles of its own army, because some lists mix both. */
params ["_headquarters", "_types"];

if (!DUO_isWarTorn) exitWith {_types};
private _sides = _headquarters get "sides";
_types select {
	([_x] call DUO_fnc_sideOfType) in _sides
}
