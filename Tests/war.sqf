// War-torn mode: the two enemy armies keep what they know to themselves, and each calls its own support.
call compile preprocessFileLineNumbers "Tests\prepare_war.sqf";
DUO_headquarters params ["_mainHeadquarters", "_localHeadquarters"];
private _main = A3E_VAR_Side_Opfor;
private _local = A3E_VAR_Side_Ind;

setAccTime 3;
(format ["war=%1, headquarters=%2, friendship %3/%4", DUO_isWarTorn, count DUO_headquarters, _main getFriend _local, _local getFriend _main]) call DUO_test_note;

waitUntil {sleep 1; !isNil "A3E_Zones" && {count A3E_Zones > 305}};
private _checkedPlaces = 0;
private _mixedPlaces = [];
{
	private _zone = _x;
	if ((_zone get "type") in ["MORTAR", "MOTORPOOL", "AMMODEPOT", "COMCENTER"]) then {
		_checkedPlaces = _checkedPlaces + 1;
		{
			if (!isNull gunner _x && {(side group gunner _x) != (_zone get "side")}) then {
				_mixedPlaces pushBack format ["%1 %2 has a %3 gunner", _zone get "side", _zone get "type", side group gunner _x];
			};
		} forEach ((getMarkerPos (_zone get "marker")) nearEntities [["StaticWeapon"], 90]);
	};
} forEach A3E_Zones;
private _mortarSides = a3e_var_artillery_units apply {
	side group gunner _x
};
(format ["%1 places checked, guns on the wrong side: %2, mortars: %3", _checkedPlaces, _mixedPlaces, _mortarSides]) call DUO_test_note;

// A sighting by one army only moves that army
call DUO_test_clearArea;
private _localSquad = [_local, [14900, 15600, 0], 5] call DUO_test_spawnSquad;
private _mainSquad = [_main, [14470, 14900, 0], 5] call DUO_test_spawnSquad;
{
	[_x] call A3E_fnc_Patrol;
} forEach [_localSquad, _mainSquad];
[_localHeadquarters, getPosATL player, 30, "SIGHT"] call DUO_fnc_reportContact;
sleep 22;
(format ["seen by the local army: %1. Roles: local=%2, main=%3", call DUO_test_describeHeadquarters, _localSquad getVariable ["DUO_role", ""], _mainSquad getVariable ["DUO_role", ""]]) call DUO_test_note;

// Bodies: their own war explains them, the players' work does not
private _findBody = {
	params ["_killerSide", "_isBattleNearby"];
	call DUO_test_clearArea;
	private _finders = [_local, [14470, 16600, 0], 4] call DUO_test_spawnSquad;
	private _victims = [_local, [14470, 16700, 0], 1] call DUO_test_spawnSquad;
	private _killer = player;
	private _rivals = grpNull;
	if (_killerSide != side group player) then {
		_rivals = [_killerSide, [12500, 16620, 0], 1] call DUO_test_spawnSquad;
		_killer = leader _rivals;
	};
	sleep 2;
	private _victim = leader _victims;
	_victim setPosATL ((getPosATL leader _finders) vectorAdd [0, 12, 0]);
	if (_isBattleNearby) then {
		[getPosATL _victim] call DUO_fnc_noteBattle;
	};
	_victim setDamage [1, true, _killer, _killer];
	sleep 24;
	{
		deleteVehicle _x;
	} forEach units _rivals;
};
[_main, false] call _findBody;
(format ["body after their own fight: %1", call DUO_test_describeHeadquarters]) call DUO_test_note;
[side group player, false] call _findBody;
(format ["body left by a player: %1", call DUO_test_describeHeadquarters]) call DUO_test_note;
[side group player, true] call _findBody;
(format ["body left by a player in the middle of a battle: %1", call DUO_test_describeHeadquarters]) call DUO_test_note;

