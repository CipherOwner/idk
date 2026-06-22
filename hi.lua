--[[
    Simple Modern UI Framework
    - Reliable across executors
    - Clean clonefunction usage
    - Basic but effective animations
]]

-- ═══════════════════════════════════════════════════════════════════
-- SERVICES (Safe upvalues)
-- ═══════════════════════════════════════════════════════════════════
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

-- ═══════════════════════════════════════════════════════════════════
-- HELPER FUNCTIONS
-- ═══════════════════════════════════════════════════════════════════
local function tween(obj, props, time)
    time = time or 0.2
    local info = TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local tween = TweenService:Create(obj, info, props)
    tween:Play()
    return tween
end

local function lerp(a, b, t)
    return a + (b - a) * t
end

local function clamp(val, min, max)
    if val < min then return min end
    if val > max then return max end
    return val
end

-- Clone callback safely
local function clone(fn)
    if type(fn) == "function" then
        local ok, result = pcall(clonefunction, fn)
        if ok then return result end
    end
    return fn
end

-- ═══════════════════════════════════════════════════════════════════
-- THEME
-- ═══════════════════════════════════════════════════════════════════
getgenv().UI_Theme = {
    BG = Color3.fromRGB(22, 22, 32),
    BG2 = Color3.fromRGB(32, 32, 48),
    BG3 = Color3.fromRGB(42, 42, 62),
    Accent = Color3.fromRGB(85, 85, 255),
    Accent2 = Color3.fromRGB(105, 105, 255),
    Text = Color3.fromRGB(255, 255, 255),
    Text2 = Color3.fromRGB(170, 170, 180),
    Border = Color3.fromRGB(55, 55, 80),
    TabOn = Color3.fromRGB(65, 65, 195),
    TabOff = Color3.fromRGB(38, 38, 58),
    ToggleOn = Color3.fromRGB(85, 85, 255),
    ToggleOff = Color3.fromRGB(65, 65, 95),
    Error = Color3.fromRGB(200, 55, 55)
}

-- ═══════════════════════════════════════════════════════════════════
-- UI FACTORY
-- ═══════════════════════════════════════════════════════════════════
getgenv().UI = {}

local ID = 0

