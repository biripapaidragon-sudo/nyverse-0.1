-- NYVERSE: NYTHERA WORLD GENERATOR V3
-- Execute in Roblox Studio > View > Command Bar, in EDIT mode.
-- BACK UP your place first. This generator replaces only known Nyverse generated folders
-- and Terrain inside the 4096x4096 reserved region centered at (0,0).
-- It does NOT delete UI, character creator, scripts, remotes, or player data.

local Workspace = game:GetService("Workspace")
local Terrain = Workspace.Terrain
local Lighting = game:GetService("Lighting")

local ROOT_NAME = "NYVERSE_NYTHERA_V3"
local HALF = 2048
local STEP = 64
local SEED = 731942
local rng = Random.new(SEED)

-- Remove only known generated world roots. Other Workspace objects are preserved.
for _, name in ipairs({
	"NYVERSE_NYTHERA_V3",
	"NYVERSE_MedievalRegion",
	"NYVERSE_MedievalRegion_V2",
	"NYVERSE_MedievalRegion_V1",
	"NYTHERA_GENERATED",
	"Nythera_Map_Generated"
}) do
	local old = Workspace:FindFirstChild(name)
	if old then old:Destroy() end
end

-- Replace terrain only in this generator's reserved 4096 x 4096 world footprint.
-- Roblox limits the size of a single Terrain operation. Clear the reserved
-- footprint in safe 256-stud chunks instead of one oversized FillBlock.
for x = -HALF, HALF-256, 256 do
	for z = -HALF, HALF-256, 256 do
		for y = -128, 384, 256 do
			Terrain:FillBlock(
				CFrame.new(x+128, y+128, z+128),
				Vector3.new(256, 256, 256),
				Enum.Material.Air
			)
		end
	end
end

local root = Instance.new("Folder")
root.Name = ROOT_NAME
root.Parent = Workspace

local folders = {}
for _, name in ipairs({"TerrainDetails","Roads","Buildings","Vegetation","Landmarks","Props"}) do
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = root
	folders[name] = f
end

local function heightAt(x,z)
	local broad = math.noise(x/720, z/720, 0.13) * 92
	local hills = math.noise(x/260, z/260, 4.7) * 28
	local ridge = math.noise(x/1050, z/380, 8.2) * 20
	local valley = math.abs(z - (math.sin(x/520)*270 + math.sin(x/190)*55))
	local riverCut = math.max(0, 1 - valley/190) * 58
	local castleRise = math.max(0, 1 - math.sqrt((x+620)^2+(z+480)^2)/620) * 34
	local villageFlat = math.max(0, 1 - math.sqrt((x-500)^2+(z-260)^2)/430) * 18
	return math.max(10, 78 + broad + hills + ridge - riverCut + castleRise + villageFlat)
end

-- Build continuous terrain in broad, overlapping columns to avoid checkerboard gaps.
for x=-HALF, HALF-STEP, STEP do
	for z=-HALF, HALF-STEP, STEP do
		local cx, cz = x+STEP/2, z+STEP/2
		local h = heightAt(cx,cz)
		Terrain:FillBlock(CFrame.new(cx, h/2-12, cz), Vector3.new(STEP+2, h+24, STEP+2), Enum.Material.Grass)
		if h > 112 then
			Terrain:FillBlock(CFrame.new(cx, h+5, cz), Vector3.new(STEP+2, 12, STEP+2), Enum.Material.Ground)
		end
	end
end

-- River: carve a continuous channel first, then fill it with water.
local function riverZ(x)
	return math.sin(x/520)*270 + math.sin(x/190)*55
end
for x=-HALF, HALF, 18 do
	local z=riverZ(x)
	local bed=heightAt(x,z)-27
	Terrain:FillBall(Vector3.new(x,bed,z), 46, Enum.Material.Air)
	Terrain:FillBall(Vector3.new(x,bed+12,z), 34, Enum.Material.Water)
end

local function part(parent,name,size,cf,material,color,shape)
	local p=Instance.new("Part")
	p.Name=name
	p.Anchored=true
	p.Size=size
	p.CFrame=cf
	p.Material=material
	p.Color=color
	p.TopSurface=Enum.SurfaceType.Smooth
	p.BottomSurface=Enum.SurfaceType.Smooth
	if shape then p.Shape=shape end
	p.Parent=parent
	return p
end

local function block(parent,name,pos,size,color,material,rot)
	return part(parent,name,size,CFrame.new(pos)*CFrame.Angles(0,rot or 0,0),material or Enum.Material.Wood,color)
