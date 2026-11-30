--[[
WindUI Multi-Tab Script Hub
Tabs: Main, Player, ESP, Visual, Bots, Fun, Animation, Settings
Note: Designed for Roblox Luau executor environments. External script URLs and
Discord invite URLs are configured cleanly in HubConfig so you can update them easily.
]]
​local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
​local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()
​--// Configuration
local HubConfig = {
Title = "WindUI Hub",
DiscordInvite = "https://discord.gg/your-invite",
DiscordAppId = "0000000000000000",
ScriptURLs = {
InfiniteYield = "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source",
DexExplorer = "https://raw.githubusercontent.com/infyiff/backup/main/dex.lua",
SimpleSpy = "https://raw.githubusercontent.com/exxtremestuffs/SimpleSpySource/master/SimpleSpy.lua",
CmdX = "https://raw.githubusercontent.com/CMD-X/CMD-X/master/Source",
FatesAdmin = "https://raw.githubusercontent.com/fatesc/fates-admin/main/main.lua",
NamelessAdmin = "https://raw.githubusercontent.com/FilteringEnabled/NamelessAdmin/main/Source",
},
AnimationPacks = {
["Default / Cartoony"] = {
idle1 = "rbxassetid://507766666",
idle2 = "rbxassetid://507766951",
walk = "rbxassetid://507777826",
run = "rbxassetid://507767714",
jump = "rbxassetid://507765000",
fall = "rbxassetid://507767968",
climb = "rbxassetid://507765644",
swim = "rbxassetid://507784897",
},
["Ninja"] = {
idle1 = "rbxassetid://656117400",
idle2 = "rbxassetid://656118341",
walk = "rbxassetid://656121766",
run = "rbxassetid://656118852",
jump = "rbxassetid://656117878",
fall = "rbxassetid://656115606",
climb = "rbxassetid://656114359",
swim = "rbxassetid://656119721",
},
["Mage"] = {
idle1 = "rbxassetid://707742142",
idle2 = "rbxassetid://707855907",
walk = "rbxassetid://707897309",
run = "rbxassetid://707861613",
jump = "rbxassetid://707853694",
fall = "rbxassetid://707829716",
climb = "rbxassetid://707726092",
swim = "rbxassetid://707876443",
},
["Stylish"] = {
idle1 = "rbxassetid://616136790",
idle2 = "rbxassetid://616138447",
walk = "rbxassetid://616146177",
run = "rbxassetid://616140816",
jump = "rbxassetid://616139451",
fall = "rbxassetid://616134815",
climb = "rbxassetid://616133594",
swim = "rbxassetid://616143378",
},
},
}
​--// Load WindUI
local WindUI
do
local ok, result = pcall(function()
return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
end)
if ok and result then
WindUI = result
else
warn("[WindUI Hub] Failed to load WindUI library:", result)
return
end
end
​--// State & Cleanup Registry
local State = {
Unloaded = false,
Connections = {},
Instances = {},
SavedWaypoints = {
["Origin"] = Vector3.new(0, 10, 0),
},
​-- Player
WalkSpeedValue = 16,
WalkSpeedEnabled = false,
JumpPowerValue = 50,
JumpPowerEnabled = false,
HipHeightValue = 2,
HipHeightEnabled = false,
GravityValue = workspace.Gravity,
InfiniteJump = false,
Noclip = false,
FlyEnabled = false,
FlySpeed = 60,
SprintEnabled = false,
SprintSpeed = 32,
ClickTeleportEnabled = false,
ClickTeleportRequireCtrl = false,
TweenSpeed = 80,
CustomCoords = Vector3.new(0, 10, 0),
SelectedWaypoint = "Origin",
UpStuds = 25,
AntiAFK = false,
AntiFling = false,
AntiVoid = false,
LastSafeCFrame = nil,
GodMode = false,
HealthRegen = false,
Ghost = false,
Anchored = false,
SpinEnabled = false,
SpinSpeed = 12,
SelectedPlayerName = "",
SpectatingPlayer = nil,
FollowSelectedPlayer = false,
​-- ESP
PlayerESP = false,
ESPPlayerNames = false,
NPCESP = false,
ESPNPCNames = false,
ESPColor = Color3.fromRGB(0, 200, 255),
HideOtherPlayers = false,
​-- Visual
AntiLag = false,
NoFog = false,
Fullbright = false,
Shaders = false,
XRayWorld = false,
RemoveSkybox = false,
ClockTime = Lighting.ClockTime,
FOV = Camera and Camera.FieldOfView or 70,
MaxZoom = LocalPlayer.CameraMaxZoomDistance,
FreecamEnabled = false,
FreecamSpeed = 50,
​-- Bots
SelectedNPCName = "",
ControlNPC = false,
ViewNPC = false,
SelectedTemplateName = "",
BotSpeed = 20,
BotTask = "Follow You",
BotTaskActive = false,
BecomeNPC = false,
​-- Fun
RainbowCharacter = false,
FootParticleType = "Sparkles",
FootParticlesEnabled = false,
MotionTrailEnabled = false,
NeonAuraEnabled = false,
AuraColor = Color3.fromRGB(130, 90, 255),
MusicId = "",
MusicVolume = 0.5,
​-- Animation
SelectedAnimPack = "Default / Cartoony",
AnimSpeed = 1,
OriginalAnimations = nil,
​-- Settings
UIScale = 1,
ToggleKey = Enum.KeyCode.RightShift,
Theme = "Dark",
}
​local function TrackConnection(conn)
table.insert(State.Connections, conn)
return conn
end
​local function TrackInstance(inst)
table.insert(State.Instances, inst)
return inst
end
​local function Notify(title, content, duration)
if State.Unloaded or not WindUI then
return
end
pcall(function()
WindUI:Notify({
Title = title or "WindUI Hub",
Content = content or "",
Duration = duration or 4,
})
end)
end
​local function CopyToClipboard(text)
local copyFn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
if copyFn then
pcall(copyFn, tostring(text))
return true
end
return false
end
​local function GetCharacter()
return LocalPlayer.Character
end
​local function GetHumanoid(char)
char = char or GetCharacter()
return char and char:FindFirstChildOfClass("Humanoid")
end
​local function GetRootPart(char)
char = char or GetCharacter()
if not char then
return nil
end
return char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
end
​local function RunExternalScript(name, url)
if not url or url == "" then
Notify(name, "No URL configured for " .. name .. ".", 3)
return
end
task.spawn(function()
Notify(name, "Loading " .. name .. "...", 2.5)
local ok, err = pcall(function()
local source = game:HttpGet(url)
local fn = loadstring(source)
if not fn then
error("loadstring returned nil")
end
fn()
end)
if ok then
Notify(name, name .. " executed successfully.", 3)
else
Notify(name, "Failed to load " .. name .. ": " .. tostring(err), 4)
end
end)
end
​--// Create WindUI Window
local Window = WindUI:CreateWindow({
Title = "Boost Hub",
Icon = "rocket",
Author = "v 1.2.0",
Folder = "Boost_Hub_Config",
Size = UDim2.fromOffset(580, 460),
Theme = "Dark",
HideSearchBar = false
})
​local function ApplyUIScale(scale)
State.UIScale = scale
pcall(function()
local gui = Window.ScreenGui or Window.Instance
if gui and gui:IsA("Instance") then
local uiScale = gui:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
uiScale.Scale = scale
uiScale.Parent = gui
end
end)
end
​--// Tabs
local Tabs = {
Main = Window:Tab({ Title = "Main", Icon = "home" }),
Player = Window:Tab({ Title = "Player", Icon = "user" }),
ESP = Window:Tab({ Title = "ESP", Icon = "eye" }),
Visual = Window:Tab({ Title = "Visual", Icon = "sun" }),
Bots = Window:Tab({ Title = "Bots", Icon = "bot" }),
Fun = Window:Tab({ Title = "Fun", Icon = "smile" }),
Animation = Window:Tab({ Title = "Animation", Icon = "activity" }),
Settings = Window:Tab({ Title = "Settings", Icon = "settings" }),
}
​--====================================================================
-- 1. MAIN TAB
--====================================================================
do
local ScriptsSection = Tabs.Main:Section({ Title = "Script Launchers", Opened = true })
​ScriptsSection:Button({
Title = "Infinite Yield",
Desc = "Fetches and runs Infinite Yield in a background thread.",
Callback = function()
RunExternalScript("Infinite Yield", HubConfig.ScriptURLs.InfiniteYield)
end,
})
​ScriptsSection:Button({
Title = "Dex Explorer",
Desc = "Downloads and launches Dex Explorer for live hierarchy inspection.",
Callback = function()
RunExternalScript("Dex Explorer", HubConfig.ScriptURLs.DexExplorer)
end,
})
​ScriptsSection:Button({
Title = "SimpleSpy",
Desc = "Loads SimpleSpy to monitor RemoteEvent and RemoteFunction calls.",
Callback = function()
RunExternalScript("SimpleSpy", HubConfig.ScriptURLs.SimpleSpy)
end,
})
​ScriptsSection:Button({
Title = "CMD-X",
Desc = "Fetches and runs CMD-X asynchronously.",
Callback = function()
RunExternalScript("CMD-X", HubConfig.ScriptURLs.CmdX)
end,
})
​ScriptsSection:Button({
Title = "Fates Admin",
Desc = "Loads Fates Admin in a separate thread.",
Callback = function()
RunExternalScript("Fates Admin", HubConfig.ScriptURLs.FatesAdmin)
end,
})
​ScriptsSection:Button({
Title = "Nameless Admin",
Desc = "Fetches and executes Nameless Admin from its repository.",
Callback = function()
RunExternalScript("Nameless Admin", HubConfig.ScriptURLs.NamelessAdmin)
end,
})
​local ServerSection = Tabs.Main:Section({ Title = "Server & Utilities", Opened = true })
​ServerSection:Button({
Title = "Rejoin",
Desc = "Rejoins current server when multiple players are present, or rejoins place if alone.",
Callback = function()
task.spawn(function()
Notify("Rejoin", "Rejoining server...", 3)
local playerCount = #Players:GetPlayers()
local ok, err = pcall(function()
if playerCount > 1 and game.JobId and game.JobId ~= "" then
TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
else
TeleportService:Teleport(game.PlaceId, LocalPlayer)
end
end)
if not ok then
Notify("Rejoin Failed", tostring(err), 4)
end
end)
end,
})
​ServerSection:Button({
Title = "Small Server Hop",
Desc = "Queries public servers in ascending order and hops to the lowest-population open server.",
Callback = function()
task.spawn(function()
Notify("Server Hop", "Searching for lowest-population server...", 3)
local cursor = ""
local bestServer = nil
local lowestCount = math.huge
​for _ = 1, 8 do
local url = string.format(
"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s",
game.PlaceId,
cursor ~= "" and ("&cursor=" .. HttpService:UrlEncode(cursor)) or ""
)
​local ok, raw = pcall(function()
return game:HttpGet(url)
end)
if not ok or not raw then
break
end
​local decodedOk, data = pcall(function()
return HttpService:JSONDecode(raw)
end)
if not decodedOk or type(data) ~= "table" or type(data.data) ~= "table" then
break
end
​for _, srv in ipairs(data.data) do
local id = tostring(srv.id or "")
local playing = tonumber(srv.playing) or 0
local maxPlayers = tonumber(srv.maxPlayers) or 0
if id ~= "" and id ~= tostring(game.JobId) and playing > 0 and playing < maxPlayers then
if playing < lowestCount then
lowestCount = playing
bestServer = id
end
end
end
​if bestServer or not data.nextPageCursor or data.nextPageCursor == "" then
break
end
cursor = tostring(data.nextPageCursor)
end
​if bestServer then
Notify("Server Hop", "Teleporting to server (" .. tostring(lowestCount) .. " players)...", 3)
pcall(function()
TeleportService:TeleportToPlaceInstance(game.PlaceId, bestServer, LocalPlayer)
end)
else
Notify("Server Hop", "No smaller open server found right now.", 3.5)
end
end)
end,
})
​ServerSection:Button({
Title = "Server Info",
Desc = "Shows PlaceId, PlaceVersion, and active player count.",
Callback = function()
local info = string.format(
"PlaceId: %s | PlaceVersion: %s | Players: %d/%d",
tostring(game.PlaceId),
tostring(game.PlaceVersion),
#Players:GetPlayers(),
Players.MaxPlayers
)
Notify("Server Info", info, 5)
end,
})
​ServerSection:Button({
Title = "Copy Place ID",
Desc = "Copies the current game's PlaceId to your clipboard.",
Callback = function()
if CopyToClipboard(game.PlaceId) then
Notify("Clipboard", "Copied Place ID: " .. tostring(game.PlaceId), 3)
else
Notify("Clipboard", "Clipboard function not supported by executor.", 3)
end
end,
})
​ServerSection:Button({
Title = "Copy Job ID",
Desc = "Copies the current server's JobId to your clipboard.",
Callback = function()
local jobId = tostring(game.JobId)
if CopyToClipboard(jobId) then
Notify("Clipboard", "Copied Job ID: " .. jobId, 3)
else
Notify("Clipboard", "Clipboard function not supported by executor.", 3)
end
end,
})
end
​--====================================================================
-- 2. PLAYER TAB
--====================================================================
local FlyBodyVelocity, FlyBodyGyro
local SpinBodyAngularVelocity
local BotFolder = Instance.new("Folder")
BotFolder.Name = "WindUI_Bots"
BotFolder.Parent = workspace
TrackInstance(BotFolder)
​local function GetBaseplateCenter()
for _, obj in ipairs(workspace:GetDescendants()) do
if obj:IsA("BasePart") then
local lower = string.lower(obj.Name)
if lower == "baseplate" or string.find(lower, "baseplate", 1, true) then
return Vector3.new(obj.Position.X, obj.Position.Y + (obj.Size.Y * 0.5) + 3, obj.Position.Z)
end
end
end
return Vector3.new(0, 10, 0)
end
​local function GetSpawnPosition()
for _, obj in ipairs(workspace:GetDescendants()) do
if obj:IsA("SpawnLocation") then
return obj.Position + Vector3.new(0, (obj.Size.Y * 0.5) + 3, 0)
end
end
return GetBaseplateCenter()
end
​local function SmoothMoveToPosition(targetPos)
local root = GetRootPart()
if not root then
return
end
local targetCFrame = CFrame.new(targetPos)
local dist = (root.Position - targetPos).Magnitude
local speed = math.max(State.TweenSpeed, 10)
local duration = math.clamp(dist / speed, 0.05, 4)
​local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
CFrame = targetCFrame,
})
tween:Play()
end
​local function SetCharacterGhost(enabled)
local char = GetCharacter()
if not char then
return
end
for _, part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
part.LocalTransparencyModifier = enabled and 0.65 or 0
end
end
end
​local function SetCharacterAnchored(anchored)
local root = GetRootPart()
if root then
root.Anchored = anchored
end
end
​local function StopFly()
if FlyBodyVelocity then
FlyBodyVelocity:Destroy()
FlyBodyVelocity = nil
end
if FlyBodyGyro then
FlyBodyGyro:Destroy()
FlyBodyGyro = nil
end
local hum = GetHumanoid()
if hum then
hum.PlatformStand = false
end
end
​local function StartFly()
StopFly()
local root = GetRootPart()
local hum = GetHumanoid()
if not root or not hum then
return
end
hum.PlatformStand = true
​FlyBodyVelocity = Instance.new("BodyVelocity")
FlyBodyVelocity.Name = "WindUIFlyVelocity"
FlyBodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
FlyBodyVelocity.Velocity = Vector3.zero
FlyBodyVelocity.Parent = root
​FlyBodyGyro = Instance.new("BodyGyro")
FlyBodyGyro.Name = "WindUIFlyGyro"
FlyBodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
FlyBodyGyro.P = 1e4
FlyBodyGyro.CFrame = Camera.CFrame
FlyBodyGyro.Parent = root
end
​local function StopSpin()
if SpinBodyAngularVelocity then
SpinBodyAngularVelocity:Destroy()
SpinBodyAngularVelocity = nil
end
end
​local function StartSpin()
StopSpin()
local root = GetRootPart()
if not root then
return
end
SpinBodyAngularVelocity = Instance.new("BodyAngularVelocity")
SpinBodyAngularVelocity.Name = "WindUISpin"
SpinBodyAngularVelocity.MaxTorque = Vector3.new(0, math.huge, 0)
SpinBodyAngularVelocity.AngularVelocity = Vector3.new(0, State.SpinSpeed, 0)
SpinBodyAngularVelocity.Parent = root
end
​local function FindPlayerByPartialName(query)
if not query or query == "" then
return nil
end
local q = string.lower(query)
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer then
if string.find(string.lower(plr.Name), q, 1, true)
or string.find(string.lower(plr.DisplayName), q, 1, true) then
return plr
end
end
end
return nil
end
​local function GetPlayerNamesList(includeSelf)
local list = {}
for _, plr in ipairs(Players:GetPlayers()) do
if includeSelf or plr ~= LocalPlayer then
table.insert(list, plr.Name)
end
end
table.sort(list)
return list
end
​do
local MoveSection = Tabs.Player:Section({ Title = "Movement & Physics", Opened = true })
​MoveSection:Slider({
Title = "WalkSpeed",
Desc = "Target walking speed (16 - 300).",
Min = 16,
Max = 300,
Default = 16,
Callback = function(val)
State.WalkSpeedValue = val
if State.WalkSpeedEnabled and not State.SprintEnabled then
local hum = GetHumanoid()
if hum then
hum.WalkSpeed = val
end
end
end,
})
​MoveSection:Toggle({
Title = "Enable WalkSpeed",
Desc = "Continuously enforces WalkSpeed while enabled.",
Default = false,
Callback = function(val)
State.WalkSpeedEnabled = val
local hum = GetHumanoid()
if hum then
hum.WalkSpeed = val and State.WalkSpeedValue or 16
end
end,
})
​MoveSection:Slider({
Title = "JumpPower",
Desc = "Target jump power (50 - 400).",
Min = 50,
Max = 400,
Default = 50,
Callback = function(val)
State.JumpPowerValue = val
if State.JumpPowerEnabled then
local hum = GetHumanoid()
if hum then
hum.UseJumpPower = true
hum.JumpPower = val
end
end
end,
})
​MoveSection:Toggle({
Title = "Enable JumpPower",
Desc = "Applies JumpPower with UseJumpPower enabled.",
Default = false,
Callback = function(val)
State.JumpPowerEnabled = val
local hum = GetHumanoid()
if hum then
hum.UseJumpPower = val
hum.JumpPower = val and State.JumpPowerValue or 50
end
end,
})
​MoveSection:Slider({
Title = "Hip Height (R15)",
Desc = "Adjusts R15 character HipHeight (0 - 10).",
Min = 0,
Max = 10,
Default = 2,
Callback = function(val)
State.HipHeightValue = val
State.HipHeightEnabled = true
local hum = GetHumanoid()
if hum and hum.RigType == Enum.HumanoidRigType.R15 then
hum.HipHeight = val
end
end,
})
​MoveSection:Slider({
Title = "Gravity",
Desc = "Adjusts workspace gravity (0 - 400).",
Min = 0,
Max = 400,
Default = math.clamp(workspace.Gravity, 0, 400),
Callback = function(val)
State.GravityValue = val
workspace.Gravity = val
end,
})
​MoveSection:Toggle({
Title = "Infinite Jump",
Desc = "Allows mid-air jumping on demand.",
Default = false,
Callback = function(val)
State.InfiniteJump = val
end,
})
​MoveSection:Toggle({
Title = "Noclip",
Desc = "Disables collisions on character BaseParts each Stepped frame.",
Default = false,
Callback = function(val)
State.Noclip = val
end,
})
​MoveSection:Toggle({
Title = "Fly",
Desc = "Directional flight with Space (up) and LeftControl (down).",
Default = false,
Callback = function(val)
State.FlyEnabled = val
if val then
StartFly()
else
StopFly()
end
end,
})
​MoveSection:Slider({
Title = "Fly Speed",
Desc = "Flight speed (10 - 300).",
Min = 10,
Max = 300,
Default = 60,
Callback = function(val)
State.FlySpeed = val
end,
})
​MoveSection:Toggle({
Title = "Sprint (Hold LeftShift)",
Desc = "Boosts speed while holding LeftShift.",
Default = false,
Callback = function(val)
State.SprintEnabled = val
if not val then
local hum = GetHumanoid()
if hum then
hum.WalkSpeed = State.WalkSpeedEnabled and State.WalkSpeedValue or 16
end
end
end,
})
​MoveSection:Slider({
Title = "Sprint Speed",
Desc = "Speed while holding LeftShift.",
Min = 16,
Max = 300,
Default = 32,
Callback = function(val)
State.SprintSpeed = val
end,
})
​local TpSection = Tabs.Player:Section({ Title = "Teleportation & Waypoints", Opened = false })
​TpSection:Toggle({
Title = "Click Teleport",
Desc = "Smoothly tweens character toward cursor position on click.",
Default = false,
Callback = function(val)
State.ClickTeleportEnabled = val
end,
})
​TpSection:Toggle({
Title = "Require LeftControl for Click TP",
Desc = "Only click-teleport while holding LeftControl.",
Default = false,
Callback = function(val)
State.ClickTeleportRequireCtrl = val
end,
})
​TpSection:Slider({
Title = "Tween Speed",
Desc = "Studs per second for smooth teleports.",
Min = 15,
Max = 300,
Default = 80,
Callback = function(val)
State.TweenSpeed = val
end,
})
​TpSection:Input({
Title = "Coordinates (X, Y, Z)",
Desc = "Example: 0, 25, 0",
Default = "0, 10, 0",
Placeholder = "X, Y, Z",
Callback = function(text)
local x, y, z = string.match(text or "", "^%s*([%-%.%d]+)%s*,%s*([%-%.%d]+)%s*,%s*([%-%.%d]+)%s*$")
if x and y and z then
State.CustomCoords = Vector3.new(tonumber(x), tonumber(y), tonumber(z))
end
end,
})
​TpSection:Button({
Title = "Teleport to Coordinates",
Desc = "Smoothly moves character to entered X, Y, Z.",
Callback = function()
SmoothMoveToPosition(State.CustomCoords)
end,
})
​local waypointDropdown = TpSection:Dropdown({
Title = "Saved Waypoints",
Values = { "Origin" },
Default = "Origin",
Callback = function(val)
State.SelectedWaypoint = val
end,
})
​local newWaypointName = "CustomSpot"
TpSection:Input({
Title = "New Waypoint Name",
Desc = "Enter a label to save your current position.",
Default = "CustomSpot",
Placeholder = "Waypoint Name",
Callback = function(text)
if text and text ~= "" then
newWaypointName = text
end
end,
})
​TpSection:Button({
Title = "Save Current Position as Waypoint",
Desc = "Saves your current root position under the waypoint name.",
Callback = function()
local root = GetRootPart()
if root then
State.SavedWaypoints[newWaypointName] = root.Position
local names = {}
for k in pairs(State.SavedWaypoints) do
table.insert(names, k)
end
table.sort(names)
pcall(function()
waypointDropdown:Refresh(names, newWaypointName)
end)
State.SelectedWaypoint = newWaypointName
Notify("Waypoints", "Saved waypoint '" .. newWaypointName .. "'.", 3)
end
end,
})
​TpSection:Button({
Title = "Teleport to Selected Waypoint",
Desc = "Moves to the selected saved waypoint.",
Callback = function()
local pos = State.SavedWaypoints[State.SelectedWaypoint]
if pos then
SmoothMoveToPosition(pos)
else
Notify("Waypoints", "Selected waypoint not found.", 3)
end
end,
})
​TpSection:Button({
Title = "Teleport to Spawn",
Desc = "Moves smoothly to a SpawnLocation.",
Callback = function()
SmoothMoveToPosition(GetSpawnPosition())
end,
})
​TpSection:Button({
Title = "Teleport to Baseplate Center",
Desc = "Moves smoothly to the center of the baseplate.",
Callback = function()
SmoothMoveToPosition(GetBaseplateCenter())
end,
})
​TpSection:Slider({
Title = "Up Studs",
Desc = "Studs to move upward when clicking Teleport Up.",
Min = 5,
Max = 300,
Default = 25,
Callback = function(val)
State.UpStuds = val
end,
})
​TpSection:Button({
Title = "Teleport Up",
Desc = "Smoothly moves upward by Up Studs.",
Callback = function()
local root = GetRootPart()
if root then
SmoothMoveToPosition(root.Position + Vector3.new(0, State.UpStuds, 0))
end
end,
})
​local ProtectionSection = Tabs.Player:Section({ Title = "Protection & Character Actions", Opened = false })
​ProtectionSection:Toggle({
Title = "Anti AFK",
Desc = "Prevents idle kick using VirtualUser on LocalPlayer.Idled.",
Default = false,
Callback = function(val)
State.AntiAFK = val
end,
})
​ProtectionSection:Toggle({
Title = "Anti Fling",
Desc = "Disables collisions on other players' parts and zeroes extreme velocity spikes.",
Default = false,
Callback = function(val)
State.AntiFling = val
end,
})
​ProtectionSection:Toggle({
Title = "Anti Void",
Desc = "Teleports back to last safe grounded spot or spawn if falling into void.",
Default = false,
Callback = function(val)
State.AntiVoid = val
end,
})
​ProtectionSection:Toggle({
Title = "God Mode & Health Regen",
Desc = "Keeps Humanoid health topped up and boosts local MaxHealth.",
Default = false,
Callback = function(val)
State.GodMode = val
State.HealthRegen = val
local hum = GetHumanoid()
if hum and val then
hum.MaxHealth = math.max(hum.MaxHealth, 1e6)
hum.Health = hum.MaxHealth
end
end,
})
​ProtectionSection:Toggle({
Title = "Ghost",
Desc = "Makes your character semi-transparent locally.",
Default = false,
Callback = function(val)
State.Ghost = val
SetCharacterGhost(val)
end,
})
​ProtectionSection:Toggle({
Title = "Anchor Character",
Desc = "Anchors or unanchors your HumanoidRootPart.",
Default = false,
Callback = function(val)
State.Anchored = val
SetCharacterAnchored(val)
end,
})
​ProtectionSection:Toggle({
Title = "Spin",
Desc = "Continuously spins your character around the vertical axis.",
Default = false,
Callback = function(val)
State.SpinEnabled = val
if val then
StartSpin()
else
StopSpin()
end
end,
})
​ProtectionSection:Slider({
Title = "Spin Speed",
Desc = "Angular spin speed.",
Min = 1,
Max = 80,
Default = 12,
Callback = function(val)
State.SpinSpeed = val
if SpinBodyAngularVelocity then
SpinBodyAngularVelocity.AngularVelocity = Vector3.new(0, val, 0)
end
end,
})
​ProtectionSection:Button({
Title = "Sit",
Desc = "Forces Humanoid.Sit = true in place.",
Callback = function()
local hum = GetHumanoid()
if hum then
hum.Sit = true
end
end,
})
​ProtectionSection:Input({
Title = "Target Player Name",
Desc = "Partial or full username / display name.",
Default = "",
Placeholder = "Enter player name...",
Callback = function(text)
State.SelectedPlayerName = text or ""
end,
})
​local playerDropdown = ProtectionSection:Dropdown({
Title = "Select Target Player",
Values = GetPlayerNamesList(false),
Default = "",
Callback = function(val)
if val and val ~= "" then
State.SelectedPlayerName = val
end
end,
})
​local function RefreshPlayerDropdowns()
local names = GetPlayerNamesList(false)
pcall(function()
playerDropdown:Refresh(names, names[1] or "")
end)
end
​TrackConnection(Players.PlayerAdded:Connect(RefreshPlayerDropdowns))
TrackConnection(Players.PlayerRemoving:Connect(function(plr)
if State.SpectatingPlayer == plr then
State.SpectatingPlayer = nil
local hum = GetHumanoid()
if hum and Camera then
Camera.CameraSubject = hum
end
end
RefreshPlayerDropdowns()
end))
​ProtectionSection:Button({
Title = "Teleport to Player",
Desc = "Teleports to the matched target player.",
Callback = function()
local target = FindPlayerByPartialName(State.SelectedPlayerName)
local targetRoot = target and GetRootPart(target.Character)
local myRoot = GetRootPart()
if targetRoot and myRoot then
myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
else
Notify("Target Player", "Target player or character not found.", 3)
end
end,
})
​ProtectionSection:Toggle({
Title = "Spectate Player",
Desc = "Attaches camera to the selected target player.",
Default = false,
Callback = function(val)
if val then
local target = FindPlayerByPartialName(State.SelectedPlayerName)
local targetHum = target and GetHumanoid(target.Character)
if target and targetHum and Camera then
State.SpectatingPlayer = target
Camera.CameraSubject = targetHum
else
State.SpectatingPlayer = nil
Notify("Spectate", "Could not find target player's Humanoid.", 3)
end
else
State.SpectatingPlayer = nil
local myHum = GetHumanoid()
if myHum and Camera then
Camera.CameraSubject = myHum
end
end
end,
})
​ProtectionSection:Toggle({
Title = "Follow Selected Player",
Desc = "Follows behind the selected target player.",
Default = false,
Callback = function(val)
State.FollowSelectedPlayer = val
end,
})
​ProtectionSection:Button({
Title = "Reset Character",
Desc = "Respawns character by setting Humanoid health to 0.",
Callback = function()
local hum = GetHumanoid()
if hum then
hum.Health = 0
end
end,
})
​ProtectionSection:Button({
Title = "Reset Movement",
Desc = "Resets WalkSpeed, JumpPower, HipHeight, and Gravity to defaults.",
Callback = function()
State.WalkSpeedEnabled = false
State.WalkSpeedValue = 16
State.JumpPowerEnabled = false
State.JumpPowerValue = 50
State.HipHeightEnabled = false
State.HipHeightValue = 2
State.GravityValue = 196.2
workspace.Gravity = 196.2
​local hum = GetHumanoid()
if hum then
hum.WalkSpeed = 16
hum.JumpPower = 50
hum.UseJumpPower = false
if hum.RigType == Enum.HumanoidRigType.R15 then
hum.HipHeight = 2
end
end
Notify("Movement", "Reset WalkSpeed, JumpPower, HipHeight, and Gravity.", 3)
end,
})
end
​--====================================================================
-- 3. ESP TAB
--====================================================================
local ESPVisuals = {} -- [model] = { Highlight = Highlight, Billboard = BillboardGui, Label = TextLabel }
​local function RemoveESPForModel(model)
local entry = ESPVisuals[model]
if entry then
if entry.Highlight then
entry.Highlight:Destroy()
end
if entry.Billboard then
entry.Billboard:Destroy()
end
ESPVisuals[model] = nil
end
end
​local function EnsureESPForModel(model, titleText, showName)
if not model or not model.Parent then
return
end
local headOrRoot = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
if not headOrRoot then
return
end
​local entry = ESPVisuals[model]
if not entry then
local hl = Instance.new("Highlight")
hl.Name = "WindUI_ESP_Highlight"
hl.Adornee = model
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl.FillColor = State.ESPColor
hl.OutlineColor = State.ESPColor
hl.FillTransparency = 0.55
hl.OutlineTransparency = 0
hl.Parent = model
​local bb = Instance.new("BillboardGui")
bb.Name = "WindUI_ESP_Tag"
bb.Adornee = headOrRoot
bb.Size = UDim2.fromOffset(180, 38)
bb.StudsOffset = Vector3.new(0, 2.8, 0)
bb.AlwaysOnTop = true
bb.Enabled = showName
bb.Parent = headOrRoot
​local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.fromScale(1, 1)
lbl.BackgroundTransparency = 1
lbl.TextColor3 = State.ESPColor
lbl.TextStrokeTransparency = 0.25
lbl.Font = Enum.Font.GothamBold
lbl.TextSize = 12
lbl.Text = titleText
lbl.Parent = bb
​entry = {
Highlight = hl,
Billboard = bb,
Label = lbl,
}
ESPVisuals[model] = entry
end
​entry.Highlight.FillColor = State.ESPColor
entry.Highlight.OutlineColor = State.ESPColor
entry.Billboard.Enabled = showName
entry.Label.TextColor3 = State.ESPColor
end
​local function UpdateESP()
local myRoot = GetRootPart()
local activeModels = {}
​-- Player ESP
if State.PlayerESP then
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
local hum = plr.Character:FindFirstChildOfClass("Humanoid")
local root = plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character:FindFirstChild("Head")
if hum and hum.Health > 0 and root then
activeModels[plr.Character] = true
EnsureESPForModel(plr.Character, plr.Name, State.ESPPlayerNames)
if State.ESPPlayerNames and ESPVisuals[plr.Character] then
local dist = myRoot and math.floor((myRoot.Position - root.Position).Magnitude) or 0
local hp = math.floor(hum.Health)
ESPVisuals[plr.Character].Label.Text = string.format("%s | %d HP | %dm", plr.Name, hp, dist)
end
end
end
end
end
​-- NPC ESP
if State.NPCESP then
for _, obj in ipairs(workspace:GetDescendants()) do
if obj:IsA("Model") and obj ~= GetCharacter() and obj.Parent ~= BotFolder then
if not Players:GetPlayerFromCharacter(obj) then
local hum = obj:FindFirstChildOfClass("Humanoid")
local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head")
if hum and hum.Health > 0 and root then
activeModels[obj] = true
EnsureESPForModel(obj, obj.Name, State.ESPNPCNames)
if State.ESPNPCNames and ESPVisuals[obj] then
local dist = myRoot and math.floor((myRoot.Position - root.Position).Magnitude) or 0
local hp = math.floor(hum.Health)
ESPVisuals[obj].Label.Text = string.format("%s | %d HP | %dm", obj.Name, hp, dist)
end
end
end
end
end
end
​for model in pairs(ESPVisuals) do
if not activeModels[model] then
RemoveESPForModel(model)
end
end
​-- Hide Other Players
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
for _, part in ipairs(plr.Character:GetDescendants()) do
if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
part.LocalTransparencyModifier = State.HideOtherPlayers and 1 or 0
end
end
end
end
end
​do
local ESPSection = Tabs.ESP:Section({ Title = "ESP & Visibility", Opened = true })
​ESPSection:Toggle({
Title = "Player ESP",
Desc = "AlwaysOnTop highlights on other players.",
Default = false,
Callback = function(val)
State.PlayerESP = val
UpdateESP()
end,
})
​ESPSection:Toggle({
Title = "ESP Players Name",
Desc = "Shows floating name, health, and distance tags above players (off by default).",
Default = false,
Callback = function(val)
State.ESPPlayerNames = val
UpdateESP()
end,
})
​ESPSection:Toggle({
Title = "NPC ESP",
Desc = "Highlights live non-player Humanoid models in workspace.",
Default = false,
Callback = function(val)
State.NPCESP = val
UpdateESP()
end,
})
​ESPSection:Toggle({
Title = "ESP NPC Names",
Desc = "Shows floating name, health, and distance tags above NPCs (off by default).",
Default = false,
Callback = function(val)
State.ESPNPCNames = val
UpdateESP()
end,
})
​ESPSection:Colorpicker({
Title = "ESP Color",
Desc = "Color for ESP highlights and name tags.",
Default = Color3.fromRGB(0, 200, 255),
Callback = function(col)
State.ESPColor = col
UpdateESP()
end,
})
​ESPSection:Toggle({
Title = "Hide Other Players",
Desc = "Sets LocalTransparencyModifier to 1 on other players locally.",
Default = false,
Callback = function(val)
State.HideOtherPlayers = val
UpdateESP()
end,
})
end
​--====================================================================
-- 4. VISUAL TAB
--====================================================================
local SavedLighting = {
Ambient = Lighting.Ambient,
OutdoorAmbient = Lighting.OutdoorAmbient,
GlobalShadows = Lighting.GlobalShadows,
FogStart = Lighting.FogStart,
FogEnd = Lighting.FogEnd,
}
local SavedAtmosphereDensity = {}
local SavedPartMaterials = {} -- [part] = { Material, Reflectance, LocalTransparencyModifier }
local DetachedSky = nil
local ShaderInstances = {}
local FreecamCFrame = nil
local FreecamYaw, FreecamPitch = 0, 0
​local function ApplyAntiLag(enabled)
pcall(function()
settings().Rendering.QualityLevel = enabled and Enum.QualityLevel.Level01 or Enum.QualityLevel.Automatic
end)
Lighting.GlobalShadows = not enabled
​for _, obj in ipairs(workspace:GetDescendants()) do
if obj:IsA("BasePart") then
if enabled then
if not SavedPartMaterials[obj] then
SavedPartMaterials[obj] = {
Material = obj.Material,
Reflectance = obj.Reflectance,
Transparency = obj.LocalTransparencyModifier,
}
end
obj.Material = Enum.Material.SmoothPlastic
obj.Reflectance = 0
elseif SavedPartMaterials[obj] then
obj.Material = SavedPartMaterials[obj].Material
obj.Reflectance = SavedPartMaterials[obj].Reflectance
end
elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Fire") or obj:IsA("Smoke") then
if enabled then
obj.Enabled = false
end
elseif obj:IsA("Decal") or obj:IsA("Texture") then
obj.Transparency = enabled and 1 or 0
end
end
end
​local function ApplyNoFog(enabled)
if enabled then
Lighting.FogStart = 1e6
Lighting.FogEnd = 1e6
for _, obj in ipairs(Lighting:GetDescendants()) do
if obj:IsA("Atmosphere") then
if SavedAtmosphereDensity[obj] == nil then
SavedAtmosphereDensity[obj] = obj.Density
end
obj.Density = 0
end
end
else
Lighting.FogStart = SavedLighting.FogStart
Lighting.FogEnd = SavedLighting.FogEnd
for atm, density in pairs(SavedAtmosphereDensity) do
if atm and atm.Parent then
atm.Density = density
end
end
end
end
​local function ApplyFullbright(enabled)
if enabled then
Lighting.Ambient = Color3.new(1, 1, 1)
Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
Lighting.GlobalShadows = false
else
Lighting.Ambient = SavedLighting.Ambient
Lighting.OutdoorAmbient = SavedLighting.OutdoorAmbient
Lighting.GlobalShadows = SavedLighting.GlobalShadows
end
end
​local function ApplyShaders(enabled)
for _, inst in ipairs(ShaderInstances) do
if inst and inst.Parent then
inst:Destroy()
end
end
table.clear(ShaderInstances)
​if enabled then
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "WindUI_ColorCorrection"
cc.Contrast = 0.15
cc.Saturation = 0.15
cc.Parent = Lighting
table.insert(ShaderInstances, cc)
​local bloom = Instance.new("BloomEffect")
bloom.Name = "WindUI_Bloom"
bloom.Intensity = 0.45
bloom.Size = 24
bloom.Threshold = 1.1
bloom.Parent = Lighting
table.insert(ShaderInstances, bloom)
​local sun = Instance.new("SunRaysEffect")
sun.Name = "WindUI_SunRays"
sun.Intensity = 0.08
sun.Spread = 0.65
sun.Parent = Lighting
table.insert(ShaderInstances, sun)
end
end
​local function ApplyXRay(enabled)
for _, obj in ipairs(workspace:GetDescendants()) do
if obj:IsA("BasePart") and not obj:IsDescendantOf(GetCharacter() or workspace) then
local parentModel = obj:FindFirstAncestorOfClass("Model")
local isChar = parentModel and (Players:GetPlayerFromCharacter(parentModel) ~= nil or parentModel:FindFirstChildOfClass("Humanoid") ~= nil)
if not isChar and obj.Name ~= "Baseplate" then
obj.LocalTransparencyModifier = enabled and 0.6 or 0
end
end
end
end
​local function ApplyRemoveSkybox(enabled)
if enabled then
for _, child in ipairs(Lighting:GetChildren()) do
if child:IsA("Sky") then
DetachedSky = child
child.Parent = nil
break
end
end
else
if DetachedSky then
DetachedSky.Parent = Lighting
DetachedSky = nil
end
end
end
​local function SetFreecam(enabled)
State.FreecamEnabled = enabled
if not Camera then
return
end
if enabled then
FreecamCFrame = Camera.CFrame
local _, y, x = FreecamCFrame:ToEulerAnglesYXZ()
FreecamYaw, FreecamPitch = y, x
Camera.CameraType = Enum.CameraType.Scriptable
SetCharacterAnchored(true)
else
Camera.CameraType = Enum.CameraType.Custom
local hum = GetHumanoid()
if hum then
Camera.CameraSubject = hum
end
if not State.Anchored then
SetCharacterAnchored(false)
end
end
end
​do
local WorldSection = Tabs.Visual:Section({ Title = "World & Lighting", Opened = true })
​WorldSection:Toggle({
Title = "Anti Lag",
Desc = "Lowers quality, disables shadows, simplifies parts, and hides effects/decals.",
Default = false,
Callback = function(val)
State.AntiLag = val
ApplyAntiLag(val)
end,
})
​WorldSection:Toggle({
Title = "No Fog",
Desc = "Pushes fog distances far out and zeroes Atmosphere density.",
Default = false,
Callback = function(val)
State.NoFog = val
ApplyNoFog(val)
end,
})
​WorldSection:Toggle({
Title = "Fullbright",
Desc = "Brightens ambient/outdoor lighting and disables shadows while enabled.",
Default = false,
Callback = function(val)
State.Fullbright = val
ApplyFullbright(val)
end,
})
​WorldSection:Toggle({
Title = "Shaders",
Desc = "Adds ColorCorrectionEffect, BloomEffect, and SunRaysEffect.",
Default = false,
Callback = function(val)
State.Shaders = val
ApplyShaders(val)
end,
})
​WorldSection:Toggle({
Title = "X-Ray World",
Desc = "Makes map BaseParts semi-transparent locally.",
Default = false,
Callback = function(val)
State.XRayWorld = val
ApplyXRay(val)
end,
})
​WorldSection:Toggle({
Title = "Remove Skybox",
Desc = "Temporarily detaches active Sky from Lighting and restores when off.",
Default = false,
Callback = function(val)
State.RemoveSkybox = val
ApplyRemoveSkybox(val)
end,
})
​WorldSection:Slider({
Title = "Time of Day",
Desc = "Adjusts Lighting.ClockTime (0 - 24).",
Min = 0,
Max = 24,
Default = Lighting.ClockTime,
Callback = function(val)
State.ClockTime = val
Lighting.ClockTime = val
end,
})
​local CamSection = Tabs.Visual:Section({ Title = "Camera & Freecam", Opened = false })
​CamSection:Slider({
Title = "Field of View",
Desc = "Adjusts camera FieldOfView.",
Min = 30,
Max = 120,
Default = Camera and Camera.FieldOfView or 70,
Callback = function(val)
State.FOV = val
if Camera then
Camera.FieldOfView = val
end
end,
})
​CamSection:Slider({
Title = "Max Zoom Distance",
Desc = "Adjusts CameraMaxZoomDistance.",
Min = 10,
Max = 1000,
Default = math.clamp(LocalPlayer.CameraMaxZoomDistance, 10, 1000),
Callback = function(val)
State.MaxZoom = val
LocalPlayer.CameraMaxZoomDistance = val
end,
})
​CamSection:Toggle({
Title = "Freecam",
Desc = "Detaches camera into free-roam (WASD, Space/LeftControl, LeftShift boost).",
Default = false,
Callback = function(val)
SetFreecam(val)
end,
})
​CamSection:Slider({
Title = "Freecam Speed",
Desc = "Movement speed for Freecam.",
Min = 10,
Max = 250,
Default = 50,
Callback = function(val)
State.FreecamSpeed = val
end,
})
end
​--====================================================================
-- 5. BOTS TAB
--====================================================================
local MorphRig = nil
local SpawnedBots = {}
​local function GetLiveNPCs()
local npcs = {}
for _, obj in ipairs(workspace:GetDescendants()) do
if obj:IsA("Model") and obj ~= GetCharacter() and obj.Parent ~= BotFolder then
if not Players:GetPlayerFromCharacter(obj) then
local hum = obj:FindFirstChildOfClass("Humanoid")
local root = obj:FindFirstChild("HumanoidRootPart")
if hum and hum.Health > 0 and root then
table.insert(npcs, obj)
end
end
end
end
return npcs
end
​local function GetNPCNames()
local names = {}
for _, npc in ipairs(GetLiveNPCs()) do
table.insert(names, npc.Name)
end
return names
end
​local function FindNPCByName(name)
if not name or name == "" then
return nil
end
for _, npc in ipairs(GetLiveNPCs()) do
if npc.Name == name then
return npc
end
end
return nil
end
​local function GetTemplateCandidates()
local list = {}
for _, plr in ipairs(Players:GetPlayers()) do
if plr.Character then
table.insert(list, plr.Name)
end
end
for _, npc in ipairs(GetLiveNPCs()) do
table.insert(list, npc.Name)
end
return list
end
​local function FindTemplateModel(name)
local plr = Players:FindFirstChild(name)
if plr and plr.Character then
return plr.Character
end
return FindNPCByName(name)
end
​local function CloneRigWithoutScripts(sourceModel, targetCFrame, nonColliding)
if not sourceModel then
return nil
end
sourceModel.Archivable = true
local clone = sourceModel:Clone()
sourceModel.Archivable = false
​for _, desc in ipairs(clone:GetDescendants()) do
if desc:IsA("Script") or desc:IsA("LocalScript") then
desc:Destroy()
elseif desc:IsA("BasePart") and nonColliding then
desc.CanCollide = false
desc.Anchored = false
end
end
​local root = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
if root and targetCFrame then
clone:PivotTo(targetCFrame)
end
return clone
end
​local function CleanupMorphRig()
if MorphRig then
MorphRig:Destroy()
MorphRig = nil
end
SetCharacterGhost(State.Ghost)
end
​local function SetBecomeNPC(enabled)
State.BecomeNPC = enabled
if enabled then
CleanupMorphRig()
local template = FindTemplateModel(State.SelectedTemplateName) or GetCharacter()
local myRoot = GetRootPart()
if not template or not myRoot then
return
end
​MorphRig = CloneRigWithoutScripts(template, myRoot.CFrame, true)
if MorphRig then
MorphRig.Name = "WindUI_MorphRig"
MorphRig.Parent = BotFolder
local char = GetCharacter()
if char then
for _, part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") then
part.LocalTransparencyModifier = 1
end
end
end
end
else
CleanupMorphRig()
end
end
​do
local ControlSection = Tabs.Bots:Section({ Title = "NPC Control & Viewing", Opened = true })
​local npcDropdown = ControlSection:Dropdown({
Title = "Select NPC",
Values = GetNPCNames(),
Default = "",
Callback = function(val)
State.SelectedNPCName = val or ""
end,
})
​ControlSection:Button({
Title = "Refresh NPC List",
Desc = "Scans workspace for live NPC models.",
Callback = function()
local names = GetNPCNames()
pcall(function()
npcDropdown:Refresh(names, names[1] or "")
end)
if names[1] and State.SelectedNPCName == "" then
State.SelectedNPCName = names[1]
end
Notify("Bots", "Found " .. tostring(#names) .. " live NPC(s).", 2.5)
end,
})
​ControlSection:Toggle({
Title = "Control NPC",
Desc = "Steers selected NPC using movement input and jump while aiming camera.",
Default = false,
Callback = function(val)
State.ControlNPC = val
end,
})
​ControlSection:Toggle({
Title = "View NPC",
Desc = "Switches camera subject to selected NPC's Humanoid.",
Default = false,
Callback = function(val)
State.ViewNPC = val
if val then
local npc = FindNPCByName(State.SelectedNPCName)
local hum = npc and npc:FindFirstChildOfClass("Humanoid")
if hum and Camera then
Camera.CameraSubject = hum
else
Notify("View NPC", "Selected NPC not found.", 3)
end
else
local myHum = GetHumanoid()
if myHum and Camera then
Camera.CameraSubject = myHum
end
end
end,
})
​local SpawnerSection = Tabs.Bots:Section({ Title = "Spawning, Tasks & Morphing", Opened = false })
​local templateDropdown = SpawnerSection:Dropdown({
Title = "Select Player or NPC",
Values = GetTemplateCandidates(),
Default = LocalPlayer.Name,
Callback = function(val)
State.SelectedTemplateName = val or ""
end,
})
​SpawnerSection:Button({
Title = "Refresh Templates",
Desc = "Updates player and NPC template list.",
Callback = function()
local list = GetTemplateCandidates()
pcall(function()
templateDropdown:Refresh(list, list[1] or "")
end)
end,
})
​SpawnerSection:Slider({
Title = "Bot Speed",
Desc = "Movement speed for spawned bots and NPC control.",
Min = 8,
Max = 150,
Default = 20,
Callback = function(val)
State.BotSpeed = val
for _, bot in ipairs(SpawnedBots) do
local hum = bot and bot:FindFirstChildOfClass("Humanoid")
if hum then
hum.WalkSpeed = val
end
end
end,
})
​SpawnerSection:Button({
Title = "Spawn As NPC",
Desc = "Clones selected player or NPC without scripts into bot folder near you.",
Callback = function()
local template = FindTemplateModel(State.SelectedTemplateName) or GetCharacter()
local myRoot = GetRootPart()
if not template or not myRoot then
return
end
local bot = CloneRigWithoutScripts(template, myRoot.CFrame * CFrame.new(4, 0, 0), false)
if bot then
bot.Name = "Bot_" .. template.Name
bot.Parent = BotFolder
local hum = bot:FindFirstChildOfClass("Humanoid")
if hum then
hum.WalkSpeed = State.BotSpeed
end
table.insert(SpawnedBots, bot)
Notify("Bots", "Spawned bot '" .. bot.Name .. "'.", 3)
end
end,
})
​SpawnerSection:Dropdown({
Title = "Bot Tasks",
Values = { "Follow You", "Orbit Players", "Roam" },
Default = "Follow You",
Callback = function(val)
State.BotTask = val
end,
})
​SpawnerSection:Toggle({
Title = "Run Bot Task",
Desc = "Runs the selected task on spawned bots at Bot Speed.",
Default = false,
Callback = function(val)
State.BotTaskActive = val
end,
})
​SpawnerSection:Toggle({
Title = "Become NPC",
Desc = "Clones selected target into a non-colliding morph rig mirroring your movement.",
Default = false,
Callback = function(val)
SetBecomeNPC(val)
end,
})
end
​--====================================================================
-- 6. FUN TAB
--====================================================================
local ActiveFootEmitters = {}
local ActiveTrail = nil
local ActiveAuraLight = nil
local MusicSound = Instance.new("Sound")
MusicSound.Name = "WindUI_MusicPlayer"
MusicSound.Looped = true
MusicSound.Volume = State.MusicVolume
MusicSound.Parent = SoundService
TrackInstance(MusicSound)
​local function ClearFootParticles()
for _, em in ipairs(ActiveFootEmitters) do
if em and em.Parent then
em:Destroy()
end
end
table.clear(ActiveFootEmitters)
end
​local function ApplyFootParticles()
ClearFootParticles()
if not State.FootParticlesEnabled then
return
end
local char = GetCharacter()
if not char then
return
end
​for _, part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") then
local lower = string.lower(part.Name)
if string.find(lower, "foot", 1, true) or string.find(lower, "leg", 1, true) then
local emitter
if State.FootParticleType == "Fire" then
emitter = Instance.new("Fire")
elseif State.FootParticleType == "Smoke" then
emitter = Instance.new("Smoke")
elseif State.FootParticleType == "Hearts" then
emitter = Instance.new("ParticleEmitter")
emitter.Texture = "rbxassetid://258128463"
emitter.Rate = 12
emitter.Lifetime = NumberRange.new(0.8, 1.4)
emitter.Speed = NumberRange.new(2, 5)
else
emitter = Instance.new("Sparkles")
end
emitter.Parent = part
table.insert(ActiveFootEmitters, emitter)
end
end
end
end
​local function ApplyMotionTrail(enabled)
if ActiveTrail then
ActiveTrail:Destroy()
ActiveTrail = nil
end
if not enabled then
return
end
local root = GetRootPart()
if not root then
return
end
​local a0 = Instance.new("Attachment")
a0.Position = Vector3.new(0, 1, 0)
a0.Parent = root
​local a1 = Instance.new("Attachment")
a1.Position = Vector3.new(0, -1, 0)
a1.Parent = root
​local trail = Instance.new("Trail")
trail.Attachment0 = a0
trail.Attachment1 = a1
trail.Lifetime = 0.45
trail.MinLength = 0.1
trail.Parent = root
ActiveTrail = trail
end
​local function ApplyNeonAura(enabled)
if ActiveAuraLight then
ActiveAuraLight:Destroy()
ActiveAuraLight = nil
end
if not enabled then
return
end
local root = GetRootPart()
if not root then
return
end
local light = Instance.new("PointLight")
light.Name = "WindUI_NeonAura"
light.Color = State.AuraColor
light.Range = 14
light.Brightness = 3
light.Parent = root
ActiveAuraLight = light
end
​local function TriggerEmote(emoteName)
local char = GetCharacter()
if not char then
return
end
local animate = char:FindFirstChild("Animate")
if animate then
local fn = animate:FindFirstChild("PlayEmote")
if fn and fn:IsA("BindableFunction") then
pcall(function()
fn:Invoke(emoteName)
end)
return
end
end
local hum = GetHumanoid(char)
if hum then
pcall(function()
hum:PlayEmote(emoteName)
end)
end
end
​do
local EffectsSection = Tabs.Fun:Section({ Title = "Character Effects", Opened = true })
​EffectsSection:Toggle({
Title = "Rainbow Character",
Desc = "Cycles BodyColors through HSV hues while enabled.",
Default = false,
Callback = function(val)
State.RainbowCharacter = val
end,
})
​EffectsSection:Dropdown({
Title = "Foot Particles",
Values = { "Sparkles", "Fire", "Smoke", "Hearts" },
Default = "Sparkles",
Callback = function(val)
State.FootParticleType = val
ApplyFootParticles()
end,
})
​EffectsSection:Toggle({
Title = "Enable Foot Particles",
Desc = "Attaches selected foot particle effect to character feet/legs.",
Default = false,
Callback = function(val)
State.FootParticlesEnabled = val
ApplyFootParticles()
end,
})
​EffectsSection:Toggle({
Title = "Motion Trail",
Desc = "Attaches a ribbon Trail behind your character.",
Default = false,
Callback = function(val)
State.MotionTrailEnabled = val
ApplyMotionTrail(val)
end,
})
​EffectsSection:Toggle({
Title = "Neon Aura",
Desc = "Adds a colored PointLight aura around your character.",
Default = false,
Callback = function(val)
State.NeonAuraEnabled = val
ApplyNeonAura(val)
end,
})
​EffectsSection:Colorpicker({
Title = "Aura Color",
Desc = "Customizes the Neon Aura color.",
Default = Color3.fromRGB(130, 90, 255),
Callback = function(col)
State.AuraColor = col
if ActiveAuraLight then
ActiveAuraLight.Color = col
end
end,
})
​EffectsSection:Button({
Title = "Explosion Effect",
Desc = "Spawns a non-destructive visual Explosion at your character.",
Callback = function()
local root = GetRootPart()
if root then
local exp = Instance.new("Explosion")
exp.Position = root.Position
exp.BlastRadius = 0
exp.BlastPressure = 0
exp.Parent = workspace
end
end,
})
​local EmoteMusicSection = Tabs.Fun:Section({ Title = "Emotes & Music Player", Opened = false })
​for _, emote in ipairs({ "Dance", "Wave", "Point", "Laugh" }) do
EmoteMusicSection:Button({
Title = "Emote: " .. emote,
Desc = "Triggers " .. emote .. " emote via Animate PlayEmote when available.",
Callback = function()
TriggerEmote(emote)
end,
})
end
​EmoteMusicSection:Input({
Title = "Sound ID",
Desc = "Enter numeric asset ID or rbxassetid:// link.",
Default = "",
Placeholder = "e.g. 1837849285",
Callback = function(text)
local digits = string.match(text or "", "%d+")
State.MusicId = digits and ("rbxassetid://" .. digits) or ""
end,
})
​EmoteMusicSection:Slider({
Title = "Music Volume",
Desc = "Adjusts SoundService music playback volume.",
Min = 0,
Max = 1,
Default = 0.5,
Callback = function(val)
State.MusicVolume = val
MusicSound.Volume = val
end,
})
​EmoteMusicSection:Button({
Title = "Play Music",
Desc = "Plays the configured looped audio asset.",
Callback = function()
if State.MusicId == "" then
Notify("Music Player", "Please enter a valid Sound ID first.", 3)
return
end
MusicSound.SoundId = State.MusicId
MusicSound.Volume = State.MusicVolume
MusicSound:Play()
Notify("Music Player", "Playing " .. State.MusicId, 2.5)
end,
})
​EmoteMusicSection:Button({
Title = "Stop Music",
Desc = "Stops the currently playing audio.",
Callback = function()
MusicSound:Stop()
end,
})
end
​--====================================================================
-- 7. ANIMATION TAB
--====================================================================
local function CaptureOriginalAnimations(char)
local animate = char and char:FindFirstChild("Animate")
if not animate then
return
end
local saved = {}
for _, child in ipairs(animate:GetDescendants()) do
if child:IsA("Animation") then
saved[child] = child.AnimationId
end
end
State.OriginalAnimations = saved
end
​local function ApplyAnimationPack(packName, char)
char = char or GetCharacter()
local pack = HubConfig.AnimationPacks[packName]
local animate = char and char:FindFirstChild("Animate")
if not pack or not animate then
return
end
​local function setAnim(folderName, animName, id)
if not id then
return
end
local folder = animate:FindFirstChild(folderName)
if folder then
if animName then
local animObj = folder:FindFirstChild(animName)
if animObj and animObj:IsA("Animation") then
animObj.AnimationId = id
end
else
for _, child in ipairs(folder:GetChildren()) do
if child:IsA("Animation") then
child.AnimationId = id
end
end
end
end
end
​setAnim("idle", "Animation1", pack.idle1)
setAnim("idle", "Animation2", pack.idle2)
setAnim("walk", nil, pack.walk)
setAnim("run", nil, pack.run)
setAnim("jump", nil, pack.jump)
setAnim("fall", nil, pack.fall)
setAnim("climb", nil, pack.climb)
setAnim("swim", nil, pack.swim)
​animate.Disabled = true
task.wait(0.05)
animate.Disabled = false
end
​local function ResetToOriginalAnimations()
local char = GetCharacter()
local animate = char and char:FindFirstChild("Animate")
if State.OriginalAnimations and animate then
for animObj, id in pairs(State.OriginalAnimations) do
if animObj and animObj.Parent then
animObj.AnimationId = id
end
end
animate.Disabled = true
task.wait(0.05)
animate.Disabled = false
Notify("Animation", "Restored original character animations.", 3)
end
end
​do
local AnimSection = Tabs.Animation:Section({ Title = "Animation Packs & Speed", Opened = true })
​local packNames = {}
for name in pairs(HubConfig.AnimationPacks) do
table.insert(packNames, name)
end
table.sort(packNames)
​AnimSection:Dropdown({
Title = "Animation Packs",
Values = packNames,
Default = State.SelectedAnimPack,
Callback = function(val)
State.SelectedAnimPack = val
ApplyAnimationPack(val, GetCharacter())
end,
})
​AnimSection:Button({
Title = "Apply Selected Pack Now",
Desc = "Applies the chosen animation pack immediately.",
Callback = function()
ApplyAnimationPack(State.SelectedAnimPack, GetCharacter())
Notify("Animation", "Applied '" .. State.SelectedAnimPack .. "' pack.", 2.5)
end,
})
​AnimSection:Button({
Title = "Reset to Original Animation",
Desc = "Restores original animation IDs and restarts Animate script.",
Callback = function()
ResetToOriginalAnimations()
end,
})
​AnimSection:Slider({
Title = "Animation Speed",
Desc = "Playback speed across active Humanoid animation tracks.",
Min = 0.1,
Max = 4,
Default = 1,
Callback = function(val)
State.AnimSpeed = val
local hum = GetHumanoid()
if hum then
for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
track:AdjustSpeed(val)
end
end
end,
})
end
​--====================================================================
-- 8. SETTINGS TAB
--====================================================================
local function UnloadHub()
if State.Unloaded then
return
end
State.Unloaded = true
​-- Stop active toggles & restore defaults
State.FlyEnabled = false
StopFly()
State.SpinEnabled = false
StopSpin()
State.FreecamEnabled = false
SetFreecam(false)
State.BecomeNPC = false
CleanupMorphRig()
State.PlayerESP = false
State.NPCESP = false
UpdateESP()
ApplyAntiLag(false)
ApplyNoFog(false)
ApplyFullbright(false)
ApplyShaders(false)
ApplyXRay(false)
ApplyRemoveSkybox(false)
SetCharacterGhost(false)
SetCharacterAnchored(false)
ClearFootParticles()
ApplyMotionTrail(false)
ApplyNeonAura(false)
MusicSound:Stop()
​for _, conn in ipairs(State.Connections) do
pcall(function()
conn:Disconnect()
end)
end
table.clear(State.Connections)
​for _, inst in ipairs(State.Instances) do
pcall(function()
if inst and inst.Parent then
inst:Destroy()
end
end)
end
table.clear(State.Instances)
​pcall(function()
if Window and Window.Destroy then
Window:Destroy()
end
end)
end
​do
local CommunitySection = Tabs.Settings:Section({ Title = "Community & UI", Opened = true })
​CommunitySection:Button({
Title = "Join Discord Server",
Desc = "Attempts local Discord RPC invite and copies invite link to clipboard.",
Callback = function()
local copied = CopyToClipboard(HubConfig.DiscordInvite)
local rpcSent = false
local reqFn = (syn and syn.request) or http_request or request
if reqFn then
pcall(function()
reqFn({
Url = "http://127.0.0.1:6463/rpc?v=1",
Method = "POST",
Headers = {
["Content-Type"] = "application/json",
["Origin"] = "https://discord.com",
},
Body = HttpService:JSONEncode({
cmd = "INVITE_BROWSER",
args = { code = string.match(HubConfig.DiscordInvite, "([^/]+)$") or "" },
nonce = HttpService:GenerateGUID(false),
}),
})
rpcSent = true
end)
end
if copied or rpcSent then
Notify("Discord", "Copied invite link" .. (rpcSent and " & sent RPC request." or "."), 3.5)
else
Notify("Discord", "Invite: " .. HubConfig.DiscordInvite, 4)
end
end,
})
​CommunitySection:Slider({
Title = "UI Scale",
Desc = "Adjusts scale of the WindUI window.",
Min = 0.6,
Max = 1.4,
Default = 1,
Callback = function(val)
ApplyUIScale(val)
end,
})
​CommunitySection:Dropdown({
Title = "Toggle Key",
Values = { "RightShift", "LeftAlt", "Insert", "F4", "F8" },
Default = "RightShift",
Callback = function(val)
local key = Enum.KeyCode[val]
if key then
State.ToggleKey = key
end
end,
})
​CommunitySection:Dropdown({
Title = "Theme",
Values = { "Dark", "Light" },
Default = "Dark",
Callback = function(val)
State.Theme = val
pcall(function()
if WindUI and WindUI.SetTheme then
WindUI:SetTheme(val)
elseif Window and Window.SetTheme then
Window:SetTheme(val)
end
end)
end,
})
​CommunitySection:Button({
Title = "Test Notification",
Desc = "Displays a sample notification.",
Callback = function()
Notify("Test Notification", "WindUI notifications are active and working!", 3)
end,
})
​local SystemSection = Tabs.Settings:Section({ Title = "System", Opened = true })
​SystemSection:Button({
Title = "Restore Defaults",
Desc = "Resets character movement, lighting, and visual defaults.",
Callback = function()
workspace.Gravity = 196.2
Lighting.ClockTime = 14
if Camera then
Camera.FieldOfView = 70
end
LocalPlayer.CameraMaxZoomDistance = 128
ApplyAntiLag(false)
ApplyNoFog(false)
ApplyFullbright(false)
ApplyShaders(false)
ApplyXRay(false)
ApplyRemoveSkybox(false)
local hum = GetHumanoid()
if hum then
hum.WalkSpeed = 16
hum.JumpPower = 50
hum.UseJumpPower = false
end
Notify("Defaults", "Restored default character and world settings.", 3)
end,
})
​SystemSection:Button({
Title = "Unload Hub",
Desc = "Stops features, cleans up instances/connections, and destroys UI.",
Callback = function()
UnloadHub()
end,
})
end
​--====================================================================
-- RUNTIME LOOPS & EVENT HOOKS
--====================================================================
TrackConnection(UserInputService.JumpRequest:Connect(function()
if State.Unloaded or not State.InfiniteJump then
return
end
local hum = GetHumanoid()
if hum then
hum:ChangeState(Enum.HumanoidStateType.Jumping)
end
end))
​TrackConnection(Mouse.Button1Down:Connect(function()
if State.Unloaded or not State.ClickTeleportEnabled then
return
end
if State.ClickTeleportRequireCtrl and not UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
return
end
if Mouse.Hit then
SmoothMoveToPosition(Mouse.Hit.Position + Vector3.new(0, 3, 0))
end
end))
​TrackConnection(LocalPlayer.Idled:Connect(function()
if State.Unloaded or not State.AntiAFK then
return
end
pcall(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.zero)
end)
end))
​TrackConnection(UserInputService.InputBegan:Connect(function(input, gameProcessed)
if State.Unloaded or gameProcessed then
return
end
if input.KeyCode == State.ToggleKey then
pcall(function()
if Window and Window.Toggle then
Window:Toggle()
end
end)
end
if State.FreecamEnabled and Camera then
if input.UserInputType == Enum.UserInputType.MouseButton2 then
UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
end
end
end))
​TrackConnection(UserInputService.InputChanged:Connect(function(input)
if State.Unloaded or not State.FreecamEnabled or not Camera then
return
end
if input.UserInputType == Enum.UserInputType.MouseMovement then
local sensitivity = 0.004
FreecamYaw = FreecamYaw - input.Delta.X * sensitivity
FreecamPitch = math.clamp(FreecamPitch - input.Delta.Y * sensitivity, math.rad(-85), math.rad(85))
end
end))
​TrackConnection(RunService.Stepped:Connect(function()
if State.Unloaded then
return
end
local char = GetCharacter()
local hum = GetHumanoid(char)
local root = GetRootPart(char)
​-- Noclip
if State.Noclip and char then
for _, part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") then
part.CanCollide = false
end
end
end
​-- Anti Fling
if State.AntiFling then
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
for _, part in ipairs(plr.Character:GetDescendants()) do
if part:IsA("BasePart") then
part.CanCollide = false
end
end
end
end
if root and not State.FlyEnabled then
local vel = root.AssemblyLinearVelocity
if vel.Magnitude > 140 then
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
end
end
end
end))
​local hueCounter = 0
local espTimer = 0
local roamTimer = 0
local currentRoamPos = nil
​TrackConnection(RunService.RenderStepped:Connect(function(dt)
if State.Unloaded then
return
end
local char = GetCharacter()
local hum = GetHumanoid(char)
local root = GetRootPart(char)
​-- Speed & Jump enforcement
if hum then
if State.SprintEnabled and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
hum.WalkSpeed = State.SprintSpeed
elseif State.WalkSpeedEnabled then
hum.WalkSpeed = State.WalkSpeedValue
end
​if State.JumpPowerEnabled then
hum.UseJumpPower = true
hum.JumpPower = State.JumpPowerValue
end
​if State.HipHeightEnabled and hum.RigType == Enum.HumanoidRigType.R15 then
hum.HipHeight = State.HipHeightValue
end
​if State.GodMode or State.HealthRegen then
if State.GodMode and hum.MaxHealth < 1e6 then
hum.MaxHealth = 1e6
end
if hum.Health > 0 and hum.Health < hum.MaxHealth then
hum.Health = hum.MaxHealth
end
end
​if State.AnimSpeed ~= 1 then
for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
track:AdjustSpeed(State.AnimSpeed)
end
end
end
​-- Anti Void & Safe Ground Tracking
if root and hum then
if hum.FloorMaterial ~= Enum.Material.Air then
State.LastSafeCFrame = root.CFrame
end
if State.AntiVoid and root.Position.Y < -60 then
local safeCF = State.LastSafeCFrame or CFrame.new(GetSpawnPosition())
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = safeCF + Vector3.new(0, 4, 0)
end
end
​-- Fly movement
if State.FlyEnabled and root and FlyBodyVelocity and FlyBodyGyro and Camera then
local moveDir = Vector3.zero
local camCF = Camera.CFrame
if UserInputService:IsKeyDown(Enum.KeyCode.W) then
moveDir += camCF.LookVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then
moveDir -= camCF.LookVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.D) then
moveDir += camCF.RightVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then
moveDir -= camCF.RightVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
moveDir += Vector3.new(0, 1, 0)
end
if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
moveDir -= Vector3.new(0, 1, 0)
end
​if moveDir.Magnitude > 0 then
moveDir = moveDir.Unit
end
FlyBodyVelocity.Velocity = moveDir * State.FlySpeed
FlyBodyGyro.CFrame = CFrame.lookAt(root.Position, root.Position + camCF.LookVector)
end
​-- Follow Selected Player
if State.FollowSelectedPlayer and root then
local target = FindPlayerByPartialName(State.SelectedPlayerName)
local targetRoot = target and GetRootPart(target.Character)
if targetRoot then
local desired = targetRoot.Position - (targetRoot.CFrame.LookVector * 5) + Vector3.new(0, 2, 0)
root.CFrame = root.CFrame:Lerp(CFrame.lookAt(desired, targetRoot.Position), math.clamp(dt * 12, 0, 1))
end
end
​-- Freecam
if State.FreecamEnabled and Camera then
if not FreecamCFrame then
FreecamCFrame = Camera.CFrame
end
local rotCF = CFrame.fromEulerAnglesYXZ(FreecamPitch, FreecamYaw, 0)
local dir = Vector3.zero
if UserInputService:IsKeyDown(Enum.KeyCode.W) then
dir += rotCF.LookVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then
dir -= rotCF.LookVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.D) then
dir += rotCF.RightVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then
dir -= rotCF.RightVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
dir += Vector3.new(0, 1, 0)
end
if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
dir -= Vector3.new(0, 1, 0)
end
if dir.Magnitude > 0 then
dir = dir.Unit
end
local boost = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 2.2 or 1
FreecamCFrame = CFrame.new(FreecamCFrame.Position + dir * State.FreecamSpeed * boost * dt) * rotCF
Camera.CFrame = FreecamCFrame
end
​-- Control NPC
if State.ControlNPC and hum then
local npc = FindNPCByName(State.SelectedNPCName)
local npcHum = npc and npc:FindFirstChildOfClass("Humanoid")
local npcRoot = npc and npc:FindFirstChild("HumanoidRootPart")
if npcHum and npcRoot and Camera then
npcHum.WalkSpeed = State.BotSpeed
local camCF = Camera.CFrame
local moveDir = Vector3.zero
if UserInputService:IsKeyDown(Enum.KeyCode.W) then
moveDir += Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then
moveDir -= Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
end
if UserInputService:IsKeyDown(Enum.KeyCode.D) then
moveDir += Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)
end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then
moveDir -= Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)
end
npcHum:Move(moveDir, false)
if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
npcHum.Jump = true
end
end
end
​-- Bot Tasks
if State.BotTaskActive and root then
roamTimer += dt
if not currentRoamPos or roamTimer > 4 then
roamTimer = 0
currentRoamPos = root.Position + Vector3.new(math.random(-40, 40), 0, math.random(-40, 40))
end
​for i = #SpawnedBots, 1, -1 do
local bot = SpawnedBots[i]
if not bot or not bot.Parent then
table.remove(SpawnedBots, i)
else
local bHum = bot:FindFirstChildOfClass("Humanoid")
local bRoot = bot:FindFirstChild("HumanoidRootPart")
if bHum and bRoot then
bHum.WalkSpeed = State.BotSpeed
if State.BotTask == "Follow You" then
bHum:MoveTo(root.Position + Vector3.new(math.cos(i) * 4, 0, math.sin(i) * 4))
elseif State.BotTask == "Orbit Players" then
local angle = os.clock() * 1.5 + i
bHum:MoveTo(root.Position + Vector3.new(math.cos(angle) * 10, 0, math.sin(angle) * 10))
else
bHum:MoveTo(currentRoamPos + Vector3.new(i * 2, 0, 0))
end
end
end
end
end
​-- Become NPC Mirroring
if State.BecomeNPC and MorphRig and root and hum then
local mRoot = MorphRig:FindFirstChild("HumanoidRootPart")
local mHum = MorphRig:FindFirstChildOfClass("Humanoid")
if mRoot then
mRoot.CFrame = root.CFrame
end
if mHum then
mHum.Jump = hum.Jump
end
end
​-- Rainbow Character
if State.RainbowCharacter and char then
hueCounter = (hueCounter + dt * 0.25) % 1
local bodyColors = char:FindFirstChildOfClass("BodyColors")
if bodyColors then
local col = Color3.fromHSV(hueCounter, 0.85, 1)
bodyColors.HeadColor3 = col
bodyColors.TorsoColor3 = col
bodyColors.LeftArmColor3 = col
bodyColors.RightArmColor3 = col
bodyColors.LeftLegColor3 = col
bodyColors.RightLegColor3 = col
end
end
​-- Periodic ESP update
espTimer += dt
if espTimer >= 0.15 then
espTimer = 0
if State.PlayerESP or State.NPCESP or State.HideOtherPlayers then
UpdateESP()
end
end
end))
​-- Character Added Hook
TrackConnection(LocalPlayer.CharacterAdded:Connect(function(char)
if State.Unloaded then
return
end
CaptureOriginalAnimations(char)
task.wait(0.25)
​if State.Ghost then
SetCharacterGhost(true)
end
if State.Anchored then
SetCharacterAnchored(true)
end
if State.FlyEnabled then
StartFly()
end
if State.SpinEnabled then
StartSpin()
end
if State.FootParticlesEnabled then
ApplyFootParticles()
end
if State.MotionTrailEnabled then
ApplyMotionTrail(true)
end
if State.NeonAuraEnabled then
ApplyNeonAura(true)
end
if State.SelectedAnimPack then
ApplyAnimationPack(State.SelectedAnimPack, char)
end
if State.BecomeNPC then
SetBecomeNPC(true)
end
end))
​if GetCharacter() then
CaptureOriginalAnimations(GetCharacter())
end
​Notify(HubConfig.Title, "Loaded all tabs and features successfully.", 3.5)
