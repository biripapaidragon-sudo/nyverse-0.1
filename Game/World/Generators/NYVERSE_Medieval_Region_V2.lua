--[[
NYVERSE | NYTHERA - MEDIEVAL REALM V2
A complete first-region blockout generator for Roblox Studio.
Inspired by the atmosphere of colorful fantasy RPG worlds, with original Nyverse architecture.

SAFE USE:
- Test in a COPY of your Roblox place, in Edit mode.
- This generator replaces only Workspace.NYVERSE_MedievalRegion_V2.
- It clears Terrain only inside the reserved 2048 x 2048 region.
- It does not delete or replace menus, player data, character systems, or other models.
- This is a detailed procedural blockout, not a finished hand-authored art pass.
]]

local Workspace = game:GetService("Workspace")
local Terrain = Workspace.Terrain
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")

local CFG = {
    ROOT = "NYVERSE_MedievalRegion_V2",
    SIZE = 2048,
    CELL = 64,
    SEED = 121226,
    CASTLE = Vector2.new(310, -300),
    VILLAGE = Vector2.new(-80, 190),
    SPAWN = Vector2.new(-690, 620),
    RIVER_X = -430,
}
local rng = Random.new(CFG.SEED)
local half = CFG.SIZE / 2
local old = Workspace:FindFirstChild(CFG.ROOT)
if old then old:Destroy() end

local root = Instance.new("Folder")
root.Name = CFG.ROOT
root.Parent = Workspace

local folders = {}
for _, name in ipairs({"TerrainMarkers","Castle","Village","Roads","Nature","PointsOfInterest","Gameplay"}) do
    local f = Instance.new("Folder")
    f.Name = name
    f.Parent = root
    folders[name] = f
end

local function log(message)
    print("[NYVERSE REALM V2] " .. message)
end
local function clamp(v, a, b)
    return math.max(a, math.min(b, v))
end
local function distance(x, z, px, pz)
    local dx, dz = x - px, z - pz
    return math.sqrt(dx * dx + dz * dz)
end
local function n(x, z, scale, seed)
    return math.noise((x + seed) / scale, (z - seed) / scale, CFG.SEED * 0.001)
end
local function riverCenter(z)
    return CFG.RIVER_X + math.sin(z / 240) * 100 + math.sin(z / 91) * 22
end
local function heightAt(x, z)
    local broad = n(x, z, 560, 31) * 24
    local medium = n(x, z, 230, 177) * 10
    local detail = n(x, z, 82, 519) * 3
    local hills =
        54 * math.exp(-((distance(x,z,-820,-390)/350)^2)) +
        38 * math.exp(-((distance(x,z,700,500)/420)^2)) +
        27 * math.exp(-((distance(x,z,760,-700)/360)^2))
    local riverCut = math.max(0, 1 - math.abs(x - riverCenter(z)) / 155) * 24
    local townFlatten = math.max(
        math.exp(-((distance(x,z,CFG.CASTLE.X,CFG.CASTLE.Y)/260)^2)),
        math.exp(-((distance(x,z,CFG.VILLAGE.X,CFG.VILLAGE.Y)/220)^2))
    ) * 12
    return math.max(24, 62 + broad + medium + detail + hills - riverCut - townFlatten)
end
local function makePart(parent, name, size, cf, material, color, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Anchored = true
    p.Material = material or Enum.Material.Slate
    p.Color = color or Color3.fromRGB(145, 137, 119)
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    if shape then p.Shape = shape end
    p.Parent = parent
    return p
end
local function block(parent, name, x, y, z, sx, sy, sz, material, color, yaw)
    return makePart(parent, name, Vector3.new(sx,sy,sz),
        CFrame.new(x,y,z) * CFrame.Angles(0,yaw or 0,0), material, color)
end
local function verticalCylinder(parent, name, x, y, z, height, diameter, material, color)
    return makePart(parent, name, Vector3.new(height,diameter,diameter),
        CFrame.new(x,y + height/2,z) * CFrame.Angles(0,0,math.rad(90)),
        material, color, Enum.PartType.Cylinder)
end
local function mark(part, label)
    CollectionService:AddTag(part, "NYVERSE_Landmark")
    part:SetAttribute("LandmarkName", label)
    return part
end
local function addSign(parent, name, text, x, y, z, width)
    local board = block(parent,name,x,y,z,width,7,1.2,Enum.Material.WoodPlanks,Color3.fromRGB(104,68,43))
    local gui = Instance.new("SurfaceGui")
    gui.Face = Enum.NormalId.Front
    gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    gui.PixelsPerStud = 35
    gui.Parent = board
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1,1)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(255,236,190)
    label.TextScaled = true
    label.Font = Enum.Font.Garamond
    label.Parent = gui
    return board
