local ADDON_NAME, acs = ...

acs.context = {}
-- Index of provided information, set up in the functions further down
-- acs.context.lastBossKilled           Encounter ID of last boss kill
-- acs.context.lastBossKilledTime       Time of last boss kill as a time()
-- acs.context.lastQuestAccepted        Quest ID of the last accepted quest
-- acs.context.lastQuestAcceptedTime    Time of the last quest accept as a time()
-- acs.context.lastQuestCompleted       Quest ID of the last completed quest
-- acs.context.lastQuestCompletedTime   Time of the last quest completion as a time()
-- acs.context.lastQuestProgressed      Quest ID of the last progressed quest
-- acs.context.lastQuestProgressedTime  Time of the last quest progression as a time()
-- acs.context.lastZoneChangeTime       Time of the last zone change as a time(). Note that zone change != area change
-- acs.context.questLog                 Table of current quests (including hidden), each in the format of C_QuestLog.GetInfo(id)
--                                      Also contains questLog.lastUpdate as the time of last update, as a time(). Loops with ipairs will skip this entry
-- acs.context.currentMap               Player's current map id
-- acs.context.currentMapQuests         Table containing quests on the current map. Updated when currentMap is updated, but may lag a few milliseconds behind a zone change

-- Set up all tables needed to track potentially relevent contextual information about the player's state
function acs.context.Init()
    acs.context.UpdateQuestLogQuests()
    acs.context.UpdateCurrentMap()
end

-- True if we killed a boss in the last 5 seconds, False otherwise
function acs.context.KilledBossRecently()
    return time() - (acs.context.lastBossKilledTime or 0) <= 5
end

-- True if we started a quest in the last 5 seconds, False otherwise
function acs.context.AcceptedQuestRecently()
    return time() - (acs.context.lastQuestAcceptedTime or 0) <= 5
end

-- True if we completed a quest in the last 5 seconds, False otherwise
function acs.context.CompletedQuestRecently()
    return time() - (acs.context.lastQuestCompletedTime or 0) <= 5
end

-- True if we progressed a quest in the last 5 seconds, False otherwise
function acs.context.ProgressedQuestRecently()
    return time() - (acs.context.lastQuestProgressedTime or 0) <= 5
end

-- True if we changed zone in the last 5 seconds, False otherwise
function acs.context.ChangedZoneRecently()
    return time() - (acs.context.lastZoneChangeTime or 0) <= 5
end

-- Register the supplied encounter id as the most recent boss killed
function acs.context.KillBoss(id)
    acs.context.lastBossKilled = id
    acs.context.lastBossKilledTime = time()
end

-- Register the supplied quest id as the most recent quest accepted
function acs.context.AcceptQuest(id)
    acs.context.lastQuestAccepted = id
    acs.context.lastQuestAcceptedTime = time()
    acs.context.UpdateQuestLogQuests()
end

-- Register the supplied quest id as the most recent quest completed
function acs.context.CompleteQuest(id)
    acs.context.lastQuestCompleted = id
    acs.context.lastQuestCompletedTime = time()
    acs.context.UpdateQuestLogQuests()
end

-- Register the supplied quest id as the most recent quest progressed
function acs.context.ProgressQuest(id)
    acs.context.lastQuestProgressed = id
    acs.context.lastQuestProgressedTime = time()
end

function acs.context.ChangeZone()
    acs.context.lastZoneChangeTime = time()
end

-- Update acs.context.currentMap with the current map ID. Also updates acs.context.currentMapQuests
function acs.context.UpdateCurrentMap()
    acs.context.currentMap = 0
    acs.context.currentMapQuests = {}
    local newMap = C_Map.GetBestMapForUnit("player")
    if newMap then
        acs.context.currentMap = newMap
        acs.context.currentMapQuests = C_QuestLog.GetQuestsOnMap(newMap)
    else
        C_Timer.After(0.5, acs.context.UpdateCurrentMap)
    end
end

-- Update acs.context.questLog with current non header quest log entries
function acs.context.UpdateQuestLogQuests(tryLimit)
    local numQuests = C_QuestLog.GetNumQuestLogEntries()
    local triesLeft = tryLimit or 5
    local out = {}

    if triesLeft < 1 then acs.context.questLog = {["lastUpdate"] = time()} end
    if numQuests > 0 then
        for i=1, numQuests do
            local info = C_QuestLog.GetInfo(i)
            if info and not info.isHeader then
                out[#out+1] = info
            end
        end
        out.lastUpdate = time()
        acs.context.questLog = out
    else
        C_Timer.After(0.5, function() acs.context.UpdateQuestLogQuests(triesLeft-1) end)
    end
end