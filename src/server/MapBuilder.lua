-- MapBuilder (ModuleScript)
-- Era 1 ka bedroom code se banata hai: bed, desk, PC, camera, ring light, gear shelf.
-- Baad mein aap Studio mein khud ka sundar map bana sakte ho. Bas parts ke naam same rakhna:
--   CameraStation, PCStation, ShopShelf, SubCounter

local MapBuilder = {}

local WHITE = Color3.fromRGB(255, 255, 255)

local function part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	local parent
	for key, value in props do
		if key == "Parent" then
			parent = value
		else
			p[key] = value
		end
	end
	p.Parent = parent
	return p
end

local function sign(target, face, text, backgroundColor)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = target

	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = backgroundColor or Color3.fromRGB(20, 20, 30)
	label.BackgroundTransparency = backgroundColor and 0 or 1
	label.TextColor3 = WHITE
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = text
	label.Parent = gui

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0.08, 0)
	padding.PaddingBottom = UDim.new(0.08, 0)
	padding.PaddingLeft = UDim.new(0.05, 0)
	padding.PaddingRight = UDim.new(0.05, 0)
	padding.Parent = label
	return label
end

local function prompt(target, actionText, objectText)
	local p = Instance.new("ProximityPrompt")
	p.ActionText = actionText
	p.ObjectText = objectText
	p.HoldDuration = 0
	p.MaxActivationDistance = 10
	p.RequiresLineOfSight = false
	p.Parent = target
	return p
end

