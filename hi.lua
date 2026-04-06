local InputService = game:GetService('UserInputService');
local TextService = game:GetService('TextService');
local CoreGui = game:GetService('CoreGui');
local Teams = game:GetService('Teams');
local Players = game:GetService('Players');
local RunService = game:GetService('RunService')
local TweenService = game:GetService('TweenService');
local RenderStepped = RunService.RenderStepped;
local LocalPlayer = Players.LocalPlayer;
local Mouse = LocalPlayer:GetMouse();

local ProtectGui = protectgui or (syn and syn.protect_gui) or (function() end);

local ScreenGui = Instance.new('ScreenGui');
ProtectGui(ScreenGui);
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global;
ScreenGui.Parent = CoreGui;

local Toggles = {};
local Options = {};

getgenv().Toggles = Toggles;
getgenv().Options = Options;

local Library = {
    Registry = {};
    RegistryMap = {};
    HudRegistry = {};
    
    -- Primordial цветовая схема
    FontColor = Color3.fromRGB(255, 255, 255);
    MainColor = Color3.fromRGB(28, 28, 28);
    BackgroundColor = Color3.fromRGB(20, 20, 20);
    AccentColor = Color3.fromRGB(255, 105, 135); -- Бледно-розовый
    OutlineColor = Color3.fromRGB(50, 50, 50);
    RiskColor = Color3.fromRGB(255, 50, 50);
    Black = Color3.new(0, 0, 0);
    Font = Enum.Font.Gotham;
    
    OpenedFrames = {};
    DependencyBoxes = {};
    Signals = {};
    ScreenGui = ScreenGui;
};

-- Rainbow эффект
local RainbowStep = 0
local Hue = 0

table.insert(Library.Signals, RenderStepped:Connect(function(Delta)
    RainbowStep = RainbowStep + Delta
    if RainbowStep >= (1 / 60) then
        RainbowStep = 0
        Hue = Hue + (1 / 400);
        if Hue > 1 then
            Hue = 0;
        end;
        Library.CurrentRainbowHue = Hue;
        Library.CurrentRainbowColor = Color3.fromHSV(Hue, 0.8, 1);
    end
end))

-- Утилиты
local function GetPlayersString()
    local PlayerList = Players:GetPlayers();
    for i = 1, #PlayerList do
        PlayerList[i] = PlayerList[i].Name;
    end;
    table.sort(PlayerList, function(str1, str2) return str1 < str2 end);
    return PlayerList;
end;

local function GetTeamsString()
    local TeamList = Teams:GetTeams();
    for i = 1, #TeamList do
        TeamList[i] = TeamList[i].Name;
    end;
    table.sort(TeamList, function(str1, str2) return str1 < str2 end);
    return TeamList;
end;

function Library:SafeCallback(f, ...)
    if (not f) then
        return;
    end;
    
    local success, event = pcall(f, ...);
    if not success then
        warn("Callback error:", event);
    end;
end;

function Library:Create(Class, Properties)
    local _Instance = Class;
    if type(Class) == 'string' then
        _Instance = Instance.new(Class);
    end;
    
    for Property, Value in next, Properties do
        _Instance[Property] = Value;
    end;
    
    return _Instance;
end;

function Library:ApplyTextStroke(Inst)
    Inst.TextStrokeTransparency = 1;
    
    Library:Create('UIStroke', {
        Color = Color3.new(0, 0, 0);
        Thickness = 1;
        LineJoinMode = Enum.LineJoinMode.Miter;
        Parent = Inst;
    });
end;

function Library:CreateLabel(Properties, IsHud)
    local _Instance = Library:Create('TextLabel', {
        BackgroundTransparency = 1;
        Font = Library.Font;
        TextColor3 = Library.FontColor;
        TextSize = 14;
        TextStrokeTransparency = 0;
    });
    
    Library:ApplyTextStroke(_Instance);
    
    Library:AddToRegistry(_Instance, {
        TextColor3 = 'FontColor';
    }, IsHud);
    
    return Library:Create(_Instance, Properties);
end;

function Library:GetTextBounds(Text, Font, Size, Resolution)
    local Bounds = TextService:GetTextSize(Text, Size, Font, Resolution or Vector2.new(1920, 1080))
    return Bounds.X, Bounds.Y
end;

function Library:GetDarkerColor(Color)
    local H, S, V = Color3.toHSV(Color);
    return Color3.fromHSV(H, S, V / 1.5);
end;

Library.AccentColorDark = Library:GetDarkerColor(Library.AccentColor);

function Library:AddToRegistry(Instance, Properties, IsHud)
    local Idx = #Library.Registry + 1;
    local Data = {
        Instance = Instance;
        Properties = Properties;
        Idx = Idx;
    };
    
    table.insert(Library.Registry, Data);
    Library.RegistryMap[Instance] = Data;
    
    if IsHud then
        table.insert(Library.HudRegistry, Data);
    end;
