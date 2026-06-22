--[[
    Modern UI Framework for Roblox Executor - WITH CUSTOM FONT
    Load custom Tahoma-Modern font from URL
]]

-- Services
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

-- Global storage
getgenv().UI_Factory = {}
getgenv().UI_Themes = {
    Main = Color3.fromRGB(20, 20, 30),
    Secondary = Color3.fromRGB(30, 30, 45),
    Accent = Color3.fromRGB(75, 75, 240),
    AccentHover = Color3.fromRGB(90, 90, 255),
    Text = Color3.fromRGB(255, 255, 255),
    TextSecondary = Color3.fromRGB(160, 160, 170),
    Border = Color3.fromRGB(55, 55, 75),
    TabActive = Color3.fromRGB(65, 65, 190),
    TabInactive = Color3.fromRGB(40, 40, 60),
    ToggleOn = Color3.fromRGB(75, 75, 240),
    ToggleOff = Color3.fromRGB(70, 70, 95),
    SliderFill = Color3.fromRGB(75, 75, 240),
    InputBg = Color3.fromRGB(25, 25, 40),
}

-- Font URL and ID
local FONT_URL = "https://github.com/i77lhm/storage/raw/refs/heads/main/fonts/Tahoma-Modern.ttf"

-- Try to load custom font
local CustomFontFamily = nil
local FontLoaded = false

