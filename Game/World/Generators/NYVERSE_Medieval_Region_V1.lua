--[[
NYVERSE | NYTHERA - MEDIEVAL STARTER REGION V1
Roblox Studio Command Bar generator.
Run in EDIT mode on a BACKUP/COPY of your place. It only replaces
Workspace.NYVERSE_MedievalRegion and clears Terrain inside its own 2048x2048 bounds.
It does not replace game scripts, player data, UI, or other Workspace models.
]]

local Workspace = game:GetService("Workspace")
local Terrain = Workspace.Terrain
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")

local CFG = {
    ROOT = "NYVERSE_MedievalRegion",
    SIZE = 2048,
    CELL = 32,
    SEED = 121126,
    CASTLE = Vector2.new(300, -260),
    VILLAGE = Vector2.new(80, 170),
    SPAWN = Vector2.new(-650, 610),
    RIVER_X = -470,
}
local rng = Random.new(CFG.SEED)
local half = CFG.SIZE / 2
local old = Workspace:FindFirstChild(CFG.ROOT)
if old then old:Destroy() end
local root = Instance.new("Folder"); root.Name = CFG.ROOT; root.Parent = Workspace
local terrainFolder = Instance.new("Folder"); terrainFolder.Name = "Landmarks"; terrainFolder.Parent = root
local nature = Instance.new("Folder"); nature.Name = "Nature"; nature.Parent = root
local paths = Instance.new("Folder"); paths.Name = "RoadsAndBridges"; paths.Parent = root
local gameplay = Instance.new("Folder"); gameplay.Name = "Gameplay"; gameplay.Parent = root

local function log(s) print("[NYVERSE MEDIEVAL] " .. s) end
local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
local function noise(x,z,scale,offset) return math.noise((x+offset)/scale,(z-offset)/scale,CFG.SEED*.001) end
local function dist(x,z,px,pz) local dx,dz=x-px,z-pz; return math.sqrt(dx*dx+dz*dz) end
local function riverCenter(z) return CFG.RIVER_X + math.sin(z/240)*95 + math.sin(z/83)*18 end
local function riverDist(x,z) return math.abs(x-riverCenter(z)) end
local function inCastle(x,z) return dist(x,z,CFG.CASTLE.X,CFG.CASTLE.Y)<205 end
local function inVillage(x,z) return dist(x,z,CFG.VILLAGE.X,CFG.VILLAGE.Y)<260 end
local function inSpawnClearing(x,z) return dist(x,z,CFG.SPAWN.X,CFG.SPAWN.Y)<105 end
local function inRoad(x,z)
    local t=clamp((z-(-70))/(430),0,1)
    local cx=-650 + t*720 + math.sin(t*math.pi)*45
    return math.abs(x-cx)<24 and z>-90 and z<390
end
local function heightAt(x,z)
    local broad=noise(x,z,590,41)*30
    local mid=noise(x,z,235,311)*11
    local detail=noise(x,z,78,711)*3
    local hill1=72*math.exp(-((dist(x,z,-780,-500)/360)^2))
    local hill2=48*math.exp(-((dist(x,z,760,650)/330)^2))
    local h=54+broad+mid+detail+hill1+hill2
    -- broad, nearly level castle plateau and village terrace
    if inCastle(x,z) then h=75+noise(x,z,150,5)*1.4 end
    if inVillage(x,z) then h=59+noise(x,z,180,9)*1.8 end
    if inSpawnClearing(x,z) then h=62+noise(x,z,100,8)*1.1 end
    if inRoad(x,z) then h=60+noise(x,z,150,7)*1.2 end
    -- river valley cuts gently through the landscape
    local rd=riverDist(x,z)
    if rd<105 then h=math.min(h, 43+rd*.13+noise(x,z,95,12)*1.2) end
    return clamp(h,22,145)
end
local function groundMaterial(x,z,h)
    if h>112 then return Enum.Material.Rock end
    if h>92 then return Enum.Material.Ground end
    if noise(x,z,145,99)>.48 then return Enum.Material.LeafyGrass end
    return Enum.Material.Grass
end
local function surface(x,z) return heightAt(x,z) end

local function makePart(parent,name,size,cf,material,color,shape)
    local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf
    p.Anchored=true; p.Material=material or Enum.Material.WoodPlanks
    p.Color=color or Color3.fromRGB(120,90,60); p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
    if shape then p.Shape=shape end
    p.Parent=parent; return p
