-- MapBuilder (ModuleScript)
-- Player ka ghar code se banata hai: Bedroom + Kitchen + Washroom.
-- Baad mein aap Studio mein khud ka map bana sakte ho. Bas ye naam same rakhna:
--   Model "Bedroom" ke andar: CameraDesk, PCStation, SubCounter
-- Desk wala camera, tripod aur ring light client (GameUI) har player ke liye alag banata hai,
-- kyunki har player ka gear alag hai.
--
-- Layout (upar se dekho):
--   Bedroom: x -16..16, z -16..16 (beech mein)
--   Kitchen: x 16..40, z -16..4 (bedroom ke right/upar)
--   Washroom: x 16..34, z 4..16 (bedroom ke right/neeche)

local MapBuilder = {}

local WHITE = Color3.fromRGB(255, 255, 255)
local FLOOR_TOP = 1
local WALL_HEIGHT = 12
local DOOR_HEIGHT = 8

local map -- current Model

local function part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	if props.Shape then
		p.Shape = props.Shape -- Size se pehle Shape set karna zaroori hai
	end
	for key, value in props do
		if key ~= "Parent" and key ~= "Shape" then
			p[key] = value
		end
	end
	p.Parent = props.Parent or map
	return p
end

-- Gol cheezein jo leti hui hon (jaise burner): cylinder ko khada karo
local function flatCylinder(name, position, diameter, height, color, material)
	return part({
		Name = name,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(height, diameter, diameter),
		CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Material = material or Enum.Material.SmoothPlastic,
	})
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

local function light(position, range, color)
	local holder = part({ Name = "Light", Size = Vector3.new(1, 1, 1), Position = position, Transparency = 1, CanCollide = false })
	local l = Instance.new("PointLight")
	l.Range = range
	l.Brightness = 1.4
	l.Color = color or WHITE
	l.Parent = holder
end

-- Deewar banao, darwazon (gaps) ke saath
-- axis "X": deewar X direction mein chalti hai (fixed = z), "Z": Z direction mein (fixed = x)
local function wall(name, axis, fixed, from, to, gaps, color)
	local function segment(a1, a2, bottom, height)
		local length = a2 - a1
		if length <= 0.01 then
			return
		end
		local mid = (a1 + a2) / 2
		local y = bottom + height / 2
		if axis == "X" then
			part({ Name = name, Size = Vector3.new(length, height, 1), Position = Vector3.new(mid, y, fixed), Color = color })
		else
			part({ Name = name, Size = Vector3.new(1, height, length), Position = Vector3.new(fixed, y, mid), Color = color })
		end
	end
	local cursor = from
	for _, gap in gaps or {} do
		segment(cursor, gap[1], FLOOR_TOP, WALL_HEIGHT)
		segment(gap[1], gap[2], FLOOR_TOP + DOOR_HEIGHT, WALL_HEIGHT - DOOR_HEIGHT)
		cursor = gap[2]
	end
	segment(cursor, to, FLOOR_TOP, WALL_HEIGHT)
end

local function table4Legs(center, width, depth, height, color)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			part({
				Name = "Leg",
				Size = Vector3.new(0.4, height, 0.4),
				Position = Vector3.new(center.X + sx * (width / 2 - 0.4), FLOOR_TOP + height / 2, center.Z + sz * (depth / 2 - 0.4)),
				Color = color,
			})
		end
	end
end

---------------------------------------------------------------------
-- Rooms
---------------------------------------------------------------------