end

local stone=Color3.fromRGB(157,151,132)
local paleStone=Color3.fromRGB(190,181,155)
local roof=Color3.fromRGB(91,57,48)
local darkWood=Color3.fromRGB(83,57,39)
local timber=Color3.fromRGB(112,77,49)
local plaster=Color3.fromRGB(224,207,169)
local blue=Color3.fromRGB(57,112,124)
local gold=Color3.fromRGB(207,166,75)

local function groundY(x,z) return heightAt(x,z) end

-- Short road tiles sample the ground continuously, preventing long bridges through hills.
local function roadBetween(a,b,width)
	local delta=b-a
	local length=delta.Magnitude
	local count=math.ceil(length/9)
	for i=1,count do
		local t=(i-.5)/count
		local pos=a:Lerp(b,t)
		local y=groundY(pos.X,pos.Z)+2.2
		local dir=delta.Unit
		local cf=CFrame.lookAt(Vector3.new(pos.X,y,pos.Z),Vector3.new(pos.X,y,pos.Z)+Vector3.new(dir.X,0,dir.Z))
		part(folders.Roads,"Road paving",Vector3.new(width,2.2,length/count+1),cf,Enum.Material.Ground,Color3.fromRGB(126,96,66))
	end
end

local function road(points,width)
	for i=1,#points-1 do roadBetween(points[i],points[i+1],width) end
end

-- Main destinations.
local spawnPos=Vector3.new(0,groundY(0,0)+5,0)
local village=Vector3.new(520,groundY(520,250),250)
local castle=Vector3.new(-650,groundY(-650,-500),-500)
local harbor=Vector3.new(1180,groundY(1180,700),700)
road({Vector3.new(0,0,0),Vector3.new(220,0,80),Vector3.new(380,0,190),Vector3.new(520,0,250)},22)
road({Vector3.new(0,0,0),Vector3.new(-230,0,-180),Vector3.new(-430,0,-350),Vector3.new(-650,0,-500)},24)
road({Vector3.new(520,0,250),Vector3.new(760,0,390),Vector3.new(960,0,560),Vector3.new(1180,0,700)},18)

-- Stone bridge across the river.
local bx, bz = 0, riverZ(0)
local bridgeY=groundY(bx,bz)+8
for i=-5,5 do
	local z=bz+i*13
	block(folders.Landmarks,"Bridge deck",Vector3.new(bx,bridgeY,z),Vector3.new(30,5,14),paleStone,Enum.Material.Cobblestone)
end
for _,side in ipairs({-1,1}) do
	for i=-5,5 do
		local z=bz+i*13
		block(folders.Landmarks,"Bridge parapet",Vector3.new(bx+side*15,bridgeY+5,z),Vector3.new(3,7,14),stone,Enum.Material.Cobblestone)
	end
end
for _,x in ipairs({-18,18}) do
	for _,z in ipairs({bz-70,bz+70}) do
		part(folders.Landmarks,"Bridge pier",Vector3.new(10,30,10),CFrame.new(x,bridgeY-16,z),Enum.Material.Cobblestone,stone,Enum.PartType.Cylinder)
	end
end