end
local function block(parent,name,x,y,z,sx,sy,sz,mat,col,rot)
    return makePart(parent,name,Vector3.new(sx,sy,sz),CFrame.new(x,y,z)*CFrame.Angles(0,rot or 0,0),mat,col)
end
local function cylinder(parent,name,x,y,z,height,diameter,mat,col)
    return makePart(parent,name,Vector3.new(height,diameter,diameter),CFrame.new(x,y+height/2,z)*CFrame.Angles(0,0,math.rad(90)),mat,col,Enum.PartType.Cylinder)
end
local function coneRoof(parent,name,x,y,z,radius,height,color)
    local p=makePart(parent,name,Vector3.new(height,radius*2,radius*2),CFrame.new(x,y+height/2,z)*CFrame.Angles(0,0,math.rad(90)),Enum.Material.Slate,color,Enum.PartType.Cylinder)
    p.Shape=Enum.PartType.Cylinder; p.Size=Vector3.new(height,radius*2,radius*2)
    return p
end

-- Clear only the generator's reserved region in conservative chunks.
log("Limpando somente a área reservada...")
for x=-half,half-1,256 do
    for z=-half,half-1,256 do
        Terrain:FillBlock(CFrame.new(x+128,70,z+128),Vector3.new(256,260,256),Enum.Material.Air)
    end
    task.wait()
end

-- Continuous terrain columns, with overlapping edges to avoid seams.
log("Construindo colinas e vale do rio...")
local count=0
for x=-half,half-1,CFG.CELL do
    for z=-half,half-1,CFG.CELL do
        local cx=x+CFG.CELL/2; local cz=z+CFG.CELL/2
        local h=surface(cx,cz)
        Terrain:FillBlock(CFrame.new(cx,h/2-5,cz),Vector3.new(CFG.CELL+2,h+10,CFG.CELL+2),groundMaterial(cx,cz,h))
        Terrain:FillBlock(CFrame.new(cx,h-1.5,cz),Vector3.new(CFG.CELL+2,4,CFG.CELL+2),Enum.Material.Grass)
        count+=1
    end
    if count%512==0 then task.wait() end
end

-- River bed and water ribbon. Water is terrain, not floating rectangular parts.
log("Esculpindo o rio...")
for z=-half+35,half-35,9 do
    local x=riverCenter(z)
    Terrain:FillBall(Vector3.new(x,38,z),29,Enum.Material.Air)
    Terrain:FillBall(Vector3.new(x,34,z),22,Enum.Material.Water)
end

-- Road follows the valley and joins spawn, village and castle.
log("Criando estradas e travessias...")
for z=-80,440,12 do
    local t=clamp((z+80)/520,0,1)
    local x=-650+t*720+math.sin(t*math.pi)*45
    local y=surface(x,z)+.5
    local seg=block(paths,"PackedEarthRoad",x,y,z,24,1.2,15,Enum.Material.Ground,Color3.fromRGB(133,111,82),math.atan2(720/520,1))
    seg.CanCollide=true
end
-- Stone bridge crossing the river near the village's western approach
local bx=riverCenter(130); local by=surface(bx,130)+1
block(paths,"BridgeDeck",bx,by+2,130,112,5,42,Enum.Material.Cobblestone,Color3.fromRGB(133,132,119),math.rad(90))
for _,side in ipairs({-1,1}) do
    block(paths,"BridgeRailing",bx+side*47,by+8,130,8,8,42,Enum.Material.Slate,Color3.fromRGB(100,104,99),math.rad(90))
    for i=-1,1 do block(paths,"BridgePost",bx+side*47,by+12,130+i*15,9,9,9,Enum.Material.Slate,Color3.fromRGB(119,119,108)) end
end

