-- =========================================================
-- GIAO SU TI | Lang Chai v2.1 (Delta Android)
-- Auto Cau - Auto Ban - Trom Sau Rieng - Trom Dua
-- Chuoc Mu - Ne NPC - Keo NPC 50-200m - ESP
-- =========================================================
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local plr = Players.LocalPlayer
local pg = plr:WaitForChild("PlayerGui")

local function notify(t)
    pcall(function()
        game.StarterGui:SetCore("SendNotification", {Title = "Giao Su Ti", Text = t, Duration = 3})
    end)
end

local function ch() return plr.Character end
local function root() local c = ch() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = ch() return c and c:FindFirstChildOfClass("Humanoid") end

-- ===== SCAN REMOTES =====
local remotes = {}
local function scanRemotes()
    remotes = {}
    for _, r in ipairs(RS:GetDescendants()) do
        if r:IsA("RemoteEvent") then
            table.insert(remotes, r)
        end
    end
end
scanRemotes()

-- ===== CONFIG =====
local cfg = {
    autoFish = false, autoSell = false,
    stealDurian = false, stealCoconut = false,
    chuocMu = false, dodgeNPC = false,
    bringNPC = false, espFruit = false, espNPC = false
}
local NPC_DIST = 100

-- ===== HELPERS =====
local function fireRemote(keys, args)
    for _, r in ipairs(remotes) do
        local n = string.lower(r.Name)
        for _, kw in ipairs(keys) do
            if string.find(n, kw, 1, true) then
                pcall(function() r:FireServer(args) end)
            end
        end
    end
end

local function clickBtn(keys)
    pcall(function()
        for _, g in ipairs(pg:GetDescendants()) do
            if (g:IsA("TextButton") or g:IsA("ImageButton")) and g.Visible then
                local t = string.lower(g.Text or "")
                for _, kw in ipairs(keys) do
                    if string.find(t, kw, 1, true) then
                        for _, c in ipairs(getconnections(g.MouseButton1Click)) do c:Fire() end
                        for _, c in ipairs(getconnections(g.Activated)) do c:Fire() end
                        return true
                    end
                end
            end
        end
    end)
end

local function findTargets(kws, isNPC)
    local out = {}
    local me = ch()
    for _, m in ipairs(workspace:GetDescendants()) do
        if m:IsA("Model") and m ~= me then
            local n = string.lower(m.Name)
            for _, kw in ipairs(kws) do
                if string.find(n, kw, 1, true) then
                    if isNPC then
                        if not Players:GetPlayerFromCharacter(m) then table.insert(out, m) end
                    else
                        table.insert(out, m)
                    end
                    break
                end
            end
        end
    end
    return out
end

local DURIAN_KW = {"durian", "sau rieng", "sau"}
local COCONUT_KW = {"coconut", "dua"}
local NPC_KW = {"npc", "villager", "trader", "guard", "bandit"}

-- ===== TROM (di den cay + fire remote + click nut) =====
task.spawn(function()
    while task.wait(0.8) do
        if cfg.stealDurian or cfg.stealCoconut then
            local kws = cfg.stealDurian and DURIAN_KW or COCONUT_KW
            local trees = findTargets(kws, false)
            local r = root()
            if r and #trees > 0 then
                local best, bd = nil, math.huge
                for _, t in ipairs(trees) do
                    local p = t:FindFirstChildWhichIsA("BasePart")
                    if p then
                        local d = (p.Position - r.Position).Magnitude
                        if d < bd then bd = d best = p end
                    end
                end
                if best and bd > 8 then
                    r.CFrame = CFrame.new(best.Position + Vector3.new(0, 3, 0))
                    task.wait(0.3)
                end
                fireRemote({"steal", "trom", "interact", "proximity", "harvest", "pick"}, "Steal")
                clickBtn({"steal", "trom", "harvest", "pick", "nhat"})
            end
        end
    end
end)