-- Houses use two properly sloped WedgeParts for a pitched roof.
local function makeHouse(name,x,z,yaw,scale)
	local model=Instance.new("Model"); model.Name=name; model.Parent=folders.Buildings
	local y=groundY(x,z)
	local w,d,h=34*scale,28*scale,22*scale
	local base=Vector3.new(x,y+h/2,z)
	block(model,"Stone foundation",base,Vector3.new(w+4,5,d+4),stone,Enum.Material.Cobblestone,yaw)
	block(model,"Plaster walls",Vector3.new(x,y+5+h/2,z),Vector3.new(w,h,d),plaster,Enum.Material.Wood,yaw)
	-- Timber framing
	for _,sx in ipairs({-1,1}) do
		block(model,"Corner timber",Vector3.new(x+sx*(w/2-2)*math.cos(yaw),y+h/2,z-sx*(w/2-2)*math.sin(yaw)),Vector3.new(3,h,3),timber,Enum.Material.Wood,yaw)
	end
	local door=block(model,"Front door",Vector3.new(x,y+8,z-d/2-1),Vector3.new(7,15,2),darkWood,Enum.Material.Wood,yaw)
	door.CanCollide=true
	for _,sx in ipairs({-1,1}) do
		local win=block(model,"Window",Vector3.new(x+sx*9,y+13,z-d/2-1),Vector3.new(6,7,2),blue,Enum.Material.Glass,yaw)
		win.Transparency=.12
		block(model,"Window frame",Vector3.new(x+sx*9,y+13,z-d/2-2),Vector3.new(7,1,2),darkWood,Enum.Material.Wood,yaw)
	end
	local ridgeY=y+h+13*scale
	local ridge=Vector3.new(x,ridgeY,z)
	local halfW=w/2+3
	local roofLen=d+8
	local left=Instance.new("WedgePart")
	left.Name="Pitched roof left"; left.Anchored=true; left.Size=Vector3.new(halfW,15*scale,roofLen)
	left.Material=Enum.Material.Slate; left.Color=roof
	left.CFrame=CFrame.new(x-halfW/2,ridgeY-5*scale,z)*CFrame.Angles(0,yaw,0)
	left.Parent=model
	local right=Instance.new("WedgePart")
	right.Name="Pitched roof right"; right.Anchored=true; right.Size=Vector3.new(halfW,15*scale,roofLen)
	right.Material=Enum.Material.Slate; right.Color=roof
	right.CFrame=CFrame.new(x+halfW/2,ridgeY-5*scale,z)*CFrame.Angles(0,yaw+math.pi,0)
	right.Parent=model
	block(model,"Chimney",Vector3.new(x+w*.28,y+h+23*scale,z),Vector3.new(6,20,6),stone,Enum.Material.Brick,yaw)
	return model
end

-- Village square, inn, market and homes.
local squareY=groundY(village.X,village.Z)+2
part(folders.Landmarks,"Briarwatch square",Vector3.new(110,3,100),CFrame.new(village.X,squareY,village.Z),Enum.Material.Cobblestone,Color3.fromRGB(145,137,118))
for i=1,9 do
	local angle=(i-1)*math.pi*2/9
	local x=village.X+math.cos(angle)*115
	local z=village.Z+math.sin(angle)*100
	makeHouse("Briarwatch cottage "..i,x,z,angle, rng:NextNumber(.82,1.08))
end
makeHouse("The Stag and Lantern Inn",village.X+55,village.Z-100,0,1.35)
part(folders.Landmarks,"Village well",Vector3.new(18,8,18),CFrame.new(village.X,squareY+5,village.Z),Enum.Material.Cobblestone,stone,Enum.PartType.Cylinder)
for i=1,2 do
	local x=village.X-42+i*84
	block(folders.Props,"Market stall counter",Vector3.new(x,squareY+8,village.Z+48),Vector3.new(30,3,18),timber,Enum.Material.Wood)
	block(folders.Props,"Market canopy",Vector3.new(x,squareY+19,village.Z+48),Vector3.new(34,3,22),i==1 and Color3.fromRGB(154,71,57) or blue,Enum.Material.Fabric)
end

-- Highcourt Castle: raised plinth, connected curtain walls, gatehouse, keep and four towers.
local cx,cz=castle.X,castle.Z
local cy=groundY(cx,cz)+10
part(folders.Buildings,"Castle raised plinth",Vector3.new(420,24,360),CFrame.new(cx,cy,cz),Enum.Material.Rock,stone)
local wallY=cy+48
local function wall(x,z,length,thick,rot)
	block(folders.Buildings,"Highcourt curtain wall",Vector3.new(x,wallY,z),Vector3.new(length,58,thick),paleStone,Enum.Material.Cobblestone,rot)
	for i=-math.floor(length/2)+8,math.floor(length/2)-8,16 do
		block(folders.Buildings,"Wall merlon",Vector3.new(x+i*math.cos(rot),wallY+34,z-i*math.sin(rot)),Vector3.new(8,12,thick+2),stone,Enum.Material.Cobblestone,rot)
	end
end
wall(cx,cz-170,360,18,0); wall(cx,cz+170,360,18,0)
wall(cx-200,cz,340,18,math.pi/2); wall(cx+200,cz,340,18,math.pi/2)