local function buildWalls()
	local bedroomWall = Color3.fromRGB(235, 225, 210)
	local kitchenWall = Color3.fromRGB(250, 240, 200)
	local washroomWall = Color3.fromRGB(205, 235, 245)

	-- Floors
	part({ Name = "BedroomFloor", Size = Vector3.new(32, 1, 32), Position = Vector3.new(0, 0.5, 0), Material = Enum.Material.WoodPlanks, Color = Color3.fromRGB(160, 110, 70) })
	part({ Name = "KitchenFloor", Size = Vector3.new(25, 1, 20), Position = Vector3.new(28.5, 0.5, -6), Material = Enum.Material.Marble, Color = Color3.fromRGB(235, 235, 230) })
	part({ Name = "WashroomFloor", Size = Vector3.new(19, 1, 11), Position = Vector3.new(25.5, 0.5, 10.5), Material = Enum.Material.Marble, Color = Color3.fromRGB(200, 225, 240) })

	-- Bedroom
	wall("BedroomNorth", "X", -16.5, -17, 17, nil, bedroomWall)
	wall("BedroomWest", "Z", -16.5, -16, 16, nil, bedroomWall)
	wall("BedroomSouth", "X", 16.5, -17, 17, { { -3, 3 } }, bedroomWall)
	wall("BedroomEast", "Z", 16.5, -16, 16, { { -9, -3 }, { 8, 13 } }, bedroomWall)

	-- Kitchen
	wall("KitchenNorth", "X", -16.5, 17, 41, nil, kitchenWall)
	wall("KitchenEast", "Z", 40.5, -16, 4, nil, kitchenWall)
	wall("KitchenSouth", "X", 4.5, 17, 41, nil, kitchenWall)

	-- Washroom
	wall("WashroomEast", "Z", 34.5, 5, 16, nil, washroomWall)
	wall("WashroomSouth", "X", 16.5, 17, 35, nil, washroomWall)

	-- Darwazon ke upar naam (bedroom ki taraf)
	local kitchenSign = part({ Name = "KitchenSign", Size = Vector3.new(0.2, 1.6, 5), Position = Vector3.new(15.9, 10.6, -6), Color = Color3.fromRGB(255, 170, 40) })
	sign(kitchenSign, Enum.NormalId.Left, "🍳 KITCHEN", Color3.fromRGB(255, 170, 40))
	local washroomSign = part({ Name = "WashroomSign", Size = Vector3.new(0.2, 1.6, 5), Position = Vector3.new(15.9, 10.6, 10.5), Color = Color3.fromRGB(60, 160, 230) })
	sign(washroomSign, Enum.NormalId.Left, "🚿 WASHROOM", Color3.fromRGB(60, 160, 230))

	-- City ka darwaza: Era 2 mein khulega
	local door = part({ Name = "CityDoor", Size = Vector3.new(6, 8, 1), Position = Vector3.new(0, 5, 16.5), Color = Color3.fromRGB(255, 55, 85), Material = Enum.Material.Neon, Transparency = 0.35 })
	sign(door, Enum.NormalId.Front, "🔒 THE CITY\nUnlocks in Era 2")
end

local function buildBedroom()
	-- Rug
	part({ Name = "Rug", Size = Vector3.new(12, 0.1, 10), Position = Vector3.new(0, 1.05, 2), Material = Enum.Material.Fabric, Color = Color3.fromRGB(90, 60, 160) })

	-- Bed + nightstand
	part({ Name = "BedFrame", Size = Vector3.new(7, 1.5, 11), Position = Vector3.new(-12, 1.75, -9.5), Material = Enum.Material.Wood, Color = Color3.fromRGB(110, 70, 40) })
	part({ Name = "Mattress", Size = Vector3.new(6.6, 1, 10.6), Position = Vector3.new(-12, 3, -9.5), Material = Enum.Material.Fabric, Color = Color3.fromRGB(240, 240, 250) })
	part({ Name = "Blanket", Size = Vector3.new(6.8, 0.3, 6.5), Position = Vector3.new(-12, 3.6, -7.5), Material = Enum.Material.Fabric, Color = Color3.fromRGB(40, 140, 255) })
	part({ Name = "Pillow", Size = Vector3.new(5, 0.8, 2), Position = Vector3.new(-12, 3.9, -13.5), Material = Enum.Material.Fabric, Color = WHITE })
	part({ Name = "Nightstand", Size = Vector3.new(2, 2.5, 2), Position = Vector3.new(-7.2, 2.25, -14.5), Material = Enum.Material.Wood, Color = Color3.fromRGB(110, 70, 40) })
	part({ Name = "LampBase", Size = Vector3.new(0.3, 1.2, 0.3), Position = Vector3.new(-7.2, 4.1, -14.5), Color = Color3.fromRGB(40, 40, 40) })
	local shade = part({ Name = "LampShade", Size = Vector3.new(1.2, 0.9, 1.2), Position = Vector3.new(-7.2, 5, -14.5), Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 220, 150) })
	local lampLight = Instance.new("PointLight")
	lampLight.Range = 10
	lampLight.Color = Color3.fromRGB(255, 220, 150)
	lampLight.Parent = shade

	-- PC desk
	local deskColor = Color3.fromRGB(70, 70, 80)
	part({ Name = "DeskTop", Size = Vector3.new(10, 0.6, 4), Position = Vector3.new(9, 4.3, -13.5), Color = deskColor })
	table4Legs(Vector3.new(9, 0, -13.5), 10, 4, 3, deskColor)
	part({ Name = "MonitorStand", Size = Vector3.new(0.6, 1.2, 0.6), Position = Vector3.new(9, 5.2, -14.8), Color = Color3.fromRGB(30, 30, 30) })
	local pc = part({ Name = "PCStation", Size = Vector3.new(5, 3, 0.3), Position = Vector3.new(9, 6.4, -14.8), Color = Color3.fromRGB(15, 15, 15) })
	sign(pc, Enum.NormalId.Back, "💻", Color3.fromRGB(20, 30, 60))
	part({ Name = "Keyboard", Size = Vector3.new(3, 0.2, 1), Position = Vector3.new(9, 4.7, -13), Color = Color3.fromRGB(30, 30, 30) })
	part({ Name = "Mouse", Size = Vector3.new(0.5, 0.2, 0.7), Position = Vector3.new(11.3, 4.7, -13), Color = Color3.fromRGB(30, 30, 30) })
	part({ Name = "GamingChairSeat", Size = Vector3.new(3, 0.5, 3), Position = Vector3.new(9, 2.75, -10), Color = Color3.fromRGB(200, 40, 60) })
	part({ Name = "GamingChairBack", Size = Vector3.new(3, 3, 0.5), Position = Vector3.new(9, 4.75, -8.75), Color = Color3.fromRGB(200, 40, 60) })
	-- PC tower (desk ke bagal mein, zameen pe)
	part({ Name = "PCTower", Size = Vector3.new(1.6, 3.4, 3.2), Position = Vector3.new(15, 2.7, -13.5), Color = Color3.fromRGB(40, 40, 45) })
	part({ Name = "PCGlow", Size = Vector3.new(1.62, 0.25, 2.6), Position = Vector3.new(15, 3.6, -13.5), Material = Enum.Material.Neon, Color = Color3.fromRGB(80, 200, 255) })

	-- Camera desk (side mein, west wall ke paas). Camera client banata hai.
	local camDeskColor = Color3.fromRGB(150, 105, 65)
	local camDesk = part({ Name = "CameraDesk", Size = Vector3.new(3, 0.4, 6), Position = Vector3.new(-14.3, 4, 8), Material = Enum.Material.Wood, Color = camDeskColor })
	table4Legs(Vector3.new(-14.3, 0, 8), 3, 6, 2.8, camDeskColor)

	-- Subscriber counter (har player ko apne subs dikhte hain, client update karta hai)
	local counter = part({ Name = "SubCounter", Size = Vector3.new(12, 3.5, 0.2), Position = Vector3.new(-4, 9.5, -15.9), Color = Color3.fromRGB(20, 20, 30) })
	sign(counter, Enum.NormalId.Back, "👥 0 SUBSCRIBERS", Color3.fromRGB(255, 55, 85))

	light(Vector3.new(0, 11, 0), 30)
	return camDesk, pc
