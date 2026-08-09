-- POLICE MDT | server_extensions.lua — Pscripts-style features
-- Loaded after server.lua (uses same Framework globals from parent scope when merged,
-- but helpers are re-declared here for standalone load)

local function extGetJob(src)
    if FrameworkName == 'esx' and Framework then
        local x = Framework.GetPlayerFromId(src)
        return x and x.job and x.job.name
    elseif FrameworkName == 'qbcore' and Framework then
        local p = Framework.Functions.GetPlayer(src)
        return p and p.PlayerData.job.name
    end
    return nil
end

local function extGetIdentifier(src)
    if FrameworkName == 'esx' and Framework then
        local x = Framework.GetPlayerFromId(src)
        return x and x.identifier
    elseif FrameworkName == 'qbcore' and Framework then
        local p = Framework.Functions.GetPlayer(src)
        return p and p.PlayerData.citizenid
    end
    return nil
end

local function extGetName(src)
    if FrameworkName == 'esx' and Framework then
        local x = Framework.GetPlayerFromId(src)
        if x and x.getName then return x.getName() end
    end
    return GetPlayerName(src)
end

local function extAllowed(src)
    local job = extGetJob(src)
    for _, j in ipairs(Config.AllowedJobs) do
        if job == j then return true end
    end
    return false
end

local function extLog(action, officerName, officerId, details)
    MySQL.insert.await('INSERT INTO `mdt_logs` (action, officer_name, officer_identifier, details) VALUES (?, ?, ?, ?)', {
        action, officerName or 'Unknown', officerId or '', details or ''
    })
end

-- ── Seed config data on start ───────────────────────────────
CreateThread(function()
    Wait(4000)
    for _, cat in ipairs(Config.ChargeCategories or {}) do
        MySQL.insert.await('INSERT IGNORE INTO `mdt_charge_categories` (name) VALUES (?)', { cat.name })
    end
    for _, ch in ipairs(Config.Charges or {}) do
        local catId = MySQL.scalar.await('SELECT id FROM `mdt_charge_categories` WHERE name = ?', { ch.category })
        if catId then
            local exists = MySQL.scalar.await('SELECT id FROM `mdt_charges` WHERE title = ? AND category_id = ?', { ch.title, catId })
            if not exists then
                MySQL.insert.await('INSERT INTO `mdt_charges` (category_id, title, classification, fine_min, fine_max, sentence_min, sentence_max) VALUES (?, ?, ?, ?, ?, ?, ?)', {
                    catId, ch.title, ch.classification or 'Misdemeanor',
                    ch.fineMin or 0, ch.fineMax or 0, ch.sentenceMin or 0, ch.sentenceMax or 0
                })
            end
        end
    end
    if Config.Garage and Config.Garage.defaultFleet then
        for _, v in ipairs(Config.Garage.defaultFleet) do
            local exists = MySQL.scalar.await('SELECT id FROM `mdt_garage_fleet` WHERE plate = ?', { v.plate })
            if not exists then
                MySQL.insert.await('INSERT INTO `mdt_garage_fleet` (model, label, plate, job, min_grade, fuel, engine, body, status, stored) VALUES (?, ?, ?, ?, ?, 100, 1000, 1000, "IN_GARAGE", 1)', {
                    v.model, v.label, v.plate, v.job or 'police', v.minGrade or 0
                })
            end
        end
    end
    print('^2[POLICE MDT] Pscripts extensions seeded.^7')
end)

-- ── Dashboard widgets ───────────────────────────────────────
lib.callback.register('police_mdt:getDashboardWidgets', function(source)
    if not extAllowed(source) then return {} end
    local chat = MySQL.query.await('SELECT id, author_name, message, image_url, created_at FROM `mdt_chat` ORDER BY id DESC LIMIT 30', {}) or {}
    local incidents = MySQL.query.await('SELECT id, title, description, status, author_name, created_at FROM `mdt_incidents` ORDER BY created_at DESC LIMIT 5', {}) or {}
    local bolos = MySQL.query.await('SELECT id, title, subject_name, description, status, issued_by, created_at FROM `mdt_bolos` ORDER BY created_at DESC LIMIT 5', {}) or {}
    local bulletins = MySQL.query.await('SELECT id, title, content, author_name, created_at FROM `mdt_bulletins` ORDER BY created_at DESC LIMIT 10', {}) or {}
    return { chat = chat, incidents = incidents, bolos = bolos, bulletins = bulletins }
end)

