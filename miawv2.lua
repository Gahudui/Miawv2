--[[
========================================================
  Cartago816jkt FINAL v4
  Dev    : Tama
  Map    : Fisch
  UI     : MengHub-style (sidebar + pages)
  Fitur  : Auto Fish, Auto Sell, Teleport Laut/Pulau,
           Server Menu, About
  Status : Verified multi-layer
========================================================
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ============ TEMA ============
local C = {
    bg      = Color3.fromRGB(14, 14, 18),
    surface = Color3.fromRGB(20, 20, 26),
    surf2   = Color3.fromRGB(28, 28, 36),
    border  = Color3.fromRGB(48, 48, 62),
    text    = Color3.fromRGB(240, 240, 245),
    muted   = Color3.fromRGB(140, 140, 160),
    accent  = Color3.fromRGB(168, 85, 247),
    accent2 = Color3.fromRGB(236, 72, 153),
    success = Color3.fromRGB(52, 211, 153),
    danger  = Color3.fromRGB(248, 113, 113),
}

-- ============ STATE ============
local State = {
    autoFish = false,
    autoSell = false,
    isSelling = false,
    autoFishConn = nil,
    autoSellConn = nil,
    currentPage = "About",
}

-- ============ SCREENGUI ============
local oldGui = playerGui:FindFirstChild("Cartago816jkt")
if oldGui then oldGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Cartago816jkt"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- ============ UTIL ============
local function isOurGui(obj)
    local cur = obj
    while cur do
        if cur == screenGui then return true end
        cur = cur.Parent
    end
    return false
end

-- ============ MAIN FRAME ============
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 760, 0, 460)
main.Position = UDim2.new(0.5, -380, 0.5, -230)
main.BackgroundColor3 = C.surface
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = screenGui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)
local mainStroke = Instance.new("UIStroke")
mainStroke.Color = C.border
mainStroke.Thickness = 1.2
mainStroke.Parent = main

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 52)
header.BackgroundColor3 = C.surf2
header.BorderSizePixel = 0
header.Parent = main

local logo = Instance.new("TextLabel")
logo.Size = UDim2.new(0, 30, 0, 30)
logo.Position = UDim2.new(0, 14, 0, 11)
logo.BackgroundTransparency = 1
logo.Text = "⚡"
logo.TextColor3 = C.accent
logo.Font = Enum.Font.GothamBold
logo.TextSize = 20
logo.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 140, 0, 20)
title.Position = UDim2.new(0, 48, 0, 8)
title.BackgroundTransparency = 1
title.Text = "Cartago816jkt"
title.TextColor3 = C.text
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local dev = Instance.new("TextLabel")
dev.Size = UDim2.new(0, 200, 0, 14)
dev.Position = UDim2.new(0, 48, 0, 27)
dev.BackgroundTransparency = 1
dev.Text = "|  Dev: Tama  |  Peacefull Community"
dev.TextColor3 = C.muted
dev.Font = Enum.Font.Gotham
dev.TextSize = 10
dev.TextXAlignment = Enum.TextXAlignment.Left
dev.Parent = header

local function mkBadge(text, posX)
    local b = Instance.new("Frame")
    b.Size = UDim2.new(0, 118, 0, 26)
    b.Position = UDim2.new(0, posX, 0, 13)
    b.BackgroundColor3 = C.accent
    b.BorderSizePixel = 0
    b.Parent = header
    Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, 0, 1, 0)
    t.BackgroundTransparency = 1
    t.Text = text
    t.TextColor3 = C.text
    t.Font = Enum.Font.GothamBold
    t.TextSize = 11
    t.Parent = b
    return b
end

