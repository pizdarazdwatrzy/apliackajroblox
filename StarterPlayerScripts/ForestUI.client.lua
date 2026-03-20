-- ForestUI.client.lua
-- Simple UI for objective + current checkpoint.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local progressEvent = ReplicatedStorage:WaitForChild("ProgressUpdated")

local function makeUI()
	local existing = player:WaitForChild("PlayerGui"):FindFirstChild("ForestUI")
	if existing then return existing end

	local gui = Instance.new("ScreenGui")
	gui.Name = "ForestUI"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local objectiveLabel = Instance.new("TextLabel")
	objectiveLabel.Name = "ObjectiveLabel"
	objectiveLabel.Size = UDim2.new(0, 540, 0, 60)
	objectiveLabel.Position = UDim2.new(0, 10, 0, 10)
	objectiveLabel.BackgroundTransparency = 0.3
	objectiveLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	objectiveLabel.TextScaled = true
	objectiveLabel.Font = Enum.Font.GothamBold
	objectiveLabel.Text = "Cel: dotrzyj do konca lasu!"
	objectiveLabel.Parent = gui

	local checkpointLabel = Instance.new("TextLabel")
	checkpointLabel.Name = "CheckpointLabel"
	checkpointLabel.Size = UDim2.new(0, 540, 0, 60)
	checkpointLabel.Position = UDim2.new(0, 10, 0, 70)
	checkpointLabel.BackgroundTransparency = 0.3
	checkpointLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
	checkpointLabel.TextScaled = true
	checkpointLabel.Font = Enum.Font.Gotham
	checkpointLabel.Text = "Checkpoint: 1"
	checkpointLabel.Parent = gui

	return gui
end

local gui = makeUI()
local objectiveLabel = gui:WaitForChild("ObjectiveLabel")
local checkpointLabel = gui:WaitForChild("CheckpointLabel")

local function render(state)
	if state.completed then
		objectiveLabel.Text = "Ukonczone! Gratulacje!"
	else
		objectiveLabel.Text = "Cel: dotrzyj do konca lasu!"
	end

	checkpointLabel.Text = "Checkpoint: " .. tostring(state.checkpointId or 1)
end

-- Default state (before server event arrives).
render({ checkpointId = 1, completed = false })

progressEvent.OnClientEvent:Connect(function(state)
	if typeof(state) == "table" then
		render(state)
	end
end)

