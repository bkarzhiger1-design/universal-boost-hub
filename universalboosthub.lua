local function getHttpFetcher()
if typeof(game.HttpGet) == "function" or type(game.HttpGet) == "function" then
return function(url) return game:HttpGet(url) end
end
local ok, fn = pcall(function() return game:GetService("HttpService") end)
if ok and fn and type(fn.GetAsync) == "function" then
return function(url) return fn:GetAsync(url) end
end
local req = (type(request) == "function" and request)
or (type(http_request) == "function" and http_request)
or (type(http) == "table" and type(http.request) == "function" and http.request)
or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
if req then
return function(url)
local res = req({ Url = url, Method = "GET" })
if type(res) == "table" and type(res.Body) == "string" then
return res.Body
end
error("Invalid response from request()")
end
end
return nil
end
​local function compileCode(code)
if type(code) ~= "string" or code == "" then
return nil, "Empty script source"
end
if type(loadstring) == "function" then
return loadstring(code)
end
if type(load) == "function" then
return load(code)
end
return nil, "No code loader function available"
end
​local httpGet = getHttpFetcher()
if not httpGet then
warn("[Boost Hub] No HTTP fetcher available in this environment.")
return
end
​local WindUI
do
local okFetch, body = pcall(httpGet, "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua")
if not okFetch or type(body) ~= "string" or body == "" then
warn("[Boost Hub] Failed to download WindUI: " .. tostring(body))
return
end
local compiled, compileErr = compileCode(body)
if type(compiled) ~= "function" then
warn("[Boost Hub] Failed to compile WindUI: " .. tostring(compileErr))
return
end
local okRun, lib = pcall(compiled)
if not okRun or type(lib) ~= "table" then
warn("[Boost Hub] Failed to execute WindUI: " .. tostring(lib))
return
end
WindUI = lib
end
​local function safeService(name)
local ok, svc = pcall(function() return game:GetService(name) end)
return ok and svc or nil
end
​local Players          = safeService("Players")
local RunService       = safeService("RunService")
local UserInputService = safeService("UserInputService")
local TeleportService  = safeService("TeleportService")
local VirtualUser      = safeService("VirtualUser")
local HttpService      = safeService("HttpService")
local Lighting         = safeService("Lighting")
​if not Players or not RunService then
warn("[Boost Hub] Core services unavailable.")
return
end
​local lp = Players.LocalPlayer
if not lp then
local okWait = pcall(function()
Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
end)
lp = Players.LocalPlayer
if not okWait or not lp then
warn("[Boost Hub] LocalPlayer not found.")
return
end
end
​local function getChar()
local ok, c = pcall(function() return lp.Character end)
return ok and c or nil
end
local function getHum()
local c = getChar()
if not c then return nil end
local ok, h = pcall(function() return c:FindFirstChildOfClass("Humanoid") end)
return ok and h or nil
end
local function getRoot()
local c = getChar()
if not c then return nil end
local ok, r = pcall(function() return c:FindFirstChild("HumanoidRootPart") end)
return ok and r or nil
end
​local function notify(title, content)
pcall(function()
if type(WindUI) == "table" and type(WindUI.Notify) == "function" then
WindUI:Notify({ Title = tostring(title), Content = tostring(content), Duration = 3 })
end
end)
end
​local conns = {}
local function unbind(name)
if conns[name] then
pcall(function()
if type(conns[name].Disconnect) == "function" then
conns[name]:Disconnect()
end
end)
conns[name] = nil
end
end
local function bind(name, signal, fn)
unbind(name)
if signal and type(signal.Connect) == "function" and type(fn) == "function" then
local ok, conn = pcall(function() return signal:Connect(fn) end)
if ok then conns[name] = conn end
end
end
​local function loadRemote(name, url)
task.spawn(function()
local ok, err = pcall(function()
local src = httpGet(url)
local fn, cErr = compileCode(src)
if type(fn) ~= "function" then
error(tostring(cErr or "Compile error"))
end
fn()
end)
if ok then
notify("Loader", name .. " loaded")
else
notify("Loader", name .. " failed: " .. tostring(err))
end
end)
end
​local Window
do
if type(WindUI.CreateWindow) ~= "function" then
warn("[Boost Hub] WindUI:CreateWindow is not a function.")
return
end
local okWin, win = pcall(function()
return WindUI:CreateWindow({
Title = "Boost Hub",
Icon = "rocket",
Author = "Boost Hub",
Folder = "BoostHub",
Size = UDim2.fromOffset(580, 460),
Theme = "Dark",
})
end)
if not okWin or not win then
warn("[Boost Hub] Failed to create window: " .. tostring(win))
return
end
Window = win
end
​pcall(function()
if type(Window.SetToggleKey) == "function" and Enum and Enum.KeyCode and Enum.KeyCode.RightShift then
Window:SetToggleKey(Enum.KeyCode.RightShift)
end
end)
​local function makeTab(title, icon)
if type(Window.Tab) == "function" then
local ok, t = pcall(function() return Window:Tab({ Title = title, Icon = icon }) end)
if ok and t then return t end
end
return nil
end
​local MainTab     = makeTab("Main",     "house")
local PlayerTab   = makeTab("Player",   "user")
local ESPTab      = makeTab("ESP",      "eye")
local VisualTab   = makeTab("Visual",   "sun")
local BotsTab     = makeTab("Bots",     "bot")
local SettingsTab = makeTab("Settings", "settings")
​local function addSection(tab, title)
if not tab or type(tab.Section) ~= "function" then return end
pcall(function() tab:Section({ Title = title }) end)
end
​local function addButton(tab, opts)
if not tab or type(tab.Button) ~= "function" then return end
pcall(function() tab:Button(opts) end)
end
​local function addToggle(tab, opts)
if not tab or type(tab.Toggle) ~= "function" then return end
pcall(function() tab:Toggle(opts) end)
end
​local function addSlider(tab, opts)
if not tab or type(tab.Slider) ~= "function" then return end
pcall(function() tab:Slider(opts) end)
end
​local function addInput(tab, opts)
if not tab or type(tab.Input) ~= "function" then return end
pcall(function() tab:Input(opts) end)
end
​local function addDropdown(tab, opts)
if not tab or type(tab.Dropdown) ~= "function" then return nil end
local ok, dd = pcall(function() return tab:Dropdown(opts) end)
return ok and dd or nil
end
​addSection(MainTab, "Script Loaders")
​addButton(MainTab, {
Title = "Infinite Yield",
Desc = "Executes the Infinite Yield admin command bar with hundreds of universal movement, inspection, and server utility commands.",
Callback = function()
loadRemote("Infinite Yield", "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source")
end,
})
​addButton(MainTab, {
Title = "Dex Explorer",
Desc = "Opens a live workspace and instance hierarchy viewer so you can inspect game objects, properties, and scripts in real time.",
Callback = function()
loadRemote("Dex Explorer", "https://raw.githubusercontent.com/infyiff/backup/main/dex.lua")
end,
})
​addButton(MainTab, {
Title = "SimpleSpy",
Desc = "Launches a remote event and remote function logger to monitor client-server communication and copy generated remote calls.",
Callback = function()
loadRemote("SimpleSpy", "https://raw.githubusercontent.com/exxtremestuffs/SimpleSpySource/master/SimpleSpy.lua")
end,
})
​addButton(MainTab, {
Title = "CMD-X",
Desc = "Loads the CMD-X command-line interface featuring fast autocomplete commands for player actions, camera control, and utilities.",
Callback = function()
loadRemote("CMD-X", "https://raw.githubusercontent.com/CMD-X/CMD-X/master/Source")
end,
})
​addButton(MainTab, {
Title = "Fates Admin",
Desc = "Executes Fates Admin, a full-featured admin command suite with customizable prefixes, keybinds, and character utilities.",
Callback = function()
loadRemote("Fates Admin", "https://raw.githubusercontent.com/fatesc/fates-admin/main/main.lua")
end,
})
​addButton(MainTab, {
Title = "Nameless Admin",
Desc = "Loads Nameless Admin for lightweight, responsive command execution with minimal performance overhead across any game.",
Callback = function()
loadRemote("Nameless Admin", "https://raw.githubusercontent.com/FilteringEnabled/NamelessAdmin/main/Source")
end,
})
​addSection(MainTab, "Utility")
​addButton(MainTab, {
Title = "Rejoin Server",
Desc = "Reconnects your client directly back into the exact same server instance, or starts a fresh session if you are alone.",
Callback = function()
if not TeleportService then
notify("Rejoin", "TeleportService unavailable")
return
end
local count = 1
pcall(function() count = #Players:GetPlayers() end)
if count <= 1 then
pcall(function() lp:Kick("\nRejoining...") end)
task.wait()
pcall(function() TeleportService:Teleport(game.PlaceId, lp) end)
else
pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp) end)
end
end,
})
​local function smallServerHop()
if not TeleportService or not HttpService then
notify("Server Hop", "Required services unavailable")
return
end
notify("Server Hop", "Searching for a small server...")
task.spawn(function()
local ok, result = pcall(function()
local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(tonumber(game.PlaceId) or 0)
return HttpService:JSONDecode(httpGet(url))
end)
if not ok or type(result) ~= "table" or type(result.data) ~= "table" then
notify("Server Hop", "Could not fetch the server list")
return
end
​local best
for _, s in ipairs(result.data) do
if type(s) == "table" and s.id ~= game.JobId and type(s.playing) == "number" and type(s.maxPlayers) == "number" and s.playing < s.maxPlayers then
if not best or s.playing < best.playing then
best = s
end
end
end
​if best and best.id then
notify("Server Hop", ("Joining server with %d player(s)"):format(best.playing))
pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, best.id, lp) end)
else
notify("Server Hop", "No other server found")
end
end)
end
​addButton(MainTab, {
Title = "Small Server Hop",
Desc = "Scans available public servers for the current experience and teleports you into the one with the lowest player count.",
Callback = smallServerHop,
})
​local DEFAULT_SPEED = 16
local DEFAULT_JUMP = 50
local DEFAULT_GRAVITY = 196.2
pcall(function()
if workspace and type(workspace.Gravity) == "number" then
DEFAULT_GRAVITY = workspace.Gravity
end
end)
​local state = {
speedOn = false, speed = 50,
jumpOn = false,  jump = 100,
flyOn = false,   flySpeed = 60,
}
​addSection(PlayerTab, "Movement")
​addSlider(PlayerTab, {
Title = "WalkSpeed",
Desc = "Sets the target movement speed value applied to your character whenever Enable WalkSpeed is turned on.",
Step = 1,
Value = { Min = 16, Max = 300, Default = 50 },
Callback = function(v)
if type(v) == "number" then state.speed = v end
end,
})
addToggle(PlayerTab, {
Title = "Enable WalkSpeed",
Desc = "Continuously enforces your chosen WalkSpeed value every frame so game scripts cannot reset it back to default.",
Value = false, Default = false,
Callback = function(on)
state.speedOn = not not on
if not state.speedOn then
local h = getHum()
if h then pcall(function() h.WalkSpeed = DEFAULT_SPEED end) end
end
end,
})
​addSlider(PlayerTab, {
Title = "JumpPower",
Desc = "Sets the upward jump force applied to your humanoid whenever Enable JumpPower is active.",
Step = 1,
Value = { Min = 50, Max = 400, Default = 100 },
Callback = function(v)
if type(v) == "number" then state.jump = v end
end,
})
addToggle(PlayerTab, {
Title = "Enable JumpPower",
Desc = "Forces UseJumpPower on your humanoid and locks your custom jump height across respawns and game resets.",
Value = false, Default = false,
Callback = function(on)
state.jumpOn = not not on
if not state.jumpOn then
local h = getHum()
if h then pcall(function() h.JumpPower = DEFAULT_JUMP end) end
end
end,
})
​bind("playerstats", RunService.Heartbeat, function()
local h = getHum()
if not h then return end
if state.speedOn then
pcall(function() h.WalkSpeed = state.speed end)
end
if state.jumpOn then
pcall(function()
h.UseJumpPower = true
h.JumpPower = state.jump
end)
end
end)
​addSlider(PlayerTab, {
Title = "Gravity",
Desc = "Adjusts the global workspace gravity strength, letting you float in low gravity or drop rapidly at higher settings.",
Step = 1,
Value = { Min = 0, Max = 400, Default = math.floor(DEFAULT_GRAVITY) },
Callback = function(v)
if type(v) == "number" and workspace then
pcall(function() workspace.Gravity = v end)
end
end,
})
​addToggle(PlayerTab, {
Title = "Infinite Jump",
Desc = "Allows you to jump repeatedly in mid-air every time you press the jump button or spacebar.",
Value = false, Default = false,
Callback = function(on)
if on and UserInputService then
bind("infjump", UserInputService.JumpRequest, function()
local h = getHum()
if h and Enum and Enum.HumanoidStateType then
pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
end
end)
else
unbind("infjump")
end
end,
})
​addToggle(PlayerTab, {
Title = "Noclip",
Desc = "Disables collisions on all parts of your character so you can walk smoothly through walls, doors, and solid obstacles.",
Value = false, Default = false,
Callback = function(on)
if on then
bind("noclip", RunService.Stepped, function()
local c = getChar()
if not c then return end
for _, p in ipairs(c:GetDescendants()) do
if p and p:IsA("BasePart") and p.CanCollide then
pcall(function() p.CanCollide = false end)
end
end
end)
else
unbind("noclip")
end
end,
})
​addSection(PlayerTab, "Fly")
​local flyBV, flyBG
​local function stopFly()
unbind("fly")
if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
if flyBG then pcall(function() flyBG:Destroy() end) flyBG = nil end
local h = getHum()
if h then pcall(function() h.PlatformStand = false end) end
end
​local function startFly()
bind("fly", RunService.RenderStepped, function()
local root, hum, cam = getRoot(), getHum(), workspace and workspace.CurrentCamera
if not (root and hum and cam) then return end
​if not flyBV or flyBV.Parent ~= root then
if flyBV then pcall(function() flyBV:Destroy() end) end
local okBV, bv = pcall(function() return Instance.new("BodyVelocity") end)
if okBV and bv then
bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
bv.Velocity = Vector3.zero
bv.Parent = root
flyBV = bv
end
end
if not flyBG or flyBG.Parent ~= root then
if flyBG then pcall(function() flyBG:Destroy() end) end
local okBG, bg = pcall(function() return Instance.new("BodyGyro") end)
if okBG and bg then
bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
bg.P = 1e4
bg.D = 100
bg.Parent = root
flyBG = bg
end
end
​pcall(function() hum.PlatformStand = true end)
​local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
local flatLook = Vector3.new(look.X, 0, look.Z)
local flatRight = Vector3.new(right.X, 0, right.Z)
flatLook = flatLook.Magnitude > 1e-3 and flatLook.Unit or Vector3.new(0, 0, -1)
flatRight = flatRight.Magnitude > 1e-3 and flatRight.Unit or Vector3.new(1, 0, 0)
​local md = hum.MoveDirection
local dir = look * md:Dot(flatLook) + right * md:Dot(flatRight)
​if UserInputService and type(UserInputService.IsKeyDown) == "function" then
if pcall(function() return UserInputService:IsKeyDown(Enum.KeyCode.Space) end) then
dir += Vector3.yAxis
end
if pcall(function() return UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) end) then
dir -= Vector3.yAxis
end
end
​if flyBV then pcall(function() flyBV.Velocity = dir * state.flySpeed end) end
if flyBG then pcall(function() flyBG.CFrame = cam.CFrame end) end
end)
end
​addSlider(PlayerTab, {
Title = "Fly Speed",
Desc = "Controls how fast your character moves through the air in any direction while Fly mode is enabled.",
Step = 1,
Value = { Min = 10, Max = 300, Default = 60 },
Callback = function(v)
if type(v) == "number" then state.flySpeed = v end
end,
})
addToggle(PlayerTab, {
Title = "Fly",
Desc = "Enables smooth directional flight using WASD or mobile joystick, Space to ascend, and Left Ctrl to descend toward your camera.",
Value = false, Default = false,
Callback = function(on)
state.flyOn = not not on
if state.flyOn then startFly() else stopFly() end
end,
})
​addSection(PlayerTab, "Protection")
​addToggle(PlayerTab, {
Title = "Anti AFK",
Desc = "Simulates periodic controller input whenever Roblox detects inactivity so you never get disconnected after 20 minutes.",
Value = false, Default = false,
Callback = function(on)
if on and lp and lp.Idled and VirtualUser then
bind("antiafk", lp.Idled, function()
pcall(function()
if type(VirtualUser.CaptureController) == "function" then
VirtualUser:CaptureController()
end
if type(VirtualUser.ClickButton2) == "function" then
VirtualUser:ClickButton2(Vector2.new())
end
end)
end)
else
unbind("antiafk")
end
end,
})
​addToggle(PlayerTab, {
Title = "Anti Fling",
Desc = "Turns off collisions on other players' characters and zeroes extreme velocity spikes to prevent being launched off the map.",
Value = false, Default = false,
Callback = function(on)
if on then
bind("antifling", RunService.Stepped, function()
local plrs = {}
pcall(function() plrs = Players:GetPlayers() end)
for _, plr in ipairs(plrs) do
if plr ~= lp and plr.Character then
for _, p in ipairs(plr.Character:GetDescendants()) do
if p and p:IsA("BasePart") and p.CanCollide then
pcall(function() p.CanCollide = false end)
end
end
end
end
local root = getRoot()
if root and not state.flyOn then
pcall(function()
if root.AssemblyLinearVelocity.Magnitude > 150
or root.AssemblyAngularVelocity.Magnitude > 50 then
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
end
end)
end
end)
else
unbind("antifling")
end
end,
})
​addSection(PlayerTab, "Character")
​addToggle(PlayerTab, {
Title = "God Mode",
Desc = "Continuously restores your client-side humanoid health back to maximum whenever you take damage while still alive.",
Value = false, Default = false,
Callback = function(on)
if on then
bind("god", RunService.Heartbeat, function()
local h = getHum()
if h and h.Health > 0 and h.Health < h.MaxHealth then
pcall(function() h.Health = h.MaxHealth end)
end
end)
else
unbind("god")
end
end,
})
​local lastSafe
addToggle(PlayerTab, {
Title = "Anti Void",
Desc = "Records your last solid ground position and automatically teleports you back to safety if you fall near the void.",
Value = false, Default = false,
Callback = function(on)
if on then
bind("antivoid", RunService.Heartbeat, function()
local r, h = getRoot(), getHum()
if not (r and h and workspace) then return end
pcall(function()
if h.FloorMaterial ~= Enum.Material.Air then
lastSafe = r.CFrame
elseif lastSafe and r.Position.Y < workspace.FallenPartsDestroyHeight + 100 then
r.AssemblyLinearVelocity = Vector3.zero
r.CFrame = lastSafe + Vector3.new(0, 5, 0)
end
end)
end)
else
unbind("antivoid")
end
end,
})
​local spinSpeed = 20
addSlider(PlayerTab, {
Title = "Spin Speed",
Desc = "Adjusts the degrees per frame your character rotates around the vertical axis while Spin is active.",
Step = 1,
Value = { Min = 1, Max = 100, Default = 20 },
Callback = function(v)
if type(v) == "number" then spinSpeed = v end
end,
})
addToggle(PlayerTab, {
Title = "Spin",
Desc = "Continuously rotates your character horizontally at the configured Spin Speed every frame.",
Value = false, Default = false,
Callback = function(on)
if on then
bind("spin", RunService.Heartbeat, function()
local r = getRoot()
if r then
pcall(function()
r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(spinSpeed), 0)
end)
end
end)
else
unbind("spin")
end
end,
})
​addButton(PlayerTab, {
Title = "Sit",
Desc = "Immediately forces your character's humanoid into a seated state wherever you are standing.",
Callback = function()
local h = getHum()
if h then pcall(function() h.Sit = true end) end
end,
})
​addSlider(PlayerTab, {
Title = "Field of View",
Desc = "Changes your camera's Field of View angle from zoomed-in (30) to wide-angle peripheral vision (120).",
Step = 1,
Value = { Min = 30, Max = 120, Default = 70 },
Callback = function(v)
local cam = workspace and workspace.CurrentCamera
if cam and type(v) == "number" then
pcall(function() cam.FieldOfView = v end)
end
end,
})
​addSection(PlayerTab, "Target Player")
​local targetName = ""
local function findPlayer(name)
if type(name) ~= "string" then return nil end
name = name:lower()
if name == "" then return nil end
local plrs = {}
pcall(function() plrs = Players:GetPlayers() end)
for _, p in ipairs(plrs) do
if p ~= lp then
local n = tostring(p.Name or ""):lower()
local dn = tostring(p.DisplayName or ""):lower()
if n:sub(1, #name) == name or dn:sub(1, #name) == name then
return p
end
end
end
end
​addInput(PlayerTab, {
Title = "Player Name",
Desc = "Enter the full or partial username or display name of the player you want to teleport to or spectate.",
Value = "",
Placeholder = "Username",
Callback = function(text) targetName = tostring(text or "") end,
})
​addButton(PlayerTab, {
Title = "Teleport to Player",
Desc = "Instantly moves your character right next to the target player entered in the Player Name box above.",
Callback = function()
local target = findPlayer(targetName)
local tr = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
local root = getRoot()
if root and tr then
pcall(function() root.CFrame = tr.CFrame * CFrame.new(0, 0, 3) end)
else
notify("Teleport", "Player not found")
end
end,
})
​addToggle(PlayerTab, {
Title = "Spectate Player",
Desc = "Locks your camera view onto the target player's character and restores your own camera when turned off.",
Value = false, Default = false,
Callback = function(on)
local cam = workspace and workspace.CurrentCamera
if not cam then return end
if on then
local target = findPlayer(targetName)
local hum = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
if hum then
pcall(function() cam.CameraSubject = hum end)
else
notify("Spectate", "Player not found")
end
else
local h = getHum()
if h then pcall(function() cam.CameraSubject = h end) end
end
end,
})
​addSection(PlayerTab, "Misc")
​addToggle(PlayerTab, {
Title = "Click Teleport",
Desc = "Hold Left Ctrl and click anywhere in the 3D world with your mouse to teleport straight to that location.",
Value = false, Default = false,
Callback = function(on)
if on and UserInputService then
bind("clicktp", UserInputService.InputBegan, function(input, processed)
if processed then return end
pcall(function()
if input.UserInputType == Enum.UserInputType.MouseButton1
and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
local root = getRoot()
local mouse = type(lp.GetMouse) == "function" and lp:GetMouse() or nil
local hit = mouse and mouse.Hit
if root and hit then
root.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3, 0))
end
end
end)
end)
else
unbind("clicktp")
end
end,
})
​addButton(PlayerTab, {
Title = "Reset Character",
Desc = "Forces your character to respawn immediately by setting your humanoid health to zero.",
Callback = function()
local h = getHum()
if h then pcall(function() h.Health = 0 end) end
end,
})
​addButton(PlayerTab, {
Title = "Reset All Movement",
Desc = "Restores your WalkSpeed, JumpPower, and global workspace Gravity back to their original default values.",
Callback = function()
local h = getHum()
if h then
pcall(function()
h.WalkSpeed = DEFAULT_SPEED
h.JumpPower = DEFAULT_JUMP
end)
end
if workspace then
pcall(function() workspace.Gravity = DEFAULT_GRAVITY end)
end
notify("Player", "Movement reset to defaults")
end,
})
​local espFolder
do
local okF, f = pcall(function()
local inst = Instance.new("Folder")
inst.Name = "BoostHubESP"
return inst
end)
if okF and f then
espFolder = f
local okParent = pcall(function()
local parentTarget = (type(gethui) == "function" and gethui()) or safeService("CoreGui")
if parentTarget then espFolder.Parent = parentTarget end
end)
if not okParent or not espFolder.Parent then
pcall(function()
local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5)
if pg then espFolder.Parent = pg end
end)
end
end
end
​local espState = {
playerNames = false,
npcNames = false,
}
​local function newESP(color, interval, nameKey, collect)
local self = { entries = {}, conn = nil, last = 0 }
​local function remove(model)
local e = self.entries[model]
if e then
if e.hl then pcall(function() e.hl:Destroy() end) end
if e.gui then pcall(function() e.gui:Destroy() end) end
self.entries[model] = nil
end
end
​local function add(model, name)
if not espFolder or not model then return end
local part = model:FindFirstChild("Head")
or model.PrimaryPart
or model:FindFirstChildWhichIsA("BasePart")
if not part then return end
​local hl
pcall(function()
hl = Instance.new("Highlight")
hl.Adornee = model
hl.FillColor = color
hl.OutlineColor = Color3.new(1, 1, 1)
hl.FillTransparency = 0.6
if Enum and Enum.HighlightDepthMode then
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
end
hl.Parent = espFolder
end)
​local gui, label
pcall(function()
gui = Instance.new("BillboardGui")
gui.Adornee = part
gui.Size = UDim2.fromOffset(200, 30)
gui.StudsOffset = Vector3.new(0, 2.5, 0)
gui.AlwaysOnTop = true
gui.Enabled = espState[nameKey]
gui.Parent = espFolder
​label = Instance.new("TextLabel")
label.BackgroundTransparency = 1
label.Size = UDim2.fromScale(1, 1)
label.TextColor3 = color
label.TextStrokeTransparency = 0.3
label.TextScaled = false
label.TextSize = 14
if Enum and Enum.Font then
label.Font = Enum.Font.GothamBold
end
label.Parent = gui
end)
​self.entries[model] = { hl = hl, gui = gui, label = label, name = tostring(name or "Model"), part = part }
end
​function self.SetNamesVisible(visible)
espState[nameKey] = not not visible
for _, e in pairs(self.entries) do
if e.gui then
pcall(function() e.gui.Enabled = espState[nameKey] end)
end
end
end
​function self.Start()
if self.conn then return end
local okC, conn = pcall(function()
return RunService.RenderStepped:Connect(function()
local now = type(os) == "table" and type(os.clock) == "function" and os.clock() or tick()
if now - self.last >= interval then
self.last = now
local targets = {}
pcall(function() targets = collect() or {} end)
for model in pairs(self.entries) do
if not targets[model] or not model.Parent then remove(model) end
end
for model, name in pairs(targets) do
if not self.entries[model] then add(model, name) end
end
end
​local root = getRoot()
local showLabels = espState[nameKey]
for model, e in pairs(self.entries) do
if e.gui then
pcall(function() e.gui.Enabled = showLabels end)
end
if showLabels and e.part and e.part.Parent and e.label then
pcall(function()
local hum = model:FindFirstChildOfClass("Humanoid")
local dist = root and math.floor((e.part.Position - root.Position).Magnitude) or 0
local hp = hum and string.format(" | %d HP", math.floor(hum.Health)) or ""
e.label.Text = string.format("%s [%dm]%s", e.name, dist, hp)
end)
end
end
end)
end)
if okC then self.conn = conn end
end
​function self.Stop()
if self.conn then
pcall(function() self.conn:Disconnect() end)
self.conn = nil
end
for model in pairs(self.entries) do remove(model) end
end
​return self
end
​local playerESP = newESP(Color3.fromRGB(255, 70, 70), 0.25, "playerNames", function()
local t = {}
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= lp and plr.Character then
t[plr.Character] = plr.DisplayName or plr.Name
end
end
return t
end)
​local npcESP = newESP(Color3.fromRGB(255, 200, 60), 2, "npcNames", function()
local t = {}
if not workspace then return t end
for _, d in ipairs(workspace:GetDescendants()) do
if d and d:IsA("Humanoid") and d.Health > 0 then
local m = d.Parent
if m and m:IsA("Model") and m ~= lp.Character
and not Players:GetPlayerFromCharacter(m) then
t[m] = m.Name
end
end
end
return t
end)
​addSection(ESPTab, "Players")
​addToggle(ESPTab, {
Title = "Player ESP",
Desc = "Highlights all other players through walls and terrain; names stay hidden by default until ESP Players Name is turned on.",
Value = false, Default = false,
Callback = function(on)
if on then playerESP.Start() else playerESP.Stop() end
end,
})
​addToggle(ESPTab, {
Title = "ESP Players Name",
Desc = "Displays floating display names, stud distance, and current health above highlighted players when Player ESP is active.",
Value = false, Default = false,
Callback = function(on)
playerESP.SetNamesVisible(on)
end,
})
​addSection(ESPTab, "NPCs")
​addToggle(ESPTab, {
Title = "NPC ESP",
Desc = "Highlights all non-player humanoids in the workspace through walls; names remain hidden until ESP NPC Names is enabled.",
Value = false, Default = false,
Callback = function(on)
if on then npcESP.Start() else npcESP.Stop() end
end,
})
​addToggle(ESPTab, {
Title = "ESP NPC Names",
Desc = "Displays floating NPC names, stud distance, and remaining health above highlighted NPCs while NPC ESP is active.",
Value = false, Default = false,
Callback = function(on)
npcESP.SetNamesVisible(on)
end,
})
​addSection(VisualTab, "Environment & Performance")
​local origLight = {}
if Lighting then
pcall(function()
origLight.Brightness = Lighting.Brightness
origLight.ClockTime = Lighting.ClockTime
origLight.FogEnd = Lighting.FogEnd
origLight.FogStart = Lighting.FogStart
origLight.Ambient = Lighting.Ambient
origLight.OutdoorAmbient = Lighting.OutdoorAmbient
origLight.GlobalShadows = Lighting.GlobalShadows
end)
end
​local visualState = {
fullbright = false,
noFog = false,
}
​local function updateLightingLoop()
if not Lighting then return end
if visualState.fullbright or visualState.noFog then
bind("visuallighting", RunService.RenderStepped, function()
if visualState.fullbright then
pcall(function()
Lighting.Brightness = 2
Lighting.ClockTime = 14
Lighting.Ambient = Color3.new(1, 1, 1)
Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
Lighting.GlobalShadows = false
end)
end
if visualState.noFog then
pcall(function()
Lighting.FogStart = 1e9
Lighting.FogEnd = 1e9
for _, obj in ipairs(Lighting:GetChildren()) do
if obj and obj:IsA("Atmosphere") then
obj.Density = 0
end
end
end)
end
end)
else
unbind("visuallighting")
for k, v in pairs(origLight) do
pcall(function() Lighting[k] = v end)
end
end
end
​addToggle(VisualTab, {
Title = "Anti Lag",
Desc = "Boosts FPS by lowering rendering quality, disabling global shadows and particle trails, and converting parts to smooth plastic.",
Value = false, Default = false,
Callback = function(on)
if on then
pcall(function()
if type(settings) == "function" then
local s = settings()
if s and s.Rendering and Enum and Enum.QualityLevel then
s.Rendering.QualityLevel = Enum.QualityLevel.Level01
end
end
end)
if Lighting then
pcall(function() Lighting.GlobalShadows = false end)
end
if workspace then
for _, obj in ipairs(workspace:GetDescendants()) do
pcall(function()
if obj:IsA("BasePart") then
if Enum and Enum.Material then
obj.Material = Enum.Material.SmoothPlastic
end
obj.Reflectance = 0
elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Smoke") or obj:IsA("Fire") then
obj.Enabled = false
elseif obj:IsA("Decal") or obj:IsA("Texture") then
obj.Transparency = 1
end
end)
end
end
notify("Visual", "Anti Lag optimizations applied")
else
pcall(function()
if type(settings) == "function" then
local s = settings()
if s and s.Rendering and Enum and Enum.QualityLevel then
s.Rendering.QualityLevel = Enum.QualityLevel.Automatic
end
end
end)
if Lighting and origLight.GlobalShadows ~= nil then
pcall(function() Lighting.GlobalShadows = origLight.GlobalShadows end)
end
notify("Visual", "Rendering quality restored to automatic")
end
end,
})
​addToggle(VisualTab, {
Title = "No Fog",
Desc = "Removes distance fog and clears atmospheric haze so you can see across the entire map with complete clarity.",
Value = false, Default = false,
Callback = function(on)
visualState.noFog = not not on
updateLightingLoop()
if not visualState.noFog and Lighting then
pcall(function()
if origLight.FogStart ~= nil then Lighting.FogStart = origLight.FogStart end
if origLight.FogEnd ~= nil then Lighting.FogEnd = origLight.FogEnd end
end)
end
end,
})
​addToggle(VisualTab, {
Title = "Fullbright",
Desc = "Maximizes world brightness, sets time to midday, and eliminates dark shadows so every area is brightly lit.",
Value = false, Default = false,
Callback = function(on)
visualState.fullbright = not not on
updateLightingLoop()
end,
})
​local shaderObjects = {}
local function clearShaders()
for _, inst in ipairs(shaderObjects) do
if inst and inst.Parent then
pcall(function() inst:Destroy() end)
end
end
table.clear(shaderObjects)
end
​addToggle(VisualTab, {
Title = "Shaders",
Desc = "Enhances visuals with vibrant color correction, subtle bloom glow, depth of field, and warm sun rays.",
Value = false, Default = false,
Callback = function(on)
clearShaders()
if on and Lighting then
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
​local sunRays = Instance.new("SunRaysEffect")
sunRays.Name = "BoostHubShaderSunRays"
sunRays.Intensity = 0.15
sunRays.Spread = 0.6
sunRays.Parent = Lighting
​table.insert(shaderObjects, cc)
table.insert(shaderObjects, bloom)
table.insert(shaderObjects, sunRays)
end)
notify("Visual", "Shaders enabled")
else
notify("Visual", "Shaders disabled")
end
end,
})
​local botFolder
do
local okB, b = pcall(function()
local f = Instance.new("Folder")
f.Name = "BoostHubSpawnedBots"
if workspace then f.Parent = workspace end
return f
end)
if okB then botFolder = b end
end
​local npcLookup = {}
local targetLookup = {}
local selectedNPCName = ""
local selectedTargetLabel = ""
local selectedTask = "Follow Me"
local botSpeed = 24
local spawnedBots = {}
local morphedModel = nil
local hiddenCharParts = {}
​local function refreshDropdown(dd, list, currentVal)
if not dd then return currentVal end
local nextVal = currentVal
if #list == 0 then
list = { "None" }
nextVal = "None"
elseif not table.find(list, currentVal) then
nextVal = list[1]
end
pcall(function()
if type(dd.Refresh) == "function" then
dd:Refresh(list, nextVal)
elseif type(dd.SetValues) == "function" then
dd:SetValues(list)
end
end)
return nextVal
end
​local function collectNPCs()
local names = {}
table.clear(npcLookup)
if not workspace then return names end
for _, d in ipairs(workspace:GetDescendants()) do
if d and d:IsA("Humanoid") and d.Health > 0 then
local m = d.Parent
if m and m:IsA("Model")
and m ~= lp.Character
and m ~= morphedModel
and (not botFolder or not m:IsDescendantOf(botFolder))
and not Players:GetPlayerFromCharacter(m) then
local label = string.format("%s [%d]", tostring(m.Name), #names + 1)
npcLookup[label] = m
table.insert(names, label)
end
end
end
return names
end
​local function collectPlayersAndNPCs()
local labels = {}
table.clear(targetLookup)
​local plrs = {}
pcall(function() plrs = Players:GetPlayers() end)
for _, plr in ipairs(plrs) do
if plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") then
local label = "[Player] " .. tostring(plr.Name)
targetLookup[label] = plr.Character
table.insert(labels, label)
end
end
​if workspace then
for _, d in ipairs(workspace:GetDescendants()) do
if d and d:IsA("Humanoid") and d.Health > 0 then
local m = d.Parent
if m and m:IsA("Model")
and m ~= lp.Character
and m ~= morphedModel
and (not botFolder or not m:IsDescendantOf(botFolder))
and not Players:GetPlayerFromCharacter(m) then
local label = string.format("[NPC] %s [%d]", tostring(m.Name), #labels + 1)
targetLookup[label] = m
table.insert(labels, label)
end
end
end
end
​return labels
end
​local function safeCloneModel(sourceModel, newName)
if not sourceModel then return nil end
local ok, clone = pcall(function()
local prevArch = sourceModel.Archivable
sourceModel.Archivable = true
local c = sourceModel:Clone()
sourceModel.Archivable = prevArch
return c
end)
​if not ok or not clone then return nil end
pcall(function() clone.Name = tostring(newName or (tostring(sourceModel.Name) .. "_Bot")) end)
​for _, obj in ipairs(clone:GetDescendants()) do
pcall(function()
if obj:IsA("Script") or obj:IsA("LocalScript") then
obj:Destroy()
elseif obj:IsA("BasePart") then
obj.Anchored = false
end
end)
end
​return clone
end
​local function setLocalCharacterHidden(hidden)
local c = getChar()
if not c then return end
​if hidden then
table.clear(hiddenCharParts)
for _, obj in ipairs(c:GetDescendants()) do
pcall(function()
if obj:IsA("BasePart") then
hiddenCharParts[obj] = {
Transparency = obj.Transparency,
CanCollide = obj.CanCollide,
}
obj.Transparency = 1
obj.CanCollide = false
elseif obj:IsA("Decal") or obj:IsA("Texture") then
hiddenCharParts[obj] = { Transparency = obj.Transparency }
obj.Transparency = 1
elseif obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
hiddenCharParts[obj] = { Enabled = obj.Enabled }
obj.Enabled = false
end
end)
end
else
for obj, props in pairs(hiddenCharParts) do
if obj and obj.Parent then
for k, v in pairs(props) do
pcall(function() obj[k] = v end)
end
end
end
table.clear(hiddenCharParts)
end
end
​local function clearMorph()
unbind("morphfollow")
if morphedModel then
pcall(function() morphedModel:Destroy() end)
morphedModel = nil
end
setLocalCharacterHidden(false)
local cam = workspace and workspace.CurrentCamera
local h = getHum()
if cam and h then
pcall(function() cam.CameraSubject = h end)
end
end
​addSection(BotsTab, "Control & View")
​local npcDropdown = addDropdown(BotsTab, {
Title = "Choose NPC",
Desc = "Lists all active non-player humanoids currently in the workspace and automatically refreshes the list every 10 seconds.",
Values = { "None" },
Value = "None",
Callback = function(val)
selectedNPCName = tostring(val or "")
end,
})
​local controllingNPC = false
local viewingNPC = false
​local function stopControlNPC()
controllingNPC = false
unbind("controlnpc")
if not viewingNPC then
local cam = workspace and workspace.CurrentCamera
local h = getHum()
if cam and h then pcall(function() cam.CameraSubject = h end) end
end
end
​addToggle(BotsTab, {
Title = "Control NPC",
Desc = "Transfers your camera and movement controls onto the selected NPC so you can walk and jump around as that NPC.",
Value = false, Default = false,
Callback = function(on)
if not on then
stopControlNPC()
return
end
​local npcModel = npcLookup[selectedNPCName]
local npcHum = npcModel and npcModel:FindFirstChildOfClass("Humanoid")
local npcRoot = npcModel and (npcModel:FindFirstChild("HumanoidRootPart") or npcModel.PrimaryPart)
​if not (npcModel and npcHum and npcRoot) then
notify("Control NPC", "Selected NPC is invalid or gone")
return
end
​controllingNPC = true
local cam = workspace and workspace.CurrentCamera
if cam then pcall(function() cam.CameraSubject = npcHum end) end
​bind("controlnpc", RunService.RenderStepped, function()
if not controllingNPC or not npcModel.Parent or npcHum.Health <= 0 then
stopControlNPC()
return
end
​local myHum = getHum()
local moveDir = myHum and myHum.MoveDirection or Vector3.zero
pcall(function() npcHum.WalkSpeed = math.max(botSpeed, 16) end)
​if moveDir.Magnitude > 0.05 then
local targetPos = npcRoot.Position + (moveDir.Unit * 6)
pcall(function() npcHum:MoveTo(targetPos) end)
local lookDir = Vector3.new(moveDir.X, 0, moveDir.Z)
if lookDir.Magnitude > 0.01 then
pcall(function() npcRoot.CFrame = CFrame.lookAt(npcRoot.Position, npcRoot.Position + lookDir) end)
end
else
pcall(function() npcHum:MoveTo(npcRoot.Position) end)
end
​if UserInputService and type(UserInputService.IsKeyDown) == "function" then
if pcall(function() return UserInputService:IsKeyDown(Enum.KeyCode.Space) end) then
pcall(function() npcHum.Jump = true end)
end
end
end)
​notify("Control NPC", "Controlling " .. tostring(npcModel.Name))
end,
})
​addToggle(BotsTab, {
Title = "View NPC",
Desc = "Attaches your camera directly to the selected NPC so you can observe where it goes without moving your own character.",
Value = false, Default = false,
Callback = function(on)
viewingNPC = not not on
local cam = workspace and workspace.CurrentCamera
if not cam then return end
​if viewingNPC then
local npcModel = npcLookup[selectedNPCName]
local npcHum = npcModel and npcModel:FindFirstChildOfClass("Humanoid")
if npcHum then
pcall(function() cam.CameraSubject = npcHum end)
notify("View NPC", "Viewing " .. tostring(npcModel.Name))
else
viewingNPC = false
notify("View NPC", "Selected NPC not found")
end
else
if not controllingNPC then
local h = getHum()
if h then pcall(function() cam.CameraSubject = h end) end
end
end
end,
})
​addSection(BotsTab, "Spawn & Become")
​local targetDropdown = addDropdown(BotsTab, {
Title = "Choose Player or NPC",
Desc = "Displays every active player and NPC available to clone or morph into, refreshing automatically every 10 seconds.",
Values = { "None" },
Value = "None",
Callback = function(val)
selectedTargetLabel = tostring(val or "")
end,
})
​addButton(BotsTab, {
Title = "Spawn As NPC",
Desc = "Creates a local client-side clone of the selected player or NPC right next to your character that you can command with tasks.",
Callback = function()
local srcModel = targetLookup[selectedTargetLabel]
local srcRoot = srcModel and (srcModel:FindFirstChild("HumanoidRootPart") or srcModel.PrimaryPart)
local myRoot = getRoot()
​if not srcModel then
notify("Spawn As NPC", "Select a valid player or NPC first")
return
end
​local clone = safeCloneModel(srcModel, tostring(srcModel.Name) .. "_Bot")
if not clone then
notify("Spawn As NPC", "Could not clone selected target")
return
end
​if botFolder then pcall(function() clone.Parent = botFolder end) end
local cloneHum = clone:FindFirstChildOfClass("Humanoid")
local cloneRoot = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
​if cloneHum then
pcall(function() cloneHum.WalkSpeed = botSpeed end)
end
​local spawnCF = (myRoot and (myRoot.CFrame * CFrame.new(math.random(-6, 6), 0, -5)))
or (srcRoot and (srcRoot.CFrame * CFrame.new(4, 0, 0)))
or CFrame.new(0, 5, 0)
​pcall(function()
if cloneRoot then
cloneRoot.CFrame = spawnCF
elseif type(clone.PivotTo) == "function" then
clone:PivotTo(spawnCF)
end
end)
​table.insert(spawnedBots, {
model = clone,
hum = cloneHum,
root = cloneRoot,
task = "Idle",
angle = (#spawnedBots + 1) * (math.pi / 3),
travelTarget = spawnCF.Position + Vector3.new(math.random(-35, 35), 0, math.random(-35, 35)),
})
​notify("Spawn As NPC", "Spawned client-side bot: " .. tostring(clone.Name))
end,
})
​addDropdown(BotsTab, {
Title = "Bot Task",
Desc = "Selects the AI behavior routine (Follow Me, Orbit Others, or Just Travel) that will be assigned to your spawned bots.",
Values = { "Follow Me", "Orbit Others", "Just Travel" },
Value = "Follow Me",
Callback = function(val)
selectedTask = tostring(val or "Follow Me")
end,
})
​addButton(BotsTab, {
Title = "Do Task",
Desc = "Commands all currently spawned client-side bots to immediately begin executing the selected Bot Task behavior.",
Callback = function()
local count = 0
for i = #spawnedBots, 1, -1 do
local bot = spawnedBots[i]
if bot.model and bot.model.Parent then
bot.task = selectedTask
if bot.hum then
pcall(function() bot.hum.WalkSpeed = botSpeed end)
end
if selectedTask == "Just Travel" and bot.root then
bot.travelTarget = bot.root.Position + Vector3.new(math.random(-45, 45), 0, math.random(-45, 45))
end
count += 1
else
table.remove(spawnedBots, i)
end
end
notify("Bot Task", string.format("Set '%s' for %d bot(s)", selectedTask, count))
end,
})
​addToggle(BotsTab, {
Title = "Become NPC",
Desc = "Hides your original character on your client and replaces your visual appearance with a clone of the chosen player or NPC.",
Value = false, Default = false,
Callback = function(on)
if not on then
clearMorph()
notify("Become NPC", "Restored your character")
return
end
​local srcModel = targetLookup[selectedTargetLabel]
local myRoot = getRoot()
if not (srcModel and myRoot) then
notify("Become NPC", "Select a valid player or NPC first")
return
end
​clearMorph()
​local morph = safeCloneModel(srcModel, tostring(lp.Name) .. "_ClientMorph")
if not morph then
notify("Become NPC", "Could not create client-side morph")
return
end
​for _, p in ipairs(morph:GetDescendants()) do
if p and p:IsA("BasePart") then
pcall(function()
p.CanCollide = false
p.Anchored = false
end)
end
end
​if botFolder then pcall(function() morph.Parent = botFolder end) end
morphedModel = morph
setLocalCharacterHidden(true)
​local mRoot = morph:FindFirstChild("HumanoidRootPart") or morph.PrimaryPart
local mHum = morph:FindFirstChildOfClass("Humanoid")
​bind("morphfollow", RunService.RenderStepped, function()
local r = getRoot()
if not (r and morph.Parent) then
clearMorph()
return
end
if mRoot then
pcall(function() mRoot.CFrame = r.CFrame end)
end
if mHum then
local h = getHum()
if h then
pcall(function()
mHum.WalkSpeed = h.WalkSpeed
if Enum and Enum.HumanoidStateType and h:GetState() == Enum.HumanoidStateType.Jumping then
mHum.Jump = true
end
end)
end
end
end)
​notify("Become NPC", "Now appearing as " .. tostring(srcModel.Name) .. " (client-side)")
end,
})
​addSlider(BotsTab, {
Title = "Bot Speed",
Desc = "Adjusts the walking and running speed of all client-side spawned bots while they follow, orbit, or travel around the map.",
Step = 1,
Value = { Min = 8, Max = 200, Default = 24 },
Callback = function(v)
if type(v) == "number" then
botSpeed = v
for _, bot in ipairs(spawnedBots) do
if bot.hum and bot.hum.Parent then
pcall(function() bot.hum.WalkSpeed = botSpeed end)
end
end
end
end,
})
​bind("botloop", RunService.Heartbeat, function(dt)
local delta = type(dt) == "number" and dt or 0.016
local myRoot = getRoot()
for i = #spawnedBots, 1, -1 do
local bot = spawnedBots[i]
if not (bot.model and bot.model.Parent and bot.hum and bot.root and bot.hum.Health > 0) then
table.remove(spawnedBots, i)
else
pcall(function() bot.hum.WalkSpeed = botSpeed end)
​if bot.task == "Follow Me" and myRoot then
local offset = Vector3.new(math.cos(bot.angle) * 5, 0, math.sin(bot.angle) * 5)
pcall(function() bot.hum:MoveTo(myRoot.Position + offset) end)
elseif bot.task == "Orbit Others" then
local orbitCenter
local plrs = {}
pcall(function() plrs = Players:GetPlayers() end)
for _, plr in ipairs(plrs) do
if plr ~= lp and plr.Character then
local pRoot = plr.Character:FindFirstChild("HumanoidRootPart")
if pRoot then
orbitCenter = pRoot.Position
break
end
end
end
if not orbitCenter and myRoot then
orbitCenter = myRoot.Position
end
if orbitCenter then
bot.angle += delta * 1.5
local goal = orbitCenter + Vector3.new(math.cos(bot.angle) * 8, 0, math.sin(bot.angle) * 8)
pcall(function() bot.hum:MoveTo(goal) end)
end
elseif bot.task == "Just Travel" then
local dist = (bot.root.Position - bot.travelTarget).Magnitude
if dist < 6 then
bot.travelTarget = bot.root.Position + Vector3.new(math.random(-45, 45), 0, math.random(-45, 45))
end
pcall(function() bot.hum:MoveTo(bot.travelTarget) end)
end
end
end
end)
​task.spawn(function()
while Window do
local npcs = collectNPCs()
selectedNPCName = refreshDropdown(npcDropdown, npcs, selectedNPCName)
​local targets = collectPlayersAndNPCs()
selectedTargetLabel = refreshDropdown(targetDropdown, targets, selectedTargetLabel)
​task.wait(10)
end
end)
​addSection(SettingsTab, "Community")
​addButton(SettingsTab, {
Title = "Join Discord Server",
Desc = "Sends an instant Discord client invite and copies the Boost Hub community server link directly to your clipboard.",
Callback = function()
local link = "https://discord.gg/fdNcwysDg"
local code = "fdNcwysDg"
​local req = (type(request) == "function" and request)
or (type(http_request) == "function" and http_request)
or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
if req and HttpService then
pcall(function()
req({
Url = "http://127.0.0.1:6463/rpc?v=1",
Method = "POST",
Headers = {
["Content-Type"] = "application/json",
["Origin"] = "https://discord.com",
},
Body = HttpService:JSONEncode({
cmd = "INVITE_BROWSER",
args = { code = code },
nonce = HttpService:GenerateGUID(false),
}),
})
end)
end
​if type(setclipboard) == "function" then
pcall(setclipboard, link)
end
notify("Discord", "Invite sent to Discord (link also copied): " .. link)
end,
})
​pcall(function()
if Window and type(Window.SelectTab) == "function" then
Window:SelectTab(1)
end
end)
notify("Boost Hub", "Loaded. Press RightShift to toggle the window.")
