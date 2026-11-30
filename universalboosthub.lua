local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
​local LocalPlayer = Players.LocalPlayer
​local function safeGet(url)
local ok, res = pcall(function()
return game:HttpGet(url, true)
end)
if ok and type(res) == "string" and #res > 0 then
return res
end
local req = (syn and syn.request) or (http and http.request) or http_request or request
if type(req) == "function" then
local okReq, r = pcall(function()
return req({ Url = url, Method = "GET" })
end)
if okReq and type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then
return r.Body
end
end
return nil
end
​local function loadWindUI()
local urls = {
"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"
}
for _, url in ipairs(urls) do
local src = safeGet(url)
if src then
local fn, compileErr = loadstring(src)
if type(fn) == "function" then
local ok, ui = pcall(fn)
if ok and type(ui) == "table" and type(ui.CreateWindow) == "function" then
return ui
end
else
warn("[Universal Boost Hub] Compile error: " .. tostring(compileErr))
end
end
end
return nil
end
​local WindUI = loadWindUI()
if not WindUI then
warn("[Universal Boost Hub] Failed to load WindUI.")
return
end
​local function getChar()
return LocalPlayer and LocalPlayer.Character
end
​local function getHum()
local char = getChar()
return char and char:FindFirstChildOfClass("Humanoid")
end
​local function getRoot()
local char = getChar()
return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char.PrimaryPart)
end
​local function isTyping()
local ok, tb = pcall(function()
return UserInputService:GetFocusedTextBox()
end)
return ok and tb ~= nil
end
​local function notify(title, content, duration, icon)
pcall(function()
WindUI:Notify({
Title = title,
Content = content,
Duration = duration or 4,
Icon = icon or "rocket"
})
end)
end
​local function runExternal(name, url)
task.spawn(function()
local src = safeGet(url)
if not src then
notify("Loader", "Could not download " .. name, 4, "alert-triangle")
return
end
local fn, err = loadstring(src)
if type(fn) ~= "function" then
notify("Loader", "Could not load " .. name .. ": " .. tostring(err), 4, "alert-triangle")
return
end
local ok, runErr = pcall(fn)
if not ok then
notify("Loader", name .. " error: " .. tostring(runErr), 4, "alert-triangle")
end
end)
end
​local conns = {}
local function setConn(name, signal, callback)
if conns[name] then
pcall(function() conns[name]:Disconnect() end)
conns[name] = nil
end
if signal and type(signal.Connect) == "function" then
local ok, c = pcall(function() return signal:Connect(callback) end)
if ok and c then
conns[name] = c
end
end
end
​local function clearConn(name)
if conns[name] then
pcall(function() conns[name]:Disconnect() end)
conns[name] = nil
end
end
​local Window = WindUI:CreateWindow({
Title = "Universal Boost Hub",
Icon = "rocket",
Author = "by Boost Hub",
Folder = "BoostHub",
Size = UDim2.fromOffset(620, 480),
MinSize = Vector2.new(520, 360),
MaxSize = Vector2.new(900, 640),
TabWidth = 160,
Theme = "Dark",
ToggleKey = Enum.KeyCode.RightShift,
Transparent = true,
Resizable = true,
HideSearchBar = false,
ScrollBarEnabled = true,
User = {
Enabled = true,
Anonymous = false,
Callback = function()
local display = LocalPlayer and LocalPlayer.DisplayName or "Player"
local name = LocalPlayer and LocalPlayer.Name or "Unknown"
notify("Profile", display .. " (@" .. name .. ")", 4, "user")
end
}
})
​pcall(function()
Window:Tag({
Title = "Universal",
Icon = "sparkles",
Color = Color3.fromHex("#30ff6a"),
Radius = 6
})
end)
​local MainTab = Window:Tab({ Title = "Main", Icon = "layout-grid" })
local PlayerTab = Window:Tab({ Title = "Player", Icon = "user" })
local ESPTab = Window:Tab({ Title = "ESP", Icon = "eye" })
local VisualTab = Window:Tab({ Title = "Visual", Icon = "sun" })
local BotsTab = Window:Tab({ Title = "Bots", Icon = "bot" })
local FunTab = Window:Tab({ Title = "Fun", Icon = "sparkles" })
local AnimTab = Window:Tab({ Title = "Animation", Icon = "play" })
local SettingsTab = Window:Tab({ Title = "Settings", Icon = "settings" })
​-- Shared movement & teleport state
local walkSpeedVal = 50
local walkSpeedOn = false
local jumpPowerVal = 100
local jumpPowerOn = false
local hipHeightVal = 2
local hipHeightOn = false
local sprintSpeedVal = 65
local sprintOn = false
local flyVal = 60
local flyOn = false
local spinVal = 20
local tweenSpeedVal = 90
local targetNameInput = ""
local customCoordInput = ""
local waypointNameInput = ""
local savedWaypoints = {}
local defaultGravity = workspace.Gravity
local ghostOn = false
local anchorOn = false
​local function getSpawnPos()
local sp = workspace:FindFirstChildOfClass("SpawnLocation") or workspace:FindFirstChild("SpawnLocation", true)
if sp and sp:IsA("BasePart") then
return sp.Position + Vector3.new(0, 4, 0)
end
return Vector3.new(0, 10, 0)
end
​local function tweenTo(pos)
local char = getChar()
local root = getRoot()
if not (char and root) then
notify("Teleport", "Character not found.", 3, "alert-triangle")
return
end
local startCF = root.CFrame
local goalCF = CFrame.new(pos) * (startCF - startCF.Position)
local dist = (startCF.Position - pos).Magnitude
local duration = math.clamp(dist / math.max(tweenSpeedVal, 1), 0.08, 4)
​task.spawn(function()
local elapsed = 0
while elapsed < duration do
local dt = RunService.RenderStepped:Wait()
elapsed += dt
local alpha = math.clamp(elapsed / duration, 0, 1)
if not (getChar() and getRoot()) then return end
pcall(function()
getChar():PivotTo(startCF:Lerp(goalCF, alpha))
end)
end
end)
end
​-- Main Tab
MainTab:Section({ Title = "Scripts" })
​MainTab:Button({
Title = "Infinite Yield",
Desc = "Fetches and executes the Infinite Yield command script in a background thread so you can run admin utilities, movement tools, and player commands without blocking the UI.",
Callback = function()
runExternal("Infinite Yield", "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source")
end
})
​MainTab:Button({
Title = "Dex Explorer",
Desc = "Downloads and launches Dex Explorer so you can browse workspace instances, inspect properties, examine scripts, and explore the game hierarchy live.",
Callback = function()
runExternal("Dex Explorer", "https://raw.githubusercontent.com/infyiff/backup/main/dex.lua")
end
})
​MainTab:Button({
Title = "SimpleSpy",
Desc = "Loads SimpleSpy to monitor outgoing RemoteEvent and RemoteFunction calls in real time and copy generated call snippets for debugging or testing.",
Callback = function()
runExternal("SimpleSpy", "https://raw.githubusercontent.com/exxtremestuffs/SimpleSpySource/master/SimpleSpy.lua")
end
})
​MainTab:Button({
Title = "CMD-X",
Desc = "Fetches and runs the CMD-X admin command script asynchronously, giving you access to an additional command bar, utility actions, and game controls.",
Callback = function()
runExternal("CMD-X", "https://raw.githubusercontent.com/CMD-X/CMD-X/master/Source")
end
})
​MainTab:Button({
Title = "Fates Admin",
Desc = "Loads Fates Admin in a separate thread so you can use its command interface, quality-of-life shortcuts, and built-in tools alongside the hub.",
Callback = function()
runExternal("Fates Admin", "https://raw.githubusercontent.com/fatesc/fates-admin/main/main.lua")
end
})
​MainTab:Button({
Title = "Nameless Admin",
Desc = "Fetches and executes Nameless Admin from its repository to provide extra commands, client utilities, and interactive features in your current session.",
Callback = function()
runExternal("Nameless Admin", "https://raw.githubusercontent.com/FilteringEnabled/NamelessAdmin/main/Source")
end
})
​MainTab:Section({ Title = "Server" })
​MainTab:Button({
Title = "Rejoin",
Desc = "Reconnects you back into the current server instance when multiple players are present, or triggers a clean rejoin flow back into the place if you are alone.",
Callback = function()
if #Players:GetPlayers() <= 1 then
pcall(function() LocalPlayer:Kick("\nRejoining...") end)
task.wait()
pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
else
pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
end
end
})
​MainTab:Button({
Title = "Small Server Hop",
Desc = "Queries the Roblox public servers API in ascending order, skips the current server and full instances, and teleports you into the lowest-population open server found.",
Callback = function()
notify("Server Hop", "Finding smallest server...", 3, "refresh-cw")
task.spawn(function()
local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
local body = safeGet(url)
if not body then
notify("Server Hop", "Could not fetch servers.", 4, "alert-triangle")
return
end
local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
notify("Server Hop", "Could not read server list.", 4, "alert-triangle")
return
end
local best
for _, srv in ipairs(data.data) do
if type(srv) == "table" and srv.id ~= game.JobId and type(srv.playing) == "number" and type(srv.maxPlayers) == "number" and srv.playing < srv.maxPlayers then
if not best or srv.playing < best.playing then
best = srv
end
end
end
if best and best.id then
notify("Server Hop", ("Joining server (%d/%d)"):format(best.playing, best.maxPlayers), 3, "refresh-cw")
pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, best.id, LocalPlayer) end)
else
notify("Server Hop", "No other server found.", 4, "alert-triangle")
end
end)
end
})
​MainTab:Button({
Title = "Copy Place ID",
Desc = "Copies the current game's numeric PlaceId to your clipboard so you can easily share or bookmark the experience.",
Callback = function()
if type(setclipboard) == "function" then
pcall(function() setclipboard(tostring(game.PlaceId)) end)
notify("Copied", "PlaceId copied: " .. tostring(game.PlaceId), 3, "clipboard")
else
notify("Info", "PlaceId: " .. tostring(game.PlaceId), 4, "info")
end
end
})
​MainTab:Button({
Title = "Copy Job ID",
Desc = "Copies the exact server instance JobId to your clipboard so friends or alts can join the same server.",
Callback = function()
if type(setclipboard) == "function" then
pcall(function() setclipboard(tostring(game.JobId)) end)
notify("Copied", "JobId copied to clipboard.", 3, "clipboard")
else
notify("Info", "JobId: " .. tostring(game.JobId), 4, "info")
end
end
})
​-- Player Tab
PlayerTab:Section({ Title = "Movement" })
​PlayerTab:Slider({
Title = "WalkSpeed",
Desc = "Sets the target movement speed value between 16 and 300 studs per second that gets applied while Enable WalkSpeed is turned on.",
Step = 1,
Value = { Min = 16, Max = 300, Default = 50 },
Callback = function(v)
walkSpeedVal = tonumber(v) or walkSpeedVal
end
})
​PlayerTab:Toggle({
Title = "Enable WalkSpeed",
Desc = "Continuously enforces your chosen WalkSpeed value on your Humanoid every Heartbeat, and restores normal walking speed (16) when toggled off.",
Value = false,
Callback = function(v)
walkSpeedOn = v
if not v then
local hum = getHum()
if hum then pcall(function() hum.WalkSpeed = 16 end) end
end
end
})
​PlayerTab:Slider({
Title = "JumpPower",
Desc = "Sets the target jump power value between 50 and 400 used by your character when Enable JumpPower is active.",
Step = 1,
Value = { Min = 50, Max = 400, Default = 100 },
Callback = function(v)
jumpPowerVal = tonumber(v) or jumpPowerVal
end
})
​PlayerTab:Toggle({
Title = "Enable JumpPower",
Desc = "Enables UseJumpPower and continuously applies your selected JumpPower value each Heartbeat, resetting back to 50 when disabled.",
Value = false,
Callback = function(v)
jumpPowerOn = v
if not v then
local hum = getHum()
if hum then pcall(function() hum.JumpPower = 50 end) end
end
end
})
​PlayerTab:Slider({
Title = "Hip Height (R15)",
Desc = "Sets the vertical hip height offset (0 to 10) for R15 avatars when Enable Hip Height is active so your character floats above or sits closer to the ground.",
Step = 0.1,
Value = { Min = 0, Max = 10, Default = 2 },
Callback = function(v)
hipHeightVal = tonumber(v) or hipHeightVal
end
})
​PlayerTab:Toggle({
Title = "Enable Hip Height",
Desc = "Applies your configured Hip Height value to R15 characters continuously and resets it back to 2 when toggled off.",
Value = false,
Callback = function(v)
hipHeightOn = v
if not v then
local hum = getHum()
if hum and hum.RigType == Enum.HumanoidRigType.R15 then
pcall(function() hum.HipHeight = 2 end)
end
end
end
})
​PlayerTab:Slider({
Title = "Sprint Speed",
Desc = "Sets the temporary movement speed (20 to 250) used while holding LeftShift with Sprint enabled.",
Step = 1,
Value = { Min = 20, Max = 250, Default = 65 },
Callback = function(v)
sprintSpeedVal = tonumber(v) or sprintSpeedVal
end
})
​PlayerTab:Toggle({
Title = "Sprint (Hold LeftShift)",
Desc = "Boosts your WalkSpeed to Sprint Speed while holding LeftShift and returns to your normal or custom WalkSpeed when released.",
Value = false,
Callback = function(v)
sprintOn = v
if not v then
local hum = getHum()
if hum then
pcall(function() hum.WalkSpeed = walkSpeedOn and walkSpeedVal or 16 end)
end
end
end
})
​setConn("stats_loop", RunService.Heartbeat, function()
local hum = getHum()
if not hum then return end
local sprinting = sprintOn and not isTyping() and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
if sprinting then
pcall(function() hum.WalkSpeed = sprintSpeedVal end)
elseif walkSpeedOn then
pcall(function() hum.WalkSpeed = walkSpeedVal end)
end
if jumpPowerOn then
pcall(function()
hum.UseJumpPower = true
hum.JumpPower = jumpPowerVal
end)
end
if hipHeightOn and hum.RigType == Enum.HumanoidRigType.R15 then
pcall(function() hum.HipHeight = hipHeightVal end)
end
end)
​PlayerTab:Slider({
Title = "Gravity",
Desc = "Adjusts workspace gravity anywhere from 0 (zero-gravity floating) up to 400 to change how fast your character falls and arcs through the air.",
Step = 1,
Value = { Min = 0, Max = 400, Default = math.floor(defaultGravity) },
Callback = function(v)
local n = tonumber(v)
if n then
pcall(function() workspace.Gravity = n end)
end
end
})
​PlayerTab:Toggle({
Title = "Infinite Jump",
Desc = "Listens for jump requests and forces your Humanoid into the Jumping state on demand so you can jump again mid-air without touching ground.",
Value = false,
Callback = function(v)
if v then
setConn("inf_jump", UserInputService.JumpRequest, function()
local hum = getHum()
if hum then
pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
end
end)
else
clearConn("inf_jump")
end
end
})
​PlayerTab:Toggle({
Title = "Noclip",
Desc = "Runs during Stepped to turn off CanCollide on all BaseParts in your character, letting you pass through walls, obstacles, and tight geometry.",
Value = false,
Callback = function(v)
if v then
setConn("noclip", RunService.Stepped, function()
local char = getChar()
if not char then return end
for _, part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") and part.CanCollide then
pcall(function() part.CanCollide = false end)
end
end
end)
else
clearConn("noclip")
end
end
})
​PlayerTab:Section({ Title = "Fly" })
​local bvObj, bgObj
​local function stopFly()
clearConn("fly")
if bvObj then pcall(function() bvObj:Destroy() end) bvObj = nil end
if bgObj then pcall(function() bgObj:Destroy() end) bgObj = nil end
local hum = getHum()
if hum then pcall(function() hum.PlatformStand = false end) end
end
​local function startFly()
setConn("fly", RunService.RenderStepped, function()
local root = getRoot()
local hum = getHum()
local cam = workspace.CurrentCamera
if not (root and hum and cam) then return end
​if not bvObj or bvObj.Parent ~= root then
if bvObj then pcall(function() bvObj:Destroy() end) end
bvObj = Instance.new("BodyVelocity")
bvObj.MaxForce = Vector3.new(1e9, 1e9, 1e9)
bvObj.Velocity = Vector3.zero
bvObj.Parent = root
end
​if not bgObj or bgObj.Parent ~= root then
if bgObj then pcall(function() bgObj:Destroy() end) end
bgObj = Instance.new("BodyGyro")
bgObj.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
bgObj.P = 1e4
bgObj.D = 100
bgObj.Parent = root
end
​pcall(function() hum.PlatformStand = true end)
​local look = cam.CFrame.LookVector
local right = cam.CFrame.RightVector
local flatLook = Vector3.new(look.X, 0, look.Z)
local flatRight = Vector3.new(right.X, 0, right.Z)
flatLook = flatLook.Magnitude > 0 and flatLook.Unit or Vector3.new(0, 0, -1)
flatRight = flatRight.Magnitude > 0 and flatRight.Unit or Vector3.new(1, 0, 0)
​local md = hum.MoveDirection
local dir = look * md:Dot(flatLook) + right * md:Dot(flatRight)
if not isTyping() then
if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
end
​pcall(function()
bvObj.Velocity = dir * flyVal
bgObj.CFrame = cam.CFrame
end)
end)
end
​PlayerTab:Slider({
Title = "Fly Speed",
Desc = "Controls flight velocity between 10 and 300 studs per second when Fly is toggled on, supporting movement direction, Space up, and LeftControl down.",
Step = 1,
Value = { Min = 10, Max = 300, Default = 60 },
Callback = function(v)
flyVal = tonumber(v) or flyVal
end
})
​PlayerTab:Toggle({
Title = "Fly",
Desc = "Attaches BodyVelocity and BodyGyro to your root part, sets PlatformStand, and steers you along your camera and movement input until turned off.",
Value = false,
Callback = function(v)
flyOn = v
if v then startFly() else stopFly() end
end
})
​PlayerTab:Section({ Title = "Protection" })
​PlayerTab:Toggle({
Title = "Anti AFK",
Desc = "Hooks LocalPlayer.Idled and simulates a right-click input with VirtualUser whenever Roblox fires the idle prompt so you stay connected longer.",
Value = false,
Callback = function(v)
if v then
setConn("anti_afk", LocalPlayer.Idled, function()
pcall(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new())
end)
end)
else
clearConn("anti_afk")
end
end
})
​PlayerTab:Toggle({
Title = "Anti Fling",
Desc = "Disables collisions on other players' character parts each Stepped frame and zeroes extreme linear or angular velocity spikes on your root part while not flying.",
Value = false,
Callback = function(v)
if v then
setConn("anti_fling", RunService.Stepped, function()
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
for _, part in ipairs(plr.Character:GetDescendants()) do
if part:IsA("BasePart") and part.CanCollide then
pcall(function() part.CanCollide = false end)
end
end
end
end
local root = getRoot()
if root and not flyOn then
pcall(function()
if root.AssemblyLinearVelocity.Magnitude > 150 or root.AssemblyAngularVelocity.Magnitude > 50 then
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
end
end)
end
end)
else
clearConn("anti_fling")
end
end
})
​local safeCF
PlayerTab:Toggle({
Title = "Anti Void",
Desc = "Saves your last grounded CFrame while standing on a floor and teleports you back up safely if you fall near FallenPartsDestroyHeight.",
Value = false,
Callback = function(v)
if v then
setConn("anti_void", RunService.Heartbeat, function()
local root = getRoot()
local hum = getHum()
if not (root and hum) then return end
pcall(function()
if hum.FloorMaterial ~= Enum.Material.Air then
safeCF = root.CFrame
elseif safeCF and root.Position.Y < workspace.FallenPartsDestroyHeight + 100 then
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = safeCF + Vector3.new(0, 5, 0)
end
end)
end)
else
clearConn("anti_void")
end
end
})
​PlayerTab:Section({ Title = "Character" })
​PlayerTab:Toggle({
Title = "God Mode",
Desc = "Monitors your Humanoid every Heartbeat and keeps Health topped up to MaxHealth whenever you are alive and take damage.",
Value = false,
Callback = function(v)
if v then
setConn("god_mode", RunService.Heartbeat, function()
local hum = getHum()
if hum and hum.Health > 0 and hum.Health < hum.MaxHealth then
pcall(function() hum.Health = hum.MaxHealth end)
end
end)
else
clearConn("god_mode")
end
end
})
​PlayerTab:Toggle({
Title = "Ghost Mode",
Desc = "Sets LocalTransparencyModifier to 0.85 across all parts of your character so your avatar appears semi-transparent locally.",
Value = false,
Callback = function(v)
ghostOn = v
if v then
setConn("ghost", RunService.RenderStepped, function()
local char = getChar()
if not char then return end
for _, part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") then
pcall(function() part.LocalTransparencyModifier = 0.85 end)
end
end
end)
else
clearConn("ghost")
local char = getChar()
if char then
for _, part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") then
pcall(function() part.LocalTransparencyModifier = 0 end)
end
end
end
end
end
})
​PlayerTab:Toggle({
Title = "Anchor Character",
Desc = "Anchors your character's root part in place so physics, knockback, and moving platforms cannot push you around.",
Value = false,
Callback = function(v)
anchorOn = v
local root = getRoot()
if root then
pcall(function() root.Anchored = v end)
end
end
})
​PlayerTab:Slider({
Title = "Spin Speed",
Desc = "Sets the rotation angle step in degrees (1 to 100) applied per Heartbeat to your character root while Spin is toggled on.",
Step = 1,
Value = { Min = 1, Max = 100, Default = 20 },
Callback = function(v)
spinVal = tonumber(v) or spinVal
end
})
​PlayerTab:Toggle({
Title = "Spin",
Desc = "Continuously rotates your character around the vertical axis each Heartbeat using the configured Spin Speed.",
Value = false,
Callback = function(v)
if v then
setConn("spin", RunService.Heartbeat, function()
local root = getRoot()
if root then
pcall(function()
root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(spinVal), 0)
end)
end
end)
else
clearConn("spin")
end
end
})
​PlayerTab:Button({
Title = "Full Heal",
Desc = "Immediately restores your Humanoid's Health back to its current MaxHealth value.",
Callback = function()
local hum = getHum()
if hum then pcall(function() hum.Health = hum.MaxHealth end) end
end
})
​PlayerTab:Button({
Title = "Sit",
Desc = "Sets Humanoid.Sit to true on your current character so you sit down immediately wherever you are standing.",
Callback = function()
local hum = getHum()
if hum then pcall(function() hum.Sit = true end) end
end
})
​PlayerTab:Section({ Title = "Target & Teleport" })
​local function findPlayer(name)
local q = tostring(name or ""):lower()
if q == "" then return nil end
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer then
if plr.Name:lower():sub(1, #q) == q or plr.DisplayName:lower():sub(1, #q) == q then
return plr
end
end
end
return nil
end
​PlayerTab:Input({
Title = "Player Name",
Desc = "Enter the start of another player's username or display name to match them for Teleport, Tween, Follow, and Spectate actions.",
Value = "",
Placeholder = "Username",
Callback = function(v)
targetNameInput = v
end
})
​PlayerTab:Button({
Title = "Teleport to Player",
Desc = "Instantly places your character slightly behind the matched target player's root part.",
Callback = function()
local plr = findPlayer(targetNameInput)
local tRoot = plr and plr.Character and (plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character.PrimaryPart)
local myRoot = getRoot()
if myRoot and tRoot then
pcall(function() myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3) end)
else
notify("Teleport", "Player not found.", 3, "alert-triangle")
end
end
})
​PlayerTab:Button({
Title = "Tween to Player",
Desc = "Smoothly glides your character toward the matched player's current position using your configured Tween Speed.",
Callback = function()
local plr = findPlayer(targetNameInput)
local tRoot = plr and plr.Character and (plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character.PrimaryPart)
if tRoot then
tweenTo(tRoot.Position + Vector3.new(0, 2, 0))
else
notify("Tween", "Player not found.", 3, "alert-triangle")
end
end
})
​PlayerTab:Toggle({
Title = "Follow Player",
Desc = "Continuously keeps your character positioned right behind the matched player each Heartbeat until toggled off.",
Value = false,
Callback = function(v)
if v then
setConn("follow_plr", RunService.Heartbeat, function()
local plr = findPlayer(targetNameInput)
local tRoot = plr and plr.Character and (plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character.PrimaryPart)
local myRoot = getRoot()
if myRoot and tRoot then
pcall(function()
myRoot.AssemblyLinearVelocity = Vector3.zero
myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
end)
end
end)
else
clearConn("follow_plr")
end
end
})
​PlayerTab:Toggle({
Title = "Spectate Player",
Desc = "Switches your camera subject to the matched player's Humanoid while active, and returns camera control back to your own Humanoid when disabled.",
Value = false,
Callback = function(v)
local cam = workspace.CurrentCamera
if not cam then return end
if v then
local plr = findPlayer(targetNameInput)
local tHum = plr and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
if tHum then
pcall(function() cam.CameraSubject = tHum end)
else
notify("Spectate", "Player not found.", 3, "alert-triangle")
end
else
local myHum = getHum()
if myHum then pcall(function() cam.CameraSubject = myHum end) end
end
end
})
​PlayerTab:Slider({
Title = "Tween Speed",
Desc = "Controls how fast smooth teleports move your character in studs per second (20 to 500) for Tween to Player, Coordinates, and Waypoints.",
Step = 10,
Value = { Min = 20, Max = 500, Default = 90 },
Callback = function(v)
tweenSpeedVal = tonumber(v) or tweenSpeedVal
end
})
​PlayerTab:Toggle({
Title = "Click Teleport",
Desc = "When enabled, holding LeftControl and left-clicking in the world teleports your character 3 studs above the mouse hit position.",
Value = false,
Callback = function(v)
if v then
setConn("click_tp", UserInputService.InputBegan, function(input, gp)
if gp or isTyping() then return end
if input.UserInputType == Enum.UserInputType.MouseButton1 and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
local root = getRoot()
local ok, mouse = pcall(function() return LocalPlayer:GetMouse() end)
if root and ok and mouse and mouse.Hit then
pcall(function() root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0)) end)
end
end
end)
else
clearConn("click_tp")
end
end
})
​PlayerTab:Button({
Title = "Go to Spawn",
Desc = "Smoothly moves your character back to the map's SpawnLocation (or world origin if no SpawnLocation exists).",
Callback = function()
tweenTo(getSpawnPos())
end
})
​PlayerTab:Button({
Title = "Teleport Up 50 Studs",
Desc = "Moves your character 50 studs straight upward from your current position to escape enclosures or reach elevated ledges.",
Callback = function()
local root = getRoot()
if root then
tweenTo(root.Position + Vector3.new(0, 50, 0))
end
end
})
​PlayerTab:Input({
Title = "Custom Coordinates (x, y, z)",
Desc = "Enter target world coordinates formatted as x, y, z (for example: 0, 25, 0) to teleport there.",
Value = "",
Placeholder = "0, 25, 0",
Callback = function(v)
customCoordInput = v
end
})
​PlayerTab:Button({
Title = "Teleport to Coordinates",
Desc = "Parses the x, y, z values entered in Custom Coordinates and smoothly moves your character to that exact world location.",
Callback = function()
local x, y, z = string.match(tostring(customCoordInput or ""), "^%s*(%-?[%d%.]+)%s*,%s*(%-?[%d%.]+)%s*,%s*(%-?[%d%.]+)%s*$")
if x and y and z then
tweenTo(Vector3.new(tonumber(x), tonumber(y), tonumber(z)))
else
notify("Teleport", "Use format: x, y, z", 4, "alert-triangle")
end
end
})
​PlayerTab:Input({
Title = "Waypoint Name",
Desc = "Type a name (such as base or shop) to save or recall a custom map location during this session.",
Value = "",
Placeholder = "e.g. base",
Callback = function(v)
waypointNameInput = v
end
})
​PlayerTab:Button({
Title = "Save Current Waypoint",
Desc = "Stores your character's current CFrame under the entered Waypoint Name so you can return to it anytime.",
Callback = function()
local root = getRoot()
if not root then return end
local name = tostring(waypointNameInput or "")
if name == "" then name = "default" end
savedWaypoints[name] = root.CFrame
notify("Waypoints", "Saved waypoint: " .. name, 3, "map-pin")
end
})
​PlayerTab:Button({
Title = "Teleport to Waypoint",
Desc = "Smoothly moves your character back to the saved position matching your entered Waypoint Name.",
Callback = function()
local name = tostring(waypointNameInput or "")
if name == "" then name = "default" end
local cf = savedWaypoints[name]
if cf then
tweenTo(cf.Position)
else
notify("Waypoints", "No saved waypoint named '" .. name .. "'.", 3, "alert-triangle")
end
end
})
​PlayerTab:Section({ Title = "Misc" })
​PlayerTab:Button({
Title = "Reset Character",
Desc = "Sets your Humanoid's Health to 0 so your character resets and respawns cleanly.",
Callback = function()
local hum = getHum()
if hum then pcall(function() hum.Health = 0 end) end
end
})
​PlayerTab:Button({
Title = "Reset Movement",
Desc = "Resets your character's WalkSpeed back to 16, JumpPower back to 50, HipHeight to 2, and workspace Gravity back to its default value.",
Callback = function()
local hum = getHum()
if hum then
pcall(function()
hum.WalkSpeed = 16
hum.JumpPower = 50
if hum.RigType == Enum.HumanoidRigType.R15 then
hum.HipHeight = 2
end
end)
end
pcall(function() workspace.Gravity = defaultGravity end)
notify("Player", "Reset movement settings.", 3, "rotate-ccw")
end
})
​-- ESP Tab
local espHolder = Instance.new("Folder")
espHolder.Name = "BoostHubESP"
pcall(function()
espHolder.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
end)
​local showPlayerNames = false
local showNPCNames = false
local playerESPColor = Color3.fromRGB(255, 70, 70)
​local function makeESP(getColor, rate, namesEnabled, collectTargets)
local items = {}
local loopConn
local lastScan = 0
​local function removeTarget(model)
local entry = items[model]
if entry then
if entry.hl then pcall(function() entry.hl:Destroy() end) end
if entry.bb then pcall(function() entry.bb:Destroy() end) end
items[model] = nil
end
end
​local function addTarget(model, title)
local anchor = model:FindFirstChild("Head") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
if not anchor then return end
​local c = getColor()
local hl = Instance.new("Highlight")
hl.Adornee = model
hl.FillColor = c
hl.OutlineColor = Color3.new(1, 1, 1)
hl.FillTransparency = 0.6
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl.Parent = espHolder
​local bb = Instance.new("BillboardGui")
bb.Adornee = anchor
bb.Size = UDim2.fromOffset(200, 30)
bb.StudsOffset = Vector3.new(0, 2.5, 0)
bb.AlwaysOnTop = true
bb.Enabled = namesEnabled()
bb.Parent = espHolder
​local lbl = Instance.new("TextLabel")
lbl.BackgroundTransparency = 1
lbl.Size = UDim2.fromScale(1, 1)
lbl.TextColor3 = c
lbl.TextStrokeTransparency = 0.3
lbl.TextSize = 14
lbl.Font = Enum.Font.GothamBold
lbl.Parent = bb
​items[model] = { hl = hl, bb = bb, lbl = lbl, title = title, anchor = anchor }
end
​local function refreshNames()
local show = namesEnabled()
for _, entry in pairs(items) do
if entry.bb then pcall(function() entry.bb.Enabled = show end) end
end
end
​local function refreshColors()
local c = getColor()
for _, entry in pairs(items) do
if entry.hl then pcall(function() entry.hl.FillColor = c end) end
if entry.lbl then pcall(function() entry.lbl.TextColor3 = c end) end
end
end
​local function start()
if loopConn then return end
loopConn = RunService.RenderStepped:Connect(function()
local now = os.clock()
if now - lastScan >= rate then
lastScan = now
local found = collectTargets()
for model in pairs(items) do
if not found[model] or not model.Parent then
removeTarget(model)
end
end
for model, name in pairs(found) do
if not items[model] then
addTarget(model, name)
end
end
end
​local root = getRoot()
local show = namesEnabled()
for model, entry in pairs(items) do
if entry.bb then pcall(function() entry.bb.Enabled = show end) end
if show and entry.anchor and entry.anchor.Parent and entry.lbl then
pcall(function()
local hum = model:FindFirstChildOfClass("Humanoid")
local dist = root and math.floor((entry.anchor.Position - root.Position).Magnitude) or 0
local hp = hum and (" | " .. math.floor(hum.Health) .. " HP") or ""
entry.lbl.Text = ("%s [%dm]%s"):format(entry.title, dist, hp)
end)
end
end
end)
end
​local function stop()
if loopConn then
pcall(function() loopConn:Disconnect() end)
loopConn = nil
end
for model in pairs(items) do
removeTarget(model)
end
end
​return { start = start, stop = stop, refreshNames = refreshNames, refreshColors = refreshColors }
end
​local playerESP = makeESP(function() return playerESPColor end, 0.25, function() return showPlayerNames end, function()
local t = {}
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
t[plr.Character] = plr.DisplayName
end
end
return t
end)
​local npcESP = makeESP(function() return Color3.fromRGB(255, 200, 60) end, 2, function() return showNPCNames end, function()
local t = {}
for _, d in ipairs(workspace:GetDescendants()) do
if d:IsA("Humanoid") and d.Health > 0 then
local m = d.Parent
if m and m:IsA("Model") and m ~= getChar() and not Players:GetPlayerFromCharacter(m) then
t[m] = m.Name
end
end
end
return t
end)
​ESPTab:Section({ Title = "Players" })
​ESPTab:Toggle({
Title = "Player ESP",
Value = false,
Desc = "Displays AlwaysOnTop highlights on other players' characters and tracks players joining, leaving, or respawning; floating tags stay hidden unless ESP Players Name is enabled.",
Callback = function(v)
if v then playerESP.start() else playerESP.stop() end
end
})
​ESPTab:Toggle({
Title = "ESP Players Name",
Value = false,
Desc = "Toggles visibility of floating BillboardGui labels above highlighted players showing their display name, distance in studs, and current health (off by default).",
Callback = function(v)
showPlayerNames = v
playerESP.refreshNames()
end
})
​ESPTab:Colorpicker({
Title = "Player ESP Color",
Desc = "Changes the highlight fill and name label color used for Player ESP in real time.",
Default = playerESPColor,
Callback = function(color)
if typeof(color) == "Color3" then
playerESPColor = color
playerESP.refreshColors()
end
end
})
​ESPTab:Section({ Title = "NPCs" })
​ESPTab:Toggle({
Title = "NPC ESP",
Value = false,
Desc = "Scans workspace models with living Humanoids that are not players or your own character and highlights them through walls; labels stay off unless ESP NPC Names is enabled.",
Callback = function(v)
if v then npcESP.start() else npcESP.stop() end
end
})
​ESPTab:Toggle({
Title = "ESP NPC Names",
Value = false,
Desc = "Toggles floating BillboardGui labels above detected NPCs displaying their model name, distance, and health when enabled (hidden by default).",
Callback = function(v)
showNPCNames = v
npcESP.refreshNames()
end
})
​-- Visual Tab
local savedLighting = {
Brightness = Lighting.Brightness,
ClockTime = Lighting.ClockTime,
FogEnd = Lighting.FogEnd,
FogStart = Lighting.FogStart,
Ambient = Lighting.Ambient,
OutdoorAmbient = Lighting.OutdoorAmbient,
GlobalShadows = Lighting.GlobalShadows
}
​local fullbrightOn = false
local noFogOn = false
local shaderEffects = {}
local skyBackup = nil
local xrayBackup = {}
local freecamSpeedVal = 60
​local function applyVisuals()
if fullbrightOn then
pcall(function()
Lighting.Brightness = 2
Lighting.ClockTime = 14
Lighting.Ambient = Color3.new(1, 1, 1)
Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
Lighting.GlobalShadows = false
end)
end
if noFogOn then
pcall(function()
Lighting.FogStart = 1e9
Lighting.FogEnd = 1e9
for _, c in ipairs(Lighting:GetChildren()) do
if c:IsA("Atmosphere") then
c.Density = 0
end
end
end)
end
end
​local function syncVisualLoop()
if fullbrightOn or noFogOn then
applyVisuals()
setConn("visuals", RunService.RenderStepped, applyVisuals)
else
clearConn("visuals")
pcall(function()
for k, v in pairs(savedLighting) do
Lighting[k] = v
end
end)
end
end
​VisualTab:Section({ Title = "Graphics" })
​VisualTab:Toggle({
Title = "Anti Lag",
Value = false,
Desc = "Lowers rendering quality when supported, turns off global shadows, converts workspace BaseParts to SmoothPlastic with zero reflectance, disables effects, and hides decals/textures.",
Callback = function(v)
if v then
pcall(function()
if type(settings) == "function" and settings().Rendering then
settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end
Lighting.GlobalShadows = false
for _, obj in ipairs(workspace:GetDescendants()) do
if obj:IsA("BasePart") then
obj.Material = Enum.Material.SmoothPlastic
obj.Reflectance = 0
elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Smoke") or obj:IsA("Fire") then
obj.Enabled = false
elseif obj:IsA("Decal") or obj:IsA("Texture") then
obj.Transparency = 1
end
end
end)
notify("Visual", "Anti Lag enabled.", 3, "zap")
else
pcall(function()
if type(settings) == "function" and settings().Rendering then
settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
end
Lighting.GlobalShadows = savedLighting.GlobalShadows
end)
notify("Visual", "Anti Lag disabled.", 3, "zap")
end
end
})
​VisualTab:Toggle({
Title = "No Fog",
Value = false,
Desc = "Pushes Lighting FogStart and FogEnd far out and sets Atmosphere density to 0 each RenderStepped frame so distant visibility isn't blocked by fog.",
Callback = function(v)
noFogOn = v
syncVisualLoop()
end
})
​VisualTab:Toggle({
Title = "Fullbright",
Value = false,
Desc = "Keeps Lighting brightness at 2, ClockTime at 14, ambient and outdoor ambient white, and global shadows off while active, restoring saved lighting values when turned off.",
Callback = function(v)
fullbrightOn = v
syncVisualLoop()
end
})
​VisualTab:Toggle({
Title = "Remove Skybox",
Value = false,
Desc = "Temporarily removes the active Sky instance from Lighting for a clean void backdrop and restores it when toggled off.",
Callback = function(v)
if v then
local sky = Lighting:FindFirstChildOfClass("Sky")
if sky then
skyBackup = sky
pcall(function() sky.Parent = nil end)
end
elseif skyBackup then
pcall(function() skyBackup.Parent = Lighting end)
skyBackup = nil
end
end
})
​VisualTab:Slider({
Title = "Time of Day",
Desc = "Sets Lighting.ClockTime anywhere from 0 (midnight) to 24 so you can inspect the map under custom daylight or night conditions.",
Step = 0.5,
Value = { Min = 0, Max = 24, Default = 14 },
Callback = function(v)
local n = tonumber(v)
if n then
pcall(function() Lighting.ClockTime = n end)
end
end
})
​VisualTab:Toggle({
Title = "Shaders",
Value = false,
Desc = "Adds warm ColorCorrectionEffect, BloomEffect, and SunRaysEffect lighting post-effects when enabled, and cleans up all created shader instances when toggled off.",
Callback = function(v)
for _, eff in ipairs(shaderEffects) do
pcall(function() eff:Destroy() end)
end
table.clear(shaderEffects)
​if v then
pcall(function()
local cc = Instance.new("ColorCorrectionEffect")
cc.Brightness = 0.04
cc.Contrast = 0.18
cc.Saturation = 0.25
cc.TintColor = Color3.fromRGB(255, 248, 240)
cc.Parent = Lighting
​local bloom = Instance.new("BloomEffect")
bloom.Intensity = 0.45
bloom.Size = 24
bloom.Threshold = 1.1
bloom.Parent = Lighting
​local sun = Instance.new("SunRaysEffect")
sun.Intensity = 0.15
sun.Spread = 0.6
sun.Parent = Lighting
​table.insert(shaderEffects, cc)
table.insert(shaderEffects, bloom)
table.insert(shaderEffects, sun)
end)
notify("Visual", "Shaders enabled.", 3, "sparkles")
else
notify("Visual", "Shaders disabled.", 3, "sparkles")
end
end
})
​VisualTab:Section({ Title = "World & Camera" })
​VisualTab:Toggle({
Title = "X-Ray World",
Value = false,
Desc = "Sets LocalTransparencyModifier to 0.55 on surrounding world parts so you can see hidden rooms, tunnels, and items through walls.",
Callback = function(v)
if v then
table.clear(xrayBackup)
local char = getChar()
for _, obj in ipairs(workspace:GetDescendants()) do
if obj:IsA("BasePart") and (not char or not obj:IsDescendantOf(char)) then
xrayBackup[obj] = obj.LocalTransparencyModifier
pcall(function() obj.LocalTransparencyModifier = 0.55 end)
end
end
else
for obj, orig in pairs(xrayBackup) do
if obj and obj.Parent then
pcall(function() obj.LocalTransparencyModifier = orig end)
end
end
table.clear(xrayBackup)
end
end
})
​VisualTab:Toggle({
Title = "Hide Other Players",
Value = false,
Desc = "Makes other players' character parts locally invisible each RenderStepped frame to reduce visual clutter and boost FPS in crowded servers.",
Callback = function(v)
if v then
setConn("hide_others", RunService.RenderStepped, function()
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
for _, part in ipairs(plr.Character:GetDescendants()) do
if part:IsA("BasePart") then
pcall(function() part.LocalTransparencyModifier = 1 end)
end
end
end
end
end)
else
clearConn("hide_others")
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
for _, part in ipairs(plr.Character:GetDescendants()) do
if part:IsA("BasePart") then
pcall(function() part.LocalTransparencyModifier = 0 end)
end
end
end
end
end
end
})
​VisualTab:Slider({
Title = "Field of View",
Desc = "Adjusts the current camera's FieldOfView between 30 and 120 degrees to narrow in on distant targets or widen your peripheral view.",
Step = 1,
Value = { Min = 30, Max = 120, Default = 70 },
Callback = function(v)
local n = tonumber(v)
if n and workspace.CurrentCamera then
pcall(function() workspace.CurrentCamera.FieldOfView = n end)
end
end
})
​VisualTab:Slider({
Title = "Max Zoom Distance",
Desc = "Sets LocalPlayer.CameraMaxZoomDistance between 10 and 500 studs so you can zoom your third-person camera much farther out.",
Step = 5,
Value = { Min = 10, Max = 500, Default = 128 },
Callback = function(v)
local n = tonumber(v)
if n and LocalPlayer then
pcall(function() LocalPlayer.CameraMaxZoomDistance = n end)
end
end
})
​local savedCamType, savedCamSubj
local function stopFreecam()
clearConn("freecam_move")
clearConn("freecam_rot")
local cam = workspace.CurrentCamera
if cam then
pcall(function()
cam.CameraType = savedCamType or Enum.CameraType.Custom
cam.CameraSubject = savedCamSubj or getHum()
end)
end
end
​VisualTab:Slider({
Title = "Freecam Speed",
Desc = "Controls how fast the detached Freecam moves (10 to 300) when flying around the map; hold LeftShift for a 3x speed boost.",
Step = 5,
Value = { Min = 10, Max = 300, Default = 60 },
Callback = function(v)
freecamSpeedVal = tonumber(v) or freecamSpeedVal
end
})
​VisualTab:Toggle({
Title = "Freecam",
Value = false,
Desc = "Detaches the camera from your character so you can fly freely using WASD, Space/LeftControl, mouse look, and LeftShift boost.",
Callback = function(v)
if not v then
stopFreecam()
return
end
local cam = workspace.CurrentCamera
if not cam then return end
savedCamType = cam.CameraType
savedCamSubj = cam.CameraSubject
local rot = cam.CFrame
pcall(function() cam.CameraType = Enum.CameraType.Scriptable end)
​setConn("freecam_rot", UserInputService.InputChanged, function(input)
if input.UserInputType == Enum.UserInputType.MouseMovement and not isTyping() then
rot = rot * CFrame.Angles(0, -input.Delta.X * 0.0035, 0) * CFrame.Angles(-input.Delta.Y * 0.0035, 0, 0)
end
end)
​setConn("freecam_move", RunService.RenderStepped, function(dt)
local dir = Vector3.zero
if not isTyping() then
if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += rot.LookVector end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= rot.LookVector end
if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += rot.RightVector end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= rot.RightVector end
if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
end
local boost = (not isTyping() and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)) and 3 or 1
rot = rot + dir * freecamSpeedVal * boost * dt
pcall(function() cam.CFrame = rot end)
end)
end
})
​-- Bots Tab
local botFolder = Instance.new("Folder")
botFolder.Name = "BoostHubBots"
botFolder.Parent = workspace
​local npcMap = {}
local targetMap = {}
local selectedNPC = ""
local selectedTarget = ""
local selectedBotTask = "Follow Me"
local botSpeedVal = 24
local bots = {}
local morphClone
local origParts = {}
​local function getNPCs()
local names = {}
table.clear(npcMap)
for _, d in ipairs(workspace:GetDescendants()) do
if d:IsA("Humanoid") and d.Health > 0 then
local m = d.Parent
if m and m:IsA("Model") and m ~= getChar() and m ~= morphClone and not m:IsDescendantOf(botFolder) and not Players:GetPlayerFromCharacter(m) then
local label = ("%s [%d]"):format(m.Name, #names + 1)
npcMap[label] = m
table.insert(names, label)
end
end
end
return names
end
​local function getTargets()
local names = {}
table.clear(targetMap)
for _, plr in ipairs(Players:GetPlayers()) do
if plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") then
local label = "[Player] " .. plr.Name
targetMap[label] = plr.Character
table.insert(names, label)
end
end
for _, d in ipairs(workspace:GetDescendants()) do
if d:IsA("Humanoid") and d.Health > 0 then
local m = d.Parent
if m and m:IsA("Model") and m ~= getChar() and m ~= morphClone and not m:IsDescendantOf(botFolder) and not Players:GetPlayerFromCharacter(m) then
local label = ("[NPC] %s [%d]"):format(m.Name, #names + 1)
targetMap[label] = m
table.insert(names, label)
end
end
end
return names
end
​local function cloneRig(src, newName)
local ok, clone = pcall(function()
src.Archivable = true
local c = src:Clone()
src.Archivable = false
return c
end)
if not ok or not clone then return nil end
clone.Name = newName
for _, d in ipairs(clone:GetDescendants()) do
if d:IsA("Script") or d:IsA("LocalScript") then
pcall(function() d:Destroy() end)
elseif d:IsA("BasePart") then
pcall(function() d.Anchored = false end)
end
end
return clone
end
​local function setSelfVisible(visible)
local char = getChar()
if not char then return end
if not visible then
table.clear(origParts)
for _, d in ipairs(char:GetDescendants()) do
pcall(function()
if d:IsA("BasePart") then
origParts[d] = { d.Transparency, d.CanCollide }
d.Transparency = 1
d.CanCollide = false
elseif d:IsA("Decal") or d:IsA("Texture") then
origParts[d] = { d.Transparency }
d.Transparency = 1
elseif d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
origParts[d] = { d.Enabled }
d.Enabled = false
end
end)
end
else
for obj, data in pairs(origParts) do
if obj and obj.Parent then
pcall(function()
if obj:IsA("BasePart") then
obj.Transparency = data[1]
obj.CanCollide = data[2]
elseif obj:IsA("Decal") or obj:IsA("Texture") then
obj.Transparency = data[1]
elseif obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
obj.Enabled = data[1]
end
end)
end
end
table.clear(origParts)
end
end
​local function unmorph()
clearConn("morph_loop")
if morphClone then
pcall(function() morphClone:Destroy() end)
morphClone = nil
end
setSelfVisible(true)
local hum = getHum()
if hum and workspace.CurrentCamera then
pcall(function() workspace.CurrentCamera.CameraSubject = hum end)
end
end
​BotsTab:Section({ Title = "Control & View" })
​local npcDD = BotsTab:Dropdown({
Title = "Select NPC",
Desc = "Chooses from detected live NPC models in the workspace (refreshed automatically every 10 seconds) for Control NPC and View NPC.",
Values = { "None" },
Value = "None",
Multi = false,
AllowNone = true,
Callback = function(v)
selectedNPC = type(v) == "table" and v[1] or tostring(v or "")
end
})
​local controllingNPC = false
local viewingNPC = false
​local function stopControlNPC()
controllingNPC = false
clearConn("control_npc")
if not viewingNPC then
local hum = getHum()
if hum and workspace.CurrentCamera then
pcall(function() workspace.CurrentCamera.CameraSubject = hum end)
end
end
end
​BotsTab:Toggle({
Title = "Control NPC",
Value = false,
Desc = "Points your camera at the selected NPC and steers its Humanoid using your own MoveDirection and Spacebar jump input until toggled off or the NPC leaves/dies.",
Callback = function(v)
if not v then
stopControlNPC()
return
end
local model = npcMap[selectedNPC]
local hum = model and model:FindFirstChildOfClass("Humanoid")
local root = model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
if not (model and hum and root) then
notify("Control NPC", "Select a valid NPC first.", 3, "alert-triangle")
return
end
controllingNPC = true
if workspace.CurrentCamera then
pcall(function() workspace.CurrentCamera.CameraSubject = hum end)
end
setConn("control_npc", RunService.RenderStepped, function()
if not controllingNPC or not model.Parent or hum.Health <= 0 then
stopControlNPC()
return
end
local myHum = getHum()
local dir = myHum and myHum.MoveDirection or Vector3.zero
pcall(function() hum.WalkSpeed = math.max(botSpeedVal, 16) end)
if dir.Magnitude > 0.05 then
pcall(function() hum:MoveTo(root.Position + dir.Unit * 6) end)
local flat = Vector3.new(dir.X, 0, dir.Z)
if flat.Magnitude > 0.01 then
pcall(function() root.CFrame = CFrame.lookAt(root.Position, root.Position + flat) end)
end
else
pcall(function() hum:MoveTo(root.Position) end)
end
if not isTyping() and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
pcall(function() hum.Jump = true end)
end
end)
end
})
​BotsTab:Toggle({
Title = "View NPC",
Value = false,
Desc = "Attaches your camera subject to the selected NPC's Humanoid to watch it freely, and restores your character camera when turned off.",
Callback = function(v)
viewingNPC = v
if not workspace.CurrentCamera then return end
if v then
local model = npcMap[selectedNPC]
local hum = model and model:FindFirstChildOfClass("Humanoid")
if hum then
pcall(function() workspace.CurrentCamera.CameraSubject = hum end)
else
viewingNPC = false
notify("View NPC", "NPC not found.", 3, "alert-triangle")
end
elseif not controllingNPC then
local hum = getHum()
if hum then pcall(function() workspace.CurrentCamera.CameraSubject = hum end) end
end
end
})
​BotsTab:Section({ Title = "Spawn & Become" })
​local targetDD = BotsTab:Dropdown({
Title = "Select Player or NPC",
Desc = "Picks a player or live NPC character from the auto-refreshed list to use as the source rig for Spawn As NPC or Become NPC.",
Values = { "None" },
Value = "None",
Multi = false,
AllowNone = true,
Callback = function(v)
selectedTarget = type(v) == "table" and v[1] or tostring(v or "")
end
})
​BotsTab:Button({
Title = "Spawn As NPC",
Desc = "Clones the selected player or NPC character without scripts into BoostHubBots near your position using the current Bot Speed so you can assign it tasks.",
Callback = function()
local src = targetMap[selectedTarget]
if not src then
notify("Spawn As NPC", "Select a player or NPC first.", 3, "alert-triangle")
return
end
local clone = cloneRig(src, src.Name .. "_Bot")
if not clone then
notify("Spawn As NPC", "Failed to spawn bot.", 3, "alert-triangle")
return
end
clone.Parent = botFolder
local hum = clone:FindFirstChildOfClass("Humanoid")
local root = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
local myRoot = getRoot()
if hum then pcall(function() hum.WalkSpeed = botSpeedVal end) end
local cf = myRoot and (myRoot.CFrame * CFrame.new(math.random(-5, 5), 0, -5)) or CFrame.new(0, 5, 0)
pcall(function()
if root then root.CFrame = cf else clone:PivotTo(cf) end
end)
table.insert(bots, {
model = clone,
hum = hum,
root = root,
task = "Idle",
angle = #bots + 1,
dest = cf.Position + Vector3.new(math.random(-30, 30), 0, math.random(-30, 30))
})
notify("Spawn As NPC", "Spawned " .. clone.Name, 3, "bot")
end
})
​BotsTab:Dropdown({
Title = "Bot Tasks",
Desc = "Selects the behavior mode—Follow Me around you, Orbit Others in a circle, or Just Travel to roaming points—for spawned bots when Run Bot Task is pressed.",
Values = { "Follow Me", "Orbit Others", "Just Travel" },
Value = "Follow Me",
Multi = false,
AllowNone = false,
Callback = function(v)
selectedBotTask = type(v) == "table" and v[1] or tostring(v or "Follow Me")
end
})
​BotsTab:Button({
Title = "Run Bot Task",
Desc = "Applies the chosen Bot Tasks behavior and current Bot Speed to all active spawned bots in BoostHubBots and cleans up any removed bot entries.",
Callback = function()
local count = 0
for i = #bots, 1, -1 do
local b = bots[i]
if b.model and b.model.Parent then
b.task = selectedBotTask
if b.hum then pcall(function() b.hum.WalkSpeed = botSpeedVal end) end
if selectedBotTask == "Just Travel" and b.root then
b.dest = b.root.Position + Vector3.new(math.random(-40, 40), 0, math.random(-40, 40))
end
count += 1
else
table.remove(bots, i)
end
end
notify("Bot Tasks", ("Updated %d bot(s) to %s."):format(count, selectedBotTask), 3, "bot")
end
})
​BotsTab:Toggle({
Title = "Become NPC",
Value = false,
Desc = "Hides your own character parts and decals while cloning the selected target into a non-colliding morph rig that follows your CFrame, speed, and jumps until toggled off.",
Callback = function(v)
if not v then
unmorph()
return
end
local src = targetMap[selectedTarget]
local myRoot = getRoot()
if not (src and myRoot) then
notify("Become NPC", "Select a player or NPC first.", 3, "alert-triangle")
return
end
unmorph()
local clone = cloneRig(src, LocalPlayer.Name .. "_Morph")
if not clone then
notify("Become NPC", "Failed to morph.", 3, "alert-triangle")
return
end
for _, p in ipairs(clone:GetDescendants()) do
if p:IsA("BasePart") then
pcall(function() p.CanCollide = false p.Anchored = false end)
end
end
clone.Parent = botFolder
morphClone = clone
setSelfVisible(false)
​local fRoot = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
local fHum = clone:FindFirstChildOfClass("Humanoid")
setConn("morph_loop", RunService.RenderStepped, function()
local r = getRoot()
if not (r and clone.Parent) then
unmorph()
return
end
if fRoot then pcall(function() fRoot.CFrame = r.CFrame end) end
if fHum then
local h = getHum()
if h then
pcall(function()
fHum.WalkSpeed = h.WalkSpeed
if h:GetState() == Enum.HumanoidStateType.Jumping then
fHum.Jump = true
end
end)
end
end
end)
end
})
​BotsTab:Slider({
Title = "Bot Speed",
Desc = "Sets the movement speed between 8 and 200 used for spawned bots and applied during NPC control.",
Step = 1,
Value = { Min = 8, Max = 200, Default = 24 },
Callback = function(v)
botSpeedVal = tonumber(v) or botSpeedVal
end
})
​setConn("bots_loop", RunService.Heartbeat, function(dt)
local myRoot = getRoot()
for i = #bots, 1, -1 do
local b = bots[i]
if not (b.model and b.model.Parent and b.hum and b.root and b.hum.Health > 0) then
table.remove(bots, i)
else
pcall(function() b.hum.WalkSpeed = botSpeedVal end)
if b.task == "Follow Me" and myRoot then
local off = Vector3.new(math.cos(b.angle) * 5, 0, math.sin(b.angle) * 5)
pcall(function() b.hum:MoveTo(myRoot.Position + off) end)
elseif b.task == "Orbit Others" then
local center
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
local pRoot = plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character.PrimaryPart
if pRoot then center = pRoot.Position break end
end
end
center = center or (myRoot and myRoot.Position)
if center then
b.angle += dt * 1.5
local pos = center + Vector3.new(math.cos(b.angle) * 8, 0, math.sin(b.angle) * 8)
pcall(function() b.hum:MoveTo(pos) end)
end
elseif b.task == "Just Travel" then
if (b.root.Position - b.dest).Magnitude < 6 then
b.dest = b.root.Position + Vector3.new(math.random(-40, 40), 0, math.random(-40, 40))
end
pcall(function() b.hum:MoveTo(b.dest) end)
end
end
end
end)
​task.spawn(function()
while Window do
local npcs = getNPCs()
if #npcs == 0 then npcs = { "None" } end
if not table.find(npcs, selectedNPC) then selectedNPC = npcs[1] end
pcall(function()
if npcDD.Refresh then
npcDD:Refresh(npcs)
elseif npcDD.SetValues then
npcDD:SetValues(npcs)
end
if npcDD.Select then
npcDD:Select(selectedNPC)
elseif npcDD.Set then
npcDD:Set(selectedNPC)
end
end)
​local targets = getTargets()
if #targets == 0 then targets = { "None" } end
if not table.find(targets, selectedTarget) then selectedTarget = targets[1] end
pcall(function()
if targetDD.Refresh then
targetDD:Refresh(targets)
elseif targetDD.SetValues then
targetDD:SetValues(targets)
end
if targetDD.Select then
targetDD:Select(selectedTarget)
elseif targetDD.Set then
targetDD:Set(selectedTarget)
end
end)
​task.wait(10)
end
end)
​-- Fun Tab
local auraColor = Color3.fromRGB(0, 170, 255)
local trailColor = Color3.fromRGB(0, 170, 255)
local particleEmitters = {}
local trailInstances = {}
local auraLight = nil
local musicSound = nil
local musicIdInput = ""
local musicVolumeVal = 0.5
​local particlePresets = {
Fire = { Texture = "rbxassetid://258128096", Color = Color3.fromRGB(255, 120, 20), Size = 2.2, Rate = 45 },
Sparkles = { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = Color3.fromRGB(255, 255, 255), Size = 0.6, Rate = 60 },
Smoke = { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = Color3.fromRGB(180, 180, 180), Size = 3, Rate = 25 },
Hearts = { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = Color3.fromRGB(255, 90, 160), Size = 1.2, Rate = 25 }
}
​local function clearFootParticles()
for _, em in ipairs(particleEmitters) do
pcall(function() em:Destroy() end)
end
table.clear(particleEmitters)
end
​local function clearMotionTrail()
for _, inst in ipairs(trailInstances) do
pcall(function() inst:Destroy() end)
end
table.clear(trailInstances)
end
​local function clearAura()
if auraLight then
pcall(function() auraLight:Destroy() end)
auraLight = nil
end
end
​local function stopCustomMusic()
if musicSound then
pcall(function()
musicSound:Stop()
musicSound:Destroy()
end)
musicSound = nil
end
end
​local function playCharacterEmote(emoteName)
local char = getChar()
local animate = char and char:FindFirstChild("Animate")
local playBindable = animate and animate:FindFirstChild("PlayEmote")
if playBindable and playBindable:IsA("BindableFunction") then
pcall(function() playBindable:Invoke(emoteName) end)
else
notify("Emotes", "Default Animate PlayEmote is unavailable on this avatar.", 3, "alert-triangle")
end
end
​FunTab:Section({ Title = "Cosmetics & Effects" })
​FunTab:Toggle({
Title = "Rainbow Character",
Value = false,
Desc = "Smoothly cycles HSV colors across your character's BodyColors each RenderStepped frame for a continuous rainbow skin effect.",
Callback = function(v)
if v then
setConn("rainbow_char", RunService.RenderStepped, function()
local char = getChar()
if not char then return end
local bc = char:FindFirstChild("Body Colors") or char:FindFirstChildOfClass("BodyColors")
if not bc then return end
local col = Color3.fromHSV((tick() * 0.35) % 1, 0.85, 1)
for _, prop in ipairs({ "HeadColor3", "TorsoColor3", "LeftArmColor3", "RightArmColor3", "LeftLegColor3", "RightLegColor3" }) do
pcall(function() bc[prop] = col end)
end
end)
else
clearConn("rainbow_char")
end
end
})
​FunTab:Dropdown({
Title = "Foot Particles",
Desc = "Attaches custom ParticleEmitters (Fire, Sparkles, Smoke, or Hearts) to both feet or legs of your character, or selects None to remove them.",
Values = { "None", "Fire", "Sparkles", "Smoke", "Hearts" },
Value = "None",
Multi = false,
AllowNone = false,
Callback = function(v)
local choice = type(v) == "table" and v[1] or tostring(v or "None")
clearFootParticles()
if choice == "None" then return end
local preset = particlePresets[choice]
local char = getChar()
local hum = getHum()
if not (preset and char and hum) then return end
local feet = hum.RigType == Enum.HumanoidRigType.R6
and { char:FindFirstChild("Left Leg"), char:FindFirstChild("Right Leg") }
or { char:FindFirstChild("LeftFoot"), char:FindFirstChild("RightFoot") }
for _, foot in ipairs(feet) do
if foot then
pcall(function()
local em = Instance.new("ParticleEmitter")
em.Name = "BoostHubFootParticles"
em.Texture = preset.Texture
em.Color = ColorSequence.new(preset.Color)
em.Size = NumberSequence.new(preset.Size)
em.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.2),
NumberSequenceKeypoint.new(1, 1)
})
em.Lifetime = NumberRange.new(0.4, 0.9)
em.Rate = preset.Rate
em.Speed = NumberRange.new(1, 3)
em.SpreadAngle = Vector2.new(180, 180)
em.Parent = foot
table.insert(particleEmitters, em)
end)
end
end
end
})
​FunTab:Toggle({
Title = "Motion Trail",
Value = false,
Desc = "Attaches a glowing ribbon Trail to your character's root part that leaves a colored streak behind you as you move or fly.",
Callback = function(v)
clearMotionTrail()
if not v then return end
local root = getRoot()
if not root then return end
pcall(function()
local a0 = Instance.new("Attachment")
a0.Position = Vector3.new(1.2, 0, 0)
a0.Parent = root
local a1 = Instance.new("Attachment")
a1.Position = Vector3.new(-1.2, 0, 0)
a1.Parent = root
local tr = Instance.new("Trail")
tr.Attachment0 = a0
tr.Attachment1 = a1
tr.Lifetime = 0.45
tr.MinLength = 0
tr.Color = ColorSequence.new(trailColor)
tr.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.25),
NumberSequenceKeypoint.new(1, 1)
})
tr.Parent = root
table.insert(trailInstances, tr)
table.insert(trailInstances, a0)
table.insert(trailInstances, a1)
end)
end
})
​FunTab:Colorpicker({
Title = "Trail Color",
Desc = "Sets the ribbon color used when Motion Trail is enabled.",
Default = trailColor,
Callback = function(color)
if typeof(color) == "Color3" then
trailColor = color
for _, inst in ipairs(trailInstances) do
if inst:IsA("Trail") then
pcall(function() inst.Color = ColorSequence.new(color) end)
end
end
end
end
})
​FunTab:Toggle({
Title = "Neon Aura",
Value = false,
Desc = "Creates a bright PointLight attached to your character root that illuminates nearby surfaces around you with your selected Aura Color.",
Callback = function(v)
clearAura()
if not v then return end
local root = getRoot()
if not root then return end
pcall(function()
local light = Instance.new("PointLight")
light.Name = "BoostHubAura"
light.Color = auraColor
light.Range = 14
light.Brightness = 2
light.Shadows = true
light.Parent = root
auraLight = light
end)
end
})
​FunTab:Colorpicker({
Title = "Aura Color",
Desc = "Updates the light tint emitted by Neon Aura in real time.",
Default = auraColor,
Callback = function(color)
if typeof(color) == "Color3" then
auraColor = color
if auraLight and auraLight.Parent then
pcall(function() auraLight.Color = color end)
end
end
end
})
​FunTab:Button({
Title = "Explosion Effect",
Desc = "Spawns a harmless client-side visual Explosion burst at your character's current position with zero blast pressure or joint damage.",
Callback = function()
local root = getRoot()
if not root then return end
pcall(function()
local exp = Instance.new("Explosion")
exp.Position = root.Position
exp.BlastRadius = 10
exp.BlastPressure = 0
exp.DestroyJointRadiusPercent = 0
exp.Visible = true
exp.Parent = workspace
end)
end
})
​FunTab:Section({ Title = "Emotes" })
​FunTab:Button({
Title = "Emote: Dance",
Desc = "Triggers the standard Roblox /e dance animation through your character's Animate script.",
Callback = function()
playCharacterEmote("dance")
end
})
​FunTab:Button({
Title = "Emote: Wave",
Desc = "Triggers the standard Roblox /e wave animation through your character's Animate script.",
Callback = function()
playCharacterEmote("wave")
end
})
​FunTab:Button({
Title = "Emote: Point",
Desc = "Triggers the standard Roblox /e point animation through your character's Animate script.",
Callback = function()
playCharacterEmote("point")
end
})
​FunTab:Button({
Title = "Emote: Laugh",
Desc = "Triggers the standard Roblox /e laugh animation through your character's Animate script.",
Callback = function()
playCharacterEmote("laugh")
end
})
​FunTab:Section({ Title = "Music Player" })
​FunTab:Input({
Title = "Roblox Audio ID",
Desc = "Enter any numeric Roblox sound asset ID (for example: 1837879082) to loop locally in SoundService.",
Value = "",
Placeholder = "1837879082",
Callback = function(v)
musicIdInput = tostring(v or "")
end
})
​FunTab:Slider({
Title = "Music Volume",
Desc = "Adjusts the playback volume (0.0 to 2.0) of your active custom audio track.",
Step = 0.05,
Value = { Min = 0, Max = 2, Default = 0.5 },
Callback = function(v)
musicVolumeVal = tonumber(v) or musicVolumeVal
if musicSound and musicSound.Parent then
pcall(function() musicSound.Volume = musicVolumeVal end)
end
end
})
​FunTab:Button({
Title = "Play Audio",
Desc = "Stops any previous track and starts playing the entered Roblox Audio ID on loop locally.",
Callback = function()
local id = string.match(musicIdInput, "%d+")
if not id then
notify("Music", "Enter a numeric Roblox Audio ID first.", 3, "alert-triangle")
return
end
stopCustomMusic()
pcall(function()
local snd = Instance.new("Sound")
snd.Name = "BoostHubMusic"
snd.SoundId = "rbxassetid://" .. id
snd.Volume = musicVolumeVal
snd.Looped = true
snd.Parent = SoundService
snd:Play()
musicSound = snd
end)
notify("Music", "Playing audio ID: " .. id, 3, "music")
end
})
​FunTab:Button({
Title = "Stop Audio",
Desc = "Stops and destroys the active custom audio track from SoundService.",
Callback = function()
stopCustomMusic()
notify("Music", "Audio stopped.", 3, "square")
end
})
​-- Animation Tab
local animationPacks = {
{ Name = "Zombie", Idle = 10921344533, Walk = 10921355261, Run = 616163682, Jump = 10921351278, Fall = 10921350320, Climb = 10921343576, Swim = 10921352344 },
{ Name = "Toy", Idle = 10921301576, Walk = 10921312010, Run = 10921306285, Jump = 10921308158, Fall = 10921307241, Climb = 10921300839, Swim = 10921309319 },
{ Name = "Robot", Idle = 10921248039, Walk = 10921255446, Run = 10921250460, Jump = 10921252123, Fall = 10921251156, Climb = 10921247141, Swim = 10921253142 },
{ Name = "Ninja", Idle = 10921155160, Walk = 10921162768, Run = 10921157929, Jump = 10921160088, Fall = 10921159222, Climb = 10921154678, Swim = 10921161002 },
{ Name = "Mage", Idle = 10921144709, Walk = 10921152678, Run = 10921148209, Jump = 10921149743, Fall = 10921148939, Climb = 10921143404, Swim = 10921150788 },
{ Name = "Knight", Idle = 10921117521, Walk = 10921127095, Run = 10921121197, Jump = 10921123517, Fall = 10921122579, Climb = 10921116196, Swim = 10921125160 },
{ Name = "Pirate", Idle = 750781874, Walk = 750785693, Run = 750783738, Jump = 750782230, Fall = 750780242, Climb = 750779899, Swim = 750784579 },
{ Name = "Cartoony", Idle = 10921071918, Walk = 10921082452, Run = 10921076136, Jump = 10921078135, Fall = 10921077030, Climb = 10921070953, Swim = 10921079380 },
{ Name = "Bubbly", Idle = 10921054344, Walk = 10980888364, Run = 10921057244, Jump = 10921062673, Fall = 10921061530, Climb = 10921053544, Swim = 10921063569 },
{ Name = "Werewolf", Idle = 10921330408, Walk = 10921342074, Run = 10921336997, Jump = 1083218792, Fall = 10921337907, Climb = 10921329322, Swim = 10921340419 },
{ Name = "Vampire", Idle = 10921315373, Walk = 10921326949, Run = 10921320299, Jump = 10921322186, Fall = 10921321317, Climb = 10921314188, Swim = 10921324408 },
{ Name = "Astronaut", Idle = 10921034824, Walk = 10921046031, Run = 10921039308, Jump = 10921042494, Fall = 10921040576, Climb = 10921032124, Swim = 10921044000 },
{ Name = "Elder", Idle = 10921101664, Walk = 10921111375, Run = 10921104374, Jump = 10921107367, Fall = 10921105765, Climb = 10921100400, Swim = 10921108971 },
{ Name = "Rthro", Idle = 10921258489, Walk = 10921269718, Run = 10921261968, Jump = 10921263860, Fall = 10921262864, Climb = 10921257536, Swim = 10921264784 }
}
​local packSlots = {
{ Folder = "idle", Key = "Idle" },
{ Folder = "walk", Key = "Walk" },
{ Folder = "run", Key = "Run" },
{ Folder = "jump", Key = "Jump" },
{ Folder = "fall", Key = "Fall" },
{ Folder = "climb", Key = "Climb" },
{ Folder = "swim", Key = "Swim" },
{ Folder = "swimidle", Key = "Swim" }
}
​local currentAnimPack = nil
local originalAnimIds = {}
​local function getAnimKey(inst)
return inst.Parent and (inst.Parent.Name .. "/" .. inst.Name) or inst.Name
end
​local function snapshotOriginalAnims()
table.clear(originalAnimIds)
local char = getChar()
local animate = char and char:FindFirstChild("Animate")
if not animate then return end
for _, child in ipairs(animate:GetDescendants()) do
if child:IsA("Animation") then
originalAnimIds[getAnimKey(child)] = child.AnimationId
end
end
end
​local function restartAnimateScript()
local char = getChar()
local animate = char and char:FindFirstChild("Animate")
if not animate then return end
pcall(function() animate.Disabled = true end)
task.wait(0.05)
pcall(function() animate.Disabled = false end)
end
​local function applyPackIds(pack)
local char = getChar()
local animate = char and char:FindFirstChild("Animate")
if not animate then return false end
if next(originalAnimIds) == nil then
snapshotOriginalAnims()
end
local changed = 0
for _, slot in ipairs(packSlots) do
local id = pack[slot.Key]
local holder = id and animate:FindFirstChild(slot.Folder)
if holder then
for _, anim in ipairs(holder:GetChildren()) do
if anim:IsA("Animation") then
pcall(function()
anim.AnimationId = "rbxassetid://" .. tostring(id)
end)
changed += 1
end
end
end
end
return changed > 0
end
​local function resetOriginalAnims(quiet)
currentAnimPack = nil
local char = getChar()
local animate = char and char:FindFirstChild("Animate")
if animate then
for _, child in ipairs(animate:GetDescendants()) do
if child:IsA("Animation") then
local orig = originalAnimIds[getAnimKey(child)]
if orig then
pcall(function() child.AnimationId = orig end)
end
end
end
restartAnimateScript()
end
if not quiet then
notify("Animation", "Restored original character animations.", 3, "rotate-ccw")
end
end
​AnimTab:Section({ Title = "Controls" })
​AnimTab:Slider({
Title = "Animation Speed",
Desc = "Adjusts the playback speed multiplier (0.25x to 3.0x) of all currently playing animation tracks on your Humanoid.",
Step = 0.05,
Value = { Min = 0.25, Max = 3, Default = 1 },
Callback = function(v)
local speed = tonumber(v) or 1
local hum = getHum()
if not hum then return end
local ok, tracks = pcall(function() return hum:GetPlayingAnimationTracks() end)
if ok and type(tracks) == "table" then
for _, track in ipairs(tracks) do
pcall(function() track:AdjustSpeed(speed) end)
end
end
end
})
​AnimTab:Button({
Title = "Reset Original Animations",
Desc = "Reverts your character's idle, walk, run, jump, fall, climb, and swim animations back to the defaults you joined with.",
Callback = function()
resetOriginalAnims(false)
end
})
​AnimTab:Section({ Title = "R15 Animation Packs" })
​for _, pack in ipairs(animationPacks) do
AnimTab:Button({
Title = pack.Name .. " Pack",
Desc = ("Replaces your R15 idle, walk, run, jump, fall, climb, and swim animations with the official %s animation set and re-applies automatically on respawn."):format(pack.Name),
Callback = function()
if applyPackIds(pack) then
currentAnimPack = pack
restartAnimateScript()
notify("Animation", pack.Name .. " animation pack applied!", 3, "play")
else
notify("Animation", "Animate script not found (requires R15 avatar).", 3, "alert-triangle")
end
end
})
end
​-- Reapply active character/animation states on respawn
setConn("char_added_sync", LocalPlayer.CharacterAdded, function()
task.wait(0.8)
if anchorOn then
local root = getRoot()
if root then pcall(function() root.Anchored = true end) end
end
if flyOn then
startFly()
end
if currentAnimPack then
applyPackIds(currentAnimPack)
restartAnimateScript()
end
end)
​-- Settings Tab
SettingsTab:Section({ Title = "Interface" })
​SettingsTab:Slider({
Title = "UI Scale",
Desc = "Scales the entire Universal Boost Hub window between 0.6x and 1.5x so it fits comfortably on both mobile screens and large monitors.",
Step = 0.05,
Value = { Min = 0.6, Max = 1.5, Default = 1 },
Callback = function(v)
local n = tonumber(v)
if n then
pcall(function() Window:SetUIScale(n) end)
end
end
})
​SettingsTab:Keybind({
Title = "Toggle Menu Key",
Desc = "Sets the keyboard shortcut used to show or hide the Universal Boost Hub window (defaults to RightShift).",
Value = "RightShift",
Callback = function(key)
local keyName = typeof(key) == "EnumItem" and key.Name or tostring(key)
local enumKey = Enum.KeyCode[keyName]
if enumKey then
pcall(function() Window:SetToggleKey(enumKey) end)
end
end
})
​SettingsTab:Dropdown({
Title = "Window Theme",
Desc = "Switches the WindUI interface color theme between Dark, Light, Rose, or Plant.",
Values = { "Dark", "Light", "Rose", "Plant" },
Value = "Dark",
Multi = false,
AllowNone = false,
Callback = function(v)
local themeName = type(v) == "table" and v[1] or tostring(v or "Dark")
pcall(function() WindUI:SetTheme(themeName) end)
end
})
​SettingsTab:Section({ Title = "Discord" })
​SettingsTab:Button({
Title = "Join Discord Server",
Desc = "Sends a local Discord RPC invite request when supported by your executor and copies the Discord server invite link to your clipboard.",
Callback = function()
local link = "https://discord.gg/fdNcwysDg"
local req = (syn and syn.request) or (http and http.request) or http_request or request
if type(req) == "function" then
pcall(function()
req({
Url = "http://127.0.0.1:6463/rpc?v=1",
Method = "POST",
Headers = {
["Content-Type"] = "application/json",
["Origin"] = "https://discord.com"
},
Body = HttpService:JSONEncode({
cmd = "INVITE_BROWSER",
args = { code = "fdNcwysDg" },
nonce = HttpService:GenerateGUID(false)
})
})
end)
end
if type(setclipboard) == "function" then
pcall(function() setclipboard(link) end)
end
notify("Discord", "Invite sent & copied: " .. link, 4, "link")
end
})
​SettingsTab:Section({ Title = "Cleanup" })
​SettingsTab:Button({
Title = "Unload Hub",
Desc = "Disconnects all active loops, removes ESP highlights, clears spawned bots and effects, restores lighting/movement, and destroys the UI window.",
Callback = function()
walkSpeedOn = false
jumpPowerOn = false
hipHeightOn = false
sprintOn = false
flyOn = false
fullbrightOn = false
noFogOn = false
stopFly()
stopFreecam()
unmorph()
playerESP.stop()
npcESP.stop()
clearFootParticles()
clearMotionTrail()
clearAura()
stopCustomMusic()
resetOriginalAnims(true)
for name in pairs(conns) do
clearConn(name)
end
pcall(function()
for k, v in pairs(savedLighting) do
Lighting[k] = v
end
end)
if skyBackup then
pcall(function() skyBackup.Parent = Lighting end)
skyBackup = nil
end
for obj, orig in pairs(xrayBackup) do
if obj and obj.Parent then
pcall(function() obj.LocalTransparencyModifier = orig end)
end
end
table.clear(xrayBackup)
for _, eff in ipairs(shaderEffects) do
pcall(function() eff:Destroy() end)
end
table.clear(shaderEffects)
pcall(function() espHolder:Destroy() end)
pcall(function() botFolder:Destroy() end)
pcall(function() workspace.Gravity = defaultGravity end)
pcall(function() Window:Destroy() end)
end
})
​pcall(function()
MainTab:Select()
end)
​notify("Universal Boost Hub", "Loaded! Use the search bar at the top or press RightShift to toggle.", 5, "rocket")
