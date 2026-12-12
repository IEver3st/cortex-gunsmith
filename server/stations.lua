GunsmithStations = {}
local S = GunsmithStations

local function player(src)
    if GetResourceState('qbx_core') == 'started' then
        return exports.qbx_core:GetPlayer(src)
    elseif GetResourceState('qb-core') == 'started' then
        return exports['qb-core']:GetCoreObject().Functions.GetPlayer(src)
    elseif GetResourceState('es_extended') == 'started' then
        return exports.es_extended:getSharedObject().GetPlayerFromId(src)
    end
end

local function eligible(src, station)
    if station.ace and not IsPlayerAceAllowed(src, station.ace) then return false end
    if not station.jobs then return true end
    local object = player(src)
    if not object then return false end
    local job = object.PlayerData and object.PlayerData.job or object.getJob and object.getJob()
    if not job then return false end
    local grade = type(job.grade) == 'table' and job.grade.level or job.grade
    local minimum = station.jobs[job.name]
    return type(minimum) == 'number' and (tonumber(grade) or -1) >= minimum
end

function S.check(src, expected)
    if not next(Config.stations or {}) then return 0, 0 end
    local ped = GetPlayerPed(src)
    if ped == 0 then return nil, 'STATION' end
    local pos = GetEntityCoords(ped)
    local nearest, distance
    for i, point in ipairs(Config.stations) do
        local d = #(pos - point.coords)
        if d <= (point.radius or 2.0) and (not distance or d < distance) then nearest, distance = i, d end
    end
    if not nearest or expected and nearest ~= expected then return nil, 'STATION' end
    local station = Config.stations[nearest]
    if not eligible(src, station) then return nil, 'ACCESS' end
    local fee = station.price or 0
    if math.type(fee) ~= 'integer' or fee < 0 then return nil, 'UNSUPPORTED' end
    return nearest, fee
end

function S.pay(src, fee)
    if fee == 0 then return true end
    local object = player(src)
    if not object then return false end
    local reason = 'cortex-gunsmith'
    if object.Functions then
        if object.Functions.GetMoney and (tonumber(object.Functions.GetMoney('cash')) or 0) < fee then return false end
        if object.Functions.RemoveMoney('cash', fee, reason) ~= true then return false end
        return true, function() return object.Functions.AddMoney('cash', fee, reason) == true end
    end
    local before = object.getMoney()
    if before < fee then return false end
    object.removeMoney(fee, reason)
    if object.getMoney() ~= before - fee then return false end
    return true, function()
        local cash = object.getMoney()
        object.addMoney(fee, reason)
        return object.getMoney() == cash + fee
    end
end
