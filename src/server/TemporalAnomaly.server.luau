-- Temporal Anomaly Effect
-- Randomly changes a tagged part's Material and Color every ~5 seconds.
-- To use: In Studio, tag any BasePart with the CollectionService tag "TemporalAnomaly".

local CollectionService = game:GetService("CollectionService")

-- Curated set of materials that look good when shuffled
local Materials: {Enum.Material} = {
	Enum.Material.Plastic,
	Enum.Material.SmoothPlastic,
	Enum.Material.Metal,
	Enum.Material.Neon,
	Enum.Material.Wood,
	Enum.Material.WoodPlanks,
	Enum.Material.Slate,
	Enum.Material.Concrete,
	Enum.Material.Marble,
	Enum.Material.Granite,
	Enum.Material.Brick,
	Enum.Material.Cobblestone,
	Enum.Material.Sand,
	Enum.Material.Ice,
	Enum.Material.Glass,
}

-- Track which instances already have a running loop to avoid duplicates
local running: {[Instance]: boolean} = {}

local function isBasePart(inst: Instance): boolean
	return inst:IsA("BasePart")
end

local function randomColor(): Color3
	-- Full RGB range; tweak if you want a specific palette
	return Color3.fromRGB(math.random(0, 255), math.random(0, 255), math.random(0, 255))
end

local function startAnomaly(part: BasePart)
	if running[part] then
		return
	end
	running[part] = true

	-- Stop the loop when the part is removed from the game
	part.AncestryChanged:Connect(function(_, parent)
		if parent == nil then
			running[part] = nil
		end
	end)

	task.spawn(function()
		-- Small random offset so not all parts change on the exact same frame
		task.wait(math.random())
		while running[part] and part.Parent ~= nil do
			local newMaterial = Materials[math.random(1, #Materials)]
			part.Material = newMaterial
			part.Color = randomColor()

			-- Optional: For MeshParts, ensure color is used
			if part:IsA("MeshPart") then
				pcall(function()
					part.UsePartColor = true
				end)
			end

			-- Wait ~5 seconds with slight jitter to keep it organic
			task.wait(5 + (math.random() - 0.5))
		end

		-- Cleanup flag
		running[part] = nil
	end)
end

-- Start effect for currently tagged parts
for _, inst in CollectionService:GetTagged("TemporalAnomaly") do
	if isBasePart(inst) then
		startAnomaly(inst :: BasePart)
	end
end

-- React to new tags while the server is running
CollectionService:GetInstanceAddedSignal("TemporalAnomaly"):Connect(function(inst)
	if isBasePart(inst) then
		startAnomaly(inst :: BasePart)
	end
end)

-- Stop effect when the tag is removed
CollectionService:GetInstanceRemovedSignal("TemporalAnomaly"):Connect(function(inst)
	if running[inst] then
		running[inst] = nil
	end
end)
