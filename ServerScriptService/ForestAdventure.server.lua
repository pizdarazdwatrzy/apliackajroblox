-- ForestAdventure.server.lua
-- Server-side logic: checkpoints progress + DataStore save + respawn/teleport.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PROGRESS_EVENT_NAME = "ProgressUpdated"

local progressEvent = ReplicatedStorage:FindFirstChild(PROGRESS_EVENT_NAME)
if not progressEvent then
	progressEvent = Instance.new("RemoteEvent")
	progressEvent.Name = PROGRESS_EVENT_NAME
	progressEvent.Parent = ReplicatedStorage
end

local store = DataStoreService:GetDataStore("ForestAdventureProgress_v1")

local function getCheckpointsById()
	local checkpointsById = {}
	for _, inst in ipairs(workspace:GetDescendants()) do
		if inst:IsA("BasePart") then
			local rawId = inst:GetAttribute("CheckpointId")
			if rawId ~= nil then
				local id = rawId
				if typeof(rawId) == "string" then
					id = tonumber(rawId)
				end
				if typeof(id) == "number" then
					checkpointsById[id] = inst
				end
			end
		end
	end
	return checkpointsById
end

local function getExitPart()
	return workspace:FindFirstChild("ForestExit")
end

local function teleportToPart(player, part)
	local character = player.Character
	if not character then return end

	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	-- Lift slightly to avoid getting stuck in geometry.
	hrp.CFrame = part.CFrame + Vector3.new(0, 2, 0)
end

local function loadProgress(player)
	local ok, data = pcall(function()
		return store:GetAsync(tostring(player.UserId))
	end)

	if not ok then
		warn("DataStore load failed for", player.Name, data)
		return { checkpointId = 1, completed = false }
	end

	if typeof(data) ~= "table" then
		return { checkpointId = 1, completed = false }
	end

	return {
		checkpointId = data.checkpointId or 1,
		completed = data.completed == true,
	}
end

local function saveProgress(player, checkpointId, completed)
	local ok, err = pcall(function()
		store:SetAsync(tostring(player.UserId), {
			checkpointId = checkpointId,
			completed = completed == true,
		})
	end)

	if not ok then
		warn("DataStore save failed for", player.Name, err)
	end
end

Players.PlayerAdded:Connect(function(player)
	local checkpointsById = getCheckpointsById()
	local exitPart = getExitPart()

	local loaded = loadProgress(player)
	local currentCheckpointId = loaded.checkpointId or 1
	local completed = loaded.completed == true

	-- Respawn location (used when the player dies).
	if completed then
		if exitPart then
			player.RespawnLocation = exitPart
		end
	else
		local cp = checkpointsById[currentCheckpointId] or checkpointsById[1]
		if cp then
			player.RespawnLocation = cp
		end
	end

	player.CharacterAdded:Connect(function()
		-- After character spawns, teleport to the correct place.
		local checkpointsById2 = getCheckpointsById()
		local exitPart2 = getExitPart()

		if completed then
			if exitPart2 then
				teleportToPart(player, exitPart2)
			end
		else
			local cp = checkpointsById2[currentCheckpointId] or checkpointsById2[1]
			if cp then
				teleportToPart(player, cp)
			end
		end
	end)

	-- Debounce per player, per checkpoint id.
	local touchDebounce = {}

	-- Connect checkpoints.
	for id, part in pairs(checkpointsById) do
		part.Touched:Connect(function(hit)
			if completed then
				return
			end

			local character = hit and hit.Parent
			if not character then return end

			local toucher = Players:GetPlayerFromCharacter(character)
			if toucher ~= player then return end

			if touchDebounce[id] then return end
			touchDebounce[id] = true

			task.delay(0.7, function()
				touchDebounce[id] = nil
			end)

			currentCheckpointId = id
			saveProgress(player, currentCheckpointId, false)

			-- Improve UX: instant teleport + respawn location.
			player.RespawnLocation = part
			teleportToPart(player, part)

			progressEvent:FireClient(player, {
				checkpointId = currentCheckpointId,
				completed = false,
			})
		end)
	end

	-- Exit / finish.
	if exitPart then
		exitPart.Touched:Connect(function(hit)
			if completed then
				return
			end

			local character = hit and hit.Parent
			if not character then return end

			local toucher = Players:GetPlayerFromCharacter(character)
			if toucher ~= player then return end

			completed = true
			saveProgress(player, currentCheckpointId, true)

			player.RespawnLocation = exitPart
			progressEvent:FireClient(player, {
				checkpointId = currentCheckpointId,
				completed = true,
			})
		end)
	end
end)

