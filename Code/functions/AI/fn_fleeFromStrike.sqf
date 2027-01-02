/* Squads and military traffic of the given sides run from a place that their own mortars or jets are
   about to hit. Crews of guns stay, and support takes its orders from functions/Support. */
params ["_strikePosition", "_sides"];

private _endangeredGroups = allGroups select {
	private _leader = leader _x;
	private _isSquad = isNull objectParent _leader && {!(_x getVariable ["DUO_exempt", false])};
	private _isTraffic = ([_x] call A3E_fnc_GetTaskState) == "VEHICLEPATROL";
	private _isFallingBack = (_x getVariable ["DUO_fallBackUntil", 0]) > 0;

	(side _x) in _sides
	&& {!isNull _leader}
	&& {_isSquad || _isTraffic}
	&& {!_isFallingBack}
	&& {(_leader distance2D _strikePosition) < a3e_var_artillery_fleeingDistance}
};
{
	private _leaderPosition = getPosATL leader _x;
	private _refuge = [_leaderPosition, 2 * a3e_var_artillery_fleeingDistance, _strikePosition getDir _leaderPosition] call DUO_fnc_findLandPosition;
	[_x, _refuge] call A3E_fnc_Flee;
} forEach _endangeredGroups;