mkBadge("Fisch | v4.0", 430)
mkBadge("Executor: Delta", 556)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -38, 0, 12)
closeBtn.BackgroundColor3 = C.bg
closeBtn.Text = "X"
closeBtn.TextColor3 = C.danger
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.BorderSizePixel = 0
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 190, 1, -52)
sidebar.Position = UDim2.new(0, 0, 0, 52)
sidebar.BackgroundColor3 = C.bg
sidebar.BorderSizePixel = 0
sidebar.Parent = main

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -24, 0, 30)
searchBox.Position = UDim2.new(0, 12, 0, 10)
searchBox.BackgroundColor3 = C.surf2
searchBox.PlaceholderText = "Search..."
searchBox.PlaceholderColor3 = C.muted
searchBox.Text = ""
searchBox.TextColor3 = C.text
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.BorderSizePixel = 0
searchBox.Parent = sidebar
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 8)
local sbStroke = Instance.new("UIStroke")
sbStroke.Color = C.border
sbStroke.Parent = searchBox

local navContainer = Instance.new("Frame")
navContainer.Size = UDim2.new(1, -16, 1, -60)
navContainer.Position = UDim2.new(0, 8, 0, 52)
navContainer.BackgroundTransparency = 1
navContainer.Parent = sidebar
Instance.new("UIListLayout", navContainer).Padding = UDim.new(0, 4)

-- Content
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -206, 1, -52)
content.Position = UDim2.new(0, 190, 0, 52)
content.BackgroundColor3 = C.surface
content.BorderSizePixel = 0
content.Parent = main

local pages = {}
local navButtons = {}

local function mkPage(name)
    local p = Instance.new("ScrollingFrame")
    p.Name = name
    p.Size = UDim2.new(1, -24, 1, -24)
    p.Position = UDim2.new(0, 12, 0, 12)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 3
    p.Visible = false
    p.Parent = content
    Instance.new("UIListLayout", p).Padding = UDim.new(0, 8)
    p.CanvasSize = UDim2.new(0, 0, 0, 0)
    pages[name] = p
    return p
end

local function mkHeaderLabel(pg, text)
    local h = Instance.new("TextLabel")
    h.Size = UDim2.new(1, 0, 0, 30)
    h.BackgroundTransparency = 1
    h.Text = text
    h.TextColor3 = C.accent
    h.Font = Enum.Font.GothamBold
    h.TextSize = 16
    h.TextXAlignment = Enum.TextXAlignment.Left
    h.Parent = pg
    return h
end

local function mkBtnIn(pg, text, desc)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 46)
    b.BackgroundColor3 = C.surf2
    b.Text = ""
    b.BorderSizePixel = 0
    b.Parent = pg
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    local st = Instance.new("UIStroke")
    st.Color = C.border
    st.Parent = b
    local t1 = Instance.new("TextLabel")
    t1.Size = UDim2.new(1, -20, 0, 20)
    t1.Position = UDim2.new(0, 12, 0, 4)
    t1.BackgroundTransparency = 1
    t1.Text = text
    t1.TextColor3 = C.text
    t1.Font = Enum.Font.GothamBold
    t1.TextSize = 13
    t1.TextXAlignment = Enum.TextXAlignment.Left
    t1.Parent = b
    local t2 = Instance.new("TextLabel")
    t2.Size = UDim2.new(1, -20, 0, 16)
    t2.Position = UDim2.new(0, 12, 0, 24)
    t2.BackgroundTransparency = 1
    t2.Text = desc or ""
    t2.TextColor3 = C.muted
    t2.Font = Enum.Font.Gotham
    t2.TextSize = 10
    t2.TextXAlignment = Enum.TextXAlignment.Left
    t2.Parent = b
    return b, t1, t2
end

-- ============ PAGES ============
local aboutPage = mkPage("About")
mkHeaderLabel(aboutPage, "About Cartago816jkt")
local aboutBody = Instance.new("TextLabel")
aboutBody.Size = UDim2.new(1, 0, 0, 200)
aboutBody.BackgroundTransparency = 1
aboutBody.Text = ""
aboutBody.TextColor3 = C.text
aboutBody.Font = Enum.Font.Gotham
aboutBody.TextSize = 12
aboutBody.TextWrapped = true
aboutBody.TextXAlignment = Enum.TextXAlignment.Left
aboutBody.TextYAlignment = Enum.TextYAlignment.Top
aboutBody.Parent = aboutPage

