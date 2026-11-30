-- ============================================================
-- ui/menu.lua  –  Ultra-Lightweight Native ScreenGui
-- ============================================================
-- Zero external dependencies. Pure Roblox Instance API.
-- Tab layout: Main | Farm | Sea | Fruit | Settings
-- Drag, toggle buttons, dropdowns — all native.
-- ============================================================

local Players    = game:GetService("Players")
local LP         = Players.LocalPlayer
local PG         = LP:WaitForChild("PlayerGui")

local Config     = require(script.Parent.Parent.core.config)
local Scheduler  = require(script.Parent.Parent.core.scheduler)
local Adapter    = require(script.Parent.Parent.core.adapter)
local Cache      = require(script.Parent.Parent.core.cache)

local Sea        = require(script.Parent.sea)

-- ── Palette ──────────────────────────────────────────────────
local CLR = {
    BG       = Color3.fromRGB(18, 18, 24),
    HEADER   = Color3.fromRGB(28, 28, 38),
    ACCENT   = Color3.fromRGB(80, 160, 255),
    ON       = Color3.fromRGB(50, 200, 100),
    OFF      = Color3.fromRGB(180, 60, 60),
    TEXT     = Color3.fromRGB(220, 220, 230),
    SUBTEXT  = Color3.fromRGB(140, 140, 160),
    TAB_SEL  = Color3.fromRGB(40, 40, 60),
    TAB_NRM  = Color3.fromRGB(22, 22, 32),
    BTN_NRM  = Color3.fromRGB(35, 35, 50),
    BTN_HOV  = Color3.fromRGB(50, 50, 72),
    BORDER   = Color3.fromRGB(55, 55, 80),
    DROP     = Color3.fromRGB(28, 28, 42),
}

local FONT   = Enum.Font.GothamBold
local FONT_L = Enum.Font.Gotham
local TS     = Enum.TextXAlignment

-- ── Helper: make a base Frame ─────────────────────────────────
local function mkFrame(parent, size, pos, color, zIndex)
    local f       = Instance.new("Frame")
    f.Size        = size
    f.Position    = pos
    f.BackgroundColor3 = color or CLR.BG
    f.BorderSizePixel  = 0
    f.ZIndex      = zIndex or 1
    f.Parent      = parent
    return f
end

local function mkLabel(parent, text, size, pos, color, font, xAlign, zIndex)
    local l = Instance.new("TextLabel")
    l.Size              = size
    l.Position          = pos
    l.BackgroundTransparency = 1
    l.Text              = text
    l.TextColor3        = color or CLR.TEXT
    l.Font              = font or FONT_L
    l.TextSize          = 13
    l.TextXAlignment    = xAlign or TS.Left
    l.ZIndex            = zIndex or 2
    l.Parent            = parent
    return l
end

local function mkButton(parent, text, size, pos, onClick, zIndex)
    local b = Instance.new("TextButton")
    b.Size              = size
    b.Position          = pos
    b.BackgroundColor3  = CLR.BTN_NRM
    b.BorderSizePixel   = 0
    b.Text              = text
    b.TextColor3        = CLR.TEXT
    b.Font              = FONT
    b.TextSize          = 12
    b.AutoButtonColor   = false
    b.ZIndex            = zIndex or 2
    b.Parent            = parent

    b.MouseEnter:Connect(function() b.BackgroundColor3 = CLR.BTN_HOV end)
    b.MouseLeave:Connect(function() b.BackgroundColor3 = CLR.BTN_NRM end)
    b.MouseButton1Click:Connect(onClick)
    return b
end

