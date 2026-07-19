-- Variables
local Game = game
local Tick = tick
local Env = getgenv()

local LoadStart = Tick()

local GetPropertyChangedSignal = Game.GetPropertyChangedSignal
local FindFirstChildOfClass = Game.FindFirstChildOfClass
local FindFirstChild = Game.FindFirstChild
local WaitForChild = Game.WaitForChild
local GetChildren = Game.GetChildren
local GetService = Game.GetService
local Destroy = Game.Destroy

local PointToWorldSpace = CFrame.new().PointToWorldSpace
local PointToObjectSpace = CFrame.new().PointToObjectSpace
local Dot = Vector3.new().Dot

local FireServer = Instance.new("RemoteEvent").FireServer
local InvokeServer = Instance.new("RemoteFunction").InvokeServer

local NewInstance = Instance.new
local NewVector3 = Vector3.new
local NewVector2 = Vector2.new
local NewCFrame = CFrame.new
local NewUDim2 = UDim2.new
local NewRGB = Color3.fromRGB

local Traceback = debug.traceback
local Wrap = coroutine.wrap

local Format = string.format
local Lower = string.lower
local StringFind = string.find
local Gsub = string.gsub
local Char = string.char
local Rep = string.rep

local Insert = table.insert
local Remove = table.remove
local Unpack = table.unpack
local Concat = table.concat
local Create = table.create
local Clear = table.clear
local Sort = table.sort
local Move = table.move

local Delay = task.delay
local Wait = task.wait

local Random = math.random
local Floor = math.floor
local Clamp = math.clamp
local Atan2 = math.atan2
local Atan = math.atan
local Acos = math.acos
local Sqrt = math.sqrt
local Huge = math.huge
local Exp = math.exp
local Cos = math.cos
local Sin = math.sin
local Max = math.max
local Min = math.min
local Abs = math.abs
local Rad = math.rad
local Tan = math.tan
local Deg = math.deg
local Pi = math.pi

local Infinite = 1 / 0
local ToDeg = 180 / Pi
local ToRad = Pi / 180
local TwoPi = Pi * 2

GetService(Game, "NetworkClient"):SetOutgoingKBPSLimit(0)
local ReplicatedStorage = GetService(Game, "ReplicatedStorage")
local UserInputService = GetService(Game, "UserInputService")
local RunService = GetService(Game, "RunService")
local Workspace = GetService(Game, "Workspace")
local Lighting = GetService(Game, "Lighting")
local Players = GetService(Game, "Players")
local Stats = GetService(Game, "Stats")

local RenderStepped = RunService.RenderStepped
local Stepped = RunService.Stepped

local CurrentCamera = Workspace.CurrentCamera
local ScreenSize = CurrentCamera.ViewportSize
local ScreenSizeX = ScreenSize.X
local ScreenSizeY = ScreenSize.Y
local Raycast = Workspace.Raycast

local LocalPlayer = Players.LocalPlayer
local PlayerAdded = Players.PlayerAdded
local PlayerRemoved = Players.PlayerRemoving

local PingStat = Stats.PerformanceStats.Ping
local GetValue = PingStat.GetValue
local Ping = 0

Stepped:Connect(function()
    Ping = GetValue(PingStat) / 1000
end)


-- Libraries
local Menu, Flags = loadstring(readfile("Skeet/Menu.lua"))():Load({
    CheatName  = "Skeet",
    CheatGame  = "Criminality",
    CheatUser  = "???",
    Parent     = gethui(),
    ZIndex     = 1000,

    Window = {
        Position    = NewUDim2(0.5, 0, 0.5, 0),
        Size        = NewUDim2(0, 660, 0, 560),

        Tabs = {
            {"Rage"},
            {"AA"},
            {"Legit"},
            {"Visuals"},
            {"Misc"},
            {"Skins"},
            {"Players"},
            {"Config", Open = true}
        }
    },

    Theme = {
        ["Accent"] = NewRGB(150, 200, 60),
        ["Risky"] = NewRGB(182, 182, 101)
    }
}) Menu:CreateNotification({Text = "initializing...", LifeTime = 5, Priority = 100})

local Draw = Menu.Draw

local Camera      = {}
local Mathematics = {}

local LInfo     = {}
local Info      = {}
local Fonts     = {}