local aboutStatus = Instance.new("TextLabel")
aboutStatus.Size = UDim2.new(1, 0, 0, 90)
aboutStatus.BackgroundTransparency = 1
aboutStatus.Text = ""
aboutStatus.TextColor3 = C.muted
aboutStatus.Font = Enum.Font.Gotham
aboutStatus.TextSize = 11
aboutStatus.TextWrapped = true
aboutStatus.TextXAlignment = Enum.TextXAlignment.Left
aboutStatus.TextYAlignment = Enum.TextYAlignment.Top
aboutStatus.Parent = aboutPage

local mainPage = mkPage("Main")
mkHeaderLabel(mainPage, "Main")
local autoFishBtn, autoFishLabel = mkBtnIn(mainPage, "Auto Fish: OFF", "Klik cast + kontrol bar + pecah bubble")
local autoSellBtn, autoSellLabel = mkBtnIn(mainPage, "Auto Sell: OFF", "Jual ikan otomatis tanpa NPC")
local manualSellBtn = mkBtnIn(mainPage, "Jual Semua Sekarang", "Sekali klik coba semua metode sell")
local tpOceanBtn = mkBtnIn(mainPage, "Teleport ke Laut", "Cari area laut lalu teleport")
local tpIslandPageBtn = mkBtnIn(mainPage, "Buka Teleport Pulau", "Daftar pulau manual")

local teleportPage = mkPage("Teleport")
mkHeaderLabel(teleportPage, "Teleport")

local serverPage = mkPage("Server")
mkHeaderLabel(serverPage, "Server Menu")

local srvCount = Instance.new("TextLabel")
srvCount.Size = UDim2.new(1, 0, 0, 22)
srvCount.BackgroundTransparency = 1
srvCount.Text = "Memuat..."
srvCount.TextColor3 = C.muted
srvCount.Font = Enum.Font.Gotham
srvCount.TextSize = 11
srvCount.TextXAlignment = Enum.TextXAlignment.Left
srvCount.Parent = serverPage

local refreshSrvBtn = Instance.new("TextButton")
refreshSrvBtn.Size = UDim2.new(0, 90, 0, 28)
refreshSrvBtn.BackgroundColor3 = C.surf2
refreshSrvBtn.Text = "Refresh"
refreshSrvBtn.TextColor3 = C.text
refreshSrvBtn.Font = Enum.Font.GothamMedium
refreshSrvBtn.TextSize = 12
refreshSrvBtn.BorderSizePixel = 0
refreshSrvBtn.Parent = serverPage
Instance.new("UICorner", refreshSrvBtn).CornerRadius = UDim.new(0, 8)

local srvSearch = Instance.new("TextBox")
srvSearch.Size = UDim2.new(1, 0, 0, 30)
srvSearch.BackgroundColor3 = C.surf2
srvSearch.PlaceholderText = "Cari pemain..."
srvSearch.PlaceholderColor3 = C.muted
srvSearch.Text = ""
srvSearch.TextColor3 = C.text
srvSearch.Font = Enum.Font.Gotham
srvSearch.TextSize = 12
srvSearch.BorderSizePixel = 0
srvSearch.Parent = serverPage
Instance.new("UICorner", srvSearch).CornerRadius = UDim.new(0, 8)

local srvList = Instance.new("Frame")
srvList.Size = UDim2.new(1, 0, 0, 0)
srvList.BackgroundTransparency = 1
srvList.Parent = serverPage
local srvLayout = Instance.new("UIListLayout")
srvLayout.Padding = UDim.new(0, 6)
srvLayout.Parent = srvList

-- ============ TELEPORT ============
local function teleportTo(pos)
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then
        pcall(function() hrp.CFrame = CFrame.new(pos + Vector3.new(0, 5, 0)) end)
    end
end

local function raycastDown(x, z)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { player.Character }
    local result = workspace:Raycast(Vector3.new(x, 500, z), Vector3.new(0, -1000, 0), params)
    if result then return result.Position, result.Instance end
    return nil, nil
end

local function findOcean()
    for _ = 1, 40 do
        local x = math.random(-800, 800)
        local z = math.random(-800, 800)
        local pos, inst = raycastDown(x, z)
        if pos and inst then
            local n = string.lower(inst.Name)
            if inst:IsA("Terrain") or n:find("water") or n:find("ocean") or n:find("sea") or n:find("laut") then
                return pos
            end
        end
    end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") then
            local n = string.lower(d.Name)
            if n:find("water") or n:find("ocean") or n:find("sea") or n:find("laut") then
                return d.Position
            end
        end
    end
    return Vector3.new(0, 5, 0)
