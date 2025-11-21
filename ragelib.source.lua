local RageLib = {}

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

-- Variables
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Default Settings
local Settings = {
    AimBot = {
        Enabled = false,
        Keybind = "Q",
        TeamCheck = true,
        WallCheck = true,
        Distance = 500,
        FOV = 1000,
        Prediction = 0.13
    },
    Visuals = {
        Enabled = false,
        Box = true,
        Highlight = true,
        Lines = true,
        Names = true,
        Health = true,
        Distance = true,
        TeamCheck = true,
        VisualDistance = 500
    },
    TriggerBot = {
        Enabled = false,
        TeamCheck = true,
        Delay = 0.1
    }
}

-- Theme Colors
local Themes = {
    Red = Color3.fromRGB(255, 50, 50),
    Blue = Color3.fromRGB(50, 120, 255),
    Green = Color3.fromRGB(50, 255, 100),
    Yellow = Color3.fromRGB(255, 255, 50),
    Pink = Color3.fromRGB(255, 50, 255),
    Purple = Color3.fromRGB(180, 50, 255),
    Orange = Color3.fromRGB(255, 150, 50),
    Cyan = Color3.fromRGB(50, 255, 255),
    Ocean = Color3.fromRGB(50, 150, 255)
}

-- Internal Variables
local ESPObjects = {}
local Aiming = false
local TriggerBotLastTime = 0
local UIObjects = {}
local UIVisible = false
local Dragging = false
local DragStart, StartPos
local CurrentTheme = Themes.Red
local ESPColor = Color3.fromRGB(255, 50, 50)
local CurrentTab = "Aimer"

-- Add this to the "Aimbot Functions" section:

function RageLib:ToggleWallCheck()
    Settings.AimBot.WallCheck = not Settings.AimBot.WallCheck
    print("RageLib: Wall Check", Settings.AimBot.WallCheck and "enabled" or "disabled")
    return Settings.AimBot.WallCheck
end

