local rentedVehicle   = nil
local rentedPlate     = nil
local rentedModel     = nil
local rentedModelHash = nil

local function ShowHelp(msg)
    BeginTextCommandDisplayHelp('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandDisplayHelp(0, false, true, -1)
end

local function IsSpawnClear(coords)
    return #Bridge.GetVehiclesInArea(vector3(coords.x, coords.y, coords.z), Config.SpawnRadius) == 0
end

local function GetAvailableSpawn()
    for _, loc in ipairs(Config.SpawnLocations) do
        if IsSpawnClear(loc) then return loc end
    end
    return nil
end

local function SpawnRentedVehicle(model, plate, coord)
    local hash = GetHashKey(model)
    RequestModel(hash)
    while not HasModelLoaded(hash) do Wait(10) end
    local vehicle = CreateVehicle(hash, coord.x, coord.y, coord.z, coord.h, true, false)
    SetVehicleNumberPlateText(vehicle, plate)
    TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
    SetVehicleEngineOn(vehicle, true, true, false)
    SetEntityAsMissionEntity(vehicle, true, true)
    rentedVehicle   = vehicle
    rentedPlate     = plate
    rentedModel     = model
    rentedModelHash = hash
    Bridge.Notify(string.format(Config.Notifications.vehicleReady, model, plate), 'success')
end

local function DeleteRentedVehicle(price)
    if rentedVehicle and DoesEntityExist(rentedVehicle) then
        if IsPedInVehicle(PlayerPedId(), rentedVehicle, false) then
            TaskLeaveVehicle(PlayerPedId(), rentedVehicle, 0)
        end
        NetworkFadeOutEntity(rentedVehicle, true, false)
        Wait(500)
        DeleteVehicle(rentedVehicle)
        SetEntityAsNoLongerNeeded(rentedVehicle)
    end
    Bridge.Notify(string.format(Config.Notifications.vehicleDeleted, price), 'inform')
    rentedVehicle = nil rentedPlate = nil rentedModel = nil rentedModelHash = nil
    TriggerServerEvent('22rental:deleteVehicle', price)
end

-- Récupérer les données de location existante au démarrage
CreateThread(function()
    Wait(1000)
    Bridge.TriggerCallback('22rental:getRentedVehicle', function(data)
        if data then
            rentedPlate     = data.plate
            rentedModel     = data.model
            rentedModelHash = GetHashKey(data.model)
        end
    end)
end)

-- Spawn des PNJ et blips
CreateThread(function()
    local function LoadAndSpawnPed(cfg)
        local hash = GetHashKey(cfg.model)
        RequestModel(hash)
        while not HasModelLoaded(hash) do Wait(10) end
        local ped = CreatePed(4, hash, cfg.coords.x, cfg.coords.y, cfg.coords.z - 1.0, cfg.coords.w, false, true)
        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
    end

    LoadAndSpawnPed(Config.RentalPed)
    LoadAndSpawnPed(Config.DeletePed)
    LoadAndSpawnPed(Config.ReturnPed2)

    local function AddBlip(coords, blipCfg)
        local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
        SetBlipSprite(blip, blipCfg.sprite)
        SetBlipDisplay(blip, blipCfg.display)
        SetBlipScale(blip, blipCfg.scale)
        SetBlipColour(blip, blipCfg.colour)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(blipCfg.name)
        EndTextCommandSetBlipName(blip)
    end

    AddBlip(Config.RentalPed.coords, Config.RentalPed.blip)
    for _, pt in ipairs(Config.ReturnPoints) do
        AddBlip(pt.coords, pt.blip)
    end
end)

-- Boucle PNJ
CreateThread(function()
    while true do
        local sleep       = 1000
        local pos         = GetEntityCoords(PlayerPedId())
        local distRental  = #(pos - vector3(Config.RentalPed.coords.x, Config.RentalPed.coords.y, Config.RentalPed.coords.z))
        local distDelete  = #(pos - vector3(Config.DeletePed.coords.x, Config.DeletePed.coords.y, Config.DeletePed.coords.z))
        local distReturn2 = #(pos - vector3(Config.ReturnPed2.coords.x, Config.ReturnPed2.coords.y, Config.ReturnPed2.coords.z))

        if distRental < Config.DrawDistance or distDelete < Config.DrawDistance or distReturn2 < Config.DrawDistance then
            sleep = 0

            if distRental < Config.InteractionDistance then
                ShowHelp(Config.HelpNotifications.openRental)
                if IsControlJustPressed(1, 51) then
                    Bridge.TriggerCallback('22rental:getRentedVehicle', function(data)
                        if data then
                            Bridge.Notify(Config.Notifications.alreadyRented, 'inform')
                            SetNewWaypoint(Config.DeletePed.coords.x, Config.DeletePed.coords.y)
                        else
                            SetNuiFocus(true, true)
                            SendNUIMessage({ action = 'open' })
                        end
                    end)
                end
            end

            if distDelete < Config.InteractionDistance then
                ShowHelp(string.format(Config.HelpNotifications.deleteVehicle, Config.DeletePrice))
                if IsControlJustPressed(1, 51) then
                    Bridge.TriggerCallback('22rental:getRentedVehicle', function(data)
                        if data then
                            Bridge.TriggerCallback('22rental:checkMoney', function(ok)
                                if ok then
                                    TriggerServerEvent('22rental:removeMoney', Config.DeletePrice)
                                    DeleteRentedVehicle(Config.DeletePrice)
                                else
                                    Bridge.Notify(Config.Notifications.notEnoughMoney, 'error')
                                end
                            end, Config.DeletePrice)
                        else
                            Bridge.Notify(Config.Notifications.noVehicleToDelete, 'error')
                        end
                    end)
                end
            end

            if distReturn2 < Config.InteractionDistance then
                ShowHelp(string.format(Config.HelpNotifications.deleteVehicle, Config.DeletePrice))
                if IsControlJustPressed(1, 51) then
                    Bridge.TriggerCallback('22rental:getRentedVehicle', function(data)
                        if data then
                            Bridge.TriggerCallback('22rental:checkMoney', function(ok)
                                if ok then
                                    TriggerServerEvent('22rental:removeMoney', Config.DeletePrice)
                                    DeleteRentedVehicle(Config.DeletePrice)
                                else
                                    Bridge.Notify(Config.Notifications.notEnoughMoney, 'error')
                                end
                            end, Config.DeletePrice)
                        else
                            Bridge.Notify(Config.Notifications.noVehicleToDelete, 'error')
                        end
                    end)
                end
            end
        end

        Wait(sleep)
    end
end)

-- Boucle points de retour
CreateThread(function()
    while true do
        local sleep   = 1000
        local pos     = GetEntityCoords(PlayerPedId())
        local dist1   = #(pos - Config.ReturnPoints[1].coords)
        local dist2   = #(pos - Config.ReturnPoints[2].coords)
        local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)

        local isInRented   = false
        local isValidModel = false

        if vehicle and vehicle ~= 0 then
            local model = GetEntityModel(vehicle)
            for _, v in ipairs(Config.Vehicles) do
                if model == GetHashKey(v.model) then isValidModel = true break end
            end
            if rentedPlate then
                local plate = string.gsub(GetVehicleNumberPlateText(vehicle), '%s+', '')
                if plate == string.gsub(rentedPlate, '%s+', '') then isInRented = true end
            end
        end

        if (dist1 < Config.DrawDistance or dist2 < Config.DrawDistance) and isInRented and isValidModel then
            sleep = 0

            if Config.Markers.enabled then
                local function DrawReturn(coords)
                    DrawMarker(
                        Config.Markers.type, coords.x, coords.y, coords.z - 1.0,
                        0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                        Config.Markers.size.x, Config.Markers.size.y, Config.Markers.size.z,
                        Config.Markers.color.r, Config.Markers.color.g, Config.Markers.color.b, Config.Markers.color.a,
                        Config.Markers.bobUpAndDown, Config.Markers.faceCamera, 2, Config.Markers.rotate, nil, nil, false
                    )
                end
                if dist1 < Config.DrawDistance then DrawReturn(Config.ReturnPoints[1].coords) end
                if dist2 < Config.DrawDistance then DrawReturn(Config.ReturnPoints[2].coords) end
            end

            local function ReturnVehicle()
                local plate = string.gsub(GetVehicleNumberPlateText(vehicle), '%s+', '')
                Bridge.TriggerCallback('22rental:getRentedVehicle', function(data)
                    if data then
                        if plate == string.gsub(data.plate, '%s+', '') then
                            NetworkFadeOutEntity(vehicle, true, false)
                            Wait(500)
                            DeleteVehicle(vehicle)
                            SetEntityAsNoLongerNeeded(vehicle)
                            Bridge.Notify(Config.Notifications.vehicleReturned, 'success')
                            rentedVehicle = nil rentedPlate = nil rentedModel = nil rentedModelHash = nil
                            TriggerServerEvent('22rental:refundMoney')  -- gère remboursement + suppression DB
                        else
                            Bridge.Notify(Config.Notifications.notRentedVehicle, 'error')
                        end
                    else
                        Bridge.Notify(Config.Notifications.noVehicleToReturn, 'error')
                    end
                end)
            end

            if dist1 < Config.InteractionDistance then
                ShowHelp(Config.HelpNotifications.returnVehicle)
                if IsControlJustPressed(1, 51) then ReturnVehicle() end
            end
            if dist2 < Config.InteractionDistance then
                ShowHelp(Config.HelpNotifications.returnVehicle)
                if IsControlJustPressed(1, 51) then ReturnVehicle() end
            end
        end

        Wait(sleep)
    end
end)

