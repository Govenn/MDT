----------------------------------------------------
-- POLICE MDT  |  config.lua  (Pscripts-style)
-- ESX-first configuration
----------------------------------------------------

Config = {}

----------------------------------------------------
-- FRAMEWORK (ESX recommended)
----------------------------------------------------
Config.Framework = 'esx'  -- 'auto', 'esx', 'qbcore'

Config.ESX = {
    -- ESX Legacy uses `users` + `identifier`
    usersTable       = 'users',
    ownedVehiclesTable = 'owned_vehicles',
    -- Column mapping if your ESX differs
    identifierColumn = 'identifier',
    firstnameColumn  = 'firstname',
    lastnameColumn   = 'lastname',
    dobColumn        = 'dateofbirth',
    jobColumn        = 'job',
    jobGradeColumn   = 'job_grade',
}

----------------------------------------------------
-- DEPARTMENT BRANDING
----------------------------------------------------
Config.Department = {
    nameLine1 = 'Los Santos',
    nameLine2 = 'Police Department',
    motto     = 'To Protect and To Serve',
    logoUrl   = 'assets/badge.png',
    dispatchChannel = 'LSPD Dispatch',
}

----------------------------------------------------
-- JOB ACCESS
----------------------------------------------------
Config.AllowedJobs = { 'police', 'sheriff', 'detective' }

-- Minimum grade for management sections (Garage buy, Permissions edit, etc.)
Config.ManagementMinGrade = 3

----------------------------------------------------
-- KEYBIND / ITEM
----------------------------------------------------
Config.OpenKey     = 'F9'
Config.OpenCommand = 'mdt'
Config.MDTItem     = 'scs_police_mdt'

----------------------------------------------------
-- UI
----------------------------------------------------
Config.UI = {
    defaultScale = 140,
    accentColor  = '#3b82f6',  -- Pscripts blue
    theme        = 'pscripts',
}

----------------------------------------------------
-- TABLET PROP
----------------------------------------------------
Config.Prop = {
    model     = 'prop_cs_tablet',
    boneIndex = 28422,
    offset    = { -0.05, 0.0, 0.0, 0.0, -90.0, 0.0 },
}

Config.Animation = {
    dict = 'amb@code_human_in_bus_passenger_idles@female@tablet@idle_a',
    clip = 'idle_a',
}

Config.RefreshInterval = 30000

----------------------------------------------------
-- JAIL / FINES (Judgments)
-- Requires esx_billing or custom — events below
----------------------------------------------------
Config.Jail = {
    enabled = true,
    event   = 'esx-qalle-jail:jailPlayer',  -- change to your jail script
    -- Alternative: 'police:server:JailPlayer'
}

Config.Fines = {
    enabled = true,
    event   = 'esx_billing:sendBill',       -- or your billing export
    society = 'society_police',
}

----------------------------------------------------
-- POLICE GARAGE (in-world + MDT management)
----------------------------------------------------
Config.Garage = {
    enabled = true,
    -- In-world garage zones (ox_lib zones / markers)
    locations = {
        {
            label = 'Mission Row Garage',
            coords = vec3(454.6, -1017.4, 28.4),
            radius = 3.0,
            job = 'police',
            minGrade = 0,
            spawn = vec4(438.4, -1018.3, 28.7, 90.0),
        },
    },
    -- Vehicles officers can take out (also seeded to mdt_garage_fleet on first start)
    defaultFleet = {
        { model = 'police3', label = 'Gauntlet Interceptor', plate = 'EL123PXR', minGrade = 0 },
        { model = 'police',  label = 'Cruiser',              plate = 'LSPD002', minGrade = 0 },
        { model = 'police2', label = 'Buffalo',              plate = 'LSPD003', minGrade = 2 },
    },
    buyVehicleAccount = 'bank',  -- ESX account for purchasing fleet vehicles
}

----------------------------------------------------
-- CHARGES (seeded to DB; editable in MDT Charges page)
----------------------------------------------------
Config.ChargeCategories = {
    { name = 'Robberies' },
    { name = 'Traffic' },
    { name = 'Violent Crimes' },
    { name = 'Drug Offenses' },
}

Config.Charges = {
    { category = 'Robberies', title = 'Fleeca Robbery', classification = 'Misdemeanor', fineMin = 100, fineMax = 10000, sentenceMin = 10, sentenceMax = 50 },
    { category = 'Robberies', title = 'Bank Robbery', classification = 'Felony', fineMin = 5000, fineMax = 50000, sentenceMin = 30, sentenceMax = 120 },
    { category = 'Traffic', title = 'Speeding', classification = 'Infraction', fineMin = 100, fineMax = 500, sentenceMin = 0, sentenceMax = 0 },
    { category = 'Traffic', title = 'Reckless Driving', classification = 'Misdemeanor', fineMin = 500, fineMax = 2000, sentenceMin = 0, sentenceMax = 10 },
    { category = 'Violent Crimes', title = 'Assault', classification = 'Misdemeanor', fineMin = 500, fineMax = 5000, sentenceMin = 5, sentenceMax = 30 },
    { category = 'Drug Offenses', title = 'Possession of Marijuana', classification = 'Misdemeanor', fineMin = 200, fineMax = 2000, sentenceMin = 0, sentenceMax = 15 },
}

