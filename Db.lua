local ADDON_NAME, acs = ...
acs.db = {}

function acs.db.Init()
    ACSSettings = ACSSettings or {}
    ACSHistory = ACSHistory or {}

    if ACSSettings.enabled == nil then ACSSettings.enabled = true end
    ACSSettings.debugLevel = ACSSettings.debugLevel or 0

    ACSHistory.version = ACSHistory.version or 1
    ACSHistory.watchedMovies = ACSHistory.watchedMovies or {}
    ACSHistory.watchedCinematics = ACSHistory.watchedCinematics or {}

    acs.db.settings = ACSSettings
    acs.db.history = ACSHistory
end