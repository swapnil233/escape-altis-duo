// Test build only (build.py --test). Records script errors and what the enemy does.
// The Mac port writes no .rpt and does not save missionProfileNamespace, so the results go
// through the player profile. Tests/run.sh restores that file afterwards.
DUO_test_log = [];
DUO_test_errors = [];

DUO_test_save = {
	profileNamespace setVariable ["DUO_test_errors", DUO_test_errors];
	profileNamespace setVariable ["DUO_test_log", DUO_test_log];
	saveProfileNamespace;
};

DUO_test_show = {
	private _lines = DUO_test_errors + DUO_test_log;
	private _latestLines = _lines select [((count _lines) - 9) max 0, 9];
	hintSilent ((_latestLines joinString "\n") select [0, 1400]);
};

DUO_test_note = {
	DUO_test_log pushBack format ["T%1|%2", round time, _this];
	call DUO_test_show;
	call DUO_test_save;
};

addMissionEventHandler ["ScriptError", {
	params ["_message", "_file", "_line"];
	private _entry = format ["ERR|%1|%2|%3", _message, _file, _line];
	if !(_entry in DUO_test_errors) then {
		DUO_test_errors pushBack _entry;
		call DUO_test_show;
		call DUO_test_save;
	};
}];

addMissionEventHandler ["Ended", {
	params ["_endType"];
	(format ["mission ended: %1, missionFailed=%2", _endType, a3e_var_Escape_AllPlayersDead]) call DUO_test_note;
}];

private _script = switch (DUO_test_phase) do {
	case "host": {"Tests\host.sqf"};
	case "down": {"Tests\down.sqf"};
	case "scale": {"Tests\scale.sqf"};
	case "support": {"Tests\support.sqf"};
	case "vehicles": {"Tests\vehicles.sqf"};
	case "routine": {"Tests\routine.sqf"};
	case "zones": {"Tests\zones.sqf"};
	case "civilians": {"Tests\civilians.sqf"};
	case "extraction": {"Tests\extraction.sqf"};
	case "world": {"Tests\world.sqf"};
	case "health": {"Tests\health.sqf"};
	case "edges": {"Tests\edges.sqf"};
	case "boats": {"Tests\boats.sqf"};
	case "war": {"Tests\war.sqf"};
	case "clash": {"Tests\clash.sqf"};
	case "battles": {"Tests\battles.sqf"};
	default {"Tests\scenario.sqf"};
};
[_script] spawn {
	params ["_script"];
	waitUntil {!isNil "DUO_enabled"};
	// The only one there is, except in the war-torn mode
	DUO_test_headquarters = DUO_headquarters # 0;
	[] call compile preprocessFileLineNumbers _script;
};
