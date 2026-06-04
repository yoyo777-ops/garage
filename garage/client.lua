local VehicleCategory = {
	car = {
		[0] = true,
		[1] = true,
		[2] = true,
		[3] = true,
		[4] = true,
		[5] = true,
		[6] = true,
		[7] = true,
		[8] = true,
		[9] = true,
		[10] = true,
		[11] = true,
		[12] = true,
		[13] = true,
		[17] = true,
		[18] = true,
		[19] = true,
		[20] = true,
		[22] = true,
	},
	air = { [15] = true, [16] = true },
	sea = { [14] = true },
}

local function isOfType(category, vehicle)
	return VehicleCategory[category] and VehicleCategory[category][GetVehicleClass(vehicle)] == true
end

local function checkspawnblock(coords)
	for _, v in ipairs(coords) do
		local coord = vector3(v.x, v.y, v.z)
		local heading = v.w
		local vehiclespawn = lib.getClosestVehicle(coord, 3.0)
		if not vehiclespawn then
			return coord, heading
		end
	end
end

local function CreateGarageMenu(garagedata)
	local vehiclestable = {}
	local vehicles = lib.callback.await("garage:server:getOwnedVehicles", 2000)

	for k, v in ipairs(vehicles) do
		local disabled = false
		if v.stored == "impound" or "out" then
			disabled = true
		end
		if isOfType(garagedata.type, v.model) then
			table.insert(vehiclestable, {
				title = v.model,
				description = { v.plate, v.stored },
				icon = ("https://docs.fivem.net/vehicles/%s.webp"):format(v.model),
				disabled = disabled,
				onSelect = function()
					local coords, heading = checkspawnblock(garagedata.spawnPoints)
					if not coords then
						return lib.notify({
							title = "Garage",
							description = "There is a vehicle blocking the spawn point",
							type = "error",
							duration = 5000,
						})
					end
					lib.callback.await("garage:server:takeoutVehicle", 5000, v.id, coords, heading)
					lib.callback.await("garage:server:updatevehiclestored", 5000, "out", v.id, false)
					lib.hideContext()
				end,
			})
		end
	end
	lib.registerContext({
		id = "garage_menu",
		title = "Garage",
		options = vehiclestable,
	})
	lib.showContext("garage_menu")
end
local function CreateStorePoints(garage)
	for k, v in pairs(garage) do
		for k, v in pairs(v.spawnPoints) do
			local point = lib.points.new({
				coords = vector3(v.x, v.y, v.z),
				distance = 3.0,
			})

			function point:nearby()
				lib.showTextUI("[E] Store Vehicle", {
					position = "bottom-center",
					style = {
						borderRadius = 0,
						backgroundColor = "#48BB78",
						color = "white",
					},
				})
				if IsControlJustReleased(0, 38) then
					local playerPed = cache.ped
					local playercoords = GetEntityCoords(playerPed)
					local vehicle = lib.getClosestVehicle(playercoords, 2.0, true)

					if vehicle and DoesEntityExist(vehicle) then
						 local vehicleNetId = VehToNet(vehicle)
						lib.callback.await("garage:server:storeVehicle", 5000, vehicleNetId)
					end
				end
			end
		end
	end
end
CreateThread(function()
	for garageid, garagedata in pairs(Config.cargarages) do
		local npc = `mp_m_shopkeep_01`
		local loadnpc = lib.requestModel(npc, 2000)

		if not loadnpc then
			return
		end
		local Garagesnpc = CreatePed(
			4,
			npc,
			garagedata.pedpint.x,
			garagedata.pedpint.y,
			garagedata.pedpint.z,
			garagedata.pedheading,
			false,
			true
		)
		FreezeEntityPosition(Garagesnpc, true)
		SetEntityInvincible(Garagesnpc, true)
		SetBlockingOfNonTemporaryEvents(Garagesnpc, true)
		SetModelAsNoLongerNeeded(npc)
		exports.ox_target:addLocalEntity(Garagesnpc, {
			{
				label = garagedata.label,
				name = garageid,
				icon = "fa-solid fa-car",
				onSelect = function()
					CreateGarageMenu(garagedata)
				end,
			},
		})
	end

	CreateStorePoints(Config.cargarages)
end)