lib.callback.register('police_mdt:sendChat', function(source, data)
    if not extAllowed(source) then return { ok = false } end
    local id = extGetIdentifier(source)
    local name = extGetName(source)
    MySQL.insert.await('INSERT INTO `mdt_chat` (author_identifier, author_name, message, image_url) VALUES (?, ?, ?, ?)', {
        id, name, data.message or '', data.imageUrl or ''
    })
    return { ok = true }
end)

lib.callback.register('police_mdt:createBulletin', function(source, data)
    if not extAllowed(source) then return { ok = false } end
    MySQL.insert.await('INSERT INTO `mdt_bulletins` (title, content, author_name, author_identifier) VALUES (?, ?, ?, ?)', {
        data.title or 'Bulletin', data.content or '', extGetName(source), extGetIdentifier(source)
    })
    extLog('CREATE_BULLETIN', extGetName(source), extGetIdentifier(source), data.title)
    return { ok = true }
end)

-- ── Incidents ───────────────────────────────────────────────
lib.callback.register('police_mdt:getIncidents', function(source, query)
    if not extAllowed(source) then return {} end
    local sql = 'SELECT id, title, description, status, author_name, tags, expire_at, created_at FROM `mdt_incidents`'
    local params = {}
    if query and query ~= '' then
        sql = sql .. ' WHERE title LIKE ? OR description LIKE ?'
        local like = '%' .. query .. '%'
        params = { like, like }
    end
    sql = sql .. ' ORDER BY created_at DESC LIMIT 100'
    return MySQL.query.await(sql, params) or {}
end)

lib.callback.register('police_mdt:getIncident', function(source, id)
    if not extAllowed(source) then return nil end
    local row = MySQL.single.await('SELECT * FROM `mdt_incidents` WHERE id = ?', { id })
    if not row then return nil end
    row.citizens = MySQL.query.await('SELECT citizen_identifier, citizen_name FROM `mdt_incident_citizens` WHERE incident_id = ?', { id }) or {}
    row.vehicles = MySQL.query.await('SELECT plate FROM `mdt_incident_vehicles` WHERE incident_id = ?', { id }) or {}
    row.tags = json.decode(row.tags or '[]') or {}
    return row
end)

lib.callback.register('police_mdt:createIncident', function(source, data)
    if not extAllowed(source) then return { ok = false } end
    local id = MySQL.insert.await('INSERT INTO `mdt_incidents` (title, description, status, tags, expire_at, author_identifier, author_name) VALUES (?, ?, ?, ?, ?, ?, ?)', {
        data.title or 'Untitled',
        data.description or '',
        'OPEN',
        json.encode(data.tags or {}),
        data.expireAt or nil,
        extGetIdentifier(source),
        extGetName(source)
    })
    for _, c in ipairs(data.citizens or {}) do
        MySQL.insert.await('INSERT INTO `mdt_incident_citizens` (incident_id, citizen_identifier, citizen_name) VALUES (?, ?, ?)', { id, c.id or c.identifier, c.name or '' })
    end
    for _, p in ipairs(data.vehicles or {}) do
        MySQL.insert.await('INSERT INTO `mdt_incident_vehicles` (incident_id, plate) VALUES (?, ?)', { id, p })
    end
    extLog('CREATE_INCIDENT', extGetName(source), extGetIdentifier(source), data.title)
    return { ok = true, id = id }
end)

lib.callback.register('police_mdt:closeIncident', function(source, id)
    if not extAllowed(source) then return { ok = false } end
    MySQL.update.await('UPDATE `mdt_incidents` SET status = ? WHERE id = ?', { 'CLOSED', id })
    extLog('CLOSE_INCIDENT', extGetName(source), extGetIdentifier(source), tostring(id))
    return { ok = true }
end)

lib.callback.register('police_mdt:deleteIncident', function(source, id)
    if not extAllowed(source) then return { ok = false } end
    MySQL.query.await('DELETE FROM `mdt_incident_citizens` WHERE incident_id = ?', { id })
    MySQL.query.await('DELETE FROM `mdt_incident_vehicles` WHERE incident_id = ?', { id })
    MySQL.query.await('DELETE FROM `mdt_incidents` WHERE id = ?', { id })
    return { ok = true }
end)