local Legit    = {Loaded = false}
local Esp      = {Loaded = false}
local Visuals  = {Loaded = false}

local BodyPartNames, BodyPartList, BodyPartSizes = {
    "Head",
    "Torso",
    "Right Arm",
    "Left Arm",
    "Right Leg",
    "Left Leg"
}, {
    ["Head"] = true,
    ["Torso"] = true,
    ["Right Arm"] = true,
    ["Left Arm"] = true,
    ["Right Leg"] = true,
    ["Left Leg"] = true
}, {
    ["Head"] = NewVector3(2, 1, 1),
    ["Torso"] = NewVector3(2, 2, 1),
    ["Left Arm"] = NewVector3(1, 2, 1),
    ["Right Arm"] = NewVector3(1, 2, 1),
    ["Left Leg"] = NewVector3(1, 2, 1),
    ["Right Leg"] = NewVector3(1, 2, 1)
}

local SkeletonJoints, SkeletonOffsetsA, SkeletonOffsetsB = {
    { "Head", "Torso" },
    { "Torso", "Left Arm" },
    { "Torso", "Right Arm" },
    { "Torso", "Left Leg" },
    { "Torso", "Right Leg" },
    { "Left Arm", "Left Arm" },
    { "Right Arm", "Right Arm" },
    { "Left Leg", "Left Leg" },
    { "Right Leg", "Right Leg" }
}, {
	[1] = NewVector3(0, 0, 0),
	[2] = NewVector3(0, 0.5, 0),
	[3] = NewVector3(0, 0.5, 0),
	[4] = NewVector3(0, -0.5, 0),
	[5] = NewVector3(0, -0.5, 0),
	[6] = NewVector3(0, 0.5, 0),
	[7] = NewVector3(0, 0.5, 0),
	[8] = NewVector3(0, 0.5, 0),
	[9] = NewVector3(0, 0.5, 0)
}, {
	[1] = NewVector3(0, -0.5, 0),
	[2] = NewVector3(0, 0.5, 0),
	[3] = NewVector3(0, 0.5, 0),
	[4] = NewVector3(0, 0.5, 0),
	[5] = NewVector3(0, 0.5, 0),
	[6] = NewVector3(0, -0.5, 0),
	[7] = NewVector3(0, -0.5, 0),
	[8] = NewVector3(0, -0.5, 0),
	[9] = NewVector3(0, -0.5, 0)
}

local ForceFieldAnimations = {
    ["Off"] = "rbxassetid://0",
    ["Web"] = "rbxassetid://301464986",
    ["Webbed"] = "rbxassetid://2179243880",
    ["Scanning"] = "rbxassetid://5843010904",
	["Pixelated"] = "rbxassetid://140652787",
    ["Swirl"] = "rbxassetid://8133639623",
    ["Checkerboard"] = "rbxassetid://5790215150",
    ["Christmas"] = "rbxassetid://6853532738",
    ["Player"] = "rbxassetid://4494641460",
    ["Shield"] = "rbxassetid://361073795",
    ["Dots"] = "rbxassetid://5830615971",
    ["Bubbles"] = "rbxassetid://1461576423",
    ["Matrix"] = "rbxassetid://10713189068",
    ["Honeycomb"] = "rbxassetid://179898251",
    ["Groove"] = "rbxassetid://10785404176",
    ["Cloud"] = "rbxassetid://5176277457",
    ["Sky"] = "rbxassetid://1494603972",
    ["Smudge"] = "rbxassetid://6096634060",
    ["Scrapes"] = "rbxassetid://6248583558",
    ["Galaxy"] = "rbxassetid://1120738433",
    ["Galaxies"] = "rbxassetid://5101923607",
    ["Stars"] = "rbxassetid://598201818",
    ["Rainbow"] = "rbxassetid://10037165803",
    ["Wires"] = "rbxassetid://14127933",
    ["Camo"] = "rbxassetid://3280937154",
    ["Hexagon"] = "rbxassetid://6175083785",
    ["Particles"] = "rbxassetid://1133822388",
    ["Triangular"] = "rbxassetid://4504368932",
    ["Wall"] = "rbxassetid://4271279"
}