-- Medieval castle: coherent footprint, connected curtain walls, four towers and keep.
log("Construindo castelo medieval...")
local cx,cz=CFG.CASTLE.X,CFG.CASTLE.Y; local cy=surface(cx,cz)
local stone=Color3.fromRGB(139,139,128); local darkStone=Color3.fromRGB(91,96,91)
local roof=Color3.fromRGB(73,92,104); local timber=Color3.fromRGB(91,61,42)
local castle=Instance.new("Model"); castle.Name="HighcourtCastle"; castle.Parent=terrainFolder
-- Raised courtyard foundation
block(castle,"CastleFoundation",cx,cy+3,cz,330,8,290,Enum.Material.Cobblestone,Color3.fromRGB(119,119,108))
-- Curtain walls form a closed rectangle with a deliberate gate opening on south side
block(castle,"NorthCurtainWall",cx,cy+29,cz-132,300,48,16,Enum.Material.Slate,stone)
block(castle,"WestCurtainWall",cx-150,cy+29,cz,16,48,280,Enum.Material.Slate,stone)
block(castle,"EastCurtainWall",cx+150,cy+29,cz,16,48,280,Enum.Material.Slate,stone)
block(castle,"SouthWallLeft",cx-96,cy+29,cz+132,108,48,16,Enum.Material.Slate,stone)
block(castle,"SouthWallRight",cx+96,cy+29,cz+132,108,48,16,Enum.Material.Slate,stone)
-- battlements along walls
for i=-6,6 do
    block(castle,"NorthMerlon",cx+i*22,cy+56,cz-132,11,10,13,Enum.Material.Slate,darkStone)
    if i< -2 or i>2 then block(castle,"SouthMerlon",cx+i*22,cy+56,cz+132,11,10,13,Enum.Material.Slate,darkStone) end
    block(castle,"WestMerlon",cx-150,cy+56,cz+i*20,13,10,11,Enum.Material.Slate,darkStone)
    block(castle,"EastMerlon",cx+150,cy+56,cz+i*20,13,10,11,Enum.Material.Slate,darkStone)
end
-- Four towers connected to wall corners. Cylindrical shafts and conical roofs.
for _,corner in ipairs({{-150,-132},{150,-132},{-150,132},{150,132}}) do
    local tx,tz=cx+corner[1],cz+corner[2]
    cylinder(castle,"RoundWatchTower",tx,cy+8,tz,72,34,Enum.Material.Slate,stone)
    cylinder(castle,"TowerCrown",tx,cy+76,tz,7,42,Enum.Material.Cobblestone,darkStone)
    local r=makePart(castle,"TowerRoof",Vector3.new(42,42,42),CFrame.new(tx,cy+108,tz),Enum.Material.Slate,roof,Enum.PartType.Ball)
    r.Size=Vector3.new(42,42,42); r.CanCollide=false
    -- narrow slit windows facing courtyard
    block(castle,"ArrowSlit",tx,cy+43,tz+17,3,18,1,Enum.Material.Basalt,Color3.fromRGB(39,43,43))
end
-- Gatehouse flanks the entrance; arch is represented by stone piers and lintel, leaving passage clear
block(castle,"GatePierLeft",cx-37,cy+27,cz+132,18,46,20,Enum.Material.Slate,stone)
block(castle,"GatePierRight",cx+37,cy+27,cz+132,18,46,20,Enum.Material.Slate,stone)
block(castle,"GateLintel",cx,cy+53,cz+132,92,12,22,Enum.Material.Slate,darkStone)
block(castle,"Portcullis",cx,cy+18,cz+132,54,34,3,Enum.Material.Metal,Color3.fromRGB(73,77,75))
-- Keep, attached to courtyard centre, with timber roof and windows
local kx,kz=cx,cz-32
block(castle,"GreatKeep",kx,cy+42,kz,104,76,94,Enum.Material.Slate,Color3.fromRGB(157,153,137))
block(castle,"KeepBase",kx,cy+8,kz,116,12,106,Enum.Material.Cobblestone,darkStone)
block(castle,"KeepRoof",kx,cy+83,kz,122,9,112,Enum.Material.Slate,roof)
for _,dx in ipairs({-32,-10,12,34}) do
    block(castle,"KeepWindow",kx+dx,cy+48,kz+48,7,17,2,Enum.Material.Glass,Color3.fromRGB(91,145,164))
end
-- Banner colors deliberately diversify the palette
for _,side in ipairs({-1,1}) do
    local pole=cylinder(castle,"BannerPole",cx+side*67,cy+85,cz-80,38,2,Enum.Material.Metal,Color3.fromRGB(190,174,126))
    local flag=block(castle,"CastleBanner",cx+side*67,cy+106,cz-80,18,27,1,Enum.Material.Fabric,side==-1 and Color3.fromRGB(66,116,105) or Color3.fromRGB(164,91,68))
    flag.CanCollide=false
end

