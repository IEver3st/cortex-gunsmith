local catalog = GunsmithCatalog
local templates = {}
for _, weapon in pairs(catalog.weapons) do
    for _, part in ipairs(weapon.parts) do
        local old = templates[part.component]
        if old and old.item ~= part.item then
            templates[part.component] = { slot = part.slot, label = part.label }
        else
            templates[part.component] = part
        end
    end
end

local anchors = {
    WAPClip = 'mag', WAPFlshLasr = 'light', WAPSupp = 'muzzle', WAPScop = 'optic',
    WAPGrip = 'grip', WAPBarrel = 'barrel', WAPMuzz = 'muzzle', WAPFlsh = 'light'
}

local function title(name)
    return (name:gsub('^WEAPON_', ''):gsub('^COMPONENT_', ''):gsub('_', ' '):sub(1, 48))
end

local function parseParts(body, overrides)
    local parts, seen, mapped, counts = {}, {}, {}, {}
    local points = body:match('<AttachPoints%s*>(.-)</AttachPoints>') or ''
    for bone, block in points:gmatch('<AttachBone>%s*([%w_]+)%s*</AttachBone>.-<Components%s*>(.-)</Components>') do
        local anchor = anchors[bone:gsub('_%d+$', '')]
        for entry in block:gmatch('<Item[%s>](.-)</Item>') do
            local name = entry:match('<Name>%s*([%w_]+)%s*</Name>')
            if name and #name <= 64 and not seen[name] then
                name = name:upper()
                local base = templates[name] or {}
                local custom = overrides[name] or {}
                local slot = custom.slot or base.slot or anchor
                local stock = entry:match('<Default%s+value="true"') ~= nil
                local item = not stock and (custom.item or base.item) or nil
                if GunsmithRules.SLOT_INDEX[slot] and (counts[slot] or 0) < 62 then
                    seen[name] = true
                    counts[slot] = (counts[slot] or 0) + 1
                    if item and mapped[item] then item = nil end
                    if item then mapped[item] = true end
                    parts[#parts+1] = { component = name, slot = slot, bone = bone, stock = stock or nil,
                        label = custom.label or base.label or title(name), item = item }
                end
            end
        end
    end
    return parts
end

function GunsmithReadPack(xml, destination, overrides)
    local count = 0
    xml = xml:gsub('<!%-%-.-%-%->', '')
    local marker = '<Item%s+type="CWeaponInfo"%s*>'
    local _, first = xml:find(marker)
    while first do
        local last, following = xml:find(marker, first + 1)
        local body = xml:sub(first + 1, last and last - 1 or -1)
        first = following
        local name = body:match('<Name>%s*([%w_]+)%s*</Name>')
        name = name and name:upper()
        if name and name:match('^WEAPON_') and #name <= 48 and not catalog.weapons[name] and not destination[name] then
            local group = (body:match('<Group>%s*GROUP_([%w_]+)') or 'custom'):lower()
            local tints = body:match('<TintSpecValues%s+ref="TINT_DEFAULT"') and 'set1' or nil
            local parts = parseParts(body, overrides)
            if group ~= 'digiscanner' and (tints or #parts > 0) then
                destination[name] = { label = title(name), group = group, tints = tints, parts = parts }
                count = count + 1
            end
        end
    end
    return count
end
