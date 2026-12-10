return function(t)
	local Rules = t.modules.CatchRules
	local function context()
		return {
			ready = true,
			alive = true,
			live = true,
			known = true,
			now = 10,
			nextCatch = 9,
			distance = 18,
			range = 18,
			visible = true,
		}
	end
	-- Valid boundary-distance catches are allowed.
	t.test("allows a live target at the range boundary", function()
		t.expect.truthy(Rules.validate(context()))
	end)
	for _, field in { "ready", "alive", "live", "known", "visible" } do
		-- Each missing server precondition independently rejects a catch.
		t.test("rejects missing " .. field, function()
			local input = context()
			input[field] = false
			t.expect.falsy(Rules.validate(input))
		end)
	end
	-- A request before the cooldown expires must fail.
	t.test("rejects cooldown", function()
		local input = context()
		input.nextCatch = 11
		t.expect.falsy(Rules.validate(input))
	end)
	-- Cooldown ends exactly at the server deadline.
	t.test("allows exact cooldown deadline", function()
		local input = context()
		input.nextCatch = 10
		t.expect.truthy(Rules.validate(input))
	end)
	for _, distance in { 18.01, math.huge, -1, 0 / 0 } do
		-- Invalid numeric distances cannot bypass the range limit.
		t.test("rejects invalid distance " .. tostring(distance), function()
			local input = context()
			input.distance = distance
			t.expect.falsy(Rules.validate(input))
		end)
	end
end