-- Create draggable function
local function MakeDraggable(frame, holdFrame)
    holdFrame = holdFrame or frame
    
    local dragging = false
    local dragInput, dragStart, startPos
    
    holdFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    holdFrame.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    
    holdFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    
    RunService.InputChanged:Connect(function(input)
        if dragInput and (input == dragInput) and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Load custom font (for executors that support it)
function getgenv().UI_Factory:LoadCustomFont(fontUrl)
    pcall(function()
        -- Try to download font
        local fontData = game:HttpGet(fontUrl, true)
        
        -- Save to workspace
        local fontId = "rbxasset://fonts/" .. "TahomaModern.ttf"
        
        -- For supported executors (Krnl, Fluxus, etc.)
        if getgenv().writefile then
            getgenv().writefile("TahomaModern.ttf", fontData)
            CustomFontFamily = Font.new("rbxasset://TahomaModern.ttf")
            FontLoaded = true
        end
    end)
end

-- Get font (custom or fallback)
local function GetFont(size)
    if FontLoaded and CustomFontFamily then
        return CustomFontFamily
    end
    return Enum.Font.Gotham
end

-- Create window
function getgenv().UI_Factory:CreateWindow(name, size, position, useCustomFont)
    size = size or UDim2.new(0, 500, 0, 350)
    position = position or UDim2.new(0.5, -250, 0.5, -175)
    useCustomFont = useCustomFont ~= false -- default true
    
    -- Main ScreenGui
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = name .. "_UI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- Main container
    local Main = Instance.new("Frame")
    Main.Name = "Main"
    Main.Size = size
    Main.Position = position
    Main.BackgroundColor3 = getgenv().UI_Themes.Main
    Main.BorderSizePixel = 0
    Main.Parent = ScreenGui
    
    -- Corner
    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = UDim.new(0, 10)
    MainCorner.Parent = Main
    
    -- Border
    local MainStroke = Instance.new("UIStroke")
    MainStroke.Color = getgenv().UI_Themes.Border
    MainStroke.Thickness = 1
    MainStroke.Parent = Main
    
    -- Top bar with gradient
    local TopBar = Instance.new("Frame")
    TopBar.Name = "TopBar"
    TopBar.Size = UDim2.new(1, 0, 0, 45)
    TopBar.BackgroundColor3 = getgenv().UI_Themes.Secondary
    TopBar.BorderSizePixel = 0
    TopBar.Parent = Main
    
    local TopCorner = Instance.new("UICorner")
    TopCorner.CornerRadius = UDim.new(0, 10)
    TopCorner.Parent = TopBar
    
    -- Gradient bar at top
    local AccentBar = Instance.new("Frame")
    AccentBar.Name = "AccentBar"
    AccentBar.Size = UDim2.new(1, 0, 0, 4)
    AccentBar.BackgroundColor3 = getgenv().UI_Themes.Accent
    AccentBar.BorderSizePixel = 0
    AccentBar.Parent = TopBar
    
    local AccentGradient = Instance.new("UIGradient")
    AccentGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(75, 75, 240)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 100, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(75, 75, 240))
    })
    AccentGradient.Parent = AccentBar
    
    -- Bottom mask for top corner
    local TopMask = Instance.new("Frame")
    TopMask.Size = UDim2.new(1, 0, 0, 10)
    TopMask.BackgroundColor3 = getgenv().UI_Themes.Secondary
    TopMask.BorderSizePixel = 0
    TopMask.Position = UDim2.new(0, 0, 1, -10)
    TopMask.Parent = TopBar
    
    -- Title with icon
    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.Size = UDim2.new(1, -10, 1, 0)
    Title.Position = UDim2.new(0, 15, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "◆  " .. name
    Title.TextColor3 = getgenv().UI_Themes.Text
    Title.TextSize = 17
    Title.Font = useCustomFont and Enum.Font.GothamBold or Enum.Font.GothamBold
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = TopBar
    
    -- Close button with hover
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Name = "CloseButton"
    CloseBtn.Size = UDim2.new(0, 32, 0, 32)
    CloseBtn.Position = UDim2.new(1, -38, 0.5, -16)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(195, 55, 55)
    CloseBtn.Text = "✕"
    CloseBtn.TextColor3 = getgenv().UI_Themes.Text
    CloseBtn.TextSize = 16
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.Parent = TopBar
    
    local CloseCorner = Instance.new("UICorner")
    CloseCorner.CornerRadius = UDim.new(0, 8)
    CloseCorner.Parent = CloseBtn
    
    -- Hover effects
    CloseBtn.MouseEnter:Connect(function()
        TweenService:Create(CloseBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(220, 65, 65)}):Play()
    end)
    CloseBtn.MouseLeave:Connect(function()
        TweenService:Create(CloseBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(195, 55, 55)}):Play()
    end)
    
    -- Minimize button with hover
    local MinimizeBtn = Instance.new("TextButton")
    MinimizeBtn.Name = "MinimizeButton"
    MinimizeBtn.Size = UDim2.new(0, 32, 0, 32)
    MinimizeBtn.Position = UDim2.new(1, -76, 0.5, -16)
    MinimizeBtn.BackgroundColor3 = getgenv().UI_Themes.Main
    MinimizeBtn.Text = "–"
    MinimizeBtn.TextColor3 = getgenv().UI_Themes.Text
    MinimizeBtn.TextSize = 20
    MinimizeBtn.Font = Enum.Font.GothamBold
    MinimizeBtn.Parent = TopBar
    
    local MinimizeCorner = Instance.new("UICorner")
    MinimizeCorner.CornerRadius = UDim.new(0, 8)
    MinimizeCorner.Parent = MinimizeBtn
    
    MinimizeBtn.MouseEnter:Connect(function()
        TweenService:Create(MinimizeBtn, TweenInfo.new(0.15), {BackgroundColor3 = getgenv().UI_Themes.Secondary}):Play()
    end)
    MinimizeBtn.MouseLeave:Connect(function()
        TweenService:Create(MinimizeBtn, TweenInfo.new(0.15), {BackgroundColor3 = getgenv().UI_Themes.Main}):Play()
    end)
    
    -- Tab container
    local TabContainer = Instance.new("Frame")
    TabContainer.Name = "TabContainer"
    TabContainer.Size = UDim2.new(0, 155, 1, -55)
    TabContainer.Position = UDim2.new(0, 8, 0, 50)
    TabContainer.BackgroundTransparency = 1
    TabContainer.Parent = Main
    
    local TabList = Instance.new("UIListLayout")
    TabList.SortOrder = Enum.SortOrder.LayoutOrder
    TabList.Padding = UDim.new(0, 6)
    TabList.Parent = TabContainer
    
    -- Content container
    local ContentContainer = Instance.new("Frame")
    ContentContainer.Name = "ContentContainer"
    ContentContainer.Size = UDim2.new(1, -178, 1, -60)
    ContentContainer.Position = UDim2.new(0, 168, 0, 55)
    ContentContainer.BackgroundTransparency = 1
    ContentContainer.Parent = Main
    
    local ContentList = Instance.new("UIListLayout")
    ContentList.SortOrder = Enum.SortOrder.LayoutOrder
    ContentList.Padding = UDim.new(0, 8)
    ContentList.Parent = ContentContainer
    
    -- Store data
    local WindowData = {
        ScreenGui = ScreenGui,
        Main = Main,
        TopBar = TopBar,
        TabContainer = TabContainer,
        ContentContainer = ContentContainer,
        Tabs = {},
        CurrentTab = nil,
        MinimizeState = false,
        UseCustomFont = useCustomFont
    }
    
    -- Make draggable
    MakeDraggable(Main, TopBar)
    
    -- Close button
    CloseBtn.MouseButton1Click:Connect(function()
        -- Fade out animation
        local fadeOut = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(Main, fadeOut, {BackgroundTransparency = 1}):Play()
        for _, child in ipairs(Main:GetDescendants()) do
            if child:IsA("TextLabel") or child:IsA("TextButton") then
                TweenService:Create(child, fadeOut, {TextTransparency = 1}):Play()
            end
        end
        task.wait(0.2)
        ScreenGui:Destroy()
    end)
    
    -- Minimize button
    MinimizeBtn.MouseButton1Click:Connect(function()
        WindowData.MinimizeState = not WindowData.MinimizeState
        
        if WindowData.MinimizeState then
            Main:TweenSize(UDim2.new(size.X.Scale, size.X.Offset, 0, 50), "Out", "Quad", 0.25, true)
        else
            Main:TweenSize(size, "Out", "Quad", 0.25, true)
        end
    end)
    
    ScreenGui.Parent = game:GetService("CoreGui")
    
    return WindowData