-- Debug
local function SafeWaitForChild(Parent, Timeout, Name)
    if not Parent then
        Menu:CreateNotification({Text = Format("[FATAL] %s's parent missing!\nreport this to syberia;\n%s", Name, Traceback()), LifeTime = 9e9, Color = NewRGB(255, 0, 0)})
        return nil
    end

    local Object = WaitForChild(Parent, Name, Timeout)

    if Object then
        return Object
    end

    Menu:CreateNotification({Text = Format("[FATAL] %s missing!\nreport this to syberia;\n%s", Name, Traceback()), LifeTime = 9e9, Color = NewRGB(255, 0, 0)})

    return nil
end

local function SafeWaitHierarchy(Parent, Timeout, ...)
    local Names = {...}

    for i = 1, #Names do
        Parent = SafeWaitForChild(Parent, Timeout, Names[i])

        if not Parent then
            return nil
        end
    end

    return Parent
end

local function GetTableIndexes(Table)
    local Indexes = {}
    local IndexesIndex = 0

    for Index, _ in next, Table do
        IndexesIndex += 1
        Indexes[IndexesIndex] = Index
    end

    return Indexes, IndexesIndex
end

-- Loading
local Map = SafeWaitForChild(Workspace, 60, "Map")
local CharactersFolder = SafeWaitForChild(Workspace, 60, "Characters")

local Shops = SafeWaitForChild(Map, 60, "Shopz")

local Effects = SafeWaitHierarchy(ReplicatedStorage, 60, "NewModules", "Client", "Services", "Effects")
local ShootModule = SafeWaitForChild(Effects, 60, "Shoot")
local PhysicsModule = SafeWaitHierarchy(ReplicatedStorage, 60, "NewModules", "Shared", "Services", "Spring")

local Events = SafeWaitForChild(ReplicatedStorage, 60, "Events")
local ShootRemote = SafeWaitForChild(Events, 60, "GNX_S")
local HitRemote = SafeWaitForChild(Events, 60, "ZFKLF__H")
local ReloadRemote = SafeWaitForChild(Events, 60, "GNX_R")


-- Checks
if not Map then return end
if not Effects then return end
if not ShootModule then return end
if not PhysicsModule then return end

if not Events then return end
if not ShootRemote then return end
if not HitRemote then return end
if not ReloadRemote then return end

ShootModule = require(ShootModule)
PhysicsModule = require(PhysicsModule)


-- Fonts
do
    Fonts[1] = {
        [1] = Menu:ImportFont("Minecraft", "https://github.com/exliation1337/Fonts/raw/refs/heads/main/Minecraft.ttf", 400, Enum.FontWeight.Regular, Enum.FontStyle.Normal),
        [2] = 10
    }

    Fonts[2] = {
        [1] = Menu:ImportFont("Pixel", "https://github.com/exliation1337/Fonts/raw/refs/heads/main/Pixel.ttf", 400, Enum.FontWeight.Regular, Enum.FontStyle.Normal),
        [2] = 9
    }
end


-- Camera
do
    local FrustumXDiv, FrustumYDiv
    local HalfScreenX, HalfScreenY
    local FrustumX, FrustumY

    Camera.UpdateSize = function()
        ScreenSize = CurrentCamera.ViewportSize
        ScreenSizeX, ScreenSizeY = ScreenSize.X, ScreenSize.Y
        HalfScreenX, HalfScreenY = ScreenSizeX / 2, ScreenSizeY / 2

        FrustumXDiv = ScreenSizeX / (FrustumX * 2)
        FrustumYDiv = ScreenSizeY / (FrustumY * 2)
    end

    Camera.UpdateFOV = function()
        FrustumY = Tan(CurrentCamera.FieldOfView * ToRad / 2)
        FrustumX = ScreenSizeX / ScreenSizeY * FrustumY

        FrustumXDiv = ScreenSizeX / (FrustumX * 2)
        FrustumYDiv = ScreenSizeY / (FrustumY * 2)
    end

    Camera.WorldToViewportPoint = function(Position, CheckScreen)
        local Projected = PointToObjectSpace(CurrentCamera.CFrame, Position)

        local Z = -Projected.Z

        local PositionX = HalfScreenX + Projected.X / Z * FrustumXDiv
        local PositionY = HalfScreenY - Projected.Y / Z * FrustumYDiv

        local OnScreen = CheckScreen and Z > 0 and PositionX >= 0 and PositionX <= ScreenSizeX and PositionY >= 0 and PositionY <= ScreenSizeY
        
        return NewVector3(PositionX, PositionY, Z), OnScreen
    end

    GetPropertyChangedSignal(CurrentCamera, "FieldOfView"):Connect(Camera.UpdateFOV)
    GetPropertyChangedSignal(CurrentCamera, "ViewportSize"):Connect(Camera.UpdateSize)

    Camera.UpdateFOV()
    Camera.UpdateSize()
