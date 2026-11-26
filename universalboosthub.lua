local okWindUI, WindUI = pcall(function()
local raw = game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua")
if type(raw) == "string" and raw ~= "" then
local compiled = loadstring(raw)
if type(compiled) == "function" then
return compiled()
end
end
return nil
end)
​if not okWindUI or not WindUI then
local errGui = Instance.new("ScreenGui")
errGui.Name = "BoostHubWindUIError"
errGui.ResetOnSpawn = false
pcall(function()
errGui.Parent = game:GetService("CoreGui")
end)
if not errGui.Parent then
local plr = game:GetService("Players").LocalPlayer
errGui.Parent = plr and plr:FindFirstChildOfClass("PlayerGui")
end
​local errLabel = Instance.new("TextLabel")
errLabel.Size = UDim2.new(1, 0, 0, 50)
errLabel.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
errLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
errLabel.TextSize = 16
errLabel.Font = Enum.Font.GothamBold
errLabel.Text = "Boost Hub: Could not load WindUI in this executor."
errLabel.Parent = errGui
​task.wait(8)
pcall(function() errGui:Destroy() end)
return
end
​local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
​local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
LocalPlayer = Players.PlayerAdded:Wait()
end
​local function currentCharacter()
return LocalPlayer.Character
end
​local function currentHumanoid()
local c = currentCharacter()
return c and c:FindFirstChildOfClass("Humanoid") or nil
end
​local function currentRoot()
local c = currentCharacter()
if not c then return nil end
return c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart
end
​local function pushNotice(title, message, duration)
if WindUI and type(WindUI.Notify) == "function" then
pcall(function()
WindUI:Notify({
Title = tostring(title),
Content = tostring(message),
Duration = duration or 3,
})
end)
end
end
​local function fetchRemoteText(url)
local okGet, body = pcall(function()
return game:HttpGet(url)
end)
if okGet and type(body) == "string" and body ~= "" then
return body
end
​local reqApi = (syn and syn.request) or (http and http.request) or http_request or request
if type(reqApi) == "function" then
local okReq, res = pcall(function()
return reqApi({ Url = url, Method = "GET" })
end)
if okReq and type(res) == "table" and type(res.Body) == "string" and res.Body ~= "" then
return res.Body
end
end
​return nil
end
​local function runRemoteScript(name, url)
task.spawn(function()
local source = fetchRemoteText(url)
if not source then
pushNotice("Loader", "Failed to download " .. name)
return
end
local okLoad, chunkOrErr = pcall(loadstring, source)
if not okLoad or type(chunkOrErr) ~= "function" then
pushNotice("Loader", name .. " compile error: " .. tostring(chunkOrErr))
return
end
local okRun, runErr = pcall(chunkOrErr)
if not okRun then
pushNotice("Loader", name .. " runtime error: " .. tostring(runErr))
return
end
pushNotice("Loader", name .. " loaded successfully")
end)
end
​local activeConnections = {}
​local function dropConn(key)
local c = activeConnections[key]
if c then
pcall(function() c:Disconnect() end)
activeConnections[key] = nil
end
end
​local function attachConn(key, signal, fn)
dropConn(key)
if signal and type(signal.Connect) == "function" and type(fn) == "function" then
local ok, conn = pcall(function()
return signal:Connect(fn)
end)
if ok and conn then
activeConnections[key] = conn
end
end
end
​local okWin, HubWindow = pcall(function()
return WindUI:CreateWindow({
Title = "Boost Hub",
Icon = "rocket",
Author = "Boost Hub",
Folder = "BoostHub",
Size = UDim2.fromOffset(580, 460),
Theme = "Dark",
})
end)
​if not okWin or not HubWindow then
warn("[Boost Hub] Failed to initialize WindUI window.")
return
end
​if type(HubWindow.SetToggleKey) == "function" then
pcall(function()
HubWindow:SetToggleKey(Enum.KeyCode.RightShift)
end)
end
​local function buildTab(title, icon)
if type(HubWindow.Tab) ~= "function" then return nil end
local ok, t = pcall(function()
return HubWindow:Tab({ Title = title, Icon = icon })
end)
return ok and t or nil
end
​local MainTab = buildTab("Main", "house")
local PlayerTab = buildTab("Player", "user")
local ESPTab = buildTab("ESP", "eye")
local VisualTab = buildTab("Visual", "sun")
local BotsTab = buildTab("Bots", "bot")
local SettingsTab = buildTab("Settings", "settings")
​local function makeSection(tab, title)
if tab and type(tab.Section) == "function" then
pcall(function() tab:Section({ Title = title }) end)
end
end
​local function makeButton(tab, opts)
if tab and type(tab.Button) == "function" then
pcall(function() tab:Button(opts) end)
end
end
​local function makeToggle(tab, opts)
if tab and type(tab.Toggle) == "function" then
pcall(function() tab:Toggle(opts) end)
end
end
​local function makeSlider(tab, opts)
if tab and type(tab.Slider) == "function" then
pcall(function() tab:Slider(opts) end)
end
end
​local function makeInput(tab, opts)
if tab and type(tab.Input) == "function" then
pcall(function() tab:Input(opts) end)
end
end
​local function makeDropdown(tab, opts)
if tab and type(tab.Dropdown) == "function" then
local ok, dd = pcall(function() return tab:Dropdown(opts) end)
if ok then return dd end
end
return nil
end
​makeSection(MainTab, "Script Loaders")
​makeButton(MainTab, {
Title = "Infinite Yield",
Desc = "Executes the Infinite Yield admin command bar with hundreds of universal movement, inspection, and server utility commands.",
Callback = function()
runRemoteScript("Infinite Yield", "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source")
end,
})
​makeButton(MainTab, {
Title = "Dex Explorer",
Desc = "Opens a live workspace and instance hierarchy viewer so you can inspect game objects, properties, and scripts in real time.",
Callback = function()
runRemoteScript("Dex Explorer", "https://raw.githubusercontent.com/infyiff/backup/main/dex.lua")
end,
})
​makeButton(MainTab, {
Title = "SimpleSpy",
Desc = "Launches a remote event and remote function logger to monitor client-server communication and copy generated remote calls.",
Callback = function()
runRemoteScript("SimpleSpy", "https://raw.githubusercontent.com/exxtremestuffs/SimpleSpySource/master/SimpleSpy.lua")
end,
})
​makeButton(MainTab, {
Title = "CMD-X",
Desc = "Loads the CMD-X command-line interface featuring fast autocomplete commands for player actions, camera control, and utilities.",
Callback = function()
runRemoteScript("CMD-X", "https://raw.githubusercontent.com/CMD-X/CMD-X/master/Source")
end,
})
​makeButton(MainTab, {
Title = "Fates Admin",
Desc = "Executes Fates Admin, a full-featured admin command suite with customizable prefixes, keybinds, and character utilities.",
Callback = function()
runRemoteScript("Fates Admin", "https://raw.githubusercontent.com/fatesc/fates-admin/main/main.lua")
end,
})
​makeButton(MainTab, {
Title = "Nameless Admin",
Desc = "Loads Nameless Admin for lightweight, responsive command execution with minimal performance overhead across any game.",
Callback = function()
runRemoteScript("Nameless Admin", "https://raw.githubusercontent.com/FilteringEnabled/NamelessAdmin/main/Source")
end,
})
​makeSection(MainTab, "Utility")
​makeButton(MainTab, {
Title = "Rejoin Server",
Desc = "Reconnects your client directly back into the exact same server instance, or starts a fresh session if you are alone.",
Callback = function()
local list = Players:GetPlayers()
if #list <= 1 then
pcall(function() LocalPlayer:Kick("\nRejoining...") end)
task.wait()
pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
else
pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
end
end,
})
​makeButton(MainTab, {
Title = "Small Server Hop",
Desc = "Scans available public servers for the current experience and teleports you into the one with the lowest player count.",
Callback = function()
pushNotice("Server Hop", "Searching for a small server...")
task.spawn(function()
local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
local raw = fetchRemoteText(url)
if not raw then
pushNotice("Server Hop", "Could not fetch the server list")
return
end
​local okJson, parsed = pcall(function()
return HttpService:JSONDecode(raw)
end)
if not okJson or type(parsed) ~= "table" or type(parsed.data) ~= "table" then
pushNotice("Server Hop", "Could not parse the server list")
return
end
​local smallestServer
for _, srv in ipairs(parsed.data) do
if type(srv) == "table" and srv.id ~= game.JobId and type(srv.playing) == "number" and type(srv.maxPlayers) == "number" and srv.playing < srv.maxPlayers then
if not smallestServer or srv.playing < smallestServer.playing then
smallestServer = srv
end
end
end
​if smallestServer and smallestServer.id then
pushNotice("Server Hop", ("Joining server with %d player(s)"):format(smallestServer.playing))
pcall(function()
TeleportService:TeleportToPlaceInstance(game.PlaceId, smallestServer.id, LocalPlayer)
end)
else
pushNotice("Server Hop", "No other server found")
end
end)
end,
})
​local BASE_SPEED = 16
local BASE_JUMP = 50
local BASE_GRAVITY = workspace.Gravity
​local playerState = {
speedEnabled = false,
speedValue = 50,
jumpEnabled = false,
jumpValue = 100,
flyEnabled = false,
flySpeed = 60,
spinSpeed = 20,
targetLookupText = "",
}
​makeSection(PlayerTab, "Movement")
​makeSlider(PlayerTab, {
Title = "WalkSpeed",
Desc = "Sets the target movement speed value applied to your character whenever Enable WalkSpeed is turned on.",
Step = 1,
Value = { Min = 16, Max = 300, Default = 50 },
Callback = function(v)
if type(v) == "number" then
playerState.speedValue = v
end
end,
})
​makeToggle(PlayerTab, {
Title = "Enable WalkSpeed",
Desc = "Continuously enforces your chosen WalkSpeed value every frame so game scripts cannot reset it back to default.",
Value = false,
Default = false,
Callback = function(on)
playerState.speedEnabled = on == true
if not playerState.speedEnabled then
local h = currentHumanoid()
if h then
pcall(function() h.WalkSpeed = BASE_SPEED end)
end
end
end,
})
​makeSlider(PlayerTab, {
Title = "JumpPower",
Desc = "Sets the upward jump force applied to your humanoid whenever Enable JumpPower is active.",
Step = 1,
Value = { Min = 50, Max = 400, Default = 100 },
Callback = function(v)
if type(v) == "number" then
playerState.jumpValue = v
end
end,
})
​makeToggle(PlayerTab, {
Title = "Enable JumpPower",
Desc = "Forces UseJumpPower on your humanoid and locks your custom jump height across respawns and game resets.",
Value = false,
Default = false,
Callback = function(on)
playerState.jumpEnabled = on == true
if not playerState.jumpEnabled then
local h = currentHumanoid()
if h then
pcall(function() h.JumpPower = BASE_JUMP end)
end
end
end,
})
​attachConn("player_stats_loop", RunService.Heartbeat, function()
local h = currentHumanoid()
if not h then return end
if playerState.speedEnabled then
pcall(function() h.WalkSpeed = playerState.speedValue end)
end
if playerState.jumpEnabled then
pcall(function()
h.UseJumpPower = true
h.JumpPower = playerState.jumpValue
end)
end
end)
​makeSlider(PlayerTab, {
Title = "Gravity",
Desc = "Adjusts the global workspace gravity strength, letting you float in low gravity or drop rapidly at higher settings.",
Step = 1,
Value = { Min = 0, Max = 400, Default = math.floor(BASE_GRAVITY) },
Callback = function(v)
if type(v) == "number" then
pcall(function() workspace.Gravity = v end)
end
end,
})
​makeToggle(PlayerTab, {
Title = "Infinite Jump",
Desc = "Allows you to jump repeatedly in mid-air every time you press the jump button or spacebar.",
Value = false,
Default = false,
Callback = function(on)
if on then
attachConn("inf_jump", UserInputService.JumpRequest, function()
local h = currentHumanoid()
if h then
pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
end
end)
else
dropConn("inf_jump")
end
end,
})
​makeToggle(PlayerTab, {
Title = "Noclip",
Desc = "Disables collisions on all parts of your character so you can walk smoothly through walls, doors, and solid obstacles.",
Value = false,
Default = false,
Callback = function(on)
if on then
attachConn("noclip_step", RunService.Stepped, function()
local c = currentCharacter()
if not c then return end
for _, p in ipairs(c:GetDescendants()) do
if p:IsA("BasePart") and p.CanCollide then
pcall(function() p.CanCollide = false end)
end
end
end)
else
dropConn("noclip_step")
end
end,
})
​makeSection(PlayerTab, "Fly")
​local flyVelocityInst
local flyGyroInst
​local function stopFlyMode()
dropConn("fly_render")
if flyVelocityInst then
pcall(function() flyVelocityInst:Destroy() end)
flyVelocityInst = nil
end
if flyGyroInst then
pcall(function() flyGyroInst:Destroy() end)
flyGyroInst = nil
end
local h = currentHumanoid()
if h then
pcall(function() h.PlatformStand = false end)
end
end
​local function startFlyMode()
attachConn("fly_render", RunService.RenderStepped, function()
local root = currentRoot()
local hum = currentHumanoid()
local cam = workspace.CurrentCamera
if not (root and hum and cam) then return end
​if not flyVelocityInst or flyVelocityInst.Parent ~= root then
if flyVelocityInst then pcall(function() flyVelocityInst:Destroy() end) end
local bv = Instance.new("BodyVelocity")
bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
bv.Velocity = Vector3.zero
bv.Parent = root
flyVelocityInst = bv
end
​if not flyGyroInst or flyGyroInst.Parent ~= root then
if flyGyroInst then pcall(function() flyGyroInst:Destroy() end) end
local bg = Instance.new("BodyGyro")
bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
bg.P = 1e4
bg.D = 100
bg.Parent = root
flyGyroInst = bg
end
​pcall(function() hum.PlatformStand = true end)
​local look = cam.CFrame.LookVector
local right = cam.CFrame.RightVector
local flatLook = Vector3.new(look.X, 0, look.Z)
local flatRight = Vector3.new(right.X, 0, right.Z)
flatLook = flatLook.Magnitude > 1e-3 and flatLook.Unit or Vector3.new(0, 0, -1)
flatRight = flatRight.Magnitude > 1e-3 and flatRight.Unit or Vector3.new(1, 0, 0)
​local md = hum.MoveDirection
local dir = look * md:Dot(flatLook) + right * md:Dot(flatRight)
​if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
dir += Vector3.yAxis
end
if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
dir -= Vector3.yAxis
end
​pcall(function()
flyVelocityInst.Velocity = dir * playerState.flySpeed
flyGyroInst.CFrame = cam.CFrame
end)
end)
end
​makeSlider(PlayerTab, {
Title = "Fly Speed",
Desc = "Controls how fast your character moves through the air in any direction while Fly mode is enabled.",
Step = 1,
Value = { Min = 10, Max = 300, Default = 60 },
Callback = function(v)
if type(v) == "number" then
playerState.flySpeed = v
end
end,
})
​makeToggle(PlayerTab, {
Title = "Fly",
Desc = "Enables smooth directional flight using WASD or mobile joystick, Space to ascend, and Left Ctrl to descend toward your camera.",
Value = false,
Default = false,
Callback = function(on)
playerState.flyEnabled = on == true
if playerState.flyEnabled then
startFlyMode()
else
stopFlyMode()
end
end,
})
​makeSection(PlayerTab, "Protection")
​makeToggle(PlayerTab, {
Title = "Anti AFK",
Desc = "Simulates periodic controller input whenever Roblox detects inactivity so you never get disconnected after 20 minutes.",
Value = false,
Default = false,
Callback = function(on)
if on then
attachConn("anti_afk", LocalPlayer.Idled, function()
pcall(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new())
end)
end)
else
dropConn("anti_afk")
end
end,
})
​makeToggle(PlayerTab, {
Title = "Anti Fling",
Desc = "Turns off collisions on other players' characters and zeroes extreme velocity spikes to prevent being launched off the map.",
Value = false,
Default = false,
Callback = function(on)
if on then
attachConn("anti_fling", RunService.Stepped, function()
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
for _, p in ipairs(plr.Character:GetDescendants()) do
if p:IsA("BasePart") and p.CanCollide then
pcall(function() p.CanCollide = false end)
end
end
end
end
local root = currentRoot()
if root and not playerState.flyEnabled then
pcall(function()
if root.AssemblyLinearVelocity.Magnitude > 150 or root.AssemblyAngularVelocity.Magnitude > 50 then
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
end
end)
end
end)
else
dropConn("anti_fling")
end
end,
})
​makeSection(PlayerTab, "Character")
​makeToggle(PlayerTab, {
Title = "God Mode",
Desc = "Continuously restores your client-side humanoid health back to maximum whenever you take damage while still alive.",
Value = false,
Default = false,
Callback = function(on)
if on then
attachConn("god_mode", RunService.Heartbeat, function()
local hum = currentHumanoid()
if hum and hum.Health > 0 and hum.Health < hum.MaxHealth then
pcall(function() hum.Health = hum.MaxHealth end)
end
end)
else
dropConn("god_mode")
end
end,
})
​local lastGroundedCF
​makeToggle(PlayerTab, {
Title = "Anti Void",
Desc = "Records your last solid ground position and automatically teleports you back to safety if you fall near the void.",
Value = false,
Default = false,
Callback = function(on)
if on then
attachConn("anti_void", RunService.Heartbeat, function()
local root = currentRoot()
local hum = currentHumanoid()
if not (root and hum) then return end
pcall(function()
if hum.FloorMaterial ~= Enum.Material.Air then
lastGroundedCF = root.CFrame
elseif lastGroundedCF and root.Position.Y < workspace.FallenPartsDestroyHeight + 100 then
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = lastGroundedCF + Vector3.new(0, 5, 0)
end
end)
end)
else
dropConn("anti_void")
end
end,
})
​makeSlider(PlayerTab, {
Title = "Spin Speed",
Desc = "Adjusts the degrees per frame your character rotates around the vertical axis while Spin is active.",
Step = 1,
Value = { Min = 1, Max = 100, Default = 20 },
Callback = function(v)
if type(v) == "number" then
playerState.spinSpeed = v
end
end,
})
​makeToggle(PlayerTab, {
Title = "Spin",
Desc = "Continuously rotates your character horizontally at the configured Spin Speed every frame.",
Value = false,
Default = false,
Callback = function(on)
if on then
attachConn("spin_step", RunService.Heartbeat, function()
local root = currentRoot()
if root then
pcall(function()
root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(playerState.spinSpeed), 0)
end)
end
end)
else
dropConn("spin_step")
end
end,
})
​makeButton(PlayerTab, {
Title = "Sit",
Desc = "Immediately forces your character's humanoid into a seated state wherever you are standing.",
Callback = function()
local hum = currentHumanoid()
if hum then
pcall(function() hum.Sit = true end)
end
end,
})
​makeSlider(PlayerTab, {
Title = "Field of View",
Desc = "Changes your camera's Field of View angle from zoomed-in (30) to wide-angle peripheral vision (120).",
Step = 1,
Value = { Min = 30, Max = 120, Default = 70 },
Callback = function(v)
local cam = workspace.CurrentCamera
if cam and type(v) == "number" then
pcall(function() cam.FieldOfView = v end)
end
end,
})
​makeSection(PlayerTab, "Target Player")
​local function findMatchingPlayer(query)
if type(query) ~= "string" then return nil end
local q = query:lower()
if q == "" then return nil end
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer then
local n = tostring(plr.Name):lower()
local d = tostring(plr.DisplayName):lower()
if n:sub(1, #q) == q or d:sub(1, #q) == q then
return plr
end
end
end
return nil
end
​makeInput(PlayerTab, {
Title = "Player Name",
Desc = "Enter the full or partial username or display name of the player you want to teleport to or spectate.",
Value = "",
Placeholder = "Username",
Callback = function(txt)
playerState.targetLookupText = tostring(txt or "")
end,
})
​makeButton(PlayerTab, {
Title = "Teleport to Player",
Desc = "Instantly moves your character right next to the target player entered in the Player Name box above.",
Callback = function()
local target = findMatchingPlayer(playerState.targetLookupText)
local tRoot = target and target.Character and (target.Character:FindFirstChild("HumanoidRootPart") or target.Character.PrimaryPart)
local myRoot = currentRoot()
if myRoot and tRoot then
pcall(function()
myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
end)
else
pushNotice("Teleport", "Player not found")
end
end,
})
​makeToggle(PlayerTab, {
Title = "Spectate Player",
Desc = "Locks your camera view onto the target player's character and restores your own camera when turned off.",
Value = false,
Default = false,
Callback = function(on)
local cam = workspace.CurrentCamera
if not cam then return end
if on then
local target = findMatchingPlayer(playerState.targetLookupText)
local tHum = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
if tHum then
pcall(function() cam.CameraSubject = tHum end)
else
pushNotice("Spectate", "Player not found")
end
else
local myHum = currentHumanoid()
if myHum then
pcall(function() cam.CameraSubject = myHum end)
end
end
end,
})
​makeSection(PlayerTab, "Misc")
​makeToggle(PlayerTab, {
Title = "Click Teleport",
Desc = "Hold Left Ctrl and click anywhere in the 3D world with your mouse to teleport straight to that location.",
Value = false,
Default = false,
Callback = function(on)
if on then
attachConn("click_tp", UserInputService.InputBegan, function(input, processed)
if processed then return end
if input.UserInputType == Enum.UserInputType.MouseButton1 and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
local root = currentRoot()
local okMouse, mouse = pcall(function() return LocalPlayer:GetMouse() end)
if root and okMouse and mouse and mouse.Hit then
pcall(function()
root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
end)
end
end
end)
else
dropConn("click_tp")
end
end,
})
​makeButton(PlayerTab, {
Title = "Reset Character",
Desc = "Forces your character to respawn immediately by setting your humanoid health to zero.",
Callback = function()
local hum = currentHumanoid()
if hum then
pcall(function() hum.Health = 0 end)
end
end,
})
​makeButton(PlayerTab, {
Title = "Reset All Movement",
Desc = "Restores your WalkSpeed, JumpPower, and global workspace Gravity back to their original default values.",
Callback = function()
local hum = currentHumanoid()
if hum then
pcall(function()
hum.WalkSpeed = BASE_SPEED
hum.JumpPower = BASE_JUMP
end)
end
pcall(function() workspace.Gravity = BASE_GRAVITY end)
pushNotice("Player", "Movement reset to defaults")
end,
})
​local espFolder = Instance.new("Folder")
espFolder.Name = "BoostHubESP"
do
local okGui, container = pcall(function()
return (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
end)
if okGui and container then
espFolder.Parent = container
else
local pGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
if pGui then espFolder.Parent = pGui end
end
end
​local showPlayerESPNames = false
local showNPCESPNames = false
​local function createESPGroup(tintColor, interval, isLabelEnabled, scanFn)
local group = {
records = {},
conn = nil,
lastTick = 0,
}
​local function clearRecord(mdl)
local rec = group.records[mdl]
if rec then
if rec.hl then pcall(function() rec.hl:Destroy() end) end
if rec.bb then pcall(function() rec.bb:Destroy() end) end
group.records[mdl] = nil
end
end
​local function addRecord(mdl, textName)
if not mdl or not mdl.Parent then return end
local anchor = mdl:FindFirstChild("Head") or mdl.PrimaryPart or mdl:FindFirstChildWhichIsA("BasePart")
if not anchor then return end
​local hl = Instance.new("Highlight")
hl.Adornee = mdl
hl.FillColor = tintColor
hl.OutlineColor = Color3.new(1, 1, 1)
hl.FillTransparency = 0.6
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl.Parent = espFolder
​local bb = Instance.new("BillboardGui")
bb.Adornee = anchor
bb.Size = UDim2.fromOffset(200, 30)
bb.StudsOffset = Vector3.new(0, 2.5, 0)
bb.AlwaysOnTop = true
bb.Enabled = isLabelEnabled()
bb.Parent = espFolder
​local lbl = Instance.new("TextLabel")
lbl.BackgroundTransparency = 1
lbl.Size = UDim2.fromScale(1, 1)
lbl.TextColor3 = tintColor
lbl.TextStrokeTransparency = 0.3
lbl.TextScaled = false
lbl.TextSize = 14
lbl.Font = Enum.Font.GothamBold
lbl.Parent = bb
​group.records[mdl] = {
hl = hl,
bb = bb,
lbl = lbl,
name = tostring(textName or mdl.Name),
anchor = anchor,
}
end
​function group.SyncLabels()
local vis = isLabelEnabled()
for _, rec in pairs(group.records) do
if rec.bb then
pcall(function() rec.bb.Enabled = vis end)
end
end
end
​function group.Start()
if group.conn then return end
group.conn = RunService.RenderStepped:Connect(function()
local now = os.clock()
if now - group.lastTick >= interval then
group.lastTick = now
local targets = scanFn() or {}
for mdl in pairs(group.records) do
if not targets[mdl] or not mdl.Parent then
clearRecord(mdl)
end
end
for mdl, n in pairs(targets) do
if not group.records[mdl] then
addRecord(mdl, n)
end
end
end
​local root = currentRoot()
local labelsActive = isLabelEnabled()
for mdl, rec in pairs(group.records) do
if rec.bb then
pcall(function() rec.bb.Enabled = labelsActive end)
end
if labelsActive and rec.anchor and rec.anchor.Parent and rec.lbl then
pcall(function()
local hum = mdl:FindFirstChildOfClass("Humanoid")
local dist = root and math.floor((rec.anchor.Position - root.Position).Magnitude) or 0
local hpStr = hum and string.format(" | %d HP", math.floor(hum.Health)) or ""
rec.lbl.Text = string.format("%s [%dm]%s", rec.name, dist, hpStr)
end)
end
end
end)
end
​function group.Stop()
if group.conn then
pcall(function() group.conn:Disconnect() end)
group.conn = nil
end
for mdl in pairs(group.records) do
clearRecord(mdl)
end
end
​return group
end
​local playerESPGroup = createESPGroup(Color3.fromRGB(255, 70, 70), 0.25, function()
return showPlayerESPNames
end, function()
local found = {}
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
found[plr.Character] = plr.DisplayName
end
end
return found
end)
​local npcESPGroup = createESPGroup(Color3.fromRGB(255, 200, 60), 2, function()
return showNPCESPNames
end, function()
local found = {}
for _, desc in ipairs(workspace:GetDescendants()) do
if desc:IsA("Humanoid") and desc.Health > 0 then
local mdl = desc.Parent
if mdl and mdl:IsA("Model") and mdl ~= LocalPlayer.Character and not Players:GetPlayerFromCharacter(mdl) then
found[mdl] = mdl.Name
end
end
end
return found
end)
​makeSection(ESPTab, "Players")
​makeToggle(ESPTab, {
Title = "Player ESP",
Desc = "Highlights all other players through walls and terrain; names stay hidden by default until ESP Players Name is turned on.",
Value = false,
Default = false,
Callback = function(on)
if on then playerESPGroup.Start() else playerESPGroup.Stop() end
end,
})
​makeToggle(ESPTab, {
Title = "ESP Players Name",
Desc = "Displays floating display names, stud distance, and current health above highlighted players when Player ESP is active.",
Value = false,
Default = false,
Callback = function(on)
showPlayerESPNames = on == true
playerESPGroup.SyncLabels()
end,
})
​makeSection(ESPTab, "NPCs")
​makeToggle(ESPTab, {
Title = "NPC ESP",
Desc = "Highlights all non-player humanoids in the workspace through walls; names remain hidden until ESP NPC Names is enabled.",
Value = false,
Default = false,
Callback = function(on)
if on then npcESPGroup.Start() else npcESPGroup.Stop() end
end,
})
​makeToggle(ESPTab, {
Title = "ESP NPC Names",
Desc = "Displays floating NPC names, stud distance, and remaining health above highlighted NPCs while NPC ESP is active.",
Value = false,
Default = false,
Callback = function(on)
showNPCESPNames = on == true
npcESPGroup.SyncLabels()
end,
})
​makeSection(VisualTab, "Environment & Performance")
​local lightingBackup = {}
pcall(function()
lightingBackup = {
Brightness = Lighting.Brightness,
ClockTime = Lighting.ClockTime,
FogEnd = Lighting.FogEnd,
FogStart = Lighting.FogStart,
Ambient = Lighting.Ambient,
OutdoorAmbient = Lighting.OutdoorAmbient,
GlobalShadows = Lighting.GlobalShadows,
}
end)
​local visualFlags = {
fullbright = false,
noFog = false,
}
​local function setLightingProp(propName, val)
if val ~= nil then
pcall(function()
Lighting[propName] = val
end)
end
end
​local function applyLightingFrame()
if visualFlags.fullbright then
setLightingProp("Brightness", 2)
setLightingProp("ClockTime", 14)
setLightingProp("Ambient", Color3.new(1, 1, 1))
setLightingProp("OutdoorAmbient", Color3.new(1, 1, 1))
setLightingProp("GlobalShadows", false)
end
if visualFlags.noFog then
setLightingProp("FogStart", 1e9)
setLightingProp("FogEnd", 1e9)
local okChildren, children = pcall(function()
return Lighting:GetChildren()
end)
if okChildren and type(children) == "table" then
for _, child in ipairs(children) do
if child and child:IsA("Atmosphere") then
pcall(function() child.Density = 0 end)
end
end
end
end
end
​local function restoreLightingBackup()
for k, v in pairs(lightingBackup) do
setLightingProp(k, v)
end
end
​local function refreshVisualLighting()
if visualFlags.fullbright or visualFlags.noFog then
applyLightingFrame()
attachConn("visual_lighting_loop", RunService.RenderStepped, applyLightingFrame)
else
dropConn("visual_lighting_loop")
restoreLightingBackup()
end
end
​makeToggle(VisualTab, {
Title = "Anti Lag",
Desc = "Boosts FPS by lowering rendering quality, disabling global shadows and particle trails, and converting parts to smooth plastic.",
Value = false,
Default = false,
Callback = function(on)
if on then
if type(settings) == "function" then
pcall(function()
local s = settings()
local r = s and s.Rendering
if r then
r.QualityLevel = Enum.QualityLevel.Level01
end
end)
end
setLightingProp("GlobalShadows", false)
​local okDesc, descendants = pcall(function()
return workspace:GetDescendants()
end)
if okDesc and type(descendants) == "table" then
for _, desc in ipairs(descendants) do
if desc and desc.Parent then
pcall(function()
if desc:IsA("BasePart") then
desc.Material = Enum.Material.SmoothPlastic
desc.Reflectance = 0
elseif desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Beam") or desc:IsA("Smoke") or desc:IsA("Fire") then
desc.Enabled = false
elseif desc:IsA("Decal") or desc:IsA("Texture") then
desc.Transparency = 1
end
end)
end
end
end
pushNotice("Visual", "Anti Lag optimizations applied")
else
if type(settings) == "function" then
pcall(function()
local s = settings()
local r = s and s.Rendering
if r then
r.QualityLevel = Enum.QualityLevel.Automatic
end
end)
end
setLightingProp("GlobalShadows", lightingBackup.GlobalShadows)
pushNotice("Visual", "Rendering quality restored to automatic")
end
end,
})
​makeToggle(VisualTab, {
Title = "No Fog",
Desc = "Removes distance fog and clears atmospheric haze so you can see across the entire map with complete clarity.",
Value = false,
Default = false,
Callback = function(on)
visualFlags.noFog = on == true
refreshVisualLighting()
if not visualFlags.noFog then
setLightingProp("FogStart", lightingBackup.FogStart)
setLightingProp("FogEnd", lightingBackup.FogEnd)
end
end,
})
​makeToggle(VisualTab, {
Title = "Fullbright",
Desc = "Maximizes world brightness, sets time to midday, and eliminates dark shadows so every area is brightly lit.",
Value = false,
Default = false,
Callback = function(on)
visualFlags.fullbright = on == true
refreshVisualLighting()
end,
})
​local shaderList = {}
​local function destroyShaders()
for i = #shaderList, 1, -1 do
local item = shaderList[i]
if item and item.Parent then
pcall(function() item:Destroy() end)
end
shaderList[i] = nil
end
end
​makeToggle(VisualTab, {
Title = "Shaders",
Desc = "Enhances visuals with vibrant color correction, subtle bloom glow, depth of field, and warm sun rays.",
Value = false,
Default = false,
Callback = function(on)
destroyShaders()
if on then
local okSh, created = pcall(function()
local list = {}
​local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "BoostHubShaderCC"
cc.Brightness = 0.04
cc.Contrast = 0.18
cc.Saturation = 0.25
cc.TintColor = Color3.fromRGB(255, 248, 240)
cc.Parent = Lighting
table.insert(list, cc)
​local bloom = Instance.new("BloomEffect")
bloom.Name = "BoostHubShaderBloom"
bloom.Intensity = 0.45
bloom.Size = 24
bloom.Threshold = 1.1
bloom.Parent = Lighting
table.insert(list, bloom)
​local rays = Instance.new("SunRaysEffect")
rays.Name = "BoostHubShaderSunRays"
rays.Intensity = 0.15
rays.Spread = 0.6
rays.Parent = Lighting
table.insert(list, rays)
​return list
end)
if okSh and type(created) == "table" then
for _, obj in ipairs(created) do
table.insert(shaderList, obj)
end
end
pushNotice("Visual", "Shaders enabled")
else
pushNotice("Visual", "Shaders disabled")
end
end,
})
​local botsFolder = Instance.new("Folder")
botsFolder.Name = "BoostHubSpawnedBots"
botsFolder.Parent = workspace
​local npcByLabel = {}
local spawnTargetByLabel = {}
local chosenNPC = ""
local chosenSpawnTarget = ""
local chosenTask = "Follow Me"
local botMoveSpeed = 24
local spawnedBotList = {}
local morphRig = nil
local savedCharProps = {}
​local function syncDropdown(dd, values, currentSelection)
if not dd then return currentSelection end
local copy = {}
for _, v in ipairs(values) do
table.insert(copy, v)
end
​local nextSel = currentSelection
if #copy == 0 then
copy = { "None" }
nextSel = "None"
elseif not table.find(copy, currentSelection) then
nextSel = copy[1]
end
​pcall(function()
if type(dd.Refresh) == "function" then
dd:Refresh(copy, nextSel)
elseif type(dd.SetValues) == "function" then
dd:SetValues(copy)
end
end)
​return nextSel
end
​local function gatherNPCChoices()
local list = {}
table.clear(npcByLabel)
for _, desc in ipairs(workspace:GetDescendants()) do
if desc:IsA("Humanoid") and desc.Health > 0 then
local mdl = desc.Parent
if mdl and mdl:IsA("Model") and mdl ~= LocalPlayer.Character and mdl ~= morphRig and not mdl:IsDescendantOf(botsFolder) and not Players:GetPlayerFromCharacter(mdl) then
local label = string.format("%s [%d]", mdl.Name, #list + 1)
npcByLabel[label] = mdl
table.insert(list, label)
end
end
end
return list
end
​local function gatherTargetChoices()
local list = {}
table.clear(spawnTargetByLabel)
​for _, plr in ipairs(Players:GetPlayers()) do
if plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") then
local label = "[Player] " .. plr.Name
spawnTargetByLabel[label] = plr.Character
table.insert(list, label)
end
end
​for _, desc in ipairs(workspace:GetDescendants()) do
if desc:IsA("Humanoid") and desc.Health > 0 then
local mdl = desc.Parent
if mdl and mdl:IsA("Model") and mdl ~= LocalPlayer.Character and mdl ~= morphRig and not mdl:IsDescendantOf(botsFolder) and not Players:GetPlayerFromCharacter(mdl) then
local label = string.format("[NPC] %s [%d]", mdl.Name, #list + 1)
spawnTargetByLabel[label] = mdl
table.insert(list, label)
end
end
end
​return list
end
​local function cloneCharacterSafe(srcModel, name)
if not srcModel then return nil end
local ok, copy = pcall(function()
local prev = srcModel.Archivable
srcModel.Archivable = true
local c = srcModel:Clone()
srcModel.Archivable = prev
return c
end)
if not ok or not copy then return nil end
​pcall(function() copy.Name = tostring(name) end)
for _, desc in ipairs(copy:GetDescendants()) do
pcall(function()
if desc:IsA("Script") or desc:IsA("LocalScript") then
desc:Destroy()
elseif desc:IsA("BasePart") then
desc.Anchored = false
end
end)
end
return copy
end
​local function hideOwnCharacter(hidden)
local char = currentCharacter()
if not char then return end
​if hidden then
table.clear(savedCharProps)
for _, desc in ipairs(char:GetDescendants()) do
pcall(function()
if desc:IsA("BasePart") then
savedCharProps[desc] = {
Transparency = desc.Transparency,
CanCollide = desc.CanCollide,
}
desc.Transparency = 1
desc.CanCollide = false
elseif desc:IsA("Decal") or desc:IsA("Texture") then
savedCharProps[desc] = { Transparency = desc.Transparency }
desc.Transparency = 1
elseif desc:IsA("BillboardGui") or desc:IsA("SurfaceGui") then
savedCharProps[desc] = { Enabled = desc.Enabled }
desc.Enabled = false
end
end)
end
else
for obj, props in pairs(savedCharProps) do
if obj and obj.Parent then
for propKey, propVal in pairs(props) do
pcall(function() obj[propKey] = propVal end)
end
end
end
table.clear(savedCharProps)
end
end
​local function clearMorphRig()
dropConn("morph_follow")
if morphRig then
pcall(function() morphRig:Destroy() end)
morphRig = nil
end
hideOwnCharacter(false)
local cam = workspace.CurrentCamera
local hum = currentHumanoid()
if cam and hum then
pcall(function() cam.CameraSubject = hum end)
end
end
​makeSection(BotsTab, "Control & View")
​local npcDropdown = makeDropdown(BotsTab, {
Title = "Choose NPC",
Desc = "Lists all active non-player humanoids currently in the workspace and automatically refreshes the list every 10 seconds.",
Values = { "None" },
Value = "None",
Callback = function(v)
chosenNPC = tostring(v or "")
end,
})
​local controllingFlag = false
local viewingFlag = false
​local function endNPCControl()
controllingFlag = false
dropConn("npc_control")
if not viewingFlag then
local cam = workspace.CurrentCamera
local hum = currentHumanoid()
if cam and hum then
pcall(function() cam.CameraSubject = hum end)
end
end
end
​makeToggle(BotsTab, {
Title = "Control NPC",
Desc = "Transfers your camera and movement controls onto the selected NPC so you can walk and jump around as that NPC.",
Value = false,
Default = false,
Callback = function(on)
if not on then
endNPCControl()
return
end
​local npcMdl = npcByLabel[chosenNPC]
local npcHum = npcMdl and npcMdl:FindFirstChildOfClass("Humanoid")
local npcRoot = npcMdl and (npcMdl:FindFirstChild("HumanoidRootPart") or npcMdl.PrimaryPart)
​if not (npcMdl and npcHum and npcRoot) then
pushNotice("Control NPC", "Selected NPC is invalid or gone")
return
end
​controllingFlag = true
local cam = workspace.CurrentCamera
if cam then
pcall(function() cam.CameraSubject = npcHum end)
end
​attachConn("npc_control", RunService.RenderStepped, function()
if not controllingFlag or not npcMdl.Parent or npcHum.Health <= 0 then
endNPCControl()
return
end
​local myHum = currentHumanoid()
local md = myHum and myHum.MoveDirection or Vector3.zero
pcall(function() npcHum.WalkSpeed = math.max(botMoveSpeed, 16) end)
​if md.Magnitude > 0.05 then
local goal = npcRoot.Position + (md.Unit * 6)
pcall(function() npcHum:MoveTo(goal) end)
local lookVec = Vector3.new(md.X, 0, md.Z)
if lookVec.Magnitude > 0.01 then
pcall(function()
npcRoot.CFrame = CFrame.lookAt(npcRoot.Position, npcRoot.Position + lookVec)
end)
end
else
pcall(function() npcHum:MoveTo(npcRoot.Position) end)
end
​if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
pcall(function() npcHum.Jump = true end)
end
end)
​pushNotice("Control NPC", "Controlling " .. npcMdl.Name)
end,
})
​makeToggle(BotsTab, {
Title = "View NPC",
Desc = "Attaches your camera directly to the selected NPC so you can observe where it goes without moving your own character.",
Value = false,
Default = false,
Callback = function(on)
viewingFlag = on == true
local cam = workspace.CurrentCamera
if not cam then return end
​if viewingFlag then
local npcMdl = npcByLabel[chosenNPC]
local npcHum = npcMdl and npcMdl:FindFirstChildOfClass("Humanoid")
if npcHum then
pcall(function() cam.CameraSubject = npcHum end)
pushNotice("View NPC", "Viewing " .. npcMdl.Name)
else
viewingFlag = false
pushNotice("View NPC", "Selected NPC not found")
end
elseif not controllingFlag then
local myHum = currentHumanoid()
if myHum then
pcall(function() cam.CameraSubject = myHum end)
end
end
end,
})
​makeSection(BotsTab, "Spawn & Become")
​local targetDropdown = makeDropdown(BotsTab, {
Title = "Choose Player or NPC",
Desc = "Displays every active player and NPC available to clone or morph into, refreshing automatically every 10 seconds.",
Values = { "None" },
Value = "None",
Callback = function(v)
chosenSpawnTarget = tostring(v or "")
end,
})
​makeButton(BotsTab, {
Title = "Spawn As NPC",
Desc = "Creates a local client-side clone of the selected player or NPC right next to your character that you can command with tasks.",
Callback = function()
local src = spawnTargetByLabel[chosenSpawnTarget]
if not src then
pushNotice("Spawn As NPC", "Select a valid player or NPC first")
return
end
​local botModel = cloneCharacterSafe(src, tostring(src.Name) .. "_Bot")
if not botModel then
pushNotice("Spawn As NPC", "Could not clone selected target")
return
end
​botModel.Parent = botsFolder
local botHum = botModel:FindFirstChildOfClass("Humanoid")
local botRoot = botModel:FindFirstChild("HumanoidRootPart") or botModel.PrimaryPart
local srcRoot = src:FindFirstChild("HumanoidRootPart") or src.PrimaryPart
local myRoot = currentRoot()
​if botHum then
pcall(function() botHum.WalkSpeed = botMoveSpeed end)
end
​local spawnPos = (myRoot and (myRoot.CFrame * CFrame.new(math.random(-6, 6), 0, -5)))
or (srcRoot and (srcRoot.CFrame * CFrame.new(4, 0, 0)))
or CFrame.new(0, 5, 0)
​pcall(function()
if botRoot then
botRoot.CFrame = spawnPos
else
botModel:PivotTo(spawnPos)
end
end)
​table.insert(spawnedBotList, {
model = botModel,
hum = botHum,
root = botRoot,
task = "Idle",
angle = (#spawnedBotList + 1) * (math.pi / 3),
dest = spawnPos.Position + Vector3.new(math.random(-35, 35), 0, math.random(-35, 35)),
})
​pushNotice("Spawn As NPC", "Spawned client-side bot: " .. botModel.Name)
end,
})
​makeDropdown(BotsTab, {
Title = "Bot Task",
Desc = "Selects the AI behavior routine (Follow Me, Orbit Others, or Just Travel) that will be assigned to your spawned bots.",
Values = { "Follow Me", "Orbit Others", "Just Travel" },
Value = "Follow Me",
Callback = function(v)
chosenTask = tostring(v or "Follow Me")
end,
})
​makeButton(BotsTab, {
Title = "Do Task",
Desc = "Commands all currently spawned client-side bots to immediately begin executing the selected Bot Task behavior.",
Callback = function()
local total = 0
for i = #spawnedBotList, 1, -1 do
local b = spawnedBotList[i]
if b.model and b.model.Parent then
b.task = chosenTask
if b.hum then
pcall(function() b.hum.WalkSpeed = botMoveSpeed end)
end
if chosenTask == "Just Travel" and b.root then
b.dest = b.root.Position + Vector3.new(math.random(-45, 45), 0, math.random(-45, 45))
end
total += 1
else
table.remove(spawnedBotList, i)
end
end
pushNotice("Bot Task", string.format("Set '%s' for %d bot(s)", chosenTask, total))
end,
})
​makeToggle(BotsTab, {
Title = "Become NPC",
Desc = "Hides your original character on your client and replaces your visual appearance with a clone of the chosen player or NPC.",
Value = false,
Default = false,
Callback = function(on)
if not on then
clearMorphRig()
pushNotice("Become NPC", "Restored your character")
return
end
​local src = spawnTargetByLabel[chosenSpawnTarget]
local myRoot = currentRoot()
if not (src and myRoot) then
pushNotice("Become NPC", "Select a valid player or NPC first")
return
end
​clearMorphRig()
​local fakeChar = cloneCharacterSafe(src, tostring(LocalPlayer.Name) .. "_ClientMorph")
if not fakeChar then
pushNotice("Become NPC", "Could not create client-side morph")
return
end
​for _, p in ipairs(fakeChar:GetDescendants()) do
if p:IsA("BasePart") then
pcall(function()
p.CanCollide = false
p.Anchored = false
end)
end
end
​fakeChar.Parent = botsFolder
morphRig = fakeChar
hideOwnCharacter(true)
​local fRoot = fakeChar:FindFirstChild("HumanoidRootPart") or fakeChar.PrimaryPart
local fHum = fakeChar:FindFirstChildOfClass("Humanoid")
​attachConn("morph_follow", RunService.RenderStepped, function()
local r = currentRoot()
if not (r and fakeChar.Parent) then
clearMorphRig()
return
end
if fRoot then
pcall(function() fRoot.CFrame = r.CFrame end)
end
if fHum then
local h = currentHumanoid()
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
​pushNotice("Become NPC", "Now appearing as " .. src.Name .. " (client-side)")
end,
})
​makeSlider(BotsTab, {
Title = "Bot Speed",
Desc = "Adjusts the walking and running speed of all client-side spawned bots while they follow, orbit, or travel around the map.",
Step = 1,
Value = { Min = 8, Max = 200, Default = 24 },
Callback = function(v)
if type(v) == "number" then
botMoveSpeed = v
for _, b in ipairs(spawnedBotList) do
if b.hum and b.hum.Parent then
pcall(function() b.hum.WalkSpeed = botMoveSpeed end)
end
end
end
end,
})
​attachConn("bots_behavior_loop", RunService.Heartbeat, function(dt)
local myRoot = currentRoot()
for i = #spawnedBotList, 1, -1 do
local b = spawnedBotList[i]
if not (b.model and b.model.Parent and b.hum and b.root and b.hum.Health > 0) then
table.remove(spawnedBotList, i)
else
pcall(function() b.hum.WalkSpeed = botMoveSpeed end)
​if b.task == "Follow Me" and myRoot then
local offset = Vector3.new(math.cos(b.angle) * 5, 0, math.sin(b.angle) * 5)
pcall(function() b.hum:MoveTo(myRoot.Position + offset) end)
elseif b.task == "Orbit Others" then
local center
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
local pRoot = plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character.PrimaryPart
if pRoot then
center = pRoot.Position
break
end
end
end
if not center and myRoot then
center = myRoot.Position
end
if center then
b.angle += dt * 1.5
local pos = center + Vector3.new(math.cos(b.angle) * 8, 0, math.sin(b.angle) * 8)
pcall(function() b.hum:MoveTo(pos) end)
end
elseif b.task == "Just Travel" then
local dist = (b.root.Position - b.dest).Magnitude
if dist < 6 then
b.dest = b.root.Position + Vector3.new(math.random(-45, 45), 0, math.random(-45, 45))
end
pcall(function() b.hum:MoveTo(b.dest) end)
end
end
end
end)
​task.spawn(function()
while HubWindow do
local npcs = gatherNPCChoices()
chosenNPC = syncDropdown(npcDropdown, npcs, chosenNPC)
​local targets = gatherTargetChoices()
chosenSpawnTarget = syncDropdown(targetDropdown, targets, chosenSpawnTarget)
​task.wait(10)
end
end)
​makeSection(SettingsTab, "Community")
​makeButton(SettingsTab, {
Title = "Join Discord Server",
Desc = "Sends an instant Discord client invite and copies the Boost Hub community server link directly to your clipboard.",
Callback = function()
local inviteLink = "https://discord.gg/fdNcwysDg"
local inviteCode = "fdNcwysDg"
​local reqApi = (syn and syn.request) or (http and http.request) or http_request or request
if type(reqApi) == "function" then
pcall(function()
reqApi({
Url = "http://127.0.0.1:6463/rpc?v=1",
Method = "POST",
Headers = {
["Content-Type"] = "application/json",
["Origin"] = "https://discord.com",
},
Body = HttpService:JSONEncode({
cmd = "INVITE_BROWSER",
args = { code = inviteCode },
nonce = HttpService:GenerateGUID(false),
}),
})
end)
end
​if type(setclipboard) == "function" then
pcall(function() setclipboard(inviteLink) end)
end
​pushNotice("Discord", "Invite sent to Discord (link also copied): " .. inviteLink)
end,
})
​if type(HubWindow.SelectTab) == "function" then
pcall(function() HubWindow:SelectTab(1) end)
end
​pushNotice("Welcome! ", "Loaded. Press RightShift to toggle the window.")
