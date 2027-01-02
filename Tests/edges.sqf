// Cases that are easy to miss: orders that cut each other short, the coast, aircraft, and players who
// go down at the wrong moment. Most lines say what to expect.
call compile preprocessFileLineNumbers "Tests\prepare_war.sqf";
waitUntil {sleep 1; (!isNil "A3E_Zones" && {count A3E_Zones > 305}) || {time > 90}};
private _side = A3E_VAR_Side_Opfor;
private _airfield = getPosATL player;
private _farOutAtSea = [[[1000, 1000, 0]], 700, 1] call DUO_test_findPlace;
// The sea is close to the airfield, so what needs land all around happens here
private _inland = [[[14470, 16900, 0]], 700, 0] call DUO_test_findPlace;
(format ["open sea at %1, inland at %2", _farOutAtSea, _inland]) call DUO_test_note;

// --- Everybody aims as the lobby setting says ---
private _noteAccuracy = {
	params ["_label", "_soldiers"];
	private _accuracies = [0] + (_soldiers apply {_x skill "aimingAccuracy"});
	private _highestAllowed = 1.15 * ((DUO_skillLevels # A3E_Param_EnemySkill) # 0);
	(format ["%1: %2 of them, highest accuracy=%3 (at most %4)", _label, count _soldiers, (selectMax _accuracies) toFixed 2, _highestAllowed toFixed 2]) call DUO_test_note;
};
private _enemies = allUnits select {
	(side group _x) in DUO_enemySides
};
["prison guards", _enemies select {(_x distance2D A3E_StartPos) < 150}] call _noteAccuracy;
["gunners of fixed guns", _enemies select {(objectParent _x) isKindOf "StaticWeapon"}] call _noteAccuracy;

// --- Where aircraft come from while players are at the airfield ---
private _base = call DUO_fnc_findAircraftBase;
(format ["aircraft start %1 m from a player at the airfield (3000 to 4100)", round (_base distance2D player)]) call DUO_test_note;

// --- Finding a body does not pull the hunters off a better trail ---
call DUO_test_clearArea;
[DUO_test_headquarters, _airfield, 10, "SIGHT"] call DUO_fnc_reportContact;
private _contact = (DUO_test_headquarters get "contacts") # 0;
_contact set ["time", time - 30];
private _alertBefore = DUO_test_headquarters get "alert";
[DUO_test_headquarters, _airfield getPos [200, 0], 160, "BODY"] call DUO_fnc_reportContact;
(format ["body 200 m from a sighting: trail moved %1 m (0), contacts=%2 (1), alert %3 -> %4 (higher)", round ((_contact get "position") distance2D _airfield), count (DUO_test_headquarters get "contacts"), round _alertBefore, round (DUO_test_headquarters get "alert")]) call DUO_test_note;

// --- A vehicle stuck on its way home does not keep other support away ---
private _chosenSupport = [];
isNil {
	private _supportBefore = DUO_support;
	_contact set ["sightedAt", time];
	DUO_test_headquarters set ["alert", 100];
	DUO_test_headquarters set ["nextSupport", 0];
	{
		DUO_support = [createHashMapFromArray [["isRoutine", false], ["state", _x]]];
		_chosenSupport pushBack ([DUO_test_headquarters] call DUO_fnc_chooseSupport);
	} forEach ["LEAVING", "SEARCHING"];
	DUO_support = _supportBefore;
	DUO_test_headquarters set ["nextSupport", time + 10000];
};
(format ["support next to a truck that is leaving: '%1' (any kind), next to one that searches: '%2' (none)", _chosenSupport # 0, _chosenSupport # 1]) call DUO_test_note;

// --- Players heading out to sea ---
call DUO_test_clearArea;
private _coastSquad = [_side, _airfield getPos [300, 0], 6] call DUO_test_spawnSquad;
[DUO_test_headquarters, _farOutAtSea, 30, "SIGHT"] call DUO_fnc_reportContact;
private _seaContact = (DUO_test_headquarters get "contacts") # 0;
_seaContact set ["velocity", [-2, 0, 0]];
isNil {
	[_coastSquad, "CUTOFF", _seaContact get "id"] call DUO_fnc_assignRole;
	[_coastSquad, units _coastSquad] call DUO_fnc_hunt;
};
private _wasDropSent = [DUO_test_headquarters, selectRandom a3e_arr_O_transport_heli, _seaContact] call DUO_fnc_sendAirdrop;
private _ordersBefore = _coastSquad getVariable ["A3E_orderNumber", 0];
isNil {
	[_coastSquad, _farOutAtSea] call DUO_fnc_takeFightingPosition;
};
(format ["players at sea: ambush becomes %1 (SWEEP), airdrop sent=%2 (false), squad that sees their boat gets %3 (HOLD), old orders dropped=%4 (true)", _coastSquad getVariable ["DUO_role", ""], _wasDropSent, waypointType [_coastSquad, 1], (_coastSquad getVariable ["A3E_orderNumber", 0]) > _ordersBefore]) call DUO_test_note;

// --- Nobody flanks an aircraft ---
call DUO_test_clearArea;
private _shooters = [_side, _airfield getPos [200, 0], 6] call DUO_test_spawnSquad;
private _targetPosition = _airfield vectorAdd [0, 0, 80];
isNil {
	private _helicopter = createVehicle ["B_Heli_Light_01_F", _targetPosition, [], 0, "FLY"];
	_shooters setVariable ["DUO_flankers", []];
	[_shooters, units _shooters, _helicopter, _targetPosition] call DUO_fnc_fight;
	deleteVehicle _helicopter;
};
(format ["helicopter overhead: tactic=%1 (FIX), flankers=%2 (0)", _shooters getVariable ["DUO_tactic", ""], count (_shooters getVariable ["DUO_flankers", []])]) call DUO_test_note;

// --- Smoke of the enemy does not call the extraction ---
A3E_EvacHeli1 = nil;
[1, "air", [objNull, leader _shooters, 5, "", "", "", "SmokeShell"]] call A3E_fnc_firedNearExtraction;
sleep 3;
(format ["smoke thrown by an enemy: extraction called=%1 (false)", !isNil "A3E_EvacHeli1"]) call DUO_test_note;

// --- A shout does not travel from squad to squad ---
call DUO_test_clearArea;
private _callers = [_side, _airfield getPos [200, 0], 4] call DUO_test_spawnSquad;
private _called = [_side, _airfield getPos [400, 0], 4] call DUO_test_spawnSquad;
private _farAway = [_side, _airfield getPos [600, 0], 4] call DUO_test_spawnSquad;
private _wasCalled = {
	params ["_squad"];
	(_squad getVariable ["DUO_calledUntil", 0]) > time
};
isNil {
	[_callers, player] call DUO_fnc_shoutForHelp;
	[_called, player] call DUO_fnc_shoutForHelp;
};
(format ["shout: squad 200 m away comes=%1 (true), squad 200 m behind it comes too=%2 (false)", [_called] call _wasCalled, [_farAway] call _wasCalled]) call DUO_test_note;

// --- Placed charges are heard when they explode, however late, and not when they are picked up ---
call DUO_test_clearArea;
DUO_test_noises = [];
private _reactToNoise = DUO_fnc_reactToNoise;
DUO_fnc_reactToNoise = {
	DUO_test_noises pushBack _this;
};
private _placeCharge = {
	params ["_place"];
	private _charge = objNull;
	if (isClass (configFile >> "CfgPatches" >> "ace_explosives")) then {
		_charge = [player, _place, 0, "DemoCharge_Remote_Mag", "Command", []] call ace_explosives_fnc_placeExplosive;
	} else {
		_charge = "DemoCharge_Remote_Ammo" createVehicle _place;
		[player, "Put", "", "", "DemoCharge_Remote_Ammo", "", _charge] call DUO_fnc_onFired;
	};
	_charge
};
private _chargePlace = _airfield getPos [80, 90];
private _explodingCharge = [_chargePlace] call _placeCharge;
private _removedCharge = [_airfield getPos [80, 270]] call _placeCharge;
setAccTime 4;
sleep 35;
setAccTime 1;
deleteVehicle _removedCharge;
sleep 1;
private _noisesAfterRemoval = count DUO_test_noises;
triggerAmmo _explodingCharge;
sleep 2;
private _noiseDistance = -1;
if (DUO_test_noises isNotEqualTo []) then {
	_noiseDistance = round (((DUO_test_noises # 0) # 0) distance2D _chargePlace);
};
(format ["charges: heard after one was removed=%1 (0), after the other exploded 35 s later=%2 (1), %3 m from where it lay (about 0)", _noisesAfterRemoval, count DUO_test_noises, _noiseDistance]) call DUO_test_note;

if (isClass (configFile >> "CfgPatches" >> "ace_advanced_throwing")) then {
	DUO_test_noises = [];
	DUO_test_grenade = objNull;
	["ace_throwableThrown", {
		params ["", "_grenade"];
		DUO_test_grenade = _grenade;
	}] call CBA_fnc_addEventHandler;
	player addMagazine "HandGrenade";
	[player] call ace_advanced_throwing_fnc_prepare;
	// ACE puts the grenade into the hand in one of the next frames
	sleep 2;
	private _isInHand = !isNull (player getVariable ["ace_advanced_throwing_activeThrowable", objNull]);
	[player] call ace_advanced_throwing_fnc_throw;
	private _thrownAt = time;
	waitUntil {!isNull DUO_test_grenade || {time - _thrownAt > 3}};
	private _lastPosition = [];
	while {!isNull DUO_test_grenade && {time - _thrownAt < 12}} do {
		_lastPosition = getPosATL DUO_test_grenade;
		sleep 0.05;
	};
	sleep 1;
	if (_isInHand && {_lastPosition isNotEqualTo []}) then {
		private _error = -1;
		if (DUO_test_noises isNotEqualTo []) then {
			_error = round (((DUO_test_noises # 0) # 0) distance2D _lastPosition);
		};
		(format ["grenade thrown with ACE: exploded %1 m from the player (under 60), heard=%2 (1), %3 m from where it exploded (0 to 3, -1 means not heard)", round (_lastPosition distance2D player), count DUO_test_noises, _error]) call DUO_test_note;
	} else {
		(format ["grenade thrown with ACE: NOT TESTED, in the hand=%1, left the hand=%2", _isInHand, _lastPosition isNotEqualTo []]) call DUO_test_note;
	};
};
DUO_fnc_reactToNoise = _reactToNoise;

// --- Squads run from their own strike, and a new report does not send them back ---
call DUO_test_clearArea;
[DUO_test_headquarters, _airfield, 30, "SIGHT"] call DUO_fnc_reportContact;
DUO_test_headquarters set ["alert", 100];
private _hunters = [_side, _airfield getPos [150, 0], 5] call DUO_test_spawnSquad;
[_hunters, "TRACK", ((DUO_test_headquarters get "contacts") # 0) get "id"] call DUO_fnc_assignRole;
private _passengers = [_side, _airfield getPos [200, 90], 3] call DUO_test_spawnSquad;
_passengers setVariable ["DUO_exempt", true];
private _traffic = [_airfield getPos [250, 270], _side] call A3E_fnc_SpawnMilitaryVehicle;
[_traffic] call A3E_fnc_MilitaryTrafficPatrol;
sleep 5;
private _distanceBefore = (leader _hunters) distance2D _airfield;
[_airfield, DUO_enemySides] call A3E_fnc_fleeFromStrike;
private _states = [_hunters, _passengers, _traffic] apply {
	[_x] call A3E_fnc_GetTaskState
};
private _trafficGoesOn = "MilitaryTrafficPatrol" in ((waypointStatements [_traffic, 1]) # 1);
sleep 4;
[DUO_test_headquarters, _airfield, 30, "SIGHT"] call DUO_fnc_reportContact;
setAccTime 4;
sleep 45;
setAccTime 1;
(format ["strike: hunters=%1 (FLEE), squad of a truck=%2 (not FLEE), traffic=%3 (FLEE) and back on the road after=%4 (true)", _states # 0, _states # 1, _states # 2, _trafficGoesOn]) call DUO_test_note;
(format ["strike: hunters ran from %1 m to %2 m (much further), role=%3 (TRACK)", round _distanceBefore, round ((leader _hunters) distance2D _airfield), _hunters getVariable ["DUO_role", ""]]) call DUO_test_note;

// --- A player who goes down while somebody reports him ---
call DUO_test_clearArea;
private _observers = [_side, _airfield getPos [180, 0], 3] call DUO_test_spawnSquad;
// They only use the radio here. A fight would interrupt them
_observers setVariable ["DUO_exempt", true];
{
	_x disableAI "TARGET";
	_x disableAI "AUTOTARGET";
	_x disableAI "MOVE";
	_x setUnitPos "UP";
} forEach units _observers;
sleep 3;
private _callRadio = {
	DUO_test_radioResult = "";
	[_observers] spawn {
		params ["_observers"];
		DUO_test_radioResult = [_observers, player] call A3E_fnc_reportPlayer;
	};
};
player setCaptive false;
call _callRadio;
sleep 5;
player setCaptive true;
waitUntil {sleep 0.5; DUO_test_radioResult != ""};
(format ["down during the call: %1 (STOPPED), contacts=%2 (0)", DUO_test_radioResult, count (DUO_test_headquarters get "contacts")]) call DUO_test_note;
player setCaptive false;
sleep 2;
private _calledAt = time;
call _callRadio;
waitUntil {sleep 0.5; DUO_test_radioResult != ""};
(format ["still up: %1 (REPORTED) after %2 s (%3), contacts=%4 (1)", DUO_test_radioResult, round (time - _calledAt), DUO_radioDelay, count (DUO_test_headquarters get "contacts")]) call DUO_test_note;
player setCaptive true;

// --- An airdrop that never gets to its drop point still lets its squad out ---
player setPosATL _inland;
call DUO_test_clearArea;
[DUO_test_headquarters, _inland getPos [300, 90], 30, "SIGHT"] call DUO_fnc_reportContact;
((DUO_test_headquarters get "contacts") # 0) set ["velocity", [1.5, 0, 0]];
[DUO_test_headquarters, "AIRDROP"] call DUO_fnc_callSupport;
DUO_test_headquarters set ["nextSupport", time + 10000];
private _airdropIndex = DUO_support findIf {(_x get "type") == "AIRDROP"};
if (_airdropIndex >= 0) then {
	private _airdrop = DUO_support # _airdropIndex;
	private _squad = _airdrop get "passengers";
	sleep 4;
	_airdrop set ["searchUntil", 0];
	setAccTime 4;
	private _strandedAt = time;
	waitUntil {sleep 1; !(_squad getVariable ["DUO_exempt", true]) || {time - _strandedAt > 150}};
	setAccTime 1;
	(format ["stranded airdrop: squad released=%1 (true) after %2 s, %3 alive, state=%4 (LEAVING)", !(_squad getVariable ["DUO_exempt", true]), round (time - _strandedAt), {alive _x} count units _squad, _airdrop get "state"]) call DUO_test_note;
} else {
	"stranded airdrop: NOT TESTED, none was sent" call DUO_test_note;
};

// --- An ambush lasts as long as it should, and then turns into a search ---
call DUO_test_clearArea;
DUO_ambushTime = [120, 120, 120];
private _ambushers = [_side, _inland getPos [300, 0], 4] call DUO_test_spawnSquad;
[DUO_test_headquarters, _inland, 30, "SOUND"] call DUO_fnc_reportContact;
DUO_test_headquarters set ["alert", 100];
[_ambushers, "CUTOFF", ((DUO_test_headquarters get "contacts") # 0) get "id"] call DUO_fnc_assignRole;
setAccTime 4;
private _startedAt = time;
waitUntil {sleep 0.5; (_ambushers getVariable ["DUO_moveUntil", 0]) > 0 || {time - _startedAt > 40}};
private _firstRole = _ambushers getVariable ["DUO_role", ""];
if (_firstRole != "CUTOFF") exitWith {
	setAccTime 1;
	(format ["ambush: NOT TESTED, the squad got %1 instead of CUTOFF", _firstRole]) call DUO_test_note;
	"scenario finished" call DUO_test_note;
};
private _ambushOrder = _ambushers getVariable ["A3E_orderNumber", 0];
private _arrivedAt = -1;
waitUntil {
	sleep 0.5;
	private _isThere = ((leader _ambushers) distance2D (waypointPosition [_ambushers, 1])) < 20;
	if (_isThere && _arrivedAt < 0) then {
		_arrivedAt = time;
	};
	(_ambushers getVariable ["A3E_orderNumber", 0]) != _ambushOrder || {time - _startedAt > 400}
};
private _waited = -1;
if (_arrivedAt >= 0) then {
	_waited = round (time - _arrivedAt);
};
setAccTime 1;
(format ["ambush: on the spot after %1 s, waited %2 s (about 120), then role=%3 (SWEEP)", round (_arrivedAt - _startedAt), _waited, _ambushers getVariable ["DUO_role", ""]]) call DUO_test_note;
"scenario finished" call DUO_test_note;