end


-- Mathematics
do
    Mathematics.SolveBulletDrop = function(Origin, Acceleration, Goal, Velocity)
        local Direction = Goal - Origin
        local Time = Direction.Magnitude / Velocity
        local HalfAcceleration = Acceleration / 2

        local PreviousTime
        local Change = Huge
        local Iterations = 0

        while Change > 0.00001 and Iterations < 100 do
            Iterations += 1
            PreviousTime = Time
            Time = (Direction - HalfAcceleration * Time ^ 2).Magnitude / Velocity
            Change = Abs(Time - PreviousTime)
        end

        return Origin + Direction - HalfAcceleration * Time ^ 2, Time
    end

    Mathematics.SolvePrediction = function(Origin, PartPosition, PartVelocity, Velocity)
	    return PartPosition + NewVector3(PartVelocity.X, 0, PartVelocity.Z) * ((Origin - PartPosition).Magnitude / Velocity + Ping / 2)
    end

    Mathematics.ResolveGrenadeVelocity = function(Origin, Goal, GrenadeVelocity, GrenadeGravity)
        local Displacement = Goal - Origin
        local Horizontal = NewVector3(Displacement.X, 0, Displacement.Z)
        local HorizontalDist = Horizontal.Magnitude

        local Discriminant = GrenadeVelocity ^ 4 - GrenadeGravity * (GrenadeGravity * HorizontalDist ^ 2 + 2 * Displacement.Y * GrenadeVelocity ^ 2)
        if Discriminant < 0 then
            return
        end

        local Theta = Atan((GrenadeVelocity ^ 2 + Sqrt(Discriminant)) / (GrenadeGravity * HorizontalDist))

        return Horizontal.Unit * (GrenadeVelocity * Cos(Theta)) + NewVector3(0, GrenadeVelocity * Sin(Theta), 0)
    end
end


-- Local Info
do
    LInfo.OnSpawn = function(Character)
        LInfo.Character = Character
        LInfo.Humanoid = WaitForChild(Character, "Humanoid", Infinite)
        LInfo.RootPart = WaitForChild(Character, "HumanoidRootPart", Infinite)

        Character.ChildAdded:Connect(function(Child)
            if Child.ClassName == "Tool" then
                local Config = FindFirstChild(Child, "Config")

                if not Config then
                    return
                end

                Config = require(Config)

                if not Config.BulletSettings then
                    return
                end

                local ChildName = Child.Name

                LInfo.Weapon = Child
                LInfo.WeaponConfig = Config
                LInfo.WeaponVelocity = Config.BulletSettings.Velocity * 1.5
                LInfo.WeaponAcceleration = Config.BulletSettings.Acceleration

                Legit.WeaponFlags = Flags[Legit.WeaponIndexes[ChildName]]
            end
        end)

        Character.ChildRemoved:Connect(function(Child)
            if Child == LInfo.Weapon then
                LInfo.Weapon = nil
                LInfo.WeaponConfig = nil
                LInfo.WeaponVelocity = nil
                LInfo.WeaponAcceleration = nil

                Legit.WeaponFlags = nil
            end
        end)
    end

    if LocalPlayer.Character then
        LInfo.OnSpawn(LocalPlayer.Character)
    end

    LocalPlayer.CharacterAdded:Connect(LInfo.OnSpawn)
end


-- Initialize
do
    local LoadEnd = Tick()
    local LoadTime = LoadEnd - LoadStart

    Menu:CreateNotification({Text = "loaded in " .. tostring(Floor(LoadTime * 1000 + 0.5) / 1000) .. "s!", LifeTime = 15})
    Menu:CreateNotification({Text = "press HOME, DELETE or BACKQUOTE\nto open the menu!", LifeTime = 15})

    if LInfo.Character then
        Menu:CreateNotification({Text = "please avoid running the cheat when spawned\nrun it on the loading screen", LifeTime = 15})
    end
end