-- ── Charges DB ──────────────────────────────────────────────
lib.callback.register('police_mdt:getChargesDb', function(source, categoryFilter)
    if not extAllowed(source) then return {} end
    local cats = MySQL.query.await('SELECT id, name FROM `mdt_charge_categories` ORDER BY name', {}) or {}
    local charges = MySQL.query.await('SELECT c.*, cat.name AS category_name FROM `mdt_charges` c JOIN `mdt_charge_categories` cat ON cat.id = c.category_id ORDER BY cat.name, c.title', {}) or {}
    if categoryFilter and categoryFilter ~= '' then
        local filtered = {}
        for _, c in ipairs(charges) do
            if c.category_name == categoryFilter then table.insert(filtered, c) end
        end
        charges = filtered
    end
    return { categories = cats, charges = charges }
end)

lib.callback.register('police_mdt:saveCharge', function(source, data)
    if not extAllowed(source) then return { ok = false } end
    if data.id then
        MySQL.update.await('UPDATE `mdt_charges` SET category_id=?, title=?, classification=?, fine_min=?, fine_max=?, sentence_min=?, sentence_max=? WHERE id=?', {
            data.categoryId, data.title, data.classification, data.fineMin, data.fineMax, data.sentenceMin, data.sentenceMax, data.id
        })
    else
        MySQL.insert.await('INSERT INTO `mdt_charges` (category_id, title, classification, fine_min, fine_max, sentence_min, sentence_max) VALUES (?,?,?,?,?,?,?)', {
            data.categoryId, data.title, data.classification, data.fineMin, data.fineMax, data.sentenceMin, data.sentenceMax
        })
    end
    return { ok = true }
end)

lib.callback.register('police_mdt:deleteCharge', function(source, id)
    if not extAllowed(source) then return { ok = false } end
    MySQL.query.await('DELETE FROM `mdt_charges` WHERE id = ?', { id })
    return { ok = true }
end)

-- ── Judgments ───────────────────────────────────────────────
lib.callback.register('police_mdt:issueJudgment', function(source, data)
    if not extAllowed(source) then return { ok = false } end
    local jid = MySQL.insert.await('INSERT INTO `mdt_judgments` (note, total_fine, total_sentence, issued_by, issued_by_identifier) VALUES (?, ?, ?, ?, ?)', {
        data.note or '', data.totalFine or 0, data.totalSentence or 0, extGetName(source), extGetIdentifier(source)
    })
    for _, c in ipairs(data.citizens or {}) do
        MySQL.insert.await('INSERT INTO `mdt_judgment_citizens` (judgment_id, citizen_identifier, citizen_name) VALUES (?, ?, ?)', { jid, c.id or c.identifier, c.name })
        if Config.Fines and Config.Fines.enabled and (data.totalFine or 0) > 0 then
            TriggerEvent(Config.Fines.event, c.id or c.identifier, Config.Fines.society, 'Court Fine', data.totalFine or 0)
        end
        if Config.Jail and Config.Jail.enabled and (data.totalSentence or 0) > 0 then
            TriggerClientEvent(Config.Jail.event, tonumber(c.serverId) or source, c.id, data.totalSentence)
        end
    end
    for _, ch in ipairs(data.charges or {}) do
        MySQL.insert.await('INSERT INTO `mdt_judgment_charges` (judgment_id, charge_title, fine, sentence) VALUES (?, ?, ?, ?)', {
            jid, ch.title or ch.charge_title, ch.fine or 0, ch.sentence or 0
        })
    end
    extLog('ISSUE_JUDGMENT', extGetName(source), extGetIdentifier(source), 'Fine: ' .. (data.totalFine or 0))
    return { ok = true, id = jid }
end)

-- ── Notes ───────────────────────────────────────────────────
lib.callback.register('police_mdt:getNotes', function(source, targetType, targetId)
    if not extAllowed(source) then return {} end
    return MySQL.query.await('SELECT * FROM `mdt_notes` WHERE target_type = ? AND target_id = ? ORDER BY created_at DESC', { targetType, targetId }) or {}
end)

