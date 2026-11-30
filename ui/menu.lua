-- ============================================================
-- ui/menu.lua  –  Ultra-Lightweight Native ScreenGui
-- ============================================================
-- Zero third-party UI libraries. Uses getgenv().BF_REQUIRE.
-- Safely parents ScreenGui: gethui() -> CoreGui -> PlayerGui.
-- Opens visible by default on load; RightShift toggles.
-- ============================================================

local Config    = getgenv().BF_REQUIRE("core/config.lua")
local Scheduler = getgenv().BF_REQUIRE("core/scheduler.lua")
local Adapter   = getgenv().BF_REQUIRE("core/adapter.lua")
local Cache     = getgenv().BF_REQUIRE("core/cache.lua")
local Movement  = getgenv().BF_REQUIRE("core/movement.lua")
local World     = getgenv().BF_REQUIRE("modules/world.lua")

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LP               = Players.LocalPlayer

-- ── Safe GUI Container Resolution ────────────────────────────
local function getGuiParent()
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then
            return hui
        end
    end
    local okCore, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if okCore and coreGui then
        return coreGui
    end
    return LP:WaitForChild("PlayerGui")
end

-- ── Palette ──────────────────────────────────────────────────
local CLR = {
    BG      = Color3.fromRGB(18, 18, 24),
    HEADER  = Color3.fromRGB(28, 28, 38),
    ACCENT  = Color3.fromRGB(80, 160, 255),
    ON      = Color3.fromRGB(50, 200, 100),
    OFF     = Color3.fromRGB(180, 60, 60),
    TEXT    = Color3.fromRGB(225, 225, 235),
    SUBTEXT = Color3.fromRGB(145, 145, 165),
    TAB_SEL = Color3.fromRGB(44, 44, 66),
    TAB_NRM = Color3.fromRGB(22, 22, 32),
    BTN_NRM = Color3.fromRGB(36, 36, 52),
    BTN_HOV = Color3.fromRGB(54, 54, 78),
    BORDER  = Color3.fromRGB(58, 58, 84),
    DROP    = Color3.fromRGB(26, 26, 40),
}

local FONT   = Enum.Font.GothamBold
local FONT_L = Enum.Font.Gotham
local TS     = Enum.TextXAlignment

local Menu = {}
Menu._gui         = nil
Menu._connections = {}

local function track(c)
    table.insert(Menu._connections, c)
    return c
end

-- ── UI Primitives ────────────────────────────────────────────
local function mkFrame(parent, size, pos, color, zIndex)
    local f = Instance.new("Frame")
    f.Size             = size
    f.Position         = pos
    f.BackgroundColor3 = color or CLR.BG
    f.BorderSizePixel  = 0
    f.ZIndex           = zIndex or 1
    f.Parent           = parent
    return f
end

local function mkLabel(parent, text, size, pos, color, font, xAlign, zIndex)
    local l = Instance.new("TextLabel")
    l.Size                   = size
    l.Position               = pos
    l.BackgroundTransparency = 1
    l.Text                   = text
    l.TextColor3             = color or CLR.TEXT
    l.Font                   = font or FONT_L
    l.TextSize               = 12
    l.TextXAlignment         = xAlign or TS.Left
    l.TextTruncate           = Enum.TextTruncate.AtEnd
    l.ZIndex                 = zIndex or 2
    l.Parent                 = parent
    return l
end

local function mkButton(parent, text, size, pos, onClick, zIndex)
    local b = Instance.new("TextButton")
    b.Size             = size
    b.Position         = pos
    b.BackgroundColor3 = CLR.BTN_NRM
    b.BorderSizePixel  = 0
    b.Text             = text
    b.TextColor3       = CLR.TEXT
    b.Font             = FONT
    b.TextSize         = 12
    b.AutoButtonColor  = false
    b.ZIndex           = zIndex or 2
    b.Parent           = parent
    track(b.MouseEnter:Connect(function() b.BackgroundColor3 = CLR.BTN_HOV end))
    track(b.MouseLeave:Connect(function() b.BackgroundColor3 = CLR.BTN_NRM end))
    track(b.MouseButton1Click:Connect(onClick))
    return b