local function tower(x,z,r,h)
	part(folders.Buildings,"Round castle tower",Vector3.new(r*2,h,r*2),CFrame.new(x,wallY+h/2-18,z),Enum.Material.Cobblestone,paleStone,Enum.PartType.Cylinder)
	part(folders.Buildings,"Tower battlement",Vector3.new(r*2+8,8,r*2+8),CFrame.new(x,wallY+h-14,z),Enum.Material.Cobblestone,stone,Enum.PartType.Cylinder)
	local cap=part(folders.Buildings,"Tower roof",Vector3.new(r*2+12,26,r*2+12),CFrame.new(x,wallY+h+1,z),Enum.Material.Slate,roof,Enum.PartType.Cylinder)
	cap.Shape=Enum.PartType.Cylinder
	for i=1,8 do
		local a=i*math.pi/4
		block(folders.Buildings,"Tower merlon",Vector3.new(x+math.cos(a)*(r+2),wallY+h-7,z+math.sin(a)*(r+2)),Vector3.new(8,12,8),paleStone,Enum.Material.Cobblestone)
	end
end
for _,p in ipairs({{cx-200,cz-170},{cx+200,cz-170},{cx-200,cz+170},{cx+200,cz+170}}) do tower(p[1],p[2],24,90) end

-- Gatehouse and portcullis.
block(folders.Buildings,"Gatehouse left",Vector3.new(cx-42,wallY+25,cz+170),Vector3.new(42,78,42),stone,Enum.Material.Cobblestone)
block(folders.Buildings,"Gatehouse right",Vector3.new(cx+42,wallY+25,cz+170),Vector3.new(42,78,42),stone,Enum.Material.Cobblestone)
block(folders.Buildings,"Gatehouse arch lintel",Vector3.new(cx,wallY+62,cz+170),Vector3.new(48,18,48),paleStone,Enum.Material.Cobblestone)
block(folders.Buildings,"Portcullis",Vector3.new(cx,wallY+18,cz+145),Vector3.new(30,38,4),darkWood,Enum.Material.Wood)
for i=-4,4 do block(folders.Buildings,"Gate iron bar",Vector3.new(cx+i*4,wallY+18,cz+142),Vector3.new(1.5,38,2),stone,Enum.Material.Metal) end

-- Keep: layered central palace with a high roof and corner turrets.
block(folders.Buildings,"Great keep base",Vector3.new(cx,wallY+34,cz),Vector3.new(150,72,130),stone,Enum.Material.Cobblestone)
block(folders.Buildings,"Great keep upper hall",Vector3.new(cx,wallY+90,cz),Vector3.new(112,48,96),paleStone,Enum.Material.Cobblestone)
block(folders.Buildings,"Keep roof",Vector3.new(cx,wallY+122,cz),Vector3.new(126,18,110),roof,Enum.Material.Slate)
for _,p in ipairs({{cx-64,cz-54},{cx+64,cz-54},{cx-64,cz+54},{cx+64,cz+54}}) do tower(p[1],p[2],12,112) end
for i=-2,2 do
	block(folders.Buildings,"Keep front window",Vector3.new(cx+i*22,wallY+88,cz-50),Vector3.new(9,17,3),blue,Enum.Material.Glass)
end
block(folders.Buildings,"Highcourt banner",Vector3.new(cx,wallY+145,cz-4),Vector3.new(4,28,2),gold,Enum.Material.Metal)

-- Organic tree clusters: spherical foliage, varied silhouettes, no cone-shaped canopies.
local function makeTree(x,z,kind)
	local y=groundY(x,z)
	local trunkH=kind=="oak" and rng:NextNumber(25,38) or rng:NextNumber(18,30)
	local radius=kind=="oak" and 5 or 3.5
	part(folders.Vegetation,"Tree trunk",Vector3.new(radius*2,trunkH,radius*2),CFrame.new(x,y+trunkH/2,z),Enum.Material.Wood,darkWood,Enum.PartType.Cylinder)
	local leaf=kind=="oak" and Color3.fromRGB(69,112,63) or Color3.fromRGB(83,130,78)
	local count=kind=="oak" and 7 or 5
	for i=1,count do
		local a=i*math.pi*2/count
		local offset=Vector3.new(math.cos(a)*rng:NextNumber(4,10),rng:NextNumber(0,12),math.sin(a)*rng:NextNumber(4,10))
		local s=rng:NextNumber(13,20)
		part(folders.Vegetation,"Rounded leafy crown",Vector3.new(s*1.15,s,s*1.1),CFrame.new(x,y+trunkH+offset.Y,z)+offset,Enum.Material.LeafyGrass,leaf,Enum.PartType.Ball)
	end
	local top=rng:NextNumber(15,21)
	part(folders.Vegetation,"Tree crown center",Vector3.new(top*1.2,top,top*1.2),CFrame.new(x,y+trunkH+7,z),Enum.Material.LeafyGrass,leaf,Enum.PartType.Ball)
