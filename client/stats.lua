local STRUCT_BYTES = 64
local FIELD_OFFSETS = { damage = 1, speed = 9, capacity = 17, accuracy = 25, range = 33 }

local function read(native, weaponHash)
    if type(weaponHash) ~= 'number' then return nil end
    local buffer = string.rep('\0', STRUCT_BYTES)
    local found = Citizen.InvokeNative(native, weaponHash, buffer, Citizen.ReturnResultAnyway(), Citizen.ResultAsInteger())
    if not found or found == 0 then return nil end
    local out = {}
    for field, offset in pairs(FIELD_OFFSETS) do out[field] = string.unpack('<i4', buffer, offset) end
    return out
end

exports('weaponStats', function(weaponHash) return read(0xD92C739EE34C9EBA, weaponHash) end)
exports('componentStats', function(weaponHash) return read(0xB3CAF387AE12E9F8, weaponHash) end)
