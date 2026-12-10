--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Catalog = require(ReplicatedStorage.Shared.CreatureCatalog)
local Record = require(ReplicatedStorage.Shared.CollectionRecord)
local Rules = require(ReplicatedStorage.Shared.CatchRules)
local Profiles = require(script.Parent.CollectionProfiles)
local SessionStore = require(script.Parent.SessionStore)
local Settings = require(script.Parent.GameplaySettings)
local Creatures = require(script.Parent.CreatureService)
local Service = { profiles = {}, loading = {}, cooldowns = {}, requests = {}, connections = {} }

function Service:Send(player, message)
	if player.Parent ~= Players then
		return
	end
	local profile = self.profiles[player]
	self.remote:FireClient(player, {
		ready = profile ~= nil and profile.ready,
		discoveries = if profile and profile.ready
			then table.clone(profile.data.discoveries)
			else {},
		status = if profile then profile.status else "Loading...",
		mode = self.mode,
		message = message,
	})
end

function Service:Load(player)
	if
		self.loading[player]
		or self.closing
		or (self.profiles[player] and self.profiles[player].ready)
	then
		return
	end
	self.loading[player] = true
	local profile = self.repository:Load(player.UserId)
	self.loading[player] = nil
	if player.Parent == Players and not self.closing then
		self.profiles[player] = profile
		self:Send(player)
	end
end

function Service:Save(player)
	local profile = self.profiles[player]
	if not profile or profile.saving then
		return
	end
	local ok = self.repository:Save(profile)
	self:Send(player)
	if not ok and profile.ready then
		warn("Collection save failed; discoveries retained for retry", player.UserId)
	end
end

function Service:AttemptCatch(player, model)
	local profile = self.profiles[player]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local live = typeof(model) == "Instance" and table.find(Creatures:GetCreatures(), model) ~= nil
	local id = if live then model:GetAttribute("SpeciesId") else nil
	local attachment = if live and model.PrimaryPart
		then model.PrimaryPart:FindFirstChild("CatchPoint")
		else nil
	local position = if attachment then attachment.WorldPosition else nil
	local distance = if root and position then (root.Position - position).Magnitude else math.huge
	local visible = false
	if root and position then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { workspace.Grasslands }
		params.RespectCanCollide = true
		visible = workspace:Raycast(root.Position, position - root.Position, params) == nil
	end
	local ok, message = Rules.validate({
		ready = not self.closing and profile ~= nil and profile.ready,
		alive = player.Parent == Players and humanoid ~= nil and humanoid.Health > 0,
		live = live,
		known = id ~= nil and Catalog.ById[id] ~= nil,
		now = os.clock(),
		nextCatch = self.cooldowns[player] or 0,
		distance = distance,
		range = Settings.CatchRange,
		visible = visible,
	})
	if ok then
		-- No yielding from validation through claim and award: one winner per live rig.
		if Creatures:Despawn(model) then
			self.cooldowns[player] = os.clock() + Settings.CatchCooldown
			local awarded, isNew = self.repository:Award(profile, id)
			assert(awarded, "Validated collection must accept registered species")
			message = if isNew
				then "Discovered " .. Catalog.ById[id].DisplayName .. "!"
				else Catalog.ById[id].DisplayName .. " is already in your index."
		else
			ok, message = false, "Someone already caught that creature."
		end
	end
	self:Send(player, message)
	return ok, message
end

function Service:AddPrompt(model)
	if not model.PrimaryPart or model.PrimaryPart:FindFirstChild("CatchPoint") then
		return
	end
	local point = Instance.new("Attachment")
	point.Name = "CatchPoint"
	point.Position = Vector3.new(0, 3 - model:GetAttribute("ImportGroundOffset"), 0)
	point.Parent = model.PrimaryPart
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "CatchCreature"
	prompt.ActionText = "Catch"
	prompt.ObjectText = model:GetAttribute("DisplayName")
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = Settings.CatchRange
	prompt.RequiresLineOfSight = false -- Server checks the map; the creature cannot occlude its own prompt.
	prompt.ClickablePrompt = true
	prompt.Exclusivity = Enum.ProximityPromptExclusivity.OneGlobally
	prompt.Parent = point
end

function Service:Start()
	if self.remote then
		return
	end
	self.closing = false
	local studioCloud = RunService:IsStudio()
		and workspace:GetAttribute("UseStudioDataStore") == true
	local demo = RunService:IsStudio() and (game.GameId == 0 or not studioCloud)
	local store
	if demo then
		self.mode = "Local demo - progress lasts only this server session"
		store = SessionStore.new()
	else
		local name = if RunService:IsStudio() then Settings.StudioStore else Settings.LiveStore
		self.mode = if RunService:IsStudio() then "Development cloud save" else "Cloud save"
		store = game:GetService("DataStoreService"):GetDataStore(name)
	end
	self.repository = Profiles.new(store, Record, Catalog.ById, task.wait)
	self.remote = Instance.new("RemoteEvent")
	self.remote.Name = "CollectionState"
	self.remote.Parent = ReplicatedStorage
	local function connect(signal, callback)
		table.insert(self.connections, signal:Connect(callback))
	end
	connect(Players.PlayerAdded, function(player)
		task.spawn(function()
			self:Load(player)
		end)
	end)
	connect(Players.PlayerRemoving, function(player)
		local profile = self.profiles[player]
		if profile then
			while profile.saving do
				task.wait(0.1)
			end
			if not self.repository:Save(profile) and profile.ready then
				warn("Final collection save failed after retries", player.UserId)
			end
		end
		self.profiles[player], self.cooldowns[player], self.requests[player] = nil, nil, nil
	end)
	connect(self.remote.OnServerEvent, function(player, action)
		local now = os.clock()
		local limits = self.requests[player] or {}
		self.requests[player] = limits
		if action ~= "Sync" and action ~= "RetryLoad" and action ~= "Save" then
			return
		end
		if now < (limits[action] or 0) then
			return
		end
		limits[action] = now + (if action == "Sync" then 1 else 10)
		if action == "RetryLoad" then
			self:Load(player)
		elseif action == "Save" then
			self:Save(player)
		else
			self:Send(player)
		end
	end)
	connect(Creatures.folder.ChildAdded, function(model)
		self:AddPrompt(model)
	end)
	connect(ProximityPromptService.PromptTriggered, function(prompt, player)
		if prompt.Name ~= "CatchCreature" or not prompt.Parent then
			return
		end
		local part = prompt.Parent.Parent
		local model = part and part.Parent
		if model and model.Parent == Creatures.folder and model.PrimaryPart == part then
			self:AttemptCatch(player, model)
		end
	end)
	for _, model in Creatures:GetCreatures() do
		self:AddPrompt(model)
	end
	for _, player in Players:GetPlayers() do
		task.spawn(function()
			self:Load(player)
		end)
	end
	task.spawn(function()
		while not self.closing do
			task.wait(Settings.AutosaveSeconds)
			if self.closing then
				break
			end
			for player in self.profiles do
				task.spawn(function()
					self:Save(player)
				end)
			end
		end
	end)
end

function Service:Stop()
	self.closing = true
	for _, connection in self.connections do
		connection:Disconnect()
	end
	table.clear(self.connections)
	local pending = 0
	for _, profile in self.profiles do
		pending += 1
		task.spawn(function()
			while profile.saving do
				task.wait(0.1)
			end
			self.repository:Save(profile)
			pending -= 1
		end)
	end
	local deadline = os.clock() + 25
	while pending > 0 and os.clock() < deadline do
		task.wait(0.1)
	end
	if pending > 0 then
		warn("Shutdown save deadline reached", pending)
	end
end

return Service
