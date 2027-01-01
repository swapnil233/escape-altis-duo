/* Sends a group somewhere with a single waypoint. The code in _onArrival runs on the server when it gets there. */
params [
	"_group",
	"_position",
	["_type", "MOVE"],
	["_formation", "COLUMN"],
	["_speed", "LIMITED"],
	["_behaviour", "SAFE"],
	["_onArrival", ""]
];

_group setVariable ["A3E_orderNumber", (_group getVariable ["A3E_orderNumber", 0]) + 1];
(units _group) doFollow (leader _group);

if (count waypoints _group <= 1) then {
	_group addWaypoint [[0, 0, 0], 1];
};
private _waypoint = [_group, 1];
_waypoint setWaypointPosition [_position, 1];
_waypoint setWaypointBehaviour _behaviour;
_waypoint setWaypointSpeed _speed;
_waypoint setWaypointFormation _formation;
_waypoint setWaypointType _type;
// The waypoint is used again and again, and would keep the waiting time of the last order
_waypoint setWaypointTimeout [0, 0, 0];
_waypoint setWaypointCompletionRadius ([10, 25] select (!isNull objectParent leader _group));
// Arma runs these statements on every player's machine
_waypoint setWaypointStatements ["true", format ["if (isServer) then {%1};", _onArrival]];
_group setCurrentWaypoint _waypoint;
_waypoint
