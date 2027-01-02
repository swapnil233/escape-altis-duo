/* Something was fired or thrown at an extraction point. Smoke, a flare or a chemlight of the players'
   side calls the extraction. */
params ["_markerNumber", "_extractionType", "_firedNearEvent"];
_firedNearEvent params ["_extractionPoint", "_shooter", "_distance", "_weapon", "_muzzle", "_mode", "_ammo"];

// Enemies use smoke and flares too, and would call the helicopters while the players are still far away
if ((side group _shooter) != A3E_VAR_Side_Blufor) exitWith {};

private _parentTypes = [configFile >> "CfgAmmo" >> _ammo, true] call BIS_fnc_returnParents;
private _signals = ["SmokeShell", "Chemlight_base", "FlareBase", "SmokeLauncherAmmo"];
if ((_signals arrayIntersect _parentTypes) isEqualTo []) exitWith {};

diag_log format ["fn_firedNearExtraction: %1 called extraction %2 of type %3", _ammo, _markerNumber, _extractionType];
deleteVehicle _extractionPoint;
[_markerNumber, _extractionType] spawn A3E_fnc_RunExtraction;
[leader (call A3E_fnc_getPlayerGroup), "Stay sharp! Extraction should be on its way."] remoteExec ["groupChat", 0];
