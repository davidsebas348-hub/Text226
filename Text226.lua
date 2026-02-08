local Players = game:GetService("Players")
local plr = Players.LocalPlayer
local playerGui = plr:WaitForChild("PlayerGui")

local GUI_NAME = "BringGUI" -- el nombre que tú quieras

-- Toggle por ejecución
local oldGui = playerGui:FindFirstChild(GUI_NAME)
if oldGui then
    oldGui:Destroy()
    return
end

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local plr = Players.LocalPlayer
local backpack = plr:WaitForChild("Backpack")

-- Diccionario de tools con tiempos y loadstring
local toolTimes = {
    ["Crowd Buster"] = {waitBefore=1.1, followTime=1, load="https://raw.githubusercontent.com/davidsebas348-hub/2/refs/heads/main/2.lua"},
    ["Lethal Whirlwind Stream"] = {waitBefore=0.2, followTime=0.6, load="https://raw.githubusercontent.com/davidsebas348-hub/2/refs/heads/main/2.lua"},
    ["Flowing Water"] = {waitBefore=0.1, followTime=1, load="https://raw.githubusercontent.com/davidsebas348-hub/1/refs/heads/main/1.lua"},
    ["Beatdown"] = {waitBefore=0.2, followTime=0.6, load="https://raw.githubusercontent.com/davidsebas348-hub/2/refs/heads/main/2.lua"},
    ["Crushing Pull"] = {waitBefore=0.1, followTime=0.2, load="https://raw.githubusercontent.com/davidsebas348-hub/1/refs/heads/main/1.lua"},
    ["Head First"] = {waitBefore=0.1, followTime=3, load="https://raw.githubusercontent.com/davidsebas348-hub/4/refs/heads/main/4.lua"},
    ["Atmos Cleave"] = {waitBefore=0.1, followTime=2, load="https://raw.githubusercontent.com/davidsebas348-hub/2/refs/heads/main/2.lua"},
}

-- Función para obtener la tool a usar
local function getAvailableTool()
    local char = plr.Character
    local hasLethal = (char and char:FindFirstChild("Lethal Whirlwind Stream")) or (backpack and backpack:FindFirstChild("Lethal Whirlwind Stream"))
    local hasFlowing = (char and char:FindFirstChild("Flowing Water")) or (backpack and backpack:FindFirstChild("Flowing Water"))

    -- Si ambos existen, elegir aleatoriamente
    if hasLethal and hasFlowing then
        if math.random() < 0.5 then
            return "Lethal Whirlwind Stream"
        else
            return "Flowing Water"
        end
    end

    -- Si solo uno existe
    for toolName,_ in pairs(toolTimes) do
        if (char and char:FindFirstChild(toolName)) or (backpack and backpack:FindFirstChild(toolName)) then
            return toolName
        end
    end

    return nil
end

-- ===== TELETRAP CON LOADSTRING =====
local function teleportAttack(targetHumanoidRootPart)
    local char = plr.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end

    local selectedTool = getAvailableTool()
    if not selectedTool then
        warn("No tienes ninguna tool disponible")
        return
    end

    local times = toolTimes[selectedTool] or {waitBefore=1.1, followTime=1, load=nil}
    local startPos = char.HumanoidRootPart.Position

    if times.load then
        loadstring(game:HttpGet(times.load, true))()
    end

    task.wait(times.waitBefore)

    if targetHumanoidRootPart then
        char.HumanoidRootPart.CFrame = CFrame.new(targetHumanoidRootPart.Position + Vector3.new(0,3,0))
    end

    local followConnection
    followConnection = RunService.RenderStepped:Connect(function()
        if char and char:FindFirstChild("HumanoidRootPart") and targetHumanoidRootPart then
            char.HumanoidRootPart.CFrame = targetHumanoidRootPart.CFrame
        end
    end)

    task.wait(times.followTime)
    if followConnection then followConnection:Disconnect() end

    char.HumanoidRootPart.CFrame = CFrame.new(startPos)
end

-- ===== CREAR GUI =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BringGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = plr:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0,300,0,400)
Frame.Position = UDim2.new(0,50,0,50)
Frame.BackgroundColor3 = Color3.fromRGB(0,0,0)
Frame.BackgroundTransparency = 0.1
Frame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,0,0,40)
Title.Position = UDim2.new(0,0,0,0)
Title.BackgroundTransparency = 1
Title.Text = "BRING GUI"
Title.TextColor3 = Color3.fromRGB(255,255,255)
Title.Font = Enum.Font.SourceSansBold
Title.TextScaled = true
Title.Parent = Frame

local UIScroll = Instance.new("ScrollingFrame")
UIScroll.Size = UDim2.new(1,0,1,-40)
UIScroll.Position = UDim2.new(0,0,0,40)
UIScroll.CanvasSize = UDim2.new(0,0,0,0)
UIScroll.ScrollBarThickness = 8
UIScroll.BackgroundColor3 = Color3.fromRGB(0,0,0)
UIScroll.BackgroundTransparency = 0.1
UIScroll.ScrollBarImageColor3 = Color3.fromRGB(255,255,255)
UIScroll.Parent = Frame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0,5)
UIListLayout.Parent = UIScroll

-- Drag del frame
local dragging, dragInput, dragStart, startPos
Frame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = Frame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)

Frame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		Frame.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end)

-- ===== FUNCION PARA ACTUALIZAR BOTONES =====
local function updateList()
    for _, child in ipairs(UIScroll:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end

    local yOffset = 0

    -- Jugadores
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= plr and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1,0,0,40)
            btn.Position = UDim2.new(0,0,0,yOffset)
            btn.BackgroundColor3 = Color3.fromRGB(0,0,0)
            btn.TextColor3 = Color3.fromRGB(255,255,255)
            btn.Text = pl.DisplayName
            btn.Parent = UIScroll

            btn.Activated:Connect(function()
                teleportAttack(pl.Character.HumanoidRootPart)
            end)
            yOffset = yOffset + 45
        end
    end

    -- NPC en Workspace.Live
    local liveFolder = Workspace:FindFirstChild("Live")
    if liveFolder then
        for _, npc in ipairs(liveFolder:GetChildren()) do
            if npc:FindFirstChildOfClass("Humanoid") and npc:FindFirstChild("HumanoidRootPart") then
                local btn = Instance.new("TextButton")
                btn.Size = UDim2.new(1,0,0,40)
                btn.Position = UDim2.new(0,0,0,yOffset)
                btn.BackgroundColor3 = Color3.fromRGB(0,0,0)
                btn.TextColor3 = Color3.fromRGB(255,255,255)
                btn.Text = npc.Name
                btn.Parent = UIScroll

                btn.Activated:Connect(function()
                    teleportAttack(npc.HumanoidRootPart)
                end)
                yOffset = yOffset + 45
            end
        end
    end

    UIScroll.CanvasSize = UDim2.new(0,0,0,yOffset)
end

updateList()
Players.PlayerAdded:Connect(updateList)
Players.PlayerRemoving:Connect(updateList)
Workspace.ChildAdded:Connect(updateList)
Workspace.ChildRemoved:Connect(updateList)

-- Mantener backpack actualizado después de reaparecer
plr.CharacterAdded:Connect(function(char)
    task.wait(1)
    backpack = plr:WaitForChild("Backpack")
end)