-- NUI : louer un véhicule
RegisterNUICallback('rentVehicle', function(data, cb)
    local model = data.model
    local price = tonumber(data.price)
    if not (model and price) then cb('ok') return end

    Bridge.TriggerCallback('22rental:getRentedVehicle', function(existing)
        if existing then
            Bridge.Notify(Config.Notifications.alreadyRented, 'inform')
            SetNewWaypoint(Config.DeletePed.coords.x, Config.DeletePed.coords.y)
        else
            local coord = GetAvailableSpawn()
            if coord then
                Bridge.TriggerCallback('22rental:checkMoney', function(ok)
                    if ok then
                        TriggerServerEvent('22rental:removeMoney', price)
                        local plate = Config.PlatePrefix .. tostring(math.random(Config.PlateMin, Config.PlateMax))
                        SpawnRentedVehicle(model, plate, coord)
                        Bridge.Notify(string.format(Config.Notifications.vehicleRented, model, price), 'success')
                        TriggerServerEvent('22rental:saveRentedVehicle', { model = model, plate = plate })
                    else
                        Bridge.Notify(Config.Notifications.notEnoughMoney, 'error')
                    end
                end, price)
            else
                Bridge.Notify(Config.Notifications.noSpawnAvailable, 'error')
            end
        end
    end)
    cb('ok')
end)

RegisterNUICallback('closeUI', function(data, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    cb('ok')
end)

-- Force retour (appelé par le serveur)
RegisterNetEvent('22rental:forceReturnVehicle')
AddEventHandler('22rental:forceReturnVehicle', function()
    if not rentedPlate then return end
    if rentedVehicle and DoesEntityExist(rentedVehicle) then
        if IsPedInVehicle(PlayerPedId(), rentedVehicle, false) then
            TaskLeaveVehicle(PlayerPedId(), rentedVehicle, 0)
        end
        NetworkFadeOutEntity(rentedVehicle, true, false)
        Wait(500)
        DeleteVehicle(rentedVehicle)
        SetEntityAsNoLongerNeeded(rentedVehicle)
    end
    rentedVehicle = nil rentedPlate = nil rentedModel = nil rentedModelHash = nil
    Bridge.Notify(Config.Notifications.vehicleRecovered, 'inform')
    TriggerServerEvent('22rental:deleteRentedVehicle')
end)
