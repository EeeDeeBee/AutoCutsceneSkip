local ADDON_NAME, acs = ...
acs.settings = {}

local function GetDebugOptions()
    local container = Settings.CreateControlTextContainer()
    container:Add(0, "Off")
    container:Add(1, "Debug")
    container:Add(2, "Very debug")
    return container:GetData()
end

function acs.settings.Init()
    local category = Settings.RegisterVerticalLayoutCategory(ADDON_NAME)
    acs.settings.CategoryId = category:GetID()

    local enabled = Settings.RegisterAddOnSetting(category, "ACS_Enabled", "enabled",
        ACSSettings, "boolean", "Enable cutscene skipping", true)
    Settings.CreateCheckbox(category, enabled)

    local debugLevel = Settings.RegisterAddOnSetting(category, "ACS_DebugLevel", "debugLevel",
        ACSSettings, "number", "Debug level", 0)
    Settings.CreateDropdown(category, debugLevel, GetDebugOptions)

    Settings.RegisterAddOnCategory(category)
end