-- Better Compact UI with Tabs
function CreateBetterUI(title, icon, theme, espColor)
    -- Set theme colors
    CurrentTheme = Themes[theme] or theme or Themes.Red
    ESPColor = espColor or CurrentTheme
    
    -- Main GUI
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "RageLibBetterUI"
    ScreenGui.Parent = CoreGui
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- Main Window (centered)
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 300, 0, 400)
    MainFrame.Position = UDim2.new(0.5, -150, 0.5, -200) -- Center screen
    MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    MainFrame.BorderSizePixel = 0
    MainFrame.Visible = true -- Start visible
    MainFrame.Parent = ScreenGui
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = MainFrame
    
    local Stroke = Instance.new("UIStroke")
    Stroke.Color = CurrentTheme
    Stroke.Thickness = 2
    Stroke.Parent = MainFrame
    
    -- Title Bar (Drag Area)
    local TitleBar = Instance.new("Frame")
    TitleBar.Name = "TitleBar"
    TitleBar.Size = UDim2.new(1, 0, 0, 35)
    TitleBar.Position = UDim2.new(0, 0, 0, 0)
    TitleBar.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    TitleBar.BorderSizePixel = 0
    TitleBar.Parent = MainFrame
    
    local TitleCorner = Instance.new("UICorner")
    TitleCorner.CornerRadius = UDim.new(0, 8)
    TitleCorner.Parent = TitleBar
    
    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.Size = UDim2.new(1, -40, 1, 0)
    Title.Position = UDim2.new(0, 15, 0, 0)
    Title.BackgroundTransparency = 1
    Title.TextColor3 = CurrentTheme
    Title.Text = title or "RageLib v2"
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 16
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = TitleBar
    
    -- Close Button
    local CloseButton = Instance.new("TextButton")
    CloseButton.Name = "CloseButton"
    CloseButton.Size = UDim2.new(0, 25, 0, 25)
    CloseButton.Position = UDim2.new(1, -30, 0.5, -12.5)
    CloseButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseButton.Text = "X"
    CloseButton.Font = Enum.Font.GothamBold
    CloseButton.TextSize = 12
    CloseButton.Parent = TitleBar
    
    local CloseCorner = Instance.new("UICorner")
    CloseCorner.CornerRadius = UDim.new(0, 4)
    CloseCorner.Parent = CloseButton
    
    -- Tab Buttons
    local TabContainer = Instance.new("Frame")
    TabContainer.Name = "TabContainer"
    TabContainer.Size = UDim2.new(1, -20, 0, 30)
    TabContainer.Position = UDim2.new(0, 10, 0, 40)
    TabContainer.BackgroundTransparency = 1
    TabContainer.Parent = MainFrame
    
    local TabList = Instance.new("UIListLayout")
    TabList.FillDirection = Enum.FillDirection.Horizontal
    TabList.Padding = UDim.new(0, 5)
    TabList.Parent = TabContainer
    
    -- Content Area
    local ContentFrame = Instance.new("ScrollingFrame")
    ContentFrame.Name = "ContentFrame"
    ContentFrame.Size = UDim2.new(1, -10, 1, -85)
    ContentFrame.Position = UDim2.new(0, 5, 0, 80)
    ContentFrame.BackgroundTransparency = 1
    ContentFrame.BorderSizePixel = 0
    ContentFrame.ScrollBarThickness = 4
    ContentFrame.ScrollBarImageColor3 = CurrentTheme
    ContentFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    ContentFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    ContentFrame.Parent = MainFrame
    
    local ContentList = Instance.new("UIListLayout")
    ContentList.Padding = UDim.new(0, 8)
    ContentList.Parent = ContentFrame
    
    -- Create Tabs
    local Tabs = {
        Aimer = {Name = "Aimer", Content = {}},
        Visuals = {Name = "Visuals", Content = {}},
        Trigger = {Name = "Trigger", Content = {}},
        Settings = {Name = "Settings", Content = {}}
    }
    
    local TabButtons = {}
    
    for tabName, tabData in pairs(Tabs) do
        local TabButton = Instance.new("TextButton")
        TabButton.Name = tabName .. "Tab"
        TabButton.Size = UDim2.new(0, 70, 1, 0)
        TabButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        TabButton.TextColor3 = Color3.fromRGB(200, 200, 200)
        TabButton.Text = tabData.Name
        TabButton.Font = Enum.Font.Gotham
        TabButton.TextSize = 12
        TabButton.Parent = TabContainer
        
        local TabCorner = Instance.new("UICorner")
        TabCorner.CornerRadius = UDim.new(0, 4)
        TabCorner.Parent = TabButton
        
        TabButtons[tabName] = TabButton
        
        TabButton.MouseButton1Click:Connect(function()
            CurrentTab = tabName
            UpdateTabContent()
        end)
    end
    
    -- Store UI objects
    UIObjects = {
        ScreenGui = ScreenGui,
        MainFrame = MainFrame,
        ContentFrame = ContentFrame,
        Tabs = Tabs,
        TabButtons = TabButtons,
        CurrentTheme = CurrentTheme
    }
    
    -- Function to update tab content
    function UpdateTabContent()
        -- Clear content
        for _, child in pairs(ContentFrame:GetChildren()) do
            if child:IsA("Frame") then
                child:Destroy()
            end
        end
        
        -- Update tab buttons appearance
        for tabName, button in pairs(TabButtons) do
            if tabName == CurrentTab then
                button.BackgroundColor3 = CurrentTheme
                button.TextColor3 = Color3.fromRGB(255, 255, 255)
            else
                button.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
                button.TextColor3 = Color3.fromRGB(200, 200, 200)
            end
        end
        
        -- Add content for current tab
        if CurrentTab == "Aimer" then
            CreateAimerContent()
        elseif CurrentTab == "Visuals" then
            CreateVisualsContent()
        elseif CurrentTab == "Trigger" then
            CreateTriggerContent()
        elseif CurrentTab == "Settings" then
            CreateSettingsContent()
        end
    end
    
    -- Drag functionality
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            Dragging = true
            DragStart = input.Position
            StartPos = MainFrame.Position
        end
    end)
    
    TitleBar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            Dragging = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if Dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - DragStart
            MainFrame.Position = UDim2.new(
                StartPos.X.Scale, 
                StartPos.X.Offset + delta.X,
                StartPos.Y.Scale, 
                StartPos.Y.Offset + delta.Y
            )
        end
    end)
    
    -- Close functionality
    CloseButton.MouseButton1Click:Connect(function()
        UIVisible = false
        MainFrame.Visible = false
    end)
    
    -- F key toggle
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        if input.KeyCode == Enum.KeyCode.F then
            UIVisible = not UIVisible
            MainFrame.Visible = UIVisible
        end
    end)
    
    -- Initialize first tab
    UpdateTabContent()
    
    return UIObjects
end