// Noise: every army that hears it reports it to its own headquarters
private _makeNoise = {
	params ["_isBattleNearby"];
	call DUO_test_clearArea;
	[_local, [14470, 15900, 0], 4] call DUO_test_spawnSquad;
	[_main, [14470, 15200, 0], 4] call DUO_test_spawnSquad;
	// They would fight each other before the radio is done
	{
		_x disableAI "TARGET";
		_x disableAI "AUTOTARGET";
		_x setCaptive true;
	} forEach (allUnits select {(side group _x) in DUO_enemySides && {(_x distance2D player) < 600}});
	if (_isBattleNearby) then {
		[getPosATL player] call DUO_fnc_noteBattle;
	};
	[getPosATL player, 650] call DUO_fnc_reactToNoise;
	sleep (DUO_radioDelay + 4);
};
[false] call _makeNoise;
(format ["shot heard by both armies: %1", call DUO_test_describeHeadquarters]) call DUO_test_note;
[true] call _makeNoise;
(format ["shot in the middle of a battle: %1", call DUO_test_describeHeadquarters]) call DUO_test_note;

// Support belongs to the army that calls it. Armour and attack helicopters normally have to wait
DUO_fnc_isArmourAllowed = {true};
DUO_fnc_isGunshipAllowed = {true};
// East of the airfield is the sea, and no airdrop goes there
player setPosATL ([[[14470, 16900, 0]], 700, 0] call DUO_test_findPlace);
{
	private _headquarters = _x;
	call DUO_test_clearArea;
	[_headquarters, getPosATL player, 30, "SIGHT"] call DUO_fnc_reportContact;
	private _contact = (_headquarters get "contacts") # 0;
	_contact set ["velocity", [1.5, 0, 0]];
	private _sent = [];
	{
		_x params ["_type"];
		_contact set ["time", time];
		_contact set ["sightedAt", time];
		if ([_headquarters, _type, _contact] call DUO_fnc_isSupportPossible) then {
			[_headquarters, _type] call DUO_fnc_callSupport;
			private _sentSupport = DUO_support select {
				(_x get "type") == _type && {!(_x get "isFinished")}
			};
			private _support = _sentSupport param [(count _sentSupport - 1) max 0, createHashMap];
			private _vehicle = _support getOrDefault ["vehicle", objNull];
			if (isNull _vehicle) then {
				(format ["%1 of %2: FAILED, nothing was sent", _type, (_headquarters get "sides") # 0]) call DUO_test_note;
			};
			private _crewSides = [];
			{
				_crewSides pushBackUnique side group _x;
			} forEach crew _vehicle;
			private _reportsToOwn = ((_support getOrDefault ["headquarters", createHashMap]) getOrDefault ["id", -1]) == (_headquarters get "id");
			_sent pushBack format ["%1 %2 crew=%3 own=%4", _type, typeOf _vehicle, _crewSides, _reportsToOwn];
			deleteVehicleCrew _vehicle;
			deleteVehicle _vehicle;
		} else {
			_sent pushBack (_type + " not available");
		};
	} forEach DUO_supportTypes;
	DUO_support = [];
	(format ["support of %1: %2", (_headquarters get "sides") # 0, _sent]) call DUO_test_note;
} forEach DUO_headquarters;

// Mortars and jets
private _strikes = DUO_headquarters apply {
	private _headquarters = _x;
	private _jetTypes = [_headquarters, a3e_arr_CASplane] call DUO_fnc_ownVehicleTypes;
	private _ownMortars = a3e_var_artillery_units select {
		(side group gunner _x) in (_headquarters get "sides")
	};
	private _canFire = false;
	if (_ownMortars isNotEqualTo []) then {
		_canFire = [_headquarters, (_ownMortars # 0) getPos [900, 0]] call A3E_fnc_FireArtillery;
	};
	format ["%1: %2 mortars, fired=%3, %4 types of jet", (_headquarters get "sides") # 0, count _ownMortars, _canFire, count _jetTypes]
};
(format ["strikes: %1", _strikes]) call DUO_test_note;
"scenario finished" call DUO_test_note;
