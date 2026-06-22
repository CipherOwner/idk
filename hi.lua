--[[
    Modern UI Framework V3
    - Proper clonefunction usage for callbacks
    - Advanced upvalue optimization
    - Enhanced UI components
    - Custom Tahoma-Modern font support
]]

-- ═══════════════════════════════════════════════════════════════════
-- SERVICES & UPVALUES (All local for performance)
-- ═══════════════════════════════════════════════════════════════════
local Services = setmetatable({}, {__index = function(self, index)
    local service = game:GetService(index)
    self[index] = service
    return service
end})

local TweenService = Services.TweenService
local RunService = Services.RunService
local UserInputService = Services.UserInputService
local HttpService = Services.HttpService
local Players = Services.Players
local CoreGui = Services.CoreGui

-- Native functions (upvalue cached)
local assert = assert
local error = error
local getfenv = getfenv
local setfenv = setfenv
local pcall = pcall
local type = type
local pairs = pairs
local ipairs = ipairs
local next = next
local select = select
local tonumber = tonumber
local tostring = tostring
local rawget = rawget
local rawset = rawset
local rawlen = rawlen
local getmetatable = getmetatable
local setmetatable = setmetatable
local tick = tick
local time = time or tick
local wait = task.wait
local delay = task.delay
local spawn = task.spawn

-- Table functions (upvalue cached)
local table_concat = table.concat
local table_insert = table.insert
local table_remove = table.remove
local table_sort = table.sort
local table_create = table.create
local table_clear = table.clear

-- String functions
local string_byte = string.byte
local string_char = string.char
local string_find = string.find
local string_format = string.format
local string_gmatch = string.gmatch
local string_gsub = string.gsub
local string_len = string.len
local string_lower = string.lower
local string_match = string.match
local string_rep = string.rep
local string_reverse = string.reverse
local string_sub = string.sub
local string_upper = string.upper

-- Math functions
local math_abs = math.abs
local math_acos = math.acos
local math_asin = math.asin
local math_atan = math.atan
local math_atan2 = math.atan2
local math_ceil = math.ceil
local math_cos = math.cos
local math_cosh = math.cosh
local math_exp = math.exp
local math_floor = math.floor
local math_fmod = math.fmod
local math_frexp = math.frexp
local math_ldexp = math.ldexp
local math_log = math.log
local math_log10 = math.log10
local math_max = math.max
local math_min = math.min
local math_modf = math.modf
local math_pow = math.pow
local math_rad = math.rad
local math_random = math.random
local math_randomseed = math.randomseed
local math_sin = math.sin
local math_sinh = math.sinh
local math_sqrt = math.sqrt
local math_tan = math.tan
local math_tanh = math.tanh
local math_huge = math.huge
local math_pi = math.pi

-- Enum shortcuts
local Enum_KeyCode = Enum.KeyCode
local Enum_UserInputType = Enum.UserInputType
local Enum_EasingStyle = Enum.EasingStyle
local Enum_EasingDirection = Enum.EasingDirection
local Enum_TextXAlignment = Enum.TextXAlignment
local Enum_TextYAlignment = Enum.TextYAlignment
local Enum_SortOrder = Enum.SortOrder
local Enum_ZIndexBehavior = Enum.ZIndexBehavior
local Enum_AutomaticSize = Enum.AutomaticSize
local Enum_ScrollingDirection = Enum.ScrollingDirection
local Enum_ElasticBehavior = Enum.ElasticBehavior

-- ═══════════════════════════════════════════════════════════════════
-- CLONEFUNCTION UTILITIES
-- ═══════════════════════════════════════════════════════════════════

