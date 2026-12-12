local catalog, settings = GunsmithCatalog, Config.packs or {}
local additions, imported, unresolved = {}, 0, 0
local resource = GetCurrentResourceName()
local function paths(name)
    local files, wildcard = {}, false
    local function add(path)
        if type(path) ~= 'string' or path:find('^[/\\]') or path:find('%.%.') or path:find('[:@]') or not path:lower():match('%.meta$') then return end
        if path:find('[*?]') then
            wildcard = true
            for i = 0, GetNumResourceMetadata(name, 'file') - 1 do
                local file = GetResourceMetadata(name, 'file', i)
                if file and not file:find('[*?]') then add(file) end
            end
        else
            files[path] = true
        end
    end
    for i = 0, GetNumResourceMetadata(name, 'data_file') - 1 do
        local kind = GetResourceMetadata(name, 'data_file', i)
        if kind == 'WEAPONINFO_FILE' or kind == 'WEAPONINFO_FILE_PATCH' then
            local raw = GetResourceMetadata(name, 'data_file_extra', i)
            if raw then
                local ok, value = pcall(json.decode, raw)
                add(ok and type(value) == 'table' and value[1] or ok and value or raw)
            end
        end
    end
    for _, path in ipairs((settings.files or {})[name] or {}) do add(path) end
    if wildcard and not next(files) then
        print(('[%s] No explicit .meta paths for %s. List the files in Config.packs.files[%q] and restart %s.'):format(resource, name, name, resource))
    end
    return files
end

if settings.enabled ~= false then
    for i = 0, GetNumResources() - 1 do
        local name = GetResourceByFindIndex(i)
        if name and GetResourceState(name) == 'started' and not (settings.ignore or {})[name] then
            for path in pairs(paths(name)) do
                local xml = LoadResourceFile(name, path)
                if xml and #xml <= 8388608 and xml:find('CWeaponInfo', 1, true) then
                    imported = imported + GunsmithReadPack(xml, additions, settings.components or {})
                elseif not xml then
                    print(('[%s] Could not read %s/%s'):format(resource, name, path))
                end
            end
        end
    end
end

for name, weapon in pairs(additions) do
    catalog.weapons[name] = weapon
    for _, part in ipairs(weapon.parts) do
        if part.item then
            catalog.items[part.item] = catalog.items[part.item] or { slot = part.slot, label = part.label }
        elseif not part.stock then unresolved = unresolved + 1 end
    end
end

local last = {}
lib.callback.register(resource .. ':packs', function(src)
    local now = GetGameTimer()
    if last[src] and now - last[src] < 2000 then return false end
    last[src] = now
    return additions
end)
AddEventHandler('playerDropped', function() last[source] = nil end)

local function registry(adapter)
    if adapter.name == 'ox' then return exports.ox_inventory:Items() end
    if adapter.name == 'qb' then return exports['qb-core']:GetCoreObject().Shared.Items end
    if adapter.name == 'esx' then return exports.es_extended:getSharedObject().GetItems() end
end

local function diagnose()
    local adapter = GunsmithBridge.pick()
    local ok, items = pcall(registry, adapter or {})
    local missing, mapped = {}, 0
    if ok and type(items) == 'table' then
        local aliases = {}
        for key, item in pairs(items) do
            local name = type(key) == 'string' and key or type(item) == 'table' and item.name
            if type(name) == 'string' then
                local id = name:lower():gsub('[-_]', '')
                aliases[id] = aliases[id] == nil and name or false
            end
        end
        for item in pairs(catalog.items) do
            local name = GunsmithBridge.itemName(item)
            if not items[name] then
                local alias = aliases[item:lower():gsub('[-_]', '')]
                if Config.autoItems and not Config.items[item] and alias then
                    Config.items[item] = alias
                    mapped = mapped + 1
                else
                    missing[#missing + 1] = name
                end
            end
        end
        GunsmithBridge.reset()
        table.sort(missing)
    end
    print(('[%s] %s | %d add-ons | %d unmapped options | %d inventory aliases | %s'):format(resource,
        adapter and adapter.name or 'not ready', imported, unresolved, mapped,
        type(items) ~= 'table' and 'no item registry' or #missing == 0 and 'all items present' or 'missing items: ' .. table.concat(missing, ', ')))
end
RegisterCommand('gunsmith_check', function(src) if src == 0 then diagnose() end end, true)
CreateThread(function() Wait(0); diagnose() end)
