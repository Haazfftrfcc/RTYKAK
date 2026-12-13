-- Library.lua
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local Library = {
    Flags = {},
    Theme = {
        Background = Color3.fromRGB(18, 18, 20),      -- Obsidian 다크 배경
        MainColor = Color3.fromRGB(24, 24, 27),       -- 그룹박스/컨테이너 배경
        AccentColor = Color3.fromRGB(130, 90, 255),   -- 기본 포인트 컬러 (Obsidian 보라)
        OutlineBlack = Color3.fromRGB(0, 0, 0),       -- 리노리아 외곽 검정선
        OutlineGray = Color3.fromRGB(48, 48, 54),     -- 리노리아 내부 회색선
        TextColor = Color3.fromRGB(240, 240, 240),
        DarkText = Color3.fromRGB(160, 160, 165),
        EmojiColor = Color3.fromRGB(130, 90, 255),
        ToggleBtnColor = Color3.fromRGB(130, 90, 255)
    },
    Registry = {},
    MenuKeybind = Enum.KeyCode.RightShift,
    Toggled = true
}

-- 리노리아 특유의 검정+회색 이중 테두리 생성 함수
function Library:ApplyLinoriaBorder(frame, zindex)
    local blackStroke = Instance.new("UIStroke")
    blackStroke.Color = self.Theme.OutlineBlack
    blackStroke.Thickness = 2
    blackStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    blackStroke.Parent = frame

    local innerFrame = Instance.new("Frame")
    innerFrame.Name = "LinoriaInner"
    innerFrame.Size = UDim2.new(1, -2, 1, -2)
    innerFrame.Position = UDim2.new(0, 1, 0, 1)
    innerFrame.BackgroundTransparency = 1
    innerFrame.ZIndex = zindex or frame.ZIndex
    innerFrame.Parent = frame

    local grayStroke = Instance.new("UIStroke")
    grayStroke.Color = self.Theme.OutlineGray
    grayStroke.Thickness = 1
    grayStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    grayStroke.Parent = innerFrame

    return innerFrame
end

-- 테마 실시간 업데이트 등록
function Library:RegisterTheme(obj, prop, themeKey)
    table.insert(self.Registry, {Object = obj, Property = prop, Key = themeKey})
    obj[prop] = self.Theme[themeKey]
end

function Library:UpdateTheme()
    for _, item in ipairs(self.Registry) do
        if item.Object and item.Object.Parent then
            item.Object[item.Property] = self.Theme[item.Key]
        end
    end
end

-- 모바일/터치 드래그 지원 함수
function Library:MakeDraggable(dragPoint, mainFrame)
    local dragging, dragInput, dragStart, startPos
    dragPoint.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    dragPoint.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

