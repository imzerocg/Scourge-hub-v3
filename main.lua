-- ============================================================
--  Scourge Hub V3 | Blox Fruits Script Hub
--  Creator: Scourge | Version: V3
--  Built with Redz UI Library
-- ============================================================

-- ──────────────────────────────────────────────
--  Services
-- ──────────────────────────────────────────────
local Players         = game:GetService("Players")
local TweenService    = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local RunService      = game:GetService("RunService")
local UserInputService= game:GetService("UserInputService")
local Lighting        = game:GetService("Lighting")
local VIM             = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local Character   = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HRP         = Character:WaitForChild("HumanoidRootPart")
local Humanoid    = Character:WaitForChild("Humanoid")

-- ──────────────────────────────────────────────
--  Load Redz UI Library
-- ──────────────────────────────────────────────
local redzlib = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/fhrdimybds-byte/Redz-ui-lib/refs/heads/main/Lua"
))()

-- ──────────────────────────────────────────────
--  Create Main Window
-- ──────────────────────────────────────────────
local Window = redzlib:MakeWindow({
    Name          = "Scourge Hub : Blox Fruits",
    SubTitle      = "by Scourge",
    SaveFolder    = "ScourgeHubV3",
    MinimizeKey   = Enum.KeyCode.RightControl,
    -- Redz lib handles minimize button/image internally
    CornerRadius  = UDim.new(0, 8),
})

-- ──────────────────────────────────────────────
--  Tabs
-- ──────────────────────────────────────────────
local TabCombos   = Window:MakeTab({ Name = "⚔️ Combos",   Icon = "rbxassetid://7733715400" })
local TabSettings = Window:MakeTab({ Name = "⚙️ Settings", Icon = "rbxassetid://7733715400" })
local TabMisc     = Window:MakeTab({ Name = "🎲 Misc",     Icon = "rbxassetid://7733715400" })
local TabInfo     = Window:MakeTab({ Name = "  Info",     Icon = "rbxassetid://7733715400" })

-- ============================================================
--  COMBO ENGINE
-- ============================================================

-- Key Enum map for VirtualInputManager
local KEY_MAP = {
    Z = Enum.KeyCode.Z, X = Enum.KeyCode.X, C = Enum.KeyCode.C,
    V = Enum.KeyCode.V, F = Enum.KeyCode.F,
    ["1"] = Enum.KeyCode.One,
    ["2"] = Enum.KeyCode.Two,
    ["3"] = Enum.KeyCode.Three,
}

-- Validation rules per weapon slot
local SLOT_RULES = {
    ["1"] = { Z=true, X=true, C=true },
    ["2"] = { Z=true, X=true, C=true, V=true },
    ["3"] = { Z=true, X=true },
}

-- Global combo state
local ComboState = {
    Running      = false,   -- any combo active
    ActiveName   = nil,
    Debounce     = false,
    ComboDelay   = 0.35,    -- adjustable via slider
    GlobalEnable = true,
}

-- ─── Helper: simulate a single key press ───
local function SimKey(keyEnum)
    pcall(function()
        VIM:SendKeyEvent(true,  keyEnum, false, game)
        task.wait(0.05)
        VIM:SendKeyEvent(false, keyEnum, false, game)
    end)
end

-- ─── Execute one combo step: switch slot then press ability ───
local function ExecStep(slot, ability)
    if not ComboState.GlobalEnable then return end
    if KEY_MAP[slot]   then SimKey(KEY_MAP[slot])   end
    task.wait(0.08)
    if KEY_MAP[ability] then SimKey(KEY_MAP[ability]) end
    task.wait(ComboState.ComboDelay)
end

-- ─── Run a full combo sequence (loop controlled by toggle) ───
local function RunCombo(comboData, toggleRef)
    if ComboState.Running then return end  -- debounce
    ComboState.Running = true
    task.spawn(function()
        while toggleRef[1] and ComboState.GlobalEnable do
            if ComboState.Debounce then task.wait(0.1) continue end
            ComboState.Debounce = true
            local ok, err = pcall(function()
                for _, step in ipairs(comboData) do
                    if not toggleRef[1] or not ComboState.GlobalEnable then break end
                    local slot, ability = step[1], step[2]
                    -- Validate step against rules
                    if SLOT_RULES[slot] and SLOT_RULES[slot][ability] then
                        ExecStep(slot, ability)
                    end
                end
            end)
            if not ok then
                warn("[ScourgeHub] Combo error: " .. tostring(err))
            end
            ComboState.Debounce = false
            task.wait(0.2)  -- gap between loops
        end
        ComboState.Running = false
    end)
end

-- ─── Stop all combos ───
local function StopAllCombos()
    ComboState.GlobalEnable = false
    ComboState.Running      = false
    ComboState.Debounce     = false
    task.wait(0.1)
    ComboState.GlobalEnable = true  -- re-arm for future use
