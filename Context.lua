local ADDON_NAME, acs = ...
local Prune, Add, AddQuest, LogQuest, Location

acs.context = {}

local active = {}   -- Recent events that may have caused a cinematic
local quests = {}   -- Quest details, kept after the quest leaves the log

local STRENGTHS = { -- Base strengths of each category
    instanceBoss    = { strength = 100, window = 5 },
    questComplete   = { strength = 42,  window = 5 },
    questAccept     = { strength = 41,  window = 5 },
    questProgress   = { strength = 40,  window = 5 },
    worldBoss       = { strength = 20,  window = 5 },
    newMap          = { strength = 12,  window = 3 },
    newZone         = { strength = 11,  window = 3 },
    newIndoorZone   = { strength = 10,  window = 3 },
}

-- Removes any expired events and any event matching exact kind and id
function Prune(now, kind, id)
    for i = #active, 1, -1 do
        local e = active[i]
        if now > e.expiry or (e.kind == kind and e.id == id) then
            table.remove(active, i)
        end
    end
end

-- Add a new event. Remembers kind, id, time, expiry, and strength. window is the length of time an event stays a candidate.
-- Strength is a vague measurement of likelihood to be cutscene relevant
function Add(kind, id, bonus)
    local now = GetTime()
    Prune(now, kind, id)
    active[#active + 1] = {
        kind = kind,
        id = id,
        at = now,
        expiry = now + STRENGTHS[kind].window,
        strength = STRENGTHS[kind].strength + (bonus or 0),
    }
end

-- Stores quest details to persist after turnin
function LogQuest(id)
    local evaluation = acs.quest.Evaluate(id)
    if evaluation == acs.quest.Eval.Unknown then return end
    quests[id] = evaluation
end

function AddQuest(kind, id)
    local quest = quests[id]
    if not quest then
        acs.Print("Unknown quest, ignoring: " .. id, 1)
        return
    end
    if quest == acs.quest.Eval.Irrelevant then
        acs.Print("Ignored irrelevant quest " .. kind .. ": " .. id, 1)
        return
    end
    if quest == acs.quest.Eval.Special then
        Add(kind, id, 20)
    else
        Add(kind, id)
    end
end

function Location()
    local instanceId = select(8, GetInstanceInfo())
    local mapId = C_Map.GetBestMapForUnit("player") or 0
    return instanceId .. "|" .. mapId .. "|" .. GetZoneText()
end

function acs.context.KillBoss(id)
    if select(2, GetInstanceInfo()) == "none" then
        Add("worldBoss", id)
    else
        Add("instanceBoss", id)
    end
end

function acs.context.AcceptQuest(id)
    LogQuest(id)
    AddQuest("questAccept", id)
end

function acs.context.ProgressQuest(id)
    LogQuest(id)
    AddQuest("questProgress", id)
end

function acs.context.CompleteQuest(id)
    AddQuest("questComplete", id)
end

function acs.context.ChangeZoneNewArea()
    Add("newMap", 0)
end

function acs.context.ChangeZone()
    Add("newZone", 0)
end

function acs.context.ChangeZoneIndoors()
    Add("newIndoorZone", 0)
end

function acs.context.ScanQuestLog()
    for i = 1, C_QuestLog.GetNumQuestLogEntries() do
        local id = C_QuestLog.GetQuestIDForLogIndex(i)
        if id then
            LogQuest(id)
        end
    end
end

-- Keys for every recent event, most likely first
function acs.context.Candidates()
    Prune(GetTime())
    table.sort(active, function(a, b)
        if a.strength ~= b.strength then return a.strength > b.strength end
        return a.at > b.at
    end)

    local location, keys = Location(), {}
    for i, e in ipairs(active) do
        keys[i] = location .. "|" .. e.kind .. ":" .. e.id
    end
    return keys
end