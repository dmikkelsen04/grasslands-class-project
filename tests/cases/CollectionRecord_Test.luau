return function(t)
	local Record = t.modules.CollectionRecord
	local known = { Chicken = true, WaddleDuck = true }
	-- New players receive an empty versioned record.
	t.test("decodes a missing record as a new collection", function()
		t.expect.deepEqual(Record.decode(nil, known), { version = 1, discoveries = {} })
	end)
	-- Loading must not expose the stored table to accidental mutations.
	t.test("returns an independent copy", function()
		local original = { version = 1, discoveries = { Chicken = true } }
		local copy = Record.decode(original, known)
		copy.discoveries.Chicken = nil
		t.expect.truthy(original.discoveries.Chicken)
	end)
	for label, raw in
		{
			future = { version = 2, discoveries = {} },
			malformed = "broken",
			invalidValue = { version = 1, discoveries = { Chicken = 2 } },
			unknownSpecies = { version = 1, discoveries = { Dragon = true } },
		}
	do
		-- Unsupported saves must fail closed rather than become empty collections.
		t.test("rejects " .. label .. " data", function()
			t.expect.equal(Record.decode(raw, known), nil)
		end)
	end
	-- Repeated discoveries remain one entry, including merging overlapping saves.
	t.test("merge preserves both records without duplicate species", function()
		local a = { version = 1, discoveries = { Chicken = true } }
		local b = { version = 1, discoveries = { Chicken = true, WaddleDuck = true } }
		t.expect.equal(Record.count(Record.merge(a, b)), 2)
		t.expect.equal(Record.count(a), 1)
	end)
end
