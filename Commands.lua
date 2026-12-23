local ADDON_NAME, acs = ...

function acs.HandleSlash(msg)
    msg = (msg or ""):lower():match("^%s*(%S*)")

    if msg == "enable" then
        acs.db.settings.enabled = true
        acs.Print("Enabled.")
    elseif msg == "disable" then
        acs.db.settings.enabled = false
        acs.Print("Disabled.")
    elseif msg == "status" then
        acs.Print(acs.db.settings.enabled and "Currently |cff00ff00enabled|r." or "Currently |cffff0000disabled|r.")
    elseif msg == "debug" then
        -- Adjust to whatever you want to test
        
    else
        C_SettingsUtil.OpenSettingsPanel(acs.settings.CategoryId)
    end
end

SLASH_AUTOCUTSCENESKIP1 = "/acs"
SlashCmdList["AUTOCUTSCENESKIP"] = acs.HandleSlash