lib.callback.register("garage:server:getOwnedVehicles", function(source)
	local oxplayer = Ox.GetPlayer(source)
	if not oxplayer then
		return
	end
	local charId = oxplayer.charId
	local owned_vehicles = MySQL.query.await(
		"SELECT `id`, `model`, `plate`, `vin` , `stored` FROM `vehicles` WHERE `owner` = ? AND `stored` != ?",
		{ charId, "impound" }
	)
	return owned_vehicles
end)

lib.callback.register("garage:server:takeoutVehicle", function(source, id, coords, heading)
	Ox.SpawnVehicle(id, coords, heading)
end)

lib.callback.register("garage:server:updatevehiclestored", function(source, storestate, id, despawn)
	local vehicle = Ox.GetVehicle(id)
	if not vehicle then
		return
	end
	vehicle.setStored(storestate, despawn)
end)
lib.callback.register("garage:server:storeVehicle", function(source, Netid)
	local OxVehicle = Ox.GetVehicleFromNetId(Netid)
	if not OxVehicle then
		return
	end
	OxVehicle.setStored("garage", true)
end)
