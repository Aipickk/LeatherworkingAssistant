local addonName, ns = ...
local L = ns.L

----------------------------------------------------------------------
-- Small wrappers so the addon works with both the modern C_ APIs and
-- the older global functions.
----------------------------------------------------------------------

function ns.GetSpellName(spellID)
    if C_Spell and C_Spell.GetSpellName then
        return C_Spell.GetSpellName(spellID)
    elseif GetSpellInfo then
        return (GetSpellInfo(spellID))
    end
end

function ns.GetSpellIcon(spellID)
    if C_Spell and C_Spell.GetSpellTexture then
        return C_Spell.GetSpellTexture(spellID)
    elseif GetSpellTexture then
        return GetSpellTexture(spellID)
    end
end

-- Item names can be missing until the client has loaded them. In that
-- case we ask the server for the data and return nil; the window refreshes
-- when the data arrives (GET_ITEM_INFO_RECEIVED or ITEM_DATA_LOAD_RESULT,
-- depending on the client), and also retries by itself every second for a
-- while in case neither event comes.
local waiting, retries = false, 0

local function WaitForItems()
    if waiting or retries >= 30 then
        return
    end
    waiting = true
    C_Timer.After(1, function()
        waiting = false
        retries = retries + 1
        if ns.Refresh then
            ns.Refresh()
        end
    end)
end

function ns.OnItemDataReceived()
    retries = 0
end

function ns.GetItemName(itemID)
    local name
    if C_Item and C_Item.GetItemNameByID then
        name = C_Item.GetItemNameByID(itemID)
    end
    if not name and GetItemInfo then
        -- On older clients this call also asks the server for the item.
        name = GetItemInfo(itemID)
    end
    if not name then
        if C_Item and C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(itemID)
        end
        WaitForItems()
    end
    return name
end

function ns.GetItemIcon(itemID)
    if C_Item and C_Item.GetItemIconByID then
        return C_Item.GetItemIconByID(itemID)
    elseif GetItemIcon then
        return GetItemIcon(itemID)
    end
end

-- Count in bags and bank (the bank only counts once it has been opened).
function ns.GetItemCount(itemID)
    if C_Item and C_Item.GetItemCount then
        return C_Item.GetItemCount(itemID, true) or 0
    elseif GetItemCount then
        return GetItemCount(itemID, true) or 0
    end
    return 0
end

----------------------------------------------------------------------
-- Leatherworking skill
----------------------------------------------------------------------

-- Returns skill, maxSkill, or nil if Leatherworking is not learned.
function ns.GetLeatherworkingSkill()
    if GetProfessions and GetProfessionInfo then
        local prof1, prof2 = GetProfessions()
        for _, index in pairs({ prof1, prof2 }) do
            local _, _, rank, maxRank, _, _, skillLine = GetProfessionInfo(index)
            if skillLine == ns.LEATHERWORKING_SKILL_LINE then
                return rank, maxRank
            end
        end
        return nil
    end

    -- Older clients: read the skill list and match the localized name.
    if GetNumSkillLines and GetSkillLineInfo then
        local wanted = ns.GetSpellName(ns.LEATHERWORKING_SPELL)
        for i = 1, GetNumSkillLines() do
            local name, isHeader, _, rank, _, _, maxRank = GetSkillLineInfo(i)
            if not isHeader and wanted and name == wanted then
                return rank, maxRank
            end
        end
    end
    return nil
end

----------------------------------------------------------------------
-- Route logic (no UI here, so it can be tested on its own)
----------------------------------------------------------------------

-- Index of the step to work on at this skill, or nil once at 300.
function ns.FindStepIndex(skill)
    for i, step in ipairs(ns.STEPS) do
        if skill < step.max then
            return i
        end
    end
    return nil
end

-- Crafts still needed to finish a step, assuming each craft gives
-- about the same number of points as the guide plans.
function ns.CraftsLeft(step, skill)
    local from = math.max(skill, step.min)
    if from >= step.max then
        return 0
    end
    local share = (step.max - from) / (step.max - step.min)
    return math.ceil(step.crafts * share)