end

-- Create tab
function getgenv().UI_Factory:CreateTab(windowData, name, icon)
    icon = icon or "●"
    
    local TabBtn = Instance.new("TextButton")
    TabBtn.Name = name
    TabBtn.Size = UDim2.new(1, 0, 0, 38)
    TabBtn.BackgroundColor3 = getgenv().UI_Themes.TabInactive
    TabBtn.Text = icon .. "  " .. name
    TabBtn.TextColor3 = getgenv().UI_Themes.TextSecondary
    TabBtn.TextSize = 13
    TabBtn.Font = windowData.UseCustomFont and Enum.Font.GothamBold or Enum.Font.GothamBold
    TabBtn.TextXAlignment = Enum.TextXAlignment.Left
    TabBtn.TextWrapped = true
    TabBtn.AutoButtonColor = false
    TabBtn.Parent = windowData.TabContainer
    
    local TabCorner = Instance.new("UICorner")
    TabCorner.CornerRadius = UDim.new(0, 8)
    TabCorner.Parent = TabBtn
    
    -- Tab hover
    TabBtn.MouseEnter:Connect(function()
        if TabBtn.BackgroundColor3 ~= getgenv().UI_Themes.TabActive then
            TweenService:Create(TabBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(55, 55, 80)}):Play()
        end
    end)
    
    TabBtn.MouseLeave:Connect(function()
        if TabBtn.BackgroundColor3 ~= getgenv().UI_Themes.TabActive then
            TweenService:Create(TabBtn, TweenInfo.new(0.15), {BackgroundColor3 = getgenv().UI_Themes.TabInactive}):Play()
        end
    end)
    
    local Content = Instance.new("ScrollingFrame")
    Content.Name = name .. "_Content"
    Content.Size = UDim2.new(1, 0, 1, 0)
    Content.BackgroundTransparency = 1
    Content.BorderSizePixel = 0
    Content.ScrollBarThickness = 3
    Content.ScrollBarImageColor3 = getgenv().UI_Themes.Accent
    Content.CanvasSize = UDim2.new(0, 0, 0, 0)
    Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Content.Visible = false
    Content.Parent = windowData.ContentContainer
    
    local ContentList = Instance.new("UIListLayout")
    ContentList.SortOrder = Enum.SortOrder.LayoutOrder
    ContentList.Padding = UDim.new(0, 8)
    ContentList.Parent = Content
    
    local Padding = Instance.new("UIPadding")
    Padding.PaddingRight = UDim.new(0, 12)
    Padding.PaddingTop = UDim.new(0, 5)
    Padding.PaddingBottom = UDim.new(0, 5)
    Padding.Parent = Content
    
    table.insert(windowData.Tabs, {
        Name = name,
        Button = TabBtn,
        Content = Content,
        Elements = {}
    })
    
    -- Tab click
    TabBtn.MouseButton1Click:Connect(function()
        for _, tab in ipairs(windowData.Tabs) do
            if tab.Button.BackgroundColor3 ~= getgenv().UI_Themes.TabInactive then
                TweenService:Create(tab.Button, TweenInfo.new(0.15), {
                    BackgroundColor3 = getgenv().UI_Themes.TabInactive,
                    TextColor3 = getgenv().UI_Themes.TextSecondary
                }):Play()
            end
            tab.Content.Visible = false
        end
        
        TweenService:Create(TabBtn, TweenInfo.new(0.15), {
            BackgroundColor3 = getgenv().UI_Themes.TabActive,
            TextColor3 = getgenv().UI_Themes.Text
        }):Play()
        Content.Visible = true
        windowData.CurrentTab = name
    end)
    
    -- Select first tab
    if #windowData.Tabs == 1 then
        TabBtn.BackgroundColor3 = getgenv().UI_Themes.TabActive
        TabBtn.TextColor3 = getgenv().UI_Themes.Text
        Content.Visible = true
        windowData.CurrentTab = name
    end
    
    return Content
