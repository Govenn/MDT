-- POLICE MDT | client_extensions.lua — Pscripts NUI bridges + garage

-- ── NUI: Pscripts features ──────────────────────────────────
local function nuiCb(name, serverCb, cb)
    lib.callback(serverCb, false, function(res) cb(res or {}) end)
end

RegisterNUICallback('getDashboardWidgets', function(_, cb)
    lib.callback('police_mdt:getDashboardWidgets', false, function(res) cb(res or {}) end)
end)

RegisterNUICallback('sendChat', function(data, cb)
    lib.callback('police_mdt:sendChat', false, function(res) cb(res or {}) end, data)
end)

RegisterNUICallback('createBulletin', function(data, cb)
    lib.callback('police_mdt:createBulletin', false, function(res) cb(res or {}) end, data)
end)

RegisterNUICallback('getIncidents', function(data, cb)
    lib.callback('police_mdt:getIncidents', false, function(res) cb(res or { results = res }) end, data.query)
end)

RegisterNUICallback('getIncident', function(data, cb)
    lib.callback('police_mdt:getIncident', false, function(res) cb(res or {}) end, data.id)
end)

RegisterNUICallback('createIncident', function(data, cb)
    lib.callback('police_mdt:createIncident', false, function(res) cb(res or {}) end, data)
end)

RegisterNUICallback('closeIncident', function(data, cb)
    lib.callback('police_mdt:closeIncident', false, function(res) cb(res or {}) end, data.id)
end)

RegisterNUICallback('deleteIncident', function(data, cb)
    lib.callback('police_mdt:deleteIncident', false, function(res) cb(res or {}) end, data.id)
end)

RegisterNUICallback('getChargesDb', function(data, cb)
    lib.callback('police_mdt:getChargesDb', false, function(res) cb(res or {}) end, data.category)
end)

RegisterNUICallback('saveCharge', function(data, cb)
    lib.callback('police_mdt:saveCharge', false, function(res) cb(res or {}) end, data)
end)

RegisterNUICallback('deleteCharge', function(data, cb)
    lib.callback('police_mdt:deleteCharge', false, function(res) cb(res or {}) end, data.id)
end)

RegisterNUICallback('issueJudgment', function(data, cb)
    lib.callback('police_mdt:issueJudgment', false, function(res) cb(res or {}) end, data)
end)

RegisterNUICallback('getNotes', function(data, cb)
    lib.callback('police_mdt:getNotes', false, function(res) cb(res or { results = res }) end, data.targetType, data.targetId)
end)

RegisterNUICallback('createNote', function(data, cb)
    lib.callback('police_mdt:createNote', false, function(res) cb(res or {}) end, data)
end)

RegisterNUICallback('deleteNote', function(data, cb)
    lib.callback('police_mdt:deleteNote', false, function(res) cb(res or {}) end, data.id)
end)

RegisterNUICallback('getEmployees', function(data, cb)
    lib.callback('police_mdt:getEmployees', false, function(res) cb({ results = res or {} }) end, data.query)
end)

RegisterNUICallback('saveEmployeeMeta', function(data, cb)
    lib.callback('police_mdt:saveEmployeeMeta', false, function(res) cb(res or {}) end, data)
end)

RegisterNUICallback('getPermissions', function(_, cb)
    lib.callback('police_mdt:getPermissions', false, function(res) cb({ results = res or {} }) end)
end)

RegisterNUICallback('savePermissions', function(data, cb)
    lib.callback('police_mdt:savePermissions', false, function(res) cb(res or {}) end, data)
end)

RegisterNUICallback('getPermissionNodes', function(_, cb)
    lib.callback('police_mdt:getPermissionNodes', false, function(res) cb({ nodes = res or {} }) end)
end)

RegisterNUICallback('getGarageFleet', function(data, cb)
    lib.callback('police_mdt:getGarageFleet', false, function(res) cb({ results = res or {} }) end, data.query)
end)

RegisterNUICallback('takeOutFleetVehicle', function(data, cb)
    lib.callback('police_mdt:takeOutFleetVehicle', false, function(res) cb(res or {}) end, data.id)
end)

RegisterNUICallback('getLogs', function(_, cb)
    lib.callback('police_mdt:getLogs', false, function(res) cb({ results = res or {} }) end)
end)

RegisterNUICallback('getApplications', function(_, cb)
    lib.callback('police_mdt:getApplications', false, function(res) cb({ results = res or {} }) end)
end)

RegisterNUICallback('quickSearch', function(data, cb)
    lib.callback('police_mdt:quickSearch', false, function(res) cb(res or {}) end, data.query)
end)

RegisterNUICallback('getEvidenceRegistry', function(data, cb)
    lib.callback('police_mdt:getEvidenceRegistry', false, function(res) cb({ results = res or {} }) end, data.query)
end)

RegisterNUICallback('registerEvidence', function(data, cb)
    lib.callback('police_mdt:registerEvidence', false, function(res) cb(res or {}) end, data)
end)

-- ── Fleet vehicle spawn ─────────────────────────────────────
RegisterNetEvent('police_mdt:client:spawnFleetVehicle', function(row)
    if not row or not row.model then return end
    local model = joaat(row.model)
    lib.requestModel(model)
    local ped = PlayerPedId()
    local spawn = Config.Garage and Config.Garage.locations and Config.Garage.locations[1] and Config.Garage.locations[1].spawn
    local x, y, z, h = 438.4, -1018.3, 28.7, 90.0
    if spawn then x, y, z, h = spawn.x, spawn.y, spawn.z, spawn.w end
    local veh = CreateVehicle(model, x, y, z, h, true, false)
    SetVehicleNumberPlateText(veh, row.plate or 'LSPD')
    SetEntityAsMissionEntity(veh, true, true)
  if row.fuel then SetVehicleFuelLevel(veh, row.fuel / 100.0 * 65.0) end
    if row.engine then SetVehicleEngineHealth(veh, row.engine) end
    if row.body then SetVehicleBodyHealth(veh, row.body) end
    TaskWarpPedIntoVehicle(ped, veh, -1)
    SetModelAsNoLongerNeeded(model)
end)

-- ── In-world police garage UI ───────────────────────────────
local garageOpen = false

local function openGarageSidebar()
    if garageOpen then return end
    garageOpen = true
    lib.callback('police_mdt:getGarageFleet', false, function(list)
        SetNuiFocus(true, true)
        SendNUIMessage({ action = 'openGarageSidebar', vehicles = list or {} })
    end, '')
end

local function closeGarageSidebar()
    garageOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'closeGarageSidebar' })
end

RegisterNUICallback('closeGarageSidebar', function(_, cb)
    closeGarageSidebar()
    cb({ ok = true })
end)

RegisterNUICallback('garageTakeOut', function(data, cb)
    lib.callback('police_mdt:takeOutFleetVehicle', false, function(res)
        if res and res.ok then closeGarageSidebar() end
        cb(res or {})
    end, data.id)
end)

if Config.Garage and Config.Garage.enabled then
    CreateThread(function()
        for _, loc in ipairs(Config.Garage.locations or {}) do
            lib.zones.sphere({
                coords = loc.coords,
                radius = loc.radius or 3.0,
                debug = false,
                onEnter = function()
                    lib.showTextUI('[E] Police Garage', { position = 'left-center' })
                end,
                onExit = function()
                    lib.hideTextUI()
                end,
                inside = function()
                    if IsControlJustReleased(0, 38) then openGarageSidebar() end
                end,
            })
        end
    end)
end
