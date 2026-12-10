-- Dedicated integration build only. Never included in the release place.
local Players = game:GetService("Players")
local Service = require(game.ServerScriptService.Server.GameplayService)
local Creatures = require(game.ServerScriptService.Server.CreatureService)
local Record = require(game.ReplicatedStorage.Shared.CollectionRecord)
local reports, checks = {}, {}
game.ReplicatedStorage.GameplayTestReport.OnServerEvent:Connect(function(player, value)
	reports[player.UserId] = value
end)
local function waitFor(predicate, label, seconds)
	local deadline = os.clock() + (seconds or 15)
	repeat
		if predicate() then
			return
		end
		task.wait(0.1)
	until os.clock() > deadline
	error("Timed out: " .. label)
end
local ok, result = pcall(function()
	waitFor(function()
		return #Players:GetPlayers() == 2
	end, "two clients", 45)
	local a, b = table.unpack(Players:GetPlayers())
	waitFor(function()
		return Service.profiles[a]
			and Service.profiles[a].ready
			and Service.profiles[b]
			and Service.profiles[b].ready
			and a.Character
			and b.Character
	end, "profiles and characters")
	waitFor(function()
		return reports[a.UserId]
			and reports[b.UserId]
			and reports[a.UserId].animations == 8
			and reports[b.UserId].animations == 8
	end, "eight animated creatures on both clients")
	local units = require(game.ServerStorage.UnitTest.RunUnitTest)()
	assert(units.failed == 0 and units.run >= 28, "Unit test failures")
	checks.unitTests = units
	assert(#Creatures:GetCreatures() == 8, "Incorrect shared population")
	-- Freeze roaming during deterministic catch geometry checks only.
	local function freeze(model)
		for _, slot in Creatures.slots do
			if slot.model == model then
				slot.target = nil
				slot.nextAction = math.huge
			end
		end
	end
	local model = workspace.Creatures.Chicken
	freeze(model)
	local function near(player, target)
		player.Character:PivotTo(
			CFrame.new(target.PrimaryPart.CatchPoint.WorldPosition + Vector3.new(0, 0, 6))
		)
	end
	a.Character:PivotTo(CFrame.new(-15, 4, -47))
	assert(not Service:AttemptCatch(a, model), "Far catch accepted")
	assert(not Service:AttemptCatch(a, workspace.Grasslands), "Non-creature accepted")
	near(a, model)
	local pos = model.PrimaryPart.CatchPoint.WorldPosition
	local wall = Instance.new("Part")
	wall.Anchored = true
	wall.Size = Vector3.new(12, 12, 1)
	wall.Position = pos + Vector3.new(0, 0, 3)
	wall.Parent = workspace.Grasslands
	assert(not Service:AttemptCatch(a, model), "Catch through wall accepted")
	wall:Destroy()
	near(b, model)
	-- Both calls occur without a yield: only the first player receives a discovery.
	assert(Service:AttemptCatch(a, model), "Valid catch rejected")
	assert(not Service:AttemptCatch(b, model), "Same creature rewarded twice")
	assert(
		Record.count(Service.profiles[a].data) == 1 and Record.count(Service.profiles[b].data) == 0,
		"Player isolation broken"
	)
	checks.contention = "one winner; other collection unchanged"
	local other = workspace.Creatures.WaddleDuck
	freeze(other)
	near(a, other)
	assert(not Service:AttemptCatch(a, other), "Cooldown bypass accepted")
	waitFor(function()
		return reports[a.UserId].count == 1
			and reports[b.UserId].count == 0
			and reports[a.UserId].rows == 8
			and reports[b.UserId].rows == 8
	end, "private client index updates")
	checks.clientIsolation = "eight rows each; catching player 1, other player 0"
	waitFor(function()
		return workspace.Creatures:FindFirstChild("Chicken") ~= nil
	end, "respawn")
	local replacement = workspace.Creatures.Chicken
	freeze(replacement)
	near(a, replacement)
	assert(Service:AttemptCatch(a, replacement), "Repeated species catch rejected")
	assert(Record.count(Service.profiles[a].data) == 1, "Duplicate species added")
	Service:Save(a)
	local loaded = Service.repository:Load(a.UserId)
	assert(loaded.ready and loaded.data.discoveries.Chicken, "Session store reload lost discovery")
	checks.persistence =
		"save and fresh profile reload passed in explicitly isolated session store; not a cloud rejoin"
	local health = b.Character:FindFirstChildOfClass("Humanoid")
	near(b, other)
	health.Health = 0
	assert(not Service:AttemptCatch(b, other), "Dead player caught creature")
	checks.validation =
		"invalid target, distance, wall, cooldown, dead player, duplicate species, respawn passed"
	return { checks = checks, clients = reports, players = 2 }
end)
local report = { ok = ok, result = result, checks = checks }
print("GAMEPLAY_TEST_RESULT " .. game.HttpService:JSONEncode(report))
game:GetService("StudioTestService"):EndTest(report)