end

-- ============================================================
--  COMBO DEFINITIONS
--  Format: { {slot, ability}, {slot, ability}, ... }
--  Slot 1 = Fighting Style/Melee (Z/X/C only)
--  Slot 2 = Fruit            (Z/X/C/V only)
--  Slot 3 = Sword            (Z/X only)
-- ============================================================

local ComboList = {
    -- 1. No Transformation Fruit Combo
    ["No Transform Fruit Combo"] = {
        {"2","Z"}, {"2","X"}, {"2","C"}, {"2","V"},
    },

    -- 2. Buddha Combo (Buddha + Godhuman + Sword)
    ["Buddha Combo"] = {
        {"2","Z"}, {"1","C"}, {"1","X"}, {"3","Z"}, {"3","X"},
    },

    -- 3. Kitsune Godhuman CDK Combo
    ["Kitsune Godhuman CDK"] = {
        {"2","Z"}, {"2","X"}, {"1","C"}, {"1","Z"}, {"3","X"}, {"3","Z"},
    },

    -- 4. Godhuman Full Combo
    ["Godhuman Full"] = {
        {"1","Z"}, {"1","X"}, {"1","C"},
    },

    -- 5. CDK Sword Combo
    ["CDK Sword Combo"] = {
        {"3","Z"}, {"3","X"}, {"1","C"},
    },

    -- 6. Fruit Only Spam
    ["Fruit Spam"] = {
        {"2","Z"}, {"2","X"}, {"2","C"}, {"2","V"},
    },

    -- 7. Sword Main Combo
    ["Sword Main Combo"] = {
        {"3","X"}, {"3","Z"}, {"1","C"},
    },

    -- 8. Kitsune + Sword Finisher
    ["Kitsune Sword Finisher"] = {
        {"2","Z"}, {"2","C"}, {"3","X"}, {"3","Z"},
    },

    -- 9. Light Fruit Combo (Light → Fighting Style)
    ["Light Fruit Combo"] = {
        {"2","C"}, {"2","V"}, {"2","X"}, {"2","Z"}, {"1","C"},
    },

    -- 10. Dragon Godhuman Combo
    ["Dragon Godhuman Combo"] = {
        {"2","Z"}, {"1","Z"}, {"2","X"}, {"1","C"}, {"3","X"},
    },

    -- 11. Leopard Combo
    ["Leopard Combo"] = {
        {"2","Z"}, {"2","X"}, {"1","C"}, {"2","V"}, {"3","Z"},
    },

    -- 12. Venom Full Combo
    ["Venom Full Combo"] = {
        {"2","Z"}, {"2","X"}, {"2","C"}, {"1","C"}, {"3","X"},
    },

    -- 13. Ghoul Race Combo (race skill on F)
    ["Ghoul Race Combo"] = {
        {"2","Z"}, {"1","C"}, {"2","X"}, {"2","C"},
    },
}

-- ──────────────────────────────────────────────
--  TAB 1 – COMBOS UI
-- ──────────────────────────────────────────────
TabCombos:AddSection({ Name = "Combo Engine" })

-- Global stop button
TabCombos:AddButton({
    Name    = "⛔ Stop All Combos",
    Callback = function()
        StopAllCombos()
    end,
})

-- Combo speed slider
TabCombos:AddSlider({
    Name    = "Combo Delay (seconds)",
    Min     = 0.1,
    Max     = 1.0,
    Default = 0.35,
    Increment = 0.05,
    Callback = function(val)
        ComboState.ComboDelay = val
    end,
})

TabCombos:AddSection({ Name = "Select & Run Combos" })

-- Dynamically create a toggle for each combo
local ComboToggles = {}

for comboName, comboData in pairs(ComboList) do
    local toggleRef = {false}  -- use table so it's passed by reference
    ComboToggles[comboName] = toggleRef

    TabCombos:AddToggle({
        Name    = comboName,
        Default = false,
        Callback = function(state)
            toggleRef[1] = state
            if state then
                -- Disable all other combos first
                for name, ref in pairs(ComboToggles) do
                    if name ~= comboName and ref[1] then
                        ref[1] = false
                    end
                end
                ComboState.Running = false  -- reset so new combo can start
                RunCombo(comboData, toggleRef)
            end
        end,
    })
end

-- ============================================================
--  TAB 2 – SETTINGS
-- ============================================================
TabSettings:AddSection({ Name = "Movement" })

-- Speed Changer
TabSettings:AddSlider({
    Name     = "WalkSpeed",
    Min      = 16,
    Max      = 500,
    Default  = 16,
    Increment = 1,
    Callback = function(val)
        pcall(function()
            LocalPlayer.Character.Humanoid.WalkSpeed = val
        end)
    end,
})

