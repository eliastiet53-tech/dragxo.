--[[ syntax hub | auto bounty | inf range ]]
if getgenv().dragxo_loaded and getgenv().dragxo_destroy then
    pcall(getgenv().dragxo_destroy)
end
getgenv().dragxo_loaded = true

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService   = game:GetService("TeleportService")
local UIS               = game:GetService("UserInputService")
local LP                = Players.LocalPlayer

local SCRIPT_URL = "https://raw.githubusercontent.com/eliastiet53-tech/dragxo./refs/heads/main/dragxo.lua"

local cfg = {
    autoBounty = false,
    infRange   = true,
    hitbox     = true,
    autoHop    = false,
    delay      = 0.12,
    keybind    = Enum.KeyCode.RightShift,
}

local stats = { kills = 0, started = os.time() }
local lastTarget, hopLock, noTargetFor = nil, false, 0
local oldNamecall

-- ─── inf range ────────────────────────────────────────────────
-- Blox Fruits sends attacks through the CommF_ remote. We rewrite any
-- range/magnitude argument to infinity before it leaves the client.
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    if getnamecallmethod() == "FireServer" and not checkcaller() and self.Name == "CommF_" then
        local args = { ... }
        if cfg.infRange then
            local touched = false
            for i = 1, #args do
                local a = args[i]
                if type(a) == "table" then
                    if a.Magnitude then a.Magnitude = math.huge; touched = true
                    elseif a.Distance then a.Distance = math.huge; touched = true
                    elseif a.Range then a.Range = math.huge; touched = true end
                elseif type(a) == "number" and a >= 20 and a < 1e6 then
                    args[i] = math.huge; touched = true
                end
            end
            if touched then return oldNamecall(self, table.unpack(args)) end
        end
    end
    return oldNamecall(self, ...)
end)

-- ─── helpers ──────────────────────────────────────────────────
local function getBounty(plr)
    local ok, v = pcall(function() return plr.Data.Bounty.Value end)
    if ok and type(v) == "number" then return v end
    local ok2, v2 = pcall(function() return plr.leaderstats["Bounty/Honor"].Value end)
    if ok2 and type(v2) == "number" then return v2 end
    return 0
end

local function root(plr)
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function alive(plr)
    local c = plr.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function findTarget()
    local myRoot = root(LP)
    if not myRoot then return nil, math.huge end
    local best, bestD = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and alive(plr) and getBounty(plr) > 0 then
            local r = root(plr)
            if r then
                local d = (r.Position - myRoot.Position).Magnitude
                if d < bestD then best, bestD = plr, d end
            end
        end
    end
    return best, bestD
end

local MELEE = {
    "Godhuman","Superhuman","Electric Claw","Sharkman Karate","Death Step",
    "Dragon Breath","Fishman Karate","Black Leg","Electro","Water Kung Fu",
    "Dark Blade","Saber","Rengoku","Koko","Bisento","Trident","Dark Dagger",
    "Shark Saw","Dual Katana","Buddy Sword","Iron Mace","Scythe","Glaive",
    "Katana","Cutlass","Sword","Combat",
}

local function equipWeapon()
    local char = LP.Character
    if not char or char:FindFirstChildOfClass("Tool") then return end
    local pack = LP:FindFirstChild("Backpack")
    if not pack then return end
    local pick
    for _, tool in ipairs(pack:GetChildren()) do
        if tool:IsA("Tool") then
            for _, n in ipairs(MELEE) do
                if tool.Name:find(n) then pick = tool; break end
            end
            if pick then break end
        end
    end
    pick = pick or pack:FindFirstChildOfClass("Tool")
    if pick then pcall(function() char:FindFirstChildOfClass("Humanoid"):EquipTool(pick) end) end
end

local function swing()
    local char = LP.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then pcall(function() tool:Activate() end) end
    local rem = ReplicatedStorage:FindFirstChild("Remotes")
    local commF = rem and rem:FindFirstChild("CommF_")
    if commF then pcall(function() commF:FireServer("Swing") end) end
end

local function setHitbox(plr, on)
    local r = plr and root(plr)
    if not r then return end
    r.Size = on and Vector3.new(30, 30, 30) or Vector3.new(2, 2, 1)
end

local function hop()
    if hopLock then return end
    hopLock = true
    stats.kills = 0
    pcall(function()
        if queue_on_teleport and SCRIPT_URL ~= "PUT_YOUR_RAW_URL_HERE" then
            queue_on_teleport(('loadstring(game:HttpGet("%s"))()'):format(SCRIPT_URL))
        end
        TeleportService:Teleport(game.PlaceId, LP)
    end)
    task.delay(8, function() hopLock = false end)
end

