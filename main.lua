local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
-- Rayfield windows outlive our custom ScreenGui; unload previous run.
if type(getgenv) == "function" and getgenv().SigmaSakenRayfieldV2 then
    pcall(function() getgenv().SigmaSakenRayfieldV2:Unload() end)
    getgenv().SigmaSakenRayfieldV2 = nil
elseif _G.SigmaSakenRayfieldV2 then
    pcall(function() _G.SigmaSakenRayfieldV2:Unload() end)
    _G.SigmaSakenRayfieldV2 = nil
end

-- Remove older copies when this script is executed again.
for _, name in ipairs({"SigmaSakenV2", "SigmaSakenV2Launcher"}) do
    local old = playerGui:FindFirstChild(name)
    if old then old:Destroy() end
end

local P = {
    bg = Color3.fromRGB(11, 11, 15),
    side = Color3.fromRGB(18, 18, 24),
    card = Color3.fromRGB(24, 24, 31),
    card2 = Color3.fromRGB(30, 29, 38),
    dim = Color3.fromRGB(40, 39, 47),
    purple = Color3.fromRGB(150, 155, 164), -- neutral fallback accent reference
    light = Color3.fromRGB(222, 225, 230),
    dark = Color3.fromRGB(45, 47, 52),
    white = Color3.fromRGB(241, 239, 243),
    muted = Color3.fromRGB(157, 155, 165)
}

local settings = {
    Animations = true,
    Glow = true,
    Sprint = false,
    Stamina = false,
    Speed = false,
    Noclip = false,
    JumpBoost = false,
    InfiniteJump = false,
    ESP = false,
    Names = false,
    Distance = false,
    Fullbright = false,
    NoFog = false,
    WideFOV = false,
    SprintValue = 26,
    SpeedValue = 36,
    JumpValue = 75,
    FOVValue = 90,
    AutoJump = false,
    NoSit = false,
    AutoRotate = true,
    HealthESP = false,
    TeamColors = false,
    OnlyOutline = false,
    ESPThroughWalls = true,
    RainbowESP = false,
    SelfHighlight = false,
    ESPRange = 600,
    ESPOpacity = 65,
    FirstPerson = false,
    UnlockZoom = false,
    ZoomMax = 50,
    CameraOffset = false,
    CameraOffsetX = 2,
    NightMode = false,
    DisableShadows = false,
    HighSaturation = false,
    HighContrast = false,
    BloomEffect = false,
    BlurEffect = false,
    NightVision = false,
    ColorCycle = false,
    RemoveClouds = false,
    SaturationValue = 60,
    ContrastValue = 25,
    BlurValue = 8,
    BloomValue = 1,
    FPSHUD = false,
    SpeedHUD = false,
    CoordinatesHUD = false,
    PlayerHUD = false,
    ClockHUD = false,
    HealthHUD = false,
    Crosshair = false,



    HUDScale = 100,
    MuteAll = false,
    QuietMode = false,
    MuteMusic = false,
    VolumePercent = 100,
    MenuScale = 100,
    ShowToasts = true,
    KillerHitbox = false,
    KillerAura = false,
    KillerLabel = false,
    KillerRadius = 7,
    KillerMarkerOpacity = 78,
    FakeLag = false,
    FakeLagStutter = true,
    FakeLagAnimSpeed = 16,

}

settings.SigmaEnv = (type(getgenv) == "function" and getgenv()) or _G
settings.UIRefs = {}
settings.SearchText = ""
settings.PinnedPages = {}
settings.AmbientTweens = {}
local extraCleanup = function() end
local cleanupFeatures = function() end
local connections = {}
local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(connections, c)
    return c
end

function settings.readable(value)
    if type(value) ~= "string" then return value end
    local map = { ["•"]="-", ["−"]="-", ["×"]="X", ["›"]=">",
        ["✓"]="ON", ["⚠"]="", ["▾"]=" >", ["°"]=" deg", ["–"]="-",
        ["▣"]="", ["▥"]="", ["✦"]="", ["ⓘ"]="", ["◉"]="",
        ["⚔"]="", ["◈"]="", ["▤"]="", ["◇"]="", ["♪"]="",
        ["⚙"]="", ["⌨"]="", ["⚡"]="", ["⌁"]="", ["⛨"]="",
        ["🥊"]="", ["✧"]="", ["⌂"]="", ["◎"]="", ["⊕"]="", ["◢"]="" }
    for glyph, replacement in pairs(map) do
        value = value:gsub(glyph, replacement)
    end
    return value:gsub("^ +", "")
end

local function make(class, parent, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k == "Text" or k == "PlaceholderText" then v = settings.readable(v) end
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function rounded(obj, radius)
    return make("UICorner", obj, {CornerRadius = radius >= 100 and UDim.new(.5, 0) or UDim.new(0, radius)})
end

local function outline(obj, color, thickness, transparency)
    return make("UIStroke", obj, {
        Color = color or P.dark,
        Thickness = thickness or 1,
        Transparency = transparency or 0.45
    })
end

local function label(parent, value, size, bold, color)
    return make("TextLabel", parent, {
        BackgroundTransparency = 1,
        Text = value,
        TextSize = size,
        TextColor3 = color or P.white,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true
    })
end

local function tween(obj, duration, props, style)
    if not settings.Animations then
        for k, v in pairs(props) do obj[k] = v end
        return nil
    end
    local t = TweenService:Create(obj, TweenInfo.new(
        duration, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out
    ), props)
    t:Play()
    return t
end

function settings.ambientTween(object, info, props)
    local t = TweenService:Create(object,info,props)
    table.insert(settings.AmbientTweens,t)
    if settings.Animations then t:Play() end
    return t
end
function settings.refreshAmbientMotion()
    for _,t in ipairs(settings.AmbientTweens) do
        if settings.Animations then t:Play() else t:Pause() end
    end
end

local function pressEffect(button)
    local scale = make("UIScale", button, {Scale = 1})
    connect(button.MouseButton1Down, function()
        tween(scale, 0.12, {Scale = 0.94}, Enum.EasingStyle.Quad)
    end)
    connect(button.MouseButton1Up, function()
        tween(scale, 0.30, {Scale = 1}, Enum.EasingStyle.Back)
    end)
    connect(button.MouseEnter, function()
        tween(scale, 0.22, {Scale = 1.015}, Enum.EasingStyle.Sine)
    end)
    connect(button.MouseLeave, function()
        tween(scale, 0.25, {Scale = 1})
    end)
end

local mainGui = make("ScreenGui", playerGui, {
    Name = "SigmaSakenV2", ResetOnSpawn = false,
    IgnoreGuiInset = true, DisplayOrder = 400,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})
local launcherGui = make("ScreenGui", playerGui, {
    Name = "SigmaSakenV2Launcher", ResetOnSpawn = false,
    IgnoreGuiInset = true, DisplayOrder = 401,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})

connect(mainGui.Destroying, function()
    if settings.RayfieldWindow then
        pcall(function() settings.RayfieldWindow:Unload() end)
        settings.RayfieldWindow = nil
        settings.SigmaEnv.SigmaSakenRayfieldV2 = nil
    end
    pcall(cleanupFeatures)
    for _,t in ipairs(settings.AmbientTweens) do t:Cancel() end
    for _, c in ipairs(connections) do
        if c.Connected then c:Disconnect() end
    end
    if launcherGui.Parent then launcherGui:Destroy() end
end)

-- DEVICE MODE: automatically detected.
local selectedMode = nil
local applyDeviceLayout = function(_) end

-- Rayfield uses its native loading presentation.

-- Floating launcher: sleek glass-gradient orb. Drag to reposition, tap to open.
local floating = make("TextButton", launcherGui, {
    Name = "OpenCloseButton", AnchorPoint = Vector2.new(0, 0),
    Position = UDim2.fromOffset(18, 270),
    Size = UDim2.fromOffset(68, 68),
    BackgroundColor3 = Color3.fromRGB(30, 30, 34),
    BorderSizePixel = 0,
    Text = "", AutoButtonColor = false,
    Visible = false, ZIndex = 14,
    ClipsDescendants = false
})
rounded(floating, 100)
local floatScale = make("UIScale", floating, {Scale = 1})
do
local outerPulse = make("Frame", floating, {
    AnchorPoint = Vector2.new(.5,.5),
    Position = UDim2.fromScale(.5,.5),
    Size = UDim2.fromOffset(78,78),
    BackgroundTransparency = 1, ZIndex = 12
})
rounded(outerPulse, 100)
local pulseStroke = outline(outerPulse, P.purple, 2, .40)
local outerGradient = make("UIGradient", floating, {
    Rotation = 40,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(58,60,66)),
        ColorSequenceKeypoint.new(.5,Color3.fromRGB(15,14,18)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(94,97,105))
    })
})
local floatRing = outline(floating, P.light, 2, .10)
local ringGradient = make("UIGradient", floatRing, {
    Rotation = 0,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,P.purple),
        ColorSequenceKeypoint.new(.5,P.light),
        ColorSequenceKeypoint.new(1,P.dark)
    })
})
local floatingCore = make("Frame", floating, {
    AnchorPoint = Vector2.new(.5,.5),
    Position = UDim2.fromScale(.5,.5),
    Size = UDim2.fromOffset(53,53),
    BackgroundColor3 = Color3.fromRGB(30,30,34),
    BackgroundTransparency = .08, ZIndex = 15
})
rounded(floatingCore,100)
local coreGradient = make("UIGradient",floatingCore,{
    Rotation=70,Color=ColorSequence.new(
        Color3.fromRGB(68,70,76),Color3.fromRGB(24,24,28))
})
local floatingGlyph = label(floatingCore, "Σ", 34, true, P.white)
floatingGlyph.Size = UDim2.fromScale(1,1)
floatingGlyph.TextXAlignment = Enum.TextXAlignment.Center
floatingGlyph.ZIndex = 16
settings.UIRefs.floatRing = floatRing
settings.UIRefs.pulseStroke = pulseStroke
settings.UIRefs.core = floatingCore
settings.UIRefs.glyph = floatingGlyph
settings.UIRefs.ringGradient = ringGradient
local floatingDot = make("Frame", floating, {
    AnchorPoint = Vector2.new(.5,.5),
    Position = UDim2.fromScale(.80,.80),
    Size = UDim2.fromOffset(10,10),
    BackgroundColor3 = Color3.fromRGB(172,255,212),
    BorderSizePixel=0, ZIndex=17
})
rounded(floatingDot,100)
outline(floatingDot, Color3.fromRGB(15,15,26), 2, 0)
-- Loops attached to objects are cancelled automatically on re-execution.
settings.ambientTween(ringGradient, TweenInfo.new(
    5.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1
), {Rotation=360})
settings.ambientTween(pulseStroke, TweenInfo.new(
    1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true
), {Transparency=.86})
settings.ambientTween(outerPulse, TweenInfo.new(
    1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true
), {Size=UDim2.fromOffset(87,87)})
end -- launcher visuals



local camera = workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(1024,768)
local initialW = math.min(640, viewport.X - 24)
local initialH = math.min(440, viewport.Y - 28)

local main = make("Frame", mainGui, {
    Name = "MainWindow",
    Position = UDim2.fromOffset(math.floor((viewport.X-initialW)/2),
        math.floor((viewport.Y-initialH)/2)),
    Size = UDim2.fromOffset(initialW, initialH),
    BackgroundColor3 = P.bg, ClipsDescendants = true, Visible = false
})
rounded(main, 26)
local mainStroke = outline(main, P.purple, 1.6, .42)
local mainScale = make("UIScale", main, {Scale = 1})
make("UIGradient", main, {
    Rotation = 24,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, P.bg),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16,16,20))
    })
})
local accentStrip = make("Frame", main, {
    Position = UDim2.fromOffset(0,0), Size = UDim2.new(1,0,0,2),
    BackgroundColor3 = P.purple, ZIndex = 5
})
local stripGradient = make("UIGradient", accentStrip, {
    Color = ColorSequence.new(P.dark, P.light)
})
settings.ambientTween(stripGradient, TweenInfo.new(6, Enum.EasingStyle.Linear,
    Enum.EasingDirection.InOut, -1), {Rotation = 360})

-- Reference-style icon rail with compact navigation.
local sidebar = make("Frame", main, {
    Size = UDim2.new(0, 128, 1, 0),
    BackgroundColor3 = P.side, Visible = false, BorderSizePixel=0
})
do
    local brand = label(sidebar, "Σ", 36, true, P.purple)
    brand.Position = UDim2.fromOffset(0,8)
    brand.Size = UDim2.new(1,0,0,54)
    brand.TextXAlignment = Enum.TextXAlignment.Center
    settings.UIRefs.brand = brand
    make("Frame",sidebar,{Position=UDim2.new(1,-1,0,0),Size=UDim2.new(0,1,1,0),BackgroundColor3=P.dim,BorderSizePixel=0})
end
local nav = make("ScrollingFrame", sidebar, {
    Position = UDim2.fromOffset(7,72),
    Size = UDim2.new(1,-14,1,-105),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 0, ScrollBarImageColor3 = P.purple,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.fromOffset(0,0)
})
make("UIListLayout", nav, {Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder})
make("UIPadding", nav, {PaddingBottom=UDim.new(0,4)})
local build = label(sidebar,"V2",10,true,P.muted)
build.Position = UDim2.new(0,0,1,-26)
build.Size = UDim2.new(1,0,0,18)
build.TextXAlignment = Enum.TextXAlignment.Center

local content = make("Frame", main, {
    Position = UDim2.fromOffset(0,0),
    Size = UDim2.fromScale(1,1), BackgroundTransparency = 1
})
local header = make("Frame", content, {
    Size = UDim2.new(1,0,0,77), BackgroundTransparency = 1
})
local dragBar = make("Frame", header, {
    Size = UDim2.new(1,-116,1,0),
    BackgroundTransparency = 1, Active = true
})
local heading = label(dragBar, "Dashboard", 25, true, P.white)
heading.Position = UDim2.fromOffset(21,12)
heading.Size = UDim2.new(1,-22,0,37)
heading.Active = true
local headingSub = label(dragBar, "Made by xbolitas • Custom UI", 11, true, P.muted)
headingSub.Position = UDim2.fromOffset(22,48)
headingSub.Size = UDim2.new(1,-24,0,19)
headingSub.Active = true

local function topButton(symbol, rightOffset)
    local b = make("TextButton", header, {
        Position = UDim2.new(1,rightOffset,0,18),
        Size = UDim2.fromOffset(38,38),
        BackgroundColor3 = P.card2, Text = symbol, TextColor3 = P.white,
        Font = Enum.Font.GothamBold, TextSize = 24, AutoButtonColor = false
    })
    rounded(b, 100)
    pressEffect(b)
    return b
end
local minimize = topButton("−", -97)
local close = topButton("×", -52)

local mobileNav = make("ScrollingFrame", content, {
    Name = "MobileNavigation", Position = UDim2.fromOffset(14,75),
    Size = UDim2.new(1,-28,0,49),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X,
    CanvasSize = UDim2.fromOffset(0,0), Visible = false
})
local mobileNavList = make("UIListLayout", mobileNav, {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0,9), SortOrder = Enum.SortOrder.LayoutOrder
})
connect(mobileNavList:GetPropertyChangedSignal("AbsoluteContentSize"), function()
    mobileNav.CanvasSize = UDim2.fromOffset(
        mobileNavList.AbsoluteContentSize.X + 10,0)
end)

local holder = make("Frame", content, {
    Position = UDim2.fromOffset(16,82),
    Size = UDim2.new(1,-32,1,-100),
    BackgroundTransparency = 1, ClipsDescendants = true
})
local pages = {}
local navButtons = {}
local currentPage = nil
local rowOrder = 0
settings.PageUI = {}

local function createPage(name)
    local page = make("ScrollingFrame", holder, {
        Name = name, Size = UDim2.fromScale(1,1),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = P.purple,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        CanvasSize = UDim2.fromOffset(0,0), Visible = false
    })
    local layout = make("UIListLayout", page, {
        Padding = UDim.new(0,8), SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Center
    })
    make("UIPadding", page, {
        PaddingTop = UDim.new(0,5), PaddingBottom = UDim.new(0,18),
        PaddingLeft = UDim.new(0,2), PaddingRight = UDim.new(0,7)
    })
    connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
        page.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y+34)
    end)
    pages[name] = page
    settings.PageUI[name] = {layout=layout}
    return page
end

local home = createPage("Home")
local playerPage = createPage("Player")
createPage("Player Extras")
local combatPage = createPage("Combat")
local visuals = createPage("Visuals")
local cameraPage = createPage("Camera")
local worldPage = createPage("World")
local hudPage = createPage("HUD")
local audioPage = createPage("Audio")
local config = createPage("Config")
createPage("Keybinds")

-- Registry shared with every toggle and action; details are built later.
local Bindings = {registry = {}, order = {}}
Bindings.controls = {}
-- Preserve all existing controls and callbacks in the native UI.
-- Place the new registry inside the existing Bindings table to avoid Lua's
-- per-chunk local-variable limit.
function Bindings.addControl(kind, page, opts)
    opts.kind = kind
    opts.page = page.Name
    table.insert(Bindings.controls, opts)
    return opts
end

local function registerBindable(id, title, page, callback, kind)
    if not id or Bindings.registry[id] then return end
    local entry = {
        id = id, title = title, category = page.Name,
        perform = callback, kind = kind
    }
    Bindings.registry[id] = entry
    table.insert(Bindings.order, entry)
end

local function listRow(page, sizeY, background)
    rowOrder = rowOrder + 1
    local row = make("Frame", page, {
        LayoutOrder = rowOrder,
        Size = UDim2.new(1,-4,0,sizeY),
        BackgroundColor3 = background or P.card,
        ClipsDescendants = true
    })
    rounded(row,16)
    row.BorderSizePixel=0
    row:SetAttribute("ControlKind","card")
    return row
end
local function card(page,title,description)
    Bindings.addControl("card",page,{title=title,description=description})
    local row = listRow(page,76,P.card)
    local h = label(row,title,15,true,P.light)
    h.Position = UDim2.fromOffset(10,5)
    h.Size = UDim2.new(1,-20,0,25)
    local d = label(row,description,11,false,P.muted)
    d.Position = UDim2.fromOffset(10,29)
    d.Size = UDim2.new(1,-20,0,42)
    return row
end

local toggleRefresh = {}
local function addToggle(page,title,description,key,callback)
    Bindings.addControl("toggle",page,{title=title,description=description,key=key})
    rowOrder = rowOrder + 1
    local b = make("TextButton",page,{
        LayoutOrder = rowOrder,
        Size = UDim2.new(1,-4,0,65),
        BackgroundColor3 = P.card, Text = "",
        AutoButtonColor = false, ClipsDescendants = true
    })
    rounded(b,16)
    b.BorderSizePixel=0
    b:SetAttribute("ControlKind","toggle")
    pressEffect(b)
    local h = label(b,title,15,true)
    h.Position = UDim2.fromOffset(10,4)
    h.Size = UDim2.new(1,-61,0,26)
    local d = label(b,description,11,false,P.muted)
    d.Position = UDim2.fromOffset(10,29)
    d.Size = UDim2.new(1,-61,0,33)
    local switch = make("Frame",b,{
        AnchorPoint = Vector2.new(1,.5),
        Position = UDim2.new(1,-9,.5,0),
        Size = UDim2.fromOffset(40,22),
        BackgroundColor3 = settings[key] and P.purple or P.dim
    })
    rounded(switch,100)
    local knob = make("Frame",switch,{
        Position = settings[key] and UDim2.fromOffset(19,2) or UDim2.fromOffset(3,2),
        Size = UDim2.fromOffset(18,18),BackgroundColor3=P.white
    })
    rounded(knob,100)
    local function refresh()
        local enabled = settings[key]
        tween(b,.2,{BackgroundColor3=enabled and P.card2 or P.card})
        tween(switch,.27,{BackgroundColor3=enabled and P.purple or P.dim})
        tween(knob,.3,{Position=enabled and UDim2.fromOffset(19,2)
                or UDim2.fromOffset(3,2)},Enum.EasingStyle.Back)
    end
    toggleRefresh[key]=refresh
    local function performToggle()
        settings[key]=not settings[key]
        refresh()
        if callback then callback(settings[key]) end
        if Bindings.autoSave then Bindings.autoSave() end
    end
    connect(b.MouseButton1Click,performToggle)
    registerBindable("Toggle:"..key,title,page,performToggle,"toggle")
    return b
end

local sliderRefresh = {}
local function addSlider(page,title,minimum,maximum,initial,callback)
    local raySliderDef = Bindings.addControl("slider",page,{
        title=title, minimum=minimum, maximum=maximum, initial=initial
    })
    local base=listRow(page,74,P.card)
    base:SetAttribute("ControlKind","slider")
    raySliderDef.value = initial
    local h=label(base,title,15,true)
    h.Position=UDim2.fromOffset(10,4)
    h.Size=UDim2.new(1,-117,0,27)
    local display=label(base,tostring(initial),17,true,P.light)
    display.Position=UDim2.new(1,-90,0,3)
    display.Size=UDim2.fromOffset(80,28)
    display.TextXAlignment=Enum.TextXAlignment.Right
    local hit=make("TextButton",base,{
        Position=UDim2.fromOffset(12,31),
        Size=UDim2.new(1,-24,0,36),
        BackgroundTransparency=1,Text="",AutoButtonColor=false
    })
    local track=make("Frame",hit,{
        AnchorPoint=Vector2.new(0,.5),Position=UDim2.fromScale(0,.5),
        Size=UDim2.new(1,0,0,7),BackgroundColor3=P.dim
    })
    rounded(track,100)
    local fill=make("Frame",track,{
        Size=UDim2.fromScale((initial-minimum)/(maximum-minimum),1),
        BackgroundColor3=P.purple
    })
    rounded(fill,100)
    local thumb=make("Frame",hit,{
        AnchorPoint=Vector2.new(.5,.5),
        Position=UDim2.fromScale((initial-minimum)/(maximum-minimum),.5),
        Size=UDim2.fromOffset(17,17),BackgroundColor3=P.white
    })
    rounded(thumb,100)
    local activeInput=nil
    local function setValue(requested)
        local value=math.clamp(math.floor(requested+.5),minimum,maximum)
        local fraction=(value-minimum)/(maximum-minimum)
        display.Text=tostring(value)
        raySliderDef.value = value
        tween(fill,.11,{Size=UDim2.fromScale(fraction,1)})
        tween(thumb,.11,{Position=UDim2.fromScale(fraction,.5)})
        if callback then callback(value) end
        if Bindings.autoSave then Bindings.autoSave() end
    end
    local function update(x)
        local fraction=math.clamp((x-hit.AbsolutePosition.X)/
            math.max(1,hit.AbsoluteSize.X),0,1)
        setValue(minimum+fraction*(maximum-minimum))
    end
    connect(hit.InputBegan,function(input)
        if input.UserInputType==Enum.UserInputType.Touch or
            input.UserInputType==Enum.UserInputType.MouseButton1 then
            activeInput=input
            update(input.Position.X)
        end
    end)
    connect(UIS.InputChanged,function(input)
        if not activeInput then return end
        if input==activeInput or (activeInput.UserInputType==
            Enum.UserInputType.MouseButton1 and
            input.UserInputType==Enum.UserInputType.MouseMovement) then
            update(input.Position.X)
        end
    end)
    connect(UIS.InputEnded,function(input)
        if input==activeInput then activeInput=nil end
    end)
    sliderRefresh[title]=setValue
    raySliderDef.apply = setValue
    return setValue
end