end

-- Materials still needed for the rest of a step: { { itemID, need }, ... }
function ns.MaterialsLeft(step, skill)
    local crafts = ns.CraftsLeft(step, skill)
    local result = {}
    for _, mat in ipairs(step.mats) do
        local perCraft = mat[2] / step.crafts
        result[#result + 1] = { mat[1], math.ceil(perCraft * crafts) }
    end
    return result, crafts
end

-- Total materials from the current skill to 300, merged by item.
-- Returns a list sorted by the order items first appear in the route.
function ns.ShoppingList(skill)
    local list = {}
    local first = ns.FindStepIndex(skill)
    if not first then
        return list
    end

    local needs, order, made = {}, {}, {}
    local function Add(itemID, count)
        if count <= 0 then
            return
        end
        if not needs[itemID] then
            needs[itemID] = 0
            order[#order + 1] = itemID
        end
        needs[itemID] = needs[itemID] + count
    end

    for i = first, #ns.STEPS do
        local step = ns.STEPS[i]
        local mats, crafts = ns.MaterialsLeft(step, skill)
        for _, mat in ipairs(mats) do
            Add(mat[1], mat[2])
        end
        if step.product then
            made[step.product] = (made[step.product] or 0) + crafts
        end
    end

    -- Parts the route makes itself: only the missing ones stay on the list.
    local isPart, toBuy = {}, {}
    for _, part in ipairs(ns.PARTS or {}) do
        isPart[part.item] = true
        local need = (needs[part.item] or 0) - (made[part.item] or 0)
        if part.buy then
            toBuy[part.item] = need
        else
            local missing = need - ns.GetItemCount(part.item)
            if missing > 0 then
                list[#list + 1] = { part.item, missing, "craft" }
                for _, mat in ipairs(part.mats) do
                    Add(mat[1], mat[2] * missing)
                end
            end
        end
    end

    -- Extra crafts in the order the route first uses each part.
    local position = {}
    for i, itemID in ipairs(order) do
        position[itemID] = i
    end
    table.sort(list, function(a, b)
        return (position[a[1]] or 0) < (position[b[1]] or 0)
    end)

    for _, itemID in ipairs(order) do
        if not isPart[itemID] then
            list[#list + 1] = { itemID, needs[itemID], "buy" }
        elseif toBuy[itemID] then
            -- the route's own crafts count: buy only what they do not cover
            local need = toBuy[itemID]
            if need > 0 then
                list[#list + 1] = { itemID, need, "buy" }
            end
        end
    end
    return list
end

-- What this step makes that later steps use again.
-- Returns itemID, total needed later, first and last later step, and how
-- many the route makes from this step on.
function ns.KeepForLater(index)
    local step = ns.STEPS[index]
    if not (step and step.product) then
        return nil
    end
    local total, first, last, made = 0, nil, nil, step.crafts
    for i = index + 1, #ns.STEPS do
        if ns.STEPS[i].product == step.product then
            made = made + ns.STEPS[i].crafts
        end
        for _, mat in ipairs(ns.STEPS[i].mats) do
            if mat[1] == step.product then
                total = total + mat[2]
                first = first or ns.STEPS[i]
                last = ns.STEPS[i]
            end
        end
    end
    if total == 0 then
        return nil
    end
    return step.product, total, first, last, made
end

----------------------------------------------------------------------
-- Gear to craft and wear
----------------------------------------------------------------------

local ARMOR, QUIVER = 4, 11
local CLOTH, LEATHER, MAIL = 1, 2, 3

-- Can this class make good use of the item at its required level?
local function Suits(class, classID, subClassID, equipLoc, reqLevel)
    if classID == QUIVER then
        return class == "HUNTER"
    end
    if classID ~= ARMOR then
        return false
    end
    if equipLoc == "INVTYPE_CLOAK" then
        return true
    end
    if subClassID == LEATHER then
        if class == "ROGUE" or class == "DRUID" then
            return true
        end
        return (class == "HUNTER" or class == "SHAMAN") and reqLevel < 40
    end
    if subClassID == MAIL then
        if class == "HUNTER" or class == "SHAMAN" then
            return reqLevel >= 40
        end
        return (class == "WARRIOR" or class == "PALADIN") and reqLevel < 40
    end
    return false
end

local function ItemInfoInstant(itemID)
    local getter = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not getter then
        return nil
    end
    local _, _, _, equipLoc, _, classID, subClassID = getter(itemID)
    return classID, subClassID, equipLoc
end

-- Inventory slots for each kind of piece (bags hold quivers).
local SLOT_IDS = {
    INVTYPE_HEAD = { 1 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 },
    INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 },
    INVTYPE_HAND = { 10 }, INVTYPE_CLOAK = { 15 }, INVTYPE_QUIVER = { 20, 21, 22, 23 },
    INVTYPE_BAG = { 20, 21, 22, 23 },
}

local function RequiredLevel(itemID)
    local getter = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not getter then
        return nil
    end
    local _, _, _, _, minLevel = getter(itemID)
    return minLevel
end

local function IsEquipped(itemID)
    local check = (C_Item and C_Item.IsEquippedItem) or IsEquippedItem
    return check and check(itemID) and true or false
end

-- True when the player already has this piece (worn, in the bags or the bank),
-- or already wears something of the same or higher level in that slot.
local function AlreadyCovered(itemID, equipLoc, classID, reqLevel)
    if IsEquipped(itemID) or ns.GetItemCount(itemID) > 0 then
        return true
    end
    for _, slot in ipairs(SLOT_IDS[equipLoc] or {}) do
        local worn = GetInventoryItemID and GetInventoryItemID("player", slot)
        if worn then
            local wornClass = ItemInfoInstant(worn)
            local level = RequiredLevel(worn)
            local sameKind = classID ~= QUIVER or wornClass == QUIVER
            if sameKind and level and level >= reqLevel then
                return true
            end
        end
    end
    return false
end

local function KnowsRecipe(spellID)
    if IsPlayerSpell and IsPlayerSpell(spellID) then
        return true
    end
    return IsSpellKnown and IsSpellKnown(spellID) or false
end
ns.KnowsRecipe = KnowsRecipe

-- Up to "count" pieces the player can craft now and wear soon, one per slot.
-- Pieces the player already has, or slots already filled with gear of the
-- same or higher level, are left out.
-- Pieces whose recipe is known, that still give skill points, and of better
-- quality come first. Returns { { spell, item, level, quality, source, known }, ... }
function ns.GearSuggestions(skill, count)
    if not ns.GEAR or not UnitClass then
        return {}
    end
    local _, class = UnitClass("player")
    local level = UnitLevel("player") or 1
    local best = {}
    for _, g in ipairs(ns.GEAR) do
        local spell, item, learnAt, green, reqLevel, quality, source = unpack(g)
        if learnAt <= skill and reqLevel > 0 and reqLevel <= level + 3 and reqLevel >= level - 4 then
            local classID, subClassID, equipLoc = ItemInfoInstant(item)
            if classID and Suits(class, classID, subClassID, equipLoc, reqLevel)
                and not AlreadyCovered(item, equipLoc, classID, reqLevel) then
                local known = KnowsRecipe(spell)
                local score = (known and 1000 or 0) + (skill < green and 100 or 0) + quality * 10 + reqLevel
                local slot = equipLoc or tostring(classID)
                if not best[slot] or best[slot].score < score then
                    best[slot] = { spell = spell, item = item, level = reqLevel, quality = quality,
                        source = source, known = known, score = score }
                end
            end
        end
    end
    local list = {}
    for _, entry in pairs(best) do
        list[#list + 1] = entry
    end
    table.sort(list, function(a, b) return a.score > b.score end)
    while #list > (count or 3) do
        table.remove(list)
    end
    return list
end

-- The rank to train next, if the player is close to their current cap
-- and allowed to train it. Returns the rank table or nil.
function ns.NextRankHint(skill, maxSkill)
    if maxSkill >= ns.MAX_SKILL then
        return nil
    end
    for _, rank in ipairs(ns.RANKS) do
        if rank.max > maxSkill then
            if skill >= rank.learnAt then
                return rank
            end
            return nil
        end
    end
    return nil
end

----------------------------------------------------------------------
-- Opening next to the profession window
----------------------------------------------------------------------

local function ProfessionFrame()
    return _G.ProfessionsFrame or _G.TradeSkillFrame
end

local function IsOurProfessionOpen()
    if C_TradeSkillUI and C_TradeSkillUI.GetBaseProfessionInfo then
        local info = C_TradeSkillUI.GetBaseProfessionInfo()
        if info then
            if info.professionID == ns.SKILL_LINE or info.skillLineID == ns.SKILL_LINE then
                return true
            end
            local name = ns.GetSpellName(ns.PROFESSION_SPELL)
            if name and info.professionName == name then
                return true
            end
            return false
        end
    end
    if GetTradeSkillLine then
        local name = GetTradeSkillLine()
        return name ~= nil and name == ns.GetSpellName(ns.PROFESSION_SPELL)
    end
    return false
end

local autoOpened = false
local watcher, seenOpen, lastKey, suspended

-- Which profession the profession window shows (nil while it loads).
local function CurrentProfessionKey()
    if C_TradeSkillUI and C_TradeSkillUI.GetBaseProfessionInfo then
        local info = C_TradeSkillUI.GetBaseProfessionInfo()
        if info then
            return info.professionID or info.skillLineID or info.professionName
        end
    end
    if GetTradeSkillLine then
        return GetTradeSkillLine()
    end
    return nil
end

local function StopWatching()
    if watcher then
        watcher:Cancel()
        watcher = nil
    end
    seenOpen, lastKey = false, nil
end

local function OnProfessionClosed()
    if autoOpened and ns.HideAutoOpened then
        ns.HideAutoOpened()
    end
    autoOpened = false
    -- Closing the profession window closes the assistants with it. A
    -- window hidden for another profession stays closed, unless something
    -- else still wants it open (Fishing: the pole is still equipped).
    if suspended and ns.KeepAfterProfession and ns.KeepAfterProfession() and ns.ResumeWindow then
        ns.ResumeWindow()
    end
    suspended = false
    StopWatching()
end

-- A window already on screen for our profession (opened by hand, or
-- shown again on its tab) now follows the profession window and closes
-- with it.
local function Adopt()
    if not (ns.KeepAfterProfession and ns.KeepAfterProfession()) then
        autoOpened = true
    end
end

-- The profession window can switch from one profession to another with
-- its own tabs without closing. So while it is open, only the assistant of
-- the profession it shows stays on screen: ours opens next to it (or where
-- the player moved it) on our tab, and for any other tab the copy we
-- opened closes, while a window the player opened himself (minimap
-- button, command) is hidden until our tab comes back. Closing the
-- profession window closes the assistants with it. This runs only when the
-- shown profession changes, so the player can still open our window by
-- hand on another tab.
local function SyncWithProfession()
    local anchor = ProfessionFrame()
    local shown = anchor and anchor:IsShown()
    if not shown then
        if seenOpen then
            OnProfessionClosed()
        end
        return
    end
    seenOpen = true
    local key = CurrentProfessionKey()
    if key == nil or key == lastKey then
        return
    end
    lastKey = key
    if IsOurProfessionOpen() then
        if suspended then
            if ns.ResumeWindow then
                ns.ResumeWindow()
            end
            suspended = false
            Adopt()
        elseif ns.db.autoOpen and not autoOpened then
            if ns.IsWindowShown and ns.IsWindowShown() then
                Adopt()
            elseif ns.ShowNextTo then
                autoOpened = ns.ShowNextTo(anchor)
            end
        end
    elseif autoOpened then
        if ns.HideAutoOpened then
            ns.HideAutoOpened()
        end
        autoOpened = false
    elseif ns.SuspendWindow and ns.SuspendWindow() then
        suspended = true
    end
end

local function OnProfessionShown()
    SyncWithProfession()
    if not watcher and C_Timer and C_Timer.NewTicker then
        watcher = C_Timer.NewTicker(0.25, SyncWithProfession)
    end
end

----------------------------------------------------------------------
-- Saved settings
----------------------------------------------------------------------

local defaults = {
    autoOpen = true,
    shown = true,
    tab = "step",
    hideDone = false,
    showPrices = true,
}

local function InitDB()
    LeatherworkingAssistantDB = LeatherworkingAssistantDB or {}
    for key, value in pairs(defaults) do
        if LeatherworkingAssistantDB[key] == nil then
            LeatherworkingAssistantDB[key] = value
        end
    end
    ns.db = LeatherworkingAssistantDB
end

----------------------------------------------------------------------
-- Chat output
----------------------------------------------------------------------

function ns.Print(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cffc69b6d" .. L["TITLE"] .. "|r: " .. text)
end

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------

local eventFrame = CreateFrame("Frame")
local refreshQueued = false

-- Many events can fire at once (looting, crafting); refresh once.
function ns.QueueRefresh()
    if refreshQueued then
        return
    end
    refreshQueued = true
    C_Timer.After(0.2, function()
        refreshQueued = false
        if ns.Refresh then
            ns.Refresh()
        end
    end)
end

-- Some events do not exist in every client; skip those quietly.
local function SafeRegister(event)
    pcall(eventFrame.RegisterEvent, eventFrame, event)
end

eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "GET_ITEM_INFO_RECEIVED" or event == "ITEM_DATA_LOAD_RESULT" then
        ns.OnItemDataReceived()
        ns.QueueRefresh()
        return
    end
    if event == "TRADE_SKILL_SHOW" then
        C_Timer.After(0, OnProfessionShown)
        ns.QueueRefresh()
        return
    elseif event == "TRADE_SKILL_CLOSE" then
        OnProfessionClosed()
        return
    end
    if event == "ADDON_LOADED" and arg1 == addonName then
        InitDB()
    elseif event == "PLAYER_LOGIN" then
        ns.CreateUI()
        if ns.db.shown then
            ns.ShowWindow()
        end
    else
        ns.QueueRefresh()
    end
end)

eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
SafeRegister("SKILL_LINES_CHANGED")
SafeRegister("CHAT_MSG_SKILL")
SafeRegister("BAG_UPDATE_DELAYED")
SafeRegister("BANKFRAME_OPENED")
SafeRegister("GET_ITEM_INFO_RECEIVED")
SafeRegister("ITEM_DATA_LOAD_RESULT")
SafeRegister("TRADE_SKILL_LIST_UPDATE")
SafeRegister("PLAYER_LEVEL_UP")
SafeRegister("TRADE_SKILL_SHOW")
SafeRegister("TRADE_SKILL_CLOSE")
SafeRegister("PLAYER_EQUIPMENT_CHANGED")

----------------------------------------------------------------------
-- Slash commands and addon compartment
----------------------------------------------------------------------

SLASH_LEATHERWORKINGASSISTANT1 = "/lwa"
SLASH_LEATHERWORKINGASSISTANT2 = "/tdc"
SlashCmdList["LEATHERWORKINGASSISTANT"] = function(msg)
    msg = strlower(strtrim(msg or ""))
    if msg == "list" or msg == "courses" or msg == "shop" then
        ns.ShowWindow("shop")
    elseif msg == "reset" then
        ns.ResetPosition()
        ns.Print(L["RESET_DONE"])
    elseif msg == "minimap" or msg == "minicarte" then
        local m = ns.db.minimap or {}
        ns.SetMinimapButtonShown(m.hide == true)
    elseif msg == "help" or msg == "aide" or msg == "?" then
        ns.Print(L["HELP"])
    else
        ns.ToggleWindow()
    end
end

function LeatherworkingAssistant_OnAddonCompartmentClick()
    ns.ToggleWindow()
end