lib.callback.register('police_mdt:createNote', function(source, data)
    if not extAllowed(source) then return { ok = false } end
    MySQL.insert.await('INSERT INTO `mdt_notes` (target_type, target_id, title, content, important, expire_at, author_name, author_identifier) VALUES (?,?,?,?,?,?,?,?)', {
        data.targetType, data.targetId, data.title or 'Note', data.content or '',
        data.important and 1 or 0, data.expireAt or nil, extGetName(source), extGetIdentifier(source)
    })
    return { ok = true }
end)

lib.callback.register('police_mdt:deleteNote', function(source, id)
    if not extAllowed(source) then return { ok = false } end
    MySQL.query.await('DELETE FROM `mdt_notes` WHERE id = ?', { id })
    return { ok = true }
end)

-- ── Employees ───────────────────────────────────────────────
lib.callback.register('police_mdt:getEmployees', function(source, query)
    if not extAllowed(source) then return {} end
    local out = {}
    for _, pid in ipairs(GetPlayers()) do
        local src = tonumber(pid)
        local job = extGetJob(src)
        if extAllowed(src) then
            local ident = extGetIdentifier(src)
            local meta = MySQL.single.await('SELECT callsign, status_code, on_duty FROM `mdt_officer_meta` WHERE identifier = ?', { ident }) or {}
            local ped = GetPlayerPed(src)
            local coords = GetEntityCoords(ped)
            table.insert(out, {
                serverId = src,
                name = extGetName(src),
                rank = FrameworkName == 'esx' and (Framework.GetPlayerFromId(src).job.grade_label or '') or 'Officer',
                callsign = meta.callsign or 'N/A',
                status = meta.status_code or 'STATUS 1',
                onDuty = meta.on_duty == 1,
                location = string.format('%.0f, %.0f', coords.x, coords.y),
                identifier = ident,
            })
        end
    end
  if query and query ~= '' then
        local filtered = {}
        local q = query:lower()
        for _, e in ipairs(out) do
            if e.name:lower():find(q) or (e.callsign or ''):lower():find(q) then table.insert(filtered, e) end
        end
        out = filtered
    end
    return out
end)

lib.callback.register('police_mdt:saveEmployeeMeta', function(source, data)
    if not extAllowed(source) then return { ok = false } end
    MySQL.insert.await('INSERT INTO `mdt_officer_meta` (identifier, callsign, status_code, on_duty, modified_by) VALUES (?,?,?,?,?) ON DUPLICATE KEY UPDATE callsign=VALUES(callsign), status_code=VALUES(status_code), on_duty=VALUES(on_duty), modified_by=VALUES(modified_by)', {
        data.identifier, data.callsign or '', data.statusCode or 'STATUS 1', data.onDuty and 1 or 0, extGetName(source)
    })
    return { ok = true }
end)

-- ── Permissions ─────────────────────────────────────────────
lib.callback.register('police_mdt:getPermissions', function(source)
    if not extAllowed(source) then return {} end
    return MySQL.query.await('SELECT * FROM `mdt_permissions` ORDER BY job, grade', {}) or {}
end)

lib.callback.register('police_mdt:savePermissions', function(source, data)
    if not extAllowed(source) then return { ok = false } end
    MySQL.insert.await('INSERT INTO `mdt_permissions` (job, grade, grade_label, permissions, modified_by) VALUES (?,?,?,?,?) ON DUPLICATE KEY UPDATE permissions=VALUES(permissions), grade_label=VALUES(grade_label), modified_by=VALUES(modified_by)', {
        data.job, data.grade, data.gradeLabel or '', json.encode(data.permissions or {}), extGetName(source)
    })
    return { ok = true }
end)

lib.callback.register('police_mdt:getPermissionNodes', function(source)
    return Config.PermissionNodes or {}
end)

-- ── Garage fleet ────────────────────────────────────────────
lib.callback.register('police_mdt:getGarageFleet', function(source, query)
    if not extAllowed(source) then return {} end
    local sql = 'SELECT * FROM `mdt_garage_fleet`'
    local params = {}
    if query and query ~= '' then
        sql = sql .. ' WHERE label LIKE ? OR plate LIKE ? OR model LIKE ?'
        local like = '%' .. query .. '%'
        params = { like, like, like }
    end
    return MySQL.query.await(sql .. ' ORDER BY label', params) or {}
end)