end

local function buildKitchen()
	local cabinet = Color3.fromRGB(240, 240, 235)
	local metal = Color3.fromRGB(190, 190, 200)

	-- Counter + cabinets (north wall)
	part({ Name = "BaseCabinets", Size = Vector3.new(18, 4, 3), Position = Vector3.new(29, 3, -14.5), Color = cabinet })
	part({ Name = "Countertop", Size = Vector3.new(18.4, 0.4, 3.4), Position = Vector3.new(29, 5.2, -14.5), Material = Enum.Material.Granite, Color = Color3.fromRGB(60, 60, 65) })
	part({ Name = "UpperCabinets", Size = Vector3.new(18, 3, 1.6), Position = Vector3.new(29, 10, -15.2), Color = cabinet })
	for i = 0, 5 do
		part({ Name = "CabinetHandle", Size = Vector3.new(0.15, 0.8, 0.15), Position = Vector3.new(21.5 + i * 3, 3.6, -12.95), Material = Enum.Material.Metal, Color = metal })
	end

	-- Sink
	part({ Name = "Sink", Size = Vector3.new(3, 0.2, 2), Position = Vector3.new(23, 5.45, -14.3), Material = Enum.Material.Metal, Color = metal })
	part({ Name = "Faucet", Size = Vector3.new(0.3, 1.4, 0.3), Position = Vector3.new(23, 6.1, -15.6), Material = Enum.Material.Metal, Color = metal })
	part({ Name = "FaucetSpout", Size = Vector3.new(0.3, 0.3, 1), Position = Vector3.new(23, 6.7, -15.1), Material = Enum.Material.Metal, Color = metal })

	-- Stove + oven
	part({ Name = "Stove", Size = Vector3.new(4, 0.2, 3), Position = Vector3.new(32, 5.5, -14.5), Color = Color3.fromRGB(20, 20, 20) })
	for _, x in { 31, 33 } do
		for _, z in { -15.2, -13.8 } do
			flatCylinder("Burner", Vector3.new(x, 5.65, z), 1.1, 0.1, Color3.fromRGB(70, 70, 70))
		end
	end
	part({ Name = "OvenDoor", Size = Vector3.new(3.6, 2.6, 0.2), Position = Vector3.new(32, 3, -12.9), Material = Enum.Material.Glass, Color = Color3.fromRGB(30, 30, 30) })
	part({ Name = "OvenHandle", Size = Vector3.new(3, 0.2, 0.2), Position = Vector3.new(32, 4.5, -12.7), Material = Enum.Material.Metal, Color = metal })

	-- Microwave, toaster, kettle
	part({ Name = "Microwave", Size = Vector3.new(2.6, 1.5, 1.8), Position = Vector3.new(36.5, 6.15, -14.6), Color = Color3.fromRGB(40, 40, 45) })
	part({ Name = "MicrowaveDoor", Size = Vector3.new(1.6, 1.1, 0.1), Position = Vector3.new(36.2, 6.15, -13.65), Material = Enum.Material.Glass, Color = Color3.fromRGB(15, 15, 15) })
	part({ Name = "Toaster", Size = Vector3.new(1.4, 1, 0.9), Position = Vector3.new(27, 5.9, -14.8), Material = Enum.Material.Metal, Color = metal })
	part({ Name = "Kettle", Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), Position = Vector3.new(25.3, 5.9, -14.8), Color = Color3.fromRGB(220, 50, 50) })

	-- Fridge (east wall)
	part({ Name = "Fridge", Size = Vector3.new(4, 9, 3.6), Position = Vector3.new(38, 5.5, -9.5), Material = Enum.Material.Metal, Color = Color3.fromRGB(230, 230, 235) })
	part({ Name = "FridgeLine", Size = Vector3.new(0.05, 0.1, 3.6), Position = Vector3.new(35.98, 7.2, -9.5), Color = Color3.fromRGB(120, 120, 130) })
	part({ Name = "FridgeHandleTop", Size = Vector3.new(0.2, 1.5, 0.2), Position = Vector3.new(35.85, 8.3, -8.2), Material = Enum.Material.Metal, Color = metal })
	part({ Name = "FridgeHandleBottom", Size = Vector3.new(0.2, 2.5, 0.2), Position = Vector3.new(35.85, 5.5, -8.2), Material = Enum.Material.Metal, Color = metal })

	-- Dining table + 4 chairs
	local wood = Color3.fromRGB(140, 95, 55)
	part({ Name = "DiningTable", Size = Vector3.new(6, 0.4, 4), Position = Vector3.new(26, 4, -4), Material = Enum.Material.Wood, Color = wood })
	table4Legs(Vector3.new(26, 0, -4), 6, 4, 2.8, wood)
	local chairs = {
		{ Vector3.new(26, 0, -7), Vector3.new(0, 0, -1) },
		{ Vector3.new(26, 0, -1), Vector3.new(0, 0, 1) },
		{ Vector3.new(22, 0, -4), Vector3.new(-1, 0, 0) },
		{ Vector3.new(30, 0, -4), Vector3.new(1, 0, 0) },
	}
	for _, chair in chairs do
		local pos, back = chair[1], chair[2]
		part({ Name = "ChairSeat", Size = Vector3.new(2, 0.4, 2), Position = Vector3.new(pos.X, 2.8, pos.Z), Material = Enum.Material.Wood, Color = wood })
		local backSize = back.X ~= 0 and Vector3.new(0.3, 2.2, 2) or Vector3.new(2, 2.2, 0.3)
		part({ Name = "ChairBack", Size = backSize, Position = Vector3.new(pos.X + back.X * 0.85, 4.1, pos.Z + back.Z * 0.85), Material = Enum.Material.Wood, Color = wood })
	end

	-- Fruit bowl
	flatCylinder("FruitBowl", Vector3.new(26, 4.4, -4), 1.6, 0.4, Color3.fromRGB(240, 240, 240))
	part({ Name = "Apple", Shape = Enum.PartType.Ball, Size = Vector3.new(0.5, 0.5, 0.5), Position = Vector3.new(25.8, 4.75, -4.1), Color = Color3.fromRGB(220, 30, 30) })
	part({ Name = "Orange", Shape = Enum.PartType.Ball, Size = Vector3.new(0.5, 0.5, 0.5), Position = Vector3.new(26.3, 4.75, -3.8), Color = Color3.fromRGB(255, 150, 20) })

	-- Dustbin
	flatCylinder("Dustbin", Vector3.new(19, 2.1, -12), 1.6, 2.2, Color3.fromRGB(70, 70, 75))

	light(Vector3.new(29, 11, -6), 26, Color3.fromRGB(255, 245, 225))