function getgenv().UI:Create(name, x, y, w, h)
    ID = ID + 1
    local theme = getgenv().UI_Theme
    
    -- ScreenGui
    local gui = Instance.new("ScreenGui")
    gui.Name = "UI_" .. ID
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- Main frame
    local main = Instance.new("Frame")
    main.Name = "Main"
    main.Size = UDim2.new(0, w or 500, 0, h or 350)
    main.Position = UDim2.new(0, x or 100, 0, y or 100)
    main.BackgroundColor3 = theme.BG
    main.BorderSizePixel = 0
    main.Parent = gui
    
    local main_c = Instance.new("UICorner")
    main_c.CornerRadius = UDim.new(0, 10)
    main_c.Parent = main
    
    local main_s = Instance.new("UIStroke")
    main_s.Color = theme.Border
    main_s.Thickness = 1
    main_s.Parent = main
    
    -- Title bar
    local top = Instance.new("Frame")
    top.Name = "Top"
    top.Size = UDim2.new(1, 0, 0, 45)
    top.BackgroundColor3 = theme.BG2
    top.BorderSizePixel = 0
    top.Parent = main
    
    local top_c = Instance.new("UICorner")
    top_c.CornerRadius = UDim.new(0, 10)
    top_c.Parent = top
    
    local top_mask = Instance.new("Frame")
    top_mask.Size = UDim2.new(1, 0, 0, 10)
    top_mask.Position = UDim2.new(0, 0, 1, -10)
    top_mask.BackgroundColor3 = theme.BG2
    top_mask.BorderSizePixel = 0
    top_mask.Parent = top
    
    -- Accent line
    local accent = Instance.new("Frame")
    accent.Size = UDim2.new(1, 0, 0, 3)
    accent.BackgroundColor3 = theme.Accent
    accent.BorderSizePixel = 0
    accent.Parent = top
    
    local accent_g = Instance.new("UIGradient")
    accent_g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, theme.Accent),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(130, 95, 255)),
        ColorSequenceKeypoint.new(1, theme.Accent)
    })
    accent_g.Parent = accent
    
    -- Title text
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -80, 1, 0)
    title.Position = UDim2.new(0, 15, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = name or "UI"
    title.TextColor3 = theme.Text
    title.TextSize = 16
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = top
    
    -- Close button
    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 30, 0, 30)
    close.Position = UDim2.new(1, -35, 0.5, -15)
    close.BackgroundColor3 = theme.Error
    close.Text = "X"
    close.TextColor3 = theme.Text
    close.TextSize = 14
    close.Font = Enum.Font.GothamBold
    close.Parent = top
    
    local close_c = Instance.new("UICorner")
    close_c.CornerRadius = UDim.new(0, 6)
    close_c.Parent = close
    
    close.MouseButton1Click:Connect(function()
        tween(main, {Size = UDim2.new(0, w or 500, 0, 0)}, 0.3)
        task.wait(0.3)
        gui:Destroy()
    end)
    
    -- Minimize button
    local min = Instance.new("TextButton")
    min.Size = UDim2.new(0, 30, 0, 30)
    min.Position = UDim2.new(1, -70, 0.5, -15)
    min.BackgroundColor3 = theme.BG
    min.Text = "_"
    min.TextColor3 = theme.Text
    min.TextSize = 16
    min.Font = Enum.Font.GothamBold
    min.Parent = top
    
    local min_c = Instance.new("UICorner")
    min_c.CornerRadius = UDim.new(0, 6)
    min_c.Parent = min
    
    -- Tab container
    local tabs = Instance.new("Frame")
    tabs.Name = "Tabs"
    tabs.Size = UDim2.new(0, 140, 1, -55)
    tabs.Position = UDim2.new(0, 8, 0, 50)
    tabs.BackgroundTransparency = 1
    tabs.Parent = main
    
    local tabs_l = Instance.new("UIListLayout")
    tabs_l.SortOrder = Enum.SortOrder.LayoutOrder
    tabs_l.Padding = UDim.new(0, 5)
    tabs_l.Parent = tabs
    
    -- Content area
    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Size = UDim2.new(1, -160, 1, -58)
    content.Position = UDim2.new(0, 155, 0, 52)
    content.BackgroundTransparency = 1
    content.Parent = main
    
    -- Drag system
    local dragging = false
    local start = nil
    local start_pos = nil
    
    top.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            start = inp.Position
            start_pos = main.Position
        end
    end)
    
    top.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    RunService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = inp.Position - start
            main.Position = UDim2.new(0, start_pos.X.Offset + delta.X, 0, start_pos.Y.Offset + delta.Y)
        end
    end)
    
    -- Hover effects
    close.MouseEnter:Connect(function()
        tween(close, {BackgroundColor3 = Color3.fromRGB(220, 70, 70)}, 0.1)
    end)
    
    close.MouseLeave:Connect(function()
        tween(close, {BackgroundColor3 = theme.Error}, 0.1)
    end)
    
    min.MouseEnter:Connect(function()
        tween(min, {BackgroundColor3 = theme.BG3}, 0.1)
    end)
    
    min.MouseLeave:Connect(function()
        tween(min, {BackgroundColor3 = theme.BG}, 0.1)
    end)
    
    local minimized = false
    local full_size = UDim2.new(0, w or 500, 0, h or 350)
    
    min.MouseButton1Click:Connect(function()
        minimized = not minimized
        if minimized then
            tween(main, {Size = UDim2.new(0, w or 500, 0, 50)}, 0.3)
        else
            tween(main, {Size = full_size}, 0.3)
        end
    end)
    
    gui.Parent = CoreGui
    
    return {
        GUI = gui,
        Main = main,
        Tabs = tabs,
        Content = content,
        AddTab = function(self, name, icon)
            icon = icon or ">"
            local theme = getgenv().UI_Theme
            
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 38)
            btn.BackgroundColor3 = theme.TabOff
            btn.Text = icon .. " " .. name
            btn.TextColor3 = theme.Text2
            btn.TextSize = 13
            btn.Font = Enum.Font.GothamBold
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.AutoButtonColor = false
            btn.Parent = self.Tabs
            
            local btn_c = Instance.new("UICorner")
            btn_c.CornerRadius = UDim.new(0, 8)
            btn_c.Parent = btn
            
            local btn_s = Instance.new("UIStroke")
            btn_s.Color = theme.Border
            btn_s.Thickness = 1
            btn_s.Parent = btn
            
            local page = Instance.new("ScrollingFrame")
            page.Size = UDim2.new(1, 0, 1, 0)
            page.BackgroundTransparency = 1
            page.BorderSizePixel = 0
            page.ScrollBarThickness = 3
            page.ScrollBarImageColor3 = theme.Accent
            page.CanvasSize = UDim2.new(0, 0, 0, 0)
            page.AutomaticCanvasSize = Enum.AutomaticSize.Y
            page.Visible = false
            page.Parent = self.Content
            
            local page_l = Instance.new("UIListLayout")
            page_l.SortOrder = Enum.SortOrder.LayoutOrder
            page_l.Padding = UDim.new(0, 8)
            page_l.Parent = page
            
            local page_p = Instance.new("UIPadding")
            page_p.PaddingRight = UDim.new(0, 10)
            page_p.PaddingTop = UDim.new(0, 5)
            page_p.PaddingBottom = UDim.new(0, 10)
            page_p.Parent = page
            
            local is_first = (#self.Tabs:GetChildren() == 1)
            
            -- Clone handlers for memory safety
            local on_enter = clone(function()
                if btn.BackgroundColor3 ~= theme.TabOn then
                    tween(btn, {BackgroundColor3 = Color3.fromRGB(55, 55, 80)}, 0.1)
                end
            end)
            
            local on_leave = clone(function()
                if btn.BackgroundColor3 ~= theme.TabOn then
                    tween(btn, {BackgroundColor3 = theme.TabOff}, 0.1)
                end
            end)
            
            local on_click = clone(function()
                -- Deactivate all
                for _, child in pairs(self.Tabs:GetChildren()) do
                    if child:IsA("TextButton") and child.BackgroundColor3 == theme.TabOn then
                        tween(child, {BackgroundColor3 = theme.TabOff, TextColor3 = theme.Text2}, 0.1)
                    end
                end
                for _, child in pairs(self.Content:GetChildren()) do
                    if child:IsA("ScrollingFrame") then
                        child.Visible = false
                    end
                end
                
                -- Activate this
                tween(btn, {BackgroundColor3 = theme.TabOn, TextColor3 = theme.Text}, 0.15)
                page.Visible = true
            end)
            
            btn.MouseEnter:Connect(on_enter)
            btn.MouseLeave:Connect(on_leave)
            btn.MouseButton1Click:Connect(on_click)
            
            if is_first then
                btn.BackgroundColor3 = theme.TabOn
                btn.TextColor3 = theme.Text
                page.Visible = true
            end
            
            -- Add methods
            page.Label = function(text, color)
                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, 0, 0, 24)
                lbl.BackgroundTransparency = 1
                lbl.Text = "  " .. (text or "")
                lbl.TextColor3 = color or theme.Text
                lbl.TextSize = 14
                lbl.Font = Enum.Font.GothamSemibold
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Parent = page
                return lbl
            end
            
            page.Button = function(name, color, cb)
                color = color or theme.Accent
                cb = cb or function() end
                
                local btn2 = Instance.new("TextButton")
                btn2.Size = UDim2.new(1, 0, 0, 38)
                btn2.BackgroundColor3 = color
                btn2.Text = name
                btn2.TextColor3 = theme.Text
                btn2.TextSize = 13
                btn2.Font = Enum.Font.GothamBold
                btn2.Parent = page
                
                local btn2_c = Instance.new("UICorner")
                btn2_c.CornerRadius = UDim.new(0, 8)
                btn2_c.Parent = btn2
                
                local btn2_s = Instance.new("UIStroke")
                btn2_s.Color = theme.Border
                btn2_s.Thickness = 1
                btn2_s.Parent = btn2
                
                local enter_h = clone(function()
                    tween(btn2, {BackgroundColor3 = Color3.fromRGB(
                        math.floor(color.R * 255 + 15),
                        math.floor(color.G * 255 + 15),
                        math.floor(color.B * 255 + 15)
                    )}, 0.1)
                end)
                
                local leave_h = clone(function()
                    tween(btn2, {BackgroundColor3 = color}, 0.1)
                end)
                
                local click_h = clone(function()
                    tween(btn2, {Size = UDim2.new(1, 0, 0, 34)}, 0.05)
                    task.wait(0.05)
                    tween(btn2, {Size = UDim2.new(1, 0, 0, 38)}, 0.15)
                    cb()
                end)
                
                btn2.MouseEnter:Connect(enter_h)
                btn2.MouseLeave:Connect(leave_h)
                btn2.MouseButton1Click:Connect(click_h)
                
                return btn2
            end
            
            page.Toggle = function(name, default, cb)
                default = default or false
                cb = cb or function() end
                
                local frame = Instance.new("Frame")
                frame.Size = UDim2.new(1, 0, 0, 34)
                frame.BackgroundTransparency = 1
                frame.Parent = page
                
                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -55, 1, 0)
                lbl.BackgroundTransparency = 1
                lbl.Text = name
                lbl.TextColor3 = theme.Text
                lbl.TextSize = 13
                lbl.Font = Enum.Font.Gotham
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Parent = frame
                
                local btn3 = Instance.new("TextButton")
                btn3.Size = UDim2.new(0, 48, 0, 24)
                btn3.Position = UDim2.new(1, -52, 0.5, -12)
                btn3.BackgroundColor3 = default and theme.ToggleOn or theme.ToggleOff
                btn3.Text = ""
                btn3.Parent = frame
                
                local btn3_c = Instance.new("UICorner")
                btn3_c.CornerRadius = UDim.new(1, 0)
                btn3_c.Parent = btn3
                
                local circle = Instance.new("Frame")
                circle.Size = UDim2.new(0, 18, 0, 18)
                circle.Position = default and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
                circle.BackgroundColor3 = theme.Text
                circle.Parent = btn3
                
                local circle_c = Instance.new("UICorner")
                circle_c.CornerRadius = UDim.new(1, 0)
                circle_c.Parent = circle
                
                local enabled = default
                
                local toggle_cb = clone(function()
                    enabled = not enabled
                    local new_color = enabled and theme.ToggleOn or theme.ToggleOff
                    local new_pos = enabled and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
                    
                    tween(btn3, {BackgroundColor3 = new_color}, 0.15)
                    tween(circle, {Position = new_pos}, 0.2)
                    
                    cb(enabled)
                end)
                
                btn3.MouseButton1Click:Connect(toggle_cb)
                
                return frame, function(state)
                    enabled = state
                    local new_color = enabled and theme.ToggleOn or theme.ToggleOff
                    local new_pos = enabled and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
                    btn3.BackgroundColor3 = new_color
                    circle.Position = new_pos
                end
            end
            
            page.Slider = function(name, min, max, default, suffix, cb)
                min = min or 0
                max = max or 100
                default = default or (min + max) / 2
                suffix = suffix or ""
                cb = cb or function() end
                
                local frame = Instance.new("Frame")
                frame.Size = UDim2.new(1, 0, 0, 55)
                frame.BackgroundTransparency = 1
                frame.Parent = page
                
                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -50, 0, 20)
                lbl.BackgroundTransparency = 1
                lbl.Text = name .. ": " .. math.floor(default) .. suffix
                lbl.TextColor3 = theme.Text
                lbl.TextSize = 13
                lbl.Font = Enum.Font.Gotham
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Parent = frame
                
                local track = Instance.new("Frame")
                track.Size = UDim2.new(1, 0, 0, 10)
                track.Position = UDim2.new(0, 0, 0, 32)
                track.BackgroundColor3 = theme.BG3
                track.Parent = frame
                
                local track_c = Instance.new("UICorner")
                track_c.CornerRadius = UDim.new(0, 5)
                track_c.Parent = track
                
                local fill = Instance.new("Frame")
                fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
                fill.BackgroundColor3 = theme.Accent
                fill.Parent = track
                
                local fill_c = Instance.new("UICorner")
                fill_c.CornerRadius = UDim.new(0, 5)
                fill_c.Parent = fill
                
                local thumb = Instance.new("Frame")
                thumb.Size = UDim2.new(0, 18, 0, 18)
                thumb.Position = UDim2.new((default - min) / (max - min), -9, 0.5, -9)
                thumb.BackgroundColor3 = theme.Text
                thumb.Parent = track
                
                local thumb_c = Instance.new("UICorner")
                thumb_c.CornerRadius = UDim.new(1, 0)
                thumb_c.Parent = thumb
                
                local dragging2 = false
                
                local update = clone(function(inp)
                    local pos = clamp((inp.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                    local val = min + (max - min) * pos
                    val = math.floor(val)
                    
                    fill.Size = UDim2.new(pos, 0, 1, 0)
                    thumb.Position = UDim2.new(pos, -9, 0.5, -9)
                    lbl.Text = name .. ": " .. val .. suffix
                    
                    cb(val)
                end)
                
                local start_d = clone(function()
                    dragging2 = true
                end)
                
                local end_d = clone(function()
                    dragging2 = false
                end)
                
                thumb.MouseButton1Down:Connect(start_d)
                
                UserInputService.InputEnded:Connect(function(inp)
                    if dragging2 and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                        end_d()
                    end
                end)
                
                UserInputService.InputChanged:Connect(function(inp)
                    if dragging2 and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                        update(inp)
                    end
                end)
                
                track.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        start_d()
                        update(inp)
                    end
                end)
                
                return frame, function(val)
                    val = clamp(val, min, max)
                    local pos = (val - min) / (max - min)
                    fill.Size = UDim2.new(pos, 0, 1, 0)
                    thumb.Position = UDim2.new(pos, -9, 0.5, -9)
                    lbl.Text = name .. ": " .. math.floor(val) .. suffix
                end
            end
            
            page.Dropdown = function(name, options, cb)
                options = options or {"Option 1"}
                cb = cb or function() end
                
                local frame = Instance.new("Frame")
                frame.Size = UDim2.new(1, 0, 0, 40)
                frame.BackgroundTransparency = 1
                frame.Parent = page
                
                local btn4 = Instance.new("TextButton")
                btn4.Size = UDim2.new(1, 0, 0, 34)
                btn4.BackgroundColor3 = theme.BG2
                btn4.Text = name .. "  v"
                btn4.TextColor3 = theme.Text
                btn4.TextSize = 13
                btn4.Font = Enum.Font.Gotham
                btn4.TextXAlignment = Enum.TextXAlignment.Left
                btn4.AutoButtonColor = false
                btn4.Parent = frame
                
                local btn4_c = Instance.new("UICorner")
                btn4_c.CornerRadius = UDim.new(0, 8)
                btn4_c.Parent = btn4
                
                local btn4_s = Instance.new("UIStroke")
                btn4_s.Color = theme.Border
                btn4_s.Thickness = 1
                btn4_s.Parent = btn4
                
                local list = Instance.new("Frame")
                list.Size = UDim2.new(1, 0, 0, 0)
                list.Position = UDim2.new(0, 0, 0, 36)
                list.BackgroundColor3 = theme.BG2
                list.BorderSizePixel = 0
                list.Visible = false
                list.AutomaticSize = Enum.AutomaticSize.Y
                list.ZIndex = 10
                list.Parent = frame
                
                local list_c = Instance.new("UICorner")
                list_c.CornerRadius = UDim.new(0, 8)
                list_c.Parent = list
                
                local list_l = Instance.new("UIListLayout")
                list_l.SortOrder = Enum.SortOrder.LayoutOrder
                list_l.Padding = UDim.new(0, 2)
                list_l.Parent = list
                
                local list_p = Instance.new("UIPadding")
                list_p.PaddingTop = UDim.new(0, 5)
                list_p.PaddingBottom = UDim.new(0, 5)
                list_p.Parent = list
                
                for _, opt in ipairs(options) do
                    local opt_btn = Instance.new("TextButton")
                    opt_btn.Size = UDim2.new(1, -10, 0, 30)
                    opt_btn.Position = UDim2.new(0, 5, 0, 0)
                    opt_btn.BackgroundTransparency = 1
                    opt_btn.Text = opt
                    opt_btn.TextColor3 = theme.Text2
                    opt_btn.TextSize = 12
                    opt_btn.Font = Enum.Font.Gotham
                    opt_btn.TextXAlignment = Enum.TextXAlignment.Left
                    opt_btn.AutoButtonColor = false
                    opt_btn.ZIndex = 10
                    opt_btn.Parent = list
                    
                    local enter_h2 = clone(function()
                        tween(opt_btn, {BackgroundColor3 = theme.BG3}, 0.08)
                        opt_btn.TextColor3 = theme.Text
                    end)
                    
                    local leave_h2 = clone(function()
                        tween(opt_btn, {BackgroundColor3 = Color3.fromRGB(0, 0, 0)}, 0.08)
                        opt_btn.TextColor3 = theme.Text2
                    end)
                    
                    local click_h2 = clone(function()
                        btn4.Text = name .. ": " .. opt .. "  v"
                        list.Visible = false
                        cb(opt)
                    end)
                    
                    opt_btn.MouseEnter:Connect(enter_h2)
                    opt_btn.MouseLeave:Connect(leave_h2)
                    opt_btn.MouseButton1Click:Connect(click_h2)
                end
                
                local is_open = false
                
                local toggle_d = clone(function()
                    is_open = not is_open
                    list.Visible = is_open
                    if is_open then
                        tween(list, {Size = UDim2.new(1, 0, 0, #options * 32 + 10)}, 0.2)
                    else
                        tween(list, {Size = UDim2.new(1, 0, 0, 0)}, 0.15)
                    end
                end)
                
                btn4.MouseButton1Click:Connect(toggle_d)
                
                return frame
            end
            
            page.Input = function(name, placeholder, cb)
                cb = cb or function() end
                
                local frame = Instance.new("Frame")
                frame.Size = UDim2.new(1, 0, 0, 48)
                frame.BackgroundTransparency = 1
                frame.Parent = page
                
                local lbl2 = Instance.new("TextLabel")
                lbl2.Size = UDim2.new(1, 0, 0, 20)
                lbl2.BackgroundTransparency = 1
                lbl2.Text = name
                lbl2.TextColor3 = theme.Text
                lbl2.TextSize = 13
                lbl2.Font = Enum.Font.Gotham
                lbl2.TextXAlignment = Enum.TextXAlignment.Left
                lbl2.Parent = frame
                
                local box = Instance.new("TextBox")
                box.Size = UDim2.new(1, 0, 0, 34)
                box.Position = UDim2.new(0, 0, 0, 24)
                box.BackgroundColor3 = theme.BG2
                box.Text = ""
                box.PlaceholderText = placeholder or ""
                box.PlaceholderColor3 = theme.Text2
                box.TextColor3 = theme.Text
                box.TextSize = 13
                box.Font = Enum.Font.Gotham
                box.ClearTextOnFocus = false
                box.Parent = frame
                
                local box_c = Instance.new("UICorner")
                box_c.CornerRadius = UDim.new(0, 8)
                box_c.Parent = box
                
                local box_s = Instance.new("UIStroke")
                box_s.Color = theme.Border
                box_s.Thickness = 1
                box_s.Parent = box
                
                box.FocusLost:Connect(function(enter)
                    if enter then cb(box.Text) end
                end)
                
                return frame, box
            end
            
            page.Keybind = function(name, default_key, cb)
                cb = cb or function() end
                default_key = default_key or Enum.KeyCode.Unknown
                
                local frame = Instance.new("Frame")
                frame.Size = UDim2.new(1, 0, 0, 34)
                frame.BackgroundTransparency = 1
                frame.Parent = page
                
                local lbl3 = Instance.new("TextLabel")
                lbl3.Size = UDim2.new(1, -55, 1, 0)
                lbl3.BackgroundTransparency = 1
                lbl3.Text = name
                lbl3.TextColor3 = theme.Text
                lbl3.TextSize = 13
                lbl3.Font = Enum.Font.Gotham
                lbl3.TextXAlignment = Enum.TextXAlignment.Left
                lbl3.Parent = frame
                
                local btn5 = Instance.new("TextButton")
                btn5.Size = UDim2.new(0, 55, 0, 28)
                btn5.Position = UDim2.new(1, -59, 0.5, -14)
                btn5.BackgroundColor3 = theme.BG2
                btn5.Text = default_key.Name or "None"
                btn5.TextColor3 = theme.Text
                btn5.TextSize = 12
                btn5.Font = Enum.Font.GothamBold
                btn5.Parent = frame
                
                local btn5_c = Instance.new("UICorner")
                btn5_c.CornerRadius = UDim.new(0, 6)
                btn5_c.Parent = btn5
                
                local listening = false
                local conn = nil
                
                local click_h3 = clone(function()
                    if listening then return end
                    listening = true
                    btn5.Text = "..."
                    btn5.BackgroundColor3 = theme.Accent
                    
                    conn = UserInputService.InputBegan:Connect(function(inp)
                        local key = inp.KeyCode
                        if key ~= Enum.KeyCode.Unknown then
                            listening = false
                            btn5.Text = key.Name
                            btn5.BackgroundColor3 = theme.BG2
                            cb(key)
                            conn:Disconnect()
                            conn = nil
                        end
                    end)
                end)
                
                btn5.MouseButton1Click:Connect(click_h3)
                
                return frame
            end
            
            page.Sep = function()
                local sep = Instance.new("Frame")
                sep.Size = UDim2.new(1, 0, 0, 1)
                sep.BackgroundColor3 = theme.Border
                sep.BackgroundTransparency = 0.5
                sep.BorderSizePixel = 0
                sep.Parent = page
                return sep
            end
            
            return page
        end
    }
end

print("Simple Modern UI loaded!")
