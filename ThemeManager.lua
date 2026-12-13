-- ThemeManager.lua
local ThemeManager = {}

function ThemeManager:SetLibrary(lib)
    self.Library = lib
end

function ThemeManager:ApplyToTab(SettingTab)
    local Library = self.Library
    assert(Library, "ThemeManager: Library가 먼저 설정되어야 합니다.")

    local ThemeGroup = SettingTab:AddGroupbox("UI & Theme Colors")

    ThemeGroup:AddColorPicker("AccentColor", {
        Text = "UI Accent Color",
        Default = Library.Theme.AccentColor,
        Callback = function(color)
            Library.Theme.AccentColor = color
            Library:UpdateTheme()
        end
    })

    ThemeGroup:AddColorPicker("EmojiColor", {
        Text = "Tab Emoji Color",
        Default = Library.Theme.EmojiColor,
        Callback = function(color)
            Library.Theme.EmojiColor = color
            Library:UpdateTheme()
        end
    })

    ThemeGroup:AddColorPicker("ToggleBtnColor", {
        Text = "Mobile Toggle Color",
        Default = Library.Theme.ToggleBtnColor,
        Callback = function(color)
            Library.Theme.ToggleBtnColor = color
            Library:UpdateTheme()
        end
    })

    ThemeGroup:AddColorPicker("BackgroundColor", {
        Text = "UI Background",
        Default = Library.Theme.Background,
        Callback = function(color)
            Library.Theme.Background = color
            Library:UpdateTheme()
        end
    })

    ThemeGroup:AddKeybind("MenuKeybind", {
        Text = "Menu Keybind",
        Default = Library.MenuKeybind,
        Callback = function(key)
            Library.MenuKeybind = key
        end
    })
end

return ThemeManager