end

-- Terrain is cleared only inside this generator's reserved rectangle.
log("Clearing the reserved region only...")
for x = -half, half-1, 256 do
    for z = -half, half-1, 256 do
        Terrain:FillBlock(CFrame.new(x+128,130,z+128), Vector3.new(256,300,256), Enum.Material.Air)
    end
    task.wait()
end

log("Sculpting rolling hills and a broad valley...")
local columns = 0
for x = -half, half-1, CFG.CELL do
    for z = -half, half-1, CFG.CELL do
        local cx, cz = x + CFG.CELL/2, z + CFG.CELL/2
        local h = heightAt(cx,cz)
        local material = Enum.Material.Ground
        if h > 105 then material = Enum.Material.Rock end
        if distance(cx,cz,CFG.CASTLE.X,CFG.CASTLE.Y) < 255 or distance(cx,cz,CFG.VILLAGE.X,CFG.VILLAGE.Y) < 215 then
            material = Enum.Material.Ground
        end
        Terrain:FillBlock(CFrame.new(cx,h/2,cz), Vector3.new(CFG.CELL+2,h,CFG.CELL+2), material)
        Terrain:FillBlock(CFrame.new(cx,h-2,cz), Vector3.new(CFG.CELL+2,5,CFG.CELL+2), Enum.Material.Grass)
        columns += 1
    end
    if columns % 128 == 0 then task.wait() end
end

log("Carving the river and placing water...")
for z = -half+25, half-25, 12 do
    local x = riverCenter(z)
    Terrain:FillBall(Vector3.new(x,43,z), 31, Enum.Material.Air)
    Terrain:FillBall(Vector3.new(x,37,z), 24, Enum.Material.Water)
end

local function roadSegment(parent, a, b, width, material, color, thickness)
    local mid = (a+b)/2
    local length = (b-a).Magnitude
    if length < 1 then return end
    local cf = CFrame.lookAt(mid,b)
    return makePart(parent,"RoadSegment",Vector3.new(width,thickness or 1.2,length),cf,material,color)
end
local function makeRoad(points, width, material, color)
    for i=1,#points-1 do
        roadSegment(folders.Roads,points[i],points[i+1],width,material,color,1.4)
    end
end

log("Building connected dirt roads and a stone bridge...")
local spawnGround = heightAt(CFG.SPAWN.X,CFG.SPAWN.Y)
local villageGround = heightAt(CFG.VILLAGE.X,CFG.VILLAGE.Y)
local castleGround = heightAt(CFG.CASTLE.X,CFG.CASTLE.Y)
makeRoad({
    Vector3.new(CFG.SPAWN.X,spawnGround+2,CFG.SPAWN.Y),
    Vector3.new(-520, heightAt(-520,470)+2,470),
    Vector3.new(-330,heightAt(-330,340)+2,340),
    Vector3.new(-170,villageGround+2,260),
    Vector3.new(10,heightAt(10,70)+2,70),
    Vector3.new(180,heightAt(180,-100)+2,-100),
    Vector3.new(CFG.CASTLE.X,castleGround+2,CFG.CASTLE.Y+235),
},20,Enum.Material.Ground,Color3.fromRGB(132,101,70))
makeRoad({
    Vector3.new(-170,villageGround+2,260),
    Vector3.new(-40,heightAt(-40,380)+2,380),
    Vector3.new(100,heightAt(100,450)+2,450),
},12,Enum.Material.Ground,Color3.fromRGB(145,113,78))

-- Stone bridge across the river, with deck and side rails.
local bridgeX = riverCenter(250)
local bridge = folders.PointsOfInterest
block(bridge,"OldStoneBridgeDeck",bridgeX,47,250,112,7,42,Enum.Material.Cobblestone,Color3.fromRGB(151,145,130))
for _, side in ipairs({-1,1}) do
    block(bridge,"BridgeParapet",bridgeX+side*51,54,250,7,13,42,Enum.Material.Slate,Color3.fromRGB(112,111,103))
    for z=-16,16,16 do
        block(bridge,"BridgePost",bridgeX+side*51,62,250+z,9,10,8,Enum.Material.Cobblestone,Color3.fromRGB(157,149,132))
    end
