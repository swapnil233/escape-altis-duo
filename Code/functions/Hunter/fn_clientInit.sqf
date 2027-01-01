/* Runs on each player's machine and tells the server how far their shots carry. */
if (!hasInterface) exitWith {};
waitUntil {!isNull player};
waitUntil {sleep 0.5; !isNil "DUO_maxHearingRange"};

DUO_nextShotReport = 0;

DUO_fnc_reportExplosion = {
	// At short range the projectile can be gone before this starts, and a missing one is at the corner of the map
	params ["_projectile", "_lastPosition"];
	private _giveUpAt = time + 30;

	while {!isNull _projectile && {time < _giveUpAt}} do {
		_lastPosition = getPosATL _projectile;
		sleep 0.1;
	};

	if (isNull _projectile) then {
		[_lastPosition, DUO_explosionHearingRange] remoteExecCall ["DUO_fnc_reactToNoise", 2];
	};
};

DUO_fnc_isExplosive = {
	params ["_ammo"];
	(getNumber (configFile >> "CfgAmmo" >> _ammo >> "explosive")) > 0.3
};

// A placed charge can lie there for an hour or be picked up again, so only the explosion itself counts
DUO_fnc_watchCharge = {
	params ["_charge"];
	_charge addEventHandler ["Explode", {
		params ["", "_position"];
		[ASLToAGL _position, DUO_explosionHearingRange] remoteExecCall ["DUO_fnc_reactToNoise", 2];
	}];
};

DUO_fnc_onFired = {
	params ["_shooter", "_weapon", "_muzzle", "", "_ammo", "", "_projectile"];

	if ([_ammo] call DUO_fnc_isExplosive) then {
		if (_weapon == "Put") then {
			[_projectile] call DUO_fnc_watchCharge;
		} else {
			[_projectile, getPosATL _shooter] spawn DUO_fnc_reportExplosion;
		};
	};

	private _isGunshot = !(_weapon in ["Throw", "Put"]);
	if (!_isGunshot || {time < DUO_nextShotReport}) exitWith {};
	DUO_nextShotReport = time + 3;

	private _muzzleDevice = (_shooter weaponAccessories _muzzle) param [0, ""];
	private _hearingRange = [_weapon, _ammo, _muzzleDevice] call DUO_fnc_hearingRange;
	[getPosATL _shooter, _hearingRange] remoteExecCall ["DUO_fnc_reactToNoise", 2];
};

player addEventHandler ["FiredMan", {call DUO_fnc_onFired}];
player addEventHandler ["Respawn", {
	params ["_newBody"];
	_newBody removeAllEventHandlers "FiredMan";
	_newBody addEventHandler ["FiredMan", {call DUO_fnc_onFired}];
}];

// ACE places charges without "firing" them. Every machine gets this event, but only the one that owns the
// charge sees it explode, so it is reported once
if (isClass (configFile >> "CfgPatches" >> "ace_explosives")) then {
	["ace_explosives_place", {
		params ["_charge"];
		if ([typeOf _charge] call DUO_fnc_isExplosive) then {
			[_charge] call DUO_fnc_watchCharge;
		};
	}] call CBA_fnc_addEventHandler;
};

// The same goes for grenades in ACE's own throwing mode. This event has the values of "FiredMan", and comes
// when the grenade is primed, so one that is dropped counts as well
if (isClass (configFile >> "CfgPatches" >> "ace_advanced_throwing")) then {
	["ace_advanced_throwing_throwFiredXEH", {
		params ["_thrower"];
		if (_thrower == player) then {
			call DUO_fnc_onFired;
		};
	}] call CBA_fnc_addEventHandler;
};
