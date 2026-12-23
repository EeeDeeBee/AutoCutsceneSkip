local ADDON_NAME, acs = ...

local UpdateContext

local contextualEvents = {
    ["BOSS_KILL"] = true,
    ["ZONE_CHANGED_NEW_AREA"] = true,
    ["ZONE_CHANGED_INDOORS"] = true,
    ["ZONE_CHANGED"] = true,
    ["QUEST_ACCEPTED"] = true,
    ["QUEST_WATCH_UPDATE"] = true,
    ["QUEST_TURNED_IN"] = true
}
local cinematicEvents = {
    ["CINEMATIC_START"] = true,
    ["PLAY_MOVIE"] = true
}
local instanceTypes = {
    ["party"] = true,
    ["raid"] = true,
    ["scenario"] = true
}
local postInit = false

local frame = CreateFrame("Frame")

frame:RegisterEvent("ADDON_LOADED")

for k in pairs(contextualEvents) do
    frame:RegisterEvent(k)
end
for k in pairs(cinematicEvents) do
    frame:RegisterEvent(k)
end

frame:SetScript("OnEvent", function(_, event, ...)
    -- First load
    if event == "ADDON_LOADED" then
        local name = ...
        if name == ADDON_NAME then
            acs.db.Init()
            acs.settings.Init()
            acs.context.Init()
            postInit = true
        end
    end
    if not postInit then return end

    acs.Print(event .. " fired", 2)

    -- Context handling
    if contextualEvents[event] then
        UpdateContext(event, ...)
    end

    -- Prerendered movies
    if event == "PLAY_MOVIE" then
        local movieId = ...

        acs.Print("Movie ID: " .. movieId, 1)
        if MovieFrame and MovieFrame:IsShown() then
            if acs.db.history.watchedMovies[movieId] and acs.db.settings.enabled then
                acs.Print(" Previously watched, skipping", 1)
                MovieFrame:StopMovie()
            else
                if not acs.db.history.watchedMovies[movieId] then -- Only necessary for nicer debug acs.Printing
                    acs.Print(" First time watching. Will be skipped from now on", 1)
                end
                acs.db.history.watchedMovies[movieId] = true
            end
        end

    -- In engine cutscenes
    elseif event == "CINEMATIC_START" then
        local _, instanceType = IsInInstance()
        local canBeCancelled = ...
        local checkHash, skipNextChecks = nil, false

        if canBeCancelled == false then return end

        -- (Doesn't seem to exist for any cutscenes even ones added after this function? Blizzard why)
        -- local hasSummary = (GetCurrentCinematicSummary() ~= nil)

        -- Instanced
        if instanceTypes[instanceType] then
            -- In order of priority, check:
            --  Did a boss die in the last 5 seconds?
            --  Did we start a quest in the last 5 seconds?
            --  Did we complete a quest associated with this instance in the last 5 seconds?
            --  Did we progress a quest associated with this instance in the last 5 seconds?
            --  Did our zone change in the last 5 seconds?
            --

            if acs.context.KilledBossRecently() and skipNextChecks == false and acs.context.currentMapQuests then
                checkHash = acs.Fnv1a("boss" .. acs.context.lastBossKilled)
                skipNextChecks = acs.db.history.watchedCinematics[checkHash] or false
            end

            if acs.context.AcceptedQuestRecently() and skipNextChecks == false then
                checkHash = acs.Fnv1a("acceptquest" .. acs.context.lastQuestAccepted)
                skipNextChecks = acs.db.history.watchedCinematics[checkHash] or false
            end

            if acs.context.CompletedQuestRecently() and skipNextChecks == false then
                checkHash = acs.Fnv1a("completequest" .. acs.context.lastQuestCompleted)
                skipNextChecks = acs.db.history.watchedCinematics[checkHash] or false
            end

            if acs.context.ProgressedQuestRecently() and skipNextChecks == false then
                checkHash = acs.Fnv1a("progressquest" .. acs.context.lastQuestProgressed)
                skipNextChecks = acs.db.history.watchedCinematics[checkHash] or false
            end

            if acs.context.ChangedZoneRecently() and skipNextChecks == false then
                checkHash = acs.Fnv1a("zonechange" .. GetSubZoneText())
                skipNextChecks = acs.db.history.watchedCinematics[checkHash] or false
            end
        end

        -- Open world

    end
end)

-- These events all indicate that some change in acs.context may be needed
function UpdateContext(event, ...)

    if event == "QUEST_ACCEPTED" then
        local questId = ...
        local questIsTask = C_QuestLog.IsQuestTask(questId)
        local questLogIndex = C_QuestLog.GetLogIndexForQuestID(questId)

        -- Ignore quests we don't care about
        if questIsTask then return end
        if not questLogIndex then return end

        acs.context.AcceptQuest(questId)
    end

    if event == "QUEST_TURNED_IN" then
        local questId = ...
        local questIsTask = C_QuestLog.IsQuestTask(questId)

        -- Ignore quests we don't care about
        if questIsTask then return end

        acs.context.CompleteQuest(questId)
    end

    if event == "QUEST_WATCH_UPDATE" then
        local questId = ...
        local questIsTask = C_QuestLog.IsQuestTask(questId)
        local questLogIndex = C_QuestLog.GetLogIndexForQuestID(questId)
        
        -- Ignore quests we don't care about
        if questIsTask then return end
        if not questLogIndex then return end

        acs.context.ProgressQuest(questId)
    end

    if event == "ZONE_CHANGED_NEW_AREA" then
        acs.context.UpdateCurrentMap()
    end
    
    if event == "ZONE_CHANGED_INDOORS" or event == "ZONE_CHANGED" then
        acs.context.ChangeZone()
    end

    if event == "BOSS_KILL" then
        local encounterId = ...
        acs.context.KillBoss(encounterId)
    end
end