-- ──────────────────────────────────────────────
--  ESP System
-- ──────────────────────────────────────────────
TabSettings:AddSection({ Name = "ESP" })

local ESPEnabled = false
local ESPObjects  = {}  -- [player] = {highlight, billboard}

local function RemoveESP(player)
    if ESPObjects[player] then
        pcall(function()
            if ESPObjects[player].highlight then
                ESPObjects[player].highlight:Destroy()
            end
            if ESPObjects[player].billboard then
                ESPObjects[player].billboard:Destroy()
            end
        end)
        ESPObjects[player] = nil
    end
end

local function AddESP(player)
    if player == LocalPlayer then return end
    if ESPObjects[player] then return end  -- no duplicates

    local char = player.Character
    if not char then return end

    -- Highlight
    local hl = Instance.new("Highlight")
    hl.FillColor    = Color3.fromRGB(255, 50, 50)
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency    = 0.5
    hl.OutlineTransparency = 0
    hl.Adornee  = char
    hl.Parent   = char

    -- Name BillboardGui
    local bb = Instance.new("BillboardGui")
    bb.Name          = "ESP_Billboard"
    bb.Size          = UDim2.new(0, 100, 0, 30)
    bb.StudsOffset   = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop   = true
    bb.Adornee       = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
    bb.Parent        = char

    local lbl = Instance.new("TextLabel")
    lbl.Size            = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3      = Color3.new(1, 1, 1)
    lbl.TextStrokeTransparency = 0
    lbl.Text            = player.Name
    lbl.Font            = Enum.Font.GothamBold
    lbl.TextScaled      = true
    lbl.Parent          = bb

    ESPObjects[player] = { highlight = hl, billboard = bb }
end

local function RefreshESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if ESPEnabled then
            -- Re-add if character changed
            local char = player.Character
            if char and ESPObjects[player] then
                local hl = ESPObjects[player].highlight
                if hl and hl.Parent ~= char then
                    RemoveESP(player)
                    AddESP(player)
                end
            elseif char then
                AddESP(player)
            end
        end
    end
end

-- ESP Toggle
TabSettings:AddToggle({
    Name    = "Player ESP",
    Default = false,
    Callback = function(state)
        ESPEnabled = state
        if state then
            for _, player in ipairs(Players:GetPlayers()) do
                if player.Character then AddESP(player) end
            end
        else
            for player, _ in pairs(ESPObjects) do
                RemoveESP(player)
            end
        end
    end,
})

-- Handle players joining/leaving
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(1)
        if ESPEnabled then AddESP(player) end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    RemoveESP(player)
end)

-- Refresh ESP loop (handles character respawns)
task.spawn(function()
    while true do
        task.wait(3)
        if ESPEnabled then RefreshESP() end
    end
end)

-- ──────────────────────────────────────────────
--  Tween Follow / Range Assist
-- ──────────────────────────────────────────────
TabSettings:AddSection({ Name = "Tween Follow (Range Assist)" })

local FollowEnabled = false
local FollowTarget  = nil
local FOLLOW_DIST   = 10  -- studs behind target

-- Build player list for dropdown
local function GetPlayerNames()
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            table.insert(names, p.Name)
        end
    end
    return names
end

TabSettings:AddDropdown({
    Name    = "Select Target",
    Options = GetPlayerNames(),
    Default = "",
    Callback = function(selected)
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Name == selected then
                FollowTarget = p
                break
            end
        end
    end,
})

TabSettings:AddToggle({
    Name    = "Enable Follow",
    Default = false,
    Callback = function(state)
        FollowEnabled = state
    end,
})

-- Follow loop using TweenService
task.spawn(function()
    local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Linear)
    while true do
        task.wait(0.1)
        if not FollowEnabled then continue end
        if not FollowTarget  then continue end

        local targetChar = FollowTarget.Character
        if not targetChar then continue end
        local targetHRP = targetChar:FindFirstChild("HumanoidRootPart")
        if not targetHRP then continue end

        pcall(function()
            -- Re-fetch own character in case of respawn
            local myChar = LocalPlayer.Character
            if not myChar then return end
            local myHRP = myChar:FindFirstChild("HumanoidRootPart")
            if not myHRP then return end

            -- Position 10 studs behind target (using LookVector)
            local lookDir = targetHRP.CFrame.LookVector
            local targetPos = targetHRP.Position - (lookDir * FOLLOW_DIST)
            -- Keep Y same as our character (ground-level)
            targetPos = Vector3.new(targetPos.X, myHRP.Position.Y, targetPos.Z)

            local goal = { CFrame = CFrame.new(targetPos) * (myHRP.CFrame - myHRP.CFrame.Position) }
            local tween = TweenService:Create(myHRP, tweenInfo, goal)
            tween:Play()
        end)
    end
