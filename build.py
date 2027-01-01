#!/usr/bin/env python3
"""Build Escape Duo missions into .pbo files on any OS (upstream's compile.py needs cpbo.exe).

  ./build.py                 build every mission in Configs/Duo.json
  ./build.py --only vanilla  build the ones whose name contains "vanilla"
  ./build.py --install       also copy the .pbo files into Arma 3's MPMissions folder
  ./build.py --dir           leave unpacked mission folders in Build/ as well
  ./build.py --test          add the automatic test scenario from Tests/ (never ship this)
"""
import argparse
import hashlib
import json
import os
import shutil
import struct
import subprocess
import sys
import time
from pathlib import Path

REPOSITORY = Path(__file__).resolve().parent
BUILD_FOLDER = REPOSITORY / "Build"
GAME_FOLDERS = [
    Path.home() / "Library/Application Support/Steam/steamapps/common/Arma 3",
    Path("C:/Program Files (x86)/Steam/steamapps/common/Arma 3"),
]
IGNORED_FILES = shutil.ignore_patterns(".git", ".gitignore", ".DS_Store", "*.md")


def read_json(relative_path):
    return json.loads((REPOSITORY / relative_path).read_text())


def load_configs():
    base_config = read_json("Configs/config.json")
    mods = list(base_config["Mods"])
    islands = list(base_config["Islands"])
    for subconfig_path in base_config["Subconfigs"]:
        subconfig = read_json(subconfig_path)
        mods += subconfig["Mods"]
        islands += subconfig["Islands"]

    mods_by_name = {mod["name"]: mod for mod in mods}
    islands_by_name = {island["name"]: island for island in islands}
    return base_config, mods_by_name, islands_by_name, read_json("Configs/Duo.json")


def current_commit():
    try:
        result = subprocess.run(
            ["git", "rev-parse", "--short", "HEAD"],
            cwd=REPOSITORY,
            check=True,
            capture_output=True,
            text=True,
        )
    except (OSError, subprocess.CalledProcessError):
        return "unknown"
    return result.stdout.strip()


def fill_placeholders(mission_folder, parsed_files, replacements):
    for path in mission_folder.rglob("*"):
        if path.name not in parsed_files:
            continue
        text = path.read_text(encoding="utf-8", errors="surrogateescape")
        for placeholder, value in replacements.items():
            text = text.replace("{* " + placeholder + " *}", value)
        path.write_text(text, encoding="utf-8", errors="surrogateescape")
        if "{* " in text:
            sys.exit(f"Unfilled placeholder in {path.relative_to(BUILD_FOLDER)}")


def assemble_mission(mission, base_config, mods, islands, duo_config, is_test):
    mod = mods[mission["mod"]]
    island = islands[mission["island"]]
    mission_folder = BUILD_FOLDER / f"{mission['name']}.{island['class']}"
    if mission_folder.exists():
        shutil.rmtree(mission_folder)

    shutil.copytree(REPOSITORY / base_config["Code"], mission_folder, ignore=IGNORED_FILES)
    shutil.copytree(REPOSITORY / island["path"], mission_folder / "Island", ignore=IGNORED_FILES)
    shutil.copytree(REPOSITORY / mod["path"], mission_folder / "Units", ignore=IGNORED_FILES)
    shutil.copy(REPOSITORY / "Missions" / mission["sqm"] / "mission.sqm", mission_folder / "mission.sqm")

    required_addons = mod["require"] + mission.get("require", [])
    replacements = {
        **base_config["replace"],
        **mod["replace"],
        **island["replace"],
        **duo_config["replace"],
        **mission.get("replace", {}),
        "REQUIRE": "".join(f'"{addon}",' for addon in required_addons),
        "RELEASE": "Mission",
        "COMMIT": current_commit(),
    }
    if is_test:
        # Tells the test copy apart from the installed mission in Arma's list
        replacements["MISSION"] = "TEST " + replacements["MISSION"]
        replacements["MISSION_FULL"] = "TEST " + replacements["MISSION_FULL"]
    fill_placeholders(mission_folder, base_config["ParsedFiles"], replacements)
    return mission_folder