local function addAction(page,title,description,callback)
    Bindings.addControl("action",page,{title=title,description=description})
    rowOrder = rowOrder + 1
    local b=make("TextButton",page,{
        LayoutOrder=rowOrder,Size=UDim2.new(1,-4,0,62),
        BackgroundColor3=P.card2,Text="",AutoButtonColor=false,
        ClipsDescendants=true
    })
    rounded(b,16)
    b.BorderSizePixel=0
    b:SetAttribute("ControlKind","action")
    pressEffect(b)
    local h=label(b,title,15,true,P.light)
    h.Position=UDim2.fromOffset(10,4)
    h.Size=UDim2.new(1,-52,0,24)
    local d=label(b,description,11,false,P.muted)
    d.Position=UDim2.fromOffset(10,27)
    d.Size=UDim2.new(1,-52,0,31)
    local circle=make("Frame",b,{
        AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-16,.5,0),
        Size=UDim2.fromOffset(26,26),BackgroundColor3=P.dark
    })
    rounded(circle,100)
    local arrow=label(circle,"›",24,true,P.light)
    arrow.Size=UDim2.fromScale(1,1)
    arrow.TextXAlignment=Enum.TextXAlignment.Center
    local function performAction()
        tween(b,.12,{BackgroundColor3=P.dark})
        task.delay(.2,function()
            if b.Parent then tween(b,.23,{BackgroundColor3=P.card2}) end
        end)
        if callback then
            local ok,err=pcall(callback)
            if not ok then warn("SigmaSaken action: "..tostring(err)) end
        end
        if Bindings.autoSave and not (page==config and (title=="Create Config" or title=="Select Config by Name" or title=="Load Config" or title=="Save Config" or title=="Delete Config")) then Bindings.autoSave() end
    end
    connect(b.MouseButton1Click,performAction)
    registerBindable("Action:"..page.Name..":"..title,title,page,performAction,"action")
    return b
end

-- Two independently arranged panels within one scrolling page.
-- Existing controls are reparented; their signals and callbacks are unchanged.
function Bindings.reflow()
    local wide = false -- list layout in the classic fallback as well
    local query = string.lower(settings.SearchText or ""):match("^%s*(.-)%s*$")
    for name,page in pairs(pages) do
        if name ~= "Keybinds" then
            local state=settings.PageUI[name]
            if not state.rows then
                state.rows={}
                for _, child in ipairs(page:GetChildren()) do
                    if child:IsA("GuiObject") then table.insert(state.rows,child) end
                end
                table.sort(state.rows,function(a,b) return a.LayoutOrder<b.LayoutOrder end)
                state.index={}
                for _,row in ipairs(state.rows) do
                    local words={name}
                    for _,child in ipairs(row:GetDescendants()) do
                        if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then
                            if child.Text~="" then table.insert(words,child.Text) end
                            if child:IsA("TextBox") then table.insert(words,child.PlaceholderText) end
                        end
                    end
                    state.index[row]=string.lower(table.concat(words," "))
                end
                state.empty=label(page,"No matching options",14,true,P.muted)
                state.empty.Size=UDim2.new(1,-16,0,44)
                state.empty.Position=UDim2.fromOffset(8,10)
                state.empty.TextXAlignment=Enum.TextXAlignment.Center
                state.empty.Visible=false
                if state.layout then state.layout:Destroy() end
                local padding=page:FindFirstChildOfClass("UIPadding")
                if padding then padding:Destroy() end
                state.columns={}
                for i=1,2 do
                    local col=make("Frame",page,{BackgroundColor3=P.side,BorderSizePixel=0,ClipsDescendants=false})
                    rounded(col,22)
                    local title=label(col,i==1 and "General" or "Advanced",13,true,P.white)
                    title.Position=UDim2.fromOffset(10,3); title.Size=UDim2.new(1,-20,0,24)
                    local inner=make("Frame",col,{Position=UDim2.fromOffset(5,31),Size=UDim2.new(1,-10,0,0),BackgroundTransparency=1})
                    make("UIListLayout",inner,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
                    state.columns[i]={frame=col,inner=inner}
                end
            end
            if state.lastWide~=wide or state.lastFilter~=(state.filter or "All") or state.lastQuery~=query then
            state.lastWide=wide; state.lastFilter=state.filter or "All"; state.lastQuery=query
            local totals={0,0}
            local matches=0
            for _,row in ipairs(state.rows) do
                local kind=row:GetAttribute("ControlKind") or "card"
                local visible=(not state.filter or state.filter=="All" or kind==state.filter)
                    and (query=="" or string.find(state.index[row] or "",query,1,true)~=nil)
                if visible then matches=matches+1 end
                row.Visible=visible
                local index=1
                if wide and totals[2]<totals[1] then index=2 end
                row.Parent=state.columns[index].inner
                row.Size=UDim2.new(1,0,0,row.Size.Y.Offset)
                if visible then totals[index]=totals[index]+row.Size.Y.Offset+8 end
            end
            for i,col in ipairs(state.columns) do
                col.frame.Visible=matches>0 and (i==1 or wide)
                col.frame.Position=wide and UDim2.new((i-1)*.5,i==1 and 0 or 5,0,0) or UDim2.fromOffset(0,0)
                col.frame.Size=UDim2.new(wide and .5 or 1,wide and -7 or -5,0,math.max(48,totals[i]+38))
                col.inner.Size=UDim2.new(1,-10,0,totals[i])
            end
            state.matches=matches
            state.empty.Visible=matches==0
            page.CanvasSize=UDim2.fromOffset(0,math.max(totals[1],totals[2])+47)
            end
        end
    end
    if Bindings.refreshSearchNav then Bindings.refreshSearchNav() end
end
applyDeviceLayout=function(mode)
    selectedMode=mode
    local pc=mode=="PC"
    local vs=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1024,768)
    local w=math.floor(math.max(250,math.min(pc and 1050 or 820,vs.X-(pc and 54 or 18))))
    local h=math.floor(math.max(230,math.min(pc and 660 or 520,vs.Y-(pc and 58 or 18))))
    main.Size=UDim2.fromOffset(w,h)
    main.Position=UDim2.fromOffset(math.floor((vs.X-w)/2),math.floor((vs.Y-h)/2))
    local sw=pc and 128 or 102
    sidebar.Size=UDim2.new(0,sw,1,0)
    sidebar.Visible=true; mobileNav.Visible=false
    for _,group in pairs(navButtons) do for _,button in ipairs(group) do local hint=button:FindFirstChild("NavHint"); if hint then hint.Visible=not pc end end end
    content.Position=UDim2.fromOffset(sw,0)
    content.Size=UDim2.new(1,-sw,1,0)
    holder.Position=UDim2.fromOffset(12,150)
    holder.Size=UDim2.new(1,-24,1,-164)
    headingSub.Text="Made by xbolitas  -  "..mode
    build.Text="1.06"
    if navButtons.Keybinds then
        for _,button in ipairs(navButtons.Keybinds) do button.Visible=pc end
    end
    if not pc and currentPage=="Keybinds" then
        pages.Keybinds.Visible=false; currentPage="Home"; pages.Home.Visible=true; heading.Text="Dashboard"
        if settings.FilterStrip then settings.FilterStrip.Visible=true end
        if Bindings.searchBar then Bindings.searchBar.Visible=true end
        if Bindings.refreshSearchNav then Bindings.refreshSearchNav() end
        for name,group in pairs(navButtons) do
            for _,button in ipairs(group) do
                button.BackgroundColor3=name=="Home" and P.dark or P.side
                button.TextColor3=name=="Home" and P.light or P.muted
            end
        end
    end
    task.defer(Bindings.reflow)
end
-- ===========================================================================
-- FUNCTIONAL CLIENT MODULES (local-only: server may correct or reject changes)
-- ===========================================================================
local character, humanoid, rootPart = nil, nil, nil
local originalSpeed, originalJumpPower, originalJumpHeight
local appliedSpeed = false
settings.LastForcedSpeed = nil
local appliedJump = false
local collisionBackup = {}
local espRecords = {}
local originalLighting = {
    Brightness = Lighting.Brightness,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    GlobalShadows = Lighting.GlobalShadows,
    ExposureCompensation = Lighting.ExposureCompensation
}
local originalFOV = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70
local lastStaminaReport = "Not detected"

local function restoreCollision()
    for part, value in pairs(collisionBackup) do
        if part and part.Parent then
            pcall(function() part.CanCollide = value end)
        end
    end
    table.clear(collisionBackup)
end

local function restoreLighting()
    for property, value in pairs(originalLighting) do
        pcall(function() Lighting[property] = value end)
    end
end

local function restoreMovement()
    if humanoid and humanoid.Parent then
        -- Restore only our own last forced value, not a speed replaced by game rules.
        if appliedSpeed and originalSpeed and humanoid.WalkSpeed == settings.LastForcedSpeed then
            pcall(function() humanoid.WalkSpeed = originalSpeed end)
        end
        if originalJumpPower then
            pcall(function() humanoid.JumpPower = originalJumpPower end)
        end
        if originalJumpHeight then
            pcall(function() humanoid.JumpHeight = originalJumpHeight end)
        end
    end
    appliedSpeed = false
    settings.LastForcedSpeed = nil
    appliedJump = false
end

local function stopESP()
    for target, record in pairs(espRecords) do
        if record.highlight then record.highlight:Destroy() end
        if record.billboard then record.billboard:Destroy() end
        espRecords[target] = nil
    end
end

local stopFakeLag = function() end
local startFakeLag = function() return false end
local fakeLagReport = "Not enabled"

local function bindCharacter(newCharacter)
    local nextHumanoid = newCharacter and newCharacter:FindFirstChildOfClass("Humanoid") or nil
    local nextRoot = newCharacter and newCharacter:FindFirstChild("HumanoidRootPart") or nil
    -- Do not reset original values on duplicate CharacterAdded/deferred callbacks.
    if character == newCharacter and humanoid == nextHumanoid and rootPart == nextRoot then return end
    stopFakeLag()
    restoreCollision()
    if appliedSpeed or appliedJump then restoreMovement() end
    character = newCharacter
    humanoid = nextHumanoid
    rootPart = nextRoot
    originalSpeed = humanoid and humanoid.WalkSpeed or nil
    originalJumpPower = humanoid and humanoid.JumpPower or nil
    originalJumpHeight = humanoid and humanoid.JumpHeight or nil
    appliedSpeed = false
    settings.LastForcedSpeed = nil
    appliedJump = false
end

bindCharacter(player.Character)
connect(player.CharacterAdded, function(newCharacter)
    bindCharacter(newCharacter)
end)
connect(player.CharacterRemoving, function(oldCharacter)
    if character == oldCharacter then bindCharacter(nil) end
end)

function settings.characterReady()
    return character ~= nil and character == player.Character
        and character.Parent ~= nil and humanoid ~= nil
        and humanoid.Parent == character and humanoid.Health > 0
        and rootPart ~= nil and rootPart.Parent == character
end

-- FAKE LAG: run-in-place animation, NOT real network lag/desync.
-- Only the local avatar animation and local walking speed are changed.
do
local fakeLagTrack, fakeLagAnimation, fakeLagHumanoid, fakeLagSavedSpeed
local fakeLagTick = 0

local function findRunId(model, h)
    local animateScript = model and model:FindFirstChild("Animate")
    if animateScript then
        for _, item in ipairs(animateScript:GetDescendants()) do
            if item:IsA("Animation") then
                local idName = (item.Name .. " " .. (item.Parent and item.Parent.Name or "")):lower()
                if idName:find("sprint", 1, true) or idName:find("run", 1, true) then
                    if tostring(item.AnimationId):match("%d+") then
                        return item.AnimationId, false
                    end
                end
            end
        end
    end
    -- Roblox stock rig animations; may not be permitted for every custom avatar.
    if h and h.RigType == Enum.HumanoidRigType.R6 then
        return "rbxassetid://180426354", true
    end
    return "rbxassetid://507767714", true
end

stopFakeLag = function()
    if fakeLagTrack then
        pcall(function() fakeLagTrack:Stop(0.15) end)
        pcall(function() fakeLagTrack:Destroy() end)
        fakeLagTrack = nil
    end
    if fakeLagAnimation then fakeLagAnimation:Destroy(); fakeLagAnimation = nil end
    if fakeLagHumanoid and fakeLagHumanoid.Parent
        and fakeLagHumanoid.WalkSpeed == 0 then
        pcall(function()
            fakeLagHumanoid.WalkSpeed = fakeLagSavedSpeed or originalSpeed or 16
        end)
    end
    fakeLagHumanoid = nil
    fakeLagSavedSpeed = nil
end

startFakeLag = function()
    if not settings.FakeLag then return false end
    if not character or not humanoid or humanoid.Health <= 0 then
        fakeLagReport = "Character not ready"
        return false
    end
    if fakeLagTrack and fakeLagHumanoid == humanoid then
        return true
    end
    stopFakeLag()
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = humanoid
    end
    local animationId, fallback = findRunId(character, humanoid)
    local anim = Instance.new("Animation")
    anim.Name = "SigmaFakeLagRun"
    anim.AnimationId = animationId
    local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
    if not ok or not track then
        anim:Destroy()
        fakeLagReport = "Run animation unavailable"
        return false
    end
    local started = pcall(function()
        track.Priority = Enum.AnimationPriority.Action4
        track.Looped = true
        track:Play(0.15, 1, settings.FakeLagAnimSpeed / 10)
    end)
    if not started then
        pcall(function() track:Destroy() end)
        anim:Destroy()
        fakeLagReport = "Animation playback failed"
        return false
    end
    fakeLagTrack = track
    fakeLagAnimation = anim
    fakeLagHumanoid = humanoid
    fakeLagSavedSpeed = humanoid.WalkSpeed
    fakeLagReport = fallback and "Stock run animation (fallback)" or "Custom run animation"
    return true
end

-- Update in small intervals. No anchoring, teleporting, packet throttling,
-- or permanent alteration of character physics/network ownership.
connect(RunService.Heartbeat, function(dt)
    fakeLagTick = fakeLagTick + dt
    if fakeLagTick < 0.10 then return end
    fakeLagTick = 0
    if not settings.FakeLag then
        if fakeLagTrack then stopFakeLag() end
        return
    end
    if not startFakeLag() then return end
    if fakeLagTrack then
        local speed = settings.FakeLagAnimSpeed / 10
        if settings.FakeLagStutter then
            -- Brief visual animation pauses to mimic laggy movement.
            speed = (math.floor(os.clock() * 4) % 7 == 0) and 0.07 or speed
        end
        pcall(function()
            if not fakeLagTrack.IsPlaying then fakeLagTrack:Play(0.1, 1, speed) end
            fakeLagTrack:AdjustSpeed(speed)
        end)
    end
    if humanoid and humanoid.Parent then
        humanoid.WalkSpeed = 0
        humanoid:Move(Vector3.zero, false)
    end
end)
end -- fake-lag private state

-- Noclip: turn off collision on local character parts, then restore originals.
local function updateNoclip()
    if not settings.Noclip then return end
    if not settings.characterReady() then return end
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if collisionBackup[part] == nil then
                collisionBackup[part] = part.CanCollide
            end
            if part.CanCollide then part.CanCollide = false end
        end
    end
end

-- Sprint: controlled by the Player menu.
local function updateMovement()
    if not settings.characterReady() then return end
    local wantSprint = settings.Sprint
    local wantSpeed = settings.Speed
    if settings.FakeLag then
        if humanoid.WalkSpeed ~= 0 then humanoid.WalkSpeed = 0 end
        settings.LastForcedSpeed = 0
        appliedSpeed = true
    elseif wantSprint or wantSpeed then
        local requested = wantSpeed and settings.SpeedValue or settings.SprintValue
        if wantSprint and wantSpeed then
            requested = math.max(settings.SpeedValue, settings.SprintValue)
        end
        if humanoid.WalkSpeed ~= requested then
            humanoid.WalkSpeed = requested
        end
        appliedSpeed = true
        settings.LastForcedSpeed = requested
    elseif appliedSpeed then
        if originalSpeed and humanoid.WalkSpeed == settings.LastForcedSpeed then
            humanoid.WalkSpeed = originalSpeed
        end
        appliedSpeed = false
        settings.LastForcedSpeed = nil
    end
    if settings.JumpBoost then
        appliedJump = true
        if humanoid.UseJumpPower then
            humanoid.JumpPower = settings.JumpValue
        else
            humanoid.JumpHeight = math.max(7.2, settings.JumpValue / 7)
        end
    elseif appliedJump and originalJumpPower and originalJumpHeight then
        appliedJump = false
        if humanoid.JumpPower ~= originalJumpPower then
            humanoid.JumpPower = originalJumpPower
        end
        if humanoid.JumpHeight ~= originalJumpHeight then
            humanoid.JumpHeight = originalJumpHeight
        end
    end
end

-- Infinite Stamina: module-aware client support. Forsaken may use a different
-- module after updates or enforce stamina on the server. No method is guaranteed.
-- Unlike older builds, this does not create a fake Stamina key on unrelated
-- module tables and will only report success if a real supported field is found.
local restoreStaminaModule, refillStamina
settings.LastStaminaDetails = "Not scanned"
do
    local staminaNames = {"Stamina", "CurrentStamina", "SprintStamina"}
    local sprintModuleCached = nil
    local sprintModuleNode = nil
    local sprintSaved = nil
    local lastModuleLookup = -100
    local lastFallbackScan = -100
    local lastEventFire = -100
    local lastSeenModuleValue = nil
    local scanFailures = 0
    local lastFieldSummary = "none"

    local function findSprintModule()
        local rs = game:GetService("ReplicatedStorage")
        local systems = rs:FindFirstChild("Systems")
        local charFolder = systems and systems:FindFirstChild("Character")
        local gameFolder = charFolder and charFolder:FindFirstChild("Game")
        local candidate = gameFolder and gameFolder:FindFirstChild("Sprinting")
        return candidate and candidate:IsA("ModuleScript") and candidate or nil
    end

    restoreStaminaModule = function()
        if sprintModuleCached and sprintSaved then
            local module = sprintModuleCached
            pcall(function()
                module.StaminaLossDisabled = sprintSaved.lossDisabled
                module.StaminaLoss = sprintSaved.loss
                module.StaminaGain = sprintSaved.gain
            end)
        end
        sprintModuleCached = nil
        sprintModuleNode = nil
        sprintSaved = nil
        lastSeenModuleValue = nil
        lastEventFire = -100
        lastModuleLookup = -100
    end

    local function getModule()
        local now = os.clock()
        if sprintModuleCached and sprintModuleNode and sprintModuleNode.Parent then
            return sprintModuleCached
        end
        if now - lastModuleLookup < 1 then return nil end
        lastModuleLookup = now
        local node = findSprintModule()
        if not node then
            settings.LastStaminaDetails = "Sprinting ModuleScript missing at ReplicatedStorage.Systems.Character.Game.Sprinting"
            return nil
        end
        local ok, module = pcall(require, node)
        if not ok or type(module) ~= "table" then
            scanFailures = scanFailures + 1
            settings.LastStaminaDetails = "ModuleScript cannot be required as a table (attempt " .. scanFailures .. ")"
            return nil
        end
        if module ~= sprintModuleCached then
            restoreStaminaModule()
            sprintModuleCached = module
            sprintModuleNode = node
            sprintSaved = {
                lossDisabled = module.StaminaLossDisabled,
                loss = module.StaminaLoss,
                gain = module.StaminaGain
            }
        end
        return module
    end

    local function maxFor(scope, fallback)
        local maximum = scope:GetAttribute("MaxStamina")
        if type(maximum) ~= "number" or maximum <= 0 then
            maximum = fallback or 100
        end
        return math.clamp(maximum, 1, 1000)
    end

    refillStamina = function(forceScan)
        if not settings.Stamina then
            if sprintModuleCached then restoreStaminaModule() end
            return
        end
        local now = os.clock()
        local found = 0
        local module = getModule()
        if module then
            local max = module.MaxStamina
            if type(max) ~= "number" or max <= 0 then
                max = 100
            end
            max = math.clamp(max, 1, 1000)
            local hadNumericStamina = false
            local before
            for _, field in ipairs(staminaNames) do
                if type(module[field]) == "number" then
                    before = before or module[field]
                    if math.abs(module[field] - max) > 0.001 then
                        pcall(function() module[field] = max end)
                    end
                    hadNumericStamina = true
                    found = found + 1
                end
            end
            -- Some Forsaken versions support disabling drain directly.
            if type(module.StaminaLossDisabled) == "boolean"
                or type(module.StaminaLoss) == "number"
                or hadNumericStamina then
                pcall(function() module.StaminaLossDisabled = true end)
                found = found + 1
            end
            if type(module.StaminaLoss) == "number" then
                pcall(function() module.StaminaLoss = 0 end)
                found = found + 1
            end
            if type(module.StaminaGain) == "number" then
                pcall(function() module.StaminaGain = math.max(module.StaminaGain, 50) end)
            end
            -- Refresh the game UI only when stamina has actually been refilled.
            if hadNumericStamina and before and before < max
                and now - lastEventFire >= 0.25 then
                local changed = module.StaminaChanged
                local ok = pcall(function()
                    if typeof(changed) == "Instance" and changed:IsA("BindableEvent") then
                        changed:Fire()
                    elseif type(changed) == "table" and type(changed.Fire) == "function" then
                        changed:Fire()
                    end
                end)
                if ok then lastEventFire = now end
            end
            lastSeenModuleValue = type(module.Stamina) == "number" and module.Stamina or nil
            if found > 0 then
                lastFieldSummary = "Sprinting table: " .. tostring(found) .. " recognized setting(s)"
            else
                lastFieldSummary = "Sprinting table present but no recognized stamina values"
            end
        end

        -- Fallback scan is deliberately sparse: avoids a descendant traversal
        -- on every render/heartbeat and avoids writing arbitrary new attributes.
        if (found == 0) and (forceScan or now - lastFallbackScan >= 0.6) then
            lastFallbackScan = now
            local scopes = {player}
            if character then table.insert(scopes, character) end
            for _, scope in ipairs(scopes) do
                for _, field in ipairs(staminaNames) do
                    local obj = scope:FindFirstChild(field, true)
                    if obj and (obj:IsA("IntValue") or obj:IsA("NumberValue")) then
                        local maximum = maxFor(obj, maxFor(scope, 100))
                        if pcall(function() obj.Value = maximum end) then
                            found = found + 1
                        end
                    end
                    local value = scope:GetAttribute(field)
                    if type(value) == "number" then
                        local maximum = maxFor(scope, 100)
                        if pcall(function() scope:SetAttribute(field, maximum) end) then
                            found = found + 1
                        end
                    end
                end
            end
            if found > 0 then lastFieldSummary = "Character/player stamina fields found" end
        end
        if found > 0 then
            lastStaminaReport = "Local stamina source updated; game/server acceptance not confirmed"
        else
            lastStaminaReport = "No compatible stamina source found (may be server-controlled)"
        end
        local path = module and "Sprinting module found" or "Sprinting module unavailable"
        settings.LastStaminaDetails = path .. " | " .. lastFieldSummary .. " | " .. lastStaminaReport
    end
end -- stamina support

-- ESP: local Highlight and BillboardGui; does not modify other players.
local function removeESP(target)
    local record = espRecords[target]
    if not record then return end
    if record.highlight then record.highlight:Destroy() end
    if record.billboard then record.billboard:Destroy() end
    espRecords[target] = nil
end

local function syncESP()
    local showAny = settings.ESP or settings.Names or settings.Distance or settings.HealthESP
    if not showAny then
        if next(espRecords) then stopESP() end
        return
    end
    local current = {}
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then
            current[target] = true
            local model = target.Character
            local anchor = model and (model:FindFirstChild("Head")
                or model:FindFirstChild("HumanoidRootPart"))
            local targetHum = model and model:FindFirstChildOfClass("Humanoid")
            if not model or not anchor or not targetHum or targetHum.Health <= 0 then
                removeESP(target)
            else
                local record = espRecords[target]
                if record and record.character ~= model then
                    removeESP(target)
                    record = nil
                end
                if not record then
                    record = {character = model}
                    espRecords[target] = record
                end
                if settings.ESP and not record.highlight then
                    record.highlight = make("Highlight", model, {
                        Name = "SigmaLocalHighlight",
                        Adornee = model,
                        FillColor = Color3.fromRGB(199, 110, 255),
                        OutlineColor = P.light,
                        FillTransparency = 0.65,
                        OutlineTransparency = 0.05,
                        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    })
                elseif not settings.ESP and record.highlight then
                    record.highlight:Destroy()
                    record.highlight = nil
                end
                if (settings.Names or settings.Distance or settings.HealthESP) and not record.billboard then
                    local billboard = make("BillboardGui", mainGui, {
                        Name = "SigmaNameESP",
                        Adornee = anchor,
                        Size = UDim2.fromOffset(190, 36),
                        StudsOffset = Vector3.new(0, 2.8, 0),
                        AlwaysOnTop = true,
                        MaxDistance = 1500
                    })
                    local nameLabel = label(billboard, "", 13, true, P.light)
                    nameLabel.Size = UDim2.fromScale(1, 1)
                    nameLabel.TextXAlignment = Enum.TextXAlignment.Center
                    nameLabel.TextStrokeTransparency = 0.25
                    record.billboard = billboard
                    record.nameLabel = nameLabel
                elseif not (settings.Names or settings.Distance or settings.HealthESP) and record.billboard then
                    record.billboard:Destroy()
                    record.billboard = nil
                    record.nameLabel = nil
                end
                if record.highlight then
                    local distance = rootPart and (rootPart.Position - anchor.Position).Magnitude or 0
                    record.highlight.Enabled = distance <= settings.ESPRange
                    record.highlight.FillTransparency = settings.OnlyOutline and 1
                        or settings.ESPOpacity / 100
                    record.highlight.DepthMode = settings.ESPThroughWalls
                        and Enum.HighlightDepthMode.AlwaysOnTop
                        or Enum.HighlightDepthMode.Occluded
                    local hue = (os.clock() * 0.13) % 1
                    record.highlight.FillColor = settings.RainbowESP
                        and Color3.fromHSV(hue, 0.85, 1)
                        or (settings.TeamColors and target.TeamColor.Color or P.purple)
                    record.highlight.OutlineColor = settings.TeamColors
                        and target.TeamColor.Color or P.light
                end
                if record.nameLabel then
                    local parts = {}
                    if settings.Names then table.insert(parts, target.DisplayName) end
                    local distance = rootPart and (rootPart.Position - anchor.Position).Magnitude or 0
                    if settings.Distance and rootPart then
                        table.insert(parts, tostring(math.floor(distance)) .. " studs")
                    end
                    if settings.HealthESP then
                        table.insert(parts, "HP " .. tostring(math.floor(targetHum.Health))
                            .. "/" .. tostring(math.floor(targetHum.MaxHealth)))
                    end
                    record.nameLabel.Text = table.concat(parts, "  |  ")
                    record.billboard.Enabled = (distance <= settings.ESPRange)
                    record.nameLabel.TextColor3 = settings.TeamColors and target.TeamColor.Color or P.light
                end
            end
        end
    end
    for target in pairs(espRecords) do
        if not current[target] then removeESP(target) end
    end
