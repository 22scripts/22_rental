local playerRentalData = {}

local function GetVehiclePrice(model)
    for _, v in ipairs(Config.Vehicles) do
        if v.model == model then return v.price end
    end
    return 0
end

local function SendDiscordWebhook(title, description, color)
    if not Config.DiscordWebhook.enabled then return end
    PerformHttpRequest(Config.DiscordWebhook.url, function() end, 'POST',
        json.encode({
            embeds = {{
                title       = title,
                description = description,
                color       = color,
                footer      = { text = Config.DiscordWebhook.footer .. ' - ' .. os.date('%d/%m/%Y %H:%M:%S') }
            }}
        }),
        { ['Content-Type'] = 'application/json' }
    )
end

local function GetSteamHex(source)
    for _, id in ipairs(GetPlayerIdentifiers(source)) do
        if string.sub(id, 1, 5) == 'steam' then return id end
    end
    return 'N/A'
end

Bridge.RegisterCallback('22rental:checkMoney', function(source, cb, amount)
    cb(Bridge.GetMoney(source) >= amount)
end)

Bridge.RegisterCallback('22rental:getRentedVehicle', function(source, cb)
    local identifier = Bridge.GetIdentifier(source)
    if not identifier then cb(nil) return end
    MySQL.Async.fetchAll('SELECT * FROM rented_vehicles WHERE identifier = @id', {
        ['@id'] = identifier
    }, function(result)
        cb(result and result[1] or nil)
    end)
end)

RegisterNetEvent('22rental:removeMoney')
AddEventHandler('22rental:removeMoney', function(amount)
    local src = source
    Bridge.RemoveMoney(src, amount)
    playerRentalData[src] = (playerRentalData[src] or 0) + amount
end)

-- Gère remboursement + suppression DB (appelé uniquement pour les retours normaux)
RegisterNetEvent('22rental:refundMoney')
AddEventHandler('22rental:refundMoney', function()
    local src        = source
    local identifier = Bridge.GetIdentifier(src)
    local fullName   = Bridge.GetFullName(src)
    local steamHex   = GetSteamHex(src)
    local coords     = GetEntityCoords(GetPlayerPed(src))

    MySQL.Async.fetchAll('SELECT model, plate FROM rented_vehicles WHERE identifier = @id', {
        ['@id'] = identifier
    }, function(result)
        if not result or not result[1] then return end
        local model  = result[1].model
        local plate  = result[1].plate
        local refund = GetVehiclePrice(model)

        if refund > 0 then
            Bridge.AddMoney(src, refund)
            Bridge.NotifyPlayer(src, string.format(Config.Notifications.refundReceived, refund), 'success')
        end

        MySQL.Async.execute('DELETE FROM rented_vehicles WHERE identifier = @id', { ['@id'] = identifier })
        MySQL.Async.execute(
            'INSERT INTO rental_history (identifier, model, plate, action, price) VALUES (@id, @model, @plate, @action, @price)',
            { ['@id'] = identifier, ['@model'] = model, ['@plate'] = plate, ['@action'] = 'returned', ['@price'] = refund }
        )
        playerRentalData[src] = nil

        SendDiscordWebhook('🔄 Véhicule rendu', string.format(
            '**Joueur:** %s\n**Steam Hex:** %s\n**Position:** %s, %s, %s\n**Véhicule:** %s\n**Plaque:** %s\n**Remboursement:** $%s',
            fullName, steamHex,
            math.floor(coords.x), math.floor(coords.y), math.floor(coords.z),
            model, plate, refund
        ), Config.DiscordWebhook.colors.returned)
    end)
end)

-- Suppression sans remboursement (force retour)
RegisterNetEvent('22rental:deleteRentedVehicle')
AddEventHandler('22rental:deleteRentedVehicle', function()
    local src        = source
    local identifier = Bridge.GetIdentifier(src)
    MySQL.Async.execute('DELETE FROM rented_vehicles WHERE identifier = @id', { ['@id'] = identifier })
    playerRentalData[src] = nil
end)

RegisterNetEvent('22rental:saveRentedVehicle')
AddEventHandler('22rental:saveRentedVehicle', function(vehicleData)
    local src        = source
    local identifier = Bridge.GetIdentifier(src)
    local fullName   = Bridge.GetFullName(src)
    local steamHex   = GetSteamHex(src)
    local coords     = GetEntityCoords(GetPlayerPed(src))
    local price      = GetVehiclePrice(vehicleData.model)

    MySQL.Async.execute(
        'INSERT INTO rented_vehicles (identifier, model, plate) VALUES (@id, @model, @plate)',
        { ['@id'] = identifier, ['@model'] = vehicleData.model, ['@plate'] = vehicleData.plate }
    )
    MySQL.Async.execute(
        'INSERT INTO rental_history (identifier, model, plate, action, price) VALUES (@id, @model, @plate, @action, @price)',
        { ['@id'] = identifier, ['@model'] = vehicleData.model, ['@plate'] = vehicleData.plate, ['@action'] = 'rented', ['@price'] = price }
    )

    SendDiscordWebhook('🚗 Nouveau véhicule loué', string.format(
        '**Joueur:** %s\n**Steam Hex:** %s\n**Position:** %s, %s, %s\n**Véhicule:** %s\n**Plaque:** %s\n**Prix:** $%s',
        fullName, steamHex,
        math.floor(coords.x), math.floor(coords.y), math.floor(coords.z),
        vehicleData.model, vehicleData.plate, price
    ), Config.DiscordWebhook.colors.rented)
end)

-- Suppression payante (pas un retour : le joueur paie pour supprimer)
RegisterNetEvent('22rental:deleteVehicle')
AddEventHandler('22rental:deleteVehicle', function(price)
    local src        = source
    local identifier = Bridge.GetIdentifier(src)
    local fullName   = Bridge.GetFullName(src)
    local steamHex   = GetSteamHex(src)
    local coords     = GetEntityCoords(GetPlayerPed(src))

    MySQL.Async.fetchAll('SELECT model, plate FROM rented_vehicles WHERE identifier = @id', {
        ['@id'] = identifier
    }, function(result)
        if not result or not result[1] then return end
        SendDiscordWebhook('❌ Véhicule supprimé', string.format(
            '**Joueur:** %s\n**Steam Hex:** %s\n**Position:** %s, %s, %s\n**Véhicule:** %s\n**Plaque:** %s\n**Coût:** $%s',
            fullName, steamHex,
            math.floor(coords.x), math.floor(coords.y), math.floor(coords.z),
            result[1].model, result[1].plate, price
        ), Config.DiscordWebhook.colors.deleted)

        Bridge.AddGovernmentMoney(price)

        MySQL.Async.execute('DELETE FROM rented_vehicles WHERE identifier = @id', { ['@id'] = identifier })
        MySQL.Async.execute(
            'INSERT INTO rental_history (identifier, model, plate, action, price) VALUES (@id, @model, @plate, @action, @price)',
            { ['@id'] = identifier, ['@model'] = result[1].model, ['@plate'] = result[1].plate, ['@action'] = 'deleted', ['@price'] = price }
        )
        playerRentalData[src] = nil
    end)
end)

AddEventHandler('playerDropped', function()
    playerRentalData[source] = nil
end)