-- ── Toggle button ─────────────────────────────────────────────
-- Returns button instance; call .update() to refresh color/text
local function mkToggle(parent, label, featureKey, size, pos, zIndex)
    local row = mkFrame(parent, size, pos, CLR.BG, zIndex)
    row.BackgroundTransparency = 1

    mkLabel(row, label, UDim2.new(0.6,0,1,0), UDim2.new(0,0,0,0),
        CLR.TEXT, FONT_L, TS.Left, (zIndex or 2)+1)

    local btn = Instance.new("TextButton")
    btn.Size             = UDim2.new(0, 68, 0, 22)
    btn.Position         = UDim2.new(1,-68,0.5,-11)
    btn.BorderSizePixel  = 0
    btn.Font             = FONT
    btn.TextSize         = 12
    btn.AutoButtonColor  = false
    btn.ZIndex           = (zIndex or 2) + 1
    btn.Parent           = row

    local function refresh()
        local on = Config.Features[featureKey]
        btn.Text             = on and "ON" or "OFF"
        btn.BackgroundColor3 = on and CLR.ON or CLR.OFF
        btn.TextColor3       = Color3.new(1,1,1)
    end
    refresh()

    btn.MouseButton1Click:Connect(function()
        Config.Features[featureKey] = not Config.Features[featureKey]
        refresh()
    end)

    return { frame=row, refresh=refresh }
end

-- ── Dropdown ──────────────────────────────────────────────────
local function mkDropdown(parent, label, options, getter, setter, size, pos, zIndex)
    local row = mkFrame(parent, size, pos, CLR.BG, zIndex)
    row.BackgroundTransparency = 1

    mkLabel(row, label, UDim2.new(0.5,0,1,0), UDim2.new(0,0,0,0),
        CLR.SUBTEXT, FONT_L, TS.Left, (zIndex or 2)+1)

    local dispBtn = Instance.new("TextButton")
    dispBtn.Size             = UDim2.new(0, 130, 0, 22)
    dispBtn.Position         = UDim2.new(1,-130,0.5,-11)
    dispBtn.BackgroundColor3 = CLR.DROP
    dispBtn.BorderSizePixel  = 0
    dispBtn.Font             = FONT_L
    dispBtn.TextSize         = 11
    dispBtn.AutoButtonColor  = false
    dispBtn.TextColor3       = CLR.TEXT
    dispBtn.Text             = getter()
    dispBtn.TextTruncate     = Enum.TextTruncate.AtEnd
    dispBtn.ZIndex           = (zIndex or 2) + 1
    dispBtn.Parent           = row

    -- Build dropdown list (shown below button)
    local listFrame = mkFrame(PG, UDim2.new(0, 130, 0, #options * 24 + 4),
        UDim2.new(0,0,0,0), CLR.DROP, 20)
    listFrame.Visible = false
    local uiList = Instance.new("UIListLayout")
    uiList.SortOrder = Enum.SortOrder.LayoutOrder
    uiList.Parent    = listFrame

    for _, opt in ipairs(options) do
        local entry = Instance.new("TextButton")
        entry.Size            = UDim2.new(1,0,0,22)
        entry.BackgroundColor3= CLR.DROP
        entry.BorderSizePixel = 0
        entry.Text            = opt
        entry.TextColor3      = CLR.TEXT
        entry.Font            = FONT_L
        entry.TextSize        = 11
        entry.AutoButtonColor = false
        entry.ZIndex          = 21
        entry.Parent          = listFrame
        entry.MouseEnter:Connect(function() entry.BackgroundColor3 = CLR.BTN_HOV end)
        entry.MouseLeave:Connect(function() entry.BackgroundColor3 = CLR.DROP    end)
        entry.MouseButton1Click:Connect(function()
            setter(opt)
            dispBtn.Text     = opt
            listFrame.Visible= false
        end)
    end

    dispBtn.MouseButton1Click:Connect(function()
        -- Position list under button
        local abs = dispBtn.AbsolutePosition
        listFrame.Position = UDim2.new(0, abs.X, 0, abs.Y + 26)
        listFrame.Visible  = not listFrame.Visible
    end)

    -- Close on outside click
    game:GetService("UserInputService").InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            task.defer(function()
                if listFrame.Visible then listFrame.Visible = false end
            end)
        end
    end)

    return { dispBtn=dispBtn, listFrame=listFrame }
end

