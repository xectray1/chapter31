if not (game:IsLoaded()) then game.Loaded:Wait(); end;
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/refs/heads/main/Library.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/refs/heads/main/addons/SaveManager.lua"))()
local ThemeManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/refs/heads/main/addons/ThemeManager.lua"))()
queue_on_teleport[[
if tostring(game.PlaceId) == "16485242214" then
    loadstring(game:HttpGet("https://raw.githubusercontent.com/xectray1/realloader/refs/heads/main/books.lua"))()
end
]]
local Window = Library:CreateWindow({
    Title = "                         scripthookv    weird strict dad(chapter 3)",
    Center = true,
    AutoShow = true,
})

local Tabs = {
    Main = Window:AddTab("main"),
    ['settings'] = Window:AddTab('settings'),
}

local MainBox = Tabs.Main:AddLeftGroupbox("main")
MainBox:AddButton({
    Text = "enable prompts",
    Func = function()
        local count = 0
        for _, obj in ipairs(game:GetDescendants()) do
            if obj:IsA("ProximityPrompt") and not obj.Enabled then
                obj.Enabled = true
                count += 1
            end
        end
    end,
    Tooltip = 'force enables curtains, gas, lights, ect at the beginning',
});
MainBox:AddButton("no fog", function()
    local Lighting = cloneref(game:GetService("Lighting"))
    Lighting.FogStart = 10000
    Lighting.FogEnd = 10000
    Library:Notify("fog removed", 3)
end);
MainBox:AddButton("rejoin server", function()
    queue_on_teleport[[
    loadstring(game:HttpGet("https://raw.githubusercontent.com/xectray1/realloader/refs/heads/main/books.lua"))()
    ]]
    game.Players.LocalPlayer:Kick("rejoining")
    wait()
    cloneref(game:GetService("TeleportService")):Teleport(game.PlaceId, game.Players.LocalPlayer);
end);
local InstantInteractEnabled = false
local OriginalHoldDuration = {}
local function SetInstantInteract(enabled)
    InstantInteractEnabled = enabled
    OriginalHoldDuration = {}

    local prompts = {}
    for _, obj in ipairs(game.Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") then
            table.insert(prompts, obj)
        end
    end
    for _, prompt in ipairs(prompts) do
        if enabled then
            if OriginalHoldDuration[prompt] == nil then
                OriginalHoldDuration[prompt] = prompt.HoldDuration
            end
            prompt.HoldDuration = 0
        else
            if OriginalHoldDuration[prompt] ~= nil then
                prompt.HoldDuration = OriginalHoldDuration[prompt]
            end
        end
    end
end

MainBox:AddToggle("InstantInteract", {
    Text = "instant interact",
    Default = false,
    Callback = SetInstantInteract,
})

local INFStamEnabled = false
local StaminaConnection
local function InfiniteStamina(enabled)
    INFStamEnabled = enabled

    if StaminaConnection then
        StaminaConnection:Disconnect()
        StaminaConnection = nil
    end

    if enabled then
        local StaminaValue = game.Players.LocalPlayer.PlayerGui.Time:GetChildren()[7].stamina
        local lastValue = StaminaValue.Value

        StaminaConnection = cloneref(game:GetService("RunService")).Heartbeat:Connect(function()
            if StaminaValue.Value ~= 250 then
                StaminaValue.Value = 250
            end
        end)
    end
end

MainBox:AddToggle("InfiniteStamina", {
    Text = "infinite stamina",
    Default = false,
    Callback = InfiniteStamina,
})

local FullBrightEnabled = false
local FullBrightConnection
local OriginalLightingSettings = {}

local function ToggleFullBright(enabled)
    local Lighting = cloneref(game:GetService("Lighting"))

    if FullBrightConnection then
        FullBrightConnection:Disconnect()
        FullBrightConnection = nil
    end

    FullBrightEnabled = enabled

    if enabled then
        OriginalLightingSettings = {
            Brightness = Lighting.Brightness,
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            FogStart = Lighting.FogStart,
            FogEnd = Lighting.FogEnd
        }

        Lighting.Brightness = 2
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        Lighting.FogStart = 0
        Lighting.FogEnd = 100000

        FullBrightConnection = cloneref(game:GetService("RunService")).RenderStepped:Connect(function()
            Lighting.Brightness = 2
            Lighting.Ambient = Color3.new(1, 1, 1)
            Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
            Lighting.FogStart = 0
            Lighting.FogEnd = 100000
        end)

    else
        if OriginalLightingSettings and next(OriginalLightingSettings) then
            Lighting.Brightness = OriginalLightingSettings.Brightness
            Lighting.Ambient = OriginalLightingSettings.Ambient
            Lighting.OutdoorAmbient = OriginalLightingSettings.OutdoorAmbient
            Lighting.FogStart = OriginalLightingSettings.FogStart
            Lighting.FogEnd = OriginalLightingSettings.FogEnd
        end

    end
end

MainBox:AddToggle("FullBright", {
    Text = "full bright",
    Default = false,
    Callback = ToggleFullBright,
})

local function ToggleThirdPerson(enabled)
    local player = cloneref(game:GetService("Players")).LocalPlayer

    if enabled then
        player.CameraMode = Enum.CameraMode.Classic
        player.CameraMaxZoomDistance = 128
        player.CameraMinZoomDistance = 0.5
    else
        player.CameraMode = Enum.CameraMode.LockFirstPerson
    end
end
MainBox:AddToggle("ThirdPerson", {
    Text = "third person",
    Default = false,
    Callback = ToggleThirdPerson,
})
local MainBox1 = Tabs.Main:AddRightGroupbox("items")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local GASCANS_FOLDER = Workspace.House.GasCans
local STORE_PROMPT_LOCATION = Workspace.Game.Baggage.Store
local GASCAN_ITEM_NAME = "gas can"
local RETURN_POSITION = Vector3.new(-113, 5, 61)
local function TeleportPlayer(position)
    LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(position)
    task.wait(0.2)
end
local function EquipGasCan()
    local gasCanTool = LocalPlayer.Backpack:FindFirstChild(GASCAN_ITEM_NAME)
    
    if gasCanTool then
        LocalPlayer.Character.Humanoid:EquipTool(gasCanTool)
        task.wait(0.1)
        return true
    end
    return false
end

local function AutoCollectFuel()
    while GASCANS_FOLDER:FindFirstChildOfClass("Model") do
        local availableCans = {}
        for _, child in pairs(GASCANS_FOLDER:GetChildren()) do
            if child:IsA("Model") and child.Name == "GasCan" then
                table.insert(availableCans, child)
            end
        end

        if #availableCans == 0 then
            break
        end
        local randomIndex = math.random(1, #availableCans)
        local targetCan = availableCans[randomIndex]
        local primaryPart = targetCan:FindFirstChild("Primary")
        if not primaryPart then
            task.wait(0.1)
        end

        local gasCanPrompt = primaryPart:FindFirstChildOfClass("ProximityPrompt")
        if gasCanPrompt then
            TeleportPlayer(primaryPart.Position + Vector3.new(0, 3, 0))
            fireproximityprompt(gasCanPrompt)
            task.wait(0.1)
            TeleportPlayer(RETURN_POSITION)
            
            if EquipGasCan() then
                if STORE_PROMPT_LOCATION and STORE_PROMPT_LOCATION:IsA("ProximityPrompt") then
                    fireproximityprompt(STORE_PROMPT_LOCATION)
                    task.wait(0.1)
                else
                end
            else
            end
        else
        end

        task.wait(0.1)
    end
    Library:Notify("collected all cans", 4)
end
MainBox1:AddButton("get fuel", function()
    task.spawn(AutoCollectFuel)
end);
local FRIDGE_PROMPT = Workspace.House.Rooms.Kitchen.FridgeNoodles.Primary.ProximityPrompt
local STOVE_PROMPT = Workspace.House.Rooms.Kitchen.Stove.Primary.ProximityPrompt
local STORE_PROMPT_LOCATION = Workspace.Game.Baggage.Store
local RAW_NOODLE_NAME = "Raw Noodle"
local COOKED_NOODLE_NAME = "Cooked Noodle"
local FRIDGE_POSITION = Vector3.new(-122, 5, 16)
local STOVE_POSITION = Vector3.new(-111, 5, 17)
local STORE_POSITION = Vector3.new(-113, 5, 61)
local function TeleportPlayer(position)
    LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(position)
    task.wait(0.2)
end
local function EquipTool(toolName)
    local tool = LocalPlayer.Backpack:FindFirstChild(toolName) or LocalPlayer.Character:FindFirstChild(toolName)
    
    if tool and tool:IsA("Tool") then
        LocalPlayer.Character.Humanoid:EquipTool(tool)
        task.wait(0.1)
        return true
    end
    return false
end
local function AutoNoodles()
    local lapsCompleted = 0
    local MAX_LAPS = 50
    for lap = 1, MAX_LAPS do
        lapsCompleted = lap
        TeleportPlayer(FRIDGE_POSITION)
        if FRIDGE_PROMPT and FRIDGE_PROMPT:IsA("ProximityPrompt") then
            fireproximityprompt(FRIDGE_PROMPT)
            task.wait(0.2)
        else
        end
        TeleportPlayer(STOVE_POSITION)
        if EquipTool(RAW_NOODLE_NAME) then
            if STOVE_PROMPT and STOVE_PROMPT:IsA("ProximityPrompt") then
                fireproximityprompt(STOVE_PROMPT)
                task.wait(0.2)
            else
            end
        else
        end
        TeleportPlayer(STORE_POSITION)
        if EquipTool(COOKED_NOODLE_NAME) then
            if STORE_PROMPT_LOCATION and STORE_PROMPT_LOCATION:IsA("ProximityPrompt") then
                fireproximityprompt(STORE_PROMPT_LOCATION)
                task.wait(0.2)
            else
                break
            end
        else
            if EquipTool(RAW_NOODLE_NAME) and STORE_PROMPT_LOCATION:IsA("ProximityPrompt") then
                 fireproximityprompt(STORE_PROMPT_LOCATION)
                 task.wait(0.2)
            else
                break
            end
        end

        task.wait(0.2)
    end
    Library:Notify("collected all noddles", 4);

end
MainBox1:AddButton("get noodles", function()
    task.spawn(AutoNoodles)
end);

local SHELF_PROMPT = Workspace.House.Spares["Shelf with Drinks"].Primary.ProximityPrompt
local DISPENSER_PROMPT = Workspace.House.Spares.WaterDispenser.Primary.ProximityPrompt
local STORE_PROMPT_LOCATION = Workspace.Game.Baggage.Store
local EMPTY_GLASS_NAME = "Drinking Glass"
local FULL_GLASS_NAME = "Glass of Water"
local SHELF_POSITION = Vector3.new(-126, 5, 25)
local DISPENSER_POSITION = Vector3.new(-125, 5, 30)
local STORE_POSITION = Vector3.new(-113, 5, 61)

local function TeleportPlayer(position)
    LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(position)
    task.wait(0.2)
end

local function EquipTool(toolName)
    local tool = LocalPlayer.Backpack:FindFirstChild(toolName) or LocalPlayer.Character:FindFirstChild(toolName)
    if tool and tool:IsA("Tool") then
        LocalPlayer.Character.Humanoid:EquipTool(tool)
        task.wait(0.2)
        return true
    end
    return false
end
local function AutoWater()
    local lapsCompleted = 0
    local MAX_LAPS = 50

    for lap = 1, MAX_LAPS do
        lapsCompleted = lap
        TeleportPlayer(SHELF_POSITION)
        if SHELF_PROMPT and SHELF_PROMPT:IsA("ProximityPrompt") then
            fireproximityprompt(SHELF_PROMPT)
            task.wait(0.2)
        else
            break
        end
        TeleportPlayer(DISPENSER_POSITION)
        if EquipTool(EMPTY_GLASS_NAME) then
            if DISPENSER_PROMPT and DISPENSER_PROMPT:IsA("ProximityPrompt") then
                fireproximityprompt(DISPENSER_PROMPT)
                task.wait(0.2)
            else
                break
            end
        else
            break
        end
        TeleportPlayer(STORE_POSITION)
        if EquipTool(FULL_GLASS_NAME) then
            if STORE_PROMPT_LOCATION and STORE_PROMPT_LOCATION:IsA("ProximityPrompt") then
                fireproximityprompt(STORE_PROMPT_LOCATION)
                task.wait(0.2)
            else
                break
            end
        else
            break
        end

        task.wait(0.2)
    end
    Library:Notify("got water", 4);
end
MainBox1:AddButton("get water", function()
    task.spawn(AutoWater)
end);
MainBox1:AddButton("get all", function()
    task.spawn(function()
        AutoCollectFuel()
        AutoNoodles()
        AutoWater()
        Library:Notify("collected everything", 4);
    end)
end);
local MainBox2 = Tabs.Main:AddRightGroupbox("movement")
local Players = cloneref(game:GetService("Players"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local char = Players.LocalPlayer.Character or Players.LocalPlayer.CharacterAdded:Wait()
function getRoot(char)
	local rootPart = char:FindFirstChild('HumanoidRootPart') or char:FindFirstChild('Torso') or char:FindFirstChild('UpperTorso')
	return rootPart
end
FLYING = false
QEfly = true
iyflyspeed = 50
vehicleflyspeed = 50
local flyKeyDown, flyKeyUp
function sFLY(vfly)
	local plr = game.Players.LocalPlayer
	local char = plr.Character or plr.CharacterAdded:Wait()
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		repeat task.wait() until char:FindFirstChildOfClass("Humanoid")
		humanoid = char:FindFirstChildOfClass("Humanoid")
	end

	if flyKeyDown or flyKeyUp then
		flyKeyDown:Disconnect()
		flyKeyUp:Disconnect()
	end

	local T = getRoot(char)
	if T then
		T.CanCollide = false
	end

	local CONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
	local lCONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
	local SPEED = 0
	local UIS = game:GetService("UserInputService")
	local function GetSpeed()
        return vfly and vehicleflyspeed or iyflyspeed
    end
if not UIS:GetFocusedTextBox() then
    CONTROL.F = UIS:IsKeyDown(Enum.KeyCode.W) and GetSpeed() or 0
    CONTROL.B = UIS:IsKeyDown(Enum.KeyCode.S) and -GetSpeed() or 0
    CONTROL.L = UIS:IsKeyDown(Enum.KeyCode.A) and -GetSpeed() or 0
    CONTROL.R = UIS:IsKeyDown(Enum.KeyCode.D) and GetSpeed() or 0
    if QEfly then
        CONTROL.E = UIS:IsKeyDown(Enum.KeyCode.Space) and GetSpeed() * 2 or 0
        CONTROL.Q = UIS:IsKeyDown(Enum.KeyCode.C) and -GetSpeed() * 2 or 0
    end
else
    CONTROL.F = 0
    CONTROL.B = 0
    CONTROL.L = 0
    CONTROL.R = 0
    CONTROL.E = 0
    CONTROL.Q = 0
end

	local function FLY()
		FLYING = true
		local BG = Instance.new('BodyGyro')
		local BV = Instance.new('BodyVelocity')
		BG.P = 9e4
		BG.Parent = T
		BV.Parent = T
		BG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		BG.CFrame = T.CFrame
		BV.Velocity = Vector3.new(0, 0, 0)
		BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		task.spawn(function()
			while FLYING do
				for _, part in pairs(char:GetDescendants()) do
					if part:IsA("BasePart") and not part.Anchored then
						part.CanCollide = false
					end
				end
				task.wait(0.1)
			end
		end)

		task.spawn(function()
            repeat
                task.wait()
                local camera = workspace.CurrentCamera
                if not vfly and humanoid then
                    humanoid.PlatformStand = true
                    T.CanCollide = false
                end
                if not UIS:GetFocusedTextBox() then
                    CONTROL.F = UIS:IsKeyDown(Enum.KeyCode.W) and GetSpeed() or 0
	                CONTROL.B = UIS:IsKeyDown(Enum.KeyCode.S) and -GetSpeed() or 0
	                CONTROL.L = UIS:IsKeyDown(Enum.KeyCode.A) and -GetSpeed() or 0
	                CONTROL.R = UIS:IsKeyDown(Enum.KeyCode.D) and GetSpeed() or 0
                    if QEfly then
                        CONTROL.E = UIS:IsKeyDown(Enum.KeyCode.Space) and GetSpeed() * 2 or 0
		                CONTROL.Q = UIS:IsKeyDown(Enum.KeyCode.C) and -GetSpeed() * 2 or 0
                    end
                else
                    CONTROL.F = 0
                    CONTROL.B = 0
	                CONTROL.L = 0
	                CONTROL.R = 0
	                CONTROL.E = 0
	                CONTROL.Q = 0
                end
                
                if CONTROL.L + CONTROL.R ~= 0 or CONTROL.F + CONTROL.B ~= 0 or CONTROL.Q + CONTROL.E ~= 0 then
                    SPEED = GetSpeed() * 0.01
                elseif SPEED ~= 0 then
                    SPEED = 0
                end
                
                if (CONTROL.L + CONTROL.R) ~= 0 or (CONTROL.F + CONTROL.B) ~= 0 or (CONTROL.Q + CONTROL.E) ~= 0 then
                    BV.Velocity = ((camera.CFrame.LookVector * (CONTROL.F + CONTROL.B)) +
                    ((camera.CFrame * CFrame.new(CONTROL.L + CONTROL.R,
                    (CONTROL.F + CONTROL.B + CONTROL.Q + CONTROL.E) * 0.2, 0).p) - camera.CFrame.p)) * SPEED
                    lCONTROL = {F = CONTROL.F, B = CONTROL.B, L = CONTROL.L, R = CONTROL.R}
                elseif SPEED ~= 0 then
                    BV.Velocity = ((camera.CFrame.LookVector * (lCONTROL.F + lCONTROL.B)) +
                    ((camera.CFrame * CFrame.new(lCONTROL.L + lCONTROL.R,
                    (lCONTROL.F + lCONTROL.B + CONTROL.Q + CONTROL.E) * 0.2, 0).p) - camera.CFrame.p)) * SPEED
                else
                    BV.Velocity = Vector3.new(0, 0, 0)
                end
                BG.CFrame = camera.CFrame
            until not FLYING

			CONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
			lCONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
			SPEED = 1
			BG:Destroy()
			BV:Destroy()

			if humanoid then
				humanoid.PlatformStand = false
			end

			for _, part in pairs(char:GetDescendants()) do
				if part:IsA("BasePart") and not part.Anchored then
					part.CanCollide = true
				end
			end
		end)
	end

flyKeyDown = UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or UIS:GetFocusedTextBox() then return end
    if input.KeyCode == Enum.KeyCode.W then
        CONTROL.F = GetSpeed()
    elseif input.KeyCode == Enum.KeyCode.S then
        CONTROL.B = -GetSpeed()
    elseif input.KeyCode == Enum.KeyCode.A then
        CONTROL.L = -GetSpeed()
    elseif input.KeyCode == Enum.KeyCode.D then
        CONTROL.R = GetSpeed()
    elseif input.KeyCode == Enum.KeyCode.Space and QEfly then
        CONTROL.E = GetSpeed() * 2
    elseif input.KeyCode == Enum.KeyCode.C and QEfly then
        CONTROL.Q = -GetSpeed() * 2
    end
end)

flyKeyUp = UIS.InputEnded:Connect(function(input, gameProcessed)
    if gameProcessed or UIS:GetFocusedTextBox() then return end
    if input.KeyCode == Enum.KeyCode.W then
        CONTROL.F = 0
    elseif input.KeyCode == Enum.KeyCode.S then
        CONTROL.B = 0
    elseif input.KeyCode == Enum.KeyCode.A then
        CONTROL.L = 0
    elseif input.KeyCode == Enum.KeyCode.D then
        CONTROL.R = 0
    elseif input.KeyCode == Enum.KeyCode.Space then
        CONTROL.E = 0
    elseif input.KeyCode == Enum.KeyCode.C then
        CONTROL.Q = 0
		end
	end)
	FLY()
end
function NOFLY()
	FLYING = false

	if flyKeyDown then
		flyKeyDown:Disconnect()
	end
	if flyKeyUp then
		flyKeyUp:Disconnect()
	end

	local char = Players.LocalPlayer.Character
	if not char then return end

	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = false
	end

	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") and not part.Anchored then
			part.CanCollide = true
		end
	end

	pcall(function()
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end)
end
local FlightToggle = MainBox2:AddToggle("flighttoggle", {
    Text = "Fly",
    Default = false,
    Callback = function(state)
        if state then
            sFLY(false)
        else
            NOFLY()
        end
    end
})

FlightToggle:AddKeyPicker("flighttoggle_key", {
    Default = "X",
    NoUI = false,
    Text = "fly",
    Mode = "Toggle",
    SyncToggleState = true,
})

MainBox2:AddSlider("flightspeed", {
    Text = "speed",
    Default = 50,
    Min = 50,
    Max = 1000,
    Rounding = 0,
    Compact = true,
    Callback = function(value)
        iyflyspeed = value
        vehicleflyspeed = value
    end
})

local NoclipEnabled = false
local NoclipConnection
local function ToggleNoclip(enabled)
    NoclipEnabled = enabled

    if NoclipConnection then
        NoclipConnection:Disconnect()
        NoclipConnection = nil
    end

    if enabled then
        local player = game.Players.LocalPlayer
        NoclipConnection = cloneref(game:GetService("RunService")).RenderStepped:Connect(function()
            local character = player.Character
            if character then
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        local player = game.Players.LocalPlayer
        local character = player.Character
        if character then
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end
end
local NoclipToggle = MainBox2:AddToggle("NoclipToggle", {
    Text = "noclip",
    Default = false,
    Callback = ToggleNoclip,
});
NoclipToggle:AddKeyPicker("NoclipToggleKey", {
    Default = "Z",
    NoUI = false,
    Text = "noclip",
    Mode = "Toggle",
    SyncToggleState = true,
});
local WalkSpeedEnabled = false
local WalkSpeedMultiplier = 1
local WalkSpeedConnection
local function ToggleWalkSpeed(enabled)
    WalkSpeedEnabled = enabled

    if WalkSpeedConnection then
        WalkSpeedConnection:Disconnect()
        WalkSpeedConnection = nil
    end

    if enabled then
        local player = game.Players.LocalPlayer
        WalkSpeedConnection = cloneref(game:GetService("RunService")).Heartbeat:Connect(function(deltaTime)
            local character = player.Character
            if character and character:FindFirstChild("HumanoidRootPart") and character:FindFirstChild("Humanoid") then
                local HRP = character.HumanoidRootPart
                local humanoid = character.Humanoid
                local MoveDirection = humanoid.MoveDirection
                if MoveDirection.Magnitude > 0 then
                    local moveDelta = MoveDirection.Unit * humanoid.WalkSpeed * WalkSpeedMultiplier * deltaTime
                    HRP.CFrame = HRP.CFrame + moveDelta
                end
            end
        end)
    end
end
local WalkSpeedToggle = MainBox2:AddToggle("WalkSpeedToggle", {
    Text = "speed",
    Default = false,
    Callback = ToggleWalkSpeed,
})
WalkSpeedToggle:AddKeyPicker("WalkSpeedToggleKey", {
    Default = "C",
    NoUI = false,
    Text = "speed",
    Mode = "Toggle",
    SyncToggleState = true,
})
MainBox2:AddSlider("WalkSpeedMultiplier", {
    Text = "amount",
    Default = 1,
    Min = 1,
    Max = 10,
    Rounding = 1,
    Compact = true,
    Callback = function(value)
        WalkSpeedMultiplier = value
    end,
})
Library.KeybindFrame.Visible = true;
local MenuGroup = Tabs['settings']:AddLeftGroupbox('ui')
MenuGroup:AddLabel('toggle ui'):AddKeyPicker("uitoggle", { Default = 'End', NoUI = true, Text = 'UI Bind' })
MenuGroup:AddButton('Unload', function() Library:Unload() end)
Library.ToggleKeybind = Options.uitoggle
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:BuildConfigSection(Tabs['settings'])
ThemeManager:ApplyToTab(Tabs['settings'])
