local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
if not WindUI then return end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer

local function getChar()
	return LocalPlayer and LocalPlayer.Character
end

local function getHum()
	local char = getChar()
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
	local char = getChar()
	return char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
end

local function notify(title, content, duration)
	pcall(function()
		WindUI:Notify({
			Title = title,
			Content = content,
			Duration = duration or 4,
			Icon = "rocket"
		})
	end)
end

local function httpGetSafe(url)
	local ok, res = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(res) == "string" and res ~= "" then
		return res
	end
	local req = (syn and syn.request) or (http and http.request) or http_request or request
	if type(req) == "function" then
		local okReq, r = pcall(function()
			return req({ Url = url, Method = "GET" })
		end)
		if okReq and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then
			return r.Body
		end
	end
	return nil
end

local function loadScriptUrl(name, url)
	task.spawn(function()
		local code = httpGetSafe(url)
		if not code then
			notify("Loader", "Failed to fetch " .. name)
			return
		end
		local okLoad, fn = pcall(loadstring, code)
		if not okLoad or type(fn) ~= "function" then
			notify("Loader", "Failed to compile " .. name)
			return
		end
		local okRun, err = pcall(fn)
		if not okRun then
			notify("Loader", name .. " error: " .. tostring(err))
		end
	end)
end

local conns = {}
local function setConn(name, signal, fn)
	if conns[name] then
		pcall(function() conns[name]:Disconnect() end)
		conns[name] = nil
	end
	if signal and type(signal.Connect) == "function" then
		local ok, c = pcall(function() return signal:Connect(fn) end)
		if ok and c then
			conns[name] = c
		end
	end
end

local function clearConn(name)
	if conns[name] then
		pcall(function() conns[name]:Disconnect() end)
		conns[name] = nil
	end
end

local Window = WindUI:CreateWindow({
	Title = "Boost Hub",
	Icon = "rocket",
	Author = "v 1.0.0 | made by xeavz",
	Folder = "BoostHub",
	Size = UDim2.fromOffset(580, 460),
	Theme = "Dark",
	Transparent = true,
	Resizable = true
})

local MainTab = Window:Tab({ Title = "Main", Icon = "layout-grid" })
local PlayerTab = Window:Tab({ Title = "Player", Icon = "user" })
local ESPTab = Window:Tab({ Title = "ESP", Icon = "eye" })
local VisualTab = Window:Tab({ Title = "Visual", Icon = "sparkles" })
local BotsTab = Window:Tab({ Title = "Bots", Icon = "bot" })
local SettingsTab = Window:Tab({ Title = "Settings", Icon = "settings" })

-- Main Tab
MainTab:Section({ Title = "Scripts" })

MainTab:Button({
	Title = "Infinite Yield",
	Desc = "Fetches and executes the Infinite Yield command script in a background thread so you can run admin utilities, movement tools, and player commands without blocking the UI.",
	Callback = function()
		loadScriptUrl("Infinite Yield", "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source")
	end
})

MainTab:Button({
	Title = "Dex Explorer",
	Desc = "Downloads and launches Dex Explorer so you can browse workspace instances, inspect properties, examine scripts, and explore game hierarchy live.",
	Callback = function()
		loadScriptUrl("Dex Explorer", "https://raw.githubusercontent.com/infyiff/backup/main/dex.lua")
	end
})

MainTab:Button({
	Title = "SimpleSpy",
	Desc = "Loads SimpleSpy to monitor outgoing RemoteEvent and RemoteFunction calls in real time and copy generated call snippets for debugging or testing.",
	Callback = function()
		loadScriptUrl("SimpleSpy", "https://raw.githubusercontent.com/exxtremestuffs/SimpleSpySource/master/SimpleSpy.lua")
	end
})

MainTab:Button({
	Title = "CMD-X",
	Desc = "Fetches and runs the CMD-X admin command script asynchronously, giving you access to an additional command bar, utility actions, and game controls.",
	Callback = function()
		loadScriptUrl("CMD-X", "https://raw.githubusercontent.com/CMD-X/CMD-X/master/Source")
	end
})

MainTab:Button({
	Title = "Fates Admin",
	Desc = "Loads Fates Admin in a separate thread so you can use its command interface, quality-of-life shortcuts, and built-in tools alongside the hub.",
	Callback = function()
		loadScriptUrl("Fates Admin", "https://raw.githubusercontent.com/fatesc/fates-admin/main/main.lua")
	end
})