-- ===== CHUOC MU =====
task.spawn(function()
    while task.wait(1.5) do
        if cfg.chuocMu then
            fireRemote({"hat", "mu", "throw", "nem", "knock"}, "ThrowHat")
            clickBtn({"hat", "mu", "throw", "nem"})
            local r = root()
            if r then
                for _, m in ipairs(workspace:GetDescendants()) do
                    if m:IsA("Model") and string.find(string.lower(m.Name), "hat", 1, true) then
                        local p = m:FindFirstChildWhichIsA("BasePart")
                        if p then r.CFrame = CFrame.new(p.Position + Vector3.new(0, 2, 0)) end
                    end
                end
            end
        end
    end
end)

-- ===== NE NPC =====
RunS.Heartbeat:Connect(function()
    if cfg.dodgeNPC then
        local r = root()
        if r then
            for _, m in ipairs(findTargets(NPC_KW, true)) do
                local p = m:FindFirstChildWhichIsA("BasePart")
                if p and (p.Position - r.Position).Magnitude < 15 then
                    local dir = (r.Position - p.Position).Unit
                    r.CFrame = r.CFrame + dir * 8
                    break
                end
            end
        end
    end
end)

-- ===== KEO NPC RA XA 50-200m =====
task.spawn(function()
    while task.wait(0.5) do
        if cfg.bringNPC then
            local r = root()
            if r then
                for _, m in ipairs(findTargets(NPC_KW, true)) do
                    local p = m:FindFirstChildWhichIsA("BasePart") or m.PrimaryPart
                    if p then
                        local d = (p.Position - r.Position).Magnitude
                        if d < 50 or d > 200 then
                            local ang = math.random() * 6.283
                            local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
                            m:PivotTo(CFrame.new(r.Position + dir * NPC_DIST))
                        end
                    end
                end
            end
        end
    end
end)

-- ===== AUTO CAU + BAN =====
task.spawn(function()
    while task.wait(1) do
        if cfg.autoFish then
            fireRemote({"fish", "cau", "catch"}, "Cast")
            clickBtn({"cau", "cast", "reel", "cancan"})
        end
    end
end)
task.spawn(function()
    while task.wait(5) do
        if cfg.autoSell then
            fireRemote({"sell", "ban"}, "SellAll")
            clickBtn({"sell", "ban het", "sell all"})
        end
    end
end)

-- ===== ESP =====
task.spawn(function()
    while task.wait(2) do
        for _, m in ipairs(workspace:GetDescendants()) do
            if m:IsA("Model") then
                local n = string.lower(m.Name)
                local isFruit, isN = false, false
                for _, k in ipairs(DURIAN_KW) do if string.find(n, k, 1, true) then isFruit = true end end
                for _, k in ipairs(COCONUT_KW) do if string.find(n, k, 1, true) then isFruit = true end end
                for _, k in ipairs(NPC_KW) do if string.find(n, k, 1, true) then isN = true end end
                if (isFruit and cfg.espFruit) or (isN and cfg.espNPC) then
                    if not m:FindFirstChild("GST_HL") then
                        local hl = Instance.new("Highlight")
                        hl.Name = "GST_HL"
                        hl.FillColor = isFruit and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(255, 60, 60)
                        hl.OutlineColor = Color3.new(1, 1, 0)
                        hl.Parent = m
                    end
                elseif (isFruit and not cfg.espFruit) or (isN and not cfg.espNPC) then
                    if m:FindFirstChild("GST_HL") then m.GST_HL:Destroy() end
                end
            end
        end
    end
end)

-- ===== MENU =====
local gui = Instance.new("ScreenGui")
gui.Name = "GSTv2"
gui.ResetOnSpawn = false
gui.Parent = pg

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 320, 0, 430)
main.Position = UDim2.new(0, 20, 0, 80)
main.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 42)
bar.BackgroundColor3 = Color3.fromRGB(25, 25, 45)
bar.BorderSizePixel = 0
bar.Parent = main
Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 10)

local tl = Instance.new("TextLabel")
tl.Size = UDim2.new(1, -60, 1, 0)
tl.BackgroundTransparency = 1
tl.Parent = bar
tl.Text = "GIAO SU TI - LANG CHAI v2.1"
tl.TextColor3 = Color3.fromRGB(0, 255, 200)
tl.TextSize = 14
tl.Font = Enum.Font.GothamBold

