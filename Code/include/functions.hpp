class CfgFunctions
{
	class A3E
	{
		class Common
		{
			class BootstrapEscape {
	#ifndef A3E_EDITOR
				preInit = 0; // 1 to call the function upon mission start, before objects are initialized. Passed arguments are ["preInit"]
				postInit = 1; // 1 to call the function upon mission start, after objects are initialized. Passed arguments are ["postInit"]
				recompile = 0;
	#endif
			};
			class RandomSpawnPos {};
			class KeyDown {};
			class WriteParamBriefing {};
			class findFlatArea{};
			class findFlatAreaNear{};
			class RotatePosition{};
			class systemChat {};
			class addUserActions {};
			class Hijack {};
			class HealAtBuilding {};
			class GetPlayers {};
			class findNightVision {};
			class GetRandomPlayer {};
			class GetPlayerGroup {};
			class CallRandomFunction {};
			class Briefing {

			//	postInit = 1;
			};
			class InitLocalPlayer {
	#ifndef A3E_EDITOR
				postInit = 0;
	#endif
			};
			class cleanupTerrain {};
			class handleRating {};
			class handleScore {};
			class FireSmokeFX {};
			class initArsenal {};
			class toggleEarplugs {};
			class loadLocalClasses {};
		};
		class AI
		{
			class Move {};
			class Patrol {};
			class MilitaryTrafficPatrol {};
			class Guard {};
			class Flee {};
			class FireArtillery {};
			class CallCAS {};
			class SetTaskState {};
			class GetTaskState {};
			class AddStaticGunner {};
			class followRoutine {};
			class guardWithVehicle {};
			class ExtractionVehicle {};
			class fleeFromStrike {};
			class occupyBuilding {};
			class scareCivilian {};
			class CivilianCommuter {};
			class Stroll {};
			//class SearchBuilding {};
		};
		class Garrison
		{
			class findBuildingNearby {};
		};
		class Debug
		{
			class drawMapLine {};
			class TrackGroup_Add {};
			class TrackGroup_Update {};
            class DebugMsg {};
			class rptLog {};
			class Log {};
			class logMessage {};
			class startDebugView {};
			class getDebugMessages {};
		};
		class Intel
		{
			class AddIntel {};
			class CollectIntel {};
			class RevealPOI {};
		};
		class Helper
		{
			class GetRandomCirclePosition {};
			class NearestObjectDis {};
			class GetCircularSpawnPos {};
			class RandomMarkerPos {};
		};
		class Server
		{
			class initServer {
                    preInit = 0; // 1 to call the function upon mission start, before objects are initialized. Passed arguments are ["preInit"]
                    postInit = 0; // 1 to call the function upon mission start, after objects are initialized. Passed arguments are ["postInit"]
                    recompile = 0; // 1 to recompile the function upon mission start
            };
			class initPlayer {};
			class watchKnownPosition {};
			class parameterInit {};
            class createComCenters {};
            class createMotorPools {};
            class createAmmoDepots {};
			class createMortarSites {};
			class createCrashSites {};
			class createLocationMarker {};
			class UpdateLocationMarker {};
			class createExtractionPoint {};
			class runExtraction {};
			class firedNearExtraction {};
			class weather {};
			class FindSpawnRoad {};
			class EndMissionServer {};
			class SelectExtractionZone {};
			class findDispersedPositions {};
			class addCentreArmour {};
			class setTimeOfDay {};
			class createPrisonGuards {};
			class startEscape {};
			class watchEscapeStart {};
			class RoadBlocks {};
			class MissionFlow {};
			class createStartpos {};
			class initTraps {};
			class updateTraps {};
		};
		class Spawning
		{
			class initVillages {};
			class onEnemySoldierSpawn {};
			class onCivilianSpawn {};
			class spawnPatrol {};
			class spawnMilitaryVehicle {};
			class spawnCivilianVehicle {};
			class spawnCivilianStroller {};
			class getDynamicSquadsize {};
			class populateVillageZone {};
			class populateLocationZone {};
			class AmbientPatrols {};
			class maintainRoamingGroups {};
			class removeDistantGroups {};
			class MilitaryTraffic {};
			class CivilianCommuters {};
			class onEnemyGroupSpawn {};
			class onCivilianGroupSpawn {};
			class addSupplyCrate {};
			class watchCivilian {};
			class OnVehicleSpawn {};
		};
		class Zones
		{
			class InitZone {};
			class InitLocationZone {};
			class ActivateZone {};
			class DeactivateZone {};
			class SerializeZoneGroups {};
			class DeserializeZoneGroups {};

		};
		class Templates
		{
            class BuildPrison {};
			class BuildPrison1 {};
			class BuildPrison2 {};
			class BuildPrison3 {};
			class BuildPrison4 {};
			class BuildPrison5 {};
			class BuildComCenter {};
			class BuildComCenter2 {};
			class BuildComCenter3 {};
			class BuildComCenter4 {};
			class BuildComCenter5 {};
			class BuildComCenter_VN_US1 {};
			class BuildComCenter_VN_US2 {};
			class BuildComCenter_VN_NVA1 {};
			class BuildComCenter_VN_NVA2 {};
			class BuildComCenter_spe1 {};
			class BuildComCenter_spe_ger1 {};
            class BuildMotorPool {};
			class BuildMotorPool_VN {};
			class BuildMotorPool_SPE {};
			class AmmoDepot {};
			class AmmoDepot2 {};
			class AmmoDepot3 {};
			class AmmoDepot4 {};
			class AmmoDepot5 {};
			class AmmoDepot_VN_US1 {};
			class AmmoDepot_VN_NVA1 {};
			class AmmoDepot_spe1 {};
			class AmmoDepot_spe2 {};
			class AmmoDepot_spe3 {};
			class CrashSite {};
			class MortarSite {};
			class MortarSite2 {};
			class MortarSite_VN_US1 {};
			class MortarSite_VN_NVA1 {};
			class MortarSite_spe1 {};
			class isoTemplateStore {};
			class isoTemplateRestore {};
			class LoadTemplates {};
		};
		class Chronos
		{
			class Chronos_Init {
				 postInit = 1;
			};
			class Chronos_Run {};
			class Chronos_Register {};
			class Chronos_Dispatch {};
		};
		class Statistics
		{
			class LoadStatistics {};
			class WriteStatisticsToBriefing {};
			class SaveStatistics {};
			class ParseStatistics {};
		};
		class Searchleader
		{
			class PlayerDetection {};
			class recordSighting {};
			class ReportToHQ {};
			class SearchLeader {};
			class SearchLeaderInit {};
			class CreateKnownPosition {};
			class reportPlayer {};
			class reportWarCriminal {};
		};
	};
	class DUO
	{
		class AI
		{
			class patrolCoast {};
		};
		class Spawning
		{
			class findBoatPosition {};
			class findDeepWater {};
			class patrolBoats {};
			class spawnPatrolBoat {};
		};
		class Support
		{
			class addSupport {};
			class callSupport {};
			class canSeePlayers {};
			class chooseSupport {};
			class chooseSupportContact {};
			class circleOver {};
			class createAircraft {};
			class createPassengers {};
			class driveToUnloading {};
			class dropSquad {};
			class fillDoorSeats {};
			class findAircraftBase {};
			class findLatestSighting {};
			class findUnloadingPosition {};
			class giveOrder {};
			class hasUnloaded {};
			class isAircraftLost {};
			class isArmourAllowed {};
			class isGunshipAllowed {};
			class isSearchOver {};
			class isSupportPossible {};
			class lookForPlayers {};
			class ownVehicleTypes {};
			class releaseToCommander {};
			class removeWhenFar {};
			class searchArea {};
			class sendAirdrop {};
			class sendCivilianCar {};
			class sendFlyover {};
			class sendHome {};
			class sendRoutineTraffic {};
			class sendSearchAircraft {};
			class sendSquadOnFoot {};
			class sendTruck {};
			class sideOfType {};
			class soldierTypes {};
			class unload {};
			class updateAircraft {};
			class updateAirdrop {};
			class updateCivilianCar {};
			class updateFlyover {};
			class updateSupport {};
			class updateTruck {};
			class writeOff {};
		};
		class Down
		{
			class addReviveAction {};
			class findDownedTeammate {};
			class getUp {};
			class goDown {};
			class initAceRevive {};
			class lockDownedView {};
			class respawnDowned {};
			class reviveTeammate {};
		};
		class Hunter
		{
			class ableSoldiers {};
			class advanceOnRivals {};
			class assignRole {};
			class attackRivals {};
			class canSpawnPatrol {};
			class checkForBodies {};
			class chooseContact {};
			class chooseSearchPosition {};
			class chooseSide {};
			class clientInit {};
			class collectAmmunition {};
			class countNearbyEnemies {};
			class countPlayers {};
			class createHeadquarters {};
			class enemyGroups {};
			class estimatePlayerPosition {};
			class fallBack {};
			class fight {};
			class findClosestSeen {};
			class findCover {};
			class findHeadquarters {};
			class findHunterCandidates {};
			class findKnownPlayer {};
			class findKnownRival {};
			class findLandPosition {};
			class findPositionAhead {};
			class flank {};
			class forgetOldEvents {};
			class hearingRange {};
			class hunt {};
			class init {};
			class isBattleNearby {};
			class noteBattle {};
			class reactToNoise {};
			class regroup {};
			class rememberBody {};
			class reportContact {};
			class reportNoise {};
			class restoreNormalBehaviour {};
			class resumeOrders {};
			class returnToPatrol {};
			class scaleToPlayers {};
			class setSoldierSkill {};
			class shoutForHelp {};
			class splitForFlanking {};
			class takeFightingPosition {};
			class throwSmoke {};
			class updateCommander {};
			class updateGroup {};
		};
	};
	class ATR
	{
		class Revive
		{
#ifndef A3E_EDITOR
			file = "Revive\functions\revive";
			#include "..\Revive\functions\revive\revive.hpp"
#endif
		};
	};
	class ATHSC
	{
		class HSC
		{
#ifndef A3E_EDITOR
			file = "Revive\functions\HSC";
			#include "..\Revive\functions\HSC\hsc.hpp"
#endif
		};
	};
};