-- Tab Content Creation Functions
function CreateAimerContent()
    local ContentFrame = UIObjects.ContentFrame
    
    -- Aimbot Section
    local Section = CreateSection(ContentFrame, "AIMBOT")
    
    local AimbotToggle = CreateToggle(Section, "Enable Aimbot", Settings.AimBot.Enabled, function(value)
        Settings.AimBot.Enabled = value
        print("Aimbot:", value)
    end)
    
    local TeamCheckToggle = CreateToggle(Section, "Team Check", Settings.AimBot.TeamCheck, function(value)
        Settings.AimBot.TeamCheck = value
        print("Team Check:", value)
    end)

    -- ADD THIS NEW TOGGLE:
    local WallCheckToggle = CreateToggle(Section, "Wall Check", Settings.AimBot.WallCheck, function(value)
        Settings.AimBot.WallCheck = value
        print("Wall Check:", value)
    end)
    
    local AimDistanceSlider = CreateSlider(Section, "Aim Distance", 10, 1000, Settings.AimBot.Distance, " studs", function(value)
        Settings.AimBot.Distance = value
        print("Aim Distance:", value)
    end)
    
    local AimFOVSlider = CreateSlider(Section, "Aim FOV", 10, 1000, Settings.AimBot.FOV, " deg", function(value)
        Settings.AimBot.FOV = value
        print("Aim FOV:", value)
    end)
    
    local PredictionSlider = CreateSlider(Section, "Prediction", 0, 0.3, Settings.AimBot.Prediction, " sec", function(value)
        Settings.AimBot.Prediction = value
        print("Prediction:", value)
    end)
    
    local KeybindButton = CreateButton(Section, "Change Keybind (Current: "..Settings.AimBot.Keybind..")", function()
        -- Simple keybind changer
        local originalText = KeybindButton.TextLabel.Text
        KeybindButton.TextLabel.Text = "Press any key..."
        
        local connection
        connection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            
            if input.KeyCode ~= Enum.KeyCode.Unknown then
                Settings.AimBot.Keybind = input.KeyCode.Name
                KeybindButton.TextLabel.Text = "Change Keybind (Current: "..Settings.AimBot.Keybind..")"
                connection:Disconnect()
                print("Aimbot keybind changed to:", Settings.AimBot.Keybind)
            end
        end)
    end)
end

function CreateVisualsContent()
    local ContentFrame = UIObjects.ContentFrame
    
    -- Visuals Section
    local Section = CreateSection(ContentFrame, "VISUALS")
    
    local VisualsToggle = CreateToggle(Section, "Enable Visuals", Settings.Visuals.Enabled, function(value)
        Settings.Visuals.Enabled = value
        print("Visuals:", value)
        if not value then
            -- Clear all ESP when visuals disabled
            for player, esp in pairs(ESPObjects) do
                if esp and esp.Highlight then
                    esp.Highlight.Enabled = false
                end
            end
        end
    end)
    
    local VisualTeamCheckToggle = CreateToggle(Section, "Team Check", Settings.Visuals.TeamCheck, function(value)
        Settings.Visuals.TeamCheck = value
        print("Visual Team Check:", value)
    end)
    
    local VisualDistanceSlider = CreateSlider(Section, "Visual Distance", 10, 1000, Settings.Visuals.VisualDistance, " studs", function(value)
        Settings.Visuals.VisualDistance = value
        print("Visual Distance:", value)
    end)
    
    -- Visual Components
    local ComponentsSection = CreateSection(ContentFrame, "VISUAL COMPONENTS")
    
    local BoxToggle = CreateToggle(ComponentsSection, "Box ESP", Settings.Visuals.Box, function(value)
        Settings.Visuals.Box = value
        print("Box ESP:", value)
    end)
    
    local HighlightToggle = CreateToggle(ComponentsSection, "Highlight", Settings.Visuals.Highlight, function(value)
        Settings.Visuals.Highlight = value
        print("Highlight:", value)
    end)
    
    local LineToggle = CreateToggle(ComponentsSection, "Line ESP", Settings.Visuals.Lines, function(value)
        Settings.Visuals.Lines = value
        print("Line ESP:", value)
    end)
    
    local NamesToggle = CreateToggle(ComponentsSection, "Names", Settings.Visuals.Names, function(value)
        Settings.Visuals.Names = value
        print("Names:", value)
    end)
    
    local HealthToggle = CreateToggle(ComponentsSection, "Health Bar", Settings.Visuals.Health, function(value)
        Settings.Visuals.Health = value
        print("Health Bar:", value)
    end)
    
    local DistanceToggle = CreateToggle(ComponentsSection, "Distance", Settings.Visuals.Distance, function(value)
        Settings.Visuals.Distance = value
        print("Distance:", value)
    end)
end