end

-- ══════════════════════════════════════════════════════════════
-- BUILD MENU
-- ══════════════════════════════════════════════════════════════
function Menu.build()
    Menu.destroy()

    local guiParent = getGuiParent()
    pcall(function()
        local old = guiParent:FindFirstChild("BF_Menu")
        if old then old:Destroy() end
    end)

    local sg = Instance.new("ScreenGui")
    sg.Name           = "BF_Menu"
    sg.Enabled        = true
    sg.ResetOnSpawn   = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.IgnoreGuiInset = true

    local parentOk = pcall(function()
        sg.Parent = guiParent
    end)
    if not parentOk then
        sg.Parent = LP:WaitForChild("PlayerGui")
    end
    Menu._gui = sg

    -- Main window (visible by default on load)
    local WIN_W, WIN_H = 420, 450
    local win = mkFrame(sg, UDim2.new(0, WIN_W, 0, WIN_H), UDim2.new(0.5, -WIN_W / 2, 0.5, -WIN_H / 2), CLR.BG, 1)
    win.Visible = true

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = win

    local stroke = Instance.new("UIStroke")
    stroke.Color     = CLR.BORDER
    stroke.Thickness = 1
    stroke.Parent    = win

    -- ── Title Bar ────────────────────────────────────────────
    local titleBar = mkFrame(win, UDim2.new(1, 0, 0, 36), UDim2.new(0, 0, 0, 0), CLR.HEADER, 2)
    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(0, 8)
    tc.Parent = titleBar
    mkFrame(win, UDim2.new(1, 0, 0, 8), UDim2.new(0, 0, 0, 28), CLR.HEADER, 2)

    mkLabel(titleBar, "Blox Fruits  |  Zero-Lag FSM", UDim2.new(1, -150, 1, 0), UDim2.new(0, 12, 0, 0),
        CLR.ACCENT, FONT, TS.Left, 3)

    local seaLbl = mkLabel(titleBar, "Sea " .. Adapter.getSea(), UDim2.new(0, 56, 1, 0), UDim2.new(1, -104, 0, 0),
        CLR.SUBTEXT, FONT_L, TS.Right, 3)

    local closeBtn = mkButton(titleBar, "X", UDim2.new(0, 28, 0, 24), UDim2.new(1, -34, 0, 6), function()
        win.Visible = false
    end, 3)
    closeBtn.BackgroundColor3 = CLR.OFF

    -- ── Status Bar ───────────────────────────────────────────
    local statusLbl = mkLabel(win, "Status: Idle", UDim2.new(1, -16, 0, 18), UDim2.new(0, 10, 0, 38),
        CLR.SUBTEXT, FONT_L, TS.Left, 2)

    local statusAcc = 0
    track(RunService.Heartbeat:Connect(function(dt)
        statusAcc = statusAcc + dt
        if statusAcc < 0.25 then return end
        statusAcc = 0
        local current = Scheduler.currentTask()
        if current then
            statusLbl.Text       = "Active: " .. current
            statusLbl.TextColor3 = CLR.ON
        else
            statusLbl.Text       = "Status: Idle (RightShift to hide/show)"
            statusLbl.TextColor3 = CLR.SUBTEXT
        end
        seaLbl.Text = "Sea " .. Adapter.getSea()
    end))

    -- ── Tab Bar ──────────────────────────────────────────────
    local TABS     = { "Main", "Farm", "Raid", "Sea", "Fruit", "Settings" }
    local tabBar   = mkFrame(win, UDim2.new(1, 0, 0, 28), UDim2.new(0, 0, 0, 58), CLR.HEADER, 2)
    local tabBtns  = {}
    local tabPages = {}
    local tabW     = math.floor(WIN_W / #TABS)

    local content = mkFrame(win, UDim2.new(1, -16, 1, -100), UDim2.new(0, 8, 0, 92), CLR.BG, 2)
    content.ClipsDescendants = true

    local function selectTab(name)
        for _, t in ipairs(TABS) do
            tabBtns[t].BackgroundColor3 = (t == name) and CLR.TAB_SEL or CLR.TAB_NRM
            tabPages[t].Parent.Visible  = (t == name)
        end
    end

    for i, name in ipairs(TABS) do
        local w  = (i == #TABS) and (WIN_W - tabW * (#TABS - 1)) or tabW
        local tb = Instance.new("TextButton")
        tb.Size             = UDim2.new(0, w, 1, 0)
        tb.Position         = UDim2.new(0, (i - 1) * tabW, 0, 0)
        tb.BackgroundColor3 = (i == 1) and CLR.TAB_SEL or CLR.TAB_NRM
        tb.BorderSizePixel  = 0
        tb.Text             = name
        tb.TextColor3       = CLR.TEXT
        tb.Font             = FONT
        tb.TextSize         = 11
        tb.AutoButtonColor  = false
        tb.ZIndex           = 3
        tb.Parent           = tabBar
        tabBtns[name]       = tb

        local page = mkFrame(content, UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), CLR.BG, 3)
        page.Visible = (i == 1)

        local scroll = Instance.new("ScrollingFrame")
        scroll.Size                   = UDim2.new(1, 0, 1, 0)
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel        = 0
        scroll.ScrollBarThickness     = 3
        scroll.ScrollBarImageColor3   = CLR.BORDER
        scroll.CanvasSize             = UDim2.new(0, 0, 0, 0)
        scroll.AutomaticCanvasSize    = Enum.AutomaticSize.Y
        scroll.ZIndex                 = 4
        scroll.Parent                 = page

        local uiList = Instance.new("UIListLayout")
        uiList.Padding   = UDim.new(0, 6)
        uiList.SortOrder = Enum.SortOrder.LayoutOrder
        uiList.Parent    = scroll

        tabPages[name] = scroll
        track(tb.MouseButton1Click:Connect(function()
            selectTab(name)
        end))
    end

    -- ── Row Helpers ──────────────────────────────────────────
    local _orderCount = 0
    local function nextOrder()
        _orderCount = _orderCount + 1
        return _orderCount
    end

    local function addSection(tabName, text)
        local s = mkLabel(tabPages[tabName], "  " .. text, UDim2.new(1, -4, 0, 22), UDim2.new(0, 0, 0, 0),
            CLR.ACCENT, FONT, TS.Left, 5)
        s.BackgroundColor3       = CLR.HEADER
        s.BackgroundTransparency = 0
        s.LayoutOrder            = nextOrder()
        return s
    end

    local function addBoolRow(tabName, label, getter, setter)
        local row = mkFrame(tabPages[tabName], UDim2.new(1, -4, 0, 28), UDim2.new(0, 0, 0, 0), CLR.BG, 4)
        row.BackgroundTransparency = 1
        row.LayoutOrder            = nextOrder()

        mkLabel(row, label, UDim2.new(0.68, 0, 1, 0), UDim2.new(0, 2, 0, 0), CLR.TEXT, FONT_L, TS.Left, 5)

        local btn = Instance.new("TextButton")
        btn.Size            = UDim2.new(0, 66, 0, 22)
        btn.Position        = UDim2.new(1, -68, 0.5, -11)
        btn.BorderSizePixel = 0
        btn.Font            = FONT
        btn.TextSize        = 11
        btn.AutoButtonColor = false
        btn.TextColor3      = Color3.new(1, 1, 1)
        btn.ZIndex          = 5
        btn.Parent          = row

        local function refresh()
            local on = getter()
            btn.Text             = on and "ON" or "OFF"
            btn.BackgroundColor3 = on and CLR.ON or CLR.OFF
        end
        refresh()

        track(btn.MouseButton1Click:Connect(function()
            setter(not getter())
            refresh()
        end))
        return refresh
    end

    local function addFeatureToggle(tabName, label, featureKey)
        return addBoolRow(tabName, label,
            function() return Config.Features[featureKey] == true end,
            function(v) Config.Features[featureKey] = v end)
    end

    local function addDropdown(tabName, label, optionsProvider, getter, setter)
        local row = mkFrame(tabPages[tabName], UDim2.new(1, -4, 0, 28), UDim2.new(0, 0, 0, 0), CLR.BG, 4)
        row.BackgroundTransparency = 1
        row.LayoutOrder            = nextOrder()

        mkLabel(row, label, UDim2.new(0.45, 0, 1, 0), UDim2.new(0, 2, 0, 0), CLR.SUBTEXT, FONT_L, TS.Left, 5)

        local dispBtn = Instance.new("TextButton")
        dispBtn.Size             = UDim2.new(0, 175, 0, 22)
        dispBtn.Position         = UDim2.new(1, -177, 0.5, -11)
        dispBtn.BackgroundColor3 = CLR.DROP
        dispBtn.BorderSizePixel  = 0
        dispBtn.Font             = FONT_L
        dispBtn.TextSize         = 11
        dispBtn.AutoButtonColor  = false
        dispBtn.TextColor3       = CLR.TEXT
        dispBtn.Text             = tostring(getter())
        dispBtn.TextTruncate     = Enum.TextTruncate.AtEnd
        dispBtn.ZIndex           = 5
        dispBtn.Parent           = row

        local listFrame = Instance.new("ScrollingFrame")
        listFrame.Size               = UDim2.new(0, 175, 0, 140)
        listFrame.BackgroundColor3   = CLR.DROP
        listFrame.BorderSizePixel    = 1
        listFrame.BorderColor3       = CLR.BORDER
        listFrame.ScrollBarThickness = 3
        listFrame.CanvasSize         = UDim2.new(0, 0, 0, 0)
        listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
        listFrame.Visible            = false
        listFrame.ZIndex             = 50
        listFrame.Parent             = sg

        local listLayout = Instance.new("UIListLayout")
        listLayout.SortOrder = Enum.SortOrder.LayoutOrder
        listLayout.Parent    = listFrame

        local function rebuildList()
            for _, child in ipairs(listFrame:GetChildren()) do
                if child:IsA("TextButton") then
                    child:Destroy()
                end
            end
            local opts = type(optionsProvider) == "function" and optionsProvider() or optionsProvider
            if #opts == 0 then
                opts = { "(None found)" }
            end
            listFrame.Size = UDim2.new(0, 175, 0, math.min(#opts * 22 + 4, 150))
            for _, opt in ipairs(opts) do
                local entry = Instance.new("TextButton")
                entry.Size             = UDim2.new(1, 0, 0, 22)
                entry.BackgroundColor3 = CLR.DROP
                entry.BorderSizePixel  = 0
                entry.Text             = tostring(opt)
                entry.TextColor3       = CLR.TEXT
                entry.Font             = FONT_L
                entry.TextSize         = 11
                entry.AutoButtonColor  = false
                entry.ZIndex           = 51
                entry.Parent           = listFrame

                track(entry.MouseEnter:Connect(function() entry.BackgroundColor3 = CLR.BTN_HOV end))
                track(entry.MouseLeave:Connect(function() entry.BackgroundColor3 = CLR.DROP end))
                track(entry.MouseButton1Click:Connect(function()
                    if opt ~= "(None found)" then
                        setter(opt)
                        dispBtn.Text = tostring(opt)
                    end
                    listFrame.Visible = false
                end))
            end
        end

        track(dispBtn.MouseButton1Click:Connect(function()
            if not listFrame.Visible then
                rebuildList()
                local abs = dispBtn.AbsolutePosition
                listFrame.Position = UDim2.new(0, abs.X, 0, abs.Y + 24)
                listFrame.Visible  = true
            else
                listFrame.Visible = false
            end
        end))

        track(UserInputService.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 and listFrame.Visible then
                task.defer(function()
                    if listFrame and listFrame.Parent then
                        listFrame.Visible = false
                    end
                end)
            end
        end))

        return dispBtn
    end

    local function addTextBox(tabName, label, initialText, onCommit)
        local row = mkFrame(tabPages[tabName], UDim2.new(1, -4, 0, 28), UDim2.new(0, 0, 0, 0), CLR.BG, 4)
        row.BackgroundTransparency = 1
        row.LayoutOrder            = nextOrder()

        mkLabel(row, label, UDim2.new(0.45, 0, 1, 0), UDim2.new(0, 2, 0, 0), CLR.SUBTEXT, FONT_L, TS.Left, 5)

        local box = Instance.new("TextBox")
        box.Size             = UDim2.new(0, 175, 0, 22)
        box.Position         = UDim2.new(1, -177, 0.5, -11)
        box.BackgroundColor3 = CLR.DROP
        box.BorderSizePixel  = 0
        box.Text             = tostring(initialText)
        box.TextColor3       = CLR.TEXT
        box.Font             = FONT_L
        box.TextSize         = 11
        box.ClearTextOnFocus = false
        box.ZIndex           = 5
        box.Parent           = row

        track(box.FocusLost:Connect(function()
            onCommit(box.Text, box)
        end))
        return box
    end

    -- ════════════════════════════════
    -- TAB: Main (All 9 Requested Toggles)
    -- ════════════════════════════════
    addSection("Main", "Priority FSM Features (Strict 9)")
    addFeatureToggle("Main", "Fruit Sniper (Background)",  "FruitSniper")
    addFeatureToggle("Main", "Auto Grab Fruit (P1)",       "AutoGrabFruit")
    addFeatureToggle("Main", "Auto Raid (P2)",             "AutoRaid")
    addFeatureToggle("Main", "Auto Buy Raid Chip (P2)",    "AutoBuyChip")
    addFeatureToggle("Main", "Auto Elite Hunter (P3)",     "AutoEliteHunter")
    addFeatureToggle("Main", "Auto Sea Event (P4)",        "AutoSeaEvent")
    addFeatureToggle("Main", "Berry Farm (P5)",            "BerryFarm")
    addFeatureToggle("Main", "Auto Mob / Boss Farm (P6)",  "AutoMobBoss")
    addFeatureToggle("Main", "Auto Level Farm (P7)",       "AutoLevelFarm")

    -- ════════════════════════════════
    -- TAB: Farm (Level, Elite, Live Mob/Boss List)
    -- ════════════════════════════════
    addSection("Farm", "Auto Level Farm")
    addFeatureToggle("Farm", "Enable Auto Level Farm", "AutoLevelFarm")
    addBoolRow("Farm", "Auto Accept Quest",
        function() return Config.Farm.AutoQuest end,
        function(v) Config.Farm.AutoQuest = v end)

    addSection("Farm", "Auto Elite Hunter")
    addFeatureToggle("Farm", "Enable Auto Elite Hunter", "AutoEliteHunter")
    addDropdown("Farm", "Elite Target", Config.Elite.Options,
        function() return Config.Elite.Target end,
        function(v) Config.Elite.Target = v end)

    addSection("Farm", "Auto Mob / Boss Farm (Live List)")
    addFeatureToggle("Farm", "Enable Auto Mob / Boss", "AutoMobBoss")

    local mobDispBtn
    local mobCustomBox
    mobDispBtn = addDropdown("Farm", "Live Enemy List",
        function() return Cache.getUniqueEnemyNames() end,
        function() return Config.MobBoss.Target end,
        function(v)
            Config.MobBoss.Target = v
            if mobCustomBox then mobCustomBox.Text = v end
        end)

    mobCustomBox = addTextBox("Farm", "Target Filter", Config.MobBoss.Target, function(txt)
        Config.MobBoss.Target = txt
        if mobDispBtn then mobDispBtn.Text = txt end
    end)

    -- ════════════════════════════════
    -- TAB: Raid (Island 1-5 & Selectable Chip)
    -- ════════════════════════════════
    addSection("Raid", "Raid Automation")
    addFeatureToggle("Raid", "Enable Auto Raid", "AutoRaid")
    addFeatureToggle("Raid", "Enable Auto Buy Chip", "AutoBuyChip")
    addDropdown("Raid", "Select Raid", Config.Raid.List,
        function() return Config.Raid.SelectedRaid end,
        function(v) Config.Raid.SelectedRaid = v end)
    addBoolRow("Raid", "Trade Cheap Fruit (Cooldown)",
        function() return Config.Raid.TradeFruitForChip end,
        function(v) Config.Raid.TradeFruitForChip = v end)
    addBoolRow("Raid", "Auto Next Island (1->5)",
        function() return Config.Raid.AutoNextIsland end,
        function(v) Config.Raid.AutoNextIsland = v end)

    addSection("Raid", "Sea Travel")
    local raidSeaStatus = mkLabel(tabPages["Raid"], "Current Sea: Sea " .. Adapter.getSea(),
        UDim2.new(1, -4, 0, 20), UDim2.new(0, 2, 0, 0), CLR.ON, FONT_L, TS.Left, 5)
    raidSeaStatus.LayoutOrder = nextOrder()

    local travelRow = mkFrame(tabPages["Raid"], UDim2.new(1, -4, 0, 30), UDim2.new(0, 0, 0, 0), CLR.BG, 4)
    travelRow.BackgroundTransparency = 1
    travelRow.LayoutOrder            = nextOrder()

    for seaNum = 1, 3 do
        local btnW = 122
        local xOff = (seaNum - 1) * (btnW + 8)
        mkButton(travelRow, "Travel Sea " .. seaNum, UDim2.new(0, btnW, 0, 26), UDim2.new(0, xOff, 0, 2), function()
            raidSeaStatus.Text       = "Current Sea: Sea " .. Adapter.getSea() .. " -> Traveling to Sea " .. seaNum .. "..."
            raidSeaStatus.TextColor3 = CLR.ACCENT
            task.spawn(function()
                Adapter.travelSea(seaNum)
            end)
        end, 5)
    end

    -- ════════════════════════════════
    -- TAB: Sea (Selectable Sea Event Targets)
    -- ════════════════════════════════
    addSection("Sea", "Sea Events")
    addFeatureToggle("Sea", "Enable Auto Sea Event", "AutoSeaEvent")
    addDropdown("Sea", "Sea Target", Config.Sea.Targets,
        function() return Config.Sea.Target end,
        function(v) Config.Sea.Target = v end)
    addBoolRow("Sea", "Auto Swim Off (Noclip)",
        function() return Config.Sea.AutoSwimOff end,
        function(v) Config.Sea.AutoSwimOff = v end)

    -- ════════════════════════════════
    -- TAB: Fruit (Sniper, Auto Grab, Auto Store, Berry)
    -- ════════════════════════════════
    addSection("Fruit", "Fruits & Berries")
    addFeatureToggle("Fruit", "Fruit Sniper (Alerts)",  "FruitSniper")
    addFeatureToggle("Fruit", "Auto Grab Fruit",       "AutoGrabFruit")
    addFeatureToggle("Fruit", "Berry Farm",            "BerryFarm")

    addBoolRow("Fruit", "Auto Store Fruit",
        function() return Config.Fruit.AutoStore end,
        function(v) Config.Fruit.AutoStore = v end)
    addBoolRow("Fruit", "Grab All Fruits",
        function() return Config.Fruit.GrabAll end,
        function(v) Config.Fruit.GrabAll = v end)

    local sniperAlertLbl = mkLabel(tabPages["Fruit"], "Last Sniped: None",
        UDim2.new(1, -4, 0, 20), UDim2.new(0, 2, 0, 0), CLR.SUBTEXT, FONT_L, TS.Left, 5)
    sniperAlertLbl.LayoutOrder = nextOrder()

    World.setSniperNotify(function(name, pos)
        if sniperAlertLbl and sniperAlertLbl.Parent then
            sniperAlertLbl.Text       = string.format("Sniped: %s (%.0f studs)", name,
                LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                and (LP.Character.HumanoidRootPart.Position - pos).Magnitude or 0)
            sniperAlertLbl.TextColor3 = CLR.ON
        end
    end)

    addTextBox("Fruit", "Sniper List", "Kitsune,Dragon,Leopard,Dough", function(txt)
        table.clear(Config.Fruit.SniperList)
        for name in txt:gmatch("[^,]+") do
            local trimmed = name:match("^%s*(.-)%s*$")
            if trimmed and trimmed ~= "" then
                Config.Fruit.SniperList[trimmed] = true
            end
        end
    end)

    -- ════════════════════════════════
    -- TAB: Settings (Flight, Combat, Cleanup)
    -- ════════════════════════════════
    addSection("Settings", "Movement & Safety")
    addTextBox("Settings", "Flight Speed (260-295)", tostring(Config.Movement.FlightSpeed), function(txt, box)
        local n = tonumber(txt)
        if n then
            Config.Movement.FlightSpeed = math.clamp(n, Config.Movement.FlightSpeedMin, Config.Movement.FlightSpeedMax)
        end
        box.Text = tostring(Config.Movement.FlightSpeed)
    end)
    addBoolRow("Settings", "Noclip (CharParts)",
        function() return Config.Movement.NoclipEnabled end,
        function(v)
            Config.Movement.NoclipEnabled = v
            Movement.setNoclip(v)
        end)

    addSection("Settings", "Combat")
    addDropdown("Settings", "Weapon Type", { "Melee", "Sword", "Blox Fruit" },
        function() return Config.Combat.WeaponType end,
        function(v) Config.Combat.WeaponType = v end)
    addBoolRow("Settings", "Auto Buso Haki",
        function() return Config.Combat.AutoBuso end,
        function(v) Config.Combat.AutoBuso = v end)
    addBoolRow("Settings", "Safe Bring Mob",
        function() return Config.Combat.BringMob end,
        function(v) Config.Combat.BringMob = v end)

    addSection("Settings", "System")
    local cleanupRow = mkFrame(tabPages["Settings"], UDim2.new(1, -4, 0, 30), UDim2.new(0, 0, 0, 0), CLR.BG, 4)
    cleanupRow.BackgroundTransparency = 1
    cleanupRow.LayoutOrder            = nextOrder()
    mkButton(cleanupRow, "Unload & Clean Up (BF_CLEANUP)", UDim2.new(1, 0, 0, 26), UDim2.new(0, 0, 0, 2), function()
        if type(getgenv) == "function" and type(getgenv().BF_CLEANUP) == "function" then
            getgenv().BF_CLEANUP()
        end
    end, 5)

    -- ── Window Drag ──────────────────────────────────────────
    local dragging, dragStart, startPos
    track(titleBar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging  = true
            dragStart = inp.Position
            startPos  = win.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = inp.Position - dragStart
            win.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end))
    track(UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end))

    -- ── RightShift Toggle ────────────────────────────────────
    track(UserInputService.InputBegan:Connect(function(inp, gp)
        if gp then return end
        if inp.KeyCode == Enum.KeyCode.RightShift then
            win.Visible = not win.Visible
        end
    end))

    return sg
end

function Menu.destroy()
    for _, c in ipairs(Menu._connections) do
        pcall(function()
            c:Disconnect()
        end)
    end
    table.clear(Menu._connections)
    if Menu._gui then
        pcall(function()
            Menu._gui:Destroy()
        end)
        Menu._gui = nil
    end
end

return Menu