end

connect(Players.PlayerRemoving, removeESP)
connect(UIS.JumpRequest, function()
    if settings.InfiniteJump and settings.characterReady() then
        pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end)
    end
end)

-- PERFORMANCE: fast collision loop, throttled movement and ESP refresh.
local movementAccum, espAccum, staminaAccum, lightingAccum = 0, 0, 0, 0
connect(RunService.Stepped, updateNoclip)
connect(RunService.Heartbeat, function(dt)
    movementAccum = movementAccum + dt
    espAccum = espAccum + dt
    staminaAccum = staminaAccum + dt
    lightingAccum = lightingAccum + dt
    if movementAccum >= 0.07 then
        movementAccum = 0
        local current = player.Character
        if current ~= character or (current and (not humanoid or humanoid.Parent ~= current
            or not rootPart or rootPart.Parent ~= current)) then
            bindCharacter(current)
        end
        updateMovement()
    end
    if espAccum >= 0.23 then
        espAccum = 0
        syncESP()
    end
    if staminaAccum >= 0.12 then
        staminaAccum = 0
        if settings.Stamina and settings.characterReady() then refillStamina(false) end
    end
    if lightingAccum >= 0.4 then
        lightingAccum = 0
        if settings.Fullbright then
            Lighting.Brightness = 3
            Lighting.ClockTime = settings.NightMode and 0 or 14
            Lighting.Ambient = Color3.new(1, 1, 1)
            Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        elseif settings.NightMode then
            Lighting.ClockTime = 0
        end
        if settings.DisableShadows then
            Lighting.GlobalShadows = false
        end
        if settings.NoFog then
            Lighting.FogStart = 0
            Lighting.FogEnd = 1000000
        end
        local camera = workspace.CurrentCamera
        if camera and settings.WideFOV then
            camera.FieldOfView = settings.FOVValue
        end
    end
end)

cleanupFeatures = function()
    settings.Stamina = false
    restoreStaminaModule()
    settings.FakeLag = false
    stopFakeLag()
    restoreCollision()
    restoreMovement()
    stopESP()
    restoreLighting()
    local camera = workspace.CurrentCamera
    if camera then camera.FieldOfView = originalFOV end
    pcall(extraCleanup)
end

-- ===========================================================================
-- RELEASE 3.0: EXTENDED LOCAL FEATURES, MOBILE HUD AND INTERACTIVE ACTIONS
-- ===========================================================================

local toastFrame = make("Frame", launcherGui, {
    Name = "SigmaToast",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, -80),
    Size = UDim2.fromOffset(280, 53),
    BackgroundColor3 = P.card2,
    Visible = false
})
rounded(toastFrame, 24)
outline(toastFrame, P.purple, 1.1, 0.15)
local toastLabel = label(toastFrame, "", 12, true, P.white)
toastLabel.TextXAlignment = Enum.TextXAlignment.Center
toastLabel.Size = UDim2.fromScale(1, 1)
local toastSerial = 0
local function notify(message)
    if not settings.ShowToasts then return end
    toastSerial = toastSerial + 1
    local id = toastSerial
    toastLabel.Text = settings.readable(tostring(message))
    toastFrame.Visible = true
    toastFrame.Position = UDim2.new(0.5, 0, 0, -80)
    tween(toastFrame, 0.34, {
        Position = UDim2.new(0.5, 0, 0, 16)
    }, Enum.EasingStyle.Back)
    task.delay(2.1, function()
        if id ~= toastSerial or not toastFrame.Parent then return end
        local t = tween(toastFrame, 0.27, {
            Position = UDim2.new(0.5, 0, 0, -80)
        })
        if t then t.Completed:Wait() end
        if id == toastSerial and toastFrame.Parent then
            toastFrame.Visible = false
        end
    end)
end

-- LOCAL CAMERA CONTROLS
local originalCameraMode = player.CameraMode
local originalMinZoom = player.CameraMinZoomDistance
local originalMaxZoom = player.CameraMaxZoomDistance
local originalAutoRotate = true
local originalCameraOffset = Vector3.new(0, 0, 0)
local spectateIndex = 0
local spectateTarget = nil
local currentCamera = workspace.CurrentCamera
local function getHumanoid()
    return humanoid and humanoid.Parent and humanoid or nil
end
local function resetSpectate()
    spectateTarget = nil
    local cam = workspace.CurrentCamera
    if cam and getHumanoid() then
        cam.CameraSubject = humanoid
    end
end
local function spectate(step)
    local targets = {}
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player and other.Character then
            local h = other.Character:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 then table.insert(targets, other) end
        end
    end
    table.sort(targets, function(a,b) return a.Name < b.Name end)
    if #targets == 0 then
        notify("No players to spectate")
        resetSpectate()
        return
    end
    spectateIndex = ((spectateIndex + step - 1) % #targets) + 1
    spectateTarget = targets[spectateIndex]
    local h = spectateTarget.Character:FindFirstChildOfClass("Humanoid")
    local cam = workspace.CurrentCamera
    if cam then cam.CameraSubject = h end
    notify("Spectating " .. spectateTarget.DisplayName)
end
local function restoreCameraSettings()
    player.CameraMode = originalCameraMode
    player.CameraMinZoomDistance = originalMinZoom
    player.CameraMaxZoomDistance = originalMaxZoom
    local cam = workspace.CurrentCamera
    if cam then
        cam.FieldOfView = originalFOV
        if getHumanoid() then cam.CameraSubject = humanoid end
    end
    if getHumanoid() then
        humanoid.CameraOffset = originalCameraOffset
        humanoid.AutoRotate = originalAutoRotate
    end
    spectateTarget = nil
end

local function captureCharacterExtras()
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then
        originalCameraOffset = h.CameraOffset
        originalAutoRotate = h.AutoRotate
    end
end
captureCharacterExtras()
connect(player.CharacterAdded, function(ch)
    task.defer(function()
        local h = ch:WaitForChild("Humanoid", 8)
        local rp = ch:WaitForChild("HumanoidRootPart", 8)
        if player.Character ~= ch or not h or not rp or not ch.Parent then return end
        bindCharacter(ch)
        originalCameraOffset = h.CameraOffset
        originalAutoRotate = h.AutoRotate
        if spectateTarget == nil and workspace.CurrentCamera then
            workspace.CurrentCamera.CameraSubject = h
        end
    end)
end)

-- LOCAL GRAPHICS: own postprocessing, do not edit existing effects.
local correction = make("ColorCorrectionEffect", Lighting, {
    Name = "SigmaV2ColorCorrection",
    Enabled = false
})
local bloom = make("BloomEffect", Lighting, {
    Name = "SigmaV2Bloom", Enabled = false,
    Intensity = 1, Threshold = 1.1, Size = 24
})
local blur = make("BlurEffect", Lighting, {
    Name = "SigmaV2Blur", Enabled = false,
    Size = 8
})
local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
local oldCloudCover = clouds and clouds.Cover or nil
local oldCloudDensity = clouds and clouds.Density or nil
local selfHighlight = nil
local function updateSelfHighlight()
    local model = player.Character
    if not settings.SelfHighlight or not model then
        if selfHighlight then selfHighlight:Destroy(); selfHighlight = nil end
        return
    end
    if not selfHighlight or selfHighlight.Parent ~= model then
        if selfHighlight then selfHighlight:Destroy() end
        selfHighlight = make("Highlight", model, {
            Name = "SigmaLocalSelfHighlight",
            Adornee = model,
            FillColor = P.purple,
            OutlineColor = P.light,
            FillTransparency = 0.7,
            DepthMode = Enum.HighlightDepthMode.Occluded
        })
    end
    selfHighlight.FillColor = settings.RainbowESP and
        Color3.fromHSV((os.clock() * .12) % 1, .85, 1) or P.purple
end
local function restoreWorldExtras()
    correction.Enabled = false
    bloom.Enabled = false
    blur.Enabled = false
    if clouds and clouds.Parent then
        if oldCloudCover ~= nil then clouds.Cover = oldCloudCover end
        if oldCloudDensity ~= nil then clouds.Density = oldCloudDensity end
    end
    Lighting.GlobalShadows = originalLighting.GlobalShadows
    Lighting.ClockTime = originalLighting.ClockTime
    Lighting.ExposureCompensation = originalLighting.ExposureCompensation
end
local function applyWorldExtras()
    correction.Enabled = settings.HighSaturation or settings.HighContrast
        or settings.NightVision
    correction.Saturation = settings.HighSaturation
        and settings.SaturationValue / 100 or 0
    correction.Contrast = settings.HighContrast
        and settings.ContrastValue / 100 or 0
    correction.TintColor = settings.NightVision
        and Color3.fromRGB(135, 255, 168) or Color3.new(1,1,1)
    correction.Brightness = settings.NightVision and .13 or 0
    bloom.Enabled = settings.BloomEffect
    bloom.Intensity = settings.BloomValue / 10
    blur.Enabled = settings.BlurEffect
    blur.Size = settings.BlurValue
    if settings.ColorCycle then
        local color = Color3.fromHSV((os.clock() * .05) % 1, .45, 1)
        Lighting.Ambient = color
    end
    if settings.RemoveClouds and clouds and clouds.Parent then
        clouds.Cover = 0
        clouds.Density = 0
    end
end

-- AUDIO CONTROLS: changes local Sound.Volume, reversible when disabled.
local audioOriginal = {}
local function restoreAudio()
    for sound, volume in pairs(audioOriginal) do
        if sound and sound.Parent then
            pcall(function() sound.Volume = volume end)
        end
        audioOriginal[sound] = nil
    end
end
local function isMusic(sound)
    local name = sound.Name:lower()
    return name:find("music", 1, true) ~= nil
        or name:find("theme", 1, true) ~= nil
        or name:find("bgm", 1, true) ~= nil
        or name:find("soundtrack", 1, true) ~= nil
end
local function applyAudio()
    local volumeFactor = settings.VolumePercent / 100
    local needsAudio = settings.MuteAll or settings.QuietMode
        or settings.MuteMusic or settings.VolumePercent ~= 100
    if not needsAudio then
        if next(audioOriginal) then restoreAudio() end
        return
    end
    for _, container in ipairs({workspace, game:GetService("SoundService"), playerGui}) do
        for _, sound in ipairs(container:GetDescendants()) do
            if sound:IsA("Sound") then
                if audioOriginal[sound] == nil then
                    audioOriginal[sound] = sound.Volume
                end
                local v = audioOriginal[sound] * volumeFactor
                if settings.QuietMode then v = v * .25 end
                if settings.MuteAll or
                    (settings.MuteMusic and isMusic(sound)) then
                    v = 0
                end
                if math.abs(sound.Volume - v) > .001 then
                    pcall(function() sound.Volume = v end)
                end
            end
        end
    end
end

-- HUD: compact, draggable UI survives minimize and works independently.
local hudBox = make("Frame", launcherGui, {
    Name = "SigmaStatsHUD",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -12, 0, 18),
    Size = UDim2.fromOffset(204, 165),
    BackgroundColor3 = P.bg,
    BackgroundTransparency = 0.13,
    Visible = false
})
rounded(hudBox, 20)
outline(hudBox, P.dark, 1, 0.25)
local hudTitle = label(hudBox, "Σ  LIVE STATUS", 13, true, P.light)
hudTitle.Position = UDim2.fromOffset(14, 10)
hudTitle.Size = UDim2.new(1, -25, 0, 24)
local hudBody = label(hudBox, "", 12, false, P.white)
hudBody.Position = UDim2.fromOffset(14, 38)
hudBody.Size = UDim2.new(1, -24, 1, -48)
hudBody.TextYAlignment = Enum.TextYAlignment.Top
hudBody.TextWrapped = false
local hudScaleObj = make("UIScale", hudBox, {Scale = 1})
local crosshair = label(launcherGui, "+", 32, true, P.light)
crosshair.Name = "SigmaCrosshair"
crosshair.AnchorPoint = Vector2.new(.5,.5)
crosshair.Position = UDim2.fromScale(.5,.5)
crosshair.Size = UDim2.fromOffset(50,50)
crosshair.TextXAlignment = Enum.TextXAlignment.Center
crosshair.Visible = false
crosshair.TextStrokeTransparency = .45

