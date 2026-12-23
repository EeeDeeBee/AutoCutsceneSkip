local ADDON_NAME, acs = ...

acs.quest = {}

acs.quest.Eval = {
    Special    = 2,
    Normal     = 1,
    Irrelevant = 0,
    Unknown    = -1
}

local SPECIAL_CLASSIFICATIONS = {
    [Enum.QuestClassification.Important] = true, -- 0
    [Enum.QuestClassification.Legendary] = true, -- 1
    [Enum.QuestClassification.Campaign]  = true, -- 2
    [Enum.QuestClassification.Meta]      = true, -- 4
    [Enum.QuestClassification.Questline] = true, -- 6
}

local IRRELEVANT_CLASSIFICATIONS = {
    [Enum.QuestClassification.Calling]        = true, -- 3 (Shadowlands Callings)
    [Enum.QuestClassification.Recurring]      = true, -- 5 (Repeatable/Recurring)
    [Enum.QuestClassification.BonusObjective] = true, -- 8 (WoD–Present Bonus Objectives)
    [Enum.QuestClassification.Threat]         = true, -- 9 (BfA N'Zoth Assaults)
    [Enum.QuestClassification.WorldQuest]     = true, -- 10 (Legion–Present World Quests)
}

local SPECIAL_QUEST_TYPES = {
    [83]  = true, -- Legendary
    [98]  = true, -- Scenario (often triggers in-engine scenes)
    [107] = true, -- Artifact (Legion class hall / weapon lines)
    [282] = true, -- Important
    [284] = true, -- Meta Quest
    [292] = true, -- Important Quest (No Abandon)
}

-- Returns acs.quest.Eval.Special / Normal / Irrelevant / Unknown
function acs.quest.Evaluate(id)
    local index = C_QuestLog.GetLogIndexForQuestID(id)
    local info = index and C_QuestLog.GetInfo(index)

    if not info then return acs.quest.Eval.Unknown end

    if (info.frequency or 0) ~= 0 or info.isTask or info.isHidden or info.isBounty or info.isInternalOnly or info.isHeader then
        return acs.quest.Eval.Irrelevant
    end

    if (info.campaignID or 0) ~= 0 or info.isStory or info.overridesSortOrder then
        return acs.quest.Eval.Special
    end

    if info.questClassification then
        if SPECIAL_CLASSIFICATIONS[info.questClassification] then
            return acs.quest.Eval.Special
        end
        if IRRELEVANT_CLASSIFICATIONS[info.questClassification] then
            return acs.quest.Eval.Irrelevant
        end
    end

    -- Checks past here need extra calls

    local questType = C_QuestLog.GetQuestType(id)
    if questType and SPECIAL_QUEST_TYPES[questType] then
        return acs.quest.Eval.Special
    end

    if C_QuestLog.IsRepeatableQuest(id) or C_QuestLog.IsWorldQuest(id) or C_QuestLog.IsQuestCalling(id) then
        return acs.quest.Eval.Irrelevant
    end

    -- Keep this last. It's cached, so might vary and cause strangeness
    if C_QuestLine.GetQuestLineInfo(id) ~= nil then
        return acs.quest.Eval.Special
    end

    return acs.quest.Eval.Normal
end