end
mark(bridge:FindFirstChild("OldStoneBridgeDeck"),"Old Stone Bridge")

-- CASTLE: broad keep, connected curtain walls, four corner towers, gatehouse and courtyard.
log("Constructing Highcourt Castle...")
local castle = folders.Castle
local cx, cz = CFG.CASTLE.X, CFG.CASTLE.Y
local baseY = castleGround + 12
local stone = Color3.fromRGB(155,151,137)
local stoneDark = Color3.fromRGB(104,108,105)
local trim = Color3.fromRGB(190,178,148)
local roofBlue = Color3.fromRGB(54,112,119)
local roofTerracotta = Color3.fromRGB(157,83,61)

block(castle,"CastleFoundation",cx,baseY,cz,430,18,360,Enum.Material.Rock,Color3.fromRGB(105,104,96))
block(castle,"InnerCourtyard",cx,baseY+10,cz,360,3,290,Enum.Material.Cobblestone,Color3.fromRGB(157,151,133))

local function tower(parent,x,z,scale,base,roofColor,towerName)
    local h = 78*scale
    local d = 48*scale
    verticalCylinder(parent,towerName.."_StoneTower",x,base,z,h,d,Enum.Material.Cobblestone,stone)
    verticalCylinder(parent,towerName.."_LowerBand",x,base+18*scale,z,h*0.035,d*1.08,Enum.Material.Slate,stoneDark)
    verticalCylinder(parent,towerName.."_UpperBand",x,base+h-12*scale,z,h*0.04,d*1.12,Enum.Material.Cobblestone,trim)
    -- Layered taper gives the roof a complete silhouette without floating pieces.
    for i=0,5 do
        local diameter = d*(0.94 - i*0.135)
        verticalCylinder(parent,towerName.."_RoofTier"..i,x,base+h+i*5*scale,z,5*scale,diameter,Enum.Material.Slate,roofColor)
    end
    verticalCylinder(parent,towerName.."_Finial",x,base+h+31*scale,z,13*scale,4*scale,Enum.Material.Metal,Color3.fromRGB(207,177,105))
    for _, angle in ipairs({0,90,180,270}) do
        local rad = math.rad(angle)
        local wx = x + math.cos(rad)*(d/2+0.2)
        local wz = z + math.sin(rad)*(d/2+0.2)
        block(parent,towerName.."_Window",wx,base+42*scale,wz,3*scale,13*scale,1.5,Enum.Material.Glass,Color3.fromRGB(91,151,157),rad+math.pi/2)
    end
    for i=-2,2 do
        local a = i*0.28
        block(parent,towerName.."_Battlement",x+math.cos(a)*d*0.42,base+h+1,z+math.sin(a)*d*0.42,8*scale,9*scale,8*scale,Enum.Material.Cobblestone,trim)
    end
end

-- Four corners and two intermediate wall towers.
local corners = {
    {cx-190,cz-150,"Northwest"},{cx+190,cz-150,"Northeast"},
    {cx-190,cz+150,"Southwest"},{cx+190,cz+150,"Southeast"},
}
for _, c in ipairs(corners) do tower(castle,c[1],c[2],1.12,baseY+10,roofBlue,c[3].."Tower") end
tower(castle,cx-190,cz,1,baseY+10,roofTerracotta,"WestMidTower")
tower(castle,cx+190,cz,1,baseY+10,roofTerracotta,"EastMidTower")

local wallY = baseY+49
local function wall(name,x,z,sx,sz)
    block(castle,name,x,wallY,z,sx,78,sz,Enum.Material.Cobblestone,stone)
    block(castle,name.."_Coping",x,wallY+40,z,sx+3,5,sz+3,Enum.Material.Slate,stoneDark)
    local count = math.floor((sx+sz)/24)
    if sx > sz then
        for i=1,count do
            local px=x-sx/2+i*(sx/(count+1))
            block(castle,name.."_Merlon",px,wallY+48,z,9,12,sz+4,Enum.Material.Cobblestone,trim)
        end
    else
        for i=1,count do
            local pz=z-sz/2+i*(sz/(count+1))
            block(castle,name.."_Merlon",x,wallY+48,pz,sx+4,12,9,Enum.Material.Cobblestone,trim)
        end
    end