function CreateTriggerContent()
    local ContentFrame = UIObjects.ContentFrame
    
    -- TriggerBot Section
    local Section = CreateSection(ContentFrame, "TRIGGERBOT")
    
    local TriggerToggle = CreateToggle(Section, "Enable TriggerBot", Settings.TriggerBot.Enabled, function(value)
        Settings.TriggerBot.Enabled = value
        print("TriggerBot:", value)
    end)
    
    local TriggerTeamCheckToggle = CreateToggle(Section, "Team Check", Settings.TriggerBot.TeamCheck, function(value)
        Settings.TriggerBot.TeamCheck = value
        print("Trigger Team Check:", value)
    end)
    
    local TriggerDelaySlider = CreateSlider(Section, "Trigger Delay", 0, 1, Settings.TriggerBot.Delay, " sec", function(value)
        Settings.TriggerBot.Delay = value
        print("Trigger Delay:", value)
    end)
end

function CreateSettingsContent()
    local ContentFrame = UIObjects.ContentFrame
    
    -- Settings Section
    local Section = CreateSection(ContentFrame, "SETTINGS")
    
    -- Theme selector
    local ThemeLabel = Instance.new("TextLabel")
    ThemeLabel.Name = "ThemeLabel"
    ThemeLabel.Size = UDim2.new(1, 0, 0, 20)
    ThemeLabel.BackgroundTransparency = 1
    ThemeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    ThemeLabel.Text = "Select Theme:"
    ThemeLabel.Font = Enum.Font.Gotham
    ThemeLabel.TextSize = 12
    ThemeLabel.TextXAlignment = Enum.TextXAlignment.Left
    ThemeLabel.Parent = Section
    
    -- Theme buttons container
    local ThemeContainer = Instance.new("Frame")
    ThemeContainer.Name = "ThemeContainer"
    ThemeContainer.Size = UDim2.new(1, 0, 0, 30)
    ThemeContainer.BackgroundTransparency = 1
    ThemeContainer.Parent = Section
    
    local ThemeList = Instance.new("UIListLayout")
    ThemeList.FillDirection = Enum.FillDirection.Horizontal
    ThemeList.Padding = UDim.new(0, 5)
    ThemeList.Parent = ThemeContainer
    
    -- Create theme buttons
    for themeName, themeColor in pairs(Themes) do
        local ThemeButton = Instance.new("TextButton")
        ThemeButton.Name = themeName .. "Theme"
        ThemeButton.Size = UDim2.new(0, 25, 0, 25)
        ThemeButton.BackgroundColor3 = themeColor
        ThemeButton.Text = ""
        ThemeButton.Parent = ThemeContainer
        
        local ThemeCorner = Instance.new("UICorner")
        ThemeCorner.CornerRadius = UDim.new(0, 4)
        ThemeCorner.Parent = ThemeButton
        
        ThemeButton.MouseButton1Click:Connect(function()
            CurrentTheme = themeColor
            ESPColor = themeColor
            UpdateUITheme()
        end)
    end
    
    -- Info Section
    local InfoSection = CreateSection(ContentFrame, "INFORMATION")
    
    local InfoLabel = Instance.new("TextLabel")
    InfoLabel.Name = "InfoLabel"
    InfoLabel.Size = UDim2.new(1, 0, 0, 60)
    InfoLabel.BackgroundTransparency = 1
    InfoLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    InfoLabel.Text = "F Key: Toggle UI\nDrag Title: Move UI\nClose Button: Hide UI"
    InfoLabel.Font = Enum.Font.Gotham
    InfoLabel.TextSize = 10
    InfoLabel.TextXAlignment = Enum.TextXAlignment.Center
    InfoLabel.TextYAlignment = Enum.TextYAlignment.Top
    InfoLabel.Parent = InfoSection
    
    local ExitButton = CreateButton(InfoSection, "EXIT RAGELIB", function()
        RageLib:Exit()
    end)
end

function UpdateUITheme()
    -- Update main frame stroke
    if UIObjects.MainFrame and UIObjects.MainFrame:FindFirstChild("UIStroke") then
        UIObjects.MainFrame.UIStroke.Color = CurrentTheme
    end
    
    -- Update title color
    if UIObjects.MainFrame and UIObjects.MainFrame:FindFirstChild("TitleBar") then
        local Title = UIObjects.MainFrame.TitleBar:FindFirstChild("Title")
        if Title then
            Title.TextColor3 = CurrentTheme
        end
    end
    
    -- Update scrollbar color
    if UIObjects.ContentFrame then
        UIObjects.ContentFrame.ScrollBarImageColor3 = CurrentTheme
    end
    
    -- Update active tab button
    if UIObjects.TabButtons and UIObjects.TabButtons[CurrentTab] then
        for tabName, button in pairs(UIObjects.TabButtons) do
            if tabName == CurrentTab then
                button.BackgroundColor3 = CurrentTheme
            else
                button.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            end
        end
    end
    
    -- Update all toggle indicators and sliders in current tab
    UpdateTabContent()
