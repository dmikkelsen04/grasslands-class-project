-- Dependency-free Lune runner for the same case modules used by Studio's harness.
local modules = {
	CatchRules = require("../src/shared/CatchRules"),
	CollectionRecord = require("../src/shared/CollectionRecord"),
	CollectionProfiles = require("../src/server/CollectionProfiles"),
}
local expect = {}
function expect.equal(actual, expected)
	assert(
		actual == expected,
		string.format("expected %s, got %s", tostring(expected), tostring(actual))
	)
end
function expect.truthy(value)
	assert(value, "expected truthy")
end
function expect.falsy(value)
	assert(not value, "expected falsy")
end
function expect.deepEqual(a, b)
	if type(a) ~= "table" or type(b) ~= "table" then
		expect.equal(a, b)
		return
	end
	for k, v in a do
		expect.deepEqual(v, b[k])
	end
	for k in b do
		assert(a[k] ~= nil, "missing key " .. tostring(k))
	end
end
local results = { run = 0, passed = 0, failed = 0 }
local t = { expect = expect, modules = modules }
function t.test(name, fn)
	results.run += 1
	local ok, err = pcall(fn)
	if ok then
		results.passed += 1
		print("PASS " .. name)
	else
		results.failed += 1
		warn("FAIL " .. name .. ": " .. tostring(err))
	end
end
for _, cases in
	{
		require("./cases/CatchRules_Test"),
		require("./cases/CollectionRecord_Test"),
		require("./cases/CollectionProfiles_Test"),
	}
do
	cases(t)
end
print(string.format("%d tests: %d passed, %d failed", results.run, results.passed, results.failed))
assert(results.failed == 0, "Gameplay unit tests failed")
