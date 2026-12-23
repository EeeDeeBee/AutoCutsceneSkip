local ADDON_NAME, acs = ...

-- While true, cinematics are recorded and reported but never cancelled
local DRY_RUN = true

local frame = CreateFrame("Frame")
local postInit = false
local handlers = {}

-- Skip if ANY candidate is already known; otherwise store the strongest
local function ShouldSkip(keys)
    local seen = acs.db.history.watchedCinematics
    if not keys[1] then return false end

    for i, key in ipairs(keys) do
        if seen[key] then
            acs.Print("Matched candidate " .. i, 1)
            return true
        end
    end

    seen[keys[1]] = true
    return false
end

function handlers.BOSS_KILL(encounterId)
    acs.context.KillBoss(encounterId)
end

function handlers.QUEST_ACCEPTED(questId)
    acs.context.AcceptQuest(questId)
end

function handlers.QUEST_TURNED_IN(questId)
    acs.context.CompleteQuest(questId)
end

function handlers.QUEST_WATCH_UPDATE(questId)
    acs.context.ProgressQuest(questId)
end

function handlers.ZONE_CHANGED()
    acs.context.ChangeZone()
end

function handlers.ZONE_CHANGED_INDOORS()
    acs.context.ChangeZoneIndoors()
end

function handlers.ZONE_CHANGED_NEW_AREA()
    acs.context.ChangeZoneNewArea()
end

-- Read in quests from log after login or reload
function handlers.QUEST_LOG_UPDATE()
    acs.context.ScanQuestLog()
    frame:UnregisterEvent("QUEST_LOG_UPDATE")
end

function handlers.PLAY_MOVIE(movieId)
    if not (MovieFrame and MovieFrame:IsShown()) then return end

    local watched = acs.db.history.watchedMovies
    if not watched[movieId] then
        acs.Print("First time watching. Will be skipped from now on", 1)
        watched[movieId] = true
    elseif acs.db.settings.enabled then
        acs.Print("Previously watched, skipping", 1)
        MovieFrame:StopMovie()
    end
end

function handlers.CINEMATIC_START(canBeCancelled)
    if not canBeCancelled then return end

    local keys = acs.context.Candidates()
    for i, key in ipairs(keys) do
        acs.Print("Candidate " .. i .. ": " .. (key:gsub("|", "/")), 1)
    end

    if not (ShouldSkip(keys) and acs.db.settings.enabled) then return end

    if DRY_RUN then
        acs.Print("Would skip this cinematic", 1)
    else
        acs.Print("Previously watched, skipping", 1)
        C_Timer.After(0, CinematicFrame_CancelCinematic)
    end
end

frame:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        if ... == ADDON_NAME then
            acs.db.Init()
            acs.settings.Init()
            postInit = true
        end
        return
    end
    if not postInit then return end
 
    acs.Print(event .. " fired", 2)
    if handlers[event] then handlers[event](...) end
end)

frame:RegisterEvent("ADDON_LOADED")
for event in pairs(handlers) do
    frame:RegisterEvent(event)
end