end

-- UI Element Functions (Improved)
function CreateSection(parent, name)
    local Section = Instance.new("Frame")
    Section.Name = name .. "Section"
    Section.Size = UDim2.new(1, 0, 0, 0)
    Section.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    Section.BorderSizePixel = 0
    Section.Parent = parent
    
    local SectionCorner = Instance.new("UICorner")
    SectionCorner.CornerRadius = UDim.new(0, 6)
    SectionCorner.Parent = Section
    
    local SectionList = Instance.new("UIListLayout")
    SectionList.Padding = UDim.new(0, 5)
    SectionList.Parent = Section
    
    local SectionPadding = Instance.new("UIPadding")
    SectionPadding.PaddingTop = UDim.new(0, 8)
    SectionPadding.PaddingBottom = UDim.new(0, 8)
    SectionPadding.PaddingLeft = UDim.new(0, 10)
    SectionPadding.PaddingRight = UDim.new(0, 10)
    SectionPadding.Parent = Section
    
    local SectionLabel = Instance.new("TextLabel")
    SectionLabel.Name = "Label"
    SectionLabel.Size = UDim2.new(1, 0, 0, 18)
    SectionLabel.Position = UDim2.new(0, 0, 0, -5)
    SectionLabel.BackgroundTransparency = 1
    SectionLabel.TextColor3 = CurrentTheme
    SectionLabel.Text = name
    SectionLabel.Font = Enum.Font.GothamBold
    SectionLabel.TextSize = 13
    SectionLabel.TextXAlignment = Enum.TextXAlignment.Left
    SectionLabel.Parent = Section
    
    SectionList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        Section.Size = UDim2.new(1, 0, 0, SectionList.AbsoluteContentSize.Y + 20)
    end)
    
    return Section
end

function CreateToggle(parent, name, default, callback)
    local ToggleFrame = Instance.new("Frame")
    ToggleFrame.Name = name .. "Toggle"
    ToggleFrame.Size = UDim2.new(1, 0, 0, 25)
    ToggleFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    ToggleFrame.BorderSizePixel = 0
    ToggleFrame.Parent = parent
    
    local ToggleCorner = Instance.new("UICorner")
    ToggleCorner.CornerRadius = UDim.new(0, 4)
    ToggleCorner.Parent = ToggleFrame
    
    local ToggleButton = Instance.new("TextButton")
    ToggleButton.Name = "Button"
    ToggleButton.Size = UDim2.new(1, 0, 1, 0)
    ToggleButton.BackgroundTransparency = 1
    ToggleButton.Text = ""
    ToggleButton.BorderSizePixel = 0
    ToggleButton.Parent = ToggleFrame
    
    local ToggleLabel = Instance.new("TextLabel")
    ToggleLabel.Name = "Label"
    ToggleLabel.Size = UDim2.new(0.7, 0, 1, 0)
    ToggleLabel.Position = UDim2.new(0, 8, 0, 0)
    ToggleLabel.BackgroundTransparency = 1
    ToggleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    ToggleLabel.Text = name
    ToggleLabel.Font = Enum.Font.Gotham
    ToggleLabel.TextSize = 12
    ToggleLabel.TextXAlignment = Enum.TextXAlignment.Left
    ToggleLabel.Parent = ToggleFrame
    
    local ToggleIndicator = Instance.new("Frame")
    ToggleIndicator.Name = "Indicator"
    ToggleIndicator.Size = UDim2.new(0, 16, 0, 16)
    ToggleIndicator.Position = UDim2.new(1, -28, 0.5, -8)
    ToggleIndicator.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    ToggleIndicator.BorderSizePixel = 0
    ToggleIndicator.Parent = ToggleFrame
    
    local IndicatorCorner = Instance.new("UICorner")
    IndicatorCorner.CornerRadius = UDim.new(0, 3)
    IndicatorCorner.Parent = ToggleIndicator
    
    local State = default or false
    
    local function UpdateToggle()
        if State then
            ToggleIndicator.BackgroundColor3 = CurrentTheme
            ToggleFrame.BackgroundColor3 = Color3.fromRGB(
                math.min(35 + CurrentTheme.R * 20, 55),
                math.min(25 + CurrentTheme.G * 20, 45),
                math.min(25 + CurrentTheme.B * 20, 45)
            )
        else
            ToggleIndicator.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
            ToggleFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        end
    end
    
    ToggleButton.MouseButton1Click:Connect(function()
        State = not State
        UpdateToggle()
        if callback then
            callback(State)
        end
    end)
    
    UpdateToggle()
    
    return {
        Set = function(value)
            State = value
            UpdateToggle()
            if callback then
                callback(State)
            end
        end,
        Get = function()
            return State
        end
    }