end

-- Create section label
function getgenv().UI_Factory:CreateLabel(parent, text)
    local Label = Instance.new("TextLabel")
    Label.Name = "Label"
    Label.Size = UDim2.new(1, 0, 0, 22)
    Label.BackgroundTransparency = 1
    Label.Text = "  " .. text
    Label.TextColor3 = getgenv().UI_Themes.Text
    Label.TextSize = 14
    Label.Font = Enum.Font.GothamSemibold
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = parent
    return Label
end

-- Create button
function getgenv().UI_Factory:CreateButton(parent, name, callback)
    local Button = Instance.new("TextButton")
    Button.Name = name
    Button.Size = UDim2.new(1, 0, 0, 38)
    Button.BackgroundColor3 = getgenv().UI_Themes.Accent
    Button.Text = name
    Button.TextColor3 = getgenv().UI_Themes.Text
    Button.TextSize = 13
    Button.Font = Enum.Font.GothamBold
    Button.Parent = parent
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = Button
    
    local Stroke = Instance.new("UIStroke")
    Stroke.Color = getgenv().UI_Themes.Border
    Stroke.Thickness = 1
    Stroke.Parent = Button
    
    Button.MouseEnter:Connect(function()
        TweenService:Create(Button, TweenInfo.new(0.15), {BackgroundColor3 = getgenv().UI_Themes.AccentHover}):Play()
    end)
    
    Button.MouseLeave:Connect(function()
        TweenService:Create(Button, TweenInfo.new(0.15), {BackgroundColor3 = getgenv().UI_Themes.Accent}):Play()
    end)
    
    Button.MouseButton1Click:Connect(function()
        -- Click animation
        local originalSize = Button.Size
        TweenService:Create(Button, TweenInfo.new(0.05), {Size = UDim2.new(1, 0, 0, 34)}):Play()
        task.wait(0.05)
        TweenService:Create(Button, TweenInfo.new(0.05), {Size = originalSize}):Play()
        callback()
    end)
    
    return Button
end