end)

-- ============================================================
--  TAB 3 – MISC
-- ============================================================
TabMisc:AddSection({ Name = "Server Management" })

-- Server Rejoin
TabMisc:AddButton({
    Name     = "🔄 Rejoin Server",
    Callback = function()
        pcall(function()
            TeleportService:TeleportToPlaceInstance(
                game.PlaceId,
                game.JobId,
                LocalPlayer
            )
        end)
    end,
})

-- Server Hop
TabMisc:AddButton({
    Name     = "🌐 Server Hop",
    Callback = function()
        task.spawn(function()
            pcall(function()
                local servers = {}
                local url = string.format(
                    "https://games.roproxy.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100",
                    game.PlaceId
                )
                local http = game:GetService("HttpService")
                local response = http:JSONDecode(game:HttpGet(url))

                if response and response.data then
                    for _, server in ipairs(response.data) do
                        if server.id ~= game.JobId and server.playing < server.maxPlayers then
                            table.insert(servers, server.id)
                        end
                    end
                end

                if #servers > 0 then
                    TeleportService:TeleportToPlaceInstance(
                        game.PlaceId,
                        servers[math.random(1, #servers)],
                        LocalPlayer
                    )
                else
                    warn("[ScourgeHub] No available servers found.")
                end
            end)
        end)
    end,
})

-- ──────────────────────────────────────────────
--  Team Selection
-- ──────────────────────────────────────────────
TabMisc:AddSection({ Name = "Team Selection" })

local function JoinTeam(teamName)
    pcall(function()
        local Teams = game:GetService("Teams")
        for _, team in ipairs(Teams:GetTeams()) do
            if team.Name:lower():find(teamName:lower()) then
                LocalPlayer.Team = team
                break
            end
        end
    end)
end

TabMisc:AddButton({
    Name     = "🏴‍☠️ Join Pirates",
    Callback = function() JoinTeam("Pirate") end,
})

TabMisc:AddButton({
    Name     = "⚓ Join Marines",
    Callback = function() JoinTeam("Marine") end,
})

-- ──────────────────────────────────────────────
--  Server Time Display
-- ──────────────────────────────────────────────
TabMisc:AddSection({ Name = "Server Info" })

local timeLabel = TabMisc:AddLabel("🕐 Server Time: --:--")

task.spawn(function()
    while true do
        task.wait(1)
        pcall(function()
            local clockTime = Lighting.ClockTime  -- 0–24 float
            local hours   = math.floor(clockTime)
            local minutes = math.floor((clockTime - hours) * 60)
            local timeStr = string.format("%02d:%02d", hours, minutes)
            if timeLabel and timeLabel.Set then
                timeLabel:Set("🕐 Server Time: " .. timeStr)
            end
        end)
    end
end)

-- ============================================================
--  TAB 4 – INFO
-- ============================================================
TabInfo:AddSection({ Name = "About Scourge Hub V3" })

TabInfo:AddLabel("👤 Creator : Scourge")
TabInfo:AddLabel("📦 Version : V3")
TabInfo:AddLabel("📅 Build   : " .. os.date("%Y-%m-%d %H:%M:%S"))
TabInfo:AddLabel("🎮 Game    : Blox Fruits")
TabInfo:AddLabel("")
TabInfo:AddLabel("────────────────────────────────")
TabInfo:AddLabel("Scourge Hub V3 is a professional")
TabInfo:AddLabel("script hub for Blox Fruits with")
TabInfo:AddLabel("a smart combo engine, ESP,")
TabInfo:AddLabel("tween-based follow assist,")
TabInfo:AddLabel("server utilities and more.")
TabInfo:AddLabel("────────────────────────────────")
TabInfo:AddLabel("⚔️  Weapon Slot System:")
TabInfo:AddLabel("  [1] = Fighting Style / Melee")
TabInfo:AddLabel("  [2] = Devil Fruit")
TabInfo:AddLabel("  [3] = Sword")
TabInfo:AddLabel("")
TabInfo:AddLabel("📋 Combo Rules:")
TabInfo:AddLabel("  After 1 → Z / X / C")
TabInfo:AddLabel("  After 2 → Z / X / C / V")
TabInfo:AddLabel("  After 3 → Z / X")
TabInfo:AddLabel("────────────────────────────────")

-- ============================================================
--  Character Respawn Handling
-- ============================================================
LocalPlayer.CharacterAdded:Connect(function(newChar)
    Character  = newChar
    HRP        = newChar:WaitForChild("HumanoidRootPart")
    Humanoid   = newChar:WaitForChild("Humanoid")

    -- Re-apply ESP to self (not needed) but refresh others
    task.wait(1)
    if ESPEnabled then RefreshESP() end
end)

-- ============================================================
--  END OF SCOURGE HUB V3
-- ============================================================