function MapBuilder.Build()
	-- Baseplate ke default spawn hatao, hum apna spawn bedroom mein banayenge
	for _, obj in workspace:GetDescendants() do
		if obj:IsA("SpawnLocation") then
			obj:Destroy()
		end
	end
	local existing = workspace:FindFirstChild("Bedroom")
	if existing then
		existing:Destroy()
	end

	local map = Instance.new("Model")
	map.Name = "Bedroom"
	map.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

	local wallColor = Color3.fromRGB(235, 225, 210)

	-- Floor + walls (room 32 x 32, deewar 12 studs oonchi)
	part({ Name = "Floor", Size = Vector3.new(32, 1, 32), Position = Vector3.new(0, 0.5, 0), Material = Enum.Material.WoodPlanks, Color = Color3.fromRGB(160, 110, 70), Parent = map })
	part({ Name = "WallNorth", Size = Vector3.new(34, 12, 1), Position = Vector3.new(0, 7, -16.5), Color = wallColor, Parent = map })
	part({ Name = "WallWest", Size = Vector3.new(1, 12, 32), Position = Vector3.new(-16.5, 7, 0), Color = wallColor, Parent = map })
	part({ Name = "WallEast", Size = Vector3.new(1, 12, 32), Position = Vector3.new(16.5, 7, 0), Color = wallColor, Parent = map })
	part({ Name = "WallSouthLeft", Size = Vector3.new(14, 12, 1), Position = Vector3.new(-10, 7, 16.5), Color = wallColor, Parent = map })
	part({ Name = "WallSouthRight", Size = Vector3.new(14, 12, 1), Position = Vector3.new(10, 7, 16.5), Color = wallColor, Parent = map })
	part({ Name = "DoorTop", Size = Vector3.new(6, 4, 1), Position = Vector3.new(0, 11, 16.5), Color = wallColor, Parent = map })

	-- Darwaza: Era 2 mein khulega (City)
	local door = part({ Name = "CityDoor", Size = Vector3.new(6, 8, 1), Position = Vector3.new(0, 5, 16.5), Color = Color3.fromRGB(255, 55, 85), Material = Enum.Material.Neon, Transparency = 0.35, Parent = map })
	sign(door, Enum.NormalId.Front, "🔒 THE CITY\nUnlocks in Era 2")

	-- Rug
	part({ Name = "Rug", Size = Vector3.new(12, 0.1, 10), Position = Vector3.new(0, 1.05, 2), Material = Enum.Material.Fabric, Color = Color3.fromRGB(90, 60, 160), Parent = map })

	-- Bed
	part({ Name = "BedFrame", Size = Vector3.new(7, 1.5, 11), Position = Vector3.new(-12, 1.75, -9.5), Material = Enum.Material.Wood, Color = Color3.fromRGB(110, 70, 40), Parent = map })
	part({ Name = "Mattress", Size = Vector3.new(6.6, 1, 10.6), Position = Vector3.new(-12, 3, -9.5), Material = Enum.Material.Fabric, Color = Color3.fromRGB(240, 240, 250), Parent = map })
	part({ Name = "Blanket", Size = Vector3.new(6.8, 0.3, 6.5), Position = Vector3.new(-12, 3.6, -7.5), Material = Enum.Material.Fabric, Color = Color3.fromRGB(40, 140, 255), Parent = map })
	part({ Name = "Pillow", Size = Vector3.new(5, 0.8, 2), Position = Vector3.new(-12, 3.9, -13.5), Material = Enum.Material.Fabric, Color = WHITE, Parent = map })

	-- Desk + PC
	local deskColor = Color3.fromRGB(70, 70, 80)
	part({ Name = "DeskTop", Size = Vector3.new(10, 0.6, 4), Position = Vector3.new(9, 4.3, -13.5), Color = deskColor, Parent = map })
	for _, offset in { Vector3.new(-4.5, 0, -1.5), Vector3.new(4.5, 0, -1.5), Vector3.new(-4.5, 0, 1.5), Vector3.new(4.5, 0, 1.5) } do
		part({ Name = "DeskLeg", Size = Vector3.new(0.5, 3.5, 0.5), Position = Vector3.new(9, 2.25, -13.5) + offset, Color = deskColor, Parent = map })
	end
	part({ Name = "MonitorStand", Size = Vector3.new(0.6, 1.2, 0.6), Position = Vector3.new(9, 5.2, -14.8), Color = Color3.fromRGB(30, 30, 30), Parent = map })
	local pc = part({ Name = "PCStation", Size = Vector3.new(5, 3, 0.3), Position = Vector3.new(9, 6.4, -14.8), Color = Color3.fromRGB(15, 15, 15), Parent = map })
	sign(pc, Enum.NormalId.Back, "✂️ EDIT & UPLOAD", Color3.fromRGB(30, 90, 200))
	part({ Name = "Keyboard", Size = Vector3.new(3, 0.2, 1), Position = Vector3.new(9, 4.7, -13), Color = Color3.fromRGB(30, 30, 30), Parent = map })
	part({ Name = "ChairSeat", Size = Vector3.new(3, 0.5, 3), Position = Vector3.new(9, 2.75, -10), Color = Color3.fromRGB(200, 40, 60), Parent = map })
	part({ Name = "ChairBack", Size = Vector3.new(3, 3, 0.5), Position = Vector3.new(9, 4.75, -8.75), Color = Color3.fromRGB(200, 40, 60), Parent = map })

	-- Camera tripod + ring light
	part({ Name = "TripodBase", Size = Vector3.new(2, 0.3, 2), Position = Vector3.new(0, 1.15, -4), Color = Color3.fromRGB(30, 30, 30), Parent = map })
	part({ Name = "TripodPole", Size = Vector3.new(0.3, 4.5, 0.3), Position = Vector3.new(0, 3.55, -4), Color = Color3.fromRGB(30, 30, 30), Parent = map })
	local camera = part({ Name = "CameraStation", Size = Vector3.new(0.8, 1.4, 0.2), Position = Vector3.new(0, 6.4, -4), Color = Color3.fromRGB(10, 10, 10), Parent = map })
	local ring = part({
		Name = "RingLight",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.2, 3, 3),
		CFrame = CFrame.new(0, 6.4, -4.3) * CFrame.Angles(0, math.rad(90), 0),
		Material = Enum.Material.Neon,
		Color = WHITE,
		Parent = map,
	})
	local ringGlow = Instance.new("PointLight")
	ringGlow.Brightness = 1
	ringGlow.Range = 12
	ringGlow.Parent = ring

	-- Gear shelf
	local shelf = part({ Name = "ShopShelf", Size = Vector3.new(2, 8, 8), Position = Vector3.new(15, 5, 4), Material = Enum.Material.Wood, Color = Color3.fromRGB(120, 80, 50), Parent = map })
	sign(shelf, Enum.NormalId.Left, "🛒\nGEAR SHOP", Color3.fromRGB(120, 80, 50))

	-- Subscriber counter (har player ko apne subs dikhte hain, client update karta hai)
	local counter = part({ Name = "SubCounter", Size = Vector3.new(12, 3.5, 0.2), Position = Vector3.new(-6, 9.5, -15.9), Color = Color3.fromRGB(20, 20, 30), Parent = map })
	sign(counter, Enum.NormalId.Back, "👥 0 SUBSCRIBERS", Color3.fromRGB(255, 55, 85))

	-- Room light
	local lamp = part({ Name = "Lamp", Size = Vector3.new(1, 1, 1), Position = Vector3.new(0, 11, 0), Transparency = 1, CanCollide = false, Parent = map })
	local light = Instance.new("PointLight")
	light.Brightness = 1.5
	light.Range = 30
	light.Parent = lamp

	-- Spawn
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "BedroomSpawn"
	spawn.Size = Vector3.new(4, 1, 4)
	spawn.Position = Vector3.new(0, 0.5, 8)
	spawn.Anchored = true
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Parent = map

	map.Parent = workspace

	return {
		Camera = prompt(camera, "Record Video", "📷 Camera"),
		PC = prompt(pc, "Edit & Upload", "💻 PC"),
		Shop = prompt(shelf, "Open Shop", "🛒 Gear Shop"),
	}
end

return MapBuilder