MainTab:Button({
	Title = "Nameless Admin",
	Desc = "Fetches and executes Nameless Admin from its repository to provide extra commands, client utilities, and interactive features in your current session.",
	Callback = function()
		loadScriptUrl("Nameless Admin", "https://raw.githubusercontent.com/FilteringEnabled/NamelessAdmin/main/Source")
	end
})

MainTab:Section({ Title = "Server" })

MainTab:Button({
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

MainTab:Button({
	Title = "Small Server Hop",
	Desc = "Queries the Roblox public servers API in ascending order, skips the current server and full instances, and teleports you into the lowest-population open server found.",
	Callback = function()
		notify("Server Hop", "Finding smallest server...")
		task.spawn(function()
			local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
			local body = httpGetSafe(url)
			if not body then
				notify("Server Hop", "Could not fetch servers.")
				return
			end
			local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
			if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
				notify("Server Hop", "Could not read server list.")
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
				notify("Server Hop", ("Joining server (%d/%d)"):format(best.playing, best.maxPlayers))
				pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, best.id, LocalPlayer) end)
			else
				notify("Server Hop", "No other server found.")
			end
		end)
	end
})

-- Player Tab
local walkSpeedVal = 50
local walkSpeedOn = false
local jumpPowerVal = 100
local jumpPowerOn = false
local flyVal = 60
local flyOn = false
local spinVal = 20
local targetNameInput = ""
local defaultGravity = workspace.Gravity

PlayerTab:Section({ Title = "Movement" })

PlayerTab:Slider({
	Title = "WalkSpeed",
	Desc = "Sets the target movement speed value between 16 and 300 studs per second that gets applied while Enable WalkSpeed is turned on.",
	Step = 1,
	Value = { Min = 16, Max = 300, Default = 50 },
	Callback = function(v)
		walkSpeedVal = tonumber(v) or walkSpeedVal
	end
})