lib.callback.register('police_mdt:takeOutFleetVehicle', function(source, fleetId)
    if not extAllowed(source) then return { ok = false } end
    local row = MySQL.single.await('SELECT * FROM `mdt_garage_fleet` WHERE id = ?', { fleetId })
    if not row or row.stored ~= 1 then return { ok = false, error = 'Vehicle not available' } end
    MySQL.update.await('UPDATE `mdt_garage_fleet` SET stored = 0, status = ? WHERE id = ?', { 'OUT', fleetId })
    TriggerClientEvent('police_mdt:client:spawnFleetVehicle', source, row)
    return { ok = true }
end)

lib.callback.register('police_mdt:returnFleetVehicle', function(source, plate)
    if not extAllowed(source) then return { ok = false } end
    MySQL.update.await('UPDATE `mdt_garage_fleet` SET stored = 1, status = ? WHERE plate = ?', { 'IN_GARAGE', plate })
    return { ok = true }
end)

-- ── Logs & Applications ─────────────────────────────────────
lib.callback.register('police_mdt:getLogs', function(source)
    if not extAllowed(source) then return {} end
    return MySQL.query.await('SELECT * FROM `mdt_logs` ORDER BY created_at DESC LIMIT 200', {}) or {}
end)

lib.callback.register('police_mdt:getApplications', function(source)
    if not extAllowed(source) then return {} end
    return MySQL.query.await('SELECT * FROM `mdt_applications` ORDER BY created_at DESC LIMIT 100', {}) or {}
end)

lib.callback.register('police_mdt:quickSearch', function(source, query)
    if not extAllowed(source) or not query then return {} end
    local like = '%' .. query .. '%'
    local citizens = MySQL.query.await('SELECT identifier, CONCAT(firstname," ",lastname) AS name FROM users WHERE firstname LIKE ? OR lastname LIKE ? OR identifier LIKE ? LIMIT 5', { like, like, like }) or {}
    local vehicles = MySQL.query.await('SELECT plate, vehicle FROM owned_vehicles WHERE plate LIKE ? LIMIT 5', { like }) or {}
    local warrants = MySQL.query.await('SELECT id, subject_name FROM mdt_warrants WHERE subject_name LIKE ? LIMIT 5', { like }) or {}
    local bolos = MySQL.query.await('SELECT id, title FROM mdt_bolos WHERE title LIKE ? OR subject_name LIKE ? LIMIT 5', { like, like }) or {}
    return { citizens = citizens, vehicles = vehicles, warrants = warrants, bolos = bolos }
end)

-- ── Evidence registry (Pscripts style) ──────────────────────
lib.callback.register('police_mdt:getEvidenceRegistry', function(source, query)
    if not extAllowed(source) then return {} end
    local sql = 'SELECT id, locker_number, title, evidence_type, location, status, officer, perpetrator, created_at FROM `mdt_evidence`'
    local params = {}
    if query and query ~= '' then
        sql = sql .. ' WHERE title LIKE ? OR perpetrator LIKE ? OR officer LIKE ? OR CAST(locker_number AS CHAR) LIKE ?'
        local like = '%' .. query .. '%'
        params = { like, like, like, like }
    end
    return MySQL.query.await(sql .. ' ORDER BY created_at DESC LIMIT 100', params) or {}
end)

lib.callback.register('police_mdt:registerEvidence', function(source, data)
    if not extAllowed(source) then return { ok = false } end
    local nextLocker = MySQL.scalar.await('SELECT COALESCE(MAX(locker_number), 0) + 1 FROM `mdt_evidence`') or 1
    MySQL.insert.await('INSERT INTO `mdt_evidence` (locker_number, title, evidence_type, location, status, perpetrator, officer, notes) VALUES (?,?,?,?,?,?,?,?)', {
        data.lockerNumber or nextLocker, data.title or '', data.evidenceType or 'Physical Item',
        data.location or '', 'DEPOSITED', data.perpetrator or '', extGetName(source), data.notes or ''
    })
    extLog('register_evidence', extGetName(source), extGetIdentifier(source), data.title or '')
    return { ok = true }
end)
