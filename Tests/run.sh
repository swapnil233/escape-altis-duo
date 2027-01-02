#!/bin/zsh
# Runs the automatic scenario in the real game on a Mac and prints what happened.
#   Tests/run.sh [vanilla|rhs] [all|fight|down|scale|support|vehicles|routine|zones|civilians|extraction|world|health|edges|boats|war|clash|battles|host] [extra Arma arguments, e.g. -mod=...]
# The Mac port writes no .rpt, so results travel through the player profile.
# Your profile and graphics settings are copied first and put back afterwards.
set -u

REPOSITORY=${0:A:h:h}
BUILD=${1:-vanilla}
PHASE=${2:-all}
if (( $# > 2 )); then
	shift 2
else
	set --
fi

GAME_FOLDER=~/"Library/Application Support/Steam/steamapps/common/Arma 3"
SETTINGS_FOLDER=~/"Library/Application Support/com.vpltd.Arma3/GameDocuments/Arma 3"
TEST_CONFIG="$GAME_FOLDER/duotest.cfg"

if pgrep -f 'ArmA3.*/MacOS/' >/dev/null; then
	echo "Arma 3 is already running. Close it first."
	exit 2
fi

SETTINGS_BACKUP=$(mktemp -d)
cp -p "$SETTINGS_FOLDER"/Arma3.cfg "$SETTINGS_FOLDER"/*.Arma3Profile "$SETTINGS_BACKUP"/
GAME_PROCESS=

stop_game() {
	if [[ -z $GAME_PROCESS ]]; then
		return
	fi
	kill -TERM $GAME_PROCESS 2>/dev/null
	for attempt in {1..20}; do
		if ! kill -0 $GAME_PROCESS 2>/dev/null; then
			return
		fi
		sleep 0.5
	done
	kill -KILL $GAME_PROCESS 2>/dev/null
}

clean_up() {
	trap - EXIT INT TERM
	stop_game
	cp -p "$SETTINGS_BACKUP"/* "$SETTINGS_FOLDER"/ && rm -rf "$SETTINGS_BACKUP"
	rm -rf "$GAME_FOLDER/Missions/DuoTest.Altis" "$GAME_FOLDER/MPMissions/DuoTest.Altis" "$TEST_CONFIG"
}
trap clean_up EXIT
trap 'clean_up; exit 130' INT TERM

read_results() {
	strings -a -n 6 "$SETTINGS_FOLDER"/*.vars.Arma3Profile
}

cd "$REPOSITORY"
if ! ./build.py --only $BUILD --test $PHASE --dir >/dev/null; then
	exit 1
fi

if [[ $PHASE == host ]]; then
	# This Mac only, behind a random password. Arma cannot pick the mission by itself here, so somebody
	# has to choose Escape Duo in the list, press Play, take a slot and press OK.
	MISSION_FOLDER="$GAME_FOLDER/MPMissions/DuoTest.Altis"
	START_ARGUMENTS=(-host -config=duotest.cfg)
	cat > "$TEST_CONFIG" <<-CONFIG
		hostname = "DuoTest";
		password = "$(openssl rand -hex 12)";
		maxPlayers = 2;
		loopback = 1;
		upnp = 0;
		BattlEye = 0;
		verifySignatures = 0;
		persistent = 1;
	CONFIG
else
	MISSION_FOLDER="$GAME_FOLDER/Missions/DuoTest.Altis"
	START_ARGUMENTS=(-autotest=duotest.cfg)
	cat > "$TEST_CONFIG" <<-'CONFIG'
		class TestMissions { class Duo { campaign = ""; mission = "missions\DuoTest.Altis"; }; };
	CONFIG
fi
rm -rf "$MISSION_FOLDER"
mv Build/*_Escape_Duo_*(/[1]) "$MISSION_FOLDER"

cd "$GAME_FOLDER"
./ArmA3.app/Contents/MacOS/ArmA3 -window -nosplash -skipIntro -noPause -world=empty $START_ARGUMENTS "$@" >/dev/null 2>&1 &
GAME_PROCESS=$!

for attempt in {1..70}; do
	sleep 5
	if read_results | grep -q 'scenario finished'; then
		break
	fi
	if ! kill -0 $GAME_PROCESS 2>/dev/null; then
		echo "The game closed early."
		break
	fi
done
read_results | grep -E '^(T[0-9]+\||ERR\|)'