end
wall("NorthCurtainWall",cx,cz-150,340,18)
wall("WestCurtainWall",cx-190,cz,18,270)
wall("EastCurtainWall",cx+190,cz,18,270)
-- South wall is split around the main gate so the entrance is genuinely open.
wall("SouthCurtainWest",cx-112,cz+150,116,18)
wall("SouthCurtainEast",cx+112,cz+150,116,18)

-- Gatehouse with arch-like opening, flanking towers and a raised portcullis.
block(castle,"GatehouseLeftPier",cx-43,wallY+10,cz+150,24,96,28,Enum.Material.Cobblestone,stone)
block(castle,"GatehouseRightPier",cx+43,wallY+10,cz+150,24,96,28,Enum.Material.Cobblestone,stone)
block(castle,"GatehouseLintel",cx,wallY+57,cz+150,110,22,30,Enum.Material.Cobblestone,stone)
block(castle,"GatehouseRoof",cx,wallY+73,cz+150,126,10,42,Enum.Material.Slate,roofBlue)
for i=-3,3 do
    block(castle,"PortcullisBar",cx+i*11,wallY-7,cz+150,3,60,3,Enum.Material.Metal,Color3.fromRGB(74,78,75))
end
for y=wallY-30,wallY+20,12 do
    block(castle,"PortcullisCrossbar",cx,y,cz+150,82,3,4,Enum.Material.Metal,Color3.fromRGB(74,78,75))
end
tower(castle,cx-65,cz+150,0.72,baseY+10,roofTerracotta,"GatehouseLeftTower")
tower(castle,cx+65,cz+150,0.72,baseY+10,roofTerracotta,"GatehouseRightTower")

-- Central keep: layered stone halls, pitched roof, windows and side wings.
block(castle,"GreatKeepBase",cx,baseY+35,cz-35,142,74,112,Enum.Material.Cobblestone,stone)
block(castle,"GreatKeepUpperHall",cx,baseY+83,cz-35,112,28,92,Enum.Material.Cobblestone,Color3.fromRGB(174,166,146))
block(castle,"GreatKeepRoof",cx,baseY+105,cz-35,132,12,112,Enum.Material.Slate,roofTerracotta)
for side=-1,1,2 do
    makePart(castle,"KeepRoofSlope",Vector3.new(76,5,120),CFrame.new(cx+side*34,baseY+119,cz-35)*CFrame.Angles(0,0,side*math.rad(28)),Enum.Material.Slate,roofTerracotta)
end
for side=-1,1,2 do
    for front=-1,1,2 do
        block(castle,"KeepWindow",cx+side*43,baseY+55,cz-35+front*57,12,25,2,Enum.Material.Glass,Color3.fromRGB(103,157,164))
    end
end
block(castle,"KeepBalcony",cx,baseY+52,cz+24,82,5,12,Enum.Material.Cobblestone,trim)
block(castle,"KeepMainDoor",cx,baseY+29,cz+22,24,46,4,Enum.Material.Wood,Color3.fromRGB(83,57,40))
block(castle,"KeepDoorFrame",cx,baseY+31,cz+25,34,53,3,Enum.Material.Cobblestone,trim)
block(castle,"KeepBanner",cx,baseY+70,cz+28,12,28,1,Enum.Material.Fabric,Color3.fromRGB(50,123,128))
block(castle,"KeepBannerEmblem",cx,baseY+73,cz+27,5,5,1,Enum.Material.Metal,Color3.fromRGB(224,190,113))
tower(castle,cx,cz-92,0.9,baseY+10,roofBlue,"CentralKeepSpire")
mark(castle:FindFirstChild("GreatKeepBase"),"Highcourt Castle")
addSign(castle,"CastleNameSign","HIGHCOURT",cx,baseY+115,cz+205,100)

