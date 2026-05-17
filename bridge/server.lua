Bridge = {}

if Config.Framework == 'esx' then
    if Config.ESXMode == 'old' then
        ESX = nil
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
    else
        ESX = exports['es_extended']:getSharedObject()
    end
else
    QBCore = exports['qb-core']:GetCoreObject()
end

function Bridge.GetPlayer(source)
    if Config.Framework == 'esx' then
        return ESX.GetPlayerFromId(source)
    else
        return QBCore.Functions.GetPlayer(source)
    end
end

function Bridge.GetIdentifier(source)
    local player = Bridge.GetPlayer(source)
    if not player then return nil end
    if Config.Framework == 'esx' then
        return player.identifier
    else
        return player.PlayerData.citizenid
    end
end

function Bridge.GetFullName(source)
    local player = Bridge.GetPlayer(source)
    if not player then return '' end
    if Config.Framework == 'esx' then
        return player.getName()
    else
        local info = player.PlayerData.charinfo
        return info.firstname .. ' ' .. info.lastname
    end
end

function Bridge.GetMoney(source)
    local player = Bridge.GetPlayer(source)
    if not player then return 0 end
    if Config.Framework == 'esx' then
        return player.getMoney()
    else
        return player.Functions.GetMoney('cash')
    end
end

function Bridge.RemoveMoney(source, amount)
    local player = Bridge.GetPlayer(source)
    if not player then return end
    if Config.Framework == 'esx' then
        player.removeMoney(amount)
    else
        player.Functions.RemoveMoney('cash', amount, '22rental - location')
    end
end

function Bridge.AddMoney(source, amount)
    local player = Bridge.GetPlayer(source)
    if not player then return end
    if Config.Framework == 'esx' then
        player.addMoney(amount)
    else
        player.Functions.AddMoney('cash', amount, '22rental - remboursement')
    end
end

function Bridge.NotifyPlayer(source, message, notifyType)
    if Config.Framework == 'esx' then
        TriggerClientEvent('esx:showNotification', source, message)
    elseif Config.Framework == 'qbox' then
        TriggerClientEvent('ox_lib:notify', source, { description = message, type = notifyType or 'inform' })
    else
        TriggerClientEvent('QBCore:Notify', source, message, notifyType or 'primary')
    end
end

function Bridge.RegisterCallback(name, cb)
    if Config.Framework == 'esx' then
        ESX.RegisterServerCallback(name, cb)
    else
        QBCore.Functions.CreateCallback(name, cb)
    end
end

-- ESX : transfère au compte société (esx_addonaccount)
-- QB  : à implémenter selon votre script bancaire
function Bridge.AddGovernmentMoney(amount)
    if Config.Framework == 'esx' then
        TriggerEvent('esx_addonaccount:getSharedAccount', Config.GovernmentAccount, function(account)
            if account then account.addMoney(amount) end
        end)
    end
    -- QB : décommenter et adapter selon votre script bancaire
    -- else
    --     exports['qb-banking']:DepositMoney(Config.GovernmentAccount, amount)
end
