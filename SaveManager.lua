-- SaveManager.lua
local HttpService = game:GetService("HttpService")
local SaveManager = {
    Folder = "ObsidianConfigs"
}

function SaveManager:SetLibrary(lib)
    self.Library = lib
end

function SaveManager:SetFolder(folderName)
    self.Folder = folderName
    if isfolder and not isfolder(self.Folder) then
        makefolder(self.Folder)
    end
end

function SaveManager:GetConfigs()
    local list = {}
    if isfolder and isfolder(self.Folder) and listfiles then
        for _, file in ipairs(listfiles(self.Folder)) do
            local name = file:match("([^/\\]+)%.json$")
            if name then
                table.insert(list, name)
            end
        end
    end
    return list
end

function SaveManager:Save(name)
    if not name or name == "" then return end
    self:SetFolder(self.Folder)

    local data = {}
    for flag, obj in pairs(self.Library.Flags) do
        if obj.Type == "Toggle" or obj.Type == "Input" or obj.Type == "Dropdown" then
            data[flag] = obj.Value
        elseif obj.Type == "ColorPicker" then
            data[flag] = { R = obj.Value.R, G = obj.Value.G, B = obj.Value.B }
        end
    end

    if writefile then
        writefile(self.Folder .. "/" .. name .. ".json", HttpService:JSONEncode(data))
    end
end

function SaveManager:Load(name)
    if not name or name == "" then return end
    local path = self.Folder .. "/" .. name .. ".json"
    if isfile and isfile(path) and readfile then
        local success, decoded = pcall(function()
            return HttpService:JSONDecode(readfile(path))
        end)
        if success and type(decoded) == "table" then
            for flag, val in pairs(decoded) do
                local obj = self.Library.Flags[flag]
                if obj then
                    if obj.Type == "ColorPicker" and type(val) == "table" then
                        obj:SetValue(Color3.new(val.R, val.G, val.B))
                    else
                        obj:SetValue(val)
                    end
                end
            end
        end
    end
end

function SaveManager:Delete(name)
    if not name or name == "" then return end
    local path = self.Folder .. "/" .. name .. ".json"
    if isfile and isfile(path) and delfile then
        delfile(path)
    end
end

function SaveManager:BuildConfigSection(SettingTab)
    self:SetFolder(self.Folder)
    local ConfigGroup = SettingTab:AddGroupbox("Configuration")

    local NameInput = ConfigGroup:AddInput("ConfigName", {
        Placeholder = "Config 이름 입력..."
    })

    local ConfigDropdown = ConfigGroup:AddDropdown("ConfigList", {
        Text = "Config List",
        Values = self:GetConfigs()
    })

    ConfigGroup:AddButton({
        Text = "Save Config",
        Callback = function()
            local target = NameInput.Value ~= "" and NameInput.Value or ConfigDropdown.Value
            self:Save(target)
            ConfigDropdown:Refresh(self:GetConfigs())
        end
    })

    ConfigGroup:AddButton({
        Text = "Load Config",
        Callback = function()
            self:Load(ConfigDropdown.Value)
        end
    })

    ConfigGroup:AddButton({
        Text = "Delete Config",
        Callback = function()
            self:Delete(ConfigDropdown.Value)
            ConfigDropdown:Refresh(self:GetConfigs())
        end
    })

    ConfigGroup:AddButton({
        Text = "Refresh List",
        Callback = function()
            ConfigDropdown:Refresh(self:GetConfigs())
        end
    })
end

return SaveManager
