/* Creates a patrol boat with soldiers at the wheel and the guns, and sends it on its rounds. Returns the crew. */
params ["_position"];

DUO_nextPatrolBoat = time + DUO_patrolBoatPause;
private _boatType = selectRandom a3e_arr_AquaticPatrols;
private _side = [_boatType] call DUO_fnc_sideOfType;
if !(_side in DUO_enemySides) then {
	_side = A3E_VAR_Side_Ind;
};

private _boat = createVehicle [_boatType, _position, [], 0, "NONE"];
_boat setDir (random 360);
clearWeaponCargoGlobal _boat;
clearMagazineCargoGlobal _boat;
clearItemCargoGlobal _boat;
clearBackpackCargoGlobal _boat;
[_boat] call A3E_fnc_onVehicleSpawn;
// A crew whose engine was shot up keeps to its guns instead of jumping into the sea
_boat allowCrewInImmobile true;

private _crew = createGroup _side;
private _soldierTypes = [_side] call DUO_fnc_soldierTypes;
{
	_x params ["", "_seatType", "", "_turretPath", "_isPersonTurret"];
	if (_seatType != "cargo" && !_isPersonTurret) then {
		private _soldier = _crew createUnit [selectRandom _soldierTypes, [0, 0, 0], [], 0, "NONE"];
		if (_seatType == "driver") then {
			_soldier moveInDriver _boat;
		} else {
			_soldier moveInTurret [_boat, _turretPath];
		};
		[_soldier] call A3E_fnc_onEnemySoldierSpawn;
	};
} forEach (fullCrew [_boat, "", true]);

_crew allowFleeing 0;
_crew setVariable ["A3E_groupVehicle", _boat];
private _areaIndex = DUO_patrolBoatAreas findIf {_position inArea _x};
_crew setVariable ["DUO_patrolArea", DUO_patrolBoatAreas # _areaIndex];
[_crew] call A3E_fnc_onEnemyGroupSpawn;
[_crew] call DUO_fnc_patrolCoast;
_crew
