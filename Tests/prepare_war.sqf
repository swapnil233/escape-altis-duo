// Shared by the tests of the war-torn mode, edges.sqf and boats.sqf: a hidden player, good weather, and only the squads that the test makes.
call compile preprocessFileLineNumbers "Tests\prepare_player.sqf";

// Without a lobby, Arma fills the other slots with soldiers who would join in
{
	if (!isPlayer _x) then {
		deleteVehicle _x;
	};
} forEach units group player;

// No attacks or patrols that the test did not order
DUO_fnc_canSpawnPatrol = {false};
DUO_test_clearArea = {
	{
		if ((side _x) in DUO_enemySides && {((leader _x) distance2D player) < 2500}) then {
			{
				deleteVehicle vehicle _x;
				deleteVehicle _x;
			} forEach units _x;
		};
	} forEach allGroups;
	{
		_x set ["contacts", []];
		_x set ["alert", 0];
		_x set ["nextAttack", time + 10000];
		_x set ["nextSupport", time + 10000];
	} forEach DUO_headquarters;
	DUO_bodies = [];
	DUO_battles = [];
	sleep 1;
};
DUO_test_describeHeadquarters = {
	(DUO_headquarters apply {
		format ["%1 alert=%2 contacts=%3", (_x get "sides") # 0, round (_x get "alert"), count (_x get "contacts")]
	}) joinString ", "
};
DUO_test_spawnSquad = {
	params ["_side", "_position", "_count"];
	[_position, _side, _count] call A3E_fnc_spawnPatrol
};
// A place with a clear view to two others, in opposite directions. Hangars and hills would hide the squads from each other
DUO_test_findClearPlace = {
	params ["_distance"];
	private _canSee = {
		params ["_from", "_to"];
		([objNull, "VIEW"] checkVisibility [(AGLToASL _from) vectorAdd [0, 0, 1.5], (AGLToASL _to) vectorAdd [0, 0, 1.5]]) > 0.9
	};
	private _places = [];
	while {_places isEqualTo []} do {
		private _centre = [14470, 15600, 0] getPos [random 1200, random 360];
		private _direction = random 360;
		private _ends = [_centre getPos [_distance, _direction], _centre getPos [_distance, _direction + 180]];
		{
			_x set [2, 0];
		} forEach ([_centre] + _ends);
		_ends params ["_firstEnd", "_secondEnd"];
		private _isDry = ([_centre] + _ends) findIf {surfaceIsWater _x} < 0;
		if (_isDry && {[_centre, _firstEnd] call _canSee} && {[_centre, _secondEnd] call _canSee} && {[_firstEnd, _secondEnd] call _canSee}) then {
			_places = [_centre, _firstEnd, _secondEnd];
		};
	};
	_places
};
setDate [2035, 6, 24, 12, 0];
0 setFog 0;
0 setOvercast 0.2;
forceWeatherChange;
player setPosATL [14470, 15600, 0];
