/* A vehicle was lost. That buys the players a long time without that kind of support. Whoever got out
   alive carries on as a squad. */
params ["_support"];

private _supportAvailableAt = (_support get "headquarters") get "supportAvailableAt";
_supportAvailableAt set [_support get "type", time + DUO_supportLossCooldown];
_support set ["isFinished", true];

{
	if (!isNull _x) then {
		[_x, "TRACK", _support get "contactId"] call DUO_fnc_releaseToCommander;
	};
} forEach [_support get "passengers", _support get "group"];