-- Create toggle
function getgenv().UI_Factory:CreateToggle(parent, name, default, callback)
    local ToggleFrame = Instance.new("Frame")
    ToggleFrame.Name = name
    ToggleFrame.Size = UDim2.new(1, 0, 0, 32)
    ToggleFrame.BackgroundTransparency = 1
    ToggleFrame.Parent = parent
    
    local ToggleLabel = Instance.new("TextLabel")
    ToggleLabel.Name = "Label"
    ToggleLabel.Size = UDim2.new(1, -55, 1, 0)
    ToggleLabel.BackgroundTransparency = 1
    ToggleLabel.Text = name
    ToggleLabel.TextColor3 = getgenv().UI_Themes.Text
    ToggleLabel.TextSize = 13
    ToggleLabel.Font = Enum.Font.Gotham
    ToggleLabel.TextXAlignment = Enum.TextXAlignment.Left
    ToggleLabel.Parent = ToggleFrame
    
    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Name = "Toggle"
    ToggleBtn.Size = UDim2.new(0, 48, 0, 24)
    ToggleBtn.Position = UDim2.new(1, -52, 0.5, -12)
    ToggleBtn.BackgroundColor3 = default and getgenv().UI_Themes.ToggleOn or getgenv().UI_Themes.ToggleOff
    ToggleBtn.Text = ""
    ToggleBtn.AutoButtonColor = false
    ToggleBtn.Parent = ToggleFrame
    
    local ToggleCorner = Instance.new("UICorner")
    ToggleCorner.CornerRadius = UDim.new(1, 0)
    ToggleCorner.Parent = ToggleBtn
    
    local ToggleCircle = Instance.new("Frame")
    ToggleCircle.Name = "Circle"
    ToggleCircle.Size = UDim2.new(0, 18, 0, 18)
    ToggleCircle.Position = default and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
    ToggleCircle.BackgroundColor3 = getgenv().UI_Themes.Text
    ToggleCircle.Parent = ToggleBtn
    
    local CircleCorner = Instance.new("UICorner")
    CircleCorner.CornerRadius = UDim.new(1, 0)
    CircleCorner.Parent = ToggleCircle
    
    local enabled = default or false
    
    ToggleBtn.MouseButton1Click:Connect(function()
        enabled = not enabled
        
        local targetColor = enabled and getgenv().UI_Themes.ToggleOn or getgenv().UI_Themes.ToggleOff
        local targetPos = enabled and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
        
        TweenService:Create(ToggleBtn, TweenInfo.new(0.2), {BackgroundColor3 = targetColor}):Play()
        TweenService:Create(ToggleCircle, TweenInfo.new(0.2), {Position = targetPos}):Play()
        
        callback(enabled)
    end)
    
    return ToggleFrame, function(state)
        enabled = state
        local targetColor = enabled and getgenv().UI_Themes.ToggleOn or getgenv().UI_Themes.ToggleOff
        local targetPos = enabled and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
        
        ToggleBtn.BackgroundColor3 = targetColor
        ToggleCircle.Position = targetPos
    end
end