PlayerTab:Toggle({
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

PlayerTab:Slider({
	Title = "JumpPower",
	Desc = "Sets the target jump power value between 50 and 400 used by your character when Enable JumpPower is active.",
	Step = 1,
	Value = { Min = 50, Max = 400, Default = 100 },
	Callback = function(v)
		jumpPowerVal = tonumber(v) or jumpPowerVal
	end
})

PlayerTab:Toggle({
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

setConn("stats_loop", RunService.Heartbeat, function()
	local hum = getHum()
	if not hum then return end
	if walkSpeedOn then
		pcall(function() hum.WalkSpeed = walkSpeedVal end)
	end
	if jumpPowerOn then
		pcall(function()
			hum.UseJumpPower = true
			hum.JumpPower = jumpPowerVal
		end)
	end
end)

PlayerTab:Slider({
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

PlayerTab:Toggle({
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

PlayerTab:Toggle({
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

PlayerTab:Section({ Title = "Fly" })

local bvObj, bgObj

local function stopFly()
	clearConn("fly")
	if bvObj then pcall(function() bvObj:Destroy() end) bvObj = nil end
	if bgObj then pcall(function() bgObj:Destroy() end) bgObj = nil end
	local hum = getHum()
	if hum then pcall(function() hum.PlatformStand = false end) end
end

local function startFly()
	setConn("fly", RunService.RenderStepped, function()
		local root = getRoot()
		local hum = getHum()
		local cam = workspace.CurrentCamera
		if not (root and hum and cam) then return end

		if not bvObj or bvObj.Parent ~= root then
			if bvObj then pcall(function() bvObj:Destroy() end) end
			bvObj = Instance.new("BodyVelocity")
			bvObj.MaxForce = Vector3.new(1e9, 1e9, 1e9)
			bvObj.Velocity = Vector3.zero
			bvObj.Parent = root
		end

		if not bgObj or bgObj.Parent ~= root then
			if bgObj then pcall(function() bgObj:Destroy() end) end
			bgObj = Instance.new("BodyGyro")
			bgObj.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
			bgObj.P = 1e4
			bgObj.D = 100
			bgObj.Parent = root
		end

		pcall(function() hum.PlatformStand = true end)

		local look = cam.CFrame.LookVector
		local right = cam.CFrame.RightVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		local flatRight = Vector3.new(right.X, 0, right.Z)
		flatLook = flatLook.Magnitude > 0 and flatLook.Unit or Vector3.new(0, 0, -1)
		flatRight = flatRight.Magnitude > 0 and flatRight.Unit or Vector3.new(1, 0, 0)

		local md = hum.MoveDirection
		local dir = look * md:Dot(flatLook) + right * md:Dot(flatRight)
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end

		pcall(function()
			bvObj.Velocity = dir * flyVal
			bgObj.CFrame = cam.CFrame
		end)
	end)
end

PlayerTab:Slider({
	Title = "Fly Speed",
	Desc = "Controls flight velocity between 10 and 300 studs per second when Fly is toggled on, supporting movement direction, Space up, and LeftControl down.",
	Step = 1,
	Value = { Min = 10, Max = 300, Default = 60 },
	Callback = function(v)
		flyVal = tonumber(v) or flyVal
	end
})

PlayerTab:Toggle({
	Title = "Fly",
	Desc = "Attaches BodyVelocity and BodyGyro to your root part, sets PlatformStand, and steers you along your camera and movement input until turned off.",
	Value = false,
	Callback = function(v)
		flyOn = v
		if v then startFly() else stopFly() end
	end
})

PlayerTab:Section({ Title = "Protection" })

PlayerTab:Toggle({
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

PlayerTab:Toggle({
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

PlayerTab:Section({ Title = "Character" })

PlayerTab:Toggle({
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

local safeCF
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

PlayerTab:Slider({
	Title = "Spin Speed",
	Desc = "Sets the rotation angle step in degrees (1 to 100) applied per Heartbeat to your character root while Spin is toggled on.",
	Step = 1,
	Value = { Min = 1, Max = 100, Default = 20 },
	Callback = function(v)
		spinVal = tonumber(v) or spinVal
	end
})

PlayerTab:Toggle({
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

PlayerTab:Button({
	Title = "Sit",
	Desc = "Sets Humanoid.Sit to true on your current character so you sit down immediately wherever you are standing.",
	Callback = function()
		local hum = getHum()
		if hum then pcall(function() hum.Sit = true end) end
	end
})

PlayerTab:Slider({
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

PlayerTab:Section({ Title = "Target" })

local function findPlayer(name)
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

PlayerTab:Input({
	Title = "Player Name",
	Desc = "Enter the start of another player's username or display name to match them for Teleport to Player and Spectate Player.",
	Value = "",
	Placeholder = "Username",
	Callback = function(v)
		targetNameInput = v
	end
})

PlayerTab:Button({
	Title = "Teleport to Player",
	Desc = "Finds the matching target player in the server and places your character slightly behind their root part if both characters exist.",
	Callback = function()
		local plr = findPlayer(targetNameInput)
		local tRoot = plr and plr.Character and (plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character.PrimaryPart)
		local myRoot = getRoot()
		if myRoot and tRoot then
			pcall(function() myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3) end)
		else
			notify("Teleport", "Player not found.")
		end
	end
})

PlayerTab:Toggle({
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
				notify("Spectate", "Player not found.")
			end
		else
			local myHum = getHum()
			if myHum then pcall(function() cam.CameraSubject = myHum end) end
		end
	end
})

PlayerTab:Section({ Title = "Misc" })

PlayerTab:Toggle({
	Title = "Click Teleport",
	Desc = "When enabled, holding LeftControl and left-clicking in the world teleports your character 3 studs above the mouse hit position.",
	Value = false,
	Callback = function(v)
		if v then
			setConn("click_tp", UserInputService.InputBegan, function(input, gp)
				if gp then return end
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

PlayerTab:Button({
	Title = "Reset Character",
	Desc = "Sets your Humanoid's Health to 0 so your character resets and respawns cleanly.",
	Callback = function()
		local hum = getHum()
		if hum then pcall(function() hum.Health = 0 end) end
	end
})

PlayerTab:Button({
	Title = "Reset Movement",
	Desc = "Resets your character's WalkSpeed back to 16, JumpPower back to 50, and workspace Gravity back to its default value.",
	Callback = function()
		local hum = getHum()
		if hum then
			pcall(function()
				hum.WalkSpeed = 16
				hum.JumpPower = 50
			end)
		end
		pcall(function() workspace.Gravity = defaultGravity end)
		notify("Player", "Reset movement settings.")
	end
})

-- ESP Tab
local espHolder = Instance.new("Folder")
espHolder.Name = "BoostHubESP"
pcall(function()
	espHolder.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
end)

local showPlayerNames = false
local showNPCNames = false

local function makeESP(color, rate, namesEnabled, collectTargets)
	local items = {}
	local loopConn
	local lastScan = 0

	local function removeTarget(model)
		local entry = items[model]
		if entry then
			if entry.hl then pcall(function() entry.hl:Destroy() end) end
			if entry.bb then pcall(function() entry.bb:Destroy() end) end
			items[model] = nil
		end
	end

	local function addTarget(model, title)
		local anchor = model:FindFirstChild("Head") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
		if not anchor then return end

		local hl = Instance.new("Highlight")
		hl.Adornee = model
		hl.FillColor = color
		hl.OutlineColor = Color3.new(1, 1, 1)
		hl.FillTransparency = 0.6
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = espHolder

		local bb = Instance.new("BillboardGui")
		bb.Adornee = anchor
		bb.Size = UDim2.fromOffset(200, 30)
		bb.StudsOffset = Vector3.new(0, 2.5, 0)
		bb.AlwaysOnTop = true
		bb.Enabled = namesEnabled()
		bb.Parent = espHolder

		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.TextColor3 = color
		lbl.TextStrokeTransparency = 0.3
		lbl.TextSize = 14
		lbl.Font = Enum.Font.GothamBold
		lbl.Parent = bb

		items[model] = { hl = hl, bb = bb, lbl = lbl, title = title, anchor = anchor }
	end

	local function refreshNames()
		local show = namesEnabled()
		for _, entry in pairs(items) do
			if entry.bb then pcall(function() entry.bb.Enabled = show end) end
		end
	end

	local function start()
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

			local root = getRoot()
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

	local function stop()
		if loopConn then
			pcall(function() loopConn:Disconnect() end)
			loopConn = nil
		end
		for model in pairs(items) do
			removeTarget(model)
		end
	end

	return { start = start, stop = stop, refreshNames = refreshNames }
end

local playerESP = makeESP(Color3.fromRGB(255, 70, 70), 0.25, function() return showPlayerNames end, function()
	local t = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			t[plr.Character] = plr.DisplayName
		end
	end
	return t
end)

local npcESP = makeESP(Color3.fromRGB(255, 200, 60), 2, function() return showNPCNames end, function()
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

ESPTab:Section({ Title = "Players" })

ESPTab:Toggle({
	Title = "Player ESP",
	Value = false,
	Desc = "Displays AlwaysOnTop highlights on other players' characters and tracks players joining, leaving, or respawning; floating tags stay hidden unless ESP Players Name is enabled.",
	Callback = function(v)
		if v then playerESP.start() else playerESP.stop() end
	end
})

ESPTab:Toggle({
	Title = "ESP Players Name",
	Value = false,
	Desc = "Toggles visibility of floating BillboardGui labels above highlighted players showing their display name, distance in studs, and current health (off by default).",
	Callback = function(v)
		showPlayerNames = v
		playerESP.refreshNames()
	end
})

ESPTab:Section({ Title = "NPCs" })

ESPTab:Toggle({
	Title = "NPC ESP",
	Value = false,
	Desc = "Scans workspace models with living Humanoids that are not players or your own character and highlights them through walls; labels stay off unless ESP NPC Names is enabled.",
	Callback = function(v)
		if v then npcESP.start() else npcESP.stop() end
	end
})

ESPTab:Toggle({
	Title = "ESP NPC Names",
	Value = false,
	Desc = "Toggles floating BillboardGui labels above detected NPCs displaying their model name, distance, and health when enabled (hidden by default).",
	Callback = function(v)
		showNPCNames = v
		npcESP.refreshNames()
	end
})

-- Visual Tab
local savedLighting = {
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	FogEnd = Lighting.FogEnd,
	FogStart = Lighting.FogStart,
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	GlobalShadows = Lighting.GlobalShadows
}

local fullbrightOn = false
local noFogOn = false
local shaderEffects = {}

local function applyVisuals()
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

local function syncVisualLoop()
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

VisualTab:Section({ Title = "Graphics" })

VisualTab:Toggle({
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
			notify("Visual", "Anti Lag enabled.")
		else
			pcall(function()
				if type(settings) == "function" and settings().Rendering then
					settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
				end
				Lighting.GlobalShadows = savedLighting.GlobalShadows
			end)
			notify("Visual", "Anti Lag disabled.")
		end
	end
})

VisualTab:Toggle({
	Title = "No Fog",
	Value = false,
	Desc = "Pushes Lighting FogStart and FogEnd far out and sets Atmosphere density to 0 each RenderStepped frame so distant visibility isn't blocked by fog.",
	Callback = function(v)
		noFogOn = v
		syncVisualLoop()
	end
})

VisualTab:Toggle({
	Title = "Fullbright",
	Value = false,
	Desc = "Keeps Lighting brightness at 2, ClockTime at 14, ambient and outdoor ambient white, and global shadows off while active, restoring saved lighting values when turned off.",
	Callback = function(v)
		fullbrightOn = v
		syncVisualLoop()
	end
})

VisualTab:Toggle({
	Title = "Shaders",
	Value = false,
	Desc = "Adds warm ColorCorrectionEffect, BloomEffect, and SunRaysEffect lighting post-effects when enabled, and cleans up all created shader instances when toggled off.",
	Callback = function(v)
		for _, eff in ipairs(shaderEffects) do
			pcall(function() eff:Destroy() end)
		end
		table.clear(shaderEffects)

		if v then
			pcall(function()
				local cc = Instance.new("ColorCorrectionEffect")
				cc.Brightness = 0.04
				cc.Contrast = 0.18
				cc.Saturation = 0.25
				cc.TintColor = Color3.fromRGB(255, 248, 240)
				cc.Parent = Lighting

				local bloom = Instance.new("BloomEffect")
				bloom.Intensity = 0.45
				bloom.Size = 24
				bloom.Threshold = 1.1
				bloom.Parent = Lighting

				local sun = Instance.new("SunRaysEffect")
				sun.Intensity = 0.15
				sun.Spread = 0.6
				sun.Parent = Lighting

				table.insert(shaderEffects, cc)
				table.insert(shaderEffects, bloom)
				table.insert(shaderEffects, sun)
			end)
			notify("Visual", "Shaders enabled.")
		else
			notify("Visual", "Shaders disabled.")
		end
	end
})

-- Bots Tab
local botFolder = Instance.new("Folder")
botFolder.Name = "BoostHubBots"
botFolder.Parent = workspace

local npcMap = {}
local targetMap = {}
local selectedNPC = ""
local selectedTarget = ""
local selectedBotTask = "Follow Me"
local botSpeedVal = 24
local bots = {}
local morphClone
local origParts = {}

local function getNPCs()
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

local function getTargets()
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

local function cloneRig(src, newName)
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

local function setSelfVisible(visible)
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

local function unmorph()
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

BotsTab:Section({ Title = "Control & View" })

local npcDD = BotsTab:Dropdown({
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

local controllingNPC = false
local viewingNPC = false

local function stopControlNPC()
	controllingNPC = false
	clearConn("control_npc")
	if not viewingNPC then
		local hum = getHum()
		if hum and workspace.CurrentCamera then
			pcall(function() workspace.CurrentCamera.CameraSubject = hum end)
		end
	end
end

BotsTab:Toggle({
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
			notify("Control NPC", "Select a valid NPC first.")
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
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
				pcall(function() hum.Jump = true end)
			end
		end)
	end
})

BotsTab:Toggle({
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
				notify("View NPC", "NPC not found.")
			end
		elseif not controllingNPC then
			local hum = getHum()
			if hum then pcall(function() workspace.CurrentCamera.CameraSubject = hum end) end
		end
	end
})

BotsTab:Section({ Title = "Spawn & Become" })

local targetDD = BotsTab:Dropdown({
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

BotsTab:Button({
	Title = "Spawn As NPC",
	Desc = "Clones the selected player or NPC character without scripts into BoostHubBots near your position using the current Bot Speed so you can assign it tasks.",
	Callback = function()
		local src = targetMap[selectedTarget]
		if not src then
			notify("Spawn As NPC", "Select a player or NPC first.")
			return
		end
		local clone = cloneRig(src, src.Name .. "_Bot")
		if not clone then
			notify("Spawn As NPC", "Failed to spawn bot.")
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
		notify("Spawn As NPC", "Spawned " .. clone.Name)
	end
})

BotsTab:Dropdown({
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

BotsTab:Button({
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
		notify("Bot Tasks", ("Updated %d bot(s) to %s."):format(count, selectedBotTask))
	end
})

BotsTab:Toggle({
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
			notify("Become NPC", "Select a player or NPC first.")
			return
		end
		unmorph()
		local clone = cloneRig(src, LocalPlayer.Name .. "_Morph")
		if not clone then
			notify("Become NPC", "Failed to morph.")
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

		local fRoot = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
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

BotsTab:Slider({
	Title = "Bot Speed",
	Desc = "Sets the movement speed between 8 and 200 used for spawned bots and applied during NPC control.",
	Step = 1,
	Value = { Min = 8, Max = 200, Default = 24 },
	Callback = function(v)
		botSpeedVal = tonumber(v) or botSpeedVal
	end
})

setConn("bots_loop", RunService.Heartbeat, function(dt)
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

task.spawn(function()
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

		local targets = getTargets()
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

		task.wait(10)
	end
end)

-- Settings Tab
SettingsTab:Section({ Title = "Discord" })

SettingsTab:Button({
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
		notify("Discord", "Invite sent & copied: " .. link)
	end
})