-- VILLAGE: nine distinct houses, inn, market square and small garden plots.
log("Building Briarwatch village and its houses...")
local village = folders.Village
local vx,vz = CFG.VILLAGE.X,CFG.VILLAGE.Y
local houseColors = {
    Color3.fromRGB(224,205,164),Color3.fromRGB(191,174,143),Color3.fromRGB(215,190,157),
    Color3.fromRGB(174,184,160),Color3.fromRGB(220,210,183),Color3.fromRGB(186,158,128)
}
local roofColors = {
    Color3.fromRGB(151,76,57),Color3.fromRGB(65,112,115),Color3.fromRGB(119,88,68)
}
local function house(name,x,z,scale,wallColor,roofColor,kind)
    local y = heightAt(x,z)+4
    local w,d,h = 34*scale,28*scale,25*scale
    block(village,name.."_StonePlinth",x,y+3*scale,z,w+5,7*scale,d+5,Enum.Material.Cobblestone,Color3.fromRGB(116,111,99))
    block(village,name.."_Walls",x,y+16*scale,z,w,26*scale,d,Enum.Material.WoodPlanks,wallColor)
    block(village,name.."_TimberFront",x,y+16*scale,z+d/2+0.8,w,3*scale,1.5,Enum.Material.Wood,Color3.fromRGB(86,58,39))
    block(village,name.."_Door",x,y+10*scale,z+d/2+1.2,8*scale,19*scale,2,Enum.Material.Wood,Color3.fromRGB(78,51,36))
    for _, side in ipairs({-1,1}) do
        block(village,name.."_Window",x+side*w*0.29,y+19*scale,z+d/2+1.3,7*scale,8*scale,1.5,Enum.Material.Glass,Color3.fromRGB(115,168,173))
        block(village,name.."_WindowFrameTop",x+side*w*0.29,y+24*scale,z+d/2+2,9*scale,1.5,2,Enum.Material.Wood,Color3.fromRGB(83,57,39))
    end
    -- Two sloped roof planes meet along the ridge, with a visible overhang.
    block(village,name.."_RoofLeft",x-w*0.23,y+31*scale,z, w*0.62,3*scale,d+7,Enum.Material.Slate,roofColor,-math.rad(28))
    block(village,name.."_RoofRight",x+w*0.23,y+31*scale,z,w*0.62,3*scale,d+7,Enum.Material.Slate,roofColor,math.rad(28))
    block(village,name.."_Ridge",x,y+38*scale,z,3*scale,3*scale,d+9,Enum.Material.Wood,Color3.fromRGB(92,63,43))
    block(village,name.."_Chimney",x-w*0.28,y+40*scale,z-d*0.2,5*scale,16*scale,5*scale,Enum.Material.Brick,Color3.fromRGB(133,91,72))
    if kind == "Inn" then
        block(village,name.."_Porch",x,y+8*scale,z+d/2+8*scale,w*0.8,3*scale,16*scale,Enum.Material.Wood,Color3.fromRGB(117,81,52))
        addSign(village,name.."_Sign","THE WAYFARER",x,y+29*scale,z+d/2+3,44*scale)
    end
    mark(village:FindFirstChild(name.."_Walls"),name)
end