----------------------------------------------------
-- PERMISSION NODES (rank editor in MDT)
----------------------------------------------------
Config.PermissionNodes = {
    { key = 'dashboard', label = 'Dashboard', children = {
        { key = 'dashboard.view', label = 'View Dashboard' },
        { key = 'dashboard.chat', label = 'Officer Chat' },
        { key = 'dashboard.bulletin', label = 'Bulletin Board' },
        { key = 'dashboard.search', label = 'Quick Search' },
    }},
    { key = 'dispatch', label = 'Dispatch', children = {
        { key = 'dispatch.view', label = 'View Dispatch' },
        { key = 'dispatch.assign', label = 'Assign Calls' },
        { key = 'dispatch.clear', label = 'Clear Calls' },
    }},
    { key = 'bolo', label = 'BOLOs', children = {
        { key = 'bolo.view', label = 'View BOLOs' },
        { key = 'bolo.create', label = 'Create BOLO' },
        { key = 'bolo.edit', label = 'Edit BOLO' },
        { key = 'bolo.resolve', label = 'Resolve BOLO' },
    }},
    { key = 'citizens', label = 'Citizens', children = {
        { key = 'citizens.view', label = 'View Citizens' },
        { key = 'citizens.notes', label = 'Manage Notes' },
    }},
    { key = 'reports', label = 'Reports', children = {
        { key = 'reports.view', label = 'View Reports' },
        { key = 'reports.create', label = 'Create Reports' },
        { key = 'reports.edit', label = 'Edit Reports' },
    }},
    { key = 'incidents', label = 'Incidents', children = {
        { key = 'incidents.view', label = 'View Incidents' },
        { key = 'incidents.create', label = 'Create Incidents' },
        { key = 'incidents.close', label = 'Close Incidents' },
    }},
    { key = 'charges', label = 'Charges', children = {
        { key = 'charges.view', label = 'View Charges DB' },
        { key = 'charges.edit', label = 'Edit Charges' },
    }},
    { key = 'judgments', label = 'Judgments', children = {
        { key = 'judgments.issue', label = 'Issue Judgments' },
    }},
    { key = 'management', label = 'Management', children = {
        { key = 'employees.manage', label = 'Manage Employees' },
        { key = 'garage.manage', label = 'Manage Garage' },
        { key = 'permissions.edit', label = 'Edit Permissions' },
        { key = 'logs.view', label = 'View Logs' },
    }},
}

-- Default permissions per grade (police job) — synced to DB on resource start
Config.DefaultGradePermissions = {
    [0] = { 'dashboard.view', 'dispatch.view', 'bolo.view', 'citizens.view', 'reports.view', 'incidents.view', 'charges.view' },
    [1] = { 'bolo.create', 'reports.create', 'incidents.create', 'judgments.issue', 'dashboard.chat' },
    [2] = { 'bolo.edit', 'reports.edit', 'incidents.close', 'citizens.notes', 'dispatch.assign' },
    [3] = { 'employees.manage', 'garage.manage', 'permissions.edit', 'logs.view', 'dashboard.bulletin' },
    [4] = { 'permissions.edit', 'garage.manage', 'charges.edit' },
}

----------------------------------------------------
-- REPORT TYPES
----------------------------------------------------
Config.ReportTypes = {
    'Incident Report', 'Arrest Report', 'Traffic Stop', 'Use of Force',
    'Search Warrant Execution', 'Other',
}

----------------------------------------------------
-- INCIDENT TAGS (suggestions)
----------------------------------------------------
Config.IncidentTagSuggestions = {
    'TRAFFIC', 'COLLISION', 'EMERGENCY', 'DANGEROUS', 'ARMED', 'IMPORTANT',
}

----------------------------------------------------
-- WEBHOOKS (optional)
----------------------------------------------------
Config.MugshotWebhook   = ''
Config.PortraitWebhook  = ''
Config.EvidenceWebhook  = ''

Config.MugshotRange     = 10.0
Config.MugshotPoseDelay = 400
Config.MugshotZoneCoords = vec3(0, 0, 0)
Config.MugshotZoneRadius = 1.5

----------------------------------------------------
-- CCTV / BODYCAM (unchanged)
----------------------------------------------------
Config.CCTV = {
    item = 'cctvcamera',
    prop = 'prop_cctv_cam_01a',
    placeDistance = 15.0,
    viewFov = 40.0,
    rotateStep = 5.0,
    viewHeadingOffset = 180.0,
    panRange = 60.0,
    tiltRange = 35.0,
    panSpeed = 0.6,
    tiltSpeed = 0.6,
}

Config.Bodycam = {
    item = 'bodycam',
}