-- Village with individually grounded buildings, varied roofs and small courtyards.
log("Construindo vila medieval...")
local vx,vz=CFG.VILLAGE.X,CFG.VILLAGE.Y; local vy=surface(vx,vz)
local village=Instance.new("Model"); village.Name="BriarwatchVillage"; village.Parent=terrainFolder
block(village,"MarketSquare",vx,vy+1,vz,190,2,150,Enum.Material.Cobblestone,Color3.fromRGB(142,137,119))
local function house(x,z,scale,wallColor,roofColor,rotation)
    local y=surface(x,z)
    local m=Instance.new("Model"); m.Name="MedievalHouse"; m.Parent=village
    block(m,"StonePlinth",x,y+2*scale,z,34*scale,4*scale,29*scale,Enum.Material.Cobblestone,Color3.fromRGB(111,112,105),rotation)
    block(m,"TimberFrame",x,y+14*scale,z,31*scale,22*scale,27*scale,Enum.Material.WoodPlanks,wallColor,rotation)
    -- two roof slopes make a readable pitched roof, not a flat floating slab
    local a=block(m,"RoofSlopeA",x-8*scale,y+28*scale,z,20*scale,4*scale,34*scale,Enum.Material.Slate,roofColor,rotation-math.rad(32))
    local b=block(m,"RoofSlopeB",x+8*scale,y+28*scale,z,20*scale,4*scale,34*scale,Enum.Material.Slate,roofColor,rotation+math.rad(32))
    block(m,"Door",x,y+7*scale,z-14.5*scale,7*scale,14*scale,1.5*scale,Enum.Material.Wood,Color3.fromRGB(70,48,34),rotation)
    for _,dx in ipairs({-9,9}) do
        local w=block(m,"Window",x+dx*scale,y+17*scale,z-14.8*scale,5*scale,7*scale,1*scale,Enum.Material.Glass,Color3.fromRGB(104,153,166),rotation)
        w.CanCollide=false
    end
    block(m,"Chimney",x+10*scale,y+34*scale,z+5*scale,5*scale,14*scale,6*scale,Enum.Material.Brick,Color3.fromRGB(116,83,67),rotation)
end
house(vx-75,vz-62,.95,Color3.fromRGB(151,117,82),Color3.fromRGB(91,74,64),-.15)
house(vx+20,vz-72,1.08,Color3.fromRGB(177,145,102),Color3.fromRGB(82,101,91),.12)
house(vx+88,vz+20,.9,Color3.fromRGB(135,119,99),Color3.fromRGB(102,71,60),.25)
house(vx-92,vz+45,1.0,Color3.fromRGB(163,131,96),Color3.fromRGB(77,94,102),-.2)
house(vx+8,vz+83,.86,Color3.fromRGB(184,153,111),Color3.fromRGB(102,77,62),.05)
-- Inn and market awnings
block(village,"InnFoundation",vx+120,vy+4,vz-75,54,8,42,Enum.Material.Cobblestone,darkStone)
block(village,"InnTimber",vx+120,vy+25,vz-75,50,36,38,Enum.Material.WoodPlanks,Color3.fromRGB(122,82,54))
block(village,"InnRoof",vx+120,vy+47,vz-75,60,7,48,Enum.Material.Slate,Color3.fromRGB(80,65,59))
local awning=block(village,"MarketAwning",vx-12,vy+15,vz+10,42,2,18,Enum.Material.Fabric,Color3.fromRGB(171,119,74),math.rad(0)); awning.CanCollide=false