local fpsSmoothed = 60
connect(RunService.RenderStepped, function(dt)
    if dt > 0 then
        local instantaneous = math.clamp(1/dt, 1, 240)
        fpsSmoothed = fpsSmoothed * .91 + instantaneous * .09
    end
end)
local function updateHUD()
    local lines = {}
    local h = getHumanoid()
    local root = rootPart and rootPart.Parent and rootPart
    if settings.FPSHUD then
        table.insert(lines, "FPS: " .. math.floor(fpsSmoothed+.5))
    end
    if settings.SpeedHUD and root then
        local v = root.AssemblyLinearVelocity
        table.insert(lines, "Speed: " .. math.floor(Vector3.new(v.X,0,v.Z).Magnitude+.5) .. " studs/s")
    end
    if settings.CoordinatesHUD and root then
        local p = root.Position
        table.insert(lines, string.format("XYZ: %d  %d  %d",
            math.floor(p.X), math.floor(p.Y), math.floor(p.Z)))
    end
    if settings.HealthHUD and h then
        table.insert(lines, string.format("Health: %d/%d",
            math.floor(h.Health), math.floor(h.MaxHealth)))
    end
    if settings.PlayerHUD then
        table.insert(lines, "Players: " .. #Players:GetPlayers())
    end
    if settings.ClockHUD then
        table.insert(lines, "Game clock: " .. string.format("%.1f", Lighting.ClockTime))
    end
    hudBox.Visible = #lines > 0
    hudBody.Text = table.concat(lines, "\n")
    hudBox.Size = UDim2.fromOffset(220, math.max(62, 50 + #lines * 23))
    hudScaleObj.Scale = settings.HUDScale/100
    crosshair.Visible = settings.Crosshair
end

-- CURRENT THEME ACCENT: updates accent references and visible elements.
local themes = {
    {name="Neutral",color=Color3.fromRGB(150,155,164)},
    {name="Violet",color=Color3.fromRGB(173,91,255)},
    {name="Cyan",color=Color3.fromRGB(48,211,255)},
    {name="Rose",color=Color3.fromRGB(255,105,174)},
    {name="Emerald",color=Color3.fromRGB(76,230,172)},
    {name="Gold",color=Color3.fromRGB(255,196,86)}
}
local themeIndex = 1
local function applyTheme(index)
    themeIndex=math.clamp(math.floor(tonumber(index) or 1),1,#themes)
    local chosen=themes[themeIndex]
    local oldAccent,oldLight,oldDark=P.purple,P.light,P.dark
    P.purple=chosen.color
    P.light=chosen.color:Lerp(Color3.new(1,1,1),.3)
    P.dark=chosen.color:Lerp(P.bg,.75)
    for _,root in ipairs({mainGui,launcherGui}) do
        for _,obj in ipairs(root:GetDescendants()) do
            local properties={}
            if obj:IsA("GuiObject") then table.insert(properties,"BackgroundColor3") end
            if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then table.insert(properties,"TextColor3") end
            if obj:IsA("UIStroke") then table.insert(properties,"Color") end
            if obj:IsA("ScrollingFrame") then table.insert(properties,"ScrollBarImageColor3") end
            for _,key in ipairs(properties) do
                if obj[key]==oldAccent then obj[key]=P.purple
                elseif obj[key]==oldLight then obj[key]=P.light
                elseif obj[key]==oldDark then obj[key]=P.dark end
            end
        end
    end
    if settings.UIRefs.brand then settings.UIRefs.brand.TextColor3=P.purple end
    if settings.UIRefs.ringGradient then settings.UIRefs.ringGradient.Color=ColorSequence.new(P.purple,P.light) end
    notify("Theme: "..chosen.name)
end
local function nextTheme() applyTheme(themeIndex % #themes + 1) end

-- Apply repeating LOCAL features at a measured cadence (avoid a per-frame GUI rebuild).
local extraAccum, hudAccum, soundAccum = 0, 0, 0
local jumpAccum = 0
connect(RunService.Heartbeat, function(dt)
    extraAccum = extraAccum + dt
    hudAccum = hudAccum + dt
    soundAccum = soundAccum + dt
    jumpAccum = jumpAccum + dt
    if extraAccum >= .28 then
        extraAccum = 0
        local h = getHumanoid()
        if h then
            if settings.NoSit and h.Sit then h.Sit = false end
            h.AutoRotate = settings.AutoRotate and originalAutoRotate or false
            h.CameraOffset = settings.CameraOffset and
                Vector3.new(settings.CameraOffsetX,0,0) or originalCameraOffset
            if settings.AutoJump and jumpAccum >= .85
                and h.MoveDirection.Magnitude > .05
                and h.FloorMaterial ~= Enum.Material.Air then
                jumpAccum = 0
                h.Jump = true
            end
        end
        if settings.FirstPerson then
            player.CameraMode = Enum.CameraMode.LockFirstPerson
        elseif player.CameraMode ~= originalCameraMode then
            player.CameraMode = originalCameraMode
        end
        if settings.UnlockZoom then
            player.CameraMinZoomDistance = .5
            player.CameraMaxZoomDistance = settings.ZoomMax
        elseif player.CameraMaxZoomDistance ~= originalMaxZoom then
            player.CameraMinZoomDistance = originalMinZoom
            player.CameraMaxZoomDistance = originalMaxZoom
        end
        updateSelfHighlight()
        applyWorldExtras()
        if spectateTarget and (not spectateTarget.Character
            or not spectateTarget.Character:FindFirstChildOfClass("Humanoid")) then
            resetSpectate()
        end
    end
    if hudAccum >= .35 then
        hudAccum = 0
        updateHUD()
    end
    if soundAccum >= 1.1 then
        soundAccum = 0
        applyAudio()
    end
end)

extraCleanup = function()
    restoreCameraSettings()
    restoreWorldExtras()
    restoreAudio()
    if selfHighlight then selfHighlight:Destroy(); selfHighlight = nil end
    if correction.Parent then correction:Destroy() end
    if bloom.Parent then bloom:Destroy() end
    if blur.Parent then blur:Destroy() end
end

-- ===========================================================================
-- Killer markers only. Automatic block and punch removed in V1.05.
-- ===========================================================================
local Combat = {}
do
local killerRecords = {}
local killerPollTimer = 0
local function normalizedName(value)
    return tostring(value or ""):lower():gsub("[^a-z0-9]", "")
end

-- Forsaken commonly uses workspace.Players.Killers for the active round.
-- Team / Role fallback supports basic Roblox test places.
local function findActiveKillers()
    local models, used = {}, {}
    local container = workspace:FindFirstChild("Players")
    local folder = container and container:FindFirstChild("Killers")
    if folder then
        for _, obj in ipairs(folder:GetChildren()) do
            if obj:IsA("Model") and obj ~= player.Character then
                models[#models+1] = obj
                used[obj] = true
            end
        end
    else
        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= player and other.Character then
                local role = other:GetAttribute("Role")
                    or other.Character:GetAttribute("Role")
                    or (other.Team and other.Team.Name)
                if normalizedName(role):find("killer", 1, true)
                    and not used[other.Character] then
                    models[#models+1] = other.Character
                    used[other.Character] = true
                end
            end
        end
    end
    return models
end

local function destroyKillerRecord(model)
    local record = killerRecords[model]
    if not record then return end
    for _, obj in pairs({record.aura, record.range, record.label}) do
        if obj then obj:Destroy() end
    end
    killerRecords[model] = nil
end

local function clearAllKillerRecords()
    for model in pairs(killerRecords) do destroyKillerRecord(model) end
end

local function updateKillers()
    local visual = settings.KillerHitbox or settings.KillerAura or settings.KillerLabel
    if not visual then
        if next(killerRecords) then clearAllKillerRecords() end
        return
    end

    local active = {}
    for _, model in ipairs(findActiveKillers()) do
        local root = model:FindFirstChild("HumanoidRootPart")
        local hum = model:FindFirstChildOfClass("Humanoid")
        if root and hum and hum.Health > 0 then
            active[model] = true
            local record = killerRecords[model]
            if not record then
                record = {}
                killerRecords[model] = record
            end

            if settings.KillerAura then
                if not record.aura then
                    record.aura = make("Highlight", mainGui, {
                        Name = "SigmaKillerAura", Adornee = model,
                        FillColor = Color3.fromRGB(255, 52, 83),
                        OutlineColor = Color3.fromRGB(255, 204, 48),
                        FillTransparency = .67,
                        OutlineTransparency = 0,
                        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    })
                end
            elseif record.aura then
                record.aura:Destroy()
                record.aura = nil
            end

            if settings.KillerHitbox then
                if not record.range then
                    record.range = make("SphereHandleAdornment", mainGui, {
                        Name = "SigmaKillerThreatRadius",
                        Adornee = root,
                        AlwaysOnTop = true,
                        Color3 = Color3.fromRGB(255, 100, 45),
                        Transparency = .78,
                        Radius = settings.KillerRadius
                    })
                end
                record.range.Radius = settings.KillerRadius
                record.range.Transparency = settings.KillerMarkerOpacity / 100
            elseif record.range then
                record.range:Destroy()
                record.range = nil
            end

            if settings.KillerLabel then
                if not record.label then
                    local billboard = make("BillboardGui", mainGui, {
                        Name = "SigmaKillerTag", Adornee = root,
                        AlwaysOnTop = true, MaxDistance = 1500,
                        Size = UDim2.fromOffset(190, 43),
                        StudsOffsetWorldSpace = Vector3.new(0, 4.0, 0)
                    })
                    local title = label(billboard, "", 16, true,
                        Color3.fromRGB(255, 120, 85))
                    title.Size = UDim2.fromScale(1, 1)
                    title.TextXAlignment = Enum.TextXAlignment.Center
                    title.TextStrokeTransparency = .15
                    record.label = billboard
                    record.labelText = title
                end
                local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                local studs = myRoot and math.floor((root.Position - myRoot.Position).Magnitude) or nil
                record.labelText.Text = "KILLER" .. (studs and (" - " .. studs .. " STUDS") or "")
            elseif record.label then
                record.label:Destroy()
                record.label = nil
                record.labelText = nil
            end
        end
    end
    for model in pairs(killerRecords) do
        if not active[model] then destroyKillerRecord(model) end
    end
end

connect(RunService.Heartbeat, function(dt)
    killerPollTimer = killerPollTimer + dt
    if killerPollTimer >= .12 then
        killerPollTimer = 0
        updateKillers()
    end
end)

-- Incorporate combat cleanup into existing safe Unload pipeline.
local oldExtraCleanup = extraCleanup
extraCleanup = function()
    clearAllKillerRecords()
    oldExtraCleanup()
end

local function resetCombat()
    for _, key in ipairs({"KillerHitbox", "KillerAura", "KillerLabel"}) do
        settings[key] = false
        if toggleRefresh[key] then toggleRefresh[key]() end
    end
    clearAllKillerRecords()
end

Combat.updateKillers = updateKillers
Combat.clearAllKillerRecords = clearAllKillerRecords
Combat.findActiveKillers = findActiveKillers
Combat.resetCombat = resetCombat
end

local function resetAllExtras()
    for _, key in ipairs({
        "AutoJump", "NoSit", "HealthESP", "TeamColors", "OnlyOutline",
        "RainbowESP", "SelfHighlight", "FirstPerson", "UnlockZoom",
        "CameraOffset", "NightMode", "DisableShadows", "HighSaturation",
        "HighContrast", "BloomEffect", "BlurEffect", "NightVision",
        "ColorCycle", "RemoveClouds", "FPSHUD", "SpeedHUD",
        "CoordinatesHUD", "PlayerHUD", "ClockHUD", "HealthHUD",
        "Crosshair", "MuteAll", "QuietMode", "MuteMusic"
    }) do
        settings[key] = false
        if toggleRefresh[key] then toggleRefresh[key]() end
    end
    settings.ESPThroughWalls = true
    settings.AutoRotate = true
    settings.HUDScale = 100
    if sliderRefresh["HUD size"] then sliderRefresh["HUD size"](100) end
    if toggleRefresh.ESPThroughWalls then toggleRefresh.ESPThroughWalls() end
    if toggleRefresh.AutoRotate then toggleRefresh.AutoRotate() end
    settings.VolumePercent = 100
    if sliderRefresh["Volume percent"] then
        sliderRefresh["Volume percent"](100)
    end
    restoreAudio()
    restoreCameraSettings()
    restoreWorldExtras()
    updateSelfHighlight()
    updateHUD()
end


-- ===========================================================================
-- RELEASE 3.0 PAGES: ALL CONTROLS HAVE A CLIENT-SIDE CALLBACK / EFFECT
-- ===========================================================================
local function setToggle(key, value)
    settings[key] = value
    if toggleRefresh[key] then toggleRefresh[key]() end
    if Bindings.autoSave then Bindings.autoSave() end
end
local function resetEverything()
    if settings.quickTools then settings.quickTools.stop() end
    if settings.restorePerformance then pcall(settings.restorePerformance) end
    for _, key in ipairs({
        "Sprint", "Speed", "Noclip", "JumpBoost", "InfiniteJump",
        "Stamina", "ESP", "Names", "Distance", "Fullbright",
        "NoFog", "WideFOV", "FakeLag"
    }) do
        setToggle(key, false)
    end
    stopFakeLag()
    restoreStaminaModule()
    restoreCollision()
    restoreMovement()
    stopESP()
    restoreLighting()
    resetAllExtras()
    Combat.resetCombat()
    notify("Local settings reset")
end

-- HOME
card(home, "Overview", "Version 1.06 | Made by xbolitas.")
addAction(home,"Quick Tools","FPS, ping, timers, reflex test and notes",function()
    if settings.quickTools then settings.quickTools.toggle() else Bindings.openTools("stats") end
end)
card(home,"QUICK NAVIGATION","Search across all sections, use Next to jump to matching tabs, and Pin to keep your favorite tabs at the top.")
card(home, "◉  PLAYER TOOLS", "Simple Player page for sprint and stamina; extras in Player Extras.")
card(home, "◇  VISUAL TOOLS", "Player highlights, names, health, team colors and range filters.")
card(home, "⚔  KILLER COMBAT", "Killer marker controls are in Combat.")
card(home, "◈  CAMERA + WORLD", "FOV, spectating, zoom, lighting and effects.")
card(home, "▤  HUD + AUDIO", "Live FPS, position, speed, health, player count and local audio.")
card(home, "ⓘ  HOW IT WORKS", "Client-only controls: a game server can override movement and stamina.")
addAction(home, "Show controls", "Test the animated notification", function()
    notify("SigmaSaken V2 is ready")
end)
addAction(home, "Reset all local effects", "Restore the movement, camera and world", resetEverything)
-- Forsaken update status: server builds and public publication times are separate.
-- Do not infer compatibility from a date, and never execute downloaded metadata.
do
    local universe, rootPlace = 6331902150, 18687417158
    local api = "https://games.roblox.com/v1/games?universeIds=6331902150"
    local verified = "2026-12-31T06:51:58.211Z" -- Roblox Games API snapshot
    local http = game:GetService("HttpService")
    local place = game.PlaceId
    local version = game.PlaceVersion
    local isForsaken = game.GameId == universe or place == rootPlace
    local file = "SigmaSakenV2_ForsakenVersion.json"
    local storageKey = "SigmaSakenV2LocalVersions"
    local warning, previous, highest, state, localOnly
    local checking = false
    local function positive(n)
        return type(n)=="number" and n>0 and n<1e12 and n==math.floor(n)
    end
    local function valid(record)
        return type(record)=="table" and record.place==place and positive(record.last)
            and positive(record.max) and record.max>=record.last
    end
    if not isForsaken then
        state="Not a Forsaken server"
    elseif not positive(version) or not positive(place) then
        state="Server build unavailable"
    else
        local key=tostring(place)
        local cache=settings.SigmaEnv[storageKey]
        if type(cache)~="table" then cache={} end
        local old=cache[key]
        if not valid(old) and type(readfile)=="function" then
            local ok,data=pcall(function() return http:JSONDecode(readfile(file)) end)
            if ok and valid(data) then old=data end
        end
        if valid(old) then previous,highest=old.last,old.max end
        if not previous then
            state="First check"
        elseif version>highest then
            state="New build (was "..highest..")"
            warning="Forsaken: new build "..version.." (was "..highest.."). Not tested."
        elseif version<highest then
            state="Older server (seen "..highest..")"
            if version~=previous then warning="Older server: "..version..". Seen: "..highest end
        elseif previous~=version then
            state="Back to build "..version
        else
            state="Same build"
        end
        highest=math.max(version,highest or version)
        local record={place=place,last=version,max=highest}
        cache[key]=record
        settings.SigmaEnv[storageKey]=cache
        localOnly=true
        if type(readfile)=="function" and type(writefile)=="function" then
            local ok,saved=pcall(function()
                local bytes=http:JSONEncode(record)
                if not valid(old) or previous~=version then writefile(file,bytes) end
                local stored=http:JSONDecode(readfile(file))
                return valid(stored) and stored.last==version and stored.max==highest
            end)
            localOnly=not ok or not saved
        end
        if localOnly then state=state.." (session only)" end
    end
    local function announce(title,message)
        if not mainGui.Parent then return end
        local window=settings.RayfieldWindow
        if window and pcall(function() window:Notify({title=title,content=message,duration=6}) end) then return end
        notify(message)
    end
    local function publishedLabel()
        return verified:sub(1,10).." "..verified:sub(12,16).." UTC"
    end
    local function parsePublication(raw)
        if type(raw)~="string" or #raw>65536 then return end
        local body=http:JSONDecode(raw)
        local item=body.data[1]
        if item.id~=universe or item.rootPlaceId~=rootPlace or type(item.updated)~="string" then return end
        local date=item.updated
        if not date:match("^%d%d%d%d%-%d%d%-%d%dT%d%d:%d%d:%d%d%.?%d*Z$") or #date>31 then return end
        if not DateTime.fromIsoDate(date) then return end
        if date:sub(1,19)<verified:sub(1,19) then return end
        return date
    end
    local function checkPublication()
        if checking then return end
        checking=true
        task.spawn(function()
            local ok,date=pcall(function()
                return parsePublication(game:HttpGet(api))
            end)
            checking=false
            if not mainGui.Parent then return end
            if not ok or not date then
                announce("Roblox unavailable","Last verified: "..publishedLabel())
                return
            end
            local changed=date:sub(1,19)>verified:sub(1,19)
            verified=date
            announce(changed and "New publication" or "Roblox publication",
                publishedLabel().." | Server compatibility untested")
        end)
    end
    local short=highest and ("Build "..version.." | "..state) or state
    card(home,"Forsaken | Server",short..". Compatibility untested.")
    addAction(home,"Check Roblox updates","Release snapshot: "..publishedLabel()..". Tap to refresh.",checkPublication)
    addAction(home,"Compatibility report","Server build, camera and character status",function()
        local c=player.Character
        local h=c and c:FindFirstChildOfClass("Humanoid")
        local cam=workspace.CurrentCamera
        local status=h and (h.Health>0 and "Alive" or "Respawning") or "Waiting for character"
        local report=short.." | "..status.." | Camera: "..(cam and "ready" or "waiting")
        print("[SigmaSaken V2 1.06] "..report.." | Place: "..tostring(place)
            .." | Published: "..publishedLabel().." | Compatibility untested")
        announce("Server status",report)
    end)
    function Bindings.announceVersion()
        if warning then announce("Forsaken",warning); warning=nil end
    end
end

-- PLAYER
card(playerPage, "◉  PLAYER", "Simple controls: sprint speed and stamina. Server restrictions may override changes.")
addToggle(playerPage, "Player Sprint Speed", "Turn sprint speed on or off", "Sprint")
addSlider(playerPage, "Sprint Speed", 18, 60, 26, function(v) settings.SprintValue = v end)
addToggle(playerPage, "Infinite Stamina", "Try to keep stamina full (Forsaken may override it)", "Stamina", function(on)
    if on then refillStamina(true) else restoreStaminaModule() end
    notify("Stamina: "..(on and lastStaminaReport or "Disabled"))
end)
-- All older movement features remain available, but no longer crowd Player.
card(pages["Player Extras"], "✦  PLAYER EXTRAS", "Advanced movement, jumping and diagnostics.")
addToggle(pages["Player Extras"], "Speed Boost", "Set local walking speed", "Speed")
addSlider(pages["Player Extras"], "Speed value", 16, 85, 36, function(v) settings.SpeedValue = v end)
addToggle(pages["Player Extras"], "Noclip", "Disable local character collisions", "Noclip", function(on)
    if not on then restoreCollision() end
end)
addToggle(pages["Player Extras"], "Jump Boost", "Increase your local jump power", "JumpBoost")
addSlider(pages["Player Extras"], "Jump power", 50, 140, 75, function(v) settings.JumpValue = v end)
addToggle(pages["Player Extras"], "Infinite Jump", "Request another jump while airborne", "InfiniteJump")
addToggle(pages["Player Extras"], "Auto Jump", "Jump repeatedly while moving on ground", "AutoJump")
addToggle(pages["Player Extras"], "No Sit", "Automatically stand when seated", "NoSit")
addToggle(pages["Player Extras"], "Auto Rotate", "Turn your character towards movement", "AutoRotate", function(on)
    if getHumanoid() then humanoid.AutoRotate = on end
end)
addAction(pages["Player Extras"], "Stamina diagnostic", "Show local stamina diagnostic details", function()
    local alreadyEnabled = settings.Stamina
    if not alreadyEnabled then
        notify("Turn on Infinite Stamina first, then run diagnostic")
    else
        refillStamina(true)
        notify(settings.LastStaminaDetails)
        warn("SigmaSaken stamina diagnostic: "..settings.LastStaminaDetails)
    end
end)
card(pages["Player Extras"], "⚡  FAKE LAG • RUN IN PLACE", "Run animation while staying still. This is visual only, NOT actual network lag.")
addToggle(pages["Player Extras"], "Fake Lag • Run in Place", "Animate running while staying in one spot", "FakeLag", function(on)
    if on then startFakeLag() else stopFakeLag() end
    notify(on and ("Fake Lag: " .. fakeLagReport) or "Fake Lag disabled")
end)
addToggle(pages["Player Extras"], "Fake Lag Stutter", "Periodically pause frames of the running animation", "FakeLagStutter")
addSlider(pages["Player Extras"], "Fake Lag animation speed", 5, 30, 16, function(v)
    settings.FakeLagAnimSpeed = v
end)
addAction(pages["Player Extras"], "Fake Lag status", "Check whether a run animation was loaded", function()
    notify("Fake Lag: " .. fakeLagReport)
end)
addAction(pages["Player Extras"], "Stop Fake Lag", "Resume standard movement and idle animation", function()
    setToggle("FakeLag", false)
    stopFakeLag()
    notify("Fake Lag stopped")
end)
addAction(pages["Player Extras"], "Jump now", "Trigger a local Humanoid jump", function()
    if getHumanoid() then
        humanoid.Jump = true
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)
addAction(pages["Player Extras"], "Turn noclip ON/OFF", "Instantly switch the collision setting", function()
    setToggle("Noclip", not settings.Noclip)
    if not settings.Noclip then restoreCollision() end
    notify("Noclip: " .. tostring(settings.Noclip))
end)
addAction(pages["Player Extras"], "Reset movement", "Restore original speed, jump and collisions", function()
    for _, key in ipairs({"Sprint", "Speed", "Noclip", "JumpBoost", "InfiniteJump", "AutoJump", "NoSit", "Stamina"}) do
        setToggle(key, false)
    end
    setToggle("FakeLag", false)
    stopFakeLag()
    restoreMovement()
    restoreCollision()
    notify("Movement reset")
end)

-- COMBAT / KILLER
card(combatPage, "⚔  KILLER RADAR", "Highlights the active killer(s) detected in Workspace.Players.Killers.")
addToggle(combatPage, "Killer Aura", "Red highlight with a golden border", "KillerAura", Combat.updateKillers)
addToggle(combatPage, "Killer Hitbox Marker", "Orange sphere showing APPROXIMATE threat range", "KillerHitbox", Combat.updateKillers)
addSlider(combatPage, "Killer marker radius", 3, 20, 7, function(v)
    settings.KillerRadius = v
    Combat.updateKillers()
end)
addSlider(combatPage, "Killer marker transparency", 35, 95, 78, function(v)
    settings.KillerMarkerOpacity = v
    Combat.updateKillers()
end)
addToggle(combatPage, "Killer Warning Label", "Show KILLER and distance over the target", "KillerLabel", Combat.updateKillers)
addAction(combatPage, "Refresh Killer Markers", "Rebuild local overlays", function()
    Combat.clearAllKillerRecords()
    Combat.updateKillers()
    notify("Killer scan refreshed")
end)
addAction(combatPage, "Disable all Combat", "Remove killer markers", function()
    Combat.resetCombat()
    notify("Combat options disabled")
end)
-- VISUALS
card(visuals, "◇  PLAYER OVERLAYS", "Rendered on your device; does not change other players.")
addToggle(visuals, "Player ESP", "Highlight other player characters", "ESP", syncESP)
addToggle(visuals, "Name ESP", "Display player display names", "Names", syncESP)
addToggle(visuals, "Distance ESP", "Show character distance in studs", "Distance", syncESP)
addToggle(visuals, "Health ESP", "Show local Humanoid health text", "HealthESP", syncESP)
addToggle(visuals, "Team Colors", "Use each player's TeamColor for highlight", "TeamColors", syncESP)
addToggle(visuals, "Only Outline", "Hide ESP fill and keep character outline", "OnlyOutline", syncESP)
addToggle(visuals, "ESP Through Walls", "Use AlwaysOnTop rather than Occluded", "ESPThroughWalls", syncESP)
addToggle(visuals, "Rainbow ESP", "Slowly cycle the ESP highlight color", "RainbowESP", syncESP)
addToggle(visuals, "Self Highlight", "Highlight your own character locally", "SelfHighlight", updateSelfHighlight)
addSlider(visuals, "ESP max range", 50, 1500, 600, function(v) settings.ESPRange = v end)
addSlider(visuals, "ESP fill transparency", 0, 100, 65, function(v) settings.ESPOpacity = v end)
addAction(visuals, "Refresh player overlays", "Rebuild all local ESP elements", function()
    stopESP()
    syncESP()
    notify("ESP refreshed")
end)
addAction(visuals, "Clear player overlays", "Disable all highlights and labels", function()
    for _, key in ipairs({"ESP","Names","Distance","HealthESP","SelfHighlight"}) do
        setToggle(key, false)
    end
    stopESP()
    updateSelfHighlight()
    notify("Overlays cleared")
end)

-- CAMERA
card(cameraPage, "◈  CAMERA CONTROLS", "Modify your local Roblox camera.")
addToggle(cameraPage, "Custom FOV", "Set the camera's FieldOfView", "WideFOV", function(on)
    if not on and workspace.CurrentCamera then
        workspace.CurrentCamera.FieldOfView = originalFOV
    end
end)
addSlider(cameraPage, "Field of view", 45, 120, 90, function(v) settings.FOVValue = v end)
addToggle(cameraPage, "First Person", "Set CameraMode to LockFirstPerson", "FirstPerson")
addToggle(cameraPage, "Unlock Camera Zoom", "Customize the maximum zoom distance", "UnlockZoom")
addSlider(cameraPage, "Max zoom", 10, 150, 50, function(v) settings.ZoomMax = v end)
addToggle(cameraPage, "Shoulder Offset", "Apply a horizontal Humanoid.CameraOffset", "CameraOffset")
addSlider(cameraPage, "Camera offset", -8, 8, 2, function(v) settings.CameraOffsetX = v end)
addAction(cameraPage, "Wide FOV preset", "Set 105° field of view", function()
    settings.FOVValue = 105
    if sliderRefresh["Field of view"] then
        sliderRefresh["Field of view"](105)
    end
    setToggle("WideFOV", true)
    if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = 105 end
    notify("FOV 105")
end)
addAction(cameraPage, "Normal FOV preset", "Restore the original field of view", function()
    setToggle("WideFOV", false)
    if sliderRefresh["Field of view"] then
        sliderRefresh["Field of view"](originalFOV)
    end
    if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = originalFOV end
    notify("FOV restored")
end)
addAction(cameraPage, "Spectate next player", "Switch CameraSubject to another player", function() spectate(1) end)
addAction(cameraPage, "Spectate previous player", "Cycle backwards through players", function() spectate(-1) end)
addAction(cameraPage, "Stop spectating", "Return camera view to your own character", function()
    resetSpectate()
    notify("Camera returned")
end)
addAction(cameraPage, "Reset camera settings", "Restore FOV, zoom, offset and camera mode", function()
    for _, key in ipairs({"WideFOV", "FirstPerson", "UnlockZoom", "CameraOffset"}) do
        setToggle(key, false)
    end
    restoreCameraSettings()
    notify("Camera settings reset")
end)

-- WORLD
card(worldPage, "✧  LOCAL WORLD EFFECTS", "These changes affect your screen, not the server.")
addToggle(worldPage, "Fullbright", "Bright lighting and ambient color", "Fullbright", function(on)
    if not on then restoreLighting() end
end)
addToggle(worldPage, "No Fog", "Extend local fog render distance", "NoFog", function(on)
    if not on then restoreLighting() end
end)
addToggle(worldPage, "Night Mode", "Set the local clock to midnight", "NightMode", function(on)
    if not on then Lighting.ClockTime = originalLighting.ClockTime end
end)
addToggle(worldPage, "Disable Shadows", "Turn off GlobalShadows locally", "DisableShadows", function(on)
    if not on then Lighting.GlobalShadows = originalLighting.GlobalShadows end
end)
addToggle(worldPage, "High Saturation", "Apply a color-correction filter", "HighSaturation")
addSlider(worldPage, "Saturation amount", 0, 100, 60, function(v) settings.SaturationValue = v end)
addToggle(worldPage, "High Contrast", "Increase filter contrast", "HighContrast")
addSlider(worldPage, "Contrast amount", 0, 100, 25, function(v) settings.ContrastValue = v end)
addToggle(worldPage, "Bloom", "Add bright highlights using BloomEffect", "BloomEffect")
addSlider(worldPage, "Bloom intensity", 0, 30, 10, function(v) settings.BloomValue = v end)
addToggle(worldPage, "Blur", "Apply screen blur with BlurEffect", "BlurEffect")
addSlider(worldPage, "Blur amount", 0, 24, 8, function(v) settings.BlurValue = v end)
addToggle(worldPage, "Night Vision", "Add green tint and brightness", "NightVision")
addToggle(worldPage, "Ambient Rainbow", "Cycle local ambient lighting colors", "ColorCycle")
addToggle(worldPage, "Hide Terrain Clouds", "Set the local Clouds cover to zero", "RemoveClouds", function(on)
    if not on and clouds and clouds.Parent and oldCloudCover ~= nil then
        clouds.Cover = oldCloudCover
        clouds.Density = oldCloudDensity
    end
end)
addAction(worldPage, "Daylight preset", "Enable local midday light", function()
    setToggle("NightMode", false)
    setToggle("Fullbright", true)
    Lighting.ClockTime = 14
    notify("Daylight enabled")
end)
addAction(worldPage, "Midnight preset", "Turn the clock to 00:00", function()
    setToggle("Fullbright", false)
    setToggle("NightMode", true)
    Lighting.ClockTime = 0
    notify("Night enabled")
end)
addAction(worldPage, "Restore world", "Undo local lighting, clouds and filters", function()
    for _, key in ipairs({"Fullbright", "NoFog", "NightMode", "DisableShadows",
        "HighSaturation", "HighContrast", "BloomEffect", "BlurEffect",
        "NightVision", "ColorCycle", "RemoveClouds"}) do
        setToggle(key, false)
    end
    restoreLighting()
    restoreWorldExtras()
    notify("World effects restored")
end)

-- HUD
card(hudPage, "▤  LIVE HUD", "Show real local stats over the game screen.")
addToggle(hudPage, "FPS Counter", "Show smoothed frames per second", "FPSHUD", updateHUD)
addToggle(hudPage, "Speedometer", "Show local horizontal speed", "SpeedHUD", updateHUD)
addToggle(hudPage, "Coordinates", "Show character X / Y / Z", "CoordinatesHUD", updateHUD)
addToggle(hudPage, "Health Display", "Show your character health", "HealthHUD", updateHUD)
addToggle(hudPage, "Player Counter", "Show current server player count", "PlayerHUD", updateHUD)
addToggle(hudPage, "Game Clock", "Show Lighting.ClockTime", "ClockHUD", updateHUD)
addToggle(hudPage, "Crosshair", "Small plus in the middle of screen", "Crosshair", updateHUD)
addSlider(hudPage, "HUD size", 65, 140, 100, function(v)
    settings.HUDScale = v
    updateHUD()
end)
addAction(hudPage, "Enable all HUD stats", "Turn on all live stat fields", function()
    for _, key in ipairs({"FPSHUD", "SpeedHUD", "CoordinatesHUD",
        "HealthHUD", "PlayerHUD", "ClockHUD"}) do
        setToggle(key, true)
    end
    updateHUD()
    notify("HUD enabled")
end)
addAction(hudPage, "Hide all HUD elements", "Disable stats and crosshair", function()
    for _, key in ipairs({"FPSHUD", "SpeedHUD", "CoordinatesHUD",
        "HealthHUD", "PlayerHUD", "ClockHUD", "Crosshair"}) do
        setToggle(key, false)
    end
    updateHUD()
    notify("HUD hidden")
end)

-- AUDIO
card(audioPage, "♪  AUDIO MANAGER", "Local sound controls; named music detection is approximate.")
addToggle(audioPage, "Mute All Sounds", "Set detected Sound volumes to zero", "MuteAll", applyAudio)
addToggle(audioPage, "Quiet Mode", "Reduce detected Sound volumes to 25%", "QuietMode", applyAudio)
addToggle(audioPage, "Mute Music", "Mute Sound names containing music/theme/bgm", "MuteMusic", applyAudio)
addSlider(audioPage, "Volume percent", 0, 200, 100, function(v)
    settings.VolumePercent = v
    -- Audio is reapplied on the scheduled loop to avoid iPad lag while dragging.
end)
addAction(audioPage, "Restore sound volumes", "Return locally changed Sound volumes", function()
    for _, key in ipairs({"MuteAll", "QuietMode", "MuteMusic"}) do
        setToggle(key, false)
    end
    settings.VolumePercent = 100
    if sliderRefresh["Volume percent"] then
        sliderRefresh["Volume percent"](100)
    end
    restoreAudio()
    notify("Sound restored")
end)
addAction(audioPage, "Apply sound filters now", "Refresh currently existing Sound objects", function()
    applyAudio()
    notify("Sound controls applied")
end)

-- CONFIG
card(config, "⚙  STYLE & CONTROLS", "Dark panels, compact rows and movable Sigma launcher.")
addToggle(config, "UI Animations", "Enable transitions and decorative motion", "Animations", settings.refreshAmbientMotion)
addToggle(config, "Accent Glow", "Animate window border opacity", "Glow", function(enabled)
    tween(mainStroke, .25, {Transparency = enabled and .52 or 1})
end)
addToggle(config, "Notifications", "Show small animated toast messages", "ShowToasts")
addSlider(config, "Window opacity", 55, 100, 100, function(v)
    main.BackgroundTransparency = 1 - v/100
end)
addSlider(config, "UI scale", 70, 115, 100, function(v)
    settings.MenuScale = v
    mainScale.Scale = v/100
end)
addAction(config, "Change accent theme", "Cycle neutral, violet, cyan, rose, emerald and gold", nextTheme)
addAction(config, "Recenter menu", "Center the window on your screen", function()
    local vs = workspace.CurrentCamera.ViewportSize
    main.Position = UDim2.fromOffset((vs.X-main.Size.X.Offset)/2,
        (vs.Y-main.Size.Y.Offset)/2)
    notify("Window centered")
end)
addAction(config, "Restore default size", "Restore the selected device window size", function()
    applyDeviceLayout(selectedMode or "Mobile")
    notify("Size restored")
end)
addAction(config, "Reset local settings", "Restore movement, visuals, HUD, audio and camera", resetEverything)
addAction(config, "Test animation", "Show a notification to check transitions", function()
    notify("SigmaSaken V2 • animated")
end)

addAction(config, "Unload SigmaSaken", "Remove the interface and restore local changes", function()
    mainGui:Destroy()
end)
card(config, "ⓘ  COMPATIBILITY", "Local Roblox effects are implemented. Forsaken can override client movement and stamina.")




-- Native config profiles. No external UI library or network storage.
do
    local http=game:GetService("HttpService")
    local filename="SigmaSakenV2_CustomProfiles.json"
    local store={profiles={},active="",autoSave=false,autoLoad=false}
    local busy=false
    local generation=0
    if type(readfile)=="function" then
        local ok,data=pcall(function() return http:JSONDecode(readfile(filename)) end)
        if ok and type(data)=="table" and type(data.profiles)=="table" then
            store.profiles=data.profiles
            store.active=type(data.active)=="string" and data.active or ""
            store.autoSave=data.autoSave==true
            store.autoLoad=data.autoLoad==true
        end
    end
    local function persist()
        if type(writefile)~="function" then return false end
        return pcall(function() writefile(filename,http:JSONEncode(store)) end)
    end
    local function validName(value)
        local v=tostring(value or ""):match("^%s*(.-)%s*$")
        if #v>0 and #v<=32 and v:match("^[%w _%-]+$") then return v end
    end
    card(config,"CONFIG PROFILES","Create a named profile, save it, then load it on this device.")
    local inputRow=listRow(config,76,P.card)
    local caption=label(inputRow,"Config name",13,true)
    caption.Position=UDim2.fromOffset(9,3); caption.Size=UDim2.new(1,-18,0,22)
    local input=make("TextBox",inputRow,{Position=UDim2.fromOffset(9,30),Size=UDim2.new(1,-18,0,34),Text=store.active,PlaceholderText="e.g. MyConfig",ClearTextOnFocus=false,BackgroundColor3=P.dim,TextColor3=P.white,PlaceholderColor3=P.muted,TextSize=13,Font=Enum.Font.Gotham})
    rounded(input,14)
    inputRow:SetAttribute("ControlKind","action")
    Bindings.profileInput = input
    local selection=listRow(config,48,P.card2)
    selection:SetAttribute("ControlKind","action")
    local selectButton=make("TextButton",selection,{Size=UDim2.fromScale(1,1),Text="Saved configs ▾",TextColor3=P.white,TextSize=13,Font=Enum.Font.GothamMedium,BackgroundTransparency=1,AutoButtonColor=false})
    local function refresh()
        selectButton.Text=(store.active~="" and store.active or "Saved configs").."  >"
    end
    refresh()
    local function selectNext()
        local names={}
        for name in pairs(store.profiles) do if type(name)=="string" then table.insert(names,name) end end
        table.sort(names)
        if #names==0 then notify("No profiles yet"); return end
        local idx=0
        for i,name in ipairs(names) do if name==store.active then idx=i end end
        generation=generation+1
        store.active=names[idx%#names+1]; input.Text=store.active; refresh(); persist()
    end
    connect(selectButton.Activated,selectNext)
    Bindings.selectNextProfile = selectNext
    Bindings.profileNames = function()
        local names={}
        for name in pairs(store.profiles) do table.insert(names,name) end
        table.sort(names)
        return names
    end
    local function snapshot()
        local data={toggles={},sliders={},theme=themeIndex,keys={},pinned={}}
        for name,value in pairs(settings.PinnedPages) do if value then data.pinned[name]=true end end
        for _,def in ipairs(Bindings.controls) do
            if def.kind=="toggle" and def.key~="ProfileAutoSave" and def.key~="ProfileAutoLoad" then data.toggles[def.key]=settings[def.key]==true
            elseif def.kind=="slider" then data.sliders[def.page..":"..def.title]=def.value or def.initial end
        end
        if Bindings.exportKeys then data.keys=Bindings.exportKeys() end
        data.extend={}
        for k,v in pairs(settings.ExtendState or {}) do data.extend[k]=v end
        return data
    end
    local function save(silent)
        if busy or store.active=="" or not store.profiles[store.active] then if not silent then notify("Create or select a profile first") end; return false end
        local previous=store.profiles[store.active]
        store.profiles[store.active]=snapshot()
        local ok=persist()
        if not ok then store.profiles[store.active]=previous end
        if not silent then notify(ok and ("Saved: "..store.active) or "Cannot write profile on this device") end
        return ok
    end
    local function load(silent)
        generation=generation+1
        local data=store.profiles[store.active]
        if type(data)~="table" then if not silent then notify("Select a saved profile first") end; return end
        busy=true
        local ok,err=pcall(function()
            for _,def in ipairs(Bindings.controls) do
                if def.kind=="toggle" and type(data.toggles)=="table" and type(data.toggles[def.key])=="boolean" and def.key~="ProfileAutoSave" and def.key~="ProfileAutoLoad" then
                    local entry=Bindings.registry["Toggle:"..def.key]
                    if entry and settings[def.key]~=data.toggles[def.key] then entry.perform() end
                elseif def.kind=="slider" and type(data.sliders)=="table" and def.apply then
                    local v=data.sliders[def.page..":"..def.title]
                    if type(v)=="number" then def.apply(v) end
                end
            end
            if type(data.pinned)=="table" then
                table.clear(settings.PinnedPages)
                for name,value in pairs(data.pinned) do
                    if pages[name] and name~="Keybinds" and value==true then settings.PinnedPages[name]=true end
                end
                if Bindings.refreshSearchNav then Bindings.refreshSearchNav() end
            end
            if data.theme then applyTheme(data.theme) end
            if Bindings.importKeys and type(data.keys)=="table" then Bindings.importKeys(data.keys) end
            if Bindings.applyExtend and type(data.extend)=="table" then
                for _,key in ipairs({"color","size","roundness","opacity","border","position","theme","locale","uiStyle"}) do
                    if data.extend[key]~=nil then
                        pcall(Bindings.applyExtend,key,data.extend[key])
                    end
                end
            end
        end)
        busy=false
        refresh()
        if not silent or not ok then notify(ok and ("Loaded: "..store.active) or ("Load failed: "..tostring(err))) end
    end
    addAction(config,"Create Config","Create and save the profile named above",function()
        local name=validName(input.Text)
        if not name then notify("Use 1–32 letters, digits, spaces, - or _"); return end
        if store.profiles[name] then notify("Profile exists; select it to overwrite"); return end
        generation=generation+1
        local old=store.active; store.active=name; store.profiles[name]=snapshot()
        if persist() then refresh(); notify("Created: "..name) else store.active=old; store.profiles[name]=nil; notify("Local file storage unavailable") end
    end)
    addAction(config,"Select Config by Name","Type an existing name or tap Saved configs to cycle",function()
        local name=validName(input.Text)
        if name and store.profiles[name] then generation=generation+1;store.active=name;refresh();persist();notify("Selected: "..name) else notify("Profile not found") end
    end)
    addAction(config,"Save Config","Save the selected profile",function() save(false) end)
    addAction(config,"Load Config","Restore the selected profile",function() load(false) end)
    addAction(config,"Delete Config","Delete the selected local profile",function()
        if not store.profiles[store.active] then return end
        generation=generation+1
        local old=store.active; local data=store.profiles[old]
        store.profiles[old]=nil;store.active=""
        if persist() then input.Text="";refresh();notify("Deleted: "..old) else store.active=old;store.profiles[old]=data;notify("Delete failed") end
    end)
    settings.ProfileAutoSave=store.autoSave
    settings.ProfileAutoLoad=store.autoLoad
    addToggle(config,"Auto Save","Save after 1.5 seconds without changes","ProfileAutoSave",function(v) store.autoSave=v;generation=generation+1;persist() end)
    addToggle(config,"Auto Load","Load the selected profile on startup","ProfileAutoLoad",function(v) store.autoLoad=v;persist() end)
    addSlider(config,"Floating Button Size",48,90,68,function(v)
        floating.Size=UDim2.fromOffset(v,v)
        settings.UIRefs.core.Size=UDim2.fromOffset(v-15,v-15)
        settings.UIRefs.glyph.TextSize=math.floor(v*.5)
    end)
    addSlider(config,"Accent Theme",1,#themes,1,applyTheme)
    do
        local rgb={150,155,164}
        local function color(i,v)
            rgb[i]=v
            local c=Color3.fromRGB(rgb[1],rgb[2],rgb[3])
            settings.UIRefs.floatRing.Color=c
            settings.UIRefs.pulseStroke.Color=c
            settings.UIRefs.glyph.TextColor3=c
            settings.UIRefs.ringGradient.Color=ColorSequence.new(c,c:Lerp(Color3.new(1,1,1),.35))
        end
        addSlider(config,"Launcher Red",0,255,150,function(v) color(1,v) end)
        addSlider(config,"Launcher Green",0,255,155,function(v) color(2,v) end)
        addSlider(config,"Launcher Blue",0,255,164,function(v) color(3,v) end)
    end
    Bindings.autoSave=function()
        if not settings.CustomAutoLoaded or busy or not store.autoSave or not store.profiles[store.active] then return end
        generation=generation+1
        local token=generation
        task.delay(1.5,function()
            if mainGui.Parent and token==generation and not busy and store.autoSave then save(true) end
        end)
    end
    Bindings.autoLoad=function()
        if store.autoLoad and store.active~="" then load(true) end
    end
end

do -- keep keybind UI state local to avoid Roblox chunk local-variable limits
local keybindPage = pages.Keybinds
local bindableRegistry = Bindings.registry
local bindableOrder = Bindings.order
local keyAssignments = {}
local keybindButtons = {}
local captureId = nil
local refreshKeybindFilter = function() end

-- ==========================================================================
-- PC KEYBINDS: type a key to assign it to any registered toggle/action.
-- Bindings work even when the main menu is minimized (PC mode only).
-- Save/load is optional and relies on executor's local file APIs.
-- ==========================================================================
local HttpService = game:GetService("HttpService")
local keybindFileName = "SigmaSakenV2_keybinds.json"
local searchText = ""

local function refreshBindLabels()
    for id, button in pairs(keybindButtons) do
        if button and button.Parent then
            if captureId == id then
                button.Text = "PRESS KEY..."
                button.TextColor3 = P.light
            else
                button.Text = keyAssignments[id] or "SET KEY"
                button.TextColor3 = keyAssignments[id] and P.white or P.muted
            end
        end
    end
end

local function bindKey(id, keyName)
    if not bindableRegistry[id] then return end
    if keyName ~= nil then
        local ok = pcall(function()
            return Enum.KeyCode[keyName]
        end)
        if not ok or Enum.KeyCode[keyName] == nil then return end
    end
    if keyName then
        for otherId, otherKey in pairs(keyAssignments) do
            if otherId ~= id and otherKey == keyName then
                keyAssignments[otherId] = nil
            end
        end
    end
    keyAssignments[id] = keyName
    refreshBindLabels()
    if Bindings.autoSave then Bindings.autoSave() end
end

local function saveKeybinds()
    if type(writefile) ~= "function" then
        notify("Saving shortcuts is unavailable on this executor")
        return
    end
    local ok, err = pcall(function()
        writefile(keybindFileName, HttpService:JSONEncode(keyAssignments))
    end)
    notify(ok and "Keybinds saved" or ("Save failed: "..tostring(err)))
end

local function loadKeybinds()
    if type(readfile) ~= "function" then
        notify("Loading shortcuts is unavailable on this executor")
        return
    end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(keybindFileName))
    end)
    if not ok or type(data) ~= "table" then
        notify("No saved keybind configuration found")
        return
    end
    table.clear(keyAssignments)
    for id, keyName in pairs(data) do
        if type(id) == "string" and type(keyName) == "string" then
            bindKey(id, keyName)
        end
    end
    refreshBindLabels()
    notify("Keybinds loaded")
end

card(keybindPage, "⌨  PERSONALIZED KEYBINDS",
    "PC only • Choose a function below, press SET KEY and then your desired key. Escape cancels; Backspace clears.")

local searchHolder = listRow(keybindPage, 67, P.card2)
local searchInput = make("TextBox", searchHolder, {
    Position = UDim2.fromOffset(16,12),
    Size = UDim2.new(1,-32,0,43),
    BackgroundColor3 = P.dim,
    Text = "",
    PlaceholderText = "Search controls (e.g. Sprint, ESP, Noclip)",
    PlaceholderColor3 = P.muted,
    TextColor3 = P.white,
    TextSize = 15,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left
})
rounded(searchInput, 19)
make("UIPadding",searchInput,{PaddingLeft=UDim.new(0,15)})

local function smallCommand(title, callback)
    local row = listRow(keybindPage,55,P.card2)
    local button = make("TextButton",row,{
        Size=UDim2.fromScale(1,1), BackgroundTransparency=1,
        Text=title, TextColor3=P.light,
        Font=Enum.Font.GothamBold,TextSize=15,
        AutoButtonColor=false
    })
    pressEffect(button)
    connect(button.MouseButton1Click,callback)
    return row
end

smallCommand("SAVE KEYBINDS TO DEVICE",saveKeybinds)
smallCommand("LOAD SAVED KEYBINDS",loadKeybinds)
smallCommand("CLEAR ALL KEYBINDS",function()
    table.clear(keyAssignments)
    captureId = nil
    refreshBindLabels()
    notify("All keybinds cleared")
    if Bindings.autoSave then Bindings.autoSave() end
end)

local keybindRows = {}
for _, entry in ipairs(bindableOrder) do
    local row = listRow(keybindPage,74,P.card)
    keybindRows[entry.id] = row
    local name = label(row,entry.title,14,true,P.white)
    name.Position=UDim2.fromOffset(15,7)
    name.Size=UDim2.new(1,-158,0,30)
    local details = label(row,entry.category:upper().."  •  "..entry.kind,11,false,P.muted)
    details.Position=UDim2.fromOffset(15,38)
    details.Size=UDim2.new(1,-158,0,22)
    local captureButton=make("TextButton",row,{
        AnchorPoint=Vector2.new(1,.5),
        Position=UDim2.new(1,-13,.5,0),
        Size=UDim2.fromOffset(127,41),
        BackgroundColor3=P.dark,
        Text="SET KEY",TextColor3=P.muted,
        TextSize=13,Font=Enum.Font.GothamBold,
        AutoButtonColor=false
    })
    rounded(captureButton,18)
    outline(captureButton,P.purple,1,.4)
    pressEffect(captureButton)
    keybindButtons[entry.id]=captureButton
    connect(captureButton.MouseButton1Click,function()
        captureId=entry.id
        refreshBindLabels()
        notify("Press a keyboard key for "..entry.title)
    end)
end

refreshKeybindFilter=function()
    local q=string.lower(searchText)
    for _, entry in ipairs(bindableOrder) do
        local row=keybindRows[entry.id]
        local haystack=string.lower(entry.title.." "..entry.category.." "..entry.kind)
        row.Visible=(q=="" or string.find(haystack,q,1,true)~=nil)
    end
end

connect(searchInput:GetPropertyChangedSignal("Text"),function()
    searchText=searchInput.Text
    refreshKeybindFilter()
end)

connect(UIS.InputBegan,function(input,processed)
    if selectedMode ~= "PC" then return end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    if input.KeyCode == Enum.KeyCode.Unknown then return end
    if captureId then
        local id=captureId
        captureId=nil
        if input.KeyCode == Enum.KeyCode.Escape then
            refreshBindLabels()
            notify("Keybind cancelled")
        elseif input.KeyCode == Enum.KeyCode.Backspace or
            input.KeyCode == Enum.KeyCode.Delete then
            bindKey(id,nil)
            notify("Keybind removed")
        else
            bindKey(id,input.KeyCode.Name)
            notify(bindableRegistry[id].title.." = "..input.KeyCode.Name)
        end
        return
    end
    if processed or UIS:GetFocusedTextBox() then return end
    for id, keyName in pairs(keyAssignments) do
        if input.KeyCode.Name == keyName then
            local entry=bindableRegistry[id]
            if entry then
                local ok,err=pcall(entry.perform)
                if not ok then warn("Sigma keybind: "..tostring(err)) end
            end
            break
        end
    end
end)

-- Restore automatically only when the executor exposes local file access.
if type(readfile)=="function" then
    pcall(function()
        local saved=HttpService:JSONDecode(readfile(keybindFileName))
        if type(saved)=="table" then
            for id,keyName in pairs(saved) do
                if type(keyName)=="string" then bindKey(id,keyName) end
            end
        end
    end)
end

Bindings.bindKey = bindKey
Bindings.exportKeys=function()
    local copy={}
    for id,key in pairs(keyAssignments) do copy[id]=key end
    return copy
end
Bindings.importKeys=function(data)
    table.clear(keyAssignments)
    for id,key in pairs(data) do if type(id)=="string" and type(key)=="string" then bindKey(id,key) end end
    refreshBindLabels()
end
end -- PC keybind UI

local pageTitles = {
    Home="Dashboard", Player="Player", ["Player Extras"]="Player Extras", Combat="Combat", Visuals="Visuals",
    Camera="Camera", World="World", HUD="HUD",
    Audio="Audio", Config="Configuration", Keybinds="Keybinds"
}
do
    local strip=make("Frame",content,{Position=UDim2.fromOffset(12,75),Size=UDim2.new(1,-24,0,29),BackgroundTransparency=1})
    make("UIListLayout",strip,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,5)})
    settings.FilterButtons={}
    for _,item in ipairs({{"All","All"},{"Toggles","toggle"},{"Sliders","slider"},{"Actions","action"}}) do
        local b=make("TextButton",strip,{Size=UDim2.new(.25,-4,1,0),BackgroundColor3=P.card2,Text=item[1],TextColor3=P.muted,TextSize=11,Font=Enum.Font.GothamMedium,AutoButtonColor=false})
        rounded(b,100); pressEffect(b)
        settings.FilterButtons[item[2]]=b
        connect(b.Activated,function()
            if not currentPage or currentPage=="Keybinds" then return end
            settings.PageUI[currentPage].filter=item[2]
            for k,button in pairs(settings.FilterButtons) do tween(button,.18,{BackgroundColor3=k==item[2] and P.dark or P.card2,TextColor3=k==item[2] and P.light or P.muted}) end
            Bindings.reflow()
        end)
    end
    settings.FilterStrip=strip
end
local function changePage(name)
    if name == "Keybinds" and selectedMode ~= "PC" then return end
    if currentPage == name then return end
    currentPage = name
    heading.Text = pageTitles[name]
    headingSub.Text = name=="Combat" and "Combat settings and attack detection" or (name=="Config" and "Profiles, appearance and preferences" or "Made by xbolitas - "..name)
    settings.FilterStrip.Visible=name~="Keybinds"
    if Bindings.searchBar then Bindings.searchBar.Visible=name~="Keybinds" end
    holder.Position=UDim2.fromOffset(12,name=="Keybinds" and 82 or 150)
    holder.Size=UDim2.new(1,-24,1,name=="Keybinds" and -96 or -164)
    if Bindings.refreshSearchNav then Bindings.refreshSearchNav() end
    local filter=settings.PageUI[name].filter or "All"
    for k,b in pairs(settings.FilterButtons) do tween(b,.15,{BackgroundColor3=k==filter and P.dark or P.card2,TextColor3=k==filter and P.light or P.muted}) end
    for key,p in pairs(pages) do
        p.Visible = (key == name)
        if key == name then p.CanvasPosition = Vector2.new(0,0) end
    end
    for key,group in pairs(navButtons) do
        for _,button in ipairs(group) do
            tween(button,.25,{
                BackgroundColor3 = key == name and P.dark or P.side,
                TextColor3 = key == name and P.light or P.muted
            })
        end
    end
    local page = pages[name]
    page.Position = UDim2.fromOffset(26,6)
    heading.TextTransparency = .6
    headingSub.TextTransparency = .65
    tween(heading,.28,{TextTransparency=0},Enum.EasingStyle.Sine)
    tween(headingSub,.36,{TextTransparency=0},Enum.EasingStyle.Sine)
    tween(page,.38,{Position=UDim2.fromOffset(0,0)},Enum.EasingStyle.Quint)
end
local sectionData = {
    {"Home","Home"}, {"Combat","Combat"}, {"Player","Player"}, {"Extras","Player Extras"},
    {"Visuals","Visuals"}, {"Camera","Camera"}, {"World","World"}, {"HUD","HUD"},
    {"Audio","Audio"}, {"Config","Config"}, {"Keybinds","Keybinds"}
}
for i,item in ipairs(sectionData) do
    navButtons[item[2]]={}
    local desk=make("TextButton",nav,{
        LayoutOrder=i,Size=UDim2.new(1,0,0,40),BackgroundColor3=P.side,Text=item[1],
        TextColor3=P.muted,TextSize=13,Font=Enum.Font.GothamMedium,AutoButtonColor=false,
        TextXAlignment=Enum.TextXAlignment.Center
    })
    rounded(desk,100);pressEffect(desk)
    table.insert(navButtons[item[2]],desk)
    desk.Visible=item[2]~="Keybinds"
    connect(desk.Activated,function() changePage(item[2]) end)
    desk:SetAttribute("NavigationLabel",item[2])
end
-- Release 16: global option search, clear, jump between matching sections and pinned tabs.
do
    local toolbar=make("Frame",content,{
        Position=UDim2.fromOffset(12,109), Size=UDim2.new(1,-24,0,34),
        BackgroundTransparency=1})
    Bindings.searchBar=toolbar
    local field=make("TextBox",toolbar,{
        Size=UDim2.new(.54,-5,1,0), BackgroundColor3=P.card2,
        Text="",PlaceholderText="Search options...",TextColor3=P.white,
        PlaceholderColor3=P.muted,TextSize=13,Font=Enum.Font.Gotham,
        ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left})
    rounded(field,100)
    make("UIPadding",field,{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,8)})
    local function toolButton(title,x,w)
        local b=make("TextButton",toolbar,{
            Position=UDim2.new(x,0,0,0),Size=UDim2.new(w,-5,1,0),
            Text=title,TextSize=11,Font=Enum.Font.GothamMedium,
            TextColor3=P.white,BackgroundColor3=P.card2,AutoButtonColor=false})
        rounded(b,100);pressEffect(b);return b
    end
    local clear=toolButton("Clear",.54,.14)
    local nextButton=toolButton("Next",.68,.16)
    local pin=toolButton("Pin",.84,.16)
    local names={}
    for i,item in ipairs(sectionData) do
        names[i]=item[2]
        for _,b in ipairs(navButtons[item[2]]) do
            b:SetAttribute("BaseNavOrder",i)
            b:SetAttribute("BaseNavText",item[1])
        end
    end
    Bindings.refreshSearchNav=function()
        local q=string.lower(settings.SearchText or ""):match("^%s*(.-)%s*$")
        local count=0
        for _,name in ipairs(names) do
            local state=settings.PageUI[name]
            local matches=state and state.matches or 0
            if name~="Keybinds" and matches>0 then count=count+matches end
            for _,b in ipairs(navButtons[name] or {}) do
                local title=b:GetAttribute("BaseNavText") or name
                b.LayoutOrder=(b:GetAttribute("BaseNavOrder") or 0)-(settings.PinnedPages[name] and 100 or 0)
                b.Text=title..(settings.PinnedPages[name] and " +" or "")..
                    (q~="" and name~="Keybinds" and (" ("..matches..")") or "")
            end
        end
        nextButton.Text=q=="" and "Next" or ("Next "..count)
        pin.Text=settings.PinnedPages[currentPage] and "Unpin" or "Pin"
        pin.BackgroundColor3=settings.PinnedPages[currentPage] and P.dark or P.card2
    end
    local function jump()
        if settings.SearchText:match("^%s*$") then return end
        local at=table.find(names,currentPage) or 0
        for step=1,#names do
            local name=names[(at+step-1)%#names+1]
            local state=settings.PageUI[name]
            if name~="Keybinds" and state and (state.matches or 0)>0 then
                changePage(name);return
            end
        end
        notify("No matching options")
    end
    connect(field:GetPropertyChangedSignal("Text"),function()
        settings.SearchText=field.Text
        Bindings.reflow()
        if currentPage and pages[currentPage] then pages[currentPage].CanvasPosition=Vector2.zero end
    end)
    connect(field.FocusLost,function(enterPressed) if enterPressed then jump() end end)
    connect(clear.Activated,function() field.Text="";field:ReleaseFocus() end)
    connect(nextButton.Activated,jump)
    connect(pin.Activated,function()
        if not currentPage or currentPage=="Keybinds" then return end
        settings.PinnedPages[currentPage]=not settings.PinnedPages[currentPage]
        Bindings.refreshSearchNav()
        if Bindings.autoSave then Bindings.autoSave() end
    end)
end
changePage("Home")
connect(holder:GetPropertyChangedSignal("AbsoluteSize"),function()
    if selectedMode then task.defer(Bindings.reflow) end
end)
-- DRAG MAIN WINDOW WITH HEADER (touch and mouse).
local dragging = nil
local function beginDrag(input)
    if input.UserInputType == Enum.UserInputType.Touch or
        input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = {input = input, start = input.Position, origin = main.Position}
    end
end
connect(dragBar.InputBegan, beginDrag)
connect(heading.InputBegan, beginDrag)
connect(headingSub.InputBegan, beginDrag)
connect(UIS.InputChanged, function(input)
    if not dragging then return end
    if input ~= dragging.input and not (
        dragging.input.UserInputType == Enum.UserInputType.MouseButton1 and
        input.UserInputType == Enum.UserInputType.MouseMovement
    ) then return end
    local delta = input.Position - dragging.start
    local screen = workspace.CurrentCamera.ViewportSize
    local x = math.clamp(dragging.origin.X.Offset + delta.X,
        0, math.max(0, screen.X - main.AbsoluteSize.X))
    local y = math.clamp(dragging.origin.Y.Offset + delta.Y,
        0, math.max(0, screen.Y - main.AbsoluteSize.Y))
    main.Position = UDim2.fromOffset(x, y)
end)
connect(UIS.InputEnded, function(input)
    if dragging and dragging.input == input then dragging = nil end
end)

-- RESIZING WITH BOTTOM-RIGHT CORNER.
local resize = make("TextButton", main, {
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -6, 1, -6),
    Size = UDim2.fromOffset(39, 39),
    BackgroundColor3 = P.dark,
    Text = "", TextSize = 21,
    TextColor3 = P.light, Font = Enum.Font.GothamBold,
    AutoButtonColor = false, ZIndex = 12
})
rounded(resize, 100)
-- Native geometry for a resize handle; no font glyphs required.
do
    for i=1,3 do
        local line=make("Frame",resize,{
            AnchorPoint=Vector2.new(.5,.5),
            Position=UDim2.fromOffset(13+i*4,25-i*2),
            Size=UDim2.fromOffset(9+i*2,2),Rotation=-45,
            BackgroundColor3=P.light,BorderSizePixel=0,ZIndex=13})
        rounded(line,100)
    end
end
local resizing = nil
connect(resize.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Touch or
        input.UserInputType == Enum.UserInputType.MouseButton1 then
        resizing = {input = input, start = input.Position, size = main.Size}
    end
end)
connect(UIS.InputChanged, function(input)
    if not resizing then return end
    if input ~= resizing.input and not (
        resizing.input.UserInputType == Enum.UserInputType.MouseButton1 and
        input.UserInputType == Enum.UserInputType.MouseMovement
    ) then return end
    local delta = input.Position - resizing.start
    local screen = workspace.CurrentCamera.ViewportSize
    local maxW = math.max(280, screen.X - main.Position.X.Offset - 8)
    local maxH = math.max(260, screen.Y - main.Position.Y.Offset - 8)
    main.Size = UDim2.fromOffset(
        math.clamp(resizing.size.X.Offset + delta.X, math.min(selectedMode == "PC" and 570 or 310, maxW), maxW),
        math.clamp(resizing.size.Y.Offset + delta.Y, math.min(selectedMode == "PC" and 420 or 320, maxH), maxH)
    )
end)
connect(UIS.InputEnded, function(input)
    if resizing and resizing.input == input then resizing = nil end
end)

-- SHOW / HIDE with a dedicated floating bubble.
local isOpen = false
local transition = 0
local function showMenu()
    if isOpen then return end
    isOpen = true
    transition = transition + 1
    floating.Visible = false
    if settings.RayfieldWindow then
        local ok = pcall(function() settings.RayfieldWindow:Show() end)
        if ok then return end
        isOpen = false; floating.Visible = true; return
    end
    main.Visible = true
    local targetScale = settings.MenuScale/100
    mainScale.Scale = 0.78 * targetScale
    tween(mainScale, 0.42, {Scale = targetScale}, Enum.EasingStyle.Back)
end
local function hideMenu()
    if not isOpen then return end
    isOpen = false
    transition = transition + 1
    local token = transition
    if settings.RayfieldWindow then
        local ok = pcall(function() settings.RayfieldWindow:Hide() end)
        if not ok then isOpen=true; return end
    end
    floating.Visible = true
    floatScale.Scale = 0.65
    tween(floatScale, 0.38, {Scale = 1}, Enum.EasingStyle.Back)
    local t = tween(mainScale, 0.25, {Scale = 0.78 * settings.MenuScale/100})
    if t then
        connect(t.Completed, function()
            if not isOpen and transition == token then main.Visible = false end
        end)
    else
        main.Visible = false
    end
end
connect(minimize.MouseButton1Click, hideMenu)
connect(close.MouseButton1Click, hideMenu)

-- DRAG FLOATING BUTTON. Release without moving = open menu.
local floatingDrag = nil
connect(floating.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Touch or
        input.UserInputType == Enum.UserInputType.MouseButton1 then
        floatingDrag = {
            input = input,
            start = input.Position,
            origin = floating.Position,
            moved = false
        }
        tween(floatScale, 0.12, {Scale = 0.91})
    end
end)
connect(UIS.InputChanged, function(input)
    if not floatingDrag then return end
    if input ~= floatingDrag.input and not (
        floatingDrag.input.UserInputType == Enum.UserInputType.MouseButton1 and
        input.UserInputType == Enum.UserInputType.MouseMovement
    ) then return end
    local delta = input.Position - floatingDrag.start
    if delta.Magnitude > 9 then floatingDrag.moved = true end
    if not floatingDrag.moved then return end
    local screen = workspace.CurrentCamera.ViewportSize
    local x = math.clamp(floatingDrag.origin.X.Offset + delta.X,
        4, math.max(4, screen.X - floating.AbsoluteSize.X - 4))
    local y = math.clamp(floatingDrag.origin.Y.Offset + delta.Y,
        4, math.max(4, screen.Y - floating.AbsoluteSize.Y - 4))
    floating.Position = UDim2.fromOffset(x, y)
end)
connect(UIS.InputEnded, function(input)
    if not floatingDrag or input ~= floatingDrag.input then return end
    local wasMoved = floatingDrag.moved
    floatingDrag = nil
    tween(floatScale, 0.24, {Scale = 1}, Enum.EasingStyle.Back)
    if not wasMoved then showMenu() end
end)

-- Set a sensible initial floating position for the device.
floating.Position = UDim2.fromOffset(18,
    math.floor((viewport.Y - 68)/2))

-- Release 21: compact native Rayfield list; retain legacy profile compatibility.
-- No additional gameplay hooks are installed by Script Extend.
settings.ExtendState = {}
function Bindings.applyExtend(key, value)
    local refs = settings.UIRefs
    local window = settings.RayfieldWindow
    if key == "color" then
        if type(value) ~= "table" or #value ~= 3 then return end
        local c = Color3.fromRGB(math.clamp(value[1],0,255),math.clamp(value[2],0,255),math.clamp(value[3],0,255))
        refs.floatRing.Color = c
        refs.pulseStroke.Color = c
        refs.glyph.TextColor3 = c
        refs.ringGradient.Color = ColorSequence.new(c,c:Lerp(Color3.new(1,1,1),.4))
    elseif key == "size" then
        value = math.clamp(value,48,120)
        floating.Size = UDim2.fromOffset(value,value)
        refs.core.Size = UDim2.fromOffset(value-15,value-15)
        refs.glyph.TextSize = math.floor(value*.5)
        local pulse = floating:FindFirstChildWhichIsA("Frame")
        if pulse and pulse ~= refs.core then pulse.Size = UDim2.fromOffset(value+10,value+10) end
    elseif key == "position" then
        if type(value) ~= "table" or #value ~= 2 then return end
        local cam = workspace.CurrentCamera
        local v = cam and cam.ViewportSize or viewport
        local size = floating.Size
        local maxX = math.max(0,v.X-size.X.Offset-16)
        local maxY = math.max(0,v.Y-size.Y.Offset-16)
        floating.Position = UDim2.fromOffset(8+maxX*math.clamp(value[1],0,1),8+maxY*math.clamp(value[2],0,1))
    elseif key == "opacity" then
        value = math.clamp(value,0,90)
        floating.BackgroundTransparency = value/100
        refs.core.BackgroundTransparency = value/100
    elseif key == "roundness" then
        value = math.clamp(value,0,50)
        local radius = UDim.new(value/100,0)
        for _,object in ipairs({floating,refs.core}) do
            local corner = object:FindFirstChildOfClass("UICorner")
            if corner then corner.CornerRadius=radius end
        end
    elseif key == "border" then
        value = math.clamp(value,0,5)
        refs.floatRing.Thickness = value
        refs.pulseStroke.Thickness = value
    elseif key == "theme" then
        if not window or type(value)~="string" then return end
        if Bindings.setUITheme then Bindings.setUITheme(value) else window:ChangeTheme(value) end
    elseif key == "uiStyle" then
        if Bindings.applyUIStyle then Bindings.applyUIStyle(value) end
        return
    elseif key == "locale" then
        if not window then return end
        window:SetLocale(value)
    else
        return
    end
    settings.ExtendState[key]=value
    if Bindings.refreshExtend then Bindings.refreshExtend(key,value) end
end

function Bindings.addScriptExtend(tab, window, mode)
    local syncing = {}
    local refreshers = {}
    Bindings.refreshExtend = function(key, value)
        if refreshers[key] then refreshers[key](value) end
    end
    local function notify(title, body)
        pcall(function() window:Notify({title=title,content=tostring(body),duration=4}) end)
    end
    local function apply(key,value)
        local ok,err=pcall(Bindings.applyExtend,key,value)
        if ok then
            if Bindings.autoSave then Bindings.autoSave() end
        else
            notify("Script Extend",err)
        end
    end
    local function slider(name,key,minimum,maximum,initial)
        local control=tab:CreateSlider({
            name=name,range={minimum,maximum},increment=1,
            value=math.clamp(tonumber(settings.ExtendState[key]) or initial,minimum,maximum),
            forgetState=true,callback=function(v)
                if not syncing[key] and type(v)=="number" then apply(key,v) end
            end
        })
        refreshers[key]=function(v)
            if not control or type(v)~="number" then return end
            syncing[key]=true
            pcall(function() control:Set(math.clamp(v,minimum,maximum),true) end)
            syncing[key]=nil
        end
    end
    tab:CreateSection({name="Launcher"})
    slider("Launcher transparency","opacity",0,90,0)
    slider("Launcher roundness","roundness",0,50,50)
    slider("Launcher border","border",0,5,1)
    tab:CreateButton({name="Reset launcher position",callback=function()
        apply("position",{0,.5})
    end})
    tab:CreateSection({name="Diagnostics"})
    tab:CreateButton({name="Storage support",callback=function()
        notify("Local profiles",type(readfile)=="function" and type(writefile)=="function" and "File API available; persistence not tested" or "File API unavailable")
    end})
end


-- Release 1.01: native character emotes and optional cosmetic Fun previews.
-- All stunt parts live inside a ViewportFrame, never in the game world.
function Bindings.uiFeedback(message)
    if not settings.Animations or not settings.ShowToasts or not mainGui.Parent then return end
    local now=os.clock()
    if now-(settings.LastFeedback or 0)<.18 then return end
    settings.LastFeedback=now
    if settings.FeedbackPill then settings.FeedbackPill:Destroy() end
    local pill=make("Frame",mainGui,{
        AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,-52),
        Size=UDim2.fromOffset(226,40),BackgroundColor3=Color3.fromRGB(28,28,32),
        BorderSizePixel=0,ZIndex=30,ClipsDescendants=true
    })
    settings.FeedbackPill=pill
    rounded(pill,100)
    outline(pill,Color3.fromRGB(154,157,166),1,.25)
    local text=label(pill,settings.readable(tostring(message)),12,true)
    text.Size=UDim2.new(1,-20,1,-4);text.Position=UDim2.fromOffset(10,0)
    text.TextXAlignment=Enum.TextXAlignment.Center;text.ZIndex=31
    local line=make("Frame",pill,{AnchorPoint=Vector2.new(.5,1),Position=UDim2.fromScale(.5,1),
        Size=UDim2.new(1,-16,0,2),BackgroundColor3=Color3.fromRGB(175,180,190),
        BorderSizePixel=0,ZIndex=31})
    rounded(line,100)
    tween(pill,.36,{Position=UDim2.new(.5,0,0,18)},Enum.EasingStyle.Back)
    tween(line,1.05,{Size=UDim2.fromOffset(0,2)},Enum.EasingStyle.Linear)
    task.delay(1.05,function()
        if not pill.Parent then return end
        tween(pill,.25,{Position=UDim2.new(.5,0,0,-55),BackgroundTransparency=1})
        task.delay(.28,function()
            if settings.FeedbackPill==pill then settings.FeedbackPill=nil end
            if pill.Parent then pill:Destroy() end
        end)
    end)
end

function Bindings.addFun(tab)
    local stage, render, effect
    local serial=0
    local speed=100
    local loop=false
    local previewOnly=false
    local lastName
    local emoteName=""
    local emoteBusy=false
    local poses={}
    local pi=math.pi
    local sin,cos=math.sin,math.cos
    local tau=2*pi
    -- Pose format: x, y, z, pitch, yaw, roll, armL, armR, legL, legR, scale.
    poses["Backflip"]=function(t,u) return 0,1.8*sin(pi*u),0,-tau*u,0,0,-sin(pi*u),-sin(pi*u),1.1*sin(pi*u),1.1*sin(pi*u),1 end
    poses["Frontflip"]=function(t,u) return 0,1.7*sin(pi*u),0,tau*u,0,0,-.8,-.8,.7,.7,1 end
    poses["Double Backflip"]=function(t,u) return 0,2*sin(pi*u),0,-2*tau*u,0,0,-.7,-.7,.9,.9,1 end
    poses["Barrel Roll"]=function(t,u) return .6*sin(tau*u),1.2*sin(pi*u),0,0,0,tau*u,.3,-.3,0,0,1 end
    poses["360 Spin"]=function(t,u) return 0,.3*sin(pi*u),0,0,tau*u,0,.4,-.4,0,0,1 end
    poses["Helicopter"]=function(t,u) return 0,.8+.25*sin(5*t),0,0,5*t,0,1.4,-1.4,0,0,1 end
    poses["Moonwalk"]=function(t,u) return -1.5+3*u,0,0,0,pi/2,0,.35*sin(8*t),-.35*sin(8*t),.6*sin(8*t),-.6*sin(8*t),1 end
    poses["Robot Dance"]=function(t,u) local a=math.floor(t*5)%4*pi/4;return 0,0,0,0,.4*sin(3*t),.12*sin(5*t),a,-a,a/3,-a/3,1 end
    poses["Disco Dance"]=function(t,u) return .5*sin(5*t),.12*math.abs(sin(8*t)),0,0,.5*sin(4*t),.12*sin(6*t),1.3*sin(6*t),1.3*cos(6*t),.4*sin(6*t),-.4*sin(6*t),1 end
    poses["Windmill"]=function(t,u) return 0,.2,0,0,.25*sin(3*t),0,5*t,-5*t,0,0,1 end
    poses["Floss Dance"]=function(t,u) return .25*sin(7*t),0,0,0,.3*sin(7*t),0,1.3*sin(7*t),1.3*sin(7*t),.15*cos(7*t),-.15*cos(7*t),1 end
    poses["Running Man"]=function(t,u) return 0,.2*math.abs(sin(8*t)),0,.15,0,0,.9*sin(8*t),-.9*sin(8*t),-1.0*sin(8*t),1.0*sin(8*t),1 end
    poses["Penguin Walk"]=function(t,u) return .8*sin(2*t),0,0,0,0,.25*sin(8*t),.12,-.12,.2*sin(8*t),-.2*sin(8*t),1 end
    poses["Crab Walk"]=function(t,u) return sin(3*t),-.2,0,0,0,.08*sin(9*t),1.4,-1.4,.4*sin(9*t),-.4*sin(9*t),1 end
    poses["Pogo Jump"]=function(t,u) return 0,1.4*math.abs(sin(4*t)),0,0,0,0,-.3,-.3,.25,.25,1 end
    poses["Wobble"]=function(t,u) return .35*sin(6*t),0,0,.16*sin(4*t),.2*cos(5*t),.35*sin(6*t),.6*sin(7*t),.6*cos(7*t),0,0,1 end
    poses["Ragdoll Fall"]=function(t,u) return 0,-.5*u,0,pi/2*u,0,.5*sin(6*t),sin(6*t),cos(7*t),sin(5*t),cos(5*t),1 end
    poses["Dramatic Faint"]=function(t,u) return -.5*u,-.65*u,0,0,0,-pi/2*u,1.2*u,.9*u,.3,.2,1 end
    poses["Invisible Chair"]=function(t,u) return 0,-.55,0,0,0,0,-.8,-.8,-pi/2,-pi/2,1 end
    poses["Floating Meditation"]=function(t,u) return 0,.8+.2*sin(3*t),0,0,.6*t,0,.65,.65,-1.1,-1.1,1 end
    poses["Tiny Mode"]=function(t,u) return 0,-.3,0,0,2*t,0,.5*sin(4*t),-.5*sin(4*t),0,0,.35+.1*sin(3*t) end
    poses["Giant Mode"]=function(t,u) return 0,.4,0,0,.5*sin(2*t),0,.2,-.2,0,0,1.35+.15*sin(3*t) end
    poses["Jelly Bounce"]=function(t,u) return 0,.35*math.abs(sin(6*t)),0,0,0,.15*sin(6*t),.3,-.3,0,0,1+.18*sin(6*t) end
    poses["Celebration"]=function(t,u) return 0,.7*math.abs(sin(5*t)),0,0,.6*sin(4*t),0,-2.5,-2.5,.4*sin(5*t),-.4*sin(5*t),1 end
    local function stop()
        serial=serial+1
        if render then render:Disconnect();render=nil end
        if stage then stage:Destroy();stage=nil end
        if effect then effect:Destroy();effect=nil end
    end
    connect(mainGui.Destroying,stop)
    connect(player.CharacterRemoving,stop)
    local function play(name)
        stop()
        lastName=name
        if not poses[name] or not mainGui.Parent then return end
        local token=serial
        local screen=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800,600)
        local w=math.min(245,screen.X-24)
        stage=make("Frame",mainGui,{AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-12,1,-18),
            Size=UDim2.fromOffset(w,204),BackgroundColor3=Color3.fromRGB(24,24,28),BorderSizePixel=0,
            ZIndex=24,ClipsDescendants=true})
        rounded(stage,18);outline(stage,Color3.fromRGB(145,150,160),1,.25)
        local sc=make("UIScale",stage,{Scale=.8})
        tween(sc,.38,{Scale=1},Enum.EasingStyle.Back)
        local heading=label(stage,name.." / Preview",12,true)
        heading.Position=UDim2.fromOffset(12,5);heading.Size=UDim2.new(1,-55,0,25);heading.ZIndex=26
        local closeButton=make("TextButton",stage,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-7,0,7),
            Size=UDim2.fromOffset(26,26),Text="X",TextSize=12,Font=Enum.Font.GothamBold,
            TextColor3=P.white,BackgroundColor3=P.dim,AutoButtonColor=false,ZIndex=27})
        rounded(closeButton,100)
        closeButton.Activated:Connect(stop)
        local view=make("ViewportFrame",stage,{Position=UDim2.fromOffset(8,37),Size=UDim2.new(1,-16,1,-53),
            BackgroundColor3=Color3.fromRGB(15,15,19),BorderSizePixel=0,ZIndex=25,
            Ambient=Color3.fromRGB(160,160,160),LightColor=Color3.fromRGB(255,255,255),LightDirection=Vector3.new(-1,-1,-1)})
        rounded(view,14)
        local world=make("WorldModel",view,{})
        local cam=make("Camera",view,{CFrame=CFrame.lookAt(Vector3.new(5,3.8,11),Vector3.new(0,2,0)),FieldOfView=37})
        view.CurrentCamera=cam
        local function part(n,size,color)
            return make("Part",world,{Name=n,Size=size,Color=color,Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,Material=Enum.Material.SmoothPlastic})
        end
        local skin=Color3.fromRGB(245,196,142)
        local shirt=Color3.fromRGB(105,129,196)
        local pants=Color3.fromRGB(67,73,95)
        local baseSizes={Vector3.new(1.35,1.4,.7),Vector3.new(.93,.93,.93),Vector3.new(.48,1.35,.48),Vector3.new(.48,1.35,.48),Vector3.new(.57,1.35,.57),Vector3.new(.57,1.35,.57)}
        local parts={part("Torso",baseSizes[1],shirt),part("Head",baseSizes[2],skin),
            part("LeftArm",baseSizes[3],skin),part("RightArm",baseSizes[4],skin),
            part("LeftLeg",baseSizes[5],pants),part("RightLeg",baseSizes[6],pants)}
        local progress=make("Frame",stage,{Position=UDim2.new(0,12,1,-9),Size=UDim2.new(0,0,0,3),
            BackgroundColor3=Color3.fromRGB(180,185,195),BorderSizePixel=0,ZIndex=26})
        rounded(progress,100)
        local elapsed=0
        local duration=(name=="Backflip" or name=="Frontflip" or name=="Double Backflip" or name=="Barrel Roll" or name=="360 Spin") and 1.8 or 4
        render=RunService.RenderStepped:Connect(function(dt)
            if token~=serial or not stage or not stage.Parent then stop();return end
            elapsed=elapsed+math.min(dt,.1)*speed/100
            local u=math.clamp(elapsed/duration,0,1)
            local x,y,z,rx,ry,rz,a,b,c,d,k=poses[name](elapsed,u)
            k=k or 1
            local root=CFrame.new(x,2+y,z)*CFrame.Angles(rx,ry,rz)
            local function limb(i,px,py,angle,drop)
                parts[i].Size=baseSizes[i]*k
                parts[i].CFrame=root*CFrame.new(px*k,py*k,0)*CFrame.Angles(angle,0,0)*CFrame.new(0,-drop*k,0)
            end
            limb(1,0,0,0,0)
            limb(2,0,1.13,0,0)
            limb(3,-.94,.6,a,.55)
            limb(4,.94,.6,b,.55)
            limb(5,-.35,-.65,c,.62)
            limb(6,.35,-.65,d,.62)
            progress.Size=UDim2.new(u,-12*u,0,3)
            if u>=1 then
                if loop then elapsed=0 else render:Disconnect();render=nil end
            end
        end)
    end
    local function burst(kind)
        if effect then effect:Destroy() end
        effect=make("Frame",mainGui,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Active=false,ZIndex=32})
        local root=effect
        local count=kind=="Confetti" and 42 or 24
        for i=1,count do
            local color=Color3.fromHSV(i/count,.55,1)
            local glyph=kind=="Rain" and "I" or kind=="Stars" and "*" or kind=="Bubbles" and "O" or "+"
            local p=label(root,glyph,math.random(15,26),true,color)
            p.Size=UDim2.fromOffset(26,26);p.TextXAlignment=Enum.TextXAlignment.Center;p.ZIndex=33
            local x=math.random(10,90)/100
            p.Position=UDim2.fromScale(x,kind=="Bubbles" and 1.03 or -.06)
            local target=UDim2.fromScale(math.clamp(x+math.random(-12,12)/100,0,1),kind=="Bubbles" and -.06 or 1.05)
            local time=1.1+math.random()*1.1
            TweenService:Create(p,TweenInfo.new(time,Enum.EasingStyle.Sine),{Position=target,Rotation=kind=="Rain" and 0 or math.random(-210,210),TextTransparency=1}):Play()
        end
        task.delay(2.4,function() if root.Parent then root:Destroy() end;if effect==root then effect=nil end end)
    end
    -- Native emotes are restricted to those exposed by the character's
    -- applied description. Roblox and the experience control replication.
    local function report(message)
        Bindings.uiFeedback(message)
        local win=settings.RayfieldWindow
        if win then
            pcall(function() win:Notify({title="Fun / Character Emotes",content=message,duration=4}) end)
        end
    end
    local function availableEmotes()
        local ch=player.Character
        local hum=ch and ch:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health<=0 then return nil,{} end
        local ok,emotes=pcall(function()
            return hum:GetAppliedDescription():GetEmotes()
        end)
        if not ok or type(emotes)~="table" then return hum,{} end
        local names={}
        for name,ids in pairs(emotes) do
            if type(name)=="string" and type(ids)=="table" and #ids>0 then
                table.insert(names,name)
            end
        end
        table.sort(names)
        return hum,names
    end
    local function normalize(name)
        return string.lower(name):gsub("[^%w]","")
    end
    local function playNative(requested,random)
        if emoteBusy then report("An emote request is already in progress.");return end
        local hum,names=availableEmotes()
        if not hum or #names==0 then
            report("No native emotes exposed by this character. Try the game's emote menu.")
            return
        end
        local selected
        if random then
            selected=names[math.random(1,#names)]
        else
            local wanted=normalize(requested)
            for _,name in ipairs(names) do
                if normalize(name)==wanted then selected=name;break end
            end
        end
        if not selected then
            report("No matching equipped emote. Enable Preview Only to view the custom stunt.")
            return
        end
        local animator=hum:FindFirstChildOfClass("Animator")
        if not animator then report("No existing Animator; cannot verify emote support.");return end
        stop()
        local token=serial
        emoteBusy=true
        task.spawn(function()
            local ok,played=pcall(function() return hum:PlayEmoteAsync(selected) end)
            emoteBusy=false
            if not mainGui.Parent or token~=serial or not hum.Parent or hum.Parent~=player.Character then return end
            if ok and played==true then
                report("Playing "..selected..". Other-player visibility depends on the game.")
            else
                report("Emote unavailable or blocked by this experience.")
            end
        end)
    end
    local function playSelected(name)
        lastName=name
        if previewOnly then play(name) else playNative(name,false) end
    end
    tab:CreateText({name="Fun Lab",text="Character mode uses native emotes available to your avatar. Other players may see supported emotes. Preview Only displays custom stunts locally."})
    tab:CreateSection({name="Character Emotes"})
    tab:CreateToggle({name="Preview Only",value=false,forgetState=true,callback=function(v)
        previewOnly=v==true
        stop()
    end})
    tab:CreateButton({name="List Available Emotes",callback=function()
        local _,names=availableEmotes()
        if #names==0 then report("No native emotes exposed by this character.");return end
        report(table.concat(names,", "):sub(1,420))
        print("[SigmaSaken V2] Available emotes: "..table.concat(names,", "))
    end})
    tab:CreateInput({name="Emote Name",placeholder="Enter an available emote name",forgetState=true,
        callback=function(v) if type(v)=="string" then emoteName=v end end})
    tab:CreateButton({name="Play Character Emote",callback=function()
        if emoteName=="" then report("Enter an available emote name first.");return end
        playNative(emoteName,false)
    end})
    tab:CreateButton({name="Random Character Emote",callback=function() playNative("",true) end})
    tab:CreateButton({name="Open Roblox Emote Menu",callback=function()
        local ok=pcall(function() game:GetService("GuiService"):SetEmotesMenuOpen(true) end)
        if not ok then report("The Roblox emote menu is unavailable in this experience.") end
    end})
    tab:CreateSection({name="Stunts"})
    local names={"Backflip","Frontflip","Double Backflip","Barrel Roll","360 Spin","Helicopter","Moonwalk","Robot Dance","Disco Dance","Windmill","Floss Dance","Running Man","Penguin Walk","Crab Walk","Pogo Jump","Wobble","Ragdoll Fall","Dramatic Faint","Invisible Chair","Floating Meditation","Tiny Mode","Giant Mode","Jelly Bounce","Celebration"}
    for _,name in ipairs(names) do
        local chosen=name
        tab:CreateButton({name=chosen,callback=function() playSelected(chosen) end})
    end
    tab:CreateSection({name="Troll effects - local only"})
    for _,name in ipairs({"Confetti","Stars","Bubbles","Rain"}) do
        local chosen=name
        tab:CreateButton({name=chosen,callback=function() Bindings.uiFeedback(chosen);burst(chosen) end})
    end
    tab:CreateSection({name="Preview Playback"})
    tab:CreateSlider({name="Animation Speed",range={25,200},increment=5,value=100,forgetState=true,
        callback=function(v) if type(v)=="number" then speed=math.clamp(v,25,200) end end})
    tab:CreateToggle({name="Loop Animations",value=false,forgetState=true,callback=function(v) loop=v==true end})
    tab:CreateButton({name="Random Stunt",callback=function()
        if previewOnly then play(names[math.random(1,#names)]) else playNative("",true) end
    end})
    tab:CreateButton({name="Replay Last",callback=function() if lastName then playSelected(lastName) end end})
    tab:CreateButton({name="Stop Preview and Effects",callback=stop})
end

-- V1.02: reversible local graphics settings, scoped to static scenery.
function Bindings.addPerformance(tab,window)
    local mode="Off"
    local changed=setmetatable({},{__mode="k"})
    local generation=0
    local pending={}
    local queued=false
    local closed=false
    local presets={
        Low={shadows=true,water=true},
        Medium={shadows=true,water=true,materials=true},
        Extreme={shadows=true,water=true,materials=true,textures=true,particles=true,trails=true,bloom=true},
        ["Map Textures Only"]={textures=true},
        ["Map Particles Only"]={particles=true,trails=true},
        ["Post Effects Only"]={bloom=true}
    }
    local function note(message)
        pcall(function() window:Notify({title="Performance",content=message,duration=4}) end)
    end
    local function set(obj,key,value)
        local ok,current=pcall(function() return obj[key] end)
        if not ok or current==value then return end
        local rec=changed[obj]
        if not rec then rec={};changed[obj]=rec end
        if not rec[key] then rec[key]={original=current,applied=value} end
        local applied=pcall(function() obj[key]=value end)
        if applied then rec[key].applied=value else rec[key]=nil end
    end
    local function restore()
        generation=generation+1
        table.clear(pending)
        mode="Off"
        for obj,properties in pairs(changed) do
            if obj.Parent then
                for key,rec in pairs(properties) do
                    pcall(function()
                        if obj[key]==rec.applied then obj[key]=rec.original end
                    end)
                end
            end
        end
        table.clear(changed)
    end
    local function isScenery(obj)
        local node=obj
        local part=nil
        local foundMap=false
        while node and node~=workspace do
            if node:IsA("BasePart") and not part then part=node end
            local name=string.lower(node.Name)
            if name=="players" or name=="survivors" or name=="killers"
                or name=="characters" or name=="effects" or name=="abilities"
                or name=="generators" or name=="generator" or name=="items"
                or name=="projectiles" or name=="pizza" or name=="objectives"
                or name=="hitboxes" or node:IsA("Tool") then return false end
            if node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then return false end
            if name=="map" or name=="maps" or name=="environment" or name=="scenery" then foundMap=true end
            node=node.Parent
        end
        return node==workspace and foundMap and part~=nil and part.Anchored
    end
    local function apply(obj,options)
        if not obj.Parent then return end
        if obj:IsA("Terrain") then
            if options.water then
                set(obj,"WaterWaveSize",0)
                set(obj,"WaterWaveSpeed",0)
                set(obj,"WaterReflectance",0)
            end
            return
        end
        if options.bloom and obj.Parent==Lighting and (obj:IsA("BloomEffect") or obj:IsA("SunRaysEffect")) then
            set(obj,"Enabled",false)
            return
        end
        if not isScenery(obj) then return end
        if obj:IsA("BasePart") then
            if options.shadows then set(obj,"CastShadow",false) end
            if options.materials then
                set(obj,"Material",Enum.Material.SmoothPlastic)
                set(obj,"Reflectance",0)
            end
            if options.textures and obj:IsA("MeshPart") then set(obj,"TextureID","") end
        elseif options.textures and (obj:IsA("Decal") or obj:IsA("Texture")) then
            set(obj,"Transparency",1)
        elseif options.textures and obj:IsA("SpecialMesh") then
            set(obj,"TextureId","")
        elseif options.particles and obj:IsA("ParticleEmitter") then
            set(obj,"Enabled",false)
        elseif options.trails and (obj:IsA("Trail") or obj:IsA("Beam")) then
            set(obj,"Enabled",false)
        end
    end
    local function scan(token,objects,options)
        for i,obj in ipairs(objects) do
            if closed or generation~=token then return end
            apply(obj,options)
            if i%150==0 then task.wait() end
        end
    end
    local function selectMode(name)
        restore()
        if closed or not presets[name] then return end
        mode=name
        local token=generation
        local options=presets[name]
        task.spawn(function()
            scan(token,workspace:GetDescendants(),options)
            if generation~=token or closed then return end
            scan(token,Lighting:GetDescendants(),options)
            if generation==token and not closed then note(name.." graphics applied") end
        end)
    end
    local function onAdded(obj)
        if closed or not presets[mode] then return end
        table.insert(pending,obj)
        if queued then return end
        queued=true
        task.defer(function()
            queued=false
            local list=pending
            pending={}
            local options=presets[mode]
            if options and not closed then scan(generation,list,options) end
        end)
    end
    connect(workspace.DescendantAdded,onAdded)
    connect(Lighting.DescendantAdded,onAdded)
    settings.restorePerformance=restore
    connect(mainGui.Destroying,function() closed=true;restore() end)
    tab:CreateText({name="FPS Boost",text="Local graphics only. Extreme can hide decorative map cues. Settings reset on unload and are not saved to profiles. FPS gains depend on hardware."})
    tab:CreateSection({name="Graphics presets"})
    for _,name in ipairs({"Low","Medium","Extreme","Map Textures Only","Map Particles Only","Post Effects Only"}) do
        local selected=name
        tab:CreateButton({name=selected=="Extreme" and "Potato Mode / Extreme" or selected,callback=function() selectMode(selected) end})
    end
    tab:CreateButton({name="Restore Graphics",callback=function() restore();note("Original tracked graphics restored") end})
    tab:CreateSection({name="Performance diagnostics"})
    tab:CreateButton({name="Compare graphics (A / B)",callback=function()
        Bindings.openTools("stats")
    end})
    local measuring=false
    tab:CreateButton({name="Measure FPS",callback=function()
        if measuring or closed then return end
        measuring=true
        task.spawn(function()
            local start=os.clock()
            local frames=0
            repeat
                RunService.RenderStepped:Wait()
                frames=frames+1
            until closed or os.clock()-start>=1.5
            measuring=false
            if not closed then note(string.format("Approx. %.1f FPS | %s",frames/math.max(os.clock()-start,.001),mode)) end
        end)
    end})
    tab:CreateButton({name="Graphics Status",callback=function()
        local objects=0
        for obj in pairs(changed) do if obj.Parent then objects=objects+1 end end
        note(mode.." | Modified objects: "..objects)
    end})
end

-- V1.03: native Rayfield theme customization, with JSON-safe profile values.
function Bindings.addCustomizeUI(tab,window)
    local base=table.clone(window.theme)
    local state={}
    local controls={}
    local syncing=false
    local ready=false
    local ticket=0
    local function rgb(c)
        return {math.round(c.R*255),math.round(c.G*255),math.round(c.B*255)}
    end
    local function color(value)
        if type(value)~="table" or #value~=3 then return nil end
        for i=1,3 do
            if type(value[i])~="number" or value[i]~=value[i] then return nil end
        end
        return Color3.fromRGB(math.clamp(value[1],0,255),math.clamp(value[2],0,255),math.clamp(value[3],0,255))
    end
    local function first(value)
        if typeof(value)=="ColorSequence" then return value.Keypoints[1].Value end
        if typeof(value)=="Color3" then return value end
        return Color3.fromRGB(25,25,25)
    end
    local function clean(value)
        local result={}
        if type(value)~="table" then return result end
        for _,key in ipairs({"background","elements","accent","text"}) do
            local c=color(value[key])
            if c then result[key]=rgb(c) end
        end
        if type(value.radius)=="number" and value.radius==value.radius then
            result.radius=math.clamp(math.round(value.radius),0,32)
        end
        return result
    end
    local function refresh()
        syncing=true
        local defaults={background=first(base.WindowColor),elements=first(base.ElementGradient),
            accent=first(base.AccentColor),text=first(base.ContentColor)}
        for key,default in pairs(defaults) do
            if controls[key] then
                pcall(function() controls[key]:Set(color(state[key]) or default,true) end)
            end
        end
        if controls.radius then
            pcall(function() controls.radius:Set(state.radius or 20,true) end)
        end
        syncing=false
    end
    local function apply(value,updateControls)
        local cleanState=clean(value)
        local theme={}
        -- Restore overridden keys from the selected native theme when a custom field is absent.
        for _,key in ipairs({"WindowColor","ElementGradient","ElementStrokeGradient","ElementStroke",
            "ElementStrokeHover","TabBackground","TabStroke","AccentColor","AccentStroke",
            "SliderProgress","ContentColor","TitlingColor","ElementTextHoverColor","TabColor",
            "ActionColor","PlaceholderColor","CornerRoundness","ElementCornerRadius","PillCornerRadius"}) do
            theme[key]=base[key]
        end
        local white=Color3.new(1,1,1)
        local black=Color3.new(0,0,0)
        local bg=color(cleanState.background)
        if bg then
            theme.WindowColor=ColorSequence.new(bg,bg:Lerp(white,.07))
            theme.TabBackground=ColorSequence.new(bg:Lerp(white,.17),bg:Lerp(white,.1))
            theme.TabStroke=ColorSequence.new(bg:Lerp(white,.32),bg:Lerp(white,.15))
        end
        local elem=color(cleanState.elements)
        if elem then
            theme.ElementGradient=ColorSequence.new(elem,elem:Lerp(white,.035))
            theme.ElementStroke=elem:Lerp(white,.12)
            theme.ElementStrokeHover=elem:Lerp(white,.24)
            theme.ElementStrokeGradient=ColorSequence.new(elem:Lerp(white,.12),elem:Lerp(white,.22))
        end
        local accent=color(cleanState.accent)
        if accent then
            theme.AccentColor=accent
            theme.AccentStroke=accent:Lerp(white,.22)
            theme.SliderProgress=ColorSequence.new(accent,accent:Lerp(black,.2))
        end
        local content=color(cleanState.text)
        if content then
            theme.ContentColor=content
            theme.TitlingColor=content
            theme.TabColor=content
            theme.ActionColor=content
            theme.ElementTextHoverColor=content
            theme.PlaceholderColor=content:Lerp(Color3.fromRGB(128,128,128),.3)
        end
        if cleanState.radius~=nil then
            local radius=cleanState.radius
            theme.CornerRoundness=UDim.new(0,radius)
            theme.ElementCornerRadius=UDim.new(0,math.round(radius*.6))
            theme.PillCornerRadius=radius==0 and UDim.new(0,0) or UDim.new(0,radius)
        end
        local ok,err=pcall(function() window:ChangeTheme(theme) end)
        if not ok then
            warn("SigmaSaken Customize UI: "..tostring(err))
            if updateControls then refresh() end
            return false
        end
        state=cleanState
        settings.ExtendState.uiStyle=clean(state)
        if updateControls then refresh() end
        return true
    end
    local function cancelPending()
        ticket=ticket+1
    end
    local function commit(value)
        cancelPending()
        if apply(value,true) and Bindings.autoSave then Bindings.autoSave() end
    end
    local pending=nil
    local function queue(key,value)
        if not ready or syncing then return end
        local nextState=table.clone(pending or state)
        nextState[key]=value
        pending=nextState
        cancelPending()
        local token=ticket
        task.delay(.12,function()
            if token~=ticket or not mainGui.Parent or window.unloaded then return end
            local selected=pending
            pending=nil
            if selected and apply(selected,false) and Bindings.autoSave then Bindings.autoSave() end
        end)
    end
    Bindings.applyUIStyle=function(value)
        cancelPending()
        pending=nil
        return apply(value,true)
    end
    Bindings.setUITheme=function(name)
        cancelPending()
        pending=nil
        window:ChangeTheme(name)
        base=table.clone(window.theme)
        state={}
        settings.ExtendState.uiStyle={}
        refresh()
    end
    tab:CreateText({name="Customize UI",text="Native Rayfield colors and corner shapes. Rounded by default. Save a Config profile to retain your style."})
    tab:CreateSection({name="Colors"})
    for _,item in ipairs({
        {"Background Color","background",first(base.WindowColor)},
        {"Button / Element Color","elements",first(base.ElementGradient)},
        {"Accent Color","accent",first(base.AccentColor)},
        {"Text Color","text",first(base.ContentColor)}
    }) do
        local key=item[2]
        controls[key]=tab:CreateColorPicker({name=item[1],color=item[3],forgetState=true,
            callback=function(v)
                if typeof(v)=="Color3" then queue(key,rgb(v)) end
            end})
    end
    tab:CreateSection({name="Corner Style"})
    tab:CreateButton({name="Rounded Corners / Default",callback=function()
        local value=table.clone(pending or state);pending=nil;value.radius=20;commit(value)
    end})
    tab:CreateButton({name="Square Corners",callback=function()
        local value=table.clone(pending or state);pending=nil;value.radius=0;commit(value)
    end})
    controls.radius=tab:CreateSlider({name="Corner Radius",range={0,32},increment=1,value=20,forgetState=true,
        callback=function(v) if type(v)=="number" then queue("radius",v) end end})
    tab:CreateSection({name="Reset"})
    tab:CreateButton({name="Reset UI to Rayfield Default",callback=function()
        cancelPending();pending=nil
        Bindings.applyExtend("theme","default")
        if Bindings.autoSave then Bindings.autoSave() end
    end})
    ready=true
    settings.ExtendState.uiStyle={}
end

-- Rayfield renders the existing registered settings; keep the native UI hidden as a fallback.
-- 1.06: local utilities only. No character controls, game actions or remote calls.
-- Keep the helpers inside one block to avoid increasing the main chunk's local count.
do
    local function clock(seconds, precise)
        local n = math.max(0, math.floor(seconds * 100))
        local s = string.format("%02d:%02d", math.floor(n / 6000), math.floor(n / 100) % 60)
        return precise and string.format("%s.%02d", s, n % 100) or s
    end
    local function duration(value)
        local a,b = value:match("^%s*(%d+):(%d%d)%s*$")
        local n
        if a then
            if tonumber(b) >= 60 then return end
            n = tonumber(a) * 60 + tonumber(b)
        else
            n = tonumber(value:match("^%s*(%d+)%s*$"))
        end
        if n and n >= 1 and n <= 3600 then return n end
    end
    local function elapsed(watch, now)
        return watch.total + (watch.start and now - watch.start or 0)
    end
    local function sample()
        return {time=0, frames=0, spikes=0, worst=0, slice=0, count=0, low=nil}
    end
    local function frame(s, dt)
        s.time = s.time + dt
        s.frames = s.frames + 1
        if dt >= .1 then s.spikes = s.spikes + 1 end
        s.worst = math.max(s.worst, dt)
        s.slice = s.slice + dt
        s.count = s.count + 1
        if s.slice >= 1 then
            local fps = s.count / s.slice
            s.low = math.min(s.low or fps, fps)
            s.count, s.slice = 0, 0
        end
    end
    local function average(s)
        return s.frames / math.max(s.time, .001)
    end
    local function newTools()
        local http = game:GetService("HttpService")
        local file = "SigmaSakenV2_Tools.json"
        local saved = {note="", best=nil, es=false}
        local function validNote(value)
            return type(value)=="string" and #value<=1000 and utf8.len(value)~=nil
        end
        if type(readfile)=="function" then
            local ok, data = pcall(function() return http:JSONDecode(readfile(file)) end)
            if ok and type(data)=="table" then
                if validNote(data.note) then saved.note=data.note end
                if type(data.best)=="number" and data.best>=1 and data.best<=10000 then
                    saved.best=math.floor(data.best)
                end
                saved.es=data.es==true
            end
        end
        local function tr(en,es) return saved.es and es or en end
        local function persist()
            if type(writefile)~="function" or type(readfile)~="function" then return false end
            local ok, verified=pcall(function()
                local bytes=http:JSONEncode(saved)
                writefile(file,bytes)
                return readfile(file)==bytes
            end)
            return ok and verified
        end
        local watch={total=0, laps={}, previous=0, count=0}
        local timers={{duration=30, remaining=30}, {duration=60, remaining=60}}
        local reaction={state="idle", scores={}, early=0}
        local stats, run, baseline, comparison = sample(), nil, nil, nil
        local lag, fps, windowFrames, windowTime = nil, nil, 0, 0
        local function getPing()
            local ok, value=pcall(function() return player:GetNetworkPing() * 1000 end)
            if ok and type(value)=="number" and value>=0 and value<1e6 then
                return math.floor(value+.5)
            end
            return nil
        end
        local function metrics()
            return string.format("%s FPS   /   %s ms",fps or "--",lag or "--")
        end
        local root=make("ScreenGui",playerGui,{
            Name="SigmaSakenTools",ResetOnSpawn=false,DisplayOrder=402,
            ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,
            ZIndexBehavior=Enum.ZIndexBehavior.Sibling
        })
        local alive=true
        connect(mainGui.Destroying,function()
            alive=false
            if root.Parent then root:Destroy() end
        end)
        connect(root.Destroying,function() alive=false end)
        local accent=Color3.fromRGB(159,118,255)
        local mint=Color3.fromRGB(101,228,180)
        local orange=Color3.fromRGB(255,188,117)
        local function place(item,x,y,w,h)
            item.Position=UDim2.fromOffset(x,y)
            item.Size=UDim2.fromOffset(w,h)
            return item
        end
        local function box(parent,x,y,w,h,bg)
            local item=make("Frame",parent,{BackgroundColor3=bg,BorderSizePixel=0})
            rounded(item,12)
            return place(item,x,y,w,h)
        end
        local function text(parent,x,y,w,h,size,bold,color)
            local item=label(parent,"",size,bold,color)
            item.TextWrapped=false
            item.TextTruncate=Enum.TextTruncate.AtEnd
            return place(item,x,y,w,h)
        end
        local function button(parent,x,y,w,h,callback)
            local b=make("TextButton",parent,{BackgroundColor3=P.card2,BorderSizePixel=0,
                Text="",TextColor3=P.white,TextSize=13,Font=Enum.Font.GothamBold})
            rounded(b,9)
            connect(b.Activated,function() if alive then callback() end end)
            return place(b,x,y,w,h)
        end
        local function field(parent,x,y,w,h,multi)
            local obj=make("TextBox",parent,{BackgroundColor3=P.card,BorderSizePixel=0,
                Text="",TextColor3=P.white,TextSize=15,Font=Enum.Font.Gotham,
                TextXAlignment=multi and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
                TextYAlignment=multi and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
                ClearTextOnFocus=false,MultiLine=multi,TextWrapped=multi,ClipsDescendants=true})
            rounded(obj,9)
            if multi then
                make("UIPadding",obj,{PaddingTop=UDim.new(0,10),PaddingLeft=UDim.new(0,10),
                    PaddingRight=UDim.new(0,10),PaddingBottom=UDim.new(0,10)})
            end
            return place(obj,x,y,w,h)
        end
        local panel=box(root,0,0,344,328,P.bg)
        panel.Name="QuickTools"
        panel.Visible=false
        outline(panel,accent,1,.35)
        local scale=make("UIScale",panel,{Scale=1})
        local header=text(panel,13,0,175,44,15,true,P.white)
        header.Active=true
        local mini, page, drag, anchor = false, "stats", nil, nil
        local function position()
            local size=root.AbsoluteSize
            if size.X<1 or size.Y<1 then return end
            local h=mini and 90 or 328
            local ratio=math.min(1,(size.X-8)/344,(size.Y-8)/h)
            scale.Scale=math.max(.1,ratio)
            local maxX=math.max(0,size.X-344*scale.Scale-4)
            local maxY=math.max(0,size.Y-h*scale.Scale-4)
            local x=anchor and anchor.X or (size.X-344*scale.Scale)/2
            local y=anchor and anchor.Y or (size.Y-h*scale.Scale)/2
            panel.Position=UDim2.fromOffset(math.clamp(x,4,maxX),math.clamp(y,4,maxY))
        end
        connect(root:GetPropertyChangedSignal("AbsoluteSize"),position)
        connect(header.InputBegan,function(input)
            if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
                drag={pointer=input, start=input.Position, origin=panel.Position}
            end
        end)
        connect(UIS.InputChanged,function(input)
            if not alive or not drag then return end
            if input~=drag.pointer and not (drag.pointer.UserInputType==Enum.UserInputType.MouseButton1
                and input.UserInputType==Enum.UserInputType.MouseMovement) then return end
            local delta=input.Position-drag.start
            anchor=Vector2.new(drag.origin.X.Offset+delta.X,drag.origin.Y.Offset+delta.Y)
            position()
        end)
        connect(UIS.InputEnded,function(input)
            if drag and drag.pointer==input then drag=nil end
        end)
        local pages, tabs = {}, {}
        local order={"stats","time","practice","notes"}
        local names={{"Stats","Datos"},{"Timers","Reloj"},{"Reflex","Reflejos"},{"Notes","Notas"}}
        local compact=text(panel,12,44,320,40,14,true,mint)
        compact.TextXAlignment=Enum.TextXAlignment.Center
        local function stopPractice()
            if reaction.state=="wait" or reaction.state=="go" then reaction.state="idle" end
        end
        local redraw
        local function show(name,small)
            if not alive then return end
            if name~="practice" or small then stopPractice() end
            page,mini=name,small==true
            panel.Visible=true
            panel.Size=UDim2.fromOffset(344,mini and 90 or 328)
            compact.Visible=mini
            for k,body in pairs(pages) do
                body.Visible=not mini and k==page
                tabs[k].Visible=not mini
                tabs[k].BackgroundColor3=k==page and accent or P.card2
                tabs[k].TextColor3=k==page and P.bg or P.white
            end
            position()
            redraw()
        end
        local function closePanel()
            drag=nil
            stopPractice()
            panel.Visible=false
        end
        local lang=button(panel,194,4,42,36,function()
            saved.es=not saved.es
            persist()
            redraw()
        end)
        local shrink=button(panel,242,4,43,36,function() show(page, not mini) end)
        local close=button(panel,291,4,43,36,closePanel)
        close.Text="X"
        for i,name in ipairs(order) do
            local k=name
            tabs[k]=button(panel,10+(i-1)*82,47,78,38,function() show(k,false) end)
            pages[k]=place(make("Frame",panel,{BackgroundTransparency=1,Visible=false}),10,92,324,226)
        end

        local status=pages.stats
        local readout=text(status,2,0,320,34,21,true,mint)
        local details=text(status,2,34,320,25,13,false,P.white)
        local result=box(status,0,66,324,98,P.card)
        local rowA=text(result,10,5,304,28,13,true,P.white)
        local rowB=text(result,10,34,304,28,13,true,P.white)
        local delta=text(result,10,65,304,27,13,true,mint)
        local measure=button(status,0,172,203,48,function()
            if run then run=nil else run=sample() end
            redraw()
        end)
        local clearStats=button(status,210,172,114,48,function()
            run,baseline,comparison=nil,nil,nil
            stats=sample()
            redraw()
        end)
        local function entry(tag,s)
            if not s then return tag.."   --" end
            return string.format("%s   %.1f FPS   /   %s %.0f   /   %d %s",tag,average(s),
                tr("low","mín"),s.low or 0,s.spikes,tr("stalls","tirones"))
        end
        local function renderStats()
            readout.Text=metrics()
            details.Text=string.format("%s: %.0f ms    /    %s (100+ ms): %d",
                tr("Worst frame","Pico"),stats.worst*1000,tr("Stalls","Tirones"),stats.spikes)
            rowA.Text=entry("A",baseline)
            rowB.Text=entry("B",comparison)
            delta.TextColor3=mint
            if run then
                delta.Text=string.format("%s %s   /   %.1f s",tr("Measuring","Midiendo"),
                    baseline and "B" or "A", math.max(0,10-run.time))
            elseif comparison then
                local diff=average(comparison)-average(baseline)
                delta.Text=string.format("B - A: %+.1f FPS   /   %+.1f%%",diff,100*diff/average(baseline))
                if diff<0 then delta.TextColor3=orange end
            elseif baseline then
                delta.Text=tr("Change graphics, then measure B.","Cambia los gráficos y mide B.")
            else
                delta.Text=tr("Compare two 10 s samples.","Compara dos pruebas de 10 s.")
            end
            measure.Text=run and tr("Cancel","Cancelar") or (tr("Measure ","Medir ")..(baseline and "B" or "A").."  /  10 s")
            clearStats.Text=tr("Reset","Reiniciar")
        end
        local timePage=pages.time
        local watchFace=text(timePage,2,0,120,43,21,true,mint)
        local function toggleWatch()
            local now=time()
            if watch.start then
                watch.total=elapsed(watch,now)
                watch.start=nil
            else watch.start=now end
            redraw()
        end
        local function lap()
            if not watch.start then return end
            local current=elapsed(watch,time())
            watch.count=watch.count+1
            table.insert(watch.laps,1,clock(current-watch.previous,true))
            if #watch.laps>5 then table.remove(watch.laps) end
            watch.previous=current
            redraw()
        end
        local watchButton=button(timePage,125,0,74,43,toggleWatch)
        local lapButton=button(timePage,205,0,65,43,lap)
        local resetWatch=button(timePage,276,0,48,43,function()
            watch={total=0,laps={},previous=0,count=0}
            redraw()
        end)
        local history=text(timePage,2,45,320,43,12,false,P.muted)
        history.TextWrapped=true
        local timerHelp=text(timePage,2,198,320,28,12,false,P.muted)
        local function resetTimer(t)
            t.due=nil
            t.remaining=t.duration
            t.input.Text=clock(t.duration)
            t.done=false
        end
        local function toggleTimer(t)
            local now=time()
            if t.due then
                t.remaining=math.max(0,t.due-now)
                t.due=nil
            else
                local value=duration(t.input.Text)
                if not value then
                    t.error=true
                    redraw()
                    return
                end
                if t.done or value~=t.duration or t.remaining<=0 then
                    t.duration=value
                    resetTimer(t)
                end
                t.input.Text=clock(value)
                t.due=now+t.remaining
                t.done=false
            end
            t.error=false
            redraw()
        end
        for i,t in ipairs(timers) do
            local y=91+(i-1)*53
            local timer=t
            t.face=text(timePage,2,y,97,46,17,true,P.white)
            t.input=field(timePage,100,y,80,46,false)
            t.input.Text=clock(t.duration)
            t.run=button(timePage,186,y,84,46,function() toggleTimer(timer) end)
            t.reset=button(timePage,276,y,48,46,function()
                timer.error=false
                resetTimer(timer)
                redraw()
            end)
            t.reset.Text="R"
        end
        resetWatch.Text="R"
        local function remaining(t,now)
            return math.ceil(t.due and math.max(0,t.due-now) or t.remaining)
        end
        local function renderTimers(now)
            watchFace.Text=clock(elapsed(watch,now),true)
            watchButton.Text=watch.start and tr("Pause","Pausa") or tr("Start","Iniciar")
            lapButton.Text=tr("Lap","Vuelta")
            lapButton.TextColor3=watch.start and P.white or P.muted
            history.Text=watch.count>0 and ("#"..watch.count.."  "..table.concat(watch.laps,"  /  ")) or tr("Lap times (last 5)","Últimas 5 vueltas")
            local invalid=false
            for i,t in ipairs(timers) do
                t.face.Text=i.."   "..clock(remaining(t,now))
                t.face.TextColor3=t.done and orange or (t.due and mint or P.white)
                t.input.TextEditable=not t.due
                t.input.TextColor3=t.due and P.muted or P.white
                t.run.Text=t.due and tr("Pause","Pausa") or tr("Start","Iniciar")
                invalid=invalid or t.error==true
            end
            timerHelp.Text=invalid and tr("Use 1–3600 s or 00:01–60:00.","Usa 1–3600 s o 00:01–60:00.") or
                tr("Enter seconds or mm:ss. R resets.","Segundos o mm:ss. R reinicia.")
            timerHelp.TextColor3=invalid and orange or P.muted
        end
        local practice=pages.practice
        local instruction=text(practice,2,0,320,28,13,false,P.white)
        local report=text(practice,2,137,320,43,14,true,P.white)
        local record=text(practice,2,181,320,41,13,false,P.muted)
        local function ready()
            reaction.state="wait"
            reaction.due=time()+math.random(130,360)/100
            reaction.started=nil
        end
        local pad=button(practice,0,32,324,101,function() end)
        pad.TextSize=19
        connect(pad.InputBegan,function(input)
            if not alive or not panel.Visible or page~="practice" or mini then return end
            if input.UserInputType~=Enum.UserInputType.Touch and input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
            if reaction.state=="wait" then
                reaction.early=reaction.early+1
                reaction.state="early"
            elseif reaction.state=="go" then
                local ms=math.max(1,math.floor((time()-reaction.started)*1000+.5))
                if ms>10000 then
                    reaction.state="late"
                else
                    table.insert(reaction.scores,ms)
                    reaction.state="next"
                    if #reaction.scores==5 then
                        local sorted=table.clone(reaction.scores)
                        table.sort(sorted)
                        reaction.median=sorted[3]
                        reaction.state="done"
                        if not saved.best or reaction.median<saved.best then
                            saved.best=reaction.median
                            reaction.saved=persist()
                        end
                    end
                end
            else
                if reaction.state=="done" then reaction={scores={},early=0} end
                ready()
            end
            redraw()
        end)
        local function renderPractice()
            local state=reaction.state
            instruction.Text=tr("Tap when you see GO. Five attempts.","Toca al ver YA. Cinco intentos.")
            pad.BackgroundColor3=state=="go" and mint or (state=="early" and orange or (state=="wait" and P.card2 or accent))
            pad.TextColor3=state=="wait" and P.white or P.bg
            if state=="wait" then pad.Text=tr("Wait...","Espera...")
            elseif state=="go" then pad.Text=tr("GO!","¡YA!")
            elseif state=="early" then pad.Text=tr("Too early. Retry","Antes de tiempo. Repite")
            elseif state=="late" then pad.Text=tr("Timed out. Retry","Tiempo agotado. Repite")
            elseif state=="done" then pad.Text=tr("New series","Otra serie")
            elseif state=="next" then pad.Text=tr("Next","Siguiente")
            else pad.Text=tr("Start","Empezar") end
            local n=#reaction.scores
            local last=n>0 and reaction.scores[n].." ms" or "--"
            report.Text=string.format("%d/5    %s: %s    %s: %d",n,tr("Last","Último"),last,tr("Early","Falsos"),reaction.early)
            record.Text=string.format("%s: %s    /    %s: %s",tr("Median","Mediana"),
                reaction.median and reaction.median.." ms" or "--",tr("Best","Récord"),
                saved.best and saved.best.." ms" or "--")
            if reaction.saved==false then record.Text=record.Text..tr(" (session)"," (sesión)") end
        end
        local notes=pages.notes
        local editor=field(notes,0,0,324,135,true)
        editor.Text=saved.note
        local noteStatus=text(notes,2,135,320,37,12,false,P.muted)
        local notice=nil
        local saveNote=button(notes,0,176,155,47,function()
            if not validNote(editor.Text) then notice="limit"
            else
                saved.note=editor.Text
                notice=persist() and "saved" or "memory"
            end
            redraw()
        end)
        local undoNote=button(notes,163,176,161,47,function()
            editor.Text=saved.note
            notice=nil
            redraw()
        end)
        connect(editor:GetPropertyChangedSignal("Text"),function() notice=nil end)
        local function renderNotes()
            editor.PlaceholderText=tr("Personal notes...","Notas personales...")
            saveNote.Text=tr("Save","Guardar")
            undoNote.Text=tr("Undo edits","Deshacer")
            local tooLong=not validNote(editor.Text) or notice=="limit"
            noteStatus.TextColor3=tooLong and orange or P.muted
            if tooLong then noteStatus.Text=tr("Maximum: 1000 bytes.","Máximo: 1000 bytes.")
            elseif notice=="saved" then noteStatus.Text=tr("Saved on this device.","Guardado en este dispositivo.")
            elseif notice=="memory" then noteStatus.Text=tr("Session only. Disk unavailable.","Solo esta sesión. Sin acceso al disco.")
            elseif editor.Text~=saved.note then noteStatus.Text=tr("Unsaved changes.","Cambios sin guardar.")
            else noteStatus.Text=tr("Local only. Never sent to chat.","Solo local. No se envía al chat.") end
        end
        redraw=function()
            if not alive or not panel.Visible then return end
            header.Text=tr("Tools","Herramientas").."  /  1.06"
            lang.Text=saved.es and "EN" or "ES"
            shrink.Text=mini and "+" or "-"
            for i,k in ipairs(order) do tabs[k].Text=tr(names[i][1],names[i][2]) end
            local now=time()
            if mini then
                if page=="time" then
                    compact.Text=string.format("%s    A %s    B %s",clock(elapsed(watch,now),true),
                        clock(remaining(timers[1],now)),clock(remaining(timers[2],now)))
                    compact.TextColor3=(timers[1].done or timers[2].done) and orange or mint
                else
                    compact.Text=metrics()..(run and string.format("   /   %.1fs",math.max(0,10-run.time)) or "")
                    compact.TextColor3=mint
                end
            elseif page=="stats" then renderStats()
            elseif page=="time" then renderTimers(now)
            elseif page=="practice" then renderPractice()
            else renderNotes() end
        end
        local refresh=0
        connect(RunService.RenderStepped,function(dt)
            if not alive then return end
            if not panel.Visible and not run and not timers[1].due and not timers[2].due then return end
            local now=time()
            for i,t in ipairs(timers) do
                if t.due and now>=t.due then
                    t.due=nil
                    t.remaining=0
                    t.done=true
                    notify(tr("Timer ","Temporizador ")..i..tr(" finished"," terminado"))
                end
            end
            if reaction.state=="wait" and now>=reaction.due then
                reaction.state="go"
                reaction.started=now
                redraw()
            elseif reaction.state=="go" and now-reaction.started>10 then
                reaction.state="late"
                redraw()
            end
            if dt<=0 then return end
            if run or (panel.Visible and (page=="stats" or (mini and page~="time"))) then
                frame(stats,dt)
                windowTime=windowTime+dt
                windowFrames=windowFrames+1
                if windowTime>=.5 then
                    fps=math.floor(windowFrames/windowTime+.5)
                    windowFrames,windowTime=0,0
                    lag=getPing()
                end
            end
            if run then
                frame(run,dt)
                if run.time>=10 then
                    if not baseline then baseline=run else comparison=run end
                    run=nil
                    notify(tr("FPS sample complete","Medición de FPS terminada"))
                end
            end
            refresh=refresh+dt
            if refresh>=.1 then
                refresh=0
                redraw()
            end
        end)
        return {
            open=function(name,small)
                if not alive then return end
                if isOpen then hideMenu() end
                anchor=nil
                show(name or "stats",small)
            end,
            toggle=function()
                if panel.Visible then closePanel()
                else
                    if isOpen then hideMenu() end
                    show(page,mini)
                end
            end,
            stop=function()
                closePanel()
                run=nil
                for _,t in ipairs(timers) do resetTimer(t) end
                watch={total=0,laps={},previous=0,count=0}
            end
        }
    end

    function Bindings.openTools(page,small)
        if not mainGui.Parent then return end
        if not settings.quickTools then settings.quickTools=newTools() end
        settings.quickTools.open(page,small)
    end
    function Bindings.addTools(tab)
        tab:CreateSection({name="Live diagnostics"})
        local function shortcut(title,page,small)
            tab:CreateButton({name=title,callback=function() Bindings.openTools(page,small) end})
        end
        shortcut("FPS, ping & 10 s graphics comparison","stats")
        shortcut("Compact FPS & ping","stats",true)
        tab:CreateSection({name="Time & practice"})
        shortcut("Stopwatch, laps & two timers","time")
        shortcut("Compact clocks","time",true)
        shortcut("Reaction test","practice")
        shortcut("Personal notes","notes")
        tab:CreateButton({name="Close panel & stop timers",callback=function()
            if settings.quickTools then settings.quickTools.stop() end
        end})
    end
end

function Bindings.startRayfield(mode)
    local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()
    assert(Rayfield, "Rayfield Gen2 did not load")
    local window = Rayfield:CreateWindow({
        name="SigmaSaken V2", theme="default",
        configuration={autoSave=false,autoLoad=false}
    })
    assert(window, "Rayfield window unavailable")
    settings.RayfieldWindow=window
    settings.SigmaEnv.SigmaSakenRayfieldV2=window
    local tabs, syncing = {}, {}
    local names={"Home","Player","Player Extras","Combat","Visuals","Camera","World","HUD","Audio","Config"}
    for _, name in ipairs(names) do tabs[name]=window:CreateTab({name=name}) end
    local toolsTab=window:CreateTab({name="Tools"})
    local extension=window:CreateTab({name="Script Extend"})
    local funTab=window:CreateTab({name="Fun"})
    local performanceTab=window:CreateTab({name="Performance"})
    local customizeTab=window:CreateTab({name="Customize UI"})
    local cfg=tabs.Config
    cfg:CreateSection({name="Profiles"})
    cfg:CreateInput({name="Config Name", value=Bindings.profileInput.Text,
        placeholder="MyConfig", forgetState=true, callback=function(v)
            if type(v)=="string" then Bindings.profileInput.Text=v end
        end})
    cfg:CreateButton({name="Next Saved Config", callback=function()
        Bindings.selectNextProfile()
        pcall(function() window:Notify({title="Selected profile",content=Bindings.profileInput.Text,duration=3}) end)
    end})
    -- Existing JSON profile store is authoritative. Rayfield's own auto-save is disabled.
    -- Hide obsolete classic-UI controls and duplicate nonessential shortcuts.
    -- Keep registered callbacks intact for legacy profiles and classic fallback.
    local skippedByPage={
        Home={["QUICK NAVIGATION"]=true,["Show controls"]=true},
        Config={["Window opacity"]=true,["UI scale"]=true,
            ["Recenter menu"]=true,["Restore default size"]=true,
            ["Accent Glow"]=true,["Change accent theme"]=true,
            ["Accent Theme"]=true,["Test animation"]=true,
            ["⚙  STYLE & CONTROLS"]=true}
    }
    local function isSkipped(page,title)
        return skippedByPage[page] and skippedByPage[page][title]==true
    end
    for _, def in ipairs(Bindings.controls) do
        local tab=tabs[def.page]
        if tab and not isSkipped(def.page,def.title) then
            local capture=def
            if capture.kind=="card" then
                tab:CreateText({name=capture.title,text=capture.description})
            elseif capture.kind=="toggle" then
                local key=capture.key
                local entry=Bindings.registry["Toggle:"..key]
                if entry then
                    local control=tab:CreateToggle({name=capture.title,description=capture.description,
                        flag="SigmaV2_"..key,value=settings[key]==true,forgetState=true,
                        callback=function(v)
                            if not syncing[key] and type(v)=="boolean" and settings[key]~=v then
                                entry.perform()
                                Bindings.uiFeedback(capture.title..(v and " ON" or " OFF"))
                            end
                        end})
                    local original=toggleRefresh[key]
                    toggleRefresh[key]=function()
                        if original then original() end
                        if control and control.value~=(settings[key]==true) then
                            syncing[key]=true
                            pcall(function() control:Set(settings[key]==true,true) end)
                            syncing[key]=nil
                        end
                    end
                end
            elseif capture.kind=="slider" and capture.apply then
                local id=capture.page..":"..capture.title
                local original=capture.apply
                local control=tab:CreateSlider({name=capture.title,
                    flag="SigmaV2_"..id,range={capture.minimum,capture.maximum},increment=1,
                    value=capture.value or capture.initial,forgetState=true,
                    callback=function(v) if not syncing[id] and type(v)=="number" then
                         original(v);Bindings.uiFeedback(capture.title..": "..tostring(v))
                     end end})
                capture.apply=function(v)
                    original(v)
                    if control then
                        syncing[id]=true
                        pcall(function() control:Set(capture.value,true) end)
                        syncing[id]=nil
                    end
                end
                sliderRefresh[capture.title]=capture.apply
            elseif capture.kind=="action" then
                local entry=Bindings.registry["Action:"..capture.page..":"..capture.title]
                if entry then
                    tab:CreateButton({name=capture.title,description=capture.description,
                    callback=function() entry.perform();Bindings.uiFeedback(capture.title) end})
                end
            end
        end
    end
    if mode=="PC" then
        local keys=window:CreateTab({name="Keybinds"})
        local selected
        local ids={}
        local options={}
        for _,entry in ipairs(Bindings.order) do
            if not isSkipped(entry.category,entry.title) then
                local name=entry.category.." / "..entry.title
                ids[name]=entry.id; table.insert(options,name)
            end
        end
        table.sort(options)
        keys:CreateDropdown({name="Function",options=options,forgetState=true,
            callback=function(v) selected=ids[type(v)=="table" and v[1] or v] end})
        keys:CreateInput({name="Key",placeholder="KeyCode name, e.g. F or LeftShift",forgetState=true,
            callback=function(v)
                if not selected or type(v)~="string" then return end
                if v=="" then Bindings.bindKey(selected,nil) else Bindings.bindKey(selected,v) end
            end})
        keys:CreateButton({name="Clear selected key",callback=function() if selected then Bindings.bindKey(selected,nil) end end})
    end
    Bindings.addCustomizeUI(customizeTab,window)
    customizeTab:CreateSection({name="Native Themes"})
    customizeTab:CreateDropdown({name="Rayfield Theme",options={"Default","Amethyst","Cobalt","Ember","Frost","Rose"},forgetState=true,
        callback=function(v)
            local theme=type(v)=="table" and v[1] or v
            if type(theme)=="string" then
                local ok=pcall(Bindings.applyExtend,"theme",string.lower(theme))
                if ok and Bindings.autoSave then Bindings.autoSave() end
            end
        end})
    cfg:CreateButton({name="Hide to optional Sigma launcher",callback=hideMenu})
    Bindings.addScriptExtend(extension,window,mode)
    Bindings.addFun(funTab)
    Bindings.addPerformance(performanceTab,window)
    Bindings.addTools(toolsTab)
    main.Visible=false
    floating.Visible=false
    isOpen=true
end

-- Start automatically; no selection screen.
function Bindings.launch()
    local mode=(UIS.KeyboardEnabled and UIS.MouseEnabled) and "PC" or "Mobile"
    applyDeviceLayout(mode)
    Bindings.reflow()
    local ok,err=pcall(function() Bindings.startRayfield(mode) end)
    if not ok then
        warn("SigmaSaken: Rayfield failed: "..tostring(err))
        if settings.RayfieldWindow then pcall(function() settings.RayfieldWindow:Unload() end) end
        settings.RayfieldWindow=nil
        settings.SigmaEnv.SigmaSakenRayfieldV2=nil
        isOpen=false
        showMenu()
        notify("Rayfield unavailable; using classic UI")
    end
    task.defer(Bindings.announceVersion)
    if not settings.CustomAutoLoaded then
        settings.CustomAutoLoaded=true
        if Bindings.autoLoad then Bindings.autoLoad() end
    end
end

-- Launch directly, using Rayfield's native loading and default appearance.
Bindings.launch()
print("SigmaSaken V2 Release 1.06 | Rayfield Gen2 Default | Made by xbolitas")
