-- TemporalZones Module
-- Detects when players are inside parts tagged "TemporalZone" and applies a
-- Temporal Sickness debuff if they stay inside a specific zone for > threshold seconds.
-- Public API:
--   TemporalZones.checkAndApplyTemporalSickness(player: Player, zone: BasePart, thresholdSeconds?: number): boolean
--   TemporalZones.start(): () -> ()  -- starts listeners for zones and players

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local TAG_TEMPORAL_ZONE = "TemporalZone"
local DEFAULT_THRESHOLD = 10 -- seconds
local SICK_WALKSPEED = 10 -- reduced WalkSpeed when sick (default is 16)

export type ZoneState = {
	enteredAt: number?,
	inside: boolean,
	sickApplied: boolean,
}

local TemporalZones = {}

-- Data: per player, per zone
local playerZoneState: {[Player]: {[BasePart]: ZoneState}} = {}
-- Track how many zones a player is currently inside (for optional auto-removal)
local playerInsideCount: {[Player]: number} = {}

local function getCharacter(player: Player): Model?
	local character = player.Character
	if character and character.Parent then
		return character
	end
	return nil
end

local function getHumanoid(player: Player): Humanoid?
	local character = getCharacter(player)
	if not character then
		return nil
	end
	return character:FindFirstChildOfClass("Humanoid")
end

local function safeNumberAttr(inst: Instance, name: string, default: number): number
	local v = inst:GetAttribute(name)
	if type(v) == "number" then
		return v
	end
	return default
end

local function applyTemporalSickness(player: Player)
	local humanoid = getHumanoid(player)
	if not humanoid then
		return
	end
	if humanoid:GetAttribute("TemporalSickness") then
		return
	end
	-- store previous speed only the first time we apply
	if humanoid:GetAttribute("TemporalPrevWalkSpeed") == nil then
		humanoid:SetAttribute("TemporalPrevWalkSpeed", humanoid.WalkSpeed)
	end
	-- apply debuff
	humanoid.WalkSpeed = SICK_WALKSPEED
	humanoid:SetAttribute("TemporalSickness", true)
end

local function removeTemporalSickness(player: Player)
	local humanoid = getHumanoid(player)
	if not humanoid then
		return
	end
	if humanoid:GetAttribute("TemporalSickness") then
		humanoid:SetAttribute("TemporalSickness", false)
		local prev = safeNumberAttr(humanoid, "TemporalPrevWalkSpeed", 16)
		humanoid.WalkSpeed = prev
		-- clear stored value so future debuffs re-capture current speed
		humanoid:SetAttribute("TemporalPrevWalkSpeed", nil)
	end
end

-- Public function: checks a specific zone timer for a player and applies debuff if threshold exceeded
function TemporalZones.checkAndApplyTemporalSickness(player: Player, zone: BasePart, thresholdSeconds: number?): boolean
	local zones = playerZoneState[player]
	if not zones then
		return false
	end
	local state = zones[zone]
	if not state or not state.inside then
		return false
	end
	local enteredAt = state.enteredAt
	if not enteredAt then
		return false
	end
	local threshold = thresholdSeconds or DEFAULT_THRESHOLD
	if os.clock() - enteredAt >= threshold then
		if not state.sickApplied then
			applyTemporalSickness(player)
			state.sickApplied = true
		end
		return true
	end
	return false
end

local function ensurePlayerState(player: Player)
	if not playerZoneState[player] then
		playerZoneState[player] = {}
		playerInsideCount[player] = 0
	end
end

local function onPlayerRemoving(player: Player)
	-- cleanup and remove debuff
	removeTemporalSickness(player)
	playerZoneState[player] = nil
	playerInsideCount[player] = nil
end

local function onCharacterAdded(player: Player, _character: Model)
	-- When they respawn, clear any lingering debuff and re-capture speeds if needed later
	removeTemporalSickness(player)
end

local function asPlayer(inst: Instance): Player?
	local model = inst:FindFirstAncestorOfClass("Model")
	if not model then
		return nil
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return nil
	end
	return Players:GetPlayerFromCharacter(model)
end

local function beginZoneTracking(zone: BasePart)
	-- ensure structures
	for _, player in Players:GetPlayers() do
		ensurePlayerState(player)
	end

	-- Handle zone removal cleanup
	zone.AncestryChanged:Connect(function(_, parent)
		if parent == nil then
			for player, zones in pairs(playerZoneState) do
				zones[zone] = nil
			end
		end
	end)

	-- On enter
	zone.Touched:Connect(function(hit: BasePart)
		local player = asPlayer(hit)
		if not player then return end
		ensurePlayerState(player)
		local zones = playerZoneState[player]
		local state = zones[zone]
		if not state or not state.inside then
			zones[zone] = {
				enteredAt = os.clock(),
				inside = true,
				sickApplied = false,
			}
			playerInsideCount[player] = (playerInsideCount[player] or 0) + 1
			-- Fire a delayed check; only applies if they are still inside
			task.delay(DEFAULT_THRESHOLD, function()
				TemporalZones.checkAndApplyTemporalSickness(player, zone)
			end)
		end
	end)

	-- On exit
	zone.TouchEnded:Connect(function(hit: BasePart)
		local player = asPlayer(hit)
		if not player then return end
		local zones = playerZoneState[player]
		if not zones then return end
		local state = zones[zone]
		if state and state.inside then
			state.inside = false
			state.enteredAt = nil
			playerInsideCount[player] = math.max((playerInsideCount[player] or 1) - 1, 0)
			-- Optional: remove debuff when they leave all zones
			if playerInsideCount[player] == 0 then
				removeTemporalSickness(player)
			end
		end
	end)
end

function TemporalZones.start()
	-- existing zones
	for _, inst in CollectionService:GetTagged(TAG_TEMPORAL_ZONE) do
		if inst:IsA("BasePart") then
			beginZoneTracking(inst)
		end
	end
	-- new zones
	CollectionService:GetInstanceAddedSignal(TAG_TEMPORAL_ZONE):Connect(function(inst)
		if inst:IsA("BasePart") then
			beginZoneTracking(inst)
		end
	end)
	-- player lifecycle
	Players.PlayerAdded:Connect(function(player)
		ensurePlayerState(player)
		player.CharacterAdded:Connect(function(char)
			onCharacterAdded(player, char)
		end)
	end)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
end

return TemporalZones