def set_lobby_default(mission_folder, parameter, value):
    """Tests start without a lobby, so the settings they need become the defaults."""
    params_file = mission_folder / "include" / "params.hpp"
    content = params_file.read_bytes().decode()
    start = content.index(f"class {parameter}")
    default_start = content.index("default", start)
    default_end = content.index(";", default_start)
    content = content[:default_start] + f"default = {value}" + content[default_end:]
    params_file.write_bytes(content.encode())


def add_test_scenario(mission_folder, phase):
    shutil.copytree(REPOSITORY / "Tests", mission_folder / "Tests")
    with open(mission_folder / "init.sqf", "a") as init_file:
        init_file.write(f'\nDUO_test_phase = "{phase}";\n')
        init_file.write('call compile preprocessFileLineNumbers "Tests\\duo_test.sqf";\n')
    if phase in ("war", "clash", "battles"):
        set_lobby_default(mission_folder, "A3E_Param_War_Torn", 1)
    if phase == "host":
        with open(mission_folder / "description.ext", "a") as description_file:
            description_file.write("\nskipLobby = 1;\n")


def pack_pbo(mission_folder, pbo_path):
    """A .pbo is a list of file headers, then the file contents, then a SHA-1 checksum."""
    files = sorted(
        (path for path in mission_folder.rglob("*") if path.is_file()),
        key=lambda path: str(path).lower(),
    )
    timestamp = int(time.time())
    version_header = b"\0" + struct.pack("<5I", 0x56657273, 0, 0, 0, 0) + b"\0"
    end_of_headers = b"\0" + struct.pack("<5I", 0, 0, 0, 0, 0)

    content = bytearray(version_header)
    for path in files:
        name = str(path.relative_to(mission_folder)).replace(os.sep, "\\").encode()
        content += name + b"\0" + struct.pack("<5I", 0, 0, 0, timestamp, path.stat().st_size)
    content += end_of_headers
    for path in files:
        content += path.read_bytes()

    checksum = hashlib.sha1(content).digest()
    pbo_path.write_bytes(bytes(content) + b"\0" + checksum)


def install_pbo(pbo_path):
    for game_folder in GAME_FOLDERS:
        if game_folder.is_dir():
            shutil.copy(pbo_path, game_folder / "MPMissions" / pbo_path.name)
            print("  installed to", game_folder / "MPMissions")
            return
    sys.exit("Arma 3 folder not found")


def parse_arguments():
    parser = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument("--only", default="")
    parser.add_argument("--install", action="store_true")
    parser.add_argument("--dir", action="store_true")
    parser.add_argument("--test", nargs="?", const="all", choices=["all", "fight", "down", "scale", "support", "vehicles", "routine", "zones", "civilians", "extraction", "world", "health", "edges", "boats", "war", "clash", "battles", "host"])
    return parser.parse_args()


def main():
    arguments = parse_arguments()
    base_config, mods, islands, duo_config = load_configs()
    BUILD_FOLDER.mkdir(exist_ok=True)

    missions = [
        mission
        for mission in duo_config["Missions"]
        if arguments.only.lower() in mission["name"].lower()
    ]
    if not missions:
        sys.exit("No mission matches " + arguments.only)

    for mission in missions:
        mission_folder = assemble_mission(mission, base_config, mods, islands, duo_config, bool(arguments.test))
        if arguments.test:
            add_test_scenario(mission_folder, arguments.test)

        pbo_path = BUILD_FOLDER / (mission_folder.name + ".pbo")
        pack_pbo(mission_folder, pbo_path)
        print(f"{pbo_path.name}  {pbo_path.stat().st_size / 1e6:.1f} MB")

        if not arguments.dir:
            shutil.rmtree(mission_folder)
        if arguments.install:
            install_pbo(pbo_path)


if __name__ == "__main__":
    main()
