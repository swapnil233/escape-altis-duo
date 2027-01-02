/* A report has reached a headquarters. Updates the matching contact or opens a new one.
   [headquarters, position, error in metres, "SIGHT" | "SOUND" | "BODY"] call DUO_fnc_reportContact */
params ["_headquarters", "_position", "_error", "_source"];

_position = [_position # 0, _position # 1, 0];
private _currentTime = time;
private _alertGain = DUO_alertPerReport getOrDefault [_source, 10];
_headquarters set ["lastReport", _currentTime];
_headquarters set ["alert", ((_headquarters get "alert") + _alertGain) min 100];

private _sightedAt = -1e6;
if (_source == "SIGHT") then {
	_sightedAt = _currentTime;
};

private _contacts = _headquarters get "contacts";
private _matchingContact = createHashMap;
private _matchingRadius = 0;
private _closestDistance = 1e9;
{
	([_x] call DUO_fnc_estimatePlayerPosition) params ["_centre", "_radius"];
	private _distance = _centre distance2D _position;
	private _isPlausible = _distance < (_radius + _error + 150);
	if (_isPlausible && {_distance < _closestDistance}) then {
		_closestDistance = _distance;
		_matchingContact = _x;
		_matchingRadius = _radius;
	};
} forEach _contacts;

if (count _matchingContact == 0) exitWith {
	if (count _contacts >= DUO_maxContacts) then {
		_contacts = [_contacts, [], {_x get "time"}, "ASCEND"] call BIS_fnc_sortBy;
		_contacts deleteAt 0;
		_headquarters set ["contacts", _contacts];
	};
	DUO_contactId = DUO_contactId + 1;
	_contacts pushBack createHashMapFromArray [
		["id", DUO_contactId],
		["position", _position],
		["error", _error],
		["time", _currentTime],
		["velocity", [0, 0, 0]],
		["source", _source],
		["sightedAt", _sightedAt],
		["searched", []]
	];
};

// A vague report never blurs a better one that is still fresh
private _age = _currentTime - (_matchingContact get "time");
private _previousError = _matchingContact get "error";
if (_age < 20 && {_error > (_previousError + 40)}) exitWith {};
// A body only shows where the players were. It does not call the hunters back from a better trail
if (_source == "BODY" && {_error > _matchingRadius}) exitWith {};

private _canMeasureSpeed = _error < 120 && {_previousError < 120} && {_age > 4} && {_age < 180};
if (_canMeasureSpeed) then {
	private _velocity = (_position vectorDiff (_matchingContact get "position")) vectorMultiply (1 / _age);
	private _speed = vectorMagnitude _velocity;
	if (_speed > 15) then {
		_velocity = _velocity vectorMultiply (15 / _speed);
	};
	private _previousVelocity = _matchingContact get "velocity";
	_matchingContact set ["velocity", (_previousVelocity vectorMultiply 0.4) vectorAdd (_velocity vectorMultiply 0.6)];
};

_matchingContact set ["position", _position];
_matchingContact set ["error", _error];
_matchingContact set ["time", _currentTime];
_matchingContact set ["source", _source];
if (_source == "SIGHT") then {
	_matchingContact set ["sightedAt", _currentTime];
	_matchingContact set ["searched", []];
};
