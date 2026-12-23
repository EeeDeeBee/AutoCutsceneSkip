-- FNV-1a hash implementation
-- Some splitting necessary to avoid overflowing
local _, acs = ...

function acs.Fnv1a(msg)
    local h = 2166136261
    
    for i = 1, #msg do
        h = bit.bxor(h, msg:byte(i)) % 4294967296
        h = (h * 0x193 + (h % 256) * 16777216) % 4294967296
    end
    return h
end