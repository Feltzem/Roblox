--! Biome Generation Script for Chronoshift: Temporal Stranding
--
-- Generate a futuristic town biome
--
-- - Procedurally generated futuristic buildings with glowing lines (using neon parts).
-- - Holographic signs that display animated text.
-- - A system of floating roads or walkways.
-- - Flying vehicles that follow a predefined path.
-- - Glowing, ethereal flora.
--
-- --- BEGIN SCRIPT ---

local BiomeGenerator = {}

function BiomeGenerator.createFuturisticTown(parentModel, center)
    -- This function will handle the entire generation process.
    -- First, create a new model to contain all the biome's parts.
    local biomeModel = Instance.new("Model")
    biomeModel.Name = "FuturisticTownBiome"
    biomeModel.Parent = parentModel or workspace

    local TweenService = game:GetService("TweenService")
    local RunService = game:GetService("RunService")

    -- Utility: random helper
    local function randf(min, max)
        return min + math.random() * (max - min)
    end

    local function makePrimary(model)
        -- Try to set the first child BasePart as PrimaryPart
        for _, ch in ipairs(model:GetChildren()) do
            if ch:IsA("BasePart") then
                model.PrimaryPart = ch
                return
            end
        end
    end

    --[[
        Futuristic buildings.
        Generates a single building. The building consists of multiple parts,
        some of which are neon to create glowing lines and windows. Buildings have varying heights and widths
    ]]
    local function createBuilding(position, size)
        -- Create a building with one of several random styles for variety
        local model = Instance.new("Model")
        model.Name = "FuturisticBuilding"
        model.Parent = biomeModel

        local neonPalette = {
            Color3.fromRGB(0, 255, 230),
            Color3.fromRGB(110, 200, 255),
            Color3.fromRGB(255, 100, 220),
            Color3.fromRGB(120, 255, 140),
        }

        local style = math.random(1, 4)
        local neonColor = neonPalette[math.random(1, #neonPalette)]

        -- Helper to make thin neon strips
        local function makeNeonStrip(cframe, size, color)
            local p = Instance.new("Part")
            p.Anchored = true
            p.CanCollide = false
            p.Material = Enum.Material.Neon
            p.Color = color or neonColor
            p.Size = size
            p.CFrame = cframe
            p.Parent = model
            return p
        end

        if style == 1 then
            -- Style 1: Tall tower with vertical trims (classic)
            local base = Instance.new("Part")
            base.Anchored = true
            base.Size = Vector3.new(size.X, size.Y, size.Z)
            base.Material = Enum.Material.Metal
            base.Color = Color3.fromRGB(80, 90, 100)
            base.CFrame = CFrame.new(position + Vector3.new(0, size.Y / 2, 0))
            base.Name = "Core"
            base.Parent = model

            local trimThickness = math.max(0.2, math.min(size.X, size.Z) * 0.06)
            local offsets = {
                Vector3.new( size.X/2 + trimThickness/2, 0,  size.Z/2 + trimThickness/2),
                Vector3.new(-size.X/2 - trimThickness/2, 0,  size.Z/2 + trimThickness/2),
                Vector3.new( size.X/2 + trimThickness/2, 0, -size.Z/2 - trimThickness/2),
                Vector3.new(-size.X/2 - trimThickness/2, 0, -size.Z/2 - trimThickness/2),
            }
            for _, off in ipairs(offsets) do
                makeNeonStrip(base.CFrame * CFrame.new(off.X, 0, off.Z), Vector3.new(trimThickness, size.Y + 0.1, trimThickness))
            end

            local bandCount = math.clamp(math.floor(size.Y / 6), 3, 10)
            for i = 1, bandCount do
                local y = -size.Y/2 + (i * (size.Y/(bandCount+1)))
                local function band(length, axis)
                    if axis == "X" then
                        makeNeonStrip(base.CFrame * CFrame.new(0, y, size.Z/2 + 0.11), Vector3.new(length, 0.2, 0.2))
                        makeNeonStrip(base.CFrame * CFrame.new(0, y, -size.Z/2 - 0.11), Vector3.new(length, 0.2, 0.2))
                    else
                        makeNeonStrip(base.CFrame * CFrame.new(size.X/2 + 0.11, y, 0), Vector3.new(0.2, 0.2, length))
                        makeNeonStrip(base.CFrame * CFrame.new(-size.X/2 - 0.11, y, 0), Vector3.new(0.2, 0.2, length))
                    end
                end
                band(size.X, "X")
                band(size.Z, "Z")
            end

            local roofPad = Instance.new("Part")
            roofPad.Anchored = true
            roofPad.Size = Vector3.new(size.X * 0.7, 0.6, size.Z * 0.7)
            roofPad.Material = Enum.Material.Concrete
            roofPad.Color = Color3.fromRGB(70, 75, 85)
            roofPad.CFrame = base.CFrame * CFrame.new(0, size.Y/2 + 0.4, 0)
            roofPad.Parent = model

            local antenna = Instance.new("Part")
            antenna.Anchored = true
            antenna.Size = Vector3.new(0.3, math.max(4, size.Y * 0.15), 0.3)
            antenna.Material = Enum.Material.Neon
            antenna.Color = neonColor
            antenna.CFrame = roofPad.CFrame * CFrame.new(randf(-size.X*0.2, size.X*0.2), antenna.Size.Y/2 + 0.3, randf(-size.Z*0.2, size.Z*0.2))
            antenna.CanCollide = false
            antenna.Parent = model

        elseif style == 2 then
            -- Style 2: Stacked offset blocks (stepped modern tower)
            local stacks = math.random(2, 5)
            local blockHeight = size.Y / stacks
            for i = 1, stacks do
                local fraction = 1 - (i-1) / stacks * 0.6
                local bx = math.max(6, size.X * fraction)
                local bz = math.max(6, size.Z * fraction)
                local by = blockHeight
                local y = (i-1) * by
                local offsetX = randf(-size.X*0.12, size.X*0.12)
                local offsetZ = randf(-size.Z*0.12, size.Z*0.12)
                local part = Instance.new("Part")
                part.Anchored = true
                part.Size = Vector3.new(bx, by, bz)
                part.Material = Enum.Material.SmoothPlastic
                part.Color = Color3.fromRGB(90, 95, 105)
                part.CFrame = CFrame.new(position + Vector3.new(offsetX, y + by/2, offsetZ))
                part.Parent = model

                -- Add neon underhangs
                makeNeonStrip(part.CFrame * CFrame.new(0, -by/2 - 0.05, 0), Vector3.new(bx * 0.9, 0.1, bz * 0.9))
            end

        elseif style == 3 then
            -- Style 3: Cylindrical tower with glowing horizontal rings
            local diameter = math.max(size.X, size.Z)
            local core = Instance.new("Part")
            core.Anchored = true
            core.Size = Vector3.new(diameter, size.Y, diameter)
            core.Shape = Enum.PartType.Cylinder
            core.Material = Enum.Material.Metal
            core.Color = Color3.fromRGB(85, 95, 105)
            core.CFrame = CFrame.new(position + Vector3.new(0, size.Y/2, 0))
            core.Parent = model

            local ringCount = math.clamp(math.floor(size.Y / 8), 3, 8)
            for i = 1, ringCount do
                local y = -size.Y/2 + (i * (size.Y/(ringCount+1)))
                local ring = Instance.new("Part")
                ring.Anchored = true
                ring.Size = Vector3.new(diameter * 1.05, 0.2, diameter * 1.05)
                ring.Material = Enum.Material.Neon
                ring.Color = neonColor
                ring.CFrame = core.CFrame * CFrame.new(0, y, 0)
                ring.Parent = model
            end

        else
            -- Style 4: Tapered spire with glass balconies
            local levels = math.random(3, 6)
            for i = 1, levels do
                local t = (i-1)/(levels)
                local sx = math.lerp(size.X, size.X * 0.25, t)
                local sz = math.lerp(size.Z, size.Z * 0.25, t)
                local sy = size.Y / levels
                local y = (i-1) * sy
                local part = Instance.new("Part")
                part.Anchored = true
                part.Size = Vector3.new(sx, sy, sz)
                part.Material = Enum.Material.Glass
                part.Transparency = 0.2 + t * 0.4
                part.Color = Color3.fromRGB(140, 200, 255)
                part.CFrame = CFrame.new(position + Vector3.new(0, y + sy/2, 0))
                part.Parent = model

                -- balcony
                if i < levels then
                    local bal = Instance.new("Part")
                    bal.Anchored = true
                    bal.Size = Vector3.new(sx * 0.8, 0.2, sz * 0.35)
                    bal.Material = Enum.Material.Glass
                    bal.Transparency = 0.25
                    bal.Color = Color3.fromRGB(180, 230, 255)
                    bal.CFrame = part.CFrame * CFrame.new(sx * 0.4 + bal.Size.X/2, 0, 0)
                    bal.Parent = model
                    makeNeonStrip(bal.CFrame * CFrame.new(0, 0.15, 0), Vector3.new(bal.Size.X, 0.05, bal.Size.Z))
                end
            end
        end

        makePrimary(model)
        return model
    end

    --[[
        Holographic sign
        Generates a sign with a transparent part and text 
        that fades in and out, simulating a hologram effect
    ]]
    local function createHolographicSign(position, text)
        local pole = Instance.new("Part")
        pole.Anchored = true
        pole.Size = Vector3.new(0.4, 6, 0.4)
        pole.Material = Enum.Material.Metal
        pole.Color = Color3.fromRGB(80, 90, 100)
        pole.CFrame = CFrame.new(position + Vector3.new(0, pole.Size.Y/2, 0))
        pole.Parent = biomeModel

        local panel = Instance.new("Part")
        panel.Anchored = true
        panel.Size = Vector3.new(10, 4, 0.2)
        panel.Material = Enum.Material.Glass
        panel.Transparency = 0.3
        panel.Color = Color3.fromRGB(150, 255, 255)
        panel.CFrame = pole.CFrame * CFrame.new(0, pole.Size.Y/2 + 2, 0) * CFrame.Angles(0, math.rad(15), 0)
        panel.Name = "HoloPanel"
        panel.CanCollide = false
        panel.Parent = biomeModel

        -- Neon frame
        for _, x in ipairs({-1, 1}) do
            local frame = Instance.new("Part")
            frame.Anchored = true
            frame.Material = Enum.Material.Neon
            frame.Color = Color3.fromRGB(0, 255, 230)
            frame.Size = Vector3.new(0.2, panel.Size.Y + 0.2, 0.2)
            frame.CFrame = panel.CFrame * CFrame.new((panel.Size.X/2 + 0.2) * x, 0, 0)
            frame.CanCollide = false
            frame.Parent = biomeModel
        end

        -- Surface GUI hologram
        local gui = Instance.new("SurfaceGui")
        gui.Adornee = panel
        gui.Face = Enum.NormalId.Front
        gui.LightInfluence = 0
        gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
        gui.PixelsPerStud = 50
        gui.AlwaysOnTop = true
        gui.Parent = panel

        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.Text = text or "Welcome to Neo-Veridia"
        label.TextColor3 = Color3.fromRGB(200, 255, 255)
        label.TextStrokeTransparency = 0.5
        label.Font = Enum.Font.GothamSemibold
        label.TextScaled = true
        label.Parent = gui

        -- Hologram flicker animation
        task.spawn(function()
            while panel.Parent do
                local to = math.random() > 0.5 and 0.1 or 0.5
                local tween = TweenService:Create(label, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {TextTransparency = to})
                tween:Play()
                tween.Completed:Wait()
                task.wait(randf(0.2, 0.6))
            end
        end)

        return panel
    end

    --[[
        A function to generate a simple flying vehicle model and 
        moves the vehicle along a predefined set of waypoints
    ]]
    local function createFlyingVehicle(startPosition, waypoints)
        -- Vehicle model
        local model = Instance.new("Model")
        model.Name = "Skimmer"
        model.Parent = biomeModel

        local body = Instance.new("Part")
        body.Name = "Body"
        body.Anchored = true
        body.Size = Vector3.new(2, 0.8, 4)
        body.Material = Enum.Material.SmoothPlastic
        body.Color = Color3.fromRGB(90, 90, 95)
        body.CFrame = CFrame.new(startPosition)
        body.Parent = model

        local canopy = Instance.new("Part")
        canopy.Name = "Canopy"
        canopy.Anchored = true
        canopy.Size = Vector3.new(1.8, 0.6, 2.5)
        canopy.Material = Enum.Material.Glass
        canopy.Transparency = 0.3
        canopy.Color = Color3.fromRGB(140, 220, 255)
        canopy.CFrame = body.CFrame * CFrame.new(0, 0.6, 0)
        canopy.CanCollide = false
        canopy.Parent = model

        local thrusterL = Instance.new("Part")
        thrusterL.Anchored = true
        thrusterL.Size = Vector3.new(0.3, 0.3, 0.8)
        thrusterL.Material = Enum.Material.Neon
        thrusterL.Color = Color3.fromRGB(0, 255, 230)
        thrusterL.CFrame = body.CFrame * CFrame.new(-0.8, -0.2, -1.8)
        thrusterL.CanCollide = false
        thrusterL.Parent = model

        local thrusterR = thrusterL:Clone()
        thrusterR.CFrame = body.CFrame * CFrame.new(0.8, -0.2, -1.8)
        thrusterR.Parent = model

        model.PrimaryPart = body

        -- Movement loop using tweens
        task.spawn(function()
            local idx = 1
            while model.Parent do
                local nextPos = waypoints[idx]
                idx = idx % #waypoints + 1
                local here = model.PrimaryPart.CFrame
                local there = CFrame.new(nextPos)
                -- Face direction of travel
                local dir = (nextPos - here.Position)
                if dir.Magnitude > 0.001 then
                    there = CFrame.new(here.Position, here.Position + Vector3.new(dir.X, 0, dir.Z)) * CFrame.new(0, 0, -dir.Magnitude)
                    there = CFrame.new(nextPos, nextPos + Vector3.new(dir.X, 0, dir.Z))
                end
                local distance = (nextPos - here.Position).Magnitude
                local speed = 20 -- studs/sec
                local t = math.clamp(distance / speed, 0.8, 6)
                local tween = TweenService:Create(model.PrimaryPart, TweenInfo.new(t, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {CFrame = there})
                tween:Play()
                tween.Completed:Wait()
                task.wait(0.15)
            end
        end)

        return model
    end

    -- Call the functions to populate the biome.
    -- createBuilding(Vector3.new(0, 5, 0), Vector3.new(20, 30, 20))
    -- createHolographicSign(Vector3.new(15, 15, -10), "Welcome to Neo-Veridia")
    -- createFlyingVehicle(...)

    -- Floating roads/walkways generator between two positions at given height
    local function createFloatingRoad(p1: Vector3, p2: Vector3, height: number, width: number)
        local mid = (p1 + p2) / 2
        local delta = p2 - p1
        local length = delta.Magnitude
        if length < 1 then return end
        local road = Instance.new("Part")
        road.Name = "FloatingRoad"
        road.Anchored = true
        road.CanCollide = true
        road.Material = Enum.Material.Concrete
        road.Color = Color3.fromRGB(60, 60, 70)
        road.Size = Vector3.new(width, 0.6, length)
        road.CFrame = CFrame.new(mid.X, height, mid.Z) * CFrame.Angles(0, math.atan2(delta.X, delta.Z), 0)
        road.Parent = biomeModel

        -- Neon center stripe
        local stripe = Instance.new("Part")
        stripe.Name = "NeonStripe"
        stripe.Anchored = true
        stripe.CanCollide = false
        stripe.Material = Enum.Material.Neon
        stripe.Color = Color3.fromRGB(0, 255, 230)
        stripe.Size = Vector3.new(width * 0.1, 0.1, length + 0.2)
        stripe.CFrame = road.CFrame * CFrame.new(0, 0.1, 0)
        stripe.Parent = biomeModel

        return road
    end

    -- Glowing flora cluster
    local function createFloraCluster(center: Vector3, radius: number, count: number)
        for i = 1, count do
            local angle = math.random() * math.pi * 2
            local r = randf(radius * 0.2, radius)
            local pos = center + Vector3.new(math.cos(angle) * r, 0, math.sin(angle) * r)

            local stem = Instance.new("Part")
            stem.Anchored = true
            stem.CanCollide = false
            stem.Material = Enum.Material.Neon
            stem.Color = Color3.fromRGB(180, 255, 230)
            stem.Size = Vector3.new(0.2, randf(2.5, 4.5), 0.2)
            stem.CFrame = CFrame.new(pos + Vector3.new(0, stem.Size.Y/2, 0))
            stem.Parent = biomeModel

            local orb = Instance.new("Part")
            orb.Shape = Enum.PartType.Ball
            orb.Anchored = true
            orb.CanCollide = false
            orb.Material = Enum.Material.Neon
            orb.Color = Color3.fromRGB(110, 220, 255)
            orb.Size = Vector3.new(0.9, 0.9, 0.9)
            orb.CFrame = stem.CFrame * CFrame.new(0, stem.Size.Y/2 + 0.6, 0)
            orb.Parent = biomeModel

            local light = Instance.new("PointLight")
            light.Color = orb.Color
            light.Brightness = 2
            light.Range = 10
            light.Parent = orb
        end
    end

    -- Layout: grid of buildings, floating roads connecting rows/columns, signs near center
    math.randomseed(tick() % 1 * 1e7)

    local cityCenter = center or Vector3.new(0, 0, 0)
    local gridSizeX, gridSizeZ = 4, 3
    local lot = Vector3.new(40, 0, 40) -- spacing per lot
    local roadHeight = 15
    local roadWidth = 10

    local buildingPositions = {}
    for gx = 1, gridSizeX do
        for gz = 1, gridSizeZ do
            local offset = Vector3.new((gx - (gridSizeX+1)/2) * lot.X, 0, (gz - (gridSizeZ+1)/2) * lot.Z)
            local basePos = cityCenter + offset
            local size = Vector3.new(randf(16, 26), randf(35, 60), randf(16, 26))
            table.insert(buildingPositions, basePos)
            createBuilding(basePos, size)
        end
    end

    -- Floating roads along rows
    for gx = 1, gridSizeX do
        for gz = 1, gridSizeZ - 1 do
            local p1 = cityCenter + Vector3.new((gx - (gridSizeX+1)/2) * lot.X, 0, (gz - (gridSizeZ+1)/2) * lot.Z)
            local p2 = cityCenter + Vector3.new((gx - (gridSizeX+1)/2) * lot.X, 0, ((gz+1) - (gridSizeZ+1)/2) * lot.Z)
            createFloatingRoad(p1, p2, roadHeight, roadWidth)
        end
    end
    -- Floating roads along columns
    for gz = 1, gridSizeZ do
        for gx = 1, gridSizeX - 1 do
            local p1 = cityCenter + Vector3.new((gx - (gridSizeX+1)/2) * lot.X, 0, (gz - (gridSizeZ+1)/2) * lot.Z)
            local p2 = cityCenter + Vector3.new(((gx+1) - (gridSizeX+1)/2) * lot.X, 0, (gz - (gridSizeZ+1)/2) * lot.Z)
            createFloatingRoad(p1, p2, roadHeight, roadWidth)
        end
    end

    -- Signs near the center
    createHolographicSign(cityCenter + Vector3.new(0, 8, -lot.Z*1.1), "Welcome to Neo-Veridia")
    createHolographicSign(cityCenter + Vector3.new(lot.X*1.1, 8, 0), "District A")
    createHolographicSign(cityCenter + Vector3.new(-lot.X*1.1, 8, 0), "District B")

    -- Flora clusters in open squares
    createFloraCluster(cityCenter + Vector3.new(lot.X*0.5, 0, lot.Z*0.5), 8, 8)
    createFloraCluster(cityCenter + Vector3.new(-lot.X*0.5, 0, -lot.Z*0.5), 8, 8)
    createFloraCluster(cityCenter + Vector3.new(lot.X*0.5, 0, -lot.Z*0.5), 8, 8)

    -- Flying vehicle path circulating around the grid perimeter at road height + 10
    local yFly = roadHeight + 10
    local halfX = (gridSizeX-1) * lot.X/2
    local halfZ = (gridSizeZ-1) * lot.Z/2
    local waypoints = {
        Vector3.new(-halfX, yFly, -halfZ) + cityCenter,
        Vector3.new( halfX, yFly, -halfZ) + cityCenter,
        Vector3.new( halfX, yFly,  halfZ) + cityCenter,
        Vector3.new(-halfX, yFly,  halfZ) + cityCenter,
    }
    -- Create a few skimmers with slight offsets
    for i = 1, 3 do
        local offset = Vector3.new(0, 0, (i-2) * 6)
        createFlyingVehicle(waypoints[1] + offset, waypoints)
    end

    print("Futuristic town biome created successfully!")
    return biomeModel
end

return BiomeGenerator