function Library:CreateWindow(Config)
    local TitleText = Config.Title or "Obsidian"
    local WindowObj = { Tabs = {}, ActiveTab = nil }

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "ObsidianLinoriaUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() ScreenGui.Parent = CoreGui end)
    if not ScreenGui.Parent then ScreenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui") end

    -- 모바일 전용 UI 온/오프 플로팅 버튼 (간지나는 Obsidian 스타일)
    local MobileToggle = Instance.new("TextButton")
    MobileToggle.Name = "MobileToggleBtn"
    MobileToggle.Size = UDim2.new(0, 42, 0, 42)
    MobileToggle.Position = UDim2.new(0.05, 0, 0.2, 0)
    MobileToggle.BackgroundColor3 = self.Theme.Background
    MobileToggle.Text = "◈"
    MobileToggle.TextSize = 20
    MobileToggle.Font = Enum.Font.GothamBold
    MobileToggle.AutoButtonColor = false
    MobileToggle.Parent = ScreenGui
    
    local ToggleCorner = Instance.new("UICorner")
    ToggleCorner.CornerRadius = UDim.new(0, 8)
    ToggleCorner.Parent = MobileToggle

    local ToggleStroke = Instance.new("UIStroke")
    ToggleStroke.Thickness = 1.5
    ToggleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    ToggleStroke.Parent = MobileToggle

    self:RegisterTheme(MobileToggle, "TextColor3", "ToggleBtnColor")
    self:RegisterTheme(ToggleStroke, "Color", "ToggleBtnColor")
    self:MakeDraggable(MobileToggle, MobileToggle)

    -- 메인 프레임 (사이즈 350 x 250 고정)
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 350, 0, 250)
    MainFrame.Position = UDim2.new(0.5, -175, 0.5, -125)
    MainFrame.BackgroundColor3 = self.Theme.Background
    MainFrame.BorderSizePixel = 0
    MainFrame.Parent = ScreenGui
    self:ApplyLinoriaBorder(MainFrame, 2)
    self:RegisterTheme(MainFrame, "BackgroundColor3", "Background")

    -- UI 토글 기능
    local function ToggleUI()
        self.Toggled = not self.Toggled
        MainFrame.Visible = self.Toggled
    end

    MobileToggle.MouseButton1Click:Connect(ToggleUI)
    UserInputService.InputBegan:Connect(function(input, gpe)
        if not gpe and input.KeyCode == self.MenuKeybind then
            ToggleUI()
        end
    end)

    -- 상단 헤더 & 드래그 영역
    local TopBar = Instance.new("Frame")
    TopBar.Size = UDim2.new(1, 0, 0, 24)
    TopBar.BackgroundColor3 = self.Theme.MainColor
    TopBar.BorderSizePixel = 0
    TopBar.Parent = MainFrame
    self:MakeDraggable(TopBar, MainFrame)

    local AccentLine = Instance.new("Frame")
    AccentLine.Size = UDim2.new(1, 0, 0, 2)
    AccentLine.BackgroundColor3 = self.Theme.AccentColor
    AccentLine.BorderSizePixel = 0
    AccentLine.Parent = TopBar
    self:RegisterTheme(AccentLine, "BackgroundColor3", "AccentColor")

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(1, -10, 1, 0)
    TitleLabel.Position = UDim2.new(0, 8, 0, 1)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = TitleText
    TitleLabel.TextColor3 = self.Theme.TextColor
    TitleLabel.Font = Enum.Font.Code
    TitleLabel.TextSize = 13
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Parent = TopBar

    -- 상단 탭 컨테이너 (리노리아 선 적용)
    local TabContainer = Instance.new("ScrollingFrame")
    TabContainer.Size = UDim2.new(1, -12, 0, 24)
    TabContainer.Position = UDim2.new(0, 6, 0, 28)
    TabContainer.BackgroundColor3 = self.Theme.MainColor
    TabContainer.BorderSizePixel = 0
    TabContainer.ScrollBarThickness = 0
    TabContainer.ScrollingDirection = Enum.ScrollingDirection.X
    TabContainer.AutomaticCanvasSize = Enum.AutomaticSize.X
    TabContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
    TabContainer.Parent = MainFrame
    self:ApplyLinoriaBorder(TabContainer, 3)

    local TabListLayout = Instance.new("UIListLayout")
    TabListLayout.FillDirection = Enum.FillDirection.Horizontal
    TabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    TabListLayout.Padding = UDim.new(0, 2)
    TabListLayout.Parent = TabContainer

    -- 탭 콘텐츠 컨테이너
    local PageContainer = Instance.new("Frame")
    PageContainer.Size = UDim2.new(1, -12, 1, -58)
    PageContainer.Position = UDim2.new(0, 6, 0, 55)
    PageContainer.BackgroundTransparency = 1
    PageContainer.Parent = MainFrame

    -- 탭 생성 함수 (이모지 지원)
    function WindowObj:AddTab(TabName, Emoji)
        local TabObj = { GroupCount = 0 }
        
        local TabBtn = Instance.new("TextButton")
        TabBtn.Size = UDim2.new(0, 75, 1, 0)
        TabBtn.AutomaticSize = Enum.AutomaticSize.X
        TabBtn.BackgroundColor3 = Library.Theme.MainColor
        TabBtn.BorderSizePixel = 0
        TabBtn.Text = ""
        TabBtn.AutoButtonColor = false
        TabBtn.Parent = TabContainer

        local Padding = Instance.new("UIPadding")
        Padding.PaddingLeft = UDim.new(0, 6)
        Padding.PaddingRight = UDim.new(0, 6)
        Padding.Parent = TabBtn

        local BtnLayout = Instance.new("UIListLayout")
        BtnLayout.FillDirection = Enum.FillDirection.Horizontal
        BtnLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        BtnLayout.Padding = UDim.new(0, 4)
        BtnLayout.Parent = TabBtn

        -- 이모지 라벨 (ColorPicker로 색상 변경 가능)
        local EmojiLabel = Instance.new("TextLabel")
        EmojiLabel.Size = UDim2.new(0, 14, 0, 14)
        EmojiLabel.BackgroundTransparency = 1
        EmojiLabel.Text = Emoji or "◆"
        EmojiLabel.Font = Enum.Font.GothamBold
        EmojiLabel.TextSize = 12
        EmojiLabel.Parent = BtnLayout.Parent
        Library:RegisterTheme(EmojiLabel, "TextColor3", "EmojiColor")

        local NameLabel = Instance.new("TextLabel")
        NameLabel.Size = UDim2.new(0, 0, 1, 0)
        NameLabel.AutomaticSize = Enum.AutomaticSize.X
        NameLabel.BackgroundTransparency = 1
        NameLabel.Text = TabName
        NameLabel.TextColor3 = Library.Theme.DarkText
        NameLabel.Font = Enum.Font.Code
        NameLabel.TextSize = 12
        NameLabel.Parent = BtnLayout.Parent

        -- 페이지 스크롤 영역 (좌/우 2열 지그재그 배치)
        local Page = Instance.new("ScrollingFrame")
        Page.Size = UDim2.new(1, 0, 1, 0)
        Page.BackgroundTransparency = 1
        Page.BorderSizePixel = 0
        Page.ScrollBarThickness = 2
        Page.ScrollBarImageColor3 = Library.Theme.AccentColor
        Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        Page.CanvasSize = UDim2.new(0, 0, 0, 0)
        Page.Visible = false
        Page.Parent = PageContainer

        local LeftCol = Instance.new("Frame")
        LeftCol.Size = UDim2.new(0.5, -3, 0, 0)
        LeftCol.AutomaticSize = Enum.AutomaticSize.Y
        LeftCol.BackgroundTransparency = 1
        LeftCol.Parent = Page

        local LeftLayout = Instance.new("UIListLayout")
        LeftLayout.Padding = UDim.new(0, 6)
        LeftLayout.SortOrder = Enum.SortOrder.LayoutOrder
        LeftLayout.Parent = LeftCol

        local RightCol = Instance.new("Frame")
        RightCol.Size = UDim2.new(0.5, -3, 0, 0)
        RightCol.Position = UDim2.new(0.5, 3, 0, 0)
        RightCol.AutomaticSize = Enum.AutomaticSize.Y
        RightCol.BackgroundTransparency = 1
        RightCol.Parent = Page

        local RightLayout = Instance.new("UIListLayout")
        RightLayout.Padding = UDim.new(0, 6)
        RightLayout.SortOrder = Enum.SortOrder.LayoutOrder
        RightLayout.Parent = RightCol

        local function SelectTab()
            for _, t in pairs(WindowObj.Tabs) do
                t.Page.Visible = false
                t.NameLabel.TextColor3 = Library.Theme.DarkText
                t.TabBtn.BackgroundColor3 = Library.Theme.MainColor
            end
            Page.Visible = true
            NameLabel.TextColor3 = Library.Theme.TextColor
            TabBtn.BackgroundColor3 = Library.Theme.Background
        end

        TabBtn.MouseButton1Click:Connect(SelectTab)
        table.insert(WindowObj.Tabs, {Page = Page, NameLabel = NameLabel, TabBtn = TabBtn})
        if #WindowObj.Tabs == 1 then SelectTab() end

        -- 그룹박스 생성 (지그재그 자동 나열: 홀수=왼쪽, 짝수=오른쪽)
        function TabObj:AddGroupbox(GroupName)
            TabObj.GroupCount += 1
            local TargetCol = (TabObj.GroupCount % 2 == 1) and LeftCol or RightCol

            local GroupFrame = Instance.new("Frame")
            GroupFrame.Size = UDim2.new(1, 0, 0, 24)
            GroupFrame.AutomaticSize = Enum.AutomaticSize.Y
            GroupFrame.BackgroundColor3 = Library.Theme.MainColor
            GroupFrame.BorderSizePixel = 0
            GroupFrame.Parent = TargetCol
            Library:ApplyLinoriaBorder(GroupFrame, 3)

            local GroupHeader = Instance.new("TextLabel")
            GroupHeader.Size = UDim2.new(1, -8, 0, 18)
            GroupHeader.Position = UDim2.new(0, 5, 0, 1)
            GroupHeader.BackgroundTransparency = 1
            GroupHeader.Text = GroupName
            GroupHeader.TextColor3 = Library.Theme.TextColor
            GroupHeader.Font = Enum.Font.Code
            GroupHeader.TextSize = 11
            GroupHeader.TextXAlignment = Enum.TextXAlignment.Left
            GroupHeader.Parent = GroupFrame

            local HeaderLine = Instance.new("Frame")
            HeaderLine.Size = UDim2.new(1, 0, 0, 1)
            HeaderLine.Position = UDim2.new(0, 0, 0, 18)
            HeaderLine.BackgroundColor3 = Library.Theme.OutlineGray
            HeaderLine.BorderSizePixel = 0
            HeaderLine.Parent = GroupFrame

            local ItemContainer = Instance.new("Frame")
            ItemContainer.Size = UDim2.new(1, -8, 0, 0)
            ItemContainer.Position = UDim2.new(0, 4, 0, 21)
            ItemContainer.AutomaticSize = Enum.AutomaticSize.Y
            ItemContainer.BackgroundTransparency = 1
            ItemContainer.Parent = GroupFrame

            local ItemLayout = Instance.new("UIListLayout")
            ItemLayout.Padding = UDim.new(0, 4)
            ItemLayout.SortOrder = Enum.SortOrder.LayoutOrder
            ItemLayout.Parent = ItemContainer

            local BottomPad = Instance.new("UIPadding")
            BottomPad.PaddingBottom = UDim.new(0, 5)
            BottomPad.Parent = ItemContainer

            local Elements = {}

            -- 1. Toggle 요소
            function Elements:AddToggle(Flag, Info)
                local State = Info.Default or false
                local ToggleObj = { Value = State, Type = "Toggle" }
                Library.Flags[Flag] = ToggleObj

                local Btn = Instance.new("TextButton")
                Btn.Size = UDim2.new(1, 0, 0, 16)
                Btn.BackgroundTransparency = 1
                Btn.Text = ""
                Btn.Parent = ItemContainer

                local Box = Instance.new("Frame")
                Box.Size = UDim2.new(0, 12, 0, 12)
                Box.Position = UDim2.new(0, 0, 0.5, -6)
                Box.BackgroundColor3 = State and Library.Theme.AccentColor or Library.Theme.Background
                Box.BorderSizePixel = 0
                Box.Parent = Btn
                Library:ApplyLinoriaBorder(Box, 4)

                local Label = Instance.new("TextLabel")
                Label.Size = UDim2.new(1, -18, 1, 0)
                Label.Position = UDim2.new(0, 17, 0, 0)
                Label.BackgroundTransparency = 1
                Label.Text = Info.Text or Flag
                Label.TextColor3 = Library.Theme.TextColor
                Label.Font = Enum.Font.Code
                Label.TextSize = 11
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Parent = Btn

                function ToggleObj:SetValue(val)
                    ToggleObj.Value = val
                    Box.BackgroundColor3 = val and Library.Theme.AccentColor or Library.Theme.Background
                    if Info.Callback then Info.Callback(val) end
                end

                Btn.MouseButton1Click:Connect(function()
                    ToggleObj:SetValue(not ToggleObj.Value)
                end)

                return ToggleObj
            end

            -- 2. Button 요소
            function Elements:AddButton(Info)
                local Btn = Instance.new("TextButton")
                Btn.Size = UDim2.new(1, 0, 0, 18)
                Btn.BackgroundColor3 = Library.Theme.Background
                Btn.BorderSizePixel = 0
                Btn.Text = Info.Text or "Button"
                Btn.TextColor3 = Library.Theme.TextColor
                Btn.Font = Enum.Font.Code
                Btn.TextSize = 11
                Btn.Parent = ItemContainer
                Library:ApplyLinoriaBorder(Btn, 4)

                Btn.MouseButton1Click:Connect(function()
                    if Info.Callback then Info.Callback() end
                end)
            end

            -- 3. TextBox (Input) 요소
            function Elements:AddInput(Flag, Info)
                local InputObj = { Value = Info.Default or "", Type = "Input" }
                Library.Flags[Flag] = InputObj

                local Box = Instance.new("TextBox")
                Box.Size = UDim2.new(1, 0, 0, 18)
                Box.BackgroundColor3 = Library.Theme.Background
                Box.BorderSizePixel = 0
                Box.PlaceholderText = Info.Placeholder or "입력..."
                Box.Text = InputObj.Value
                Box.TextColor3 = Library.Theme.TextColor
                Box.PlaceholderColor3 = Library.Theme.DarkText
                Box.Font = Enum.Font.Code
                Box.TextSize = 11
                Box.ClearTextOnFocus = false
                Box.Parent = ItemContainer
                Library:ApplyLinoriaBorder(Box, 4)

                function InputObj:SetValue(val)
                    InputObj.Value = val
                    Box.Text = val
                    if Info.Callback then Info.Callback(val) end
                end

                Box.FocusLost:Connect(function()
                    InputObj:SetValue(Box.Text)
                end)

                return InputObj
            end

            -- 4. Dropdown 요소 (Config List 등에 사용)
            function Elements:AddDropdown(Flag, Info)
                local DropObj = { Value = Info.Default or "", Values = Info.Values or {}, Type = "Dropdown" }
                Library.Flags[Flag] = DropObj
                local Open = false

                local MainBtn = Instance.new("TextButton")
                MainBtn.Size = UDim2.new(1, 0, 0, 18)
                MainBtn.BackgroundColor3 = Library.Theme.Background
                MainBtn.BorderSizePixel = 0
                MainBtn.Text = (Info.Text or Flag) .. ": " .. tostring(DropObj.Value)
                MainBtn.TextColor3 = Library.Theme.TextColor
                MainBtn.Font = Enum.Font.Code
                MainBtn.TextSize = 10
                MainBtn.Parent = ItemContainer
                Library:ApplyLinoriaBorder(MainBtn, 4)

                local ListFrame = Instance.new("Frame")
                ListFrame.Size = UDim2.new(1, 0, 0, 0)
                ListFrame.AutomaticSize = Enum.AutomaticSize.Y
                ListFrame.BackgroundColor3 = Library.Theme.Background
                ListFrame.Visible = false
                ListFrame.Parent = ItemContainer
                Library:ApplyLinoriaBorder(ListFrame, 5)

                local ListLayout = Instance.new("UIListLayout")
                ListLayout.Parent = ListFrame

                function DropObj:SetValue(val)
                    DropObj.Value = val
                    MainBtn.Text = (Info.Text or Flag) .. ": " .. tostring(val)
                    if Info.Callback then Info.Callback(val) end
                end

                function DropObj:Refresh(newList)
                    DropObj.Values = newList
                    for _, child in ipairs(ListFrame:GetChildren()) do
                        if child:IsA("TextButton") then child:Destroy() end
                    end
                    for _, item in ipairs(newList) do
                        local opt = Instance.new("TextButton")
                        opt.Size = UDim2.new(1, 0, 0, 16)
                        opt.BackgroundColor3 = Library.Theme.MainColor
                        opt.BorderSizePixel = 0
                        opt.Text = tostring(item)
                        opt.TextColor3 = Library.Theme.TextColor
                        opt.Font = Enum.Font.Code
                        opt.TextSize = 10
                        opt.Parent = ListFrame
                        opt.MouseButton1Click:Connect(function()
                            DropObj:SetValue(item)
                            Open = false
                            ListFrame.Visible = false
                        end)
                    end
                end

                DropObj:Refresh(DropObj.Values)

                MainBtn.MouseButton1Click:Connect(function()
                    Open = not Open
                    ListFrame.Visible = Open
                end)

                return DropObj
            end

            -- 5. ColorPicker 요소 (모바일 터치 HSV 지원)
            function Elements:AddColorPicker(Flag, Info)
                local DefaultColor = Info.Default or Color3.fromRGB(130, 90, 255)
                local H, S, V = DefaultColor:ToHSV()
                local ColorObj = { Value = DefaultColor, Type = "ColorPicker" }
                Library.Flags[Flag] = ColorObj

                local Row = Instance.new("Frame")
                Row.Size = UDim2.new(1, 0, 0, 16)
                Row.BackgroundTransparency = 1
                Row.Parent = ItemContainer

                local Label = Instance.new("TextLabel")
                Label.Size = UDim2.new(1, -26, 1, 0)
                Label.BackgroundTransparency = 1
                Label.Text = Info.Text or Flag
                Label.TextColor3 = Library.Theme.TextColor
                Label.Font = Enum.Font.Code
                Label.TextSize = 11
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Parent = Row

                local PreviewBtn = Instance.new("TextButton")
                PreviewBtn.Size = UDim2.new(0, 22, 0, 12)
                PreviewBtn.Position = UDim2.new(1, -22, 0.5, -6)
                PreviewBtn.BackgroundColor3 = DefaultColor
                PreviewBtn.Text = ""
                PreviewBtn.Parent = Row
                Library:ApplyLinoriaBorder(PreviewBtn, 4)

                -- 컬러피커 팝업 패널 (모바일 최적화)
                local PickerPanel = Instance.new("Frame")
                PickerPanel.Size = UDim2.new(1, 0, 0, 75)
                PickerPanel.BackgroundColor3 = Library.Theme.Background
                PickerPanel.Visible = false
                PickerPanel.Parent = ItemContainer
                Library:ApplyLinoriaBorder(PickerPanel, 6)

                -- 채도/명도(SV) 패드
                local SVPad = Instance.new("TextButton")
                SVPad.Size = UDim2.new(1, -24, 1, -8)
                SVPad.Position = UDim2.new(0, 4, 0, 4)
                SVPad.BackgroundColor3 = Color3.fromHSV(H, 1, 1)
                SVPad.Text = ""
                SVPad.AutoButtonColor = false
                SVPad.Parent = PickerPanel

                local WhiteGrad = Instance.new("UIGradient")
                WhiteGrad.Color = ColorSequence.new(Color3.new(1,1,1), Color3.new(1,1,1))
                WhiteGrad.Transparency = NumberSequence.new(0, 1)
                WhiteGrad.Parent = SVPad

                local BlackOverlay = Instance.new("Frame")
                BlackOverlay.Size = UDim2.new(1, 0, 1, 0)
                BlackOverlay.BackgroundColor3 = Color3.new(0,0,0)
                BlackOverlay.BorderSizePixel = 0
                BlackOverlay.Parent = SVPad

                local BlackGrad = Instance.new("UIGradient")
                BlackGrad.Rotation = 90
                BlackGrad.Transparency = NumberSequence.new(1, 0)
                BlackGrad.Parent = BlackOverlay

                -- 색상(Hue) 슬라이더 바
                local HueBar = Instance.new("TextButton")
                HueBar.Size = UDim2.new(0, 12, 1, -8)
                HueBar.Position = UDim2.new(1, -16, 0, 4)
                HueBar.BackgroundColor3 = Color3.new(1,1,1)
                HueBar.Text = ""
                HueBar.AutoButtonColor = false
                HueBar.Parent = PickerPanel

                local HueGrad = Instance.new("UIGradient")
                HueGrad.Rotation = 90
                HueGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
                    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
                    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
                    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
                    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
                    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
                    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))
                })
                HueGrad.Parent = HueBar

                function ColorObj:SetValue(col)
                    ColorObj.Value = col
                    H, S, V = col:ToHSV()
                    PreviewBtn.BackgroundColor3 = col
                    SVPad.BackgroundColor3 = Color3.fromHSV(H, 1, 1)
                    if Info.Callback then Info.Callback(col) end
                end

                local function UpdateSV(input)
                    local relX = math.clamp((input.Position.X - SVPad.AbsolutePosition.X) / SVPad.AbsoluteSize.X, 0, 1)
                    local relY = math.clamp((input.Position.Y - SVPad.AbsolutePosition.Y) / SVPad.AbsoluteSize.Y, 0, 1)
                    S = relX
                    V = 1 - relY
                    ColorObj:SetValue(Color3.fromHSV(H, S, V))
                end

                local function UpdateHue(input)
                    local relY = math.clamp((input.Position.Y - HueBar.AbsolutePosition.Y) / HueBar.AbsoluteSize.Y, 0, 1)
                    H = relY
                    ColorObj:SetValue(Color3.fromHSV(H, S, V))
                end

                local draggingSV, draggingHue = false, false
                SVPad.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        draggingSV = true; UpdateSV(inp)
                    end
                end)
                HueBar.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        draggingHue = true; UpdateHue(inp)
                    end
                end)
                UserInputService.InputChanged:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
                        if draggingSV then UpdateSV(inp) elseif draggingHue then UpdateHue(inp) end
                    end
                end)
                UserInputService.InputEnded:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        draggingSV = false; draggingHue = false
                    end
                end)

                PreviewBtn.MouseButton1Click:Connect(function()
                    PickerPanel.Visible = not PickerPanel.Visible
                end)

                return ColorObj
            end

            -- 6. Keybind 요소 (Menu Keybind 용)
            function Elements:AddKeybind(Flag, Info)
                local KeyObj = { Value = Info.Default or Enum.KeyCode.RightShift, Type = "Keybind" }
                Library.Flags[Flag] = KeyObj
                local Binding = false

                local Btn = Instance.new("TextButton")
                Btn.Size = UDim2.new(1, 0, 0, 18)
                Btn.BackgroundColor3 = Library.Theme.Background
                Btn.BorderSizePixel = 0
                Btn.Text = (Info.Text or "Keybind") .. ": [" .. KeyObj.Value.Name .. "]"
                Btn.TextColor3 = Library.Theme.TextColor
                Btn.Font = Enum.Font.Code
                Btn.TextSize = 10
                Btn.Parent = ItemContainer
                Library:ApplyLinoriaBorder(Btn, 4)

                Btn.MouseButton1Click:Connect(function()
                    Binding = true
                    Btn.Text = (Info.Text or "Keybind") .. ": [...]"
                end)

                UserInputService.InputBegan:Connect(function(input)
                    if Binding and input.UserInputType == Enum.UserInputType.Keyboard then
                        Binding = false
                        KeyObj.Value = input.KeyCode
                        Btn.Text = (Info.Text or "Keybind") .. ": [" .. input.KeyCode.Name .. "]"
                        if Info.Callback then Info.Callback(input.KeyCode) end
                    end
                end)

                return KeyObj
            end

            return Elements
        end

        return TabObj
    end

    return WindowObj
end

return Library