end

function CreateSlider(parent, name, min, max, default, suffix, callback)
    local SliderFrame = Instance.new("Frame")
    SliderFrame.Name = name .. "Slider"
    SliderFrame.Size = UDim2.new(1, 0, 0, 45)
    SliderFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    SliderFrame.BorderSizePixel = 0
    SliderFrame.Parent = parent
    
    local SliderCorner = Instance.new("UICorner")
    SliderCorner.CornerRadius = UDim.new(0, 4)
    SliderCorner.Parent = SliderFrame
    
    local SliderLabel = Instance.new("TextLabel")
    SliderLabel.Name = "Label"
    SliderLabel.Size = UDim2.new(1, -10, 0, 15)
    SliderLabel.Position = UDim2.new(0, 8, 0, 5)
    SliderLabel.BackgroundTransparency = 1
    SliderLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    SliderLabel.Text = name .. ": " .. tostring(default) .. (suffix or "")
    SliderLabel.Font = Enum.Font.Gotham
    SliderLabel.TextSize = 11
    SliderLabel.TextXAlignment = Enum.TextXAlignment.Left
    SliderLabel.Parent = SliderFrame
    
    local SliderBar = Instance.new("Frame")
    SliderBar.Name = "Bar"
    SliderBar.Size = UDim2.new(1, -20, 0, 5)
    SliderBar.Position = UDim2.new(0, 10, 0, 28)
    SliderBar.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    SliderBar.BorderSizePixel = 0
    SliderBar.Parent = SliderFrame
    
    local BarCorner = Instance.new("UICorner")
    BarCorner.CornerRadius = UDim.new(1, 0)
    BarCorner.Parent = SliderBar
    
    local SliderFill = Instance.new("Frame")
    SliderFill.Name = "Fill"
    SliderFill.Size = UDim2.new(0, 0, 1, 0)
    SliderFill.Position = UDim2.new(0, 0, 0, 0)
    SliderFill.BackgroundColor3 = CurrentTheme
    SliderFill.BorderSizePixel = 0
    SliderFill.Parent = SliderBar
    
    local FillCorner = Instance.new("UICorner")
    FillCorner.CornerRadius = UDim.new(1, 0)
    FillCorner.Parent = SliderFill
    
    local SliderButton = Instance.new("TextButton")
    SliderButton.Name = "Button"
    SliderButton.Size = UDim2.new(0, 14, 0, 14)
    SliderButton.Position = UDim2.new(0, -7, 0.5, -7)
    SliderButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    SliderButton.Text = ""
    SliderButton.BorderSizePixel = 0
    SliderButton.Parent = SliderFill
    
    local ButtonCorner = Instance.new("UICorner")
    ButtonCorner.CornerRadius = UDim.new(1, 0)
    ButtonCorner.Parent = SliderButton
    
    local Value = default or min

    local function UpdateSlider()
        local percentage = (Value - min) / (max - min)
        SliderFill.Size = UDim2.new(percentage, 0, 1, 0)
        SliderLabel.Text = name .. ": " .. tostring(math.floor(Value * 100) / 100) .. (suffix or "")
    end

    local function SetValue(newValue)
        Value = math.clamp(newValue, min, max)
        UpdateSlider()
        if callback then
            callback(Value)
        end
    end

    local dragging = false

    SliderButton.MouseButton1Down:Connect(function()
        dragging = true
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mousePos = UserInputService:GetMouseLocation()
            local barAbsolutePos = SliderBar.AbsolutePosition
            local barAbsoluteSize = SliderBar.AbsoluteSize
            local relativeX = (mousePos.X - barAbsolutePos.X) / barAbsoluteSize.X
            relativeX = math.clamp(relativeX, 0, 1)
            SetValue(min + (max - min) * relativeX)
        end
    end)

    SetValue(default or min)

    return {
        Set = SetValue,
        Get = function() return Value end
    }
end

function CreateButton(parent, text, callback)
    local Button = Instance.new("TextButton")
    Button.Name = text .. "Button"
    Button.Size = UDim2.new(1, 0, 0, 30)
    Button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.Text = ""
    Button.BorderSizePixel = 0
    Button.Parent = parent
    
    local ButtonCorner = Instance.new("UICorner")
    ButtonCorner.CornerRadius = UDim.new(0, 4)
    ButtonCorner.Parent = Button
    
    local ButtonLabel = Instance.new("TextLabel")
    ButtonLabel.Name = "TextLabel"
    ButtonLabel.Size = UDim2.new(1, 0, 1, 0)
    ButtonLabel.BackgroundTransparency = 1
    ButtonLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    ButtonLabel.Text = text
    ButtonLabel.Font = Enum.Font.Gotham
    ButtonLabel.TextSize = 12
    ButtonLabel.Parent = Button
    
    Button.MouseButton1Click:Connect(function()
        if callback then
            callback()
        end
    end)
    
    Button.MouseEnter:Connect(function()
        Button.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    end)
    
    Button.MouseLeave:Connect(function()
        Button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    end)
    
    return Button