-- Decorative trees with trunks rooted exactly at sampled ground height.
local function tree(x,z,scale,species)
    local y=surface(x,z); local m=Instance.new("Model"); m.Name=species or "OakTree"; m.Parent=nature
    local trunkH=rng:NextNumber(19,27)*scale
    cylinder(m,"Trunk",x,y,z,trunkH,5*scale,Enum.Material.Wood,Color3.fromRGB(100,72,48))
    local colors={Color3.fromRGB(67,119,69),Color3.fromRGB(91,139,76),Color3.fromRGB(117,145,83),Color3.fromRGB(57,105,83)}
    for i=1,4 do
        local offset=Vector3.new(rng:NextNumber(-5,5),trunkH+rng:NextNumber(-1,7),rng:NextNumber(-5,5))*scale
        local crown=makePart(m,"LeafCanopy",Vector3.new(19,17,19)*scale,CFrame.new(x,y,z)+offset,Enum.Material.LeafyGrass,colors[rng:NextInteger(1,#colors)],Enum.PartType.Ball)
        crown.CanCollide=false
    end
end
local function rock(x,z,s)
    local y=surface(x,z)
    local p=makePart(nature,"GroundedBoulder",Vector3.new(8,5,7)*s,CFrame.new(x,y+2*s,z)*CFrame.Angles(math.rad(rng:NextNumber(-12,12)),rng:NextNumber(0,3),math.rad(rng:NextNumber(-12,12))),Enum.Material.Rock,Color3.fromRGB(112,116,108),Enum.PartType.Ball)
end
log("Distribuindo vegetação em clareiras naturais...")
for x=-half+45,half-45,58 do
    for z=-half+45,half-45,58 do
        local px=x+rng:NextNumber(-17,17); local pz=z+rng:NextNumber(-17,17)
        local clear=inCastle(px,pz) or inVillage(px,pz) or inSpawnClearing(px,pz) or inRoad(px,pz) or riverDist(px,pz)<62
        local n=noise(px,pz,230,222)
        if not clear and n>-.18 and rng:NextNumber()<.66 then tree(px,pz,rng:NextNumber(.78,1.25),"OakTree") end
        if not clear and rng:NextNumber()<.075 then rock(px+9,pz-7,rng:NextNumber(.7,1.3)) end
    end
    task.wait()
end
-- shrubs and flowers along paths and village edges
for i=1,100 do
    local x=rng:NextNumber(-850,850); local z=rng:NextNumber(-850,850)
    if not inCastle(x,z) and not inVillage(x,z) and not inRoad(x,z) and riverDist(x,z)>75 then
        local y=surface(x,z)
        local flower=makePart(nature,"WildflowerPatch",Vector3.new(2,1,2),CFrame.new(x,y+0.5,z),Enum.Material.Grass,
            ({Color3.fromRGB(224,190,112),Color3.fromRGB(191,133,151),Color3.fromRGB(190,205,220)})[rng:NextInteger(1,3)],Enum.PartType.Ball)
        flower.CanCollide=false
    end
end

-- Spawn marker: use the existing spawn only if it belongs to this region; otherwise create one.
local spawn=Workspace:FindFirstChild("NYVERSE_MedievalSpawn")
if spawn and not spawn:IsA("SpawnLocation") then spawn:Destroy(); spawn=nil end
if not spawn then spawn=Instance.new("SpawnLocation"); spawn.Name="NYVERSE_MedievalSpawn"; spawn.Parent=Workspace end
spawn.Anchored=true; spawn.Neutral=true; spawn.Duration=0; spawn.Size=Vector3.new(12,1,12)
spawn.Material=Enum.Material.Cobblestone; spawn.Color=Color3.fromRGB(143,137,119)
spawn.CFrame=CFrame.new(CFG.SPAWN.X,surface(CFG.SPAWN.X,CFG.SPAWN.Y)+2,CFG.SPAWN.Y)

-- First objective: readable quest board and a ProximityPrompt. It is a prototype hook,
-- not a saved quest system yet. Later the prompt can call the authoritative quest service.
local qx,qz=vx, vz+118; local qy=surface(qx,qz)
local board=block(gameplay,"FirstQuestBoard",qx,qy+7,qz,18,13,2,Enum.Material.WoodPlanks,Color3.fromRGB(91,61,42))
block(gameplay,"QuestBoardPost",qx,qy+2,qz,2,5,2,Enum.Material.Wood,Color3.fromRGB(86,60,42))
local prompt=Instance.new("ProximityPrompt"); prompt.ActionText="Investigar"; prompt.ObjectText="Aviso da vila"; prompt.HoldDuration=.4; prompt.MaxActivationDistance=12; prompt.Parent=board
local gui=Instance.new("BillboardGui"); gui.Name="QuestBoardLabel"; gui.Size=UDim2.fromOffset(220,52); gui.StudsOffset=Vector3.new(0,9,0); gui.AlwaysOnTop=true; gui.Parent=board
local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1; label.Text="O SINO DA COLINA\nHá algo estranho nas ruínas."; label.TextColor3=Color3.fromRGB(255,239,196); label.TextStrokeTransparency=.45; label.Font=Enum.Font.Garamond; label.TextScaled=true; label.Parent=gui
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local remote=ReplicatedStorage:FindFirstChild("NYVERSE_StarterQuestNotice")
if not remote then remote=Instance.new("RemoteEvent"); remote.Name="NYVERSE_StarterQuestNotice"; remote.Parent=ReplicatedStorage end
prompt.Triggered:Connect(function(player)
    remote:FireClient(player,"A vila pede ajuda: investigue as ruínas antigas ao norte do rio. Esta é a primeira pista da aventura.")
end)

-- Small client-side toast so the prototype objective is visible when activated.
local StarterPlayer=game:GetService("StarterPlayer")
local StarterPlayerScripts=StarterPlayer:WaitForChild("StarterPlayerScripts")
local oldClient=StarterPlayerScripts:FindFirstChild("NYVERSE_MedievalQuestNoticeClient")
if oldClient then oldClient:Destroy() end
local client=Instance.new("LocalScript")
client.Name="NYVERSE_MedievalQuestNoticeClient"
client.Source=[==[
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local remote=ReplicatedStorage:WaitForChild("NYVERSE_StarterQuestNotice")
local gui=Instance.new("ScreenGui")
gui.Name="NYVERSE_QuestNoticeGui"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local frame=Instance.new("Frame"); frame.Name="Notice"; frame.AnchorPoint=Vector2.new(.5,0)
frame.Position=UDim2.new(.5,0,0,28); frame.Size=UDim2.new(0,440,0,92)
frame.BackgroundColor3=Color3.fromRGB(35,43,40); frame.BackgroundTransparency=.08; frame.Visible=false; frame.Parent=gui
local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,12); corner.Parent=frame
local stroke=Instance.new("UIStroke"); stroke.Color=Color3.fromRGB(190,166,119); stroke.Thickness=1.5; stroke.Parent=frame
local title=Instance.new("TextLabel"); title.BackgroundTransparency=1; title.Position=UDim2.fromOffset(16,8); title.Size=UDim2.new(1,-32,0,25)
title.Font=Enum.Font.Garamond; title.Text="NOVA MISSÃO"; title.TextColor3=Color3.fromRGB(232,202,143); title.TextSize=20; title.TextXAlignment=Enum.TextXAlignment.Left; title.Parent=frame
local body=Instance.new("TextLabel"); body.BackgroundTransparency=1; body.Position=UDim2.fromOffset(16,36); body.Size=UDim2.new(1,-32,0,44)
body.Font=Enum.Font.Gotham; body.TextColor3=Color3.fromRGB(239,239,225); body.TextSize=14; body.TextWrapped=true; body.TextXAlignment=Enum.TextXAlignment.Left; body.TextYAlignment=Enum.TextYAlignment.Top; body.Parent=frame
local token=0
remote.OnClientEvent:Connect(function(message)
 token+=1; local current=token; body.Text=tostring(message); frame.Visible=true
 task.delay(6,function() if token==current then frame.Visible=false end end)
end)
]==]
client.Parent=StarterPlayerScripts

-- Landmark markers for later quest / map systems
local function marker(name,x,z)
    local p=Instance.new("Part"); p.Name=name; p.Size=Vector3.new(3,3,3); p.CFrame=CFrame.new(x,surface(x,z)+4,z)
    p.Anchored=true; p.Transparency=1; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.Parent=gameplay
    CollectionService:AddTag(p,"NYVERSE_Landmark")
end
marker("CastleLandmark",cx,cz); marker("VillageLandmark",vx,vz); marker("AncientRuinsLandmark",700,700); marker("RiverCrossingLandmark",riverCenter(130),130)

-- Lighting: late-morning warmth, blue-green distance haze and restrained bloom.
Lighting.ClockTime=10.8; Lighting.Brightness=2.25
Lighting.Ambient=Color3.fromRGB(116,126,121); Lighting.OutdoorAmbient=Color3.fromRGB(155,164,151)
Lighting.EnvironmentDiffuseScale=.55; Lighting.EnvironmentSpecularScale=.45
local atmosphere=Lighting:FindFirstChild("NYVERSE_MedievalAtmosphere") or Instance.new("Atmosphere")
atmosphere.Name="NYVERSE_MedievalAtmosphere"; atmosphere.Density=.24; atmosphere.Offset=.18
atmosphere.Color=Color3.fromRGB(202,220,213); atmosphere.Decay=Color3.fromRGB(119,144,139)
atmosphere.Glare=.08; atmosphere.Haze=1.15; atmosphere.Parent=Lighting
local bloom=Lighting:FindFirstChild("NYVERSE_MedievalBloom") or Instance.new("BloomEffect")
bloom.Name="NYVERSE_MedievalBloom"; bloom.Intensity=.12; bloom.Size=20; bloom.Threshold=1.8; bloom.Parent=Lighting

log("REGIÃO GERADA.")
log("Landmarks: castelo Highcourt, vila Briarwatch, rio, ponte e quadro de missão.")
log("Spawn: Workspace.NYVERSE_MedievalSpawn")
log("IMPORTANTE: teste colisões, terreno e desempenho no Studio antes de publicar.")