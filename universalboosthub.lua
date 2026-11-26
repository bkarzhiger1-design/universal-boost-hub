local function fetchSource(url)
local okGet, body = pcall(function()
return game:HttpGet(url)
end)
if okGet and type(body) == "string" and body ~= "" then
return body
end
​local okHttp, httpSvc = pcall(function()
return game:GetService("HttpService")
end)
if okHttp and httpSvc and type(httpSvc.GetAsync) == "function" then
local okAsync, res = pcall(function()
return httpSvc:GetAsync(url)
end)
if okAsync and type(res) == "string" and res ~= "" then
return res
end
end
​local reqFn = request or http_request or (http and http.request) or (syn and syn.request)
if type(reqFn) == "function" then
local okReq, res = pcall(function()
return reqFn({ Url = url, Method = "GET" })
end)
if okReq and type(res) == "table" and type(res.Body) == "string" and res.Body ~= "" then
return res.Body
end
end
​return nil
end
​local function runSource(source)
if type(source) ~= "string" or source == "" then
return nil, "Empty source"
end
​local loader = loadstring or load
if type(loader) ~= "function" then
return nil, "No loader function"
end
​local okCompile, chunkOrErr = pcall(loader, source)
if not okCompile or type(chunkOrErr) ~= "function" then
return nil, tostring(chunkOrErr)
end
​local okExec, result = pcall(chunkOrErr)
if not okExec then
return nil, tostring(result)
end
​return result, nil
end
​local function loadWindUI()
local endpoints = {
"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
}
​for _, link in ipairs(endpoints) do
local src = fetchSource(link)
if src then
local lib, err = runSource(src)
if type(lib) == "table" and type(lib.CreateWindow) == "function" then
return lib, nil
end
if err then
warn("[Boost Hub] WindUI error: " .. err)
end
end
end
​return nil, "Could not initialize WindUI"
end
​local WindUI, windErr = loadWindUI()
if not WindUI then
warn("[Boost Hub] " .. tostring(windErr))
return
end
​local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
​local lp = Players.LocalPlayer
if not lp then
lp = Players.PlayerAdded:Wait()
end
​local function getCharacter()
return lp and lp.Character or nil
end
​local function getHumanoid()
local char = getCharacter()
if not char then return nil end
return char:FindFirstChildOfClass("Humanoid")
end
​local function getRootPart()
local char = getCharacter()
if not char then return nil end
return char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
end
​local function notify(title, text)
if type(WindUI.Notify) == "function" then
pcall(function()
WindUI:Notify({
Title = tostring(title),
Content = tostring(text),
Duration = 3,
})
end)
end
end
​local connections = {}
​local function clearConnection(key)
local conn = connections[key]
if conn then
pcall(function()
conn:Disconnect()
end)
connections[key] = nil
end
end
​local function setConnection(key, signal, callback)
clearConnection(key)
if signal and type(signal.Connect) == "function" and type(callback) == "function" then
local ok, conn = pcall(function()
return signal:Connect(callback)
end)
if ok and conn then
connections[key] = conn
end
end
end
​local function executeRemoteScript(label, url)
task.spawn(function()
local src = fetchSource(url)
if not src then
notify("Loader", label .. " failed to download")
return
end
local _, err = runSource(src)
if err then
notify("Loader", label .. " error: " .. err)
else
notify("Loader", label .. " loaded")
end
end)
end
​local okWin, Window = pcall(function()
return WindUI:CreateWindow({
Title = "Boost Hub",
Icon = "rocket",
Author = "Boost Hub",
Folder = "BoostHub",
Size = UDim2.fromOffset(580, 460),
Theme = "Dark",
})
end)
​if not okWin or not Window then
warn("[Boost Hub] Failed to create main window.")
return
end
​if type(Window.SetToggleKey) == "function" then
pcall(function()
Window:SetToggleKey(Enum.KeyCode.RightShift)
end)
end
​local function createTabSafe(title, icon)
if type(Window.Tab) ~= "function" then return nil end
local ok, tab = pcall(function()
return Window:Tab({ Title = title, Icon = icon })
end)
return ok and tab or nil
end
​local MainTab = createTabSafe("Main", "house")
local PlayerTab = createTabSafe("Player", "user")
local ESPTab = createTabSafe("ESP", "eye")
local VisualTab = createTabSafe("Visual", "sun")
local BotsTab = createTabSafe("Bots", "bot")
local SettingsTab = createTabSafe("Settings", "settings")
​local function addSectionSafe(tab, title)
if tab and type(tab.Section) == "function" then
pcall(function() tab:Section({ Title = title }) end)
end
end
​local function addButtonSafe(tab, cfg)
if tab and type(tab.Button) == "function" then
pcall(function() tab:Button(cfg) end)
end
end
​local function addToggleSafe(tab, cfg)
if tab and type(tab.Toggle) == "function" then
pcall(function() tab:Toggle(cfg) end)
end
end
​local function addSliderSafe(tab, cfg)
if tab and type(tab.Slider) == "function" then
pcall(function() tab:Slider(cfg) end)
end
end
​local function addInputSafe(tab, cfg)
if tab and type(tab.Input) == "function" then
pcall(function() tab:Input(cfg) end)
end
end
​local function addDropdownSafe(tab, cfg)
if tab and type(tab.Dropdown) == "function" then
local ok, dd = pcall(function() return tab:Dropdown(cfg) end)
if ok then return dd end
end
return nil
end
​addSectionSafe(MainTab, "Script Loaders")
​addButtonSafe(MainTab, {
Title = "Infinite Yield",
Desc = "Executes the Infinite Yield admin command bar with hundreds of universal movement, inspection, and server utility commands.",
Callback = function()
executeRemoteScript("Infinite Yield", "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source")
end,
})
​addButtonSafe(MainTab, {
Title = "Dex Explorer",
Desc = "Opens a live workspace and instance hierarchy viewer so you can inspect game objects, properties, and scripts in real time.",
Callback = function()
executeRemoteScript("Dex Explorer", "https://raw.githubusercontent.com/infyiff/backup/main/dex.lua")
end,
})
​addButtonSafe(MainTab, {
Title = "SimpleSpy",
Desc = "Launches a remote event and remote function logger to monitor client-server communication and copy generated remote calls.",
Callback = function()
executeRemoteScript("SimpleSpy", "https://raw.githubusercontent.com/exxtremestuffs/SimpleSpySource/master/SimpleSpy.lua")
end,
})
​addButtonSafe(MainTab, {
Title = "CMD-X",
Desc = "Loads the CMD-X command-line interface featuring fast autocomplete commands for player actions, camera control, and utilities.",
Callback = function()
executeRemoteScript("CMD-X", "https://raw.githubusercontent.com/CMD-X/CMD-X/master/Source")
end,
})
​addButtonSafe(MainTab, {
Title = "Fates Admin",
Desc = "Executes Fates Admin, a full-featured admin command suite with customizable prefixes, keybinds, and character utilities.",
Callback = function()
executeRemoteScript("Fates Admin", "https://raw.githubusercontent.com/fatesc/fates-admin/main/main.lua")
end,
})
​addButtonSafe(MainTab, {
Title = "Nameless Admin",
Desc = "Loads Nameless Admin for lightweight, responsive command execution with minimal performance overhead across any game.",
Callback = function()
executeRemoteScript("Nameless Admin", "https://raw.githubusercontent.com/FilteringEnabled/NamelessAdmin/main/Source")
end,
})
​addSectionSafe(MainTab, "Utility")
​addButtonSafe(MainTab, {
Title = "Rejoin Server",
Desc = "Reconnects your client directly back into the exact same server instance, or starts a fresh session if you are alone.",
Callback = function()
local list = Players:GetPlayers()
if #list <= 1 then
pcall(function() lp:Kick("\nRejoining...") end)
task.wait()
pcall(function() TeleportService:Teleport(game.PlaceId, lp) end)
else
pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp) end)
end
end,
})
​addButtonSafe(MainTab, {
Title = "Small Server Hop",
Desc = "Scans available public servers for the current experience and teleports you into the one with the lowest player count.",
Callback = function()
notify("Server Hop", "Searching for a small server...")
task.spawn(function()
local apiUrl = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
local raw = fetchSource(apiUrl)
if not raw then
notify("Server Hop", "Could not fetch the server list")
return
end
​local okDecode, decoded = pcall(function()
return HttpService:JSONDecode(raw)
end)
if not okDecode or type(decoded) ~= "table" or type(decoded.data) ~= "table" then
notify("Server Hop", "Invalid server list response")
return
end
​local smallest
for _, srv in ipairs(decoded.data) do
if type(srv) == "table" and srv.id ~= game.JobId and type(srv.playing) == "number" and type(srv.maxPlayers) == "number" and srv.playing < srv.maxPlayers then
if not smallest or srv.playing < smallest.playing then
smallest = srv
end
end
end
​if smallest and smallest.id then
notify("Server Hop", ("Joining server with %d player(s)"):format(smallest.playing))
pcall(function()
TeleportService:TeleportToPlaceInstance(game.PlaceId, smallest.id, lp)
end)
else
notify("Server Hop", "No other server found")
end
end)
end,
})
​local defaultWalkSpeed = 16
local defaultJumpPower = 50
local defaultGravity = workspace.Gravity
​local playerSettings = {
walkSpeedActive = false,
walkSpeedValue = 50,
jumpPowerActive = false,
jumpPowerValue = 100,
flyActive = false,
flySpeedValue = 60,
spinSpeedValue = 20,
targetQuery = "",
}
​addSectionSafe(PlayerTab, "Movement")
​addSliderSafe(PlayerTab, {
Title = "WalkSpeed",
Desc = "Sets the target movement speed value applied to your character whenever Enable WalkSpeed is turned on.",
Step = 1,
Value = { Min = 16, Max = 300, Default = 50 },
Callback = function(val)
if type(val) == "number" then
playerSettings.walkSpeedValue = val
end
end,
})
​addToggleSafe(PlayerTab, {
Title = "Enable WalkSpeed",
Desc = "Continuously enforces your chosen WalkSpeed value every frame so game scripts cannot reset it back to default.",
Value = false,
Default = false,
Callback = function(enabled)
playerSettings.walkSpeedActive = enabled == true
if not playerSettings.walkSpeedActive then
local hum = getHumanoid()
if hum then
pcall(function() hum.WalkSpeed = defaultWalkSpeed end)
end
end
end,
})
​addSliderSafe(PlayerTab, {
Title = "JumpPower",
Desc = "Sets the upward jump force applied to your humanoid whenever Enable JumpPower is active.",
Step = 1,
Value = { Min = 50, Max = 400, Default = 100 },
Callback = function(val)
if type(val) == "number" then
playerSettings.jumpPowerValue = val
end
end,
})
​addToggleSafe(PlayerTab, {
Title = "Enable JumpPower",
Desc = "Forces UseJumpPower on your humanoid and locks your custom jump height across respawns and game resets.",
Value = false,
Default = false,
Callback = function(enabled)
playerSettings.jumpPowerActive = enabled == true
if not playerSettings.jumpPowerActive then
local hum = getHumanoid()
if hum then
pcall(function() hum.JumpPower = defaultJumpPower end)
end
end
end,
})
​setConnection("movement_enforcer", RunService.Heartbeat, function()
local hum = getHumanoid()
if not hum then return end
if playerSettings.walkSpeedActive then
pcall(function() hum.WalkSpeed = playerSettings.walkSpeedValue end)
end
if playerSettings.jumpPowerActive then
pcall(function()
hum.UseJumpPower = true
hum.JumpPower = playerSettings.jumpPowerValue
end)
end
end)
​addSliderSafe(PlayerTab, {
Title = "Gravity",
Desc = "Adjusts the global workspace gravity strength, letting you float in low gravity or drop rapidly at higher settings.",
Step = 1,
Value = { Min = 0, Max = 400, Default = math.floor(defaultGravity) },
Callback = function(val)
if type(val) == "number" then
pcall(function() workspace.Gravity = val end)
end
end,
})
​addToggleSafe(PlayerTab, {
Title = "Infinite Jump",
Desc = "Allows you to jump repeatedly in mid-air every time you press the jump button or spacebar.",
Value = false,
Default = false,
Callback = function(enabled)
if enabled then
setConnection("infinite_jump", UserInputService.JumpRequest, function()
local hum = getHumanoid()
if hum then
pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
end
end)
else
clearConnection("infinite_jump")
end
end,
})
​addToggleSafe(PlayerTab, {
Title = "Noclip",
Desc = "Disables collisions on all parts of your character so you can walk smoothly through walls, doors, and solid obstacles.",
Value = false,
Default = false,
Callback = function(enabled)
if enabled then
setConnection("noclip_loop", RunService.Stepped, function()
local char = getCharacter()
if not char then return end
for _, desc in ipairs(char:GetDescendants()) do
if desc:IsA("BasePart") and desc.CanCollide then
pcall(function() desc.CanCollide = false end)
end
end
end)
else
clearConnection("noclip_loop")
end
end,
})
​addSectionSafe(PlayerTab, "Fly")
​local activeFlyVel
local activeFlyGyro
​local function stopFlight()
clearConnection("flight_loop")
if activeFlyVel then
pcall(function() activeFlyVel:Destroy() end)
activeFlyVel = nil
end
if activeFlyGyro then
pcall(function() activeFlyGyro:Destroy() end)
activeFlyGyro = nil
end
local hum = getHumanoid()
if hum then
pcall(function() hum.PlatformStand = false end)
end
end
​local function startFlight()
setConnection("flight_loop", RunService.RenderStepped, function()
local root = getRootPart()
local hum = getHumanoid()
local cam = workspace.CurrentCamera
if not (root and hum and cam) then return end
​if not activeFlyVel or activeFlyVel.Parent ~= root then
if activeFlyVel then pcall(function() activeFlyVel:Destroy() end) end
local bv = Instance.new("BodyVelocity")
bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
bv.Velocity = Vector3.zero
bv.Parent = root
activeFlyVel = bv
end
​if not activeFlyGyro or activeFlyGyro.Parent ~= root then
if activeFlyGyro then pcall(function() activeFlyGyro:Destroy() end) end
local bg = Instance.new("BodyGyro")
bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
bg.P = 1e4
bg.D = 100
bg.Parent = root
activeFlyGyro = bg
end
​pcall(function() hum.PlatformStand = true end)
​local look = cam.CFrame.LookVector
local right = cam.CFrame.RightVector
local flatLook = Vector3.new(look.X, 0, look.Z)
local flatRight = Vector3.new(right.X, 0, right.Z)
flatLook = flatLook.Magnitude > 1e-3 and flatLook.Unit or Vector3.new(0, 0, -1)
flatRight = flatRight.Magnitude > 1e-3 and flatRight.Unit or Vector3.new(1, 0, 0)
​local moveVec = hum.MoveDirection
local direction = look * moveVec:Dot(flatLook) + right * moveVec:Dot(flatRight)
​if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
direction += Vector3.yAxis
end
if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
direction -= Vector3.yAxis
end
​pcall(function()
activeFlyVel.Velocity = direction * playerSettings.flySpeedValue
activeFlyGyro.CFrame = cam.CFrame
end)
end)
end
​addSliderSafe(PlayerTab, {
Title = "Fly Speed",
Desc = "Controls how fast your character moves through the air in any direction while Fly mode is enabled.",
Step = 1,
Value = { Min = 10, Max = 300, Default = 60 },
Callback = function(val)
if type(val) == "number" then
playerSettings.flySpeedValue = val
end
end,
})
​addToggleSafe(PlayerTab, {
Title = "Fly",
Desc = "Enables smooth directional flight using WASD or mobile joystick, Space to ascend, and Left Ctrl to descend toward your camera.",
Value = false,
Default = false,
Callback = function(enabled)
playerSettings.flyActive = enabled == true
if playerSettings.flyActive then
startFlight()
else
stopFlight()
end
end,
})
​addSectionSafe(PlayerTab, "Protection")
​addToggleSafe(PlayerTab, {
Title = "Anti AFK",
Desc = "Simulates periodic controller input whenever Roblox detects inactivity so you never get disconnected after 20 minutes.",
Value = false,
Default = false,
Callback = function(enabled)
if enabled then
setConnection("anti_afk", lp.Idled, function()
pcall(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new())
end)
end)
else
clearConnection("anti_afk")
end
end,
})
​addToggleSafe(PlayerTab, {
Title = "Anti Fling",
Desc = "Turns off collisions on other players' characters and zeroes extreme velocity spikes to prevent being launched off the map.",
Value = false,
Default = false,
Callback = function(enabled)
if enabled then
setConnection("anti_fling", RunService.Stepped, function()
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= lp and plr.Character then
for _, desc in ipairs(plr.Character:GetDescendants()) do
if desc:IsA("BasePart") and desc.CanCollide then
pcall(function() desc.CanCollide = false end)
end
end
end
end
local root = getRootPart()
if root and not playerSettings.flyActive then
pcall(function()
if root.AssemblyLinearVelocity.Magnitude > 150 or root.AssemblyAngularVelocity.Magnitude > 50 then
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
end
end)
end
end)
else
clearConnection("anti_fling")
end
end,
})
​addSectionSafe(PlayerTab, "Character")
​addToggleSafe(PlayerTab, {
Title = "God Mode",
Desc = "Continuously restores your client-side humanoid health back to maximum whenever you take damage while still alive.",
Value = false,
Default = false,
Callback = function(enabled)
if enabled then
setConnection("god_mode", RunService.Heartbeat, function()
local hum = getHumanoid()
if hum and hum.Health > 0 and hum.Health < hum.MaxHealth then
pcall(function() hum.Health = hum.MaxHealth end)
end
end)
else
clearConnection("god_mode")
end
end,
})
​local savedGroundCFrame
​addToggleSafe(PlayerTab, {
Title = "Anti Void",
Desc = "Records your last solid ground position and automatically teleports you back to safety if you fall near the void.",
Value = false,
Default = false,
Callback = function(enabled)
if enabled then
setConnection("anti_void", RunService.Heartbeat, function()
local root = getRootPart()
local hum = getHumanoid()
if not (root and hum) then return end
pcall(function()
if hum.FloorMaterial ~= Enum.Material.Air then
savedGroundCFrame = root.CFrame
elseif savedGroundCFrame and root.Position.Y < workspace.FallenPartsDestroyHeight + 100 then
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = savedGroundCFrame + Vector3.new(0, 5, 0)
end
end)
end)
else
clearConnection("anti_void")
end
end,
})
​addSliderSafe(PlayerTab, {
Title = "Spin Speed",
Desc = "Adjusts the degrees per frame your character rotates around the vertical axis while Spin is active.",
Step = 1,
Value = { Min = 1, Max = 100, Default = 20 },
Callback = function(val)
if type(val) == "number" then
playerSettings.spinSpeedValue = val
end
end,
})
​addToggleSafe(PlayerTab, {
Title = "Spin",
Desc = "Continuously rotates your character horizontally at the configured Spin Speed every frame.",
Value = false,
Default = false,
Callback = function(enabled)
if enabled then
setConnection("spin_loop", RunService.Heartbeat, function()
local root = getRootPart()
if root then
pcall(function()
root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(playerSettings.spinSpeedValue), 0)
end)
end
end)
else
clearConnection("spin_loop")
end
end,
})
​addButtonSafe(PlayerTab, {
Title = "Sit",
Desc = "Immediately forces your character's humanoid into a seated state wherever you are standing.",
Callback = function()
local hum = getHumanoid()
if hum then
pcall(function() hum.Sit = true end)
end
end,
})
​addSliderSafe(PlayerTab, {
Title = "Field of View",
Desc = "Changes your camera's Field of View angle from zoomed-in (30) to wide-angle peripheral vision (120).",
Step = 1,
Value = { Min = 30, Max = 120, Default = 70 },
Callback = function(val)
local cam = workspace.CurrentCamera
if cam and type(val) == "number" then
pcall(function() cam.FieldOfView = val end)
end
end,
})
​addSectionSafe(PlayerTab, "Target Player")
​local function resolvePlayer(partialName)
if type(partialName) ~= "string" then return nil end
local needle = partialName:lower()
if needle == "" then return nil end
​for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= lp then
local uName = tostring(plr.Name):lower()
local dName = tostring(plr.DisplayName):lower()
if uName:sub(1, #needle) == needle or dName:sub(1, #needle) == needle then
return plr
end
end
end
return nil
end
​addInputSafe(PlayerTab, {
Title = "Player Name",
Desc = "Enter the full or partial username or display name of the player you want to teleport to or spectate.",
Value = "",
Placeholder = "Username",
Callback = function(txt)
playerSettings.targetQuery = tostring(txt or "")
end,
})
​addButtonSafe(PlayerTab, {
Title = "Teleport to Player",
Desc = "Instantly moves your character right next to the target player entered in the Player Name box above.",
Callback = function()
local targetPlr = resolvePlayer(playerSettings.targetQuery)
local targetRoot = targetPlr and targetPlr.Character and (targetPlr.Character:FindFirstChild("HumanoidRootPart") or targetPlr.Character.PrimaryPart)
local myRoot = getRootPart()
if myRoot and targetRoot then
pcall(function()
myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
end)
else
notify("Teleport", "Player not found")
end
end,
})
​addToggleSafe(PlayerTab, {
Title = "Spectate Player",
Desc = "Locks your camera view onto the target player's character and restores your own camera when turned off.",
Value = false,
Default = false,
Callback = function(enabled)
local cam = workspace.CurrentCamera
if not cam then return end
if enabled then
local targetPlr = resolvePlayer(playerSettings.targetQuery)
local targetHum = targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChildOfClass("Humanoid")
if targetHum then
pcall(function() cam.CameraSubject = targetHum end)
else
notify("Spectate", "Player not found")
end
else
local myHum = getHumanoid()
if myHum then
pcall(function() cam.CameraSubject = myHum end)
end
end
end,
})
​addSectionSafe(PlayerTab, "Misc")
​addToggleSafe(PlayerTab, {
Title = "Click Teleport",
Desc = "Hold Left Ctrl and click anywhere in the 3D world with your mouse to teleport straight to that location.",
Value = false,
Default = false,
Callback = function(enabled)
if enabled then
setConnection("click_teleport", UserInputService.InputBegan, function(input, processed)
if processed then return end
if input.UserInputType == Enum.UserInputType.MouseButton1 and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
local root = getRootPart()
local mouse = lp:GetMouse()
if root and mouse and mouse.Hit then
pcall(function()
root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
end)
end
end
end)
else
clearConnection("click_teleport")
end
end,
})
​addButtonSafe(PlayerTab, {
Title = "Reset Character",
Desc = "Forces your character to respawn immediately by setting your humanoid health to zero.",
Callback = function()
local hum = getHumanoid()
if hum then
pcall(function() hum.Health = 0 end)
end
end,
})
​addButtonSafe(PlayerTab, {
Title = "Reset All Movement",
Desc = "Restores your WalkSpeed, JumpPower, and global workspace Gravity back to their original default values.",
Callback = function()
local hum = getHumanoid()
if hum then
pcall(function()
hum.WalkSpeed = defaultWalkSpeed
hum.JumpPower = defaultJumpPower
end)
end
pcall(function() workspace.Gravity = defaultGravity end)
notify("Player", "Movement reset to defaults")
end,
})
​local espContainer = Instance.new("Folder")
espContainer.Name = "BoostHubESP"
do
local okGui, uiParent = pcall(function()
return (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
end)
if okGui and uiParent then
espContainer.Parent = uiParent
else
local pGui = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5)
if pGui then espContainer.Parent = pGui end
end
end
​local showPlayerLabels = false
local showNPCLabels = false
​local function buildESPTracker(highlightColor, refreshInterval, getNameFlag, gatherTargets)
local tracker = {
items = {},
loopConn = nil,
lastScan = 0,
}
​local function clearEntry(model)
local entry = tracker.items[model]
if entry then
if entry.highlight then pcall(function() entry.highlight:Destroy() end) end
if entry.billboard then pcall(function() entry.billboard:Destroy() end) end
tracker.items[model] = nil
end
end
​local function createEntry(model, labelText)
if not model or not model.Parent then return end
local anchor = model:FindFirstChild("Head") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
if not anchor then return end
​local hl = Instance.new("Highlight")
hl.Adornee = model
hl.FillColor = highlightColor
hl.OutlineColor = Color3.new(1, 1, 1)
hl.FillTransparency = 0.6
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl.Parent = espContainer
​local bGui = Instance.new("BillboardGui")
bGui.Adornee = anchor
bGui.Size = UDim2.fromOffset(200, 30)
bGui.StudsOffset = Vector3.new(0, 2.5, 0)
bGui.AlwaysOnTop = true
bGui.Enabled = getNameFlag()
bGui.Parent = espContainer
​local txt = Instance.new("TextLabel")
txt.BackgroundTransparency = 1
txt.Size = UDim2.fromScale(1, 1)
txt.TextColor3 = highlightColor
txt.TextStrokeTransparency = 0.3
txt.TextScaled = false
txt.TextSize = 14
txt.Font = Enum.Font.GothamBold
txt.Parent = bGui
​tracker.items[model] = {
highlight = hl,
billboard = bGui,
label = txt,
name = tostring(labelText or model.Name),
anchor = anchor,
}
end
​function tracker.RefreshLabelVisibility()
local visible = getNameFlag()
for _, entry in pairs(tracker.items) do
if entry.billboard then
pcall(function() entry.billboard.Enabled = visible end)
end
end
end
​function tracker.Enable()
if tracker.loopConn then return end
tracker.loopConn = RunService.RenderStepped:Connect(function()
local clockNow = os.clock()
if clockNow - tracker.lastScan >= refreshInterval then
tracker.lastScan = clockNow
local found = gatherTargets() or {}
for model in pairs(tracker.items) do
if not found[model] or not model.Parent then
clearEntry(model)
end
end
for model, labelText in pairs(found) do
if not tracker.items[model] then
createEntry(model, labelText)
end
end
end
​local myRoot = getRootPart()
local labelsOn = getNameFlag()
for model, entry in pairs(tracker.items) do
if entry.billboard then
pcall(function() entry.billboard.Enabled = labelsOn end)
end
if labelsOn and entry.anchor and entry.anchor.Parent and entry.label then
pcall(function()
local hum = model:FindFirstChildOfClass("Humanoid")
local meters = myRoot and math.floor((entry.anchor.Position - myRoot.Position).Magnitude) or 0
local hpText = hum and string.format(" | %d HP", math.floor(hum.Health)) or ""
entry.label.Text = string.format("%s [%dm]%s", entry.name, meters, hpText)
end)
end
end
end)
end
​function tracker.Disable()
if tracker.loopConn then
pcall(function() tracker.loopConn:Disconnect() end)
tracker.loopConn = nil
end
for model in pairs(tracker.items) do
clearEntry(model)
end
end
​return tracker
end
​local playerTracker = buildESPTracker(Color3.fromRGB(255, 70, 70), 0.25, function()
return showPlayerLabels
end, function()
local map = {}
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= lp and plr.Character then
map[plr.Character] = plr.DisplayName
end
end
return map
end)
​local npcTracker = buildESPTracker(Color3.fromRGB(255, 200, 60), 2, function()
return showNPCLabels
end, function()
local map = {}
for _, desc in ipairs(workspace:GetDescendants()) do
if desc:IsA("Humanoid") and desc.Health > 0 then
local mdl = desc.Parent
if mdl and mdl:IsA("Model") and mdl ~= lp.Character and not Players:GetPlayerFromCharacter(mdl) then
map[mdl] = mdl.Name
end
end
end
return map
end)
​addSectionSafe(ESPTab, "Players")
​addToggleSafe(ESPTab, {
Title = "Player ESP",
Desc = "Highlights all other players through walls and terrain; names stay hidden by default until ESP Players Name is turned on.",
Value = false,
Default = false,
Callback = function(enabled)
if enabled then playerTracker.Enable() else playerTracker.Disable() end
end,
})
​addToggleSafe(ESPTab, {
Title = "ESP Players Name",
Desc = "Displays floating display names, stud distance, and current health above highlighted players when Player ESP is active.",
Value = false,
Default = false,
Callback = function(enabled)
showPlayerLabels = enabled == true
playerTracker.RefreshLabelVisibility()
end,
})
​addSectionSafe(ESPTab, "NPCs")
​addToggleSafe(ESPTab, {
Title = "NPC ESP",
Desc = "Highlights all non-player humanoids in the workspace through walls; names remain hidden until ESP NPC Names is enabled.",
Value = false,
Default = false,
Callback = function(enabled)
if enabled then npcTracker.Enable() else npcTracker.Disable() end
end,
})
​addToggleSafe(ESPTab, {
Title = "ESP NPC Names",
Desc = "Displays floating NPC names, stud distance, and remaining health above highlighted NPCs while NPC ESP is active.",
Value = false,
Default = false,
Callback = function(enabled)
showNPCLabels = enabled == true
npcTracker.RefreshLabelVisibility()
end,
})
​addSectionSafe(VisualTab, "Environment & Performance")
​local savedLighting = {
Brightness = Lighting.Brightness,
ClockTime = Lighting.ClockTime,
FogEnd = Lighting.FogEnd,
FogStart = Lighting.FogStart,
Ambient = Lighting.Ambient,
OutdoorAmbient = Lighting.OutdoorAmbient,
GlobalShadows = Lighting.GlobalShadows,
}
​local visualOptions = {
brightOn = false,
fogOff = false,
}
​local function syncLightingEffect()
if visualOptions.brightOn or visualOptions.fogOff then
setConnection("visual_lighting", RunService.RenderStepped, function()
pcall(function()
if visualOptions.brightOn then
Lighting.Brightness = 2
Lighting.ClockTime = 14
Lighting.Ambient = Color3.new(1, 1, 1)
Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
Lighting.GlobalShadows = false
end
if visualOptions.fogOff then
Lighting.FogStart = 1e9
Lighting.FogEnd = 1e9
for _, child in ipairs(Lighting:GetChildren()) do
if child:IsA("Atmosphere") then
child.Density = 0
end
end
end
end)
end)
else
clearConnection("visual_lighting")
pcall(function()
for prop, val in pairs(savedLighting) do
Lighting[prop] = val
end
end)
end
end
​addToggleSafe(VisualTab, {
Title = "Anti Lag",
Desc = "Boosts FPS by lowering rendering quality, disabling global shadows and particle trails, and converting parts to smooth plastic.",
Value = false,
Default = false,
Callback = function(enabled)
if enabled then
pcall(function()
settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
Lighting.GlobalShadows = false
end)
for _, desc in ipairs(workspace:GetDescendants()) do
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
notify("Visual", "Anti Lag optimizations applied")
else
pcall(function()
settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
Lighting.GlobalShadows = savedLighting.GlobalShadows
end)
notify("Visual", "Rendering quality restored to automatic")
end
end,
})
​addToggleSafe(VisualTab, {
Title = "No Fog",
Desc = "Removes distance fog and clears atmospheric haze so you can see across the entire map with complete clarity.",
Value = false,
Default = false,
Callback = function(enabled)
visualOptions.fogOff = enabled == true
syncLightingEffect()
if not visualOptions.fogOff then
pcall(function()
Lighting.FogStart = savedLighting.FogStart
Lighting.FogEnd = savedLighting.FogEnd
end)
end
end,
})
​addToggleSafe(VisualTab, {
Title = "Fullbright",
Desc = "Maximizes world brightness, sets time to midday, and eliminates dark shadows so every area is brightly lit.",
Value = false,
Default = false,
Callback = function(enabled)
visualOptions.brightOn = enabled == true
syncLightingEffect()
end,
})
​local activeShaders = {}
​local function removeShaders()
for _, obj in ipairs(activeShaders) do
if obj and obj.Parent then
pcall(function() obj:Destroy() end)
end
end
table.clear(activeShaders)
end
​addToggleSafe(VisualTab, {
Title = "Shaders",
Desc = "Enhances visuals with vibrant color correction, subtle bloom glow, depth of field, and warm sun rays.",
Value = false,
Default = false,
Callback = function(enabled)
removeShaders()
if enabled then
pcall(function()
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "BoostHubShaderCC"
cc.Brightness = 0.04
cc.Contrast = 0.18
cc.Saturation = 0.25
cc.TintColor = Color3.fromRGB(255, 248, 240)
cc.Parent = Lighting
​local bloom = Instance.new("BloomEffect")
bloom.Name = "BoostHubShaderBloom"
bloom.Intensity = 0.45
bloom.Size = 24
bloom.Threshold = 1.1
bloom.Parent = Lighting
​local rays = Instance.new("SunRaysEffect")
rays.Name = "BoostHubShaderSunRays"
rays.Intensity = 0.15
rays.Spread = 0.6
rays.Parent = Lighting
​table.insert(activeShaders, cc)
table.insert(activeShaders, bloom)
table.insert(activeShaders, rays)
end)
notify("Visual", "Shaders enabled")
else
notify("Visual", "Shaders disabled")
end
end,
})
​local botFolder = Instance.new("Folder")
botFolder.Name = "BoostHubSpawnedBots"
botFolder.Parent = workspace
​local npcMap = {}
local spawnTargetMap = {}
local chosenNPCKey = ""
local chosenSpawnKey = ""
local chosenBotTask = "Follow Me"
local configuredBotSpeed = 24
local activeBots = {}
local currentMorphModel = nil
local hiddenPartsBackup = {}
​local function updateDropdownList(dd, items, currentChoice)
if not dd then return currentChoice end
local listCopy = {}
for _, item in ipairs(items) do
table.insert(listCopy, item)
end
​local nextChoice = currentChoice
if #listCopy == 0 then
listCopy = { "None" }
nextChoice = "None"
elseif not table.find(listCopy, currentChoice) then
nextChoice = listCopy[1]
end
​pcall(function()
if type(dd.Refresh) == "function" then
dd:Refresh(listCopy, nextChoice)
elseif type(dd.SetValues) == "function" then
dd:SetValues(listCopy)
end
end)
​return nextChoice
end
​local function scanNPCs()
local list = {}
table.clear(npcMap)
for _, desc in ipairs(workspace:GetDescendants()) do
if desc:IsA("Humanoid") and desc.Health > 0 then
local mdl = desc.Parent
if mdl and mdl:IsA("Model") and mdl ~= lp.Character and mdl ~= currentMorphModel and not mdl:IsDescendantOf(botFolder) and not Players:GetPlayerFromCharacter(mdl) then
local tag = string.format("%s [%d]", mdl.Name, #list + 1)
npcMap[tag] = mdl
table.insert(list, tag)
end
end
end
return list
end
​local function scanPlayersAndNPCs()
local list = {}
table.clear(spawnTargetMap)
​for _, plr in ipairs(Players:GetPlayers()) do
if plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") then
local tag = "[Player] " .. plr.Name
spawnTargetMap[tag] = plr.Character
table.insert(list, tag)
end
end
​for _, desc in ipairs(workspace:GetDescendants()) do
if desc:IsA("Humanoid") and desc.Health > 0 then
local mdl = desc.Parent
if mdl and mdl:IsA("Model") and mdl ~= lp.Character and mdl ~= currentMorphModel and not mdl:IsDescendantOf(botFolder) and not Players:GetPlayerFromCharacter(mdl) then
local tag = string.format("[NPC] %s [%d]", mdl.Name, #list + 1)
spawnTargetMap[tag] = mdl
table.insert(list, tag)
end
end
end
​return list
end
​local function cloneRigSafe(sourceRig, label)
if not sourceRig then return nil end
local ok, cloned = pcall(function()
local wasArch = sourceRig.Archivable
sourceRig.Archivable = true
local copy = sourceRig:Clone()
sourceRig.Archivable = wasArch
return copy
end)
if not ok or not cloned then return nil end
​pcall(function() cloned.Name = tostring(label) end)
for _, desc in ipairs(cloned:GetDescendants()) do
pcall(function()
if desc:IsA("Script") or desc:IsA("LocalScript") then
desc:Destroy()
elseif desc:IsA("BasePart") then
desc.Anchored = false
end
end)
end
return cloned
end
​local function toggleLocalVisibility(hide)
local char = getCharacter()
if not char then return end
​if hide then
table.clear(hiddenPartsBackup)
for _, desc in ipairs(char:GetDescendants()) do
pcall(function()
if desc:IsA("BasePart") then
hiddenPartsBackup[desc] = {
Transparency = desc.Transparency,
CanCollide = desc.CanCollide,
}
desc.Transparency = 1
desc.CanCollide = false
elseif desc:IsA("Decal") or desc:IsA("Texture") then
hiddenPartsBackup[desc] = { Transparency = desc.Transparency }
desc.Transparency = 1
elseif desc:IsA("BillboardGui") or desc:IsA("SurfaceGui") then
hiddenPartsBackup[desc] = { Enabled = desc.Enabled }
desc.Enabled = false
end
end)
end
else
for obj, savedProps in pairs(hiddenPartsBackup) do
if obj and obj.Parent then
for propName, propVal in pairs(savedProps) do
pcall(function() obj[propName] = propVal end)
end
end
end
table.clear(hiddenPartsBackup)
end
end
​local function resetClientMorph()
clearConnection("client_morph_sync")
if currentMorphModel then
pcall(function() currentMorphModel:Destroy() end)
currentMorphModel = nil
end
toggleLocalVisibility(false)
local cam = workspace.CurrentCamera
local hum = getHumanoid()
if cam and hum then
pcall(function() cam.CameraSubject = hum end)
end
end
​addSectionSafe(BotsTab, "Control & View")
​local npcPicker = addDropdownSafe(BotsTab, {
Title = "Choose NPC",
Desc = "Lists all active non-player humanoids currently in the workspace and automatically refreshes the list every 10 seconds.",
Values = { "None" },
Value = "None",
Callback = function(choice)
chosenNPCKey = tostring(choice or "")
end,
})
​local isControllingNPC = false
local isViewingNPC = false
​local function stopNPCControl()
isControllingNPC = false
clearConnection("npc_control_loop")
if not isViewingNPC then
local cam = workspace.CurrentCamera
local hum = getHumanoid()
if cam and hum then
pcall(function() cam.CameraSubject = hum end)
end
end
end
​addToggleSafe(BotsTab, {
Title = "Control NPC",
Desc = "Transfers your camera and movement controls onto the selected NPC so you can walk and jump around as that NPC.",
Value = false,
Default = false,
Callback = function(enabled)
if not enabled then
stopNPCControl()
return
end
​local targetNPC = npcMap[chosenNPCKey]
local npcHum = targetNPC and targetNPC:FindFirstChildOfClass("Humanoid")
local npcRoot = targetNPC and (targetNPC:FindFirstChild("HumanoidRootPart") or targetNPC.PrimaryPart)
​if not (targetNPC and npcHum and npcRoot) then
notify("Control NPC", "Selected NPC is invalid or gone")
return
end
​isControllingNPC = true
local cam = workspace.CurrentCamera
if cam then
pcall(function() cam.CameraSubject = npcHum end)
end
​setConnection("npc_control_loop", RunService.RenderStepped, function()
if not isControllingNPC or not targetNPC.Parent or npcHum.Health <= 0 then
stopNPCControl()
return
end
​local myHum = getHumanoid()
local moveDir = myHum and myHum.MoveDirection or Vector3.zero
pcall(function() npcHum.WalkSpeed = math.max(configuredBotSpeed, 16) end)
​if moveDir.Magnitude > 0.05 then
local goalPos = npcRoot.Position + (moveDir.Unit * 6)
pcall(function() npcHum:MoveTo(goalPos) end)
local lookVec = Vector3.new(moveDir.X, 0, moveDir.Z)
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
​notify("Control NPC", "Controlling " .. targetNPC.Name)
end,
})
​addToggleSafe(BotsTab, {
Title = "View NPC",
Desc = "Attaches your camera directly to the selected NPC so you can observe where it goes without moving your own character.",
Value = false,
Default = false,
Callback = function(enabled)
isViewingNPC = enabled == true
local cam = workspace.CurrentCamera
if not cam then return end
​if isViewingNPC then
local targetNPC = npcMap[chosenNPCKey]
local npcHum = targetNPC and targetNPC:FindFirstChildOfClass("Humanoid")
if npcHum then
pcall(function() cam.CameraSubject = npcHum end)
notify("View NPC", "Viewing " .. targetNPC.Name)
else
isViewingNPC = false
notify("View NPC", "Selected NPC not found")
end
elseif not isControllingNPC then
local myHum = getHumanoid()
if myHum then
pcall(function() cam.CameraSubject = myHum end)
end
end
end,
})
​addSectionSafe(BotsTab, "Spawn & Become")
​local spawnPicker = addDropdownSafe(BotsTab, {
Title = "Choose Player or NPC",
Desc = "Displays every active player and NPC available to clone or morph into, refreshing automatically every 10 seconds.",
Values = { "None" },
Value = "None",
Callback = function(choice)
chosenSpawnKey = tostring(choice or "")
end,
})
​addButtonSafe(BotsTab, {
Title = "Spawn As NPC",
Desc = "Creates a local client-side clone of the selected player or NPC right next to your character that you can command with tasks.",
Callback = function()
local srcModel = spawnTargetMap[chosenSpawnKey]
if not srcModel then
notify("Spawn As NPC", "Select a valid player or NPC first")
return
end
​local clonedBot = cloneRigSafe(srcModel, tostring(srcModel.Name) .. "_Bot")
if not clonedBot then
notify("Spawn As NPC", "Could not clone selected target")
return
end
​clonedBot.Parent = botFolder
local botHum = clonedBot:FindFirstChildOfClass("Humanoid")
local botRoot = clonedBot:FindFirstChild("HumanoidRootPart") or clonedBot.PrimaryPart
local srcRoot = srcModel:FindFirstChild("HumanoidRootPart") or srcModel.PrimaryPart
local myRoot = getRootPart()
​if botHum then
pcall(function() botHum.WalkSpeed = configuredBotSpeed end)
end
​local startCF = (myRoot and (myRoot.CFrame * CFrame.new(math.random(-6, 6), 0, -5)))
or (srcRoot and (srcRoot.CFrame * CFrame.new(4, 0, 0)))
or CFrame.new(0, 5, 0)
​pcall(function()
if botRoot then
botRoot.CFrame = startCF
else
clonedBot:PivotTo(startCF)
end
end)
​table.insert(activeBots, {
model = clonedBot,
hum = botHum,
root = botRoot,
mode = "Idle",
orbitAngle = (#activeBots + 1) * (math.pi / 3),
wanderPoint = startCF.Position + Vector3.new(math.random(-35, 35), 0, math.random(-35, 35)),
})
​notify("Spawn As NPC", "Spawned client-side bot: " .. clonedBot.Name)
end,
})
​addDropdownSafe(BotsTab, {
Title = "Bot Task",
Desc = "Selects the AI behavior routine (Follow Me, Orbit Others, or Just Travel) that will be assigned to your spawned bots.",
Values = { "Follow Me", "Orbit Others", "Just Travel" },
Value = "Follow Me",
Callback = function(choice)
chosenBotTask = tostring(choice or "Follow Me")
end,
})
​addButtonSafe(BotsTab, {
Title = "Do Task",
Desc = "Commands all currently spawned client-side bots to immediately begin executing the selected Bot Task behavior.",
Callback = function()
local assignedCount = 0
for idx = #activeBots, 1, -1 do
local botEntry = activeBots[idx]
if botEntry.model and botEntry.model.Parent then
botEntry.mode = chosenBotTask
if botEntry.hum then
pcall(function() botEntry.hum.WalkSpeed = configuredBotSpeed end)
end
if chosenBotTask == "Just Travel" and botEntry.root then
botEntry.wanderPoint = botEntry.root.Position + Vector3.new(math.random(-45, 45), 0, math.random(-45, 45))
end
assignedCount += 1
else
table.remove(activeBots, idx)
end
end
notify("Bot Task", string.format("Set '%s' for %d bot(s)", chosenBotTask, assignedCount))
end,
})
​addToggleSafe(BotsTab, {
Title = "Become NPC",
Desc = "Hides your original character on your client and replaces your visual appearance with a clone of the chosen player or NPC.",
Value = false,
Default = false,
Callback = function(enabled)
if not enabled then
resetClientMorph()
notify("Become NPC", "Restored your character")
return
end
​local srcModel = spawnTargetMap[chosenSpawnKey]
local myRoot = getRootPart()
if not (srcModel and myRoot) then
notify("Become NPC", "Select a valid player or NPC first")
return
end
​resetClientMorph()
​local morphCopy = cloneRigSafe(srcModel, tostring(lp.Name) .. "_ClientMorph")
if not morphCopy then
notify("Become NPC", "Could not create client-side morph")
return
end
​for _, desc in ipairs(morphCopy:GetDescendants()) do
if desc:IsA("BasePart") then
pcall(function()
desc.CanCollide = false
desc.Anchored = false
end)
end
end
​morphCopy.Parent = botFolder
currentMorphModel = morphCopy
toggleLocalVisibility(true)
​local morphRoot = morphCopy:FindFirstChild("HumanoidRootPart") or morphCopy.PrimaryPart
local morphHum = morphCopy:FindFirstChildOfClass("Humanoid")
​setConnection("client_morph_sync", RunService.RenderStepped, function()
local r = getRootPart()
if not (r and morphCopy.Parent) then
resetClientMorph()
return
end
if morphRoot then
pcall(function() morphRoot.CFrame = r.CFrame end)
end
if morphHum then
local h = getHumanoid()
if h then
pcall(function()
morphHum.WalkSpeed = h.WalkSpeed
if h:GetState() == Enum.HumanoidStateType.Jumping then
morphHum.Jump = true
end
end)
end
end
end)
​notify("Become NPC", "Now appearing as " .. srcModel.Name .. " (client-side)")
end,
})
​addSliderSafe(BotsTab, {
Title = "Bot Speed",
Desc = "Adjusts the walking and running speed of all client-side spawned bots while they follow, orbit, or travel around the map.",
Step = 1,
Value = { Min = 8, Max = 200, Default = 24 },
Callback = function(val)
if type(val) == "number" then
configuredBotSpeed = val
for _, botEntry in ipairs(activeBots) do
if botEntry.hum and botEntry.hum.Parent then
pcall(function() botEntry.hum.WalkSpeed = configuredBotSpeed end)
end
end
end
end,
})
​setConnection("bot_ai_loop", RunService.Heartbeat, function(dt)
local myRoot = getRootPart()
for idx = #activeBots, 1, -1 do
local botEntry = activeBots[idx]
if not (botEntry.model and botEntry.model.Parent and botEntry.hum and botEntry.root and botEntry.hum.Health > 0) then
table.remove(activeBots, idx)
else
pcall(function() botEntry.hum.WalkSpeed = configuredBotSpeed end)
​if botEntry.mode == "Follow Me" and myRoot then
local offset = Vector3.new(math.cos(botEntry.orbitAngle) * 5, 0, math.sin(botEntry.orbitAngle) * 5)
pcall(function() botEntry.hum:MoveTo(myRoot.Position + offset) end)
elseif botEntry.mode == "Orbit Others" then
local centerPos
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= lp and plr.Character then
local pRoot = plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character.PrimaryPart
if pRoot then
centerPos = pRoot.Position
break
end
end
end
if not centerPos and myRoot then
centerPos = myRoot.Position
end
if centerPos then
botEntry.orbitAngle += dt * 1.5
local orbitPos = centerPos + Vector3.new(math.cos(botEntry.orbitAngle) * 8, 0, math.sin(botEntry.orbitAngle) * 8)
pcall(function() botEntry.hum:MoveTo(orbitPos) end)
end
elseif botEntry.mode == "Just Travel" then
local dist = (botEntry.root.Position - botEntry.wanderPoint).Magnitude
if dist < 6 then
botEntry.wanderPoint = botEntry.root.Position + Vector3.new(math.random(-45, 45), 0, math.random(-45, 45))
end
pcall(function() botEntry.hum:MoveTo(botEntry.wanderPoint) end)
end
end
end
end)
​task.spawn(function()
while Window do
local npcList = scanNPCs()
chosenNPCKey = updateDropdownList(npcPicker, npcList, chosenNPCKey)
​local targetList = scanPlayersAndNPCs()
chosenSpawnKey = updateDropdownList(spawnPicker, targetList, chosenSpawnKey)
​task.wait(10)
end
end)
​addSectionSafe(SettingsTab, "Community")
​addButtonSafe(SettingsTab, {
Title = "Join Discord Server",
Desc = "Sends an instant Discord client invite and copies the Boost Hub community server link directly to your clipboard.",
Callback = function()
local inviteUrl = "https://discord.gg/fdNcwysDg"
local inviteCode = "fdNcwysDg"
​local reqFn = request or http_request or (http and http.request) or (syn and syn.request)
if type(reqFn) == "function" then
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
args = { code = inviteCode },
nonce = HttpService:GenerateGUID(false),
}),
})
end)
end
​if type(setclipboard) == "function" then
pcall(function() setclipboard(inviteUrl) end)
end
​notify("Discord", "Invite sent to Discord (link also copied): " .. inviteUrl)
end,
})
​if type(Window.SelectTab) == "function" then
pcall(function() Window:SelectTab(1) end)
end
​notify("Boost Hub", "Loaded. Press RightShift to toggle the window.")