-- Create slider
function getgenv().UI_Factory:CreateSlider(parent, name, min, max, default, callback)
    local SliderFrame = Instance.new("Frame")
    SliderFrame.Name = name
    SliderFrame.Size = UDim2.new(1, 0, 0, 55)
    SliderFrame.BackgroundTransparency = 1
    SliderFrame.Parent = parent
    
    local SliderLabel = Instance.new("TextLabel")
    SliderLabel.Name = "Label"
    SliderLabel.Size = UDim2.new(1, -50, 0, 20)
    SliderLabel.BackgroundTransparency = 1
    SliderLabel.Text = name .. ": " .. tostring(default)
    SliderLabel.TextColor3 = getgenv().UI_Themes.Text
    SliderLabel.TextSize = 13
    SliderLabel.Font = Enum.Font.Gotham
    SliderLabel.TextXAlignment = Enum.TextXAlignment.Left
    SliderLabel.Parent = SliderFrame
    
    local SliderBackground = Instance.new("Frame")
    SliderBackground.Name = "SliderBG"
    SliderBackground.Size = UDim2.new(1, 0, 0, 10)
    SliderBackground.Position = UDim2.new(0, 0, 0, 32)
    SliderBackground.BackgroundColor3 = getgenv().UI_Themes.Secondary
    SliderBackground.Parent = SliderFrame
    
    local SliderCorner = Instance.new("UICorner")
    SliderCorner.CornerRadius = UDim.new(0, 5)
    SliderCorner.Parent = SliderBackground
    
    local SliderFill = Instance.new("Frame")
    SliderFill.Name = "Fill"
    SliderFill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    SliderFill.BackgroundColor3 = getgenv().UI_Themes.SliderFill
    SliderFill.Parent = SliderBackground
    
    local FillCorner = Instance.new("UICorner")
    FillCorner.CornerRadius = UDim.new(0, 5)
    FillCorner.Parent = SliderFill
    
    local SliderButton = Instance.new("TextButton")
    SliderButton.Name = "SliderButton"
    SliderButton.Size = UDim2.new(0, 18, 0, 18)
    SliderButton.Position = UDim2.new((default - min) / (max - min), -9, 0.5, -9)
    SliderButton.BackgroundColor3 = getgenv().UI_Themes.Text
    SliderButton.Text = ""
    SliderButton.AutoButtonColor = false
    SliderButton.Parent = SliderBackground
    
    local ButtonCorner = Instance.new("UICorner")
    ButtonCorner.CornerRadius = UDim.new(1, 0)
    ButtonCorner.Parent = SliderButton
    
    local dragging = false
    
    local function updateSlider(input)
        local relativePos = SliderBackground.AbsolutePosition.X
        local width = SliderBackground.AbsoluteSize.X
        local pos = math.clamp((input.Position.X - relativePos) / width, 0, 1)
        local value = math.floor(min + (max - min) * pos)
        
        SliderFill.Size = UDim2.new(pos, 0, 1, 0)
        SliderButton.Position = UDim2.new(pos, -9, 0.5, -9)
        SliderLabel.Text = name .. ": " .. tostring(value)
        
        callback(value)
    end
    
    SliderButton.MouseButton1Down:Connect(function()
        dragging = true
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateSlider(input)
        end
    end)
    
    SliderBackground.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateSlider(input)
        end
    end)
    
    return SliderFrame, function(newValue)
        local pos = (newValue - min) / (max - min)
        SliderFill.Size = UDim2.new(pos, 0, 1, 0)
        SliderButton.Position = UDim2.new(pos, -9, 0.5, -9)
        SliderLabel.Text = name .. ": " .. tostring(newValue)
    end
end

