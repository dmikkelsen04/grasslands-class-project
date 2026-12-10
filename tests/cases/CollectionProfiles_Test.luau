return function(t)
	local Profiles, Record = t.modules.CollectionProfiles, t.modules.CollectionRecord
	local known = { Chicken = true, WaddleDuck = true }
	local function fixture()
		local store = { data = {}, writes = 0, reads = 0, failRead = false, failWrite = false }
		function store:GetAsync(key)
			self.reads += 1
			if self.failRead then
				error("network unavailable")
			end
			return self.data[key]
		end
		function store:UpdateAsync(key, transform)
			self.writes += 1
			if self.failWrite then
				error("write unavailable")
			end
			local value, userIds = transform(self.data[key])
			if value ~= nil then
				self.data[key] = value
			end
			self.userIds = userIds
			if self.duringWrite then
				self.duringWrite()
			end
			return value
		end
		local repository = Profiles.new(store, Record, known, function() end)
		return repository, store
	end
	-- A failed load must never lead to replacing existing cloud progress.
	t.test("failed load blocks catches and all saves", function()
		local repository, store = fixture()
		store.data.User_1 = { version = 1, discoveries = { Chicken = true } }
		store.failRead = true
		local profile = repository:Load(1)
		t.expect.falsy(repository:Award(profile, "WaddleDuck"))
		t.expect.falsy(repository:Save(profile))
		t.expect.equal(store.writes, 0)
		t.expect.equal(store.reads, 3)
	end)
	-- Save formats the current client cannot understand must remain untouched.
	t.test("unsupported record blocks saving", function()
		local repository, store = fixture()
		store.data.User_1 = { version = 99 }
		local profile = repository:Load(1)
		t.expect.falsy(repository:Save(profile))
		t.expect.equal(store.writes, 0)
	end)
	-- Discoveries belong only to the catching player.
	t.test("awards stay private and duplicates do not grow the collection", function()
		local repository = fixture()
		local a, b = repository:Load(1), repository:Load(2)
		local accepted, fresh = repository:Award(a, "Chicken")
		t.expect.truthy(accepted and fresh)
		local again, newAgain = repository:Award(a, "Chicken")
		t.expect.truthy(again)
		t.expect.falsy(newAgain)
		t.expect.equal(Record.count(a.data), 1)
		t.expect.equal(Record.count(b.data), 0)
	end)
	-- Unknown species cannot enter a valid record.
	t.test("rejects unknown species awards", function()
		local repository = fixture()
		t.expect.falsy(repository:Award(repository:Load(1), "Dragon"))
	end)
	-- A fresh profile instance restores the serialized saved discovery.
	t.test("save and rejoin restore progress under a numeric user key", function()
		local repository, store = fixture()
		local first = repository:Load(42)
		repository:Award(first, "Chicken")
		t.expect.truthy(repository:Save(first))
		local rejoined = repository:Load(42)
		t.expect.truthy(rejoined.data.discoveries.Chicken)
		t.expect.equal(store.data.User_42.version, 1)
		t.expect.deepEqual(store.userIds, { 42 })
	end)
	-- UpdateAsync must union concurrent sessions instead of last-writer overwrite.
	t.test("stale session save preserves discoveries from another session", function()
		local repository = fixture()
		local a, b = repository:Load(1), repository:Load(1)
		repository:Award(a, "Chicken")
		repository:Award(b, "WaddleDuck")
		repository:Save(a)
		repository:Save(b)
		t.expect.equal(Record.count(repository:Load(1).data), 2)
	end)
	-- Failed writes keep dirty progress for a later retry.
	t.test("save failure keeps discoveries until retry succeeds", function()
		local repository, store = fixture()
		local profile = repository:Load(1)
		repository:Award(profile, "Chicken")
		store.failWrite = true
		t.expect.falsy(repository:Save(profile))
		t.expect.equal(store.writes, 3)
		t.expect.truthy(profile.data.discoveries.Chicken)
		store.failWrite = false
		t.expect.truthy(repository:Save(profile))
		t.expect.truthy(repository:Load(1).data.discoveries.Chicken)
	end)
	-- An incompatible concurrent record cancels the transform without destruction.
	t.test("cancels writes when cloud schema changes after load", function()
		local repository, store = fixture()
		local profile = repository:Load(1)
		repository:Award(profile, "Chicken")
		store.data.User_1 = { version = 2 }
		t.expect.falsy(repository:Save(profile))
		t.expect.equal(store.data.User_1.version, 2)
	end)
	-- Discoveries earned during a yielding write remain dirty and survive a second save.
	t.test("retains awards arriving during an in-flight save", function()
		local repository, store = fixture()
		local profile = repository:Load(1)
		repository:Award(profile, "Chicken")
		store.duringWrite = function()
			repository:Award(profile, "WaddleDuck")
		end
		repository:Save(profile)
		store.duringWrite = nil
		t.expect.equal(profile.status, "Unsaved discoveries")
		repository:Save(profile)
		t.expect.equal(Record.count(repository:Load(1).data), 2)
	end)
end