-- ══════════════════════════════════════════════════════════════
-- BUILD GUI
-- ══════════════════════════════════════════════════════════════
local Menu = {}
Menu._gui  = nil
Menu._connections = {}

local function track(c) table.insert(Menu._connections, c) return c end

function Menu.build()
    -- Destroy previous
    local old = PG:FindFirstChild("BF_Menu")
    if old then old:Destroy() end

    -- Root ScreenGui
    local sg = Instance.new("ScreenGui")
    sg.Name              = "BF_Menu"
    sg.ResetOnSpawn      = false
    sg.ZIndexBehavior    = Enum.ZIndexBehavior.Sibling
    sg.IgnoreGuiInset    = true
    sg.Parent            = PG
    Menu._gui = sg

    -- ── Main window ──────────────────────────────────────────
    local WIN_W, WIN_H = 380, 440
    local win = mkFrame(sg, UDim2.new(0, WIN_W, 0, WIN_H),
        UDim2.new(0, 80, 0, 80), CLR.BG, 1)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0,8)
    corner.Parent = win

    local stroke = Instance.new("UIStroke")
    stroke.Color     = CLR.BORDER
    stroke.Thickness = 1
    stroke.Parent    = win

    -- ── Title bar ─────────────────────────────────────────────
    local titleBar = mkFrame(win, UDim2.new(1,0,0,36),
        UDim2.new(0,0,0,0), CLR.HEADER, 2)
    local tc2 = Instance.new("UICorner")
    tc2.CornerRadius = UDim.new(0,8)
    tc2.Parent = titleBar

    -- Mask bottom corners of titlebar
    local mask = mkFrame(win, UDim2.new(1,0,0,8),
        UDim2.new(0,0,0,28), CLR.HEADER, 2)

    mkLabel(titleBar, "🍊  Blox Fruits Script",
        UDim2.new(1,-80,1,0), UDim2.new(0,12,0,0),
        CLR.ACCENT, FONT, TS.Left, 3)

    -- Sea indicator
    local seaLbl = mkLabel(titleBar, "Sea "..Adapter.getSea(),
        UDim2.new(0,60,1,0), UDim2.new(1,-135,0,0),
        CLR.SUBTEXT, FONT_L, TS.Right, 3)

    -- Close button
    local closeBtn = mkButton(titleBar, "✕",
        UDim2.new(0,30,0,24), UDim2.new(1,-36,0,6),
        function() win.Visible = false end, 3)
    closeBtn.BackgroundColor3 = CLR.OFF
    closeBtn.TextSize         = 14

    -- Status bar
    local statusLbl = mkLabel(win, "● Idle",
        UDim2.new(1,-12,0,18), UDim2.new(0,8,0,38),
        CLR.SUBTEXT, FONT_L, TS.Left, 2)

    -- Refresh status every 0.5 s
    track(game:GetService("RunService").Heartbeat:Connect(function()
        local task_ = Scheduler.currentTask()
        if task_ then
            statusLbl.Text       = "● " .. task_
            statusLbl.TextColor3 = CLR.ON
        else
            statusLbl.Text       = "● Idle"
            statusLbl.TextColor3 = CLR.SUBTEXT
        end
        seaLbl.Text = "Sea " .. Adapter.getSea()
    end))

    -- ── Tab bar ───────────────────────────────────────────────
    local TABS = {"Main","Farm","Sea","Fruit","Settings"}
    local tabBar = mkFrame(win, UDim2.new(1,0,0,30),
        UDim2.new(0,0,0,58), CLR.HEADER, 2)
    local tabBtns  = {}
    local tabPages = {}

    local tabW = WIN_W / #TABS

    -- Content area
    local content = mkFrame(win, UDim2.new(1,-16,1,-100),
        UDim2.new(0,8,0,92), CLR.BG, 2)
    content.ClipsDescendants = true

    local function selectTab(name)
        for _, t in pairs(TABS) do
            tabBtns[t].BackgroundColor3 = t == name and CLR.TAB_SEL or CLR.TAB_NRM
            tabPages[t].Visible         = t == name
        end
    end

    for i, name in ipairs(TABS) do
        local tb = Instance.new("TextButton")
        tb.Size             = UDim2.new(0, tabW, 1, 0)
        tb.Position         = UDim2.new(0, (i-1)*tabW, 0, 0)
        tb.BackgroundColor3 = i == 1 and CLR.TAB_SEL or CLR.TAB_NRM
        tb.BorderSizePixel  = 0
        tb.Text             = name
        tb.TextColor3       = CLR.TEXT
        tb.Font             = FONT
        tb.TextSize         = 11
        tb.AutoButtonColor  = false
        tb.ZIndex           = 3
        tb.Parent           = tabBar
        tabBtns[name] = tb

        local page = mkFrame(content, UDim2.new(1,0,1,0),
            UDim2.new(0,0,0,0), CLR.BG, 3)
        page.Visible = i == 1
        tabPages[name] = page

        local scroll = Instance.new("ScrollingFrame")
        scroll.Size                   = UDim2.new(1,0,1,0)
        scroll.Position               = UDim2.new(0,0,0,0)
        scroll.BackgroundTransparency = 1
        scroll.ScrollBarThickness     = 3
        scroll.ScrollBarImageColor3   = CLR.BORDER
        scroll.CanvasSize             = UDim2.new(0,0,0,0)
        scroll.AutomaticCanvasSize    = Enum.AutomaticSize.Y
        scroll.ZIndex                 = 4
        scroll.Parent                 = page

        local uiList = Instance.new("UIListLayout")
        uiList.Padding   = UDim.new(0,5)
        uiList.SortOrder = Enum.SortOrder.LayoutOrder
        uiList.Parent    = scroll
        tabPages[name] = scroll  -- replace page ref with scroll

        tb.MouseButton1Click:Connect(function() selectTab(name) end)
    end

    -- ── Helper: add section header to a tab ──────────────────
    local function section(tabName, text)
        local s = mkLabel(tabPages[tabName], "  " .. text,
            UDim2.new(1,0,0,22), UDim2.new(0,0,0,0),
            CLR.ACCENT, FONT, TS.Left, 5)
        s.BackgroundColor3 = CLR.HEADER
        s.BackgroundTransparency = 0
        s.LayoutOrder = 1
        return s
    end

    local function toggle(tabName, label, featureKey, order)
        local row = mkFrame(tabPages[tabName], UDim2.new(1,0,0,30),
            UDim2.new(0,0,0,0), CLR.BG, 4)
        row.BackgroundTransparency = 1
        row.LayoutOrder = order or 2
        mkToggle(row, label, featureKey,
            UDim2.new(1,0,1,0), UDim2.new(0,0,0,0), 5)
    end

    -- ════════════════════════════════
    -- TAB: Main
    -- ════════════════════════════════
    section("Main","Auto Features")
    toggle("Main","🌊  Auto Sea Event",    "AutoSeaEvent",    2)
    toggle("Main","⚔️  Auto Raid",          "AutoRaid",        3)
    toggle("Main","🛒  Auto Buy Chip",      "AutoBuyChip",     4)
    toggle("Main","🌟  Auto Elite Hunter",  "AutoEliteHunter", 5)
    toggle("Main","📈  Auto Level Farm",    "AutoLevelFarm",   6)
    toggle("Main","👹  Auto Mob/Boss Farm", "AutoMobBoss",     7)
    toggle("Main","🫐  Berry Farm",         "BerryFarm",       8)
    toggle("Main","🍎  Auto Grab Fruit",    "AutoGrabFruit",   9)
    toggle("Main","🔭  Fruit Sniper",       "FruitSniper",     10)

    -- ════════════════════════════════
    -- TAB: Farm
    -- ════════════════════════════════
    section("Farm","Level Farm Options")

    -- Auto Quest toggle
    local aqRow = mkFrame(tabPages["Farm"],UDim2.new(1,0,0,30),UDim2.new(0,0,0,0),CLR.BG,4)
    aqRow.BackgroundTransparency = 1; aqRow.LayoutOrder = 2
    mkLabel(aqRow,"Auto Quest",UDim2.new(0.6,0,1,0),UDim2.new(0,0,0,0),CLR.TEXT,FONT_L,TS.Left,5)
    local aqBtn = Instance.new("TextButton")
    aqBtn.Size=UDim2.new(0,68,0,22); aqBtn.Position=UDim2.new(1,-68,0.5,-11)
    aqBtn.BackgroundColor3 = Config.Farm.AutoQuest and CLR.ON or CLR.OFF
    aqBtn.BorderSizePixel=0; aqBtn.Font=FONT; aqBtn.TextSize=12; aqBtn.AutoButtonColor=false
    aqBtn.Text = Config.Farm.AutoQuest and "ON" or "OFF"; aqBtn.TextColor3=Color3.new(1,1,1)
    aqBtn.ZIndex=5; aqBtn.Parent=aqRow
    aqBtn.MouseButton1Click:Connect(function()
        Config.Farm.AutoQuest = not Config.Farm.AutoQuest
        aqBtn.Text = Config.Farm.AutoQuest and "ON" or "OFF"
        aqBtn.BackgroundColor3 = Config.Farm.AutoQuest and CLR.ON or CLR.OFF
    end)

    section("Farm","Mob/Boss Target")

    -- Target input field
    local tgtRow = mkFrame(tabPages["Farm"],UDim2.new(1,0,0,30),UDim2.new(0,0,0,0),CLR.BG,4)
    tgtRow.BackgroundTransparency = 1; tgtRow.LayoutOrder = 4
    mkLabel(tgtRow,"Target Name",UDim2.new(0.4,0,1,0),UDim2.new(0,0,0,0),CLR.SUBTEXT,FONT_L,TS.Left,5)
    local tgtBox = Instance.new("TextBox")
    tgtBox.Size=UDim2.new(0,160,0,22); tgtBox.Position=UDim2.new(1,-165,0.5,-11)
    tgtBox.BackgroundColor3=CLR.DROP; tgtBox.BorderSizePixel=0
    tgtBox.Text=Config.MobBoss.Target; tgtBox.TextColor3=CLR.TEXT
    tgtBox.Font=FONT_L; tgtBox.TextSize=12; tgtBox.ZIndex=5; tgtBox.Parent=tgtRow
    tgtBox.FocusLost:Connect(function()
        Config.MobBoss.Target = tgtBox.Text
    end)

    section("Farm","Elite Hunter Target")
    local eRow = mkFrame(tabPages["Farm"],UDim2.new(1,0,0,30),UDim2.new(0,0,0,0),CLR.BG,4)
    eRow.BackgroundTransparency=1; eRow.LayoutOrder=6
    mkLabel(eRow,"Boss",UDim2.new(0.4,0,1,0),UDim2.new(0,0,0,0),CLR.SUBTEXT,FONT_L,TS.Left,5)
    local eliteNames = {}
    for k in pairs(Config.Elite.Targets) do eliteNames[#eliteNames+1]=k end
    table.sort(eliteNames)
    mkDropdown(eRow,"",eliteNames,
        function() return Config.Elite.Target end,
        function(v) Config.Elite.Target = v end,
        UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),5)

    -- ════════════════════════════════
    -- TAB: Sea
    -- ════════════════════════════════
    section("Sea","Sea Event Target")
    local seaTargets = Sea.getTargetList()
    local seaNames   = {}
    for _, v in ipairs(seaTargets) do seaNames[#seaNames+1] = v.id end

    local seaRow = mkFrame(tabPages["Sea"],UDim2.new(1,0,0,30),UDim2.new(0,0,0,0),CLR.BG,4)
    seaRow.BackgroundTransparency=1; seaRow.LayoutOrder=2
    mkDropdown(seaRow,"Target",seaNames,
        function() return Config.Sea.Target end,
        function(v) Config.Sea.Target=v end,
        UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),5)

    local swimRow = mkFrame(tabPages["Sea"],UDim2.new(1,0,0,30),UDim2.new(0,0,0,0),CLR.BG,4)
    swimRow.BackgroundTransparency=1; swimRow.LayoutOrder=3
    mkLabel(swimRow,"Auto Swim Off",UDim2.new(0.6,0,1,0),UDim2.new(0,0,0,0),CLR.TEXT,FONT_L,TS.Left,5)
    local swBtn=Instance.new("TextButton")
    swBtn.Size=UDim2.new(0,68,0,22); swBtn.Position=UDim2.new(1,-68,0.5,-11)
    swBtn.BackgroundColor3=Config.Sea.AutoSwimOff and CLR.ON or CLR.OFF
    swBtn.BorderSizePixel=0; swBtn.Font=FONT; swBtn.TextSize=12; swBtn.AutoButtonColor=false
    swBtn.Text=Config.Sea.AutoSwimOff and "ON" or "OFF"; swBtn.TextColor3=Color3.new(1,1,1)
    swBtn.ZIndex=5; swBtn.Parent=swimRow
    swBtn.MouseButton1Click:Connect(function()
        Config.Sea.AutoSwimOff=not Config.Sea.AutoSwimOff
        swBtn.Text=Config.Sea.AutoSwimOff and "ON" or "OFF"
        swBtn.BackgroundColor3=Config.Sea.AutoSwimOff and CLR.ON or CLR.OFF
    end)

    -- ════════════════════════════════
    -- TAB: Fruit
    -- ════════════════════════════════
    section("Fruit","Fruit Options")
    toggle("Fruit","Auto Store on Grab", "AutoGrabFruit", 2)  -- re-uses feat key; config.Fruit.AutoStore toggled separately

    local asRow=mkFrame(tabPages["Fruit"],UDim2.new(1,0,0,30),UDim2.new(0,0,0,0),CLR.BG,4)
    asRow.BackgroundTransparency=1; asRow.LayoutOrder=3
    mkLabel(asRow,"Auto Store Fruit",UDim2.new(0.6,0,1,0),UDim2.new(0,0,0,0),CLR.TEXT,FONT_L,TS.Left,5)
    local asBtn=Instance.new("TextButton")
    asBtn.Size=UDim2.new(0,68,0,22); asBtn.Position=UDim2.new(1,-68,0.5,-11)
    asBtn.BackgroundColor3=Config.Fruit.AutoStore and CLR.ON or CLR.OFF
    asBtn.BorderSizePixel=0; asBtn.Font=FONT; asBtn.TextSize=12; asBtn.AutoButtonColor=false
    asBtn.Text=Config.Fruit.AutoStore and "ON" or "OFF"; asBtn.TextColor3=Color3.new(1,1,1)
    asBtn.ZIndex=5; asBtn.Parent=asRow
    asBtn.MouseButton1Click:Connect(function()
        Config.Fruit.AutoStore=not Config.Fruit.AutoStore
        asBtn.Text=Config.Fruit.AutoStore and "ON" or "OFF"
        asBtn.BackgroundColor3=Config.Fruit.AutoStore and CLR.ON or CLR.OFF
    end)

    local gaRow=mkFrame(tabPages["Fruit"],UDim2.new(1,0,0,30),UDim2.new(0,0,0,0),CLR.BG,4)
    gaRow.BackgroundTransparency=1; gaRow.LayoutOrder=4
    mkLabel(gaRow,"Grab All Fruits",UDim2.new(0.6,0,1,0),UDim2.new(0,0,0,0),CLR.TEXT,FONT_L,TS.Left,5)
    local gaBtn=Instance.new("TextButton")
    gaBtn.Size=UDim2.new(0,68,0,22); gaBtn.Position=UDim2.new(1,-68,0.5,-11)
    gaBtn.BackgroundColor3=Config.Fruit.GrabAll and CLR.ON or CLR.OFF
    gaBtn.BorderSizePixel=0; gaBtn.Font=FONT; gaBtn.TextSize=12; gaBtn.AutoButtonColor=false
    gaBtn.Text=Config.Fruit.GrabAll and "ON" or "OFF"; gaBtn.TextColor3=Color3.new(1,1,1)
    gaBtn.ZIndex=5; gaBtn.Parent=gaRow
    gaBtn.MouseButton1Click:Connect(function()
        Config.Fruit.GrabAll=not Config.Fruit.GrabAll
        gaBtn.Text=Config.Fruit.GrabAll and "ON" or "OFF"
        gaBtn.BackgroundColor3=Config.Fruit.GrabAll and CLR.ON or CLR.OFF
    end)

    section("Fruit","Sniper List (comma-separated)")
    local spRow=mkFrame(tabPages["Fruit"],UDim2.new(1,0,0,30),UDim2.new(0,0,0,0),CLR.BG,4)
    spRow.BackgroundTransparency=1; spRow.LayoutOrder=6
    local spBox=Instance.new("TextBox")
    spBox.Size=UDim2.new(1,-8,0,24); spBox.Position=UDim2.new(0,4,0.5,-12)
    spBox.BackgroundColor3=CLR.DROP; spBox.BorderSizePixel=0
    spBox.Text="Leopard,Dragon,Kitsune"; spBox.TextColor3=CLR.TEXT
    spBox.Font=FONT_L; spBox.TextSize=11; spBox.ZIndex=5; spBox.Parent=spRow
    spBox.FocusLost:Connect(function()
        table.wipe(Config.Fruit.SniperList)
        for name in spBox.Text:gmatch("[^,]+") do
            Config.Fruit.SniperList[name:match("^%s*(.-)%s*$")] = true
        end
    end)

    -- ════════════════════════════════
    -- TAB: Settings
    -- ════════════════════════════════
    section("Settings","Movement")
    local spRow2=mkFrame(tabPages["Settings"],UDim2.new(1,0,0,30),UDim2.new(0,0,0,0),CLR.BG,4)
    spRow2.BackgroundTransparency=1; spRow2.LayoutOrder=2
    mkLabel(spRow2,"Flight Speed",UDim2.new(0.5,0,1,0),UDim2.new(0,0,0,0),CLR.TEXT,FONT_L,TS.Left,5)
    local spBox2=Instance.new("TextBox")
    spBox2.Size=UDim2.new(0,80,0,22); spBox2.Position=UDim2.new(1,-84,0.5,-11)
    spBox2.BackgroundColor3=CLR.DROP; spBox2.BorderSizePixel=0
    spBox2.Text=tostring(Config.Movement.FlightSpeed); spBox2.TextColor3=CLR.TEXT
    spBox2.Font=FONT_L; spBox2.TextSize=12; spBox2.ZIndex=5; spBox2.Parent=spRow2
    spBox2.FocusLost:Connect(function()
        local v=tonumber(spBox2.Text)
        if v then Config.Movement.FlightSpeed=math.clamp(v,260,295) end
        spBox2.Text=tostring(Config.Movement.FlightSpeed)
    end)

    -- Noclip toggle
    local ncRow=mkFrame(tabPages["Settings"],UDim2.new(1,0,0,30),UDim2.new(0,0,0,0),CLR.BG,4)
    ncRow.BackgroundTransparency=1; ncRow.LayoutOrder=3
    mkLabel(ncRow,"Noclip",UDim2.new(0.6,0,1,0),UDim2.new(0,0,0,0),CLR.TEXT,FONT_L,TS.Left,5)
    local ncBtn=Instance.new("TextButton")
    ncBtn.Size=UDim2.new(0,68,0,22); ncBtn.Position=UDim2.new(1,-68,0.5,-11)
    ncBtn.BackgroundColor3=Config.Movement.NoclipEnabled and CLR.ON or CLR.OFF
    ncBtn.BorderSizePixel=0; ncBtn.Font=FONT; ncBtn.TextSize=12; ncBtn.AutoButtonColor=false
    ncBtn.Text=Config.Movement.NoclipEnabled and "ON" or "OFF"; ncBtn.TextColor3=Color3.new(1,1,1)
    ncBtn.ZIndex=5; ncBtn.Parent=ncRow
    ncBtn.MouseButton1Click:Connect(function()
        local Movement2 = require(script.Parent.Parent.core.movement)
        Config.Movement.NoclipEnabled=not Config.Movement.NoclipEnabled
        Movement2.setNoclip(Config.Movement.NoclipEnabled)
        ncBtn.Text=Config.Movement.NoclipEnabled and "ON" or "OFF"
        ncBtn.BackgroundColor3=Config.Movement.NoclipEnabled and CLR.ON or CLR.OFF
    end)

    section("Settings","Combat")
    -- Weapon type dropdown
    local wpnRow=mkFrame(tabPages["Settings"],UDim2.new(1,0,0,30),UDim2.new(0,0,0,0),CLR.BG,4)
    wpnRow.BackgroundTransparency=1; wpnRow.LayoutOrder=5
    mkDropdown(wpnRow,"Weapon",{"Melee","Sword","BloxFruit"},
        function() return Config.Combat.WeaponType end,
        function(v) Config.Combat.WeaponType=v end,
        UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),5)

    -- Auto Buso toggle
    local busoRow=mkFrame(tabPages["Settings"],UDim2.new(1,0,0,30),UDim2.new(0,0,0,0),CLR.BG,4)
    busoRow.BackgroundTransparency=1; busoRow.LayoutOrder=6
    mkLabel(busoRow,"Auto Buso Haki",UDim2.new(0.6,0,1,0),UDim2.new(0,0,0,0),CLR.TEXT,FONT_L,TS.Left,5)
    local bbBtn=Instance.new("TextButton")
    bbBtn.Size=UDim2.new(0,68,0,22); bbBtn.Position=UDim2.new(1,-68,0.5,-11)
    bbBtn.BackgroundColor3=Config.Combat.AutoBuso and CLR.ON or CLR.OFF
    bbBtn.BorderSizePixel=0; bbBtn.Font=FONT; bbBtn.TextSize=12; bbBtn.AutoButtonColor=false
    bbBtn.Text=Config.Combat.AutoBuso and "ON" or "OFF"; bbBtn.TextColor3=Color3.new(1,1,1)
    bbBtn.ZIndex=5; bbBtn.Parent=busoRow
    bbBtn.MouseButton1Click:Connect(function()
        Config.Combat.AutoBuso=not Config.Combat.AutoBuso
        bbBtn.Text=Config.Combat.AutoBuso and "ON" or "OFF"
        bbBtn.BackgroundColor3=Config.Combat.AutoBuso and CLR.ON or CLR.OFF
    end)

    section("Settings","System")
    -- Re-execute / cleanup
    mkButton(tabPages["Settings"],"🔄  Re-Execute (Clean)",
        UDim2.new(1,-8,0,28),UDim2.new(0,4,0,0),
        function()
            if getgenv and getgenv().BF_CLEANUP then getgenv().BF_CLEANUP() end
        end, 5).LayoutOrder=8

    -- ── Draggable title bar ──────────────────────────────────
    local dragging, dragStart, startPos
    titleBar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging  = true
            dragStart = inp.Position
            startPos  = win.Position
        end
    end)
    game:GetService("UserInputService").InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = inp.Position - dragStart
            win.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    game:GetService("UserInputService").InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    -- Minimise toggle with RightShift
    track(game:GetService("UserInputService").InputBegan:Connect(function(inp, gp)
        if gp then return end
        if inp.KeyCode == Enum.KeyCode.RightShift then
            win.Visible = not win.Visible
        end
    end))

    return sg
end

function Menu.destroy()
    for _, c in ipairs(Menu._connections) do pcall(function() c:Disconnect() end) end
    table.wipe(Menu._connections)
    if Menu._gui then Menu._gui:Destroy(); Menu._gui = nil end
end

return Menu