-- Create dropdown
function getgenv().UI_Factory:CreateDropdown(parent, name, options, callback)
    local DropdownFrame = Instance.new("Frame")
    DropdownFrame.Name = name
    DropdownFrame.Size = UDim2.new(1, 0, 0, 38)
    DropdownFrame.BackgroundTransparency = 1
    DropdownFrame.Parent = parent
    
    local DropdownBtn = Instance.new("TextButton")
    DropdownBtn.Name = "DropdownBtn"
    DropdownBtn.Size = UDim2.new(1, 0, 0, 32)
    DropdownBtn.BackgroundColor3 = getgenv().UI_Themes.Secondary
    DropdownBtn.Text = name .. "  ▼"
    DropdownBtn.TextColor3 = getgenv().UI_Themes.Text
    DropdownBtn.TextSize = 13
    DropdownBtn.Font = Enum.Font.Gotham
    DropdownBtn.TextXAlignment = Enum.TextXAlignment.Left
    DropdownBtn.TextWrapped = true
    DropdownBtn.AutoButtonColor = false
    DropdownBtn.Parent = DropdownFrame
    
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 8)
    BtnCorner.Parent = DropdownBtn
    
    local Stroke = Instance.new("UIStroke")
    Stroke.Color = getgenv().UI_Themes.Border
    Stroke.Thickness = 1
    Stroke.Parent = DropdownBtn
    
    local DropdownList = Instance.new("Frame")
    DropdownList.Name = "List"
    DropdownList.Size = UDim2.new(1, 0, 0, 0)
    DropdownList.Position = UDim2.new(0, 0, 0, 34)
    DropdownList.BackgroundColor3 = getgenv().UI_Themes.Secondary
    DropdownList.BorderSizePixel = 0
    DropdownList.Visible = false
    DropdownList.AutomaticSize = Enum.AutomaticSize.Y
    DropdownList.ZIndex = 10
    DropdownList.Parent = DropdownFrame
    
    local ListCorner = Instance.new("UICorner")
    ListCorner.CornerRadius = UDim.new(0, 8)
    ListCorner.Parent = DropdownList
    
    local ListLayout = Instance.new("UIListLayout")
    ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    ListLayout.Padding = UDim.new(0, 2)
    ListLayout.Parent = DropdownList
    
    local ListPadding = Instance.new("UIPadding")
    ListPadding.PaddingTop = UDim.new(0, 5)
    ListPadding.PaddingBottom = UDim.new(0, 5)
    ListPadding.Parent = DropdownList
    
    local ListStroke = Instance.new("UIStroke")
    ListStroke.Color = getgenv().UI_Themes.Border
    ListStroke.Thickness = 1
    ListStroke.Parent = DropdownList
    
    for _, option in ipairs(options) do
        local OptionBtn = Instance.new("TextButton")
        OptionBtn.Name = option
        OptionBtn.Size = UDim2.new(1, -10, 0, 30)
        OptionBtn.Position = UDim2.new(0, 5, 0, 0)
        OptionBtn.BackgroundTransparency = 1
        OptionBtn.Text = option
        OptionBtn.TextColor3 = getgenv().UI_Themes.TextSecondary
        OptionBtn.TextSize = 12
        OptionBtn.Font = Enum.Font.Gotham
        OptionBtn.TextXAlignment = Enum.TextXAlignment.Left
        OptionBtn.AutoButtonColor = false
        OptionBtn.ZIndex = 10
        OptionBtn.Parent = DropdownList
        
        OptionBtn.MouseEnter:Connect(function()
            TweenService:Create(OptionBtn, TweenInfo.new(0.1), {BackgroundColor3 = getgenv().UI_Themes.Main}):Play()
            OptionBtn.TextColor3 = getgenv().UI_Themes.Text
        end)
        
        OptionBtn.MouseLeave:Connect(function()
            TweenService:Create(OptionBtn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(0, 0, 0)}):Play()
            OptionBtn.TextColor3 = getgenv().UI_Themes.TextSecondary
        end)
        
        OptionBtn.MouseButton1Click:Connect(function()
            DropdownBtn.Text = name .. ": " .. option .. "  ▼"
            callback(option)
            
            DropdownList.Visible = false
        end)
    end
    
    DropdownBtn.MouseButton1Click:Connect(function()
        DropdownList.Visible = not DropdownList.Visible
    end)
    
    -- Close dropdown when clicking outside
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if DropdownList.Visible then
            local mousePos = UserInputService:GetMouseLocation()
            local absPos = DropdownFrame.AbsolutePosition
            local absSize = DropdownFrame.AbsoluteSize
            
            if mousePos.X < absPos.X or mousePos.X > absPos.X + absSize.X or
               mousePos.Y < absPos.Y or mousePos.Y > absPos.Y + absSize.Y + (DropdownList.Visible and DropdownList.AbsoluteSize.Y or 0) then
                DropdownList.Visible = false
            end
        end
    end)
    
    return DropdownFrame
end

-- Create input
function getgenv().UI_Factory:CreateInput(parent, name, placeholder, callback)
    local InputFrame = Instance.new("Frame")
    InputFrame.Name = name
    InputFrame.Size = UDim2.new(1, 0, 0, 45)
    InputFrame.BackgroundTransparency = 1
    InputFrame.Parent = parent
    
    local InputLabel = Instance.new("TextLabel")
    InputLabel.Name = "Label"
    InputLabel.Size = UDim2.new(1, 0, 0, 20)
    InputLabel.BackgroundTransparency = 1
    InputLabel.Text = name
    InputLabel.TextColor3 = getgenv().UI_Themes.Text
    InputLabel.TextSize = 13
    InputLabel.Font = Enum.Font.Gotham
    InputLabel.TextXAlignment = Enum.TextXAlignment.Left
    InputLabel.Parent = InputFrame
    
    local InputBox = Instance.new("TextBox")
    InputBox.Name = "Input"
    InputBox.Size = UDim2.new(1, 0, 0, 32)
    InputBox.Position = UDim2.new(0, 0, 0, 24)
    InputBox.BackgroundColor3 = getgenv().UI_Themes.InputBg
    InputBox.Text = ""
    InputBox.PlaceholderText = placeholder or ""
    InputBox.PlaceholderColor3 = getgenv().UI_Themes.TextSecondary
    InputBox.TextColor3 = getgenv().UI_Themes.Text
    InputBox.TextSize = 13
    InputBox.Font = Enum.Font.Gotham
    InputBox.TextXAlignment = Enum.TextXAlignment.Left
    InputBox.ClearTextOnFocus = false
    InputBox.Parent = InputFrame
    
    local InputCorner = Instance.new("UICorner")
    InputCorner.CornerRadius = UDim.new(0, 8)
    InputCorner.Parent = InputBox
    
    local InputStroke = Instance.new("UIStroke")
    InputStroke.Color = getgenv().UI_Themes.Border
    InputStroke.Thickness = 1
    InputStroke.Parent = InputBox
    
    InputBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            callback(InputBox.Text)
        end
    end)
    
    return InputFrame, InputBox
