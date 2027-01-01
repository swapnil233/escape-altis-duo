/* The side that a vehicle type belongs to in the game's config. */
params ["_vehicleType"];

private _sideNumber = getNumber (configFile >> "CfgVehicles" >> _vehicleType >> "side");
[east, west, independent, civilian] param [_sideNumber, sideUnknown]
