-- SpawnFuturisticTown.server.luau
-- Boots the BiomeGenerator once on server start (guards to avoid duplicate spawns)

local success, BiomeGenerator = pcall(function()
    return require(script.Parent:WaitForChild("BiomeGenerator"))
end)

if not success or type(BiomeGenerator) ~= "table" then
    warn("SpawnFuturisticTown: Could not require BiomeGenerator module")
    return
end

-- Do not spawn if it already exists
if workspace:FindFirstChild("FuturisticTownBiome") then
    print("FuturisticTownBiome already present; skipping spawn")
    return
end

-- Optional: set a custom center here
local center = Vector3.new(0, 0, 0)

-- Delay slightly so server environment stabilizes
task.delay(0.5, function()
    local ok, model = pcall(function()
        return BiomeGenerator.createFuturisticTown(workspace, center)
    end)
    if not ok then
        warn("Failed to create futuristic town:", model)
    else
        print("Spawned FuturisticTownBiome at", center)
    end
end)
