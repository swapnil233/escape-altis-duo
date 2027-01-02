// The way out: endings, and being picked up by helicopter, boat and car. Endings are recorded, not shown.
DUO_test_endings = [];
A3E_fnc_endMissionServer = {
	DUO_test_endings pushBack _this;
};
call compile preprocessFileLineNumbers "Tests\prepare_player.sqf";

// --- Winning with a war crime record ---
A3E_Warcrime_Score = 2500;
a3e_var_Escape_MissionComplete = true;
sleep 9;
(format ["escaped with a war crime record: endings=%1", DUO_test_endings]) call DUO_test_note;

private _runExtraction = {
	params ["_name", "_type", "_markerNumber", "_pickUpPosition", "_callExtraction"];
	A3E_Warcrime_Score = 0;
	DUO_test_endings = [];
	A3E_EvacHeli1 = nil;
	A3E_Task_Exfil_Complete = false;
	call A3E_fnc_missionFlow;
	player setPosATL _pickUpPosition;
	sleep 1;
	setAccTime 4;
	private _calledAt = time;
	call _callExtraction;
	waitUntil {sleep 1; !isNil "A3E_EvacHeli1" || {time - _calledAt > 20}};
	if (isNil "A3E_EvacHeli1") exitWith {
		(format ["%1: nothing came", _name]) call DUO_test_note;
	};
	private _vehicle = A3E_EvacHeli1;
	(format ["%1: %2, %3 and %4 are coming from %5 m", _name, typeOf _vehicle, typeOf A3E_EvacHeli2, typeOf A3E_EvacHeli3, round (_vehicle distance2D _pickUpPosition)]) call DUO_test_note;
	private _hasArrived = {
		(_vehicle getVariable ["State", ""]) == "WaitForPlayers" && {isTouchingGround _vehicle || {surfaceIsWater _pickUpPosition}}
	};
	waitUntil {
		sleep 1;
		call _hasArrived || {!alive _vehicle} || {time - _calledAt > 320}
	};
	(format ["%1: state=%2 after %3 s, %4 m from the marker, height %5 m, speed %6", _name, _vehicle getVariable ["State", ""], round (time - _calledAt), round (_vehicle distance2D _pickUpPosition), round ((getPos _vehicle) # 2), round speed _vehicle]) call DUO_test_note;
	// Boarding one that never came would still count as a win
	if (call _hasArrived) then {
		private _boardedAt = time;
		private _positionBefore = getPosATL _vehicle;
		player moveInAny _vehicle;
		waitUntil {sleep 1; DUO_test_endings isNotEqualTo [] || {time - _boardedAt > 90}};
		(format ["%1: on board=%2, task done=%3, endings=%4 after %5 s, carried the player %6 m", _name, !isNull objectParent player, A3E_Task_Exfil_Complete, DUO_test_endings, round (time - _boardedAt), round (_vehicle distance2D _positionBefore)]) call DUO_test_note;
		sleep 45;
		(format ["%1: %2 s later: %3 m away, height %4 m, speed %5, engine on=%6, fuel=%7", _name, round (time - _boardedAt), round (_vehicle distance2D _positionBefore), round ((getPos _vehicle) # 2), round speed _vehicle, isEngineOn _vehicle, (fuel _vehicle) toFixed 1]) call DUO_test_note;
	} else {
		(format ["%1: FAILED, it never arrived, so nobody boards", _name]) call DUO_test_note;
	};
	setAccTime 1;
	moveOut player;
	{
		private _spentVehicle = _x;
		deleteVehicleCrew _spentVehicle;
		deleteVehicle _spentVehicle;
	} forEach [A3E_EvacHeli1, A3E_EvacHeli2, A3E_EvacHeli3];
	sleep 2;
};
private _addMarkers = {
	params ["_prefix", "_pickUpPosition", "_secondPosition", "_spawnPosition"];
	createMarker [_prefix + "Pos1", _pickUpPosition];
	createMarker [_prefix + "Pos1_1", _secondPosition];
	createMarker [_prefix + "SpawnPos1", _spawnPosition];
};
private _callWithSmoke = {
	params ["_type"];
	[1, _type, [objNull, player, 5, "", "", "", "SmokeShell"]] call A3E_fnc_firedNearExtraction;
};

// --- Helicopters, called with a real smoke grenade at a place chosen by the mission ---
[[0, 0, 0], 1] call A3E_fnc_SelectExtractionZone;
private _chosenZone = (A3E_ExtractionPositions select {_x # 3}) # 0;
(format ["extraction zones=%1, chosen number=%2 type=%3, map marker type=%4", count A3E_ExtractionPositions, _chosenZone # 0, _chosenZone # 5, markerType (_chosenZone # 4)]) call DUO_test_note;
["helicopters", _chosenZone # 5, _chosenZone # 0, _chosenZone # 1, {
	player addMagazine "SmokeShell";
	sleep 4;
	[player, "SmokeShellMuzzle"] call BIS_fnc_fire;
	sleep 6;
	(format ["smoke grenade thrown=%1, helicopters called by it=%2", !("SmokeShell" in magazines player), !isNil "A3E_EvacHeli1"]) call DUO_test_note;
	if (isNil "A3E_EvacHeli1") then {
		[_chosenZone # 5] call _callWithSmoke;
	};
}] call _runExtraction;

// --- Boats and cars have no markers on Altis, so the test adds its own ---
private _seaPosition = [[[1000, 1000, 0]], 700, 1] call DUO_test_findPlace;
// The boats leave the way they came, for 2500 m
private _openDirections = [0, 45, 90, 135, 180, 225, 270, 315] select {
	private _direction = _x;
	private _blockedIndex = [500, 1000, 1500, 2000, 2500] findIf {
		private _place = _seaPosition getPos [_x, _direction];
		!surfaceIsWater _place || {(_place # 0) min (_place # 1) < 0} || {(_place # 0) max (_place # 1) > worldSize}
	};
	_blockedIndex < 0
};
private _boatStart = _seaPosition getPos [500, _openDirections param [0, 0]];
(format ["boats: pickup at %1, on water=%2 (true), open directions=%3 (at least one)", _seaPosition, surfaceIsWater _seaPosition, _openDirections]) call DUO_test_note;
["A3E_BoatExtraction", _seaPosition, _seaPosition vectorAdd [60, 0, 0], _boatStart] call _addMarkers;
A3E_ExtractionPositions pushBack [1, _seaPosition, true, true, "", "sea"];
["boats", "sea", 1, _seaPosition, {["sea"] call _callWithSmoke}] call _runExtraction;

private _roads = ([14000, 16500, 0] nearRoads 600) select {
	count (roadsConnectedTo _x) == 2
};
private _roadPosition = getPosATL (_roads # 0);
private _carStart = getPosATL (([_roads, [], {abs ((_x distance2D _roadPosition) - 400)}, "ASCEND"] call BIS_fnc_sortBy) # 0);
["A3E_CarExtraction", _roadPosition, _roadPosition vectorAdd [15, 0, 0], _carStart] call _addMarkers;
A3E_ExtractionPositions pushBack [1, _roadPosition, true, true, "", "land"];
["cars", "land", 1, _roadPosition, {["land"] call _callWithSmoke}] call _runExtraction;
"scenario finished" call DUO_test_note;