end;

function Library:RemoveFromRegistry(Instance)
    local Data = Library.RegistryMap[Instance];
    
    if Data then
        for Idx = #Library.Registry, 1, -1 do
            if Library.Registry[Idx] == Data then
                table.remove(Library.Registry, Idx);
            end;
        end;
        
        for Idx = #Library.HudRegistry, 1, -1 do
            if Library.HudRegistry[Idx] == Data then
                table.remove(Library.HudRegistry, Idx);
            end;
        end;
        
        Library.RegistryMap[Instance] = nil;
    end;
end;

function Library:UpdateColorsUsingRegistry()
    for Idx, Object in next, Library.Registry do
        for Property, ColorIdx in next, Object.Properties do
            if type(ColorIdx) == 'string' then
                Object.Instance[Property] = Library[ColorIdx];
            elseif type(ColorIdx) == 'function' then
                Object.Instance[Property] = ColorIdx()
            end
        end;
    end;
end;

function Library:OnHighlight(HighlightInstance, Instance, Properties, PropertiesDefault)
    HighlightInstance.MouseEnter:Connect(function()
        local Reg = Library.RegistryMap[Instance];
        
        for Property, ColorIdx in next, Properties do
            Instance[Property] = Library[ColorIdx] or ColorIdx;
            
            if Reg and Reg.Properties[Property] then
                Reg.Properties[Property] = ColorIdx;
            end;
        end;
    end)
    
    HighlightInstance.MouseLeave:Connect(function()
        local Reg = Library.RegistryMap[Instance];
        
        for Property, ColorIdx in next, PropertiesDefault do
            Instance[Property] = Library[ColorIdx] or ColorIdx;
            
            if Reg and Reg.Properties[Property] then
                Reg.Properties[Property] = ColorIdx;
            end;
        end;
    end)
end;

function Library:MakeDraggable(Instance, Cutoff)
    Instance.Active = true;
    
    Instance.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
            local ObjPos = Vector2.new(
                Mouse.X - Instance.AbsolutePosition.X,
                Mouse.Y - Instance.AbsolutePosition.Y
            );
            
            if ObjPos.Y > (Cutoff or 40) then
                return;
            end;
            
            while InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                Instance.Position = UDim2.new(
                    0,
                    Mouse.X - ObjPos.X + (Instance.Size.X.Offset * Instance.AnchorPoint.X),
                    0,
                    Mouse.Y - ObjPos.Y + (Instance.Size.Y.Offset * Instance.AnchorPoint.Y)
                );
                
                RenderStepped:Wait();
            end;
        end;
    end)
end;

function Library:GiveSignal(Signal)
    table.insert(Library.Signals, Signal)
end

function Library:Unload()
    for Idx = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Idx)
        Connection:Disconnect()
    end
    
    if Library.OnUnload then
        Library.OnUnload()
    end
    
    ScreenGui:Destroy()
end

function Library:OnUnload(Callback)
    Library.OnUnload = Callback
end

Library:GiveSignal(ScreenGui.DescendantRemoving:Connect(function(Instance)
    if Library.RegistryMap[Instance] then
        Library:RemoveFromRegistry(Instance);
    end;
end))

-- Базовые аддоны для элементов
local BaseAddons = {};
do
    local Funcs = {};
    
    function Funcs:AddColorPicker(Idx, Info)
        local ToggleLabel = self.TextLabel;
        
        assert(Info.Default, 'AddColorPicker: Missing default value.');
        
        local ColorPicker = {
            Value = Info.Default;
            Transparency = Info.Transparency or 0;
            Type = 'ColorPicker';
            Title = type(Info.Title) == 'string' and Info.Title or 'Color picker',
            Callback = Info.Callback or function(Color) end;
        };
        
        function ColorPicker:SetHSVFromRGB(Color)
            local H, S, V = Color3.toHSV(Color);
            ColorPicker.Hue = H;
            ColorPicker.Sat = S;
            ColorPicker.Vib = V;
        end;
        
        ColorPicker:SetHSVFromRGB(ColorPicker.Value);
        
        local DisplayFrame = Library:Create('Frame', {
            BackgroundColor3 = ColorPicker.Value;
            BorderColor3 = Library:GetDarkerColor(ColorPicker.Value);
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(0, 28, 0, 14);
            ZIndex = 6;
            Parent = ToggleLabel;
        });
        
        function ColorPicker:Display()
            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib);
            
            DisplayFrame.BackgroundColor3 = ColorPicker.Value;
            DisplayFrame.BorderColor3 = Library:GetDarkerColor(ColorPicker.Value);
            
            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value);
        end;
        
        ColorPicker:Display();
        
        Options[Idx] = ColorPicker;
        
        return self;
    end;
    
    BaseAddons.__index = Funcs;
    BaseAddons.__namecall = function(Table, Key, ...)
        return Funcs[Key](...);
    end;
