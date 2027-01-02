/* Guards around the prison, and a few weapons for the players in the backpack inside. Returns the groups. */
params ["_startPosition", "_backpack"];

private _guardCount = [-1, -1, 3, 8] call A3E_fnc_getDynamicSquadSize;
for "_weaponNumber" from 1 to _guardCount do {
	(selectRandom a3e_arr_PrisonBackpackWeapons) params ["_weapon", "_magazine"];
	_backpack addWeaponCargoGlobal [_weapon, 1];
	_backpack addMagazineCargoGlobal [_magazine, 3];
};

private _guardArea = createMarker ["drn_guardAreaMarker", _startPosition];
_guardArea setMarkerShape "ELLIPSE";
_guardArea setMarkerSize [50, 50];
_guardArea setMarkerAlpha ([0, 0.5] select A3E_Debug);

private _takeEquipment = {
	params ["_guard"];
	private _mapItems = missionNamespace getVariable ["A3E_MapItemsUsedInMission", ["ItemMap"]];
	private _removedItems = missionNamespace getVariable ["A3E_ItemsToBeRemoved", []];
	{
		_guard unlinkItem _x;
	} forEach (_mapItems + _removedItems + ["ItemCompass", "ItemGPS"]);
	removeBackpackGlobal _guard;
	// This removes every kind of hand grenade, those of RHS too
	_guard removeMagazines "Handgrenade";
	_guard setVehicleAmmo (0.3 + random 0.7);
	if (random 100 < 80) then {
		removeAllPrimaryWeaponItems _guard;
	};
	if (ACE_MedicalServer) then {
		_guard addItem "ACE_epinephrine";
	};

	private _nightVision = [_guard] call A3E_fnc_findNightVision;
	private _mayKeepNightVision = A3E_Param_NoNightvision == 0
		&& {missionNamespace getVariable ["A3E_Var_AllowVanillaNightVision", true]}
		&& {random 100 <= 20};
	if (_nightVision != "" && !_mayKeepNightVision) then {
		_guard unlinkItem _nightVision;
		_guard removeItem _nightVision;
	};
};

private _guardGroups = [];
for "_guardNumber" from 1 to _guardCount do {
	// They walk in pairs
	if (_guardNumber % 2 == 1) then {
		private _group = createGroup A3E_VAR_Side_Ind;
		_group setFormDir (random 360);
		_guardGroups pushBack _group;
	};
	private _position = _startPosition getPos [10 + random 40, random 360];
	private _group = _guardGroups # (count _guardGroups - 1);
	private _guard = _group createUnit [selectRandom a3e_arr_Escape_StartPositionGuardTypes, _position, [], 0, "FORM"];
	_guard setUnitRank "CAPTAIN";
	[_guard] call DUO_fnc_setSoldierSkill;
	[_guard] call _takeEquipment;
};
{
	[_x, _guardArea] spawn A3E_fnc_Patrol;
} forEach _guardGroups;
_guardGroups