end

local function buildWashroom()
	local porcelain = Color3.fromRGB(250, 250, 252)
	local metal = Color3.fromRGB(190, 190, 200)

	-- Sink + mirror (divider wall pe)
	part({ Name = "Vanity", Size = Vector3.new(3, 3.5, 2), Position = Vector3.new(21, 2.75, 6.1), Material = Enum.Material.Wood, Color = Color3.fromRGB(230, 225, 215) })
	part({ Name = "VanityTop", Size = Vector3.new(3.2, 0.3, 2.2), Position = Vector3.new(21, 4.65, 6.1), Material = Enum.Material.Marble, Color = porcelain })
	part({ Name = "Basin", Size = Vector3.new(1.8, 0.2, 1.2), Position = Vector3.new(21, 4.85, 6.3), Color = Color3.fromRGB(215, 215, 220) })
	part({ Name = "Tap", Size = Vector3.new(0.25, 0.8, 0.25), Position = Vector3.new(21, 5.2, 5.4), Material = Enum.Material.Metal, Color = metal })
	part({ Name = "Mirror", Size = Vector3.new(3, 3, 0.15), Position = Vector3.new(21, 8, 5.1), Material = Enum.Material.Glass, Reflectance = 0.5, Color = Color3.fromRGB(200, 230, 255) })

	-- Toilet (east wall ki taraf)
	part({ Name = "ToiletBowl", Size = Vector3.new(2.2, 1.6, 2.6), Position = Vector3.new(32.6, 1.8, 8), Color = porcelain })
	part({ Name = "ToiletSeat", Size = Vector3.new(2.3, 0.2, 2.6), Position = Vector3.new(32.6, 2.7, 8), Color = porcelain })
	part({ Name = "ToiletTank", Size = Vector3.new(1, 2.6, 2.4), Position = Vector3.new(33.7, 3.3, 8), Color = porcelain })
	part({ Name = "ToiletPaper", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.7, 0.7, 0.7), Position = Vector3.new(33.8, 3.2, 10.2), Color = WHITE })

	-- Bathtub + shower
	part({ Name = "Bathtub", Size = Vector3.new(8, 2.5, 4), Position = Vector3.new(30, 2.25, 14), Color = porcelain })
	part({ Name = "Water", Size = Vector3.new(7.2, 0.2, 3.2), Position = Vector3.new(30, 3.45, 14), Material = Enum.Material.Glass, Transparency = 0.3, Color = Color3.fromRGB(90, 170, 255) })
	part({ Name = "ShowerPipe", Size = Vector3.new(0.2, 6, 0.2), Position = Vector3.new(33.8, 7, 14), Material = Enum.Material.Metal, Color = metal })
	part({ Name = "ShowerHead", Size = Vector3.new(0.8, 0.3, 0.8), Position = Vector3.new(33.4, 10, 14), Material = Enum.Material.Metal, Color = metal })
	part({ Name = "CurtainRod", Size = Vector3.new(8, 0.15, 0.15), Position = Vector3.new(30, 10.8, 11.9), Material = Enum.Material.Metal, Color = metal })
	part({ Name = "Curtain", Size = Vector3.new(4, 6, 0.1), Position = Vector3.new(27.9, 7.7, 11.9), Material = Enum.Material.Fabric, Color = Color3.fromRGB(190, 160, 255), CanCollide = false })

	-- Towel + bath mat
	part({ Name = "TowelRack", Size = Vector3.new(2.6, 0.15, 0.3), Position = Vector3.new(22, 7.5, 15.85), Material = Enum.Material.Metal, Color = metal })
	part({ Name = "Towel", Size = Vector3.new(2, 3, 0.2), Position = Vector3.new(22, 6, 15.85), Material = Enum.Material.Fabric, Color = Color3.fromRGB(255, 120, 120) })
	part({ Name = "BathMat", Size = Vector3.new(3, 0.05, 2), Position = Vector3.new(26, 1.03, 10), Material = Enum.Material.Fabric, Color = Color3.fromRGB(120, 200, 160) })

	light(Vector3.new(26, 11, 10.5), 18, Color3.fromRGB(230, 245, 255))
end

---------------------------------------------------------------------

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

	-- Model ka naam "Bedroom" hi rakha hai taaki baaki code ise dhoondh sake
	map = Instance.new("Model")
	map.Name = "Bedroom"
	map.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

	buildWalls()
	local camDesk, pc = buildBedroom()
	buildKitchen()
	buildWashroom()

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
		CameraDesk = prompt(camDesk, "Pick Up Camera", "📷 Camera"),
		PC = prompt(pc, "Turn On PC", "💻 Computer"),
	}
end

return MapBuilder