end;

-- Базовая группа элементов
local BaseGroupbox = {};
do
    local Funcs = {};
    
    function Funcs:AddBlank(Size)
        local Groupbox = self;
        local Container = Groupbox.Container;
        
        Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, Size);
            ZIndex = 1;
            Parent = Container;
        });
    end;
    
    function Funcs:AddLabel(Text, DoesWrap)
        local Label = {};
        
        local Groupbox = self;
        local Container = Groupbox.Container;
        
        local TextLabel = Library:CreateLabel({
            Size = UDim2.new(1, -4, 0, 15);
            TextSize = 13;
            Text = Text;
            TextWrapped = DoesWrap or false,
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 5;
            Parent = Container;
        });
        
        if DoesWrap then
            local Y = select(2, Library:GetTextBounds(Text, Library.Font, 13, Vector2.new(TextLabel.AbsoluteSize.X, math.huge)))
            TextLabel.Size = UDim2.new(1, -4, 0, Y)
        else
            Library:Create('UIListLayout', {
                Padding = UDim.new(0, 4);
                FillDirection = Enum.FillDirection.Horizontal;
                HorizontalAlignment = Enum.HorizontalAlignment.Right;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = TextLabel;
            });
        end
        
        Label.TextLabel = TextLabel;
        Label.Container = Container;
        
        function Label:SetText(Text)
            TextLabel.Text = Text
            
            if DoesWrap then
                local Y = select(2, Library:GetTextBounds(Text, Library.Font, 13, Vector2.new(TextLabel.AbsoluteSize.X, math.huge)))
                TextLabel.Size = UDim2.new(1, -4, 0, Y)
            end
            
            Groupbox:Resize();
        end
        
        if (not DoesWrap) then
            setmetatable(Label, BaseAddons);
        end
        
        Groupbox:AddBlank(3);
        Groupbox:Resize();
        
        return Label;
    end;
    
    function Funcs:AddToggle(Idx, Info)
        assert(Info.Text, 'AddToggle: Missing Text')
        
        local Toggle = {
            Value = Info.Default or false;
            Type = 'Toggle';
            Callback = Info.Callback or function(Value) end;
            Addons = {},
            Risky = Info.Risky,
        };
        
        local Groupbox = self;
        local Container = Groupbox.Container;
        
        local ToggleOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.new(0, 13, 0, 13);
            ZIndex = 5;
            Parent = Container;
        });
        
        Library:AddToRegistry(ToggleOuter, {
            BorderColor3 = 'Black';
        });
        
        local ToggleInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = ToggleOuter;
        });
        
        Library:AddToRegistry(ToggleInner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        });
        
        local ToggleLabel = Library:CreateLabel({
            Size = UDim2.new(0, 216, 1, 0);
            Position = UDim2.new(1, 6, 0, 0);
            TextSize = 13;
            Text = Info.Text;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 6;
            Parent = ToggleInner;
        });
        
        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 4);
            FillDirection = Enum.FillDirection.Horizontal;
            HorizontalAlignment = Enum.HorizontalAlignment.Right;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = ToggleLabel;
        });
        
        local ToggleRegion = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(0, 170, 1, 0);
            ZIndex = 8;
            Parent = ToggleOuter;
        });
        
        Library:OnHighlight(ToggleRegion, ToggleOuter,
            { BorderColor3 = 'AccentColor' },
            { BorderColor3 = 'Black' }
        );
        
        function Toggle:Display()
            ToggleInner.BackgroundColor3 = Toggle.Value and Library.AccentColor or Library.MainColor;
            ToggleInner.BorderColor3 = Toggle.Value and Library.AccentColorDark or Library.OutlineColor;
            
            Library.RegistryMap[ToggleInner].Properties.BackgroundColor3 = Toggle.Value and 'AccentColor' or 'MainColor';
            Library.RegistryMap[ToggleInner].Properties.BorderColor3 = Toggle.Value and 'AccentColorDark' or 'OutlineColor';
        end;
        
        function Toggle:OnChanged(Func)
            Toggle.Changed = Func;
            Func(Toggle.Value);
        end;
        
        function Toggle:SetValue(Bool)
            Bool = (not not Bool);
            
            Toggle.Value = Bool;
            Toggle:Display();
            
            Library:SafeCallback(Toggle.Callback, Toggle.Value);
            Library:SafeCallback(Toggle.Changed, Toggle.Value);
        end;
        
        ToggleRegion.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                Toggle:SetValue(not Toggle.Value)
            end;
        end);
        
        if Toggle.Risky then
            Library:RemoveFromRegistry(ToggleLabel)
            ToggleLabel.TextColor3 = Library.RiskColor
            Library:AddToRegistry(ToggleLabel, { TextColor3 = 'RiskColor' })
        end
        
        Toggle:Display();
        
        Groupbox:AddBlank(5 + 2);
        Groupbox:Resize();
        
        Toggle.TextLabel = ToggleLabel;
        Toggle.Container = Container;
        setmetatable(Toggle, BaseAddons);
        
        Toggles[Idx] = Toggle;
        
        return Toggle;
    end;
    
    function Funcs:AddSlider(Idx, Info)
        assert(Info.Default, 'AddSlider: Missing default value.');
        assert(Info.Text, 'AddSlider: Missing slider text.');
        assert(Info.Min, 'AddSlider: Missing minimum value.');
        assert(Info.Max, 'AddSlider: Missing maximum value.');
        assert(Info.Rounding, 'AddSlider: Missing rounding value.');
        
        local Slider = {
            Value = Info.Default;
            Min = Info.Min;
            Max = Info.Max;
            Rounding = Info.Rounding;
            MaxSize = 232;
            Type = 'Slider';
            Callback = Info.Callback or function(Value) end;
        };
        
        local Groupbox = self;
        local Container = Groupbox.Container;
        
        if not Info.Compact then
            Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 10);
                TextSize = 13;
                Text = Info.Text;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextYAlignment = Enum.TextYAlignment.Bottom;
                ZIndex = 5;
                Parent = Container;
            });
            
            Groupbox:AddBlank(3);
        end
        
        local SliderOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.new(1, -4, 0, 13);
            ZIndex = 5;
            Parent = Container;
        });
        
        Library:AddToRegistry(SliderOuter, {
            BorderColor3 = 'Black';
        });
        
        local SliderInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = SliderOuter;
        });
        
        Library:AddToRegistry(SliderInner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        });
        
        local Fill = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BorderColor3 = Library.AccentColorDark;
            Size = UDim2.new(0, 0, 1, 0);
            ZIndex = 7;
            Parent = SliderInner;
        });
        
        Library:AddToRegistry(Fill, {
            BackgroundColor3 = 'AccentColor';
            BorderColor3 = 'AccentColorDark';
        });
        
        local DisplayLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0);
            TextSize = 13;
            Text = 'Infinite';
            ZIndex = 9;
            Parent = SliderInner;
        });
        
        Library:OnHighlight(SliderOuter, SliderOuter,
            { BorderColor3 = 'AccentColor' },
            { BorderColor3 = 'Black' }
        );
        
        function Slider:Display()
            local Suffix = Info.Suffix or '';
            
            if Info.Compact then
                DisplayLabel.Text = Info.Text .. ': ' .. Slider.Value .. Suffix
            else
                DisplayLabel.Text = string.format('%s/%s', Slider.Value .. Suffix, Slider.Max .. Suffix);
            end
            
            local X = math.ceil(Library:MapValue(Slider.Value, Slider.Min, Slider.Max, 0, Slider.MaxSize));
            Fill.Size = UDim2.new(0, X, 1, 0);
        end;
        
        function Slider:OnChanged(Func)
            Slider.Changed = Func;
            Func(Slider.Value);
        end;
        
        local function Round(Value)
            if Slider.Rounding == 0 then
                return math.floor(Value);
            end;
            
            return tonumber(string.format('%.' .. Slider.Rounding .. 'f', Value))
        end;
        
        function Slider:GetValueFromXOffset(X)
            return Round(Library:MapValue(X, 0, Slider.MaxSize, Slider.Min, Slider.Max));
        end;
        
        function Slider:SetValue(Str)
            local Num = tonumber(Str);
            
            if (not Num) then
                return;
            end;
            
            Num = math.clamp(Num, Slider.Min, Slider.Max);
            
            Slider.Value = Num;
            Slider:Display();
            
            Library:SafeCallback(Slider.Callback, Slider.Value);
            Library:SafeCallback(Slider.Changed, Slider.Value);
        end;
        
        SliderInner.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                local mPos = Mouse.X;
                local gPos = Fill.Size.X.Offset;
                local Diff = mPos - (Fill.AbsolutePosition.X + gPos);
                
                while InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                    local nMPos = Mouse.X;
                    local nX = math.clamp(gPos + (nMPos - mPos) + Diff, 0, Slider.MaxSize);
                    local nValue = Slider:GetValueFromXOffset(nX);
                    local OldValue = Slider.Value;
                    
                    Slider.Value = nValue;
                    Slider:Display();
                    
                    if nValue ~= OldValue then
                        Library:SafeCallback(Slider.Callback, Slider.Value);
                        Library:SafeCallback(Slider.Changed, Slider.Value);
                    end;
                    
                    RenderStepped:Wait();
                end;
            end;
        end);
        
        Slider:Display();
        Groupbox:AddBlank(Info.BlankSize or 6);
        Groupbox:Resize();
        
        Options[Idx] = Slider;
        
        return Slider;
    end;
    
    function Funcs:AddDropdown(Idx, Info)
        if Info.SpecialType == 'Player' then
            Info.Values = GetPlayersString();
            Info.AllowNull = true;
        elseif Info.SpecialType == 'Team' then
            Info.Values = GetTeamsString();
            Info.AllowNull = true;
        end;
        
        assert(Info.Values, 'AddDropdown: Missing dropdown value list.');
        assert(Info.AllowNull or Info.Default, 'AddDropdown: Missing default value.');
        
        if (not Info.Text) then
            Info.Compact = true;
        end;
        
        local Dropdown = {
            Values = Info.Values;
            Value = Info.Multi and {};
            Multi = Info.Multi;
            Type = 'Dropdown';
            SpecialType = Info.SpecialType;
            Callback = Info.Callback or function(Value) end;
        };
        
        local Groupbox = self;
        local Container = Groupbox.Container;
        
        if not Info.Compact then
            local DropdownLabel = Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 10);
                TextSize = 13;
                Text = Info.Text;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextYAlignment = Enum.TextYAlignment.Bottom;
                ZIndex = 5;
                Parent = Container;
            });
            
            Groupbox:AddBlank(3);
        end
        
        local DropdownOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.new(1, -4, 0, 20);
            ZIndex = 5;
            Parent = Container;
        });
        
        Library:AddToRegistry(DropdownOuter, {
            BorderColor3 = 'Black';
        });
        
        local DropdownInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = DropdownOuter;
        });
        
        Library:AddToRegistry(DropdownInner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        });
        
        Library:Create('UIGradient', {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212))
            });
            Rotation = 90;
            Parent = DropdownInner;
        });
        
        local DropdownArrow = Library:Create('ImageLabel', {
            AnchorPoint = Vector2.new(0, 0.5);
            BackgroundTransparency = 1;
            Position = UDim2.new(1, -16, 0.5, 0);
            Size = UDim2.new(0, 12, 0, 12);
            Image = 'http://www.roblox.com/asset/?id=6282522798';
            ZIndex = 8;
            Parent = DropdownInner;
        });
        
        local ItemList = Library:CreateLabel({
            Position = UDim2.new(0, 5, 0, 0);
            Size = UDim2.new(1, -5, 1, 0);
            TextSize = 13;
            Text = '--';
            TextXAlignment = Enum.TextXAlignment.Left;
            TextWrapped = true;
            ZIndex = 7;
            Parent = DropdownInner;
        });
        
        Library:OnHighlight(DropdownOuter, DropdownOuter,
            { BorderColor3 = 'AccentColor' },
            { BorderColor3 = 'Black' }
        );
        
        function Dropdown:Display()
            local Values = Dropdown.Values;
            local Str = '';
            
            if Info.Multi then
                for Idx, Value in next, Values do
                    if Dropdown.Value[Value] then
                        Str = Str .. Value .. ', ';
                    end;
                end;
                
                Str = Str:sub(1, #Str - 2);
            else
                Str = Dropdown.Value or '';
            end;
            
            ItemList.Text = (Str == '' and '--' or Str);
        end;
        
        function Dropdown:SetValue(Val)
            if Dropdown.Multi then
                local nTable = {};
                
                for Value, Bool in next, Val do
                    if table.find(Dropdown.Values, Value) then
                        nTable[Value] = true
                    end;
                end;
                
                Dropdown.Value = nTable;
            else
                if (not Val) then
                    Dropdown.Value = nil;
                elseif table.find(Dropdown.Values, Val) then
                    Dropdown.Value = Val;
                end;
            end;
            
            Dropdown:Display();
            
            Library:SafeCallback(Dropdown.Callback, Dropdown.Value);
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value);
        end;
        
        Dropdown:Display();
        
        local Defaults = {}
        if type(Info.Default) == 'string' then
            local Idx = table.find(Dropdown.Values, Info.Default)
            if Idx then
                table.insert(Defaults, Idx)
            end
        end
        
        if next(Defaults) then
            for i = 1, #Defaults do
                local Index = Defaults[i]
                
                if Info.Multi then
                    Dropdown.Value[Dropdown.Values[Index]] = true
                else
                    Dropdown.Value = Dropdown.Values[Index];
                end
                
                if (not Info.Multi) then break end
            end
            
            Dropdown:Display();
        end
        
        Groupbox:AddBlank(Info.BlankSize or 5);
        Groupbox:Resize();
        
        Options[Idx] = Dropdown;
        
        return Dropdown;
    end;
    
    BaseGroupbox.__index = Funcs;
    BaseGroupbox.__namecall = function(Table, Key, ...)
        return Funcs[Key](...);
    end;