end

local islands = {
    {name = "Laut / Ocean", auto = true},
    {name = "Pulau Awal", pos = Vector3.new(0, 5, 0)},
    {name = "Pulau Karang", pos = Vector3.new(120, 5, 40)},
    {name = "Pulau Badai", pos = Vector3.new(-200, 5, 150)},
    {name = "Pulau Es", pos = Vector3.new(300, 5, -180)},
    {name = "Pulau Gunung", pos = Vector3.new(-350, 5, -250)},
    {name = "Pulau Tenggelam", pos = Vector3.new(80, 5, 400)},
}

for i, isl in ipairs(islands) do
    local b = mkBtnIn(teleportPage, isl.name, isl.auto and "Auto deteksi laut" or "Koordinat tetap")
    b.LayoutOrder = i
    b.MouseButton1Click:Connect(function()
        if isl.auto then
            teleportTo(findOcean())
        else
            teleportTo(isl.pos)
        end
    end)
end

-- ============ AUTO FISH ============
local function findFishingRoot()
    for _, d in ipairs(playerGui:GetDescendants()) do
        if (d:IsA("Frame") or d:IsA("CanvasGroup")) and not isOurGui(d) then
            local n = string.lower(d.Name)
            if n:find("fishing") or n:find("minigame") or n:find("reel") or n:find("cast") or n:find("catch") then
                return d
            end
        end
    end
    return nil
end

local function findCastButton()
    for _, d in ipairs(playerGui:GetDescendants()) do
        if (d:IsA("TextButton") or d:IsA("ImageButton")) and not isOurGui(d) then
            local n = string.lower(d.Name)
            local txt = d:IsA("TextButton") and string.lower(d.Text or "") or ""
            if n:find("cast") or n:find("fish") or n:find("hook") or n:find("reel")
               or txt:find("cast") or txt:find("fish") then
                return d
            end
        end
    end
    return nil
end

local function autoFishStep()
    local castBtn = findCastButton()
    if castBtn then
        pcall(function() castBtn:Activate() end)
        pcall(function() castBtn:Fire("MouseButton1Click") end)
    end

    local mg = findFishingRoot()
    if not mg then return end

    local bar, target
    for _, d in ipairs(mg:GetDescendants()) do
        if d:IsA("Frame") or d:IsA("ImageLabel") then
            local n = string.lower(d.Name)
            local isBarName = n:find("bar") or n:find("slider") or n:find("marker") or n:find("indicator") or n:find("progress")
            local isSmall = d.AbsoluteSize.X > 0 and d.Parent and d.Parent.AbsoluteSize.X > 0
                and d.AbsoluteSize.X < d.Parent.AbsoluteSize.X * 0.35
            if not bar and (isBarName or isSmall) then bar = d end
            if not target and (n:find("target") or n:find("zone") or n:find("area")) then target = d end
        end
    end

    if bar and bar.Parent then
        local parentSize = bar.Parent.AbsoluteSize
        local barSize = bar.AbsoluteSize
        if parentSize.X > 0 then
            local centerX = (parentSize.X - barSize.X) / 2
            pcall(function()
                bar.Position = UDim2.new(0, centerX, bar.Position.Y.Scale, bar.Position.Y.Offset)
            end)
        end
    end

    for _, d in ipairs(mg:GetDescendants()) do
        if d ~= mg and (d:IsA("TextButton") or d:IsA("ImageButton")) then
            local n = string.lower(d.Name)
            if n:find("bubble") or n:find("pop") or n:find("hit") then
                pcall(function() d:Activate() end)
                pcall(function() d:Fire("MouseButton1Click") end)
            end
        elseif (d:IsA("Frame") or d:IsA("ImageLabel")) and string.lower(d.Name):find("bubble") then
            d.Visible = false
        end
    end
end

