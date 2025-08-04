local LDB = LibStub("LibDataBroker-1.1")
local icon = LibStub("LibDBIcon-1.0")
local AceGUI = LibStub("AceGUI-3.0")
local mainUIFrame = nil

BagHiderDB = BagHiderDB or {}

local function HideBags()
    for i = 0, 3 do
        local slot = _G["CharacterBag"..i.."Slot"]
        if slot then
            slot:Hide()
            slot:SetScript("OnShow", slot.Hide)
        end
    end
    if BagBarExpandToggle then BagBarExpandToggle:Hide() end
    if CharacterReagentBag0Slot then CharacterReagentBag0Slot:Hide() end
end

local function ShowBags()
    for i = 0, 3 do
        local slot = _G["CharacterBag"..i.."Slot"]
        if slot then
            slot:Show()
            slot:SetScript("OnShow", nil)
        end
    end
    if BagBarExpandToggle then BagBarExpandToggle:Show() end
    if CharacterReagentBag0Slot then CharacterReagentBag0Slot:Show() end
end

local function HideMainBackpack()
    if MainMenuBarBackpackButton then
        MainMenuBarBackpackButton:Hide()
    end
end

local function ShowMainBackpack()
    if MainMenuBarBackpackButton then
        MainMenuBarBackpackButton:Show()
    end
end

local function CreateMainUI()

    if mainUIFrame and mainUIFrame:IsShown() then
        mainUIFrame:Hide()
        return
    end

    local frame = AceGUI:Create("Frame")
    mainUIFrame = frame 

    frame:SetTitle("Bag Hider")
    frame:SetStatusText("Toggle your bags or options")
    frame:SetCallback("OnClose", function(widget)
        AceGUI:Release(widget)
        mainUIFrame = nil
    end)
    frame:SetLayout("Fill")
    frame:SetWidth(400)
    frame:SetHeight(260)

    local tabGroup = AceGUI:Create("TabGroup")
    tabGroup:SetLayout("Flow")
    tabGroup:SetTabs({
        { text = "Bags", value = "bags" },
        { text = "Options", value = "options" },
    })

    tabGroup:SetCallback("OnGroupSelected", function(container, event, group)
        container:ReleaseChildren()

        if group == "bags" then
            local check1 = AceGUI:Create("CheckBox")
            check1:SetLabel("Hide main backpack")
            check1:SetValue(BagHiderDB.hideBackpack)
            check1:SetCallback("OnValueChanged", function(_, _, val)
                BagHiderDB.hideBackpack = val
                if val then HideMainBackpack() else ShowMainBackpack() end
            end)
            container:AddChild(check1)

            local check2 = AceGUI:Create("CheckBox")
            check2:SetLabel("Hide secondary bags")
            check2:SetValue(BagHiderDB.hideBags)
            check2:SetCallback("OnValueChanged", function(_, _, val)
                BagHiderDB.hideBags = val
                if val then HideBags() else ShowBags() end
            end)
            container:AddChild(check2)

        elseif group == "options" then
            local minimapCheck = AceGUI:Create("CheckBox")
            minimapCheck:SetLabel("Show minimap button")
            minimapCheck:SetValue(not BagHiderDB.minimap.hide)
            minimapCheck:SetCallback("OnValueChanged", function(_, _, val)
                BagHiderDB.minimap.hide = not val
                if BagHiderDB.minimap.hide then
                    icon:Hide("BagHider")
                else
                    icon:Show("BagHider")
                end
            end)
            container:AddChild(minimapCheck)
        end
    end)

    frame:AddChild(tabGroup)
    tabGroup:SelectTab("bags")
end


local BagHider = {}
BagHider.frame = frame

BagHider.dataObject = LDB:NewDataObject("BagHider", {
    type = "launcher",
    icon = "Interface\\Icons\\inv_misc_bag_10",
    OnClick = function(_, button)
        CreateMainUI()
    end,
    OnTooltipShow = function(tooltip)
        tooltip:AddLine("Bag Hider")
        tooltip:AddLine("Click to show/hide options.")
    end,
})

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function()
    if BagHiderDB.minimap == nil then
        BagHiderDB.minimap = { hide = false }
    end
    icon:Register("BagHider", BagHider.dataObject, BagHiderDB.minimap)

    if BagHiderDB.hideBags == nil then BagHiderDB.hideBags = false end
    if BagHiderDB.hideBackpack == nil then BagHiderDB.hideBackpack = false end

    if BagHiderDB.hideBags then
        HideBags()
    else
        ShowBags()
    end

    if BagHiderDB.hideBackpack then
        HideMainBackpack()
    else
        ShowMainBackpack()
    end
end)

local backpackWatcher = CreateFrame("Frame")
backpackWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
backpackWatcher:RegisterEvent("BAG_UPDATE_DELAYED")
backpackWatcher:SetScript("OnEvent", function()
    if BagHiderDB.hideBackpack and MainMenuBarBackpackButton then
        MainMenuBarBackpackButton:Hide()
    end
end)

SLASH_BAGHIDER1 = "/bhf"
SlashCmdList["BAGHIDER"] = function()
    CreateMainUI()
end