local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 34, 0, 34)
close.Position = UDim2.new(1, -40, 0, 4)
close.BackgroundTransparency = 1
close.Parent = bar
close.Text = "X"
close.TextColor3 = Color3.fromRGB(255, 80, 80)
close.TextSize = 18
close.Font = Enum.Font.GothamBold
close.MouseButton1Click:Connect(function() main.Visible = false end)

local mini = Instance.new("TextButton")
mini.Size = UDim2.new(0, 50, 0, 34)
mini.Position = UDim2.new(0, 10, 0, 10)
mini.BackgroundColor3 = Color3.fromRGB(0, 255, 150)
mini.Text = "MENU"
mini.TextColor3 = Color3.new(0, 0, 0)
mini.TextSize = 14
mini.Font = Enum.Font.GothamBold
mini.Parent = gui
mini.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)

local sc = Instance.new("ScrollingFrame")
sc.Size = UDim2.new(1, -16, 1, -58)
sc.Position = UDim2.new(0, 8, 0, 50)
sc.BackgroundTransparency = 1
sc.ScrollBarThickness = 4
sc.CanvasSize = UDim2.new(0, 0, 0, 620)
sc.Parent = main

local y = 6
local function section(t)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 26)
    l.Position = UDim2.new(0, 4, 0, y)
    l.BackgroundTransparency = 1
    l.Parent = sc
    l.Text = "-- " .. t
    l.TextColor3 = Color3.fromRGB(120, 200, 255)
    l.TextSize = 13
    l.Font = Enum.Font.GothamBold
    y = y + 30
end

local function toggle(label, key)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -8, 0, 32)
    b.Position = UDim2.new(0, 4, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(35, 35, 55)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextSize = 13
    b.Font = Enum.Font.Gotham
    b.Parent = sc
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    local function txt()
        if cfg[key] then return "[ON]  " .. label else return "[OFF] " .. label end
    end
    b.Text = txt()
    y = y + 36
    b.MouseButton1Click:Connect(function()
        cfg[key] = not cfg[key]
        b.Text = txt()
    end)
end

section("CAU CA")
toggle("Auto Cau Ca", "autoFish")
toggle("Auto Ban Ca", "autoSell")
section("TROM")
toggle("Trom Sau Rieng", "stealDurian")
toggle("Trom Dua", "stealCoconut")
toggle("Chuoc Mu", "chuocMu")
toggle("Keo NPC Ra Xa 50-200m", "bringNPC")
section("PHU")
toggle("Tu Ne NPC", "dodgeNPC")
toggle("ESP Trai Cay", "espFruit")
toggle("ESP NPC", "espNPC")

local distLabel = Instance.new("TextLabel")
distLabel.Size = UDim2.new(1, -8, 0, 26)
distLabel.Position = UDim2.new(0, 4, 0, y)
distLabel.BackgroundTransparency = 1
distLabel.Parent = sc
distLabel.Text = "Khoang cach NPC: " .. NPC_DIST .. "m"
distLabel.TextColor3 = Color3.new(1, 1, 1)
distLabel.TextSize = 12
y = y + 28

local btnM = Instance.new("TextButton")
btnM.Size = UDim2.new(0, 60, 0, 26)
btnM.Position = UDim2.new(0, 4, 0, y)
btnM.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
btnM.Text = "-10m"
btnM.TextColor3 = Color3.new(1, 1, 1)
btnM.Parent = sc
local btnP = Instance.new("TextButton")
btnP.Size = UDim2.new(0, 60, 0, 26)
btnP.Position = UDim2.new(0, 72, 0, y)
btnP.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
btnP.Text = "+10m"
btnP.TextColor3 = Color3.new(1, 1, 1)
btnP.Parent = sc

btnM.MouseButton1Click:Connect(function()
    NPC_DIST = math.max(50, NPC_DIST - 10)
    distLabel.Text = "Khoang cach NPC: " .. NPC_DIST .. "m"
end)
btnP.MouseButton1Click:Connect(function()
    NPC_DIST = math.min(200, NPC_DIST + 10)
    distLabel.Text = "Khoang cach NPC: " .. NPC_DIST .. "m"
end)

notify("Da nap Giao Su Ti v2.1")

-- ===== CHONG AFK =====
plr.Idled:Connect(function()
    local vu = game:GetService("VirtualUser")
    vu:CaptureController()
    vu:ClickButton2(Vector2.new())
end)