end

-- Controlled forest belts and meadow groves, avoiding roads, river, village and castle.
for i=1,520 do
	local x=rng:NextNumber(-1900,1900)
	local z=rng:NextNumber(-1900,1900)
	local nearRiver=math.abs(z-riverZ(x))<100
	local nearVillage=(Vector3.new(x,0,z)-Vector3.new(village.X,0,village.Z)).Magnitude<230
	local nearCastle=(Vector3.new(x,0,z)-Vector3.new(cx,0,cz)).Magnitude<300
	local nearSpawn=Vector3.new(x,0,z).Magnitude<100
	local nearRoad=(math.abs(z-(.45*x+10))<45) or (math.abs(z-(-.7*x-40))<45)
	if not nearRiver and not nearVillage and not nearCastle and not nearSpawn and not nearRoad and heightAt(x,z)>35 then
		makeTree(x,z,rng:NextNumber()<.65 and "oak" or "birch")
	end
end

-- Scattered rock groups only on high slopes, never as random road clutter.
for i=1,95 do
	local x=rng:NextNumber(-1850,1850)
	local z=rng:NextNumber(-1850,1850)
	if heightAt(x,z)>125 and math.abs(z-riverZ(x))>120 then
		local y=groundY(x,z)
		local s=rng:NextNumber(8,19)
		part(folders.TerrainDetails,"Slope boulder",Vector3.new(s,s*.8,s*1.2),CFrame.new(x,y+s*.25,z)*CFrame.Angles(0,rng:NextNumber(0,6),rng:NextNumber(-.2,.2)),Enum.Material.Rock,Color3.fromRGB(105,105,99),Enum.PartType.Ball)
	end
end

-- Meadow flowers in small clusters.
for i=1,180 do
	local x=rng:NextNumber(-1750,1750)
	local z=rng:NextNumber(-1750,1750)
	if math.abs(z-riverZ(x))>90 then
		local y=groundY(x,z)+1
		local c=({Color3.fromRGB(235,210,130),Color3.fromRGB(220,220,205),Color3.fromRGB(190,120,150)})[rng:NextInteger(1,3)]
		part(folders.Vegetation,"Wildflower",Vector3.new(2,2,2),CFrame.new(x,y,z),Enum.Material.Neon,c,Enum.PartType.Ball)
	end
end

-- Spawn and clear sign.
local spawn=Instance.new("SpawnLocation")
spawn.Name="Nythera Arrival"
spawn.Size=Vector3.new(16,1,16)
spawn.Position=Vector3.new(0,groundY(0,0)+4,0)
spawn.Anchored=true
spawn.Neutral=true
spawn.Material=Enum.Material.Slate
spawn.Color=blue
spawn.Parent=folders.Landmarks

local sign=part(folders.Landmarks,"Nythera welcome sign",Vector3.new(2,14,2),CFrame.new(24,groundY(24,0)+8,0),Enum.Material.Wood,darkWood)
local gui=Instance.new("BillboardGui"); gui.Size=UDim2.fromOffset(340,90); gui.StudsOffset=Vector3.new(0,10,0); gui.AlwaysOnTop=true; gui.Parent=sign
local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundColor3=Color3.fromRGB(35,48,48); label.BackgroundTransparency=.12; label.TextColor3=Color3.fromRGB(245,232,196); label.TextScaled=true; label.Font=Enum.Font.GothamBold; label.Text="NYTHERA  •  BRIARWATCH  •  HIGHCOURT"; label.Parent=gui

-- Lighting palette: natural stone, green hills, terracotta roofs and teal river.
Lighting.ClockTime=15.2
Lighting.Brightness=2
Lighting.Ambient=Color3.fromRGB(125,132,126)
Lighting.OutdoorAmbient=Color3.fromRGB(158,164,153)
Lighting.FogColor=Color3.fromRGB(190,205,194)
Lighting.FogEnd=3600
local atmosphere=Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosphere.Density=.22
atmosphere.Offset=.08
atmosphere.Color=Color3.fromRGB(205,218,205)
atmosphere.Decay=Color3.fromRGB(115,139,145)
atmosphere.Parent=Lighting

print("NYVERSE V3: Nythera world generated. Explore Briarwatch, Highcourt, the river valley and forest.")
print("IMPORTANT: This is a procedural blockout. Inspect in Studio and save a backup before publishing.")
