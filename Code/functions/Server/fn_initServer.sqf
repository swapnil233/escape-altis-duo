/* Sets up the mission on the server: settings, sides, weather, the prison, every place on the map,
   the enemy, and the scripts that keep the world alive. */
if (!isServer) exitWith {};

call A3E_fnc_parameterInit;
call compile preprocessFileLineNumbers "Island\PatrolBoatMarkers.sqf";

// --- Debug ---
A3E_Debug = A3E_Param_Debug != 0 || {missionNamespace getVariable ["a3e_debug_overwrite", false]} || {is3DENPreview};
publicVariable "A3E_Debug";
if (is3DENPreview) then {
	{
		if (!isPlayer _x) then {
			[_x] joinSilent grpNull;
			deleteVehicle _x;
		};
	} forEach units group player;
};

// --- Revive ---
AT_Revive_Camera = A3E_Param_ReviveView;
ACE_MedicalServer = isClass (configFile >> "CfgPatches" >> "ACE_Medical");
publicVariable "ACE_MedicalServer";

[] spawn A3E_fnc_LoadStatistics;

// --- Units and building templates of this version ---
[A3E_Param_EnemyFrequency] call compile preprocessFileLineNumbers "Units\UnitClasses.sqf";
call A3E_fnc_loadLocalClasses;
call A3E_fnc_loadTemplates;
// The prison is built on every machine, and its flag needs this texture
publicVariable "A3E_VAR_Flag_Ind";

// --- Sides ---
createCenter A3E_VAR_Side_Opfor;
createCenter A3E_VAR_Side_Ind;
createCenter civilian;
private _setRelation = {
	params ["_firstSide", "_secondSide", "_friendship"];
	_firstSide setFriend [_secondSide, _friendship];
	_secondSide setFriend [_firstSide, _friendship];
};
[A3E_VAR_Side_Blufor, A3E_VAR_Side_Ind, 0] call _setRelation;
[A3E_VAR_Side_Blufor, A3E_VAR_Side_Opfor, 0] call _setRelation;
private _areEnemiesAllied = A3E_Param_War_Torn == 0;
[A3E_VAR_Side_Opfor, A3E_VAR_Side_Ind, parseNumber _areEnemiesAllied] call _setRelation;

[] spawn A3E_fnc_weather;
call A3E_fnc_setTimeOfDay;

missionNamespace setVariable ["a3e_var_Escape_AllPlayersDead", false, true];
missionNamespace setVariable ["a3e_var_Escape_MissionComplete", false, true];

// --- Prison, outside the areas that the map excludes ---
if (isNil "A3E_ExclusionZones") then {
	A3E_ExclusionZones = allMapMarkers select {
		"A3E_ExclusionZone" in _x && {_x != "A3E_ExclusionZone_"}
	};
	if (!A3E_Debug) then {
		{
			_x setMarkerAlpha 0;
		} forEach A3E_ExclusionZones;
	};
};
if (isNil "A3E_ClearedPositionDistance") then {
	A3E_ClearedPositionDistance = 500;
};
A3E_StartPos = [] call A3E_fnc_findFlatArea;
while {A3E_ExclusionZones findIf {A3E_StartPos inArea _x} >= 0} do {
	A3E_StartPos = [] call A3E_fnc_findFlatArea;
};
publicVariable "A3E_StartPos";
A3E_Var_ClearedPositions = [A3E_StartPos, getMarkerPos "drn_insurgentAirfieldMarker"];
private _backpack = call A3E_fnc_createStartpos;

// On a server that keeps running this can take a long time
waitUntil {
	uiSleep 1;
	(call A3E_fnc_GetPlayers) isNotEqualTo []
};

// --- Places and enemies ---
// Goes first, because the gunners of the places need the skill levels from duo_config.sqf
call DUO_fnc_init;
[] spawn {
	call A3E_fnc_createComCenters;
	call A3E_fnc_createMotorPools;
	call A3E_fnc_createAmmoDepots;
	call A3E_fnc_createMortarSites;
	call A3E_fnc_createCrashSites;
};
call A3E_fnc_SearchLeaderInit;
[] spawn A3E_fnc_initVillages;
call A3E_fnc_initTraps;

private _guardGroups = [A3E_StartPos, _backpack] call A3E_fnc_createPrisonGuards;
[_guardGroups] call A3E_fnc_watchEscapeStart;

// --- Scripts that run every few seconds ---
["A3E_fnc_RoadBlocks"] call A3E_fnc_Chronos_Register;
["A3E_fnc_AmbientPatrols"] call A3E_fnc_Chronos_Register;
["A3E_fnc_MilitaryTraffic"] call A3E_fnc_Chronos_Register;
["A3E_fnc_CivilianCommuters"] call A3E_fnc_Chronos_Register;
["DUO_fnc_patrolBoats"] call A3E_fnc_Chronos_Register;
["A3E_fnc_TrackGroup_Update"] call A3E_fnc_Chronos_Register;

// War crimes are forgotten slowly, but never completely
[] spawn {
	while {true} do {
		sleep 60;
		private _score = missionNamespace getVariable ["A3E_Warcrime_Score", 0];
		if (_score > 500) then {
			missionNamespace setVariable ["A3E_Warcrime_Score", _score - 50];
		};
	};
};