end

-- Create separator
function getgenv().UI_Factory:CreateSeparator(parent)
    local Sep = Instance.new("Frame")
    Sep.Name = "Separator"
    Sep.Size = UDim2.new(1, 0, 0, 1)
    Sep.BackgroundColor3 = getgenv().UI_Themes.Border
    Sep.BackgroundTransparency = 0.5
    Sep.BorderSizePixel = 0
    Sep.Parent = parent
    return Sep
end

-- Create keybind
function getgenv().UI_Factory:CreateKeybind(parent, name, defaultKey, callback)
    local KeybindFrame = Instance.new("Frame")
    KeybindFrame.Name = name
    KeybindFrame.Size = UDim2.new(1, 0, 0, 32)
    KeybindFrame.BackgroundTransparency = 1
    KeybindFrame.Parent = parent
    
    local KeybindLabel = Instance.new("TextLabel")
    KeybindLabel.Name = "Label"
    KeybindLabel.Size = UDim2.new(1, -55, 1, 0)
    KeybindLabel.BackgroundTransparency = 1
    KeybindLabel.Text = name
    KeybindLabel.TextColor3 = getgenv().UI_Themes.Text
    KeybindLabel.TextSize = 13
    KeybindLabel.Font = Enum.Font.Gotham
    KeybindLabel.TextXAlignment = Enum.TextXAlignment.Left
    KeybindLabel.Parent = KeybindFrame
    
    local KeybindBtn = Instance.new("TextButton")
    KeybindBtn.Name = "Keybind"
    KeybindBtn.Size = UDim2.new(0, 50, 0, 26)
    KeybindBtn.Position = UDim2.new(1, -54, 0.5, -13)
    KeybindBtn.BackgroundColor3 = getgenv().UI_Themes.Secondary
    KeybindBtn.Text = defaultKey or "None"
    KeybindBtn.TextColor3 = getgenv().UI_Themes.Text
    KeybindBtn.TextSize = 12
    KeybindBtn.Font = Enum.Font.GothamBold
    KeybindBtn.AutoButtonColor = false
    KeybindBtn.Parent = KeybindFrame
    
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = KeybindBtn
    
    local BtnStroke = Instance.new("UIStroke")
    BtnStroke.Color = getgenv().UI_Themes.Border
    BtnStroke.Thickness = 1
    BtnStroke.Parent = KeybindBtn
    
    local listening = false
    
    KeybindBtn.MouseButton1Click:Connect(function()
        listening = true
        KeybindBtn.Text = "..."
        KeybindBtn.BackgroundColor3 = getgenv().UI_Themes.Accent
        
        local connection
        connection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            
            local key = input.KeyCode
            if key ~= Enum.KeyCode.Unknown then
                KeybindBtn.Text = key.Name
                KeybindBtn.BackgroundColor3 = getgenv().UI_Themes.Secondary
                callback(key)
                listening = false
                connection:Disconnect()
            end
        end)
    end)
    
    return KeybindFrame, function(newKey)
        KeybindBtn.Text = newKey.Name
        callback(newKey)
    end
end