end;

function Library:MapValue(Value, MinA, MaxA, MinB, MaxB)
    return (1 - ((Value - MinA) / (MaxA - MinA))) * MinB + ((Value - MinA) / (MaxA - MinA)) * MaxB;
end;

-- Создание окна в стиле Primordial
function Library:CreateWindow(Config)
    Config = Config or {};
    
    if type(Config.Title) ~= 'string' then Config.Title = 'primordial' end
    if typeof(Config.Position) ~= 'UDim2' then Config.Position = UDim2.fromOffset(100, 100) end
    if typeof(Config.Size) ~= 'UDim2' then Config.Size = UDim2.fromOffset(750, 550) end
    
    if Config.Center then
        Config.AnchorPoint = Vector2.new(0.5, 0.5)
        Config.Position = UDim2.fromScale(0.5, 0.5)
    end
    
    local Window = {
        Tabs = {};
        Modules = {};
        CurrentModule = nil;
    };
    
    -- Главный контейнер
    local Outer = Library:Create('Frame', {
        AnchorPoint = Config.AnchorPoint or Vector2.zero,
        BackgroundColor3 = Color3.new(0, 0, 0);
        BorderSizePixel = 0;
        Position = Config.Position,
        Size = Config.Size,
        Visible = false;
        ZIndex = 1;
        Parent = ScreenGui;
    });
    
    Library:MakeDraggable(Outer, 25);
    
    local Inner = Library:Create('Frame', {
        BackgroundColor3 = Library.BackgroundColor;
        BorderColor3 = Library.AccentColor;
        BorderMode = Enum.BorderMode.Inset;
        Position = UDim2.new(0, 1, 0, 1);
        Size = UDim2.new(1, -2, 1, -2);
        ZIndex = 1;
        Parent = Outer;
    });
    
    Library:AddToRegistry(Inner, {
        BackgroundColor3 = 'BackgroundColor';
        BorderColor3 = 'AccentColor';
    });
    
    -- Левая боковая панель (модули)
    local SidebarOuter = Library:Create('Frame', {
        BackgroundColor3 = Library.MainColor;
        BorderColor3 = Library.OutlineColor;
        Size = UDim2.new(0, 200, 1, 0);
        ZIndex = 2;
        Parent = Inner;
    });
    
    Library:AddToRegistry(SidebarOuter, {
        BackgroundColor3 = 'MainColor';
        BorderColor3 = 'OutlineColor';
    });
    
    local SidebarContainer = Library:Create('ScrollingFrame', {
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 4, 0, 4);
        Size = UDim2.new(1, -8, 1, -8);
        CanvasSize = UDim2.new(0, 0, 0, 0);
        ScrollBarThickness = 4;
        ScrollBarImageColor3 = Library.AccentColor;
        ZIndex = 3;
        Parent = SidebarOuter;
    });
    
    Library:AddToRegistry(SidebarContainer, {
        ScrollBarImageColor3 = 'AccentColor'
    });
    
    Library:Create('UIListLayout', {
        Padding = UDim.new(0, 4);
        FillDirection = Enum.FillDirection.Vertical;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = SidebarContainer;
    });
    
    -- Верхняя панель (категории оружия)
    local TopNavigation = Library:Create('Frame', {
        BackgroundColor3 = Library.MainColor;
        BorderColor3 = Library.OutlineColor;
        Position = UDim2.new(0, 200, 0, 0);
        Size = UDim2.new(1, -200, 0, 40);
        ZIndex = 2;
        Parent = Inner;
    });
    
    Library:AddToRegistry(TopNavigation, {
        BackgroundColor3 = 'MainColor';
        BorderColor3 = 'OutlineColor';
    });
    
    local WeaponTabContainer = Library:Create('Frame', {
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 10, 0, 0);
        Size = UDim2.new(1, -20, 1, 0);
        ZIndex = 3;
        Parent = TopNavigation;
    });
    
    Library:Create('UIListLayout', {
        Padding = UDim.new(0, 15);
        FillDirection = Enum.FillDirection.Horizontal;
        HorizontalAlignment = Enum.HorizontalAlignment.Center;
        VerticalAlignment = Enum.VerticalAlignment.Center;
        Parent = WeaponTabContainer;
    });
    
    -- Создание вкладок оружия
    local weaponCategories = {"Rifles", "Pistols", "SMGs", "Shotguns", "Snipers", "LMGs"};
    
    for _, weaponName in ipairs(weaponCategories) do
        local Tab = Library:CreateLabel({
            Size = UDim2.new(0, 70, 0, 30);
            Text = weaponName;
            TextSize = 13;
            TextColor3 = Library.FontColor;
            ZIndex = 4;
            Parent = WeaponTabContainer;
        });
        
        local IsActive = false;
        
        Tab.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                -- Сбросить все вкладки
                for _, child in ipairs(WeaponTabContainer:GetChildren()) do
                    if child:IsA('TextLabel') then
                        child.TextColor3 = Library.FontColor;
                        Library.RegistryMap[child].Properties.TextColor3 = 'FontColor';
                    end
                end
                
                -- Активировать выбранную
                Tab.TextColor3 = Library.AccentColor;
                Library.RegistryMap[Tab].Properties.TextColor3 = 'AccentColor';
            end
        end);
    end
    
    -- Основная рабочая область (блоки настроек)
    local ContentArea = Library:Create('Frame', {
        BackgroundColor3 = Library.BackgroundColor;
        BorderColor3 = Library.OutlineColor;
        Position = UDim2.new(0, 200, 0, 40);
        Size = UDim2.new(1, -200, 1, -90);
        ZIndex = 2;
        Parent = Inner;
    });
    
    Library:AddToRegistry(ContentArea, {
        BackgroundColor3 = 'BackgroundColor';
        BorderColor3 = 'OutlineColor';
    });
    
    -- Нижнее меню навигации
    local BottomMenu = Library:Create('Frame', {
        BackgroundColor3 = Library.MainColor;
        BorderColor3 = Library.AccentColor;
        Position = UDim2.new(0, 0, 1, -50);
        Size = UDim2.new(1, 0, 0, 50);
        ZIndex = 3;
        Parent = Inner;
    });
    
    Library:AddToRegistry(BottomMenu, {
        BackgroundColor3 = 'MainColor';
        BorderColor3 = 'AccentColor';
    });
    
    local bottomSections = {
        {Name = "Rage", Icon = "🔥"},
        {Name = "Legit", Icon = "✓"},
        {Name = "Visuals", Icon = "👁"},
        {Name = "Misc", Icon = "⚙"},
        {Name = "Skins", Icon = "🎨"},
        {Name = "Scripts", Icon = "📜"}
    };
    
    for i, section in ipairs(bottomSections) do
        local Button = Library:Create('TextButton', {
            BackgroundColor3 = i == 2 and Library.BackgroundColor or Library.MainColor;
            BorderSizePixel = 0;
            Position = UDim2.new((i-1)/6, 5, 0, 5);
            Size = UDim2.new(1/6, -10, 1, -10);
            Text = section.Icon .. "\n" .. section.Name;
            TextColor3 = Library.FontColor;
            TextSize = 12;
            Font = Library.Font;
            ZIndex = 4;
            Parent = BottomMenu;
        });
        
        Library:AddToRegistry(Button, {
            BackgroundColor3 = i == 2 and 'BackgroundColor' or 'MainColor';
            TextColor3 = 'FontColor';
        });
        
        Button.MouseButton1Click:Connect(function()
            -- Переключение глобальных разделов
            for _, child in ipairs(BottomMenu:GetChildren()) do
                if child:IsA('TextButton') then
                    child.BackgroundColor3 = Library.MainColor;
                    Library.RegistryMap[child].Properties.BackgroundColor3 = 'MainColor';
                end
            end
            
            Button.BackgroundColor3 = Library.BackgroundColor;
            Library.RegistryMap[Button].Properties.BackgroundColor3 = 'BackgroundColor';
        end);
    end
    
    -- Функция добавления модуля в боковую панель
    function Window:AddModule(Name, Description)
        local Module = {
            Active = false;
            Name = Name;
            ContentFrame = nil;
        };
        
        local ModuleButton = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.OutlineColor;
            Size = UDim2.new(1, 0, 0, 60);
            ZIndex = 3;
            Parent = SidebarContainer;
        });
        
        Library:AddToRegistry(ModuleButton, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        });
        
        -- Индикатор активности (розовая линия слева)
        local ActiveIndicator = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 0, 0, 0);
            Size = UDim2.new(0, 3, 1, 0);
            Visible = false;
            ZIndex = 4;
            Parent = ModuleButton;
        });
        
        Library:AddToRegistry(ActiveIndicator, {
            BackgroundColor3 = 'AccentColor';
        });
        
        local Title = Library:CreateLabel({
            Position = UDim2.new(0, 10, 0, 10);
            Size = UDim2.new(1, -20, 0, 20);
            Text = Name;
            TextSize = 14;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextColor3 = Library.FontColor;
            ZIndex = 4;
            Parent = ModuleButton;
        });
        
        local Subtitle = Library:CreateLabel({
            Position = UDim2.new(0, 10, 0, 32);
            Size = UDim2.new(1, -20, 0, 16);
            Text = Description;
            TextSize = 11;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextColor3 = Color3.fromRGB(150, 150, 150);
            ZIndex = 4;
            Parent = ModuleButton;
        });
        
        -- Создание области контента для модуля
        local ModuleContent = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 10, 0, 10);
            Size = UDim2.new(1, -20, 1, -20);
            Visible = false;
            ZIndex = 3;
            Parent = ContentArea;
        });
        
        Module.ContentFrame = ModuleContent;
        
        function Module:Activate()
            -- Деактивировать все модули
            for _, mod in pairs(Window.Modules) do
                mod:Deactivate();
            end
            
            ActiveIndicator.Visible = true;
            ModuleButton.BackgroundColor3 = Library.BackgroundColor;
            Title.TextColor3 = Library.AccentColor;
            ModuleContent.Visible = true;
            Module.Active = true;
            
            Library.RegistryMap[ModuleButton].Properties.BackgroundColor3 = 'BackgroundColor';
            Library.RegistryMap[Title].Properties.TextColor3 = 'AccentColor';
            
            Window.CurrentModule = Module;
        end
        
        function Module:Deactivate()
            ActiveIndicator.Visible = false;
            ModuleButton.BackgroundColor3 = Library.MainColor;
            Title.TextColor3 = Library.FontColor;
            ModuleContent.Visible = false;
            Module.Active = false;
            
            Library.RegistryMap[ModuleButton].Properties.BackgroundColor3 = 'MainColor';
            Library.RegistryMap[Title].Properties.TextColor3 = 'FontColor';
        end
        
        ModuleButton.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                Module:Activate();
            end
        end);
        
        -- Функция добавления карточки настроек
        function Module:AddConfigCard(Title, Position)
            local Card = Library:Create('Frame', {
                BackgroundColor3 = Library.MainColor;
                BorderColor3 = Library.OutlineColor;
                Position = Position;
                Size = UDim2.new(0.48, 0, 0.48, 0);
                ZIndex = 4;
                Parent = ModuleContent;
            });
            
            Library:AddToRegistry(Card, {
                BackgroundColor3 = 'MainColor';
                BorderColor3 = 'OutlineColor';
            });
            
            -- Заголовок карточки
            local CardTitle = Library:CreateLabel({
                Position = UDim2.new(0, 10, 0, 8);
                Size = UDim2.new(1, -20, 0, 20);
                Text = Title;
                TextSize = 13;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextColor3 = Library.FontColor;
                ZIndex = 5;
                Parent = Card;
            });
            
            -- Контейнер для элементов
            local Container = Library:Create('ScrollingFrame', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.new(0, 8, 0, 32);
                Size = UDim2.new(1, -16, 1, -40);
                CanvasSize = UDim2.new(0, 0, 0, 0);
                ScrollBarThickness = 3;
                ScrollBarImageColor3 = Library.AccentColor;
                ZIndex = 5;
                Parent = Card;
            });
            
            Library:AddToRegistry(Container, {
                ScrollBarImageColor3 = 'AccentColor'
            });
            
            Library:Create('UIListLayout', {
                Padding = UDim.new(0, 8);
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = Container;
            });
            
            local Groupbox = {};
            Groupbox.Container = Container;
            
            function Groupbox:Resize()
                local ContentSize = 0;
                
                for _, Element in next, Container:GetChildren() do
                    if (not Element:IsA('UIListLayout')) and Element.Visible then
                        ContentSize = ContentSize + Element.Size.Y.Offset;
                    end;
                end;
                
                Container.CanvasSize = UDim2.new(0, 0, 0, ContentSize + 20);
            end;
            
            setmetatable(Groupbox, BaseGroupbox);
            
            return Groupbox;
        end
        
        Window.Modules[Name] = Module;
        
        -- Автоматически активировать первый модуль
        if #SidebarContainer:GetChildren() == 2 then -- 1 = UIListLayout
            Module:Activate();
        end
        
        return Module;
    end
    
    -- Обновление размера канваса боковой панели
    SidebarContainer:WaitForChild('UIListLayout'):GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        SidebarContainer.CanvasSize = UDim2.fromOffset(0, SidebarContainer.UIListLayout.AbsoluteContentSize.Y + 8);
    end);
    
    -- Toggle функция
    local Toggled = false;
    
    function Library:Toggle()
        Toggled = (not Toggled);
        Outer.Visible = Toggled;
        
        if Toggled then
            InputService.MouseIconEnabled = false;
        else
            InputService.MouseIconEnabled = true;
        end
    end
    
    -- Привязка клавиши
    Library:GiveSignal(InputService.InputBegan:Connect(function(Input)
        if Input.KeyCode == Enum.KeyCode.RightControl then
            Library:Toggle()
        end
    end))
    
    if Config.AutoShow then
        Library:Toggle()
    end
    
    Window.Holder = Outer;
    
    return Window;
end;

-- Экспорт библиотеки
getgenv().Library = Library
return Library