local houses = {
    {"WayfarerInn",vx-105,vz+35,1.35,"Inn"},
    {"BakerHouse",vx-45,vz+105,0.95,"House"},
    {"MillerHouse",vx+40,vz+120,1.05,"House"},
    {"HerbalistHouse",vx+120,vz+65,0.9,"House"},
    {"CarpenterHouse",vx+135,vz-35,1.1,"House"},
    {"FarmhouseWest",vx-155,vz-65,1.05,"House"},
    {"FarmhouseNorth",vx-70,vz-120,0.9,"House"},
    {"GuardHouse",vx+35,vz-125,1.15,"House"},
    {"MerchantHouse",vx+165,vz+145,0.95,"House"},
}
for i,h in ipairs(houses) do
    house(h[1],h[2],h[3],h[4],houseColors[(i-1)%#houseColors+1],roofColors[(i-1)%#roofColors+1],h[5])
end

local squareY = heightAt(vx,vz)+5
block(village,"VillageSquare",vx,squareY,vz,115,2,95,Enum.Material.Cobblestone,Color3.fromRGB(157,151,133))
verticalCylinder(village,"VillageWell",vx+20,squareY+1,vz-12,15,18,Enum.Material.Cobblestone,Color3.fromRGB(130,129,116))
verticalCylinder(village,"WellWater",vx+20,squareY+13,vz-12,1,12,Enum.Material.Glass,Color3.fromRGB(87,147,161))
block(village,"MarketStallOne",vx-35,squareY+10,vz-18,25,18,18,Enum.Material.WoodPlanks,Color3.fromRGB(133,91,57))
block(village,"MarketCanopyOne",vx-35,squareY+21,vz-18,32,3,24,Enum.Material.Fabric,Color3.fromRGB(181,117,74))
block(village,"MarketStallTwo",vx+48,squareY+10,vz+24,25,18,18,Enum.Material.WoodPlanks,Color3.fromRGB(133,91,57))
block(village,"MarketCanopyTwo",vx+48,squareY+21,vz+24,32,3,24,Enum.Material.Fabric,Color3.fromRGB(76,132,128))
mark(village:FindFirstChild("VillageSquare"),"Briarwatch Village Square")
addSign(village,"VillageWelcomeSign","BRIARWATCH",vx,squareY+34,vz+70,76)

-- Nature dressing, with clear exclusions around buildings, roads, castle and spawn.
log("Adding forests, rocks, flowers and roadside details...")
local function excluded(x,z)
    if distance(x,z,cx,cz)<270 then return true end
    if distance(x,z,vx,vz)<235 then return true end
    if distance(x,z,CFG.SPAWN.X,CFG.SPAWN.Y)<100 then return true end
    if math.abs(x-riverCenter(z))<48 then return true end
    if x > -720 and x < 360 and z > -40 and z < 650 then
        local t=clamp((z-(-70))/430,0,1)
        local roadX=-650+t*720+math.sin(t*math.pi)*45
        if math.abs(x-roadX)<34 then return true end
    end
    return false
end
local function tree(x,z,scale)
    local y=heightAt(x,z)
    verticalCylinder(folders.Nature,"TreeTrunk",x,y,z,18*scale,4*scale,Enum.Material.Wood,Color3.fromRGB(102,72,48))
    verticalCylinder(folders.Nature,"TreeCanopyLower",x,y+12*scale,z,17*scale,22*scale,Enum.Material.Grass,Color3.fromRGB(76,119,76))
    verticalCylinder(folders.Nature,"TreeCanopyUpper",x,y+23*scale,z,16*scale,15*scale,Enum.Material.Grass,Color3.fromRGB(94,139,87))
end
for i=1,230 do
    local x,z=rng:NextNumber(-980,980),rng:NextNumber(-980,980)
    if not excluded(x,z) then
        tree(x,z,rng:NextNumber(0.75,1.45))
    end
    if i%50==0 then task.wait() end
end
for i=1,105 do
    local x,z=rng:NextNumber(-960,960),rng:NextNumber(-960,960)
    if not excluded(x,z) then
        local y=heightAt(x,z)
        local color = ({Color3.fromRGB(226,190,118),Color3.fromRGB(205,133,126),Color3.fromRGB(172,157,207)})[rng:NextInteger(1,3)]
        verticalCylinder(folders.Nature,"Wildflower",x,y+1,z,2,2.5,Enum.Material.SmoothPlastic,color)
    end
end
for i=1,85 do
    local x,z=rng:NextNumber(-980,980),rng:NextNumber(-980,980)
    if not excluded(x,z) then
        local y=heightAt(x,z)
        local rock=makePart(folders.Nature,"FieldStone",Vector3.new(rng:NextNumber(5,13),rng:NextNumber(4,9),rng:NextNumber(5,12)),
            CFrame.new(x,y+2,z)*CFrame.Angles(rng:NextNumber(-0.2,0.2),rng:NextNumber(0,math.pi),rng:NextNumber(-0.2,0.2)),
            Enum.Material.Rock,Color3.fromRGB(117,117,108))
    end
end

-- Spawn platform and starter quest clue. This is a clue prompt, not a persistent quest system.
log("Creating spawn and first exploration clue...")
local spawnX,spawnZ=CFG.SPAWN.X,CFG.SPAWN.Y
local spawnY=heightAt(spawnX,spawnZ)+5
block(folders.Gameplay,"NYVERSE_MedievalSpawn",spawnX,spawnY,spawnZ,42,3,42,Enum.Material.Cobblestone,Color3.fromRGB(162,155,137))
local spawn=Instance.new("SpawnLocation")
spawn.Name="NYVERSE_MedievalSpawnLocation"
spawn.Size=Vector3.new(12,1,12)
spawn.CFrame=CFrame.new(spawnX,spawnY+3,spawnZ)
spawn.Anchored=true
spawn.Neutral=true
spawn.Duration=0
spawn.Parent=folders.Gameplay

local questBoard=block(folders.Gameplay,"FirstQuestBoard",spawnX+35,spawnY+9,spawnZ-20,18,14,3,Enum.Material.WoodPlanks,Color3.fromRGB(95,65,44))
addSign(folders.Gameplay,"QuestBoardHeader","THE BELL ON THE HILL",spawnX+35,spawnY+18,spawnZ-18,28)
local prompt=Instance.new("ProximityPrompt")
prompt.ActionText="Investigar"
prompt.ObjectText="Quadro de avisos"
prompt.HoldDuration=0.35
prompt.MaxActivationDistance=12
prompt.Parent=questBoard
local remote=game:GetService("ReplicatedStorage"):FindFirstChild("NYVERSE_StarterQuestNotice")
if not remote then
    remote=Instance.new("RemoteEvent")
    remote.Name="NYVERSE_StarterQuestNotice"
    remote.Parent=game:GetService("ReplicatedStorage")
end
local serverScript=Instance.new("Script")
serverScript.Name="NYVERSE_MedievalQuestNoticeServer"
serverScript.Source=[[
local prompt = script.Parent:WaitForChild("FirstQuestBoard"):WaitForChild("ProximityPrompt")
local remote = game:GetService("ReplicatedStorage"):WaitForChild("NYVERSE_StarterQuestNotice")
prompt.Triggered:Connect(function(player)
    remote:FireClient(player, "Há algo estranho nas ruínas ao norte. Investigue o sino da colina.")
end)
]]
serverScript.Parent=folders.Gameplay

local starterScripts=game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local oldClient=starterScripts:FindFirstChild("NYVERSE_MedievalQuestNoticeClient")
if oldClient then oldClient:Destroy() end
local client=Instance.new("LocalScript")
client.Name="NYVERSE_MedievalQuestNoticeClient"
client.Source=[[
local remote = game:GetService("ReplicatedStorage"):WaitForChild("NYVERSE_StarterQuestNotice")
local StarterGui = game:GetService("StarterGui")
remote.OnClientEvent:Connect(function(message)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "NYVERSE | Pista",
            Text = message,
            Duration = 7
        })
    end)
end)
]]
client.Parent=starterScripts