-- Clone callback with upvalue isolation
local function createCallback(func, ...)
    if type(func) ~= "function" then return func end
    
    local upvalues = {...}
    local captured = table_create(#upvalues)
    
    for i = 1, #upvalues do
        captured[i] = upvalues[i]
    end
    
    -- Create isolated function with cloned upvalues
    local clonedFunc = clonefunction(func)
    
    -- Set upvalue environment (some executors support this)
    pcall(function()
        local env = {}
        for i = 1, #captured do
            env[i] = captured[i]
        end
        -- Alternative: use debug library if available
        if debug and debug.setupvalue then
            local i = 1
            for _, upval in ipairs(captured) do
                debug.setupvalue(clonedFunc, i, upval)
                i = i + 1
            end
        end
    end)
    
    return clonedFunc
end

-- Clone event handler for memory safety
local function createEventHandler(callback, cleanupFunc)
    local handler = clonefunction(callback)
    local onCleanup = cleanupFunc and clonefunction(cleanupFunc)
    
    return {
        handler = handler,
        cleanup = onCleanup,
        connected = true,
        
        disconnect = function(self)
            self.connected = false
            if self.cleanup then
                pcall(self.cleanup)
            end
        end
    }
end

-- Clone tween creation function for performance
local function createTweenClone()
    return clonefunction(function(obj, info, props)
        return TweenService:Create(obj, info, props)
    end)
end

local tweenCreator = createTweenClone()

-- ═══════════════════════════════════════════════════════════════════
-- MATH UTILITIES
-- ═══════════════════════════════════════════════════════════════════

local MathUtils = {
    -- Clamp value
    clamp = function(value, minVal, maxVal)
        if value < minVal then return minVal end
        if value > maxVal then return maxVal end
        return value
    end,
    
    -- Linear interpolation
    lerp = function(a, b, t)
        return a + (b - a) * t
    end,
    
    -- Inverse lerp
    inverseLerp = function(a, b, value)
        if a == b then return 0 end
        return (value - a) / (b - a)
    end,
    
    -- Remap value from one range to another
    remap = function(value, inMin, inMax, outMin, outMax)
        local t = (value - inMin) / (inMax - inMin)
        return outMin + (outMax - outMin) * t
    end,
    
    -- Ease functions
    smoothstep = function(t)
        t = MathUtils.clamp(t, 0, 1)
        return t * t * (3 - 2 * t)
    end,
    
    smootherstep = function(t)
        t = MathUtils.clamp(t, 0, 1)
        return t * t * t * (t * (t * 6 - 15) + 10)
    end,
    
    easeOutCubic = function(t)
        return 1 - math_pow(1 - t, 3)
    end,
    
    easeInCubic = function(t)
        return t * t * t
    end,
    
    easeInOutCubic = function(t)
        if t < 0.5 then
            return 4 * t * t * t
        else
            return 1 - math_pow(-2 * t + 2, 3) / 2
        end
    end,
    
    easeOutElastic = function(t)
        local c4 = (2 * math_pi) / 3
        if t == 0 then return 0 end
        if t == 1 then return 1 end
        return math_pow(2, -10 * t) * math_sin((t * 10 - 0.75) * c4) + 1
    end,
    
    easeOutBack = function(t)
        local c1 = 1.70158
        local c3 = c1 + 1
        return 1 + c3 * math_pow(t - 1, 3) + c1 * math_pow(t - 1, 2)
    end,
    
    easeInBack = function(t)
        local c1 = 1.70158
        local c3 = c1 + 1
        return c3 * t * t * t - c1 * t * t
    end,
    
    easeOutBounce = function(t)
        local n1 = 7.5625
        local d1 = 2.75
        
        if t < 1 / d1 then
            return n1 * t * t
        elseif t < 2 / d1 then
            t = t - 1.5 / d1
            return n1 * t * t + 0.75
        elseif t < 2.5 / d1 then
            t = t - 2.25 / d1
            return n1 * t * t + 0.9375
        else
            t = t - 2.625 / d1
            return n1 * t * t + 0.984375
        end
    end,
    
    -- Spring physics
    spring = function(current, target, velocity, stiffness, damping, dt)
        local displacement = current - target
        local springForce = -stiffness * displacement
        local dampingForce = damping * velocity
        local acceleration = (springForce - dampingForce)
        
        local newVelocity = velocity + acceleration * dt
        local newPosition = current + newVelocity * dt
        
        return newPosition, newVelocity
    end
}

-- ═══════════════════════════════════════════════════════════════════
-- COLOR UTILITIES
-- ═══════════════════════════════════════════════════════════════════

local ColorUtils = {
    rgb = function(r, g, b)
        return Color3.fromRGB(r or 255, g or 255, b or 255)
    end,
    
    hsl = function(h, s, l)
        return Color3.fromHSV(h, s, l)
    end,
    
    hex = function(hex)
        return Color3.fromHex(hex)
    end,
    
    lerp = function(color1, color2, t)
        return color1:Lerp(color2, t)
    end,
    
    lighten = function(color, amount)
        local h, s, v = color:ToHSV()
        return Color3.fromHSV(h, s, MathUtils.clamp(v + amount, 0, 1))
    end,
    
    darken = function(color, amount)
        local h, s, v = color:ToHSV()
        return Color3.fromHSV(h, s, MathUtils.clamp(v - amount, 0, 1))
    end,
    
    saturate = function(color, amount)
        local h, s, v = color:ToHSV()
        return Color3.fromHSV(h, MathUtils.clamp(s + amount, 0, 1), v)
    end,
    
    desaturate = function(color, amount)
        local h, s, v = color:ToHSV()
        return Color3.fromHSV(h, MathUtils.clamp(s - amount, 0, 1), v)
    end
}

-- ═══════════════════════════════════════════════════════════════════
-- ANIMATION SYSTEM
-- ═══════════════════════════════════════════════════════════════════

local Animations = {
    tweens = {},
    
    -- Quick tween
    tween = function(obj, props, duration, easingFunc, callback)
        duration = duration or 0.3
        easingFunc = easingFunc or MathUtils.easeOutCubic
        
        local startTime = tick()
        local startValues = {}
        
        -- Capture start values
        for prop, _ in pairs(props) do
            startValues[prop] = obj[prop]
        end
        
        local connection
        connection = RunService.RenderStepped:Connect(function()
            local elapsed = tick() - startTime
            local t = MathUtils.clamp(elapsed / duration, 0, 1)
            local easedT = easingFunc(t)
            
            for prop, endValue in pairs(props) do
                local startVal = startValues[prop]
                
                if type(endValue) == "number" then
                    obj[prop] = MathUtils.lerp(startVal, endValue, easedT)
                elseif type(endValue) == "Color3" then
                    obj[prop] = startVal:Lerp(endValue, easedT)
                elseif type(endValue) == "UDim2" then
                    obj[prop] = UDim2.new(
                        MathUtils.lerp(startVal.X.Scale, endValue.X.Scale, easedT),
                        MathUtils.lerp(startVal.X.Offset, endValue.X.Offset, easedT),
                        MathUtils.lerp(startVal.Y.Scale, endValue.Y.Scale, easedT),
                        MathUtils.lerp(startVal.Y.Offset, endValue.Y.Offset, easedT)
                    )
                elseif type(endValue) == "UDim" then
                    obj[prop] = UDim.new(
                        MathUtils.lerp(startVal.Scale, endValue.Scale, easedT),
                        MathUtils.lerp(startVal.Offset, endValue.Offset, easedT)
                    )
                end
            end
            
            if t >= 1 then
                connection:Disconnect()
                if callback then
                    callback()
                end
            end
        end)
        
        return connection
    end,
    
    -- Spring tween
    springTween = function(obj, props, stiffness, damping, callback)
        stiffness = stiffness or 200
        damping = damping or 20
        
        local springs = {}
        local connections = {}
        
        for prop, targetValue in pairs(props) do
            springs[prop] = {
                current = obj[prop],
                target = targetValue,
                velocity = 0
            }
            
            local connection
            connection = RunService.RenderStepped:Connect(function(dt)
                local spring = springs[prop]
                local newPos, newVel = MathUtils.spring(spring.current, spring.target, spring.velocity, stiffness, damping, dt)
                
                spring.current = newPos
                spring.velocity = newVel
                
                if type(targetValue) == "number" then
                    obj[prop] = newPos
                elseif type(targetValue) == "Color3" then
                    obj[prop] = ColorUtils.lerp(Color3.new(), targetValue, newPos)
                end
                
                -- Check if done
                if math_abs(spring.target - spring.current) < 0.001 and math_abs(spring.velocity) < 0.001 then
                    connection:Disconnect()
                    connections[prop] = nil
                    
                    -- Check if all done
                    local allDone = true
                    for _, c in pairs(connections) do
                        if c then allDone = false break end
                    end
                    
                    if allDone and callback then
                        callback()
                    end
                end
            end)
            
            connections[prop] = connection
        end
        
        return connections
    end,
    
    -- Stop all tweens on object
    stop = function(obj)
        -- Cleanup would be handled by the connections
    end
}

-- ═══════════════════════════════════════════════════════════════════
-- THEME CONFIGURATION
-- ═══════════════════════════════════════════════════════════════════

getgenv().UI_Themes = getgenv().UI_Themes or {
    -- Background colors
    background = Color3.fromRGB(20, 20, 30),
    backgroundSecondary = Color3.fromRGB(28, 28, 42),
    backgroundTertiary = Color3.fromRGB(38, 38, 58),
    
    -- Accent colors
    accent = Color3.fromRGB(85, 85, 255),
    accentHover = Color3.fromRGB(100, 100, 255),
    accentActive = Color3.fromRGB(115, 115, 255),
    
    -- Text colors
    textPrimary = Color3.fromRGB(255, 255, 255),
    textSecondary = Color3.fromRGB(165, 165, 175),
    textDisabled = Color3.fromRGB(95, 95, 105),
    
    -- Border colors
    border = Color3.fromRGB(50, 50, 75),
    borderHover = Color3.fromRGB(70, 70, 100),
    
    -- Tab colors
    tabActive = Color3.fromRGB(65, 65, 190),
    tabInactive = Color3.fromRGB(35, 35, 55),
    tabHover = Color3.fromRGB(48, 48, 70),
    
    -- Component colors
    toggleOn = Color3.fromRGB(85, 85, 255),
    toggleOff = Color3.fromRGB(60, 60, 85),
    sliderFill = Color3.fromRGB(85, 85, 255),
    sliderTrack = Color3.fromRGB(42, 42, 62),
    
    -- Status colors
    success = Color3.fromRGB(75, 195, 75),
    warning = Color3.fromRGB(255, 195, 75),
    error = Color3.fromRGB(255, 75, 75),
    
    -- Gradients
    gradientStart = Color3.fromRGB(85, 85, 255),
    gradientMiddle = Color3.fromRGB(125, 95, 255),
    gradientEnd = Color3.fromRGB(85, 85, 255)
}

local Theme = getgenv().UI_Themes

-- ═══════════════════════════════════════════════════════════════════
-- UI FACTORY
-- ═══════════════════════════════════════════════════════════════════

getgenv().UI_Factory = getgenv().UI_Factory or {}
local Factory = getgenv().UI_Factory

local UI_ID = 0

-- ═══════════════════════════════════════════════════════════════════
-- INSTANCE CREATION HELPERS
-- ═══════════════════════════════════════════════════════════════════

local function newInstance(className)
    return Instance.new(className)
end

local function createScreenGui(name)
    local gui = newInstance("ScreenGui")
    gui.Name = name
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum_ZIndexBehavior.Sibling
    gui.IgnoreGuiInset = true
    return gui
end

local function createFrame(parent, props)
    local frame = newInstance("Frame")
    frame.BackgroundColor3 = props.color or Theme.background
    frame.BackgroundTransparency = props.transparency or 0
    frame.Size = props.size or UDim2.new(0, 100, 0, 100)
    frame.Position = props.position or UDim2.new(0, 0, 0, 0)
    frame.BorderSizePixel = 0
    
    if props.parent then
        frame.Parent = props.parent
    end
    
    return frame
end

local function createCorner(parent, radius)
    local corner = newInstance("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 8)
    corner.Parent = parent
    return corner
end

local function createStroke(parent, color, thickness)
    local stroke = newInstance("UIStroke")
    stroke.Color = color or Theme.border
    stroke.Thickness = thickness or 1
    stroke.Parent = parent
    return stroke
end

local function createGradient(parent, colors, rotation)
    local gradient = newInstance("UIGradient")
    gradient.Color = ColorSequence.new(colors or {Theme.gradientStart, Theme.gradientEnd})
    gradient.Rotation = rotation or 0
    gradient.Parent = parent
    return gradient
end

local function createTextLabel(parent, props)
    local label = newInstance("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = props.size or UDim2.new(1, 0, 0, 30)
    label.Position = props.position or UDim2.new(0, 0, 0, 0)
    label.Font = props.font or Enum.Font.Gotham
    label.Text = props.text or ""
    label.TextColor3 = props.textColor or Theme.textPrimary
    label.TextSize = props.textSize or 14
    label.TextXAlignment = props.textX or Enum_TextXAlignment.Left
    label.TextYAlignment = props.textY or Enum_TextYAlignment.Center
    
    if props.parent then
        label.Parent = props.parent
    end
    
    return label
end

local function createTextButton(parent, props)
    local button = newInstance("TextButton")
    button.Size = props.size or UDim2.new(0, 100, 0, 30)
    button.Position = props.position or UDim2.new(0, 0, 0, 0)
    button.BackgroundColor3 = props.color or Theme.accent
    button.Font = props.font or Enum.Font.Gotham
    button.Text = props.text or ""
    button.TextColor3 = props.textColor or Theme.textPrimary
    button.TextSize = props.textSize or 14
    button.AutoButtonColor = false
    
    if props.parent then
        button.Parent = props.parent
    end
    
    return button
end

local function createScrollingFrame(parent, props)
    local scroll = newInstance("ScrollingFrame")
    scroll.Size = props.size or UDim2.new(1, 0, 1, 0)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = props.scrollBarThickness or 3
    scroll.ScrollBarImageColor3 = Theme.accent
    scroll.ScrollBarImageTransparency = 0.5
    scroll.ScrollingDirection = Enum_ScrollingDirection.Y
    scroll.ElasticBehavior = Enum_ElasticBehavior.Always
    scroll.AutomaticCanvasSize = Enum_AutomaticSize.Y
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    
    if props.parent then
        scroll.Parent = props.parent
    end
    
    return scroll
end

local function createListLayout(parent, padding)
    local layout = newInstance("UIListLayout")
    layout.SortOrder = Enum_SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, padding or 8)
    layout.Parent = parent
    return layout
end

local function createPadding(parent, top, bottom, left, right)
    local padding = newInstance("UIPadding")
    padding.PaddingTop = UDim.new(0, top or 0)
    padding.PaddingBottom = UDim.new(0, bottom or 0)
    padding.PaddingLeft = UDim.new(0, left or 0)
    padding.PaddingRight = UDim.new(0, right or 0)
    padding.Parent = parent
    return padding
end

-- ═══════════════════════════════════════════════════════════════════
-- WINDOW CREATION
-- ═══════════════════════════════════════════════════════════════════

function Factory:CreateWindow(name, size, position, config)
    config = config or {}
    UI_ID = UI_ID + 1
    
    size = size or UDim2.new(0, 550, 0, 400)
    position = position or UDim2.new(0.5, -275, 0.5, -200)
    
    local windowId = string_format("ModernUI_%d", UI_ID)
    
    -- Create ScreenGui
    local ScreenGui = createScreenGui(windowId)
    
    -- Main container
    local Main = createFrame(ScreenGui, {
        size = size,
        position = position,
        color = Theme.background
    })
    createCorner(Main, 12)
    createStroke(Main, Theme.border, 1)
    
    -- ═══════════════════════════════════════════════════════════════
    -- TITLE BAR
    -- ═══════════════════════════════════════════════════════════════
    
    local TitleBar = createFrame(Main, {
        size = UDim2.new(1, 0, 0, 48),
        color = Theme.backgroundSecondary
    })
    createCorner(TitleBar, 12)
    
    -- Bottom mask
    local TitleMask = createFrame(TitleBar, {
        size = UDim2.new(1, 0, 0, 12),
        position = UDim2.new(0, 0, 1, -12),
        color = Theme.backgroundSecondary
    })
    
    -- Accent line
    local AccentLine = createFrame(TitleBar, {
        size = UDim2.new(1, 0, 0, 3),
        position = UDim2.new(0, 0, 0, 0),
        color = Theme.accent
    })
    createGradient(AccentLine, {
        ColorSequenceKeypoint.new(0, Theme.gradientStart),
        ColorSequenceKeypoint.new(0.5, Theme.gradientMiddle),
        ColorSequenceKeypoint.new(1, Theme.gradientEnd)
    })
    
    -- Title
    local Title = createTextLabel(TitleBar, {
        size = UDim2.new(1, -90, 1, 0),
        position = UDim2.new(0, 16, 0, 0),
        text = name,
        font = Enum.Font.GothamBold,
        textSize = 16
    })
    
    -- Control buttons
    local Controls = createFrame(TitleBar, {
        size = UDim2.new(0, 85, 1, 0),
        position = UDim2.new(1, -85, 0, 0),
        transparency = 1
    })
    createListLayout(Controls, 4)
    Controls.HorizontalAlignment = Enum_HorizontalAlignment.Right
    
    -- Minimize button
    local MinimizeBtn = createTextButton(Controls, {
        size = UDim2.new(0, 28, 0, 28),
        color = Theme.background,
        text = "−",
        textSize = 20,
        font = Enum.Font.GothamBold
    })
    createCorner(MinimizeBtn, 6)
    
    -- Close button
    local CloseBtn = createTextButton(Controls, {
        size = UDim2.new(0, 28, 0, 28),
        color = Theme.error,
        text = "✕",
        textSize = 14,
        font = Enum.Font.GothamBold
    })
    createCorner(CloseBtn, 6)
    
    -- ═══════════════════════════════════════════════════════════════
    -- TAB CONTAINER
    -- ═══════════════════════════════════════════════════════════════
    
    local TabContainer = createFrame(Main, {
        size = UDim2.new(0, 145, 1, -58),
        position = UDim2.new(0, 8, 0, 52),
        transparency = 1
    })
    createListLayout(TabContainer, 5)
    
    -- ═══════════════════════════════════════════════════════════════
    -- CONTENT CONTAINER
    -- ═══════════════════════════════════════════════════════════════
    
    local ContentContainer = createFrame(Main, {
        size = UDim2.new(1, -168, 1, -60),
        position = UDim2.new(0, 160, 0, 54),
        transparency = 1
    })
    createListLayout(ContentContainer, 8)
    createPadding(ContentContainer, 6, 8, 0, 8)
    
    -- ═══════════════════════════════════════════════════════════════
    -- DRAG SYSTEM
    -- ═══════════════════════════════════════════════════════════════
    
    local dragging = false
    local dragStart = nil
    local startPos = nil
    
    -- Clone drag handlers for memory safety
    local onDragStart = clonefunction(function(input)
        if input.UserInputType == Enum_UserInputType.MouseButton1 or input.UserInputType == Enum_UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Main.Position
            
            -- Snap animation
            Animations.tween(Main, {Size = UDim2.new(size.X.Scale, size.X.Offset, size.Y.Scale, size.Y.Offset - 3)}, 0.08, MathUtils.smoothstep)
        end
    end)
    
    local onDragEnd = clonefunction(function(input)
        if input.UserInputType == Enum_UserInputType.MouseButton1 or input.UserInputType == Enum_UserInputType.Touch then
            dragging = false
            Main.Position = startPos
            Animations.tween(Main, {Size = size}, 0.1, MathUtils.smootherstep)
        end
    end)
    
    local onDragUpdate = clonefunction(function(input)
        if dragging and (input.UserInputType == Enum_UserInputType.MouseMovement or input.UserInputType == Enum_UserInputType.Touch) then
            local delta = input.Position - dragStart
            local lerpFactor = 0.35
            
            Main.Position = UDim2.new(
                0,
                Main.Position.X.Offset + (startPos.X.Offset + delta.X - Main.Position.X.Offset) * lerpFactor,
                0,
                Main.Position.Y.Offset + (startPos.Y.Offset + delta.Y - Main.Position.Y.Offset) * lerpFactor
            )
        end
    end)
    
    TitleBar.InputBegan:Connect(onDragStart)
    TitleBar.InputEnded:Connect(onDragEnd)
    RunService.InputChanged:Connect(onDragUpdate)
    
    -- ═══════════════════════════════════════════════════════════════
    -- BUTTON EFFECTS
    -- ═══════════════════════════════════════════════════════════════
    
    local hoverEffect = clonefunction(function(btn, normalColor, hoverColor)
        btn.MouseEnter:Connect(function()
            Animations.tween(btn, {BackgroundColor3 = hoverColor}, 0.12, MathUtils.smoothstep)
        end)
        btn.MouseLeave:Connect(function()
            Animations.tween(btn, {BackgroundColor3 = normalColor}, 0.12, MathUtils.smoothstep)
        end)
    end)
    
    hoverEffect(MinimizeBtn, Theme.background, Theme.backgroundTertiary)
    hoverEffect(CloseBtn, Theme.error, ColorUtils.lighten(Theme.error, 0.1))
    
    -- ═══════════════════════════════════════════════════════════════
    -- WINDOW DATA
    -- ═══════════════════════════════════════════════════════════════
    
    local WindowData = {
        ScreenGui = ScreenGui,
        Main = Main,
        TitleBar = TitleBar,
        Title = Title,
        TabContainer = TabContainer,
        ContentContainer = ContentContainer,
        Tabs = {},
        ActiveTab = nil,
        MinimizeState = false,
        Size = size,
        connections = {}
    }
    
    -- ═══════════════════════════════════════════════════════════════
    -- MINIMIZE/CLOSE
    -- ═══════════════════════════════════════════════════════════════
    
    -- Clone minimize handler
    local onMinimize = clonefunction(function()
        WindowData.MinimizeState = not WindowData.MinimizeState
        
        if WindowData.MinimizeState then
            Animations.tween(Main, {Size = UDim2.new(size.X.Scale, size.X.Offset, 0, 52)}, 0.35, MathUtils.easeOutBounce)
        else
            Animations.tween(Main, {Size = size}, 0.4, MathUtils.easeOutElastic)
        end
    end)
    
    -- Clone close handler
    local onClose = clonefunction(function()
        Animations.tween(Main, {
            BackgroundTransparency = 1,
            Size = UDim2.new(size.X.Scale, size.X.Offset * 0.92, size.Y.Scale, size.Y.Offset * 0.92)
        }, 0.25, MathUtils.easeOutBack)
        
        wait(0.25)
        ScreenGui:Destroy()
    end)
    
    MinimizeBtn.MouseButton1Click:Connect(onMinimize)
    CloseBtn.MouseButton1Click:Connect(onClose)
    
    ScreenGui.Parent = CoreGui
    
    return WindowData
end

-- ═══════════════════════════════════════════════════════════════════
-- TAB CREATION
-- ═══════════════════════════════════════════════════════════════════

function Factory:CreateTab(windowData, name, config)
    config = config or {}
    local icon = config.icon or "●"
    local description = config.description or ""
    
    -- Tab button
    local TabBtn = createTextButton(windowData.TabContainer, {
        size = UDim2.new(1, 0, 0, 42),
        color = Theme.tabInactive,
        text = string_format("%s  %s", icon, name),
        textSize = 13,
        font = Enum.Font.GothamBold
    })
    createCorner(TabBtn, 8)
    createStroke(TabBtn, Theme.border, 1)
    
    -- Content frame
    local Content = createScrollingFrame(windowData.ContentContainer, {
        scrollBarThickness = 3
    })
    createListLayout(Content, 8)
    createPadding(Content, 4, 8, 0, 10)
    Content.Visible = false
    
    local tabData = {
        Name = name,
        Button = TabBtn,
        Content = Content,
        Elements = {}
    }
    
    table_insert(windowData.Tabs, tabData)
    
    -- Clone hover handler
    local onTabHover = clonefunction(function()
        if TabBtn.BackgroundColor3 == Theme.tabInactive then
            Animations.tween(TabBtn, {BackgroundColor3 = Theme.tabHover}, 0.1, MathUtils.smoothstep)
        end
    end)
    
    local onTabLeave = clonefunction(function()
        if TabBtn.BackgroundColor3 == Theme.tabHover then
            Animations.tween(TabBtn, {BackgroundColor3 = Theme.tabInactive}, 0.1, MathUtils.smoothstep)
        end
    end)
    
    -- Clone click handler
    local onTabClick = clonefunction(function()
        -- Deactivate all tabs
        for _, tab in ipairs(windowData.Tabs) do
            if tab.Button.BackgroundColor3 ~= Theme.tabInactive then
                Animations.tween(tab.Button, {
                    BackgroundColor3 = Theme.tabInactive,
                    TextColor3 = Theme.textSecondary
                }, 0.12, MathUtils.smoothstep)
            end
            tab.Content.Visible = false
        end
        
        -- Activate this tab
        Animations.tween(TabBtn, {
            BackgroundColor3 = Theme.tabActive,
            TextColor3 = Theme.textPrimary
        }, 0.25, MathUtils.easeOutElastic)
        
        -- Click feedback
        Animations.tween(TabBtn, {Size = UDim2.new(1, 0, 0, 40)}, 0.06, MathUtils.smootherstep)
        wait(0.06)
        Animations.tween(TabBtn, {Size = UDim2.new(1, 0, 0, 42)}, 0.1, MathUtils.easeOutBack)
        
        Content.Visible = true
        windowData.ActiveTab = name
    end)
    
    TabBtn.MouseEnter:Connect(onTabHover)
    TabBtn.MouseLeave:Connect(onTabLeave)
    TabBtn.MouseButton1Click:Connect(onTabClick)
    
    -- Select first tab
    if #windowData.Tabs == 1 then
        Animations.tween(TabBtn, {
            BackgroundColor3 = Theme.tabActive,
            TextColor3 = Theme.textPrimary
        }, 0.2, MathUtils.easeOutElastic)
        Content.Visible = true
        windowData.ActiveTab = name
    end
    
    return Content
end

-- ═══════════════════════════════════════════════════════════════════
-- LABEL CREATION
-- ═══════════════════════════════════════════════════════════════════

function Factory:CreateLabel(parent, text, config)
    config = config or {}
    
    return createTextLabel(parent, {
        size = UDim2.new(1, 0, 0, 24),
        text = text,
        font = config.font or Enum.Font.GothamSemibold,
        textSize = config.textSize or 14,
        textColor = config.textColor or Theme.textPrimary
    })
end

-- ═══════════════════════════════════════════════════════════════════
-- BUTTON CREATION
-- ═══════════════════════════════════════════════════════════════════

function Factory:CreateButton(parent, name, config, callback)
    config = config or {}
    callback = callback or function() end
    
    local baseColor = config.color or Theme.accent
    local hoverColor = ColorUtils.lighten(baseColor, 0.08)
    
    local Button = createTextButton(parent, {
        size = UDim2.new(1, 0, 0, 42),
        color = baseColor,
        text = name,
        textSize = 13,
        font = Enum.Font.GothamBold
    })
    createCorner(Button, 8)
    createStroke(Button, Theme.border, 1)
    
    -- Clone handlers
    local onButtonEnter = clonefunction(function()
        Animations.tween(Button, {BackgroundColor3 = hoverColor}, 0.15, MathUtils.smoothstep)
        Animations.tween(Button, {Size = UDim2.new(1, 0, 0, 44)}, 0.1, MathUtils.smootherstep)
    end)
    
    local onButtonLeave = clonefunction(function()
        Animations.tween(Button, {BackgroundColor3 = baseColor}, 0.15, MathUtils.smoothstep)
        Animations.tween(Button, {Size = UDim2.new(1, 0, 0, 42)}, 0.1, MathUtils.smootherstep)
    end)
    
    local onButtonClick = clonefunction(function()
        -- Press effect
        Animations.tween(Button, {Size = UDim2.new(1, 0, 0, 38)}, 0.05, MathUtils.smoothstep)
        Animations.tween(Button, {BackgroundColor3 = ColorUtils.lighten(baseColor, 0.15)}, 0.05, MathUtils.smoothstep)
        
        wait(0.05)
        
        -- Release effect
        Animations.tween(Button, {Size = UDim2.new(1, 0, 0, 42)}, 0.15, MathUtils.easeOutElastic)
        Animations.tween(Button, {BackgroundColor3 = baseColor}, 0.15, MathUtils.smoothstep)
        
        callback()
    end)
    
    Button.MouseEnter:Connect(onButtonEnter)
    Button.MouseLeave:Connect(onButtonLeave)
    Button.MouseButton1Click:Connect(onButtonClick)
    
    return Button
end

-- ═══════════════════════════════════════════════════════════════════
-- TOGGLE CREATION
-- ═══════════════════════════════════════════════════════════════════

function Factory:CreateToggle(parent, name, config, callback)
    config = config or {}
    callback = callback or function() end
    local default = config.default or false
    
    local ToggleFrame = createFrame(parent, {
        size = UDim2.new(1, 0, 0, 36),
        transparency = 1
    })
    
    local ToggleLabel = createTextLabel(ToggleFrame, {
        size = UDim2.new(1, -58, 1, 0),
        text = name,
        textSize = 13,
        textColor = Theme.textPrimary
    })
    
    local ToggleBtn = createTextButton(ToggleFrame, {
        size = UDim2.new(0, 52, 0, 26),
        position = UDim2.new(1, -56, 0.5, -13),
        color = default and Theme.toggleOn or Theme.toggleOff,
        text = ""
    })
    createCorner(ToggleBtn, 13)
    createStroke(ToggleBtn, Theme.border, 1)
    
    local ToggleCircle = createFrame(ToggleBtn, {
        size = UDim2.new(0, 20, 0, 20),
        position = default and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10),
        color = Theme.textPrimary
    })
    createCorner(ToggleCircle, 10)
    
    local enabled = default
    
    local setToggle = clonefunction(function(state, animate)
        animate = animate ~= false
        enabled = state
        
        local targetColor = enabled and Theme.toggleOn or Theme.toggleOff
        local targetPos = enabled and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
        
        if animate then
            Animations.tween(ToggleBtn, {BackgroundColor3 = targetColor}, 0.2, MathUtils.smoothstep)
            Animations.springTween(ToggleCircle, {Position = targetPos}, 280, 18)
        else
            ToggleBtn.BackgroundColor3 = targetColor
            ToggleCircle.Position = targetPos
        end
        
        callback(enabled)
    end)
    
    local onToggleClick = clonefunction(function()
        setToggle(not enabled, true)
    end)
    
    local onToggleHover = clonefunction(function()
        Animations.tween(ToggleBtn, {Size = UDim2.new(0, 54, 0, 28)}, 0.1, MathUtils.smoothstep)
    end)
    
    local onToggleLeave = clonefunction(function()
        Animations.tween(ToggleBtn, {Size = UDim2.new(0, 52, 0, 26)}, 0.1, MathUtils.smoothstep)
    end)
    
    ToggleBtn.MouseButton1Click:Connect(onToggleClick)
    ToggleBtn.MouseEnter:Connect(onToggleHover)
    ToggleBtn.MouseLeave:Connect(onToggleLeave)
    
    return ToggleFrame, function(state)
        setToggle(state, true)
    end
end

-- ═══════════════════════════════════════════════════════════════════
-- SLIDER CREATION
-- ═══════════════════════════════════════════════════════════════════

function Factory:CreateSlider(parent, name, config, callback)
    config = config or {}
    callback = callback or function() end
    
    local min = config.min or 0
    local max = config.max or 100
    local defaultValue = config.default or (min + max) / 2
    local step = config.step or 1
    local suffix = config.suffix or ""
    
    local SliderFrame = createFrame(parent, {
        size = UDim2.new(1, 0, 0, 58),
        transparency = 1
    })
    
    local SliderLabel = createTextLabel(SliderFrame, {
        size = UDim2.new(1, -55, 0, 20),
        text = string_format("%s: %d%s", name, defaultValue, suffix),
        textSize = 13,
        textColor = Theme.textPrimary
    })
    
    local SliderTrack = createFrame(SliderFrame, {
        size = UDim2.new(1, 0, 0, 12),
        position = UDim2.new(0, 0, 0, 34),
        color = Theme.sliderTrack
    })
    createCorner(SliderTrack, 6)
    
    local SliderFill = createFrame(SliderTrack, {
        size = UDim2.new((defaultValue - min) / (max - min), 0, 1, 0),
        color = Theme.sliderFill
    })
    createCorner(SliderFill, 6)
    
    local SliderThumb = createFrame(SliderTrack, {
        size = UDim2.new(0, 22, 0, 22),
        position = UDim2.new((defaultValue - min) / (max - min), -11, 0.5, -11),
        color = Theme.textPrimary
    })
    createCorner(SliderThumb, 11)
    createStroke(SliderThumb, Theme.border, 2)
    
    local dragging = false
    
    local updateSlider = clonefunction(function(input)
        local relativePos = SliderTrack.AbsolutePosition.X
        local width = SliderTrack.AbsoluteSize.X
        local pos = MathUtils.clamp((input.Position.X - relativePos) / width, 0, 1)
        local value = MathUtils.floor((min + (max - min) * pos) / step) * step
        value = MathUtils.clamp(value, min, max)
        
        local fillAmount = (value - min) / (max - min)
        
        Animations.tween(SliderFill, {Size = UDim2.new(fillAmount, 0, 1, 0)}, 0.08, MathUtils.smoothstep)
        Animations.springTween(SliderThumb, {Position = UDim2.new(fillAmount, -11, 0.5, -11)}, 320, 20)
        
        SliderLabel.Text = string_format("%s: %d%s", name, value, suffix)
        callback(value)
    end)
    
    local startDrag = clonefunction(function()
        dragging = true
        Animations.tween(SliderThumb, {Size = UDim2.new(0, 26, 0, 26)}, 0.1, MathUtils.smootherstep)
        Animations.tween(SliderThumb, {Position = UDim2.new(SliderThumb.Position.X.Scale, -13, 0.5, -13)}, 0.1, MathUtils.spring)
    end)
    
    local endDrag = clonefunction(function()
        dragging = false
        Animations.tween(SliderThumb, {Size = UDim2.new(0, 22, 0, 22)}, 0.15, MathUtils.easeOutElastic)
    end)
    
    local onSliderInputEnd = clonefunction(function(input)
        if dragging and (input.UserInputType == Enum_UserInputType.MouseButton1 or input.UserInputType == Enum_UserInputType.Touch) then
            endDrag()
        end
    end)
    
    local onSliderInputChanged = clonefunction(function(input)
        if dragging and (input.UserInputType == Enum_UserInputType.MouseMovement or input.UserInputType == Enum_UserInputType.Touch) then
            updateSlider(input)
        end
    end)
    
    local onSliderInputBegan = clonefunction(function(input)
        if input.UserInputType == Enum_UserInputType.MouseButton1 or input.UserInputType == Enum_UserInputType.Touch then
            startDrag()
            updateSlider(input)
        end
    end)
    
    SliderThumb.MouseButton1Down:Connect(startDrag)
    UserInputService.InputEnded:Connect(onSliderInputEnd)
    UserInputService.InputChanged:Connect(onSliderInputChanged)
    SliderTrack.InputBegan:Connect(onSliderInputBegan)
    
    return SliderFrame, function(value)
        value = MathUtils.clamp(value, min, max)
        local fillAmount = (value - min) / (max - min)
        SliderFill.Size = UDim2.new(fillAmount, 0, 1, 0)
        SliderThumb.Position = UDim2.new(fillAmount, -11, 0.5, -11)
        SliderLabel.Text = string_format("%s: %d%s", name, value, suffix)
    end
end

-- ═══════════════════════════════════════════════════════════════════
-- DROPDOWN CREATION
-- ═══════════════════════════════════════════════════════════════════

function Factory:CreateDropdown(parent, name, config, callback)
    config = config or {}
    callback = callback or function() end
    local options = config.options or {"Option 1", "Option 2", "Option 3"}
    
    local DropdownFrame = createFrame(parent, {
        size = UDim2.new(1, 0, 0, 42),
        transparency = 1
    })
    
    local DropdownBtn = createTextButton(DropdownFrame, {
        size = UDim2.new(1, 0, 0, 36),
        color = Theme.backgroundSecondary,
        text = name .. "  ▼",
        textSize = 13,
        font = Enum.Font.Gotham
    })
    createCorner(DropdownBtn, 8)
    createStroke(DropdownBtn, Theme.border, 1)
    
    local DropdownList = createFrame(DropdownFrame, {
        size = UDim2.new(1, 0, 0, 0),
        position = UDim2.new(0, 0, 0, 38),
        color = Theme.backgroundSecondary
    })
    createCorner(DropdownList, 8)
    createStroke(DropdownList, Theme.border, 1)
    createListLayout(DropdownList, 2)
    createPadding(DropdownList, 5, 5, 0, 0)
    DropdownList.Visible = false
    DropdownList.ZIndex = 10
    
    local optionConnections = {}
    
    for _, option in ipairs(options) do
        local OptionBtn = createTextButton(DropdownList, {
            size = UDim2.new(1, -10, 0, 34),
            position = UDim2.new(0, 5, 0, 0),
            color = Theme.backgroundSecondary,
            text = option,
            textSize = 12,
            font = Enum.Font.Gotham,
            textColor = Theme.textSecondary
        })
        createCorner(OptionBtn, 6)
        OptionBtn.ZIndex = 10
        OptionBtn.AutoButtonColor = false
        
        local onOptionEnter = clonefunction(function()
            Animations.tween(OptionBtn, {BackgroundColor3 = Theme.backgroundTertiary}, 0.08, MathUtils.smoothstep)
            Animations.tween(OptionBtn, {TextColor3 = Theme.textPrimary}, 0.08, MathUtils.smoothstep)
        end)
        
        local onOptionLeave = clonefunction(function()
            Animations.tween(OptionBtn, {BackgroundColor3 = Theme.backgroundSecondary}, 0.08, MathUtils.smoothstep)
            Animations.tween(OptionBtn, {TextColor3 = Theme.textSecondary}, 0.08, MathUtils.smoothstep)
        end)
        
        local onOptionClick = clonefunction(function()
            DropdownBtn.Text = name .. ": " .. option .. "  ▼"
            Animations.tween(DropdownList, {Size = UDim2.new(1, 0, 0, 0)}, 0.2, MathUtils.smoothstep)
            wait(0.05)
            DropdownList.Visible = false
            callback(option)
        end)
        
        OptionBtn.MouseEnter:Connect(onOptionEnter)
        OptionBtn.MouseLeave:Connect(onOptionLeave)
        OptionBtn.MouseButton1Click:Connect(onOptionClick)
    end
    
    local isOpen = false
    
    local toggleDropdown = clonefunction(function()
        isOpen = not isOpen
        
        if isOpen then
            Animations.tween(DropdownBtn, {BackgroundColor3 = Theme.backgroundTertiary}, 0.1, MathUtils.smoothstep)
            DropdownList.Visible = true
            Animations.tween(DropdownList, {Size = UDim2.new(1, 0, 0, #options * 36 + 10)}, 0.25, MathUtils.easeOutBack)
        else
            Animations.tween(DropdownBtn, {BackgroundColor3 = Theme.backgroundSecondary}, 0.1, MathUtils.smoothstep)
            Animations.tween(DropdownList, {Size = UDim2.new(1, 0, 0, 0)}, 0.15, MathUtils.smoothstep)
            wait(0.05)
            DropdownList.Visible = false
        end
    end)
    
    local closeOnClickOutside = clonefunction(function(input, processed)
        if processed then return end
        if isOpen then
            local mousePos = UserInputService:GetMouseLocation()
            local absPos = DropdownFrame.AbsolutePosition
            local absSize = DropdownFrame.AbsoluteSize
            
            if mousePos.X < absPos.X or mousePos.X > absPos.X + absSize.X or
               mousePos.Y < absPos.Y or mousePos.Y > absPos.Y + absSize.Y + (isOpen and DropdownList.AbsoluteSize.Y or 0) then
                isOpen = false
                Animations.tween(DropdownBtn, {BackgroundColor3 = Theme.backgroundSecondary}, 0.1, MathUtils.smoothstep)
                Animations.tween(DropdownList, {Size = UDim2.new(1, 0, 0, 0)}, 0.15, MathUtils.smoothstep)
                wait(0.05)
                DropdownList.Visible = false
            end
        end
    end)
    
    DropdownBtn.MouseButton1Click:Connect(toggleDropdown)
    UserInputService.InputBegan:Connect(closeOnClickOutside)
    
    return DropdownFrame, function(option)
        if option then
            DropdownBtn.Text = name .. ": " .. option .. "  ▼"
        end
    end
end

-- ═══════════════════════════════════════════════════════════════════
-- INPUT CREATION
-- ═══════════════════════════════════════════════════════════════════

function Factory:CreateInput(parent, name, config, callback)
    config = config or {}
    callback = callback or function() end
    
    local InputFrame = createFrame(parent, {
        size = UDim2.new(1, 0, 0, 50),
        transparency = 1
    })
    
    local InputLabel = createTextLabel(InputFrame, {
        size = UDim2.new(1, 0, 0, 20),
        text = name,
        textSize = 13,
        textColor = Theme.textPrimary
    })
    
    local InputBox = newInstance("TextBox")
    InputBox.Size = UDim2.new(1, 0, 0, 36)
    InputBox.Position = UDim2.new(0, 0, 0, 26)
    InputBox.BackgroundColor3 = Theme.backgroundSecondary
    InputBox.Text = ""
    InputBox.PlaceholderText = config.placeholder or "Enter text..."
    InputBox.PlaceholderColor3 = Theme.textDisabled
    InputBox.TextColor3 = Theme.textPrimary
    InputBox.TextSize = 13
    InputBox.Font = Enum.Font.Gotham
    InputBox.TextXAlignment = Enum_TextXAlignment.Left
    InputBox.ClearTextOnFocus = false
    InputBox.Parent = InputFrame
    createCorner(InputBox, 8)
    createStroke(InputBox, Theme.border, 1)
    
    local onInputFocus = clonefunction(function()
        Animations.tween(InputBox, {BackgroundColor3 = ColorUtils.lighten(Theme.backgroundSecondary, 0.02)}, 0.12, MathUtils.smoothstep)
        Animations.tween(InputBox, {Size = UDim2.new(1, 0, 0, 38)}, 0.1, MathUtils.smoothstep)
    end)
    
    local onInputFocusLost = clonefunction(function(enterPressed)
        Animations.tween(InputBox, {BackgroundColor3 = Theme.backgroundSecondary}, 0.12, MathUtils.smoothstep)
        Animations.tween(InputBox, {Size = UDim2.new(1, 0, 0, 36)}, 0.1, MathUtils.smoothstep)
        
        if enterPressed then
            callback(InputBox.Text)
        end
    end)
    
    InputBox.Focused:Connect(onInputFocus)
    InputBox.FocusLost:Connect(onInputFocusLost)
    
    return InputFrame, InputBox
end

-- ═══════════════════════════════════════════════════════════════════
-- KEYBIND CREATION
-- ═══════════════════════════════════════════════════════════════════

function Factory:CreateKeybind(parent, name, config, callback)
    config = config or {}
    callback = callback or function() end
    local defaultKey = config.key or Enum_KeyCode.Unknown
    
    local KeybindFrame = createFrame(parent, {
        size = UDim2.new(1, 0, 0, 36),
        transparency = 1
    })
    
    local KeybindLabel = createTextLabel(KeybindFrame, {
        size = UDim2.new(1, -58, 1, 0),
        text = name,
        textSize = 13,
        textColor = Theme.textPrimary
    })
    
    local KeybindBtn = createTextButton(KeybindFrame, {
        size = UDim2.new(0, 58, 0, 28),
        position = UDim2.new(1, -62, 0.5, -14),
        color = Theme.backgroundSecondary,
        text = defaultKey.Name or "None",
        textSize = 12,
        font = Enum.Font.GothamBold
    })
    createCorner(KeybindBtn, 6)
    createStroke(KeybindBtn, Theme.border, 1)
    
    local listening = false
    local connection = nil
    
    local onKeybindClick = clonefunction(function()
        if listening then return end
        
        listening = true
        KeybindBtn.Text = "..."
        Animations.tween(KeybindBtn, {BackgroundColor3 = Theme.accent}, 0.1, MathUtils.smoothstep)
        
        connection = UserInputService.InputBegan:Connect(function(input, processed)
            if processed then return end
            
            local key = input.KeyCode
            if key ~= Enum_KeyCode.Unknown then
                listening = false
                KeybindBtn.Text = key.Name
                Animations.tween(KeybindBtn, {BackgroundColor3 = Theme.backgroundSecondary}, 0.1, MathUtils.smoothstep)
                callback(key)
                
                if connection then
                    connection:Disconnect()
                    connection = nil
                end
            end
        end)
    end)
    
    KeybindBtn.MouseButton1Click:Connect(onKeybindClick)
    
    return KeybindFrame, function(newKey)
        if connection then
            connection:Disconnect()
            connection = nil
        end
        listening = false
        KeybindBtn.Text = newKey.Name or "None"
        Animations.tween(KeybindBtn, {BackgroundColor3 = Theme.backgroundSecondary}, 0.1, MathUtils.smoothstep)
        callback(newKey)
    end
end

-- ═══════════════════════════════════════════════════════════════════
-- SEPARATOR CREATION
-- ═══════════════════════════════════════════════════════════════════

function Factory:CreateSeparator(parent, config)
    config = config or {}
    
    local Sep = createFrame(parent, {
        size = UDim2.new(1, 0, 0, 1),
        color = config.color or Theme.border,
        transparency = 0.4
    })
    
    return Sep
end

-- ═══════════════════════════════════════════════════════════════════
-- COLOR PICKER CREATION
-- ═══════════════════════════════════════════════════════════════════

function Factory:CreateColorPicker(parent, name, config, callback)
    config = config or {}
    callback = callback or function() end
    local defaultColor = config.default or Color3.fromRGB(255, 85, 255)
    
    local PickerFrame = createFrame(parent, {
        size = UDim2.new(1, 0, 0, 80),
        transparency = 1
    })
    
    local PickerLabel = createTextLabel(PickerFrame, {
        size = UDim2.new(1, -80, 0, 20),
        text = name,
        textSize = 13,
        textColor = Theme.textPrimary
    })
    
    local ColorPreview = createFrame(PickerFrame, {
        size = UDim2.new(0, 50, 0, 50),
        position = UDim2.new(1, -54, 0, 20),
        color = defaultColor
    })
    createCorner(ColorPreview, 8)
    createStroke(ColorPreview, Theme.border, 1)
    
    -- Color picker UI would go here (simplified for now)
    callback(defaultColor)
    
    return PickerFrame, function(color)
        ColorPreview.BackgroundColor3 = color
        callback(color)
    end
end

-- ═══════════════════════════════════════════════════════════════════
-- TOOLTIP CREATION
-- ═══════════════════════════════════════════════════════════════════

function Factory:CreateTooltip(parent, text, config)
    config = config or {}
    
    local Tooltip = createFrame(parent, {
        size = UDim2.new(0, 150, 0, 30),
        position = UDim2.new(0, 0, 0, -35),
        color = Theme.backgroundTertiary
    })
    createCorner(Tooltip, 6)
    createStroke(Tooltip, Theme.border, 1)
    Tooltip.Visible = false
    Tooltip.ZIndex = 100
    
    local TooltipLabel = createTextLabel(Tooltip, {
        size = UDim2.new(1, -10, 1, 0),
        text = text,
        textSize = 12,
        textColor = Theme.textPrimary,
        textX = Enum_TextXAlignment.Center
    })
    
    return Tooltip
end

-- ═══════════════════════════════════════════════════════════════════
-- CUSTOM FONT LOADING
-- ═══════════════════════════════════════════════════════════════════

local FontConfig = {
    Url = "https://github.com/i77lhm/storage/raw/refs/heads/main/fonts/Tahoma-Modern.ttf",
    Name = "TahomaModern",
    Loaded = false
}

function Factory:LoadCustomFont(url)
    url = url or FontConfig.Url
    
    local success = pcall(function()
        local fontData = game:HttpGet(url, true)
        
        if success and fontData and getgenv().writefile then
            getgenv().writefile(FontConfig.Name .. ".ttf", fontData)
            
            pcall(function()
                -- Try to create font object
                if Font then
                    FontConfig.Loaded = true
                end
            end)
        end
    end)
    
    return FontConfig.Loaded
end

function Factory:GetFont()
    if FontConfig.Loaded then
        return Font
    end
    return Enum.Font.Gotham
end