end



-- RageLib Functions (same as before)
function RageLib:AimbotSetup(enabled, teamcheck, distance, fov, prediction)
    Settings.AimBot.Enabled = enabled or Settings.AimBot.Enabled
    Settings.AimBot.TeamCheck = teamcheck or Settings.AimBot.TeamCheck
    Settings.AimBot.WallCheck = wallcheck or Settings.AimBot.WallCheck  -- ADD THIS LINE
    Settings.AimBot.Distance = distance or Settings.AimBot.Distance
    Settings.AimBot.FOV = fov or Settings.AimBot.FOV
    Settings.AimBot.Prediction = prediction or Settings.AimBot.Prediction
    
    print("RageLib: Aimbot configured")
    return true
end

function RageLib:VisualSetup(enabled, box, highlight, lines, names, health, distance, teamcheck, visualdistance)
    Settings.Visuals.Enabled = enabled or Settings.Visuals.Enabled
    Settings.Visuals.Box = box or Settings.Visuals.Box
    Settings.Visuals.Highlight = highlight or Settings.Visuals.Highlight
    Settings.Visuals.Lines = lines or Settings.Visuals.Lines
    Settings.Visuals.Names = names or Settings.Visuals.Names
    Settings.Visuals.Health = health or Settings.Visuals.Health
    Settings.Visuals.Distance = distance or Settings.Visuals.Distance
    Settings.Visuals.TeamCheck = teamcheck or Settings.Visuals.TeamCheck
    Settings.Visuals.VisualDistance = visualdistance or Settings.Visuals.VisualDistance
    
    print("RageLib: Visuals configured")
    return true
end

function RageLib:TriggerSetup(enabled, teamcheck, delay)
    Settings.TriggerBot.Enabled = enabled or Settings.TriggerBot.Enabled
    Settings.TriggerBot.TeamCheck = teamcheck or Settings.TriggerBot.TeamCheck
    Settings.TriggerBot.Delay = delay or Settings.TriggerBot.Delay
    
    print("RageLib: TriggerBot configured")
    return true
end

function RageLib:Exit()
    -- Clean up ESP objects
    for player, esp in pairs(ESPObjects) do
        if esp and esp.Highlight then
            pcall(function()
                esp.Highlight:Destroy()
            end)
        end
    end
    
    -- Clear ESP table
    ESPObjects = {}
    
    -- Destroy UI if exists
    if UIObjects.ScreenGui then
        pcall(function()
            UIObjects.ScreenGui:Destroy()
        end)
    end
    
    print("RageLib: Exited successfully")
    return true
end

function RageLib:SetupBetterUI(title, icon, theme, espColor)
    CreateBetterUI(title, icon, theme, espColor)
    print("RageLib: Better UI created! Press F to toggle, drag title to move.")
    return true
end

-- Internal Functions (same as before)
function IsEnemy(player)
    if player == LocalPlayer then return false end
    if not Settings.AimBot.TeamCheck and not Settings.Visuals.TeamCheck and not Settings.TriggerBot.TeamCheck then 
        return true 
    end
    if LocalPlayer.Team and player.Team then
        return LocalPlayer.Team ~= player.Team
    end
    return true
end

function IsBehindWall(target)
    if not target or not target.Character then return true end
    local character = target.Character
    local head = character:FindFirstChild("Head")
    if not head then return true end
    
    local origin = Camera.CFrame.Position
    local targetPos = head.Position
    local direction = (targetPos - origin).Unit
    local distance = (targetPos - origin).Magnitude
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, character}
    
    local raycastResult = Workspace:Raycast(origin, direction * distance, raycastParams)
    return raycastResult ~= nil
end

function GetClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = Settings.AimBot.FOV
    local mouseLocation = UserInputService:GetMouseLocation()
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        
        if Settings.AimBot.TeamCheck and not IsEnemy(player) then
            continue
        end
        
        if player.Character then
            local humanoid = player.Character:FindFirstChild("Humanoid")
            local head = player.Character:FindFirstChild("Head")
            
            if humanoid and humanoid.Health > 0 and head then
                local playerDistance = (head.Position - Camera.CFrame.Position).Magnitude
                if playerDistance > Settings.AimBot.Distance then
                    continue
                end
                
                -- MODIFY THIS CONDITION:
                if Settings.AimBot.WallCheck and IsBehindWall(player) then  -- ADD WallCheck condition
                    continue
                end
                
                local screenPoint, onScreen = Camera:WorldToViewportPoint(head.Position)
                
                if onScreen then
                    local distance = (Vector2.new(screenPoint.X, screenPoint.Y) - mouseLocation).Magnitude
                    
                    if distance < shortestDistance then
                        shortestDistance = distance
                        closestPlayer = player
                    end
                end
            end
        end
    end
    
    return closestPlayer
end

function AimAtTarget(target)
    if not target or not target.Character then return end
    
    local head = target.Character:FindFirstChild("Head")
    local rootPart = target.Character:FindFirstChild("HumanoidRootPart")
    if not head then return end
    
    local targetPosition = head.Position
    
    if Settings.AimBot.Prediction > 0 and rootPart then
        targetPosition = targetPosition + (rootPart.Velocity * Settings.AimBot.Prediction)
    end
    
    targetPosition = targetPosition + Vector3.new(0, 0.3, 0)
    Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, targetPosition)
end

function CreateESPBox(player)
    if ESPObjects[player] then return end
    
    local highlight = Instance.new("Highlight")
    highlight.Enabled = false
    highlight.Adornee = nil
    highlight.FillColor = ESPColor
    highlight.OutlineColor = ESPColor
    highlight.FillTransparency = 0.8
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = CoreGui
    
    ESPObjects[player] = {
        Highlight = highlight,
        Player = player
    }
end

function UpdateESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        
        -- Team check
        if Settings.Visuals.TeamCheck and not IsEnemy(player) then
            if ESPObjects[player] then
                ESPObjects[player].Highlight.Enabled = false
            end
            continue
        end
        
        if not player.Character then continue end
        
        local character = player.Character
        local head = character:FindFirstChild("Head")
        local humanoid = character:FindFirstChild("Humanoid")
        
        if not head or not humanoid or humanoid.Health <= 0 then
            if ESPObjects[player] then
                ESPObjects[player].Highlight.Enabled = false
            end
            continue
        end
        
        local playerDistance = (head.Position - Camera.CFrame.Position).Magnitude
        if playerDistance > Settings.Visuals.VisualDistance then
            if ESPObjects[player] then
                ESPObjects[player].Highlight.Enabled = false
            end
            continue
        end
        
        if Settings.Visuals.Enabled then
            if not ESPObjects[player] then
                CreateESPBox(player)
            end
            
            local esp = ESPObjects[player]
            
            -- Highlight
            if esp.Highlight then
                esp.Highlight.Adornee = character
                esp.Highlight.Enabled = Settings.Visuals.Highlight
                esp.Highlight.FillColor = ESPColor
                esp.Highlight.OutlineColor = ESPColor
            end
        else
            if ESPObjects[player] then
                ESPObjects[player].Highlight.Enabled = false
            end
        end
    end
end

function IsMouseOnPlayer()
    local mouse = LocalPlayer:GetMouse()
    local target = mouse.Target
    
    if target and target.Parent then
        local player = Players:GetPlayerFromCharacter(target.Parent)
        if player and player ~= LocalPlayer then
            if Settings.TriggerBot.TeamCheck and not IsEnemy(player) then
                return false
            end
            
            local humanoid = target.Parent:FindFirstChild("Humanoid")
            if humanoid and humanoid.Health > 0 then
                return true
            end
        end
    end
    return false
end

function TriggerShoot()
    if tick() - TriggerBotLastTime >= Settings.TriggerBot.Delay then
        mouse1click()
        TriggerBotLastTime = tick()
    end
end

-- Input Handling
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    -- Aimbot Activation
    if input.KeyCode.Name == Settings.AimBot.Keybind then
        Aiming = true
    end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode.Name == Settings.AimBot.Keybind then
        Aiming = false
    end
end)

-- Main Loop
RunService.Heartbeat:Connect(function()
    -- Aimbot
    if Settings.AimBot.Enabled and Aiming then
        local closestPlayer = GetClosestPlayer()
        if closestPlayer then
            AimAtTarget(closestPlayer)
        end
    end
    
    -- TriggerBot
    if Settings.TriggerBot.Enabled then
        if IsMouseOnPlayer() then
            TriggerShoot()
        end
    end
    
    -- Visuals
    UpdateESP()
end)

-- Initialize ESP for existing players
for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        CreateESPBox(player)
    end
end

print("RageLib: Better Library loaded successfully!")
return RageLib