-- A small ruin silhouette on a northern hill creates a distant exploration target.
local ruinX,ruinZ=-760,-610
local ruinY=heightAt(ruinX,ruinZ)
for i=0,3 do
    block(folders.PointsOfInterest,"OldRuinPillar",ruinX+(i-1.5)*18,ruinY+15,ruinZ,7,30,7,Enum.Material.Cobblestone,stoneDark)
end
block(folders.PointsOfInterest,"OldRuinLintel",ruinX,ruinY+33,ruinZ,76,8,9,Enum.Material.Cobblestone,stone)
block(folders.PointsOfInterest,"RuinAltar",ruinX,ruinY+4,ruinZ-28,30,8,22,Enum.Material.Slate,Color3.fromRGB(104,122,119))
mark(folders.PointsOfInterest:FindFirstChild("RuinAltar"),"Bell Hill Ruins")

-- Lighting tuned for a readable, colorful fantasy countryside.
log("Applying regional lighting...")
Lighting.ClockTime=14.2
Lighting.Brightness=2.2
Lighting.Ambient=Color3.fromRGB(125,132,124)
Lighting.OutdoorAmbient=Color3.fromRGB(156,165,153)
Lighting.FogColor=Color3.fromRGB(190,207,194)
Lighting.FogStart=700
Lighting.FogEnd=2600
local atmosphere=Lighting:FindFirstChild("NYVERSE_MedievalAtmosphere") or Instance.new("Atmosphere")
atmosphere.Name="NYVERSE_MedievalAtmosphere"
atmosphere.Density=0.24
atmosphere.Offset=0.12
atmosphere.Color=Color3.fromRGB(202,218,203)
atmosphere.Decay=Color3.fromRGB(112,135,132)
atmosphere.Glare=0.12
atmosphere.Haze=1.1
atmosphere.Parent=Lighting

log("DONE. Region generated: castle, village, roads, bridge, river, hills, forests, ruins and spawn.")
log("Remember: test in a COPY of your place. This is a procedural blockout awaiting Studio validation.")
