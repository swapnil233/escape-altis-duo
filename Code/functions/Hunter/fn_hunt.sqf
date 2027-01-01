/* Movement of a hunting group that cannot see the players.
   TRACK follows the trail, CUTOFF gets ahead and waits, SWEEP clears the other side. */
params ["_group", "_ableSoldiers"];

private _contactId = _group getVariable ["DUO_contact", -1];
private _contacts = ([side _group] call DUO_fnc_findHeadquarters) get "contacts";
private _contactIndex = _contacts findIf {(_x get "id") == _contactId};
if (_contactIndex < 0) exitWith {};

private _contact = _contacts # _contactIndex;
([_contact] call DUO_fnc_estimatePlayerPosition) params ["_searchCentre", "_searchRadius"];
private _leader = leader _group;
private _role = _group getVariable "DUO_role";

private _isFreshReport = (_contact get "time") > (_group getVariable ["DUO_orderTime", -1]);
private _hasArrived = (_group getVariable ["DUO_arrived", 0]) > 0;
private _isStillMoving = !_hasArrived && {time < (_group getVariable ["DUO_moveUntil", 0])};
if (_isStillMoving && {!_isFreshReport}) exitWith {};

// It waited as long as it was told to, or never found a way to the spot
private _hadOrders = (_group getVariable ["DUO_moveUntil", 0]) > 0;
private _isAmbushOver = _hadOrders && {!_isFreshReport};
private _destination = [];
if (_role == "CUTOFF" && !_isAmbushOver) then {
	_destination = [_contact, _searchCentre, _searchRadius, _leader getDir _searchCentre] call DUO_fnc_findPositionAhead;
};
// Nobody can lie in wait for players who head out to sea either
private _canAmbush = _destination isNotEqualTo [] && {!surfaceIsWater _destination};
if (_role == "CUTOFF" && !_canAmbush) then {
	_role = "SWEEP";
	_group setVariable ["DUO_role", _role];
};

private _waitAtDestination = [4, 8, 14];
private _speedMode = "NORMAL";
private _formation = "WEDGE";

if (_role == "CUTOFF") then {
	_waitAtDestination = DUO_ambushTime;
	_speedMode = "FULL";
} else {
	_destination = [_contact, _searchCentre, _searchRadius, _role, _leader] call DUO_fnc_chooseSearchPosition;
	private _distanceToSearch = _leader distance2D _searchCentre;
	if (_distanceToSearch > (_searchRadius + 350)) then {
		_speedMode = "FULL";
	};
	if (_distanceToSearch < (_searchRadius + 60)) then {
		_speedMode = "LIMITED";
		_formation = selectRandom ["LINE", "WEDGE", "VEE"];
	};
};

private _hasValidDestination = _destination isNotEqualTo [] && {!surfaceIsWater _destination};
if (!_hasValidDestination) exitWith {
	_group setVariable ["DUO_moveUntil", time + 10];
};

// At night a searching group uses its lights, and gives itself away
private _isSearchingAtNight = sunOrMoon < 0.4 && {_speedMode == "LIMITED"};
if (_isSearchingAtNight) then {
	_group enableGunLights "ForceOn";
} else {
	_group enableGunLights "AUTO";
};

{
	_x doWatch objNull;
	_x enableAI "AUTOCOMBAT";
} forEach _ableSoldiers;

private _metresPerSecond = switch (_speedMode) do {
	case "FULL": {3};
	case "NORMAL": {2};
	default {1.2};
};
private _travelTime = (_leader distance2D _destination) / _metresPerSecond;
_group setVariable ["DUO_orderTime", time];
_group setVariable ["DUO_arrived", 0];
// Arma finishes a waypoint, and runs its statement, after the wait and not on arrival
_group setVariable ["DUO_moveUntil", time + 45 + _travelTime + selectMax _waitAtDestination];

private _onArrival = "(group this) setVariable ['DUO_arrived', time]";
private _waypoint = [_group, _destination, "MOVE", _formation, _speedMode, "AWARE", _onArrival] call A3E_fnc_move;
_waypoint setWaypointTimeout _waitAtDestination;