-- ─── UI ───────────────────────────────────────────────────────
local gui = Instance.new("ScreenGui")
gui.Name = "syntax hub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = LP:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(228, 268)
main.Position = UDim2.fromOffset(24, 90)
main.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(48, 220, 160)
stroke.Thickness = 1
stroke.Transparency = 0.55

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 34)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(48, 220, 160)
title.Text = "syntax hub"
title.Parent = main

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 16)
status.Position = UDim2.fromOffset(12, 34)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextColor3 = Color3.fromRGB(140, 140, 150)
status.Text = "idle"
status.Parent = main

local function row(text, key, y)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -24, 0, 28)
    btn.Position = UDim2.fromOffset(12, y)
    btn.BackgroundColor3 = Color3.fromRGB(26, 26, 32)
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 12
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextColor3 = Color3.fromRGB(210, 210, 215)
    btn.Text = "  " .. text
    btn.Parent = main
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(8, 8)
    dot.Position = UDim2.new(1, -20, 0.5, -4)
    dot.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
    dot.BorderSizePixel = 0
    dot.Parent = btn
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    btn.MouseButton1Click:Connect(function()
        cfg[key] = not cfg[key]
        dot.BackgroundColor3 = cfg[key] and Color3.fromRGB(48, 220, 160) or Color3.fromRGB(70, 70, 80)
    end)
    return btn
end

row("auto bounty", "autoBounty", 56)
row("infinite range", "infRange", 88)
row("hitbox expand", "hitbox", 120)
row("auto server hop", "autoHop", 152)

local statsLabel = Instance.new("TextLabel")
statsLabel.Size = UDim2.new(1, -24, 0, 18)
statsLabel.Position = UDim2.fromOffset(12, 190)
statsLabel.BackgroundTransparency = 1
statsLabel.Font = Enum.Font.Gotham
statsLabel.TextSize = 11
statsLabel.TextXAlignment = Enum.TextXAlignment.Left
statsLabel.TextColor3 = Color3.fromRGB(120, 120, 130)
statsLabel.Text = "kills 0"
statsLabel.Parent = main

local foot = Instance.new("TextLabel")
foot.Size = UDim2.new(1, -24, 0, 16)
foot.Position = UDim2.fromOffset(12, 212)
foot.BackgroundTransparency = 1
foot.Font = Enum.Font.Gotham
foot.TextSize = 10
foot.TextXAlignment = Enum.TextXAlignment.Left
foot.TextColor3 = Color3.fromRGB(90, 90, 100)
foot.Text = "RightShift  toggle"
foot.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(24, 24)
close.Position = UDim2.new(1, -34, 0, 6)
close.BackgroundColor3 = Color3.fromRGB(26, 26, 32)
close.BorderSizePixel = 0
close.Font = Enum.Font.GothamBold
close.TextSize = 12
close.TextColor3 = Color3.fromRGB(200, 200, 210)
close.Text = "x"
close.Parent = main
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)

local dragging, dragFrom, posFrom
main.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging, dragFrom, posFrom = true, i.Position, main.Position
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragFrom
        main.Position = UDim2.new(posFrom.X.Scale, posFrom.X.Offset + d.X, posFrom.Y.Scale, posFrom.Y.Offset + d.Y)
    end
end)

-- ─── loop ─────────────────────────────────────────────────────
local inputConn = UIS.InputBegan:Connect(function(i, busy)
    if busy then return end
    if i.KeyCode == cfg.keybind then
        cfg.autoBounty = not cfg.autoBounty
    end
end)

task.spawn(function()
    while getgenv().dragxo_loaded do
        if cfg.autoBounty and alive(LP) then
            local target, dist = findTarget()
            if target then
                noTargetFor = 0
                if cfg.hitbox and target ~= lastTarget then setHitbox(target, true) end
                lastTarget = target
                if dist > 8 then
                    local r = root(target)
                    local my = root(LP)
                    if r and my then
                        my.CFrame = r.CFrame * CFrame.new(0, 0, 3)
                        my.AssemblyLinearVelocity = Vector3.zero
                    end
                end
                equipWeapon()
                swing()
                status.Text = ("hunting %s  %dk"):format(target.Name, getBounty(target))
            else
                noTargetFor += cfg.delay
                status.Text = "no bounty targets"
                if cfg.autoHop and noTargetFor > 6 then hop() end
            end
        else
            status.Text = cfg.autoBounty and "dead / respawning" or "idle"
        end
        statsLabel.Text = ("kills %d"):format(stats.kills)
        task.wait(cfg.delay)
    end
end)

-- track kills
RunService = game:GetService("RunService")
task.spawn(function()
    while getgenv().dragxo_loaded do
        if lastTarget and not alive(lastTarget) then
            setHitbox(lastTarget, false)
            stats.kills += 1
            lastTarget = nil
        end
        task.wait(0.2)
    end
end)

close.MouseButton1Click:Connect(function() pcall(getgenv().dragxo_destroy) end)

getgenv().dragxo_destroy = function()
    getgenv().dragxo_loaded = false
    pcall(function() inputConn:Disconnect() end)
    pcall(function() gui:Destroy() end)
end
