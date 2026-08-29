-- Add our custom button to the global UI table
UnitPopupButtons["INVITE_TO_GUILD"] = { text = "Invite to Guild", dist = 0 }

-- Stick the button into the right menus, right before the Cancel option
local menusToModify = { "CHAT_ROSTER", "PLAYER", "TARGET", "PARTY", "WHO" }
for _, menuName in ipairs(menusToModify) do
    if UnitPopupMenus[menuName] then
        local cancelIndex = nil
        for i, val in ipairs(UnitPopupMenus[menuName]) do
            if val == "CANCEL" then
                cancelIndex = i
                break
            end
        end
        if cancelIndex then
            table.insert(UnitPopupMenus[menuName], cancelIndex, "INVITE_TO_GUILD")
        else
            table.insert(UnitPopupMenus[menuName], "INVITE_TO_GUILD")
        end
    end
end

-- Hide the button if the player doesn't actually have guild invite permissions
hooksecurefunc("UnitPopup_HideButtons", function()
    local dropdownMenu = UIDROPDOWNMENU_INIT_MENU
    if not dropdownMenu or not dropdownMenu.which then return end
    
    local which = dropdownMenu.which

    local isTargetMenu = false
    for _, menuName in ipairs(menusToModify) do
        if menuName == which then
            isTargetMenu = true
            break
        end
    end

    if isTargetMenu then
        if not CanGuildInvite() then
            for i, val in ipairs(UnitPopupMenus[which]) do
                if val == "INVITE_TO_GUILD" then
                    UnitPopupShown[i] = 0
                    break
                end
            end
        end
    end
end)

-- Handle the button click safely without breaking other addons
hooksecurefunc("UnitPopup_OnClick", function(self)
    local button = self.value
    if button ~= "INVITE_TO_GUILD" then return end

    local dropdownFrame = UIDROPDOWNMENU_INIT_MENU
    if not dropdownFrame then return end

    local name = dropdownFrame.name
    
    -- Fix for the WotLK social /who frame selection quirk
    if not name and WhoFrame and WhoFrame:IsShown() and WhoFrame.selectedName then
        name = WhoFrame.selectedName
    end

    -- Send the invite out
    if name and CanGuildInvite() then
        GuildInvite(name)
    end
end)

    
    -- Pass control seamlessly back to the default Blizzard UI engine
    return orig_UnitPopup_OnClick(self, ...)
end
