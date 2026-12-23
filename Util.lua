local ADDON_NAME, acs = ...

local PREFIXES = {
    [0] = "|cff33ff99ACS:|r ",
    [1] = "|cff33ff99ACSDebug:|r ",
    [2] = "|cff33ff99ACSVerbose:|r ",
}

function acs.Print(msg, level)
    level = level or 0
    local current = acs.db.settings and acs.db.settings.debugLevel or 0
    if level > current then return end
    print(PREFIXES[level] .. tostring(msg or ""))
end