local function startAutoFish()
    if State.autoFishConn then State.autoFishConn:Disconnect() end
    State.autoFishConn = RunService.Heartbeat:Connect(function()
        if not State.autoFish then return end
        autoFishStep()
    end)
end

local function stopAutoFish()
    if State.autoFishConn then State.autoFishConn:Disconnect() end
    State.autoFishConn = nil
end

-- ============ AUTO SELL ============
local SELL_NAMES = {
    "sellfish", "sellallfish", "sellfishall", "sellall", "sellinventory",
    "sellitems", "sellitem", "sellbucket", "jualikan", "jualall", "jual"
}

local function isSellRemoteName(name)
    local n = string.lower(name)
    for _, s in ipairs(SELL_NAMES) do
        if n == s then return true end
    end
    return false
end

local function findSellRemotes()
    local found, seen = {}, {}
    local function scan(root)
        for _, d in ipairs(root:GetDescendants()) do
            if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and isSellRemoteName(d.Name) then
                if not seen[d] then
                    seen[d] = true
                    table.insert(found, d)
                end
            end
        end
    end
    pcall(function() scan(ReplicatedStorage) end)
    pcall(function() scan(game:GetService("ReplicatedFirst")) end)
    return found
end

local function tryRemote(remote)
    if remote:IsA("RemoteEvent") then
        return pcall(function() remote:FireServer() end)
    else
        local done, ok = false, false
        local co = coroutine.create(function()
            ok = pcall(function() remote:InvokeServer() end)
            done = true
        end)
        coroutine.resume(co)
        local t0 = os.clock()
        while not done and os.clock() - t0 < 1.5 do
            task.wait(0.05)
        end
        return done and ok
    end
end

local function findSellPrompt()
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            local n = string.lower(d.ActionText or "") .. string.lower(d.ObjectText or "") .. string.lower(d.Name)
            if n:find("sell", 1, true) or n:find("jual", 1, true) then
                return d
            end
        end
    end
    return nil
end

local function triggerPrompt(prompt)
    if prompt.HoldDuration > 0 then
        return pcall(function()
            prompt:InputHoldBegin()
            task.wait(prompt.HoldDuration + 0.05)
            prompt:InputHoldEnd()
        end)
    else
        return pcall(function()
            prompt:InputHoldBegin()
            prompt:InputHoldEnd()
        end)
    end
end

local function sellAllFishInternal()
    local msgs = {}
    for _, r in ipairs(findSellRemotes()) do
        if tryRemote(r) then
            table.insert(msgs, "Remote " .. r.Name .. " OK")
            return true, msgs
        end
    end
    local prompt = findSellPrompt()
    if prompt and triggerPrompt(prompt) then
        table.insert(msgs, "Prompt " .. prompt.Name .. " OK")
        return true, msgs
    end
    for _, fnName in ipairs({"SellAllFish", "SellFish", "SellAll", "Sell"}) do
        local fn = _G[fnName]
        if type(fn) == "function" then
            if pcall(fn) then
                table.insert(msgs, "Global " .. fnName .. " OK")
                return true, msgs
            end
        end
    end
    table.insert(msgs, "Tidak ada remote/prompt sell")
    return false, msgs
end

local function sellAllFish()
    if State.isSelling then return false, {"Sibuk"} end
    State.isSelling = true
    local ok, res, msgs = pcall(sellAllFishInternal)
    State.isSelling = false
    if not ok then return false, {"Error: " .. tostring(res)} end
    return res, msgs
end

local SELL_INTERVAL = 4
local function startAutoSell()
    if State.autoSellConn then State.autoSellConn:Disconnect() end
    local acc = 0
    State.autoSellConn = RunService.Heartbeat:Connect(function(dt)
        if not State.autoSell or State.isSelling then return end
        acc = acc + dt
        if acc >= SELL_INTERVAL then
            acc = 0
            sellAllFish()
        end
    end)
end

local function stopAutoSell()
    if State.autoSellConn then State.autoSellConn:Disconnect() end
    State.autoSellConn = nil
end

-- ============ SERVER MENU ============
local function clearServerList()
    for _, c in ipairs(srvList:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
end

local function buildServerRow(plr)
    l