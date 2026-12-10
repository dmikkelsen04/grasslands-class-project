local fs = require("@lune/fs")
local R = require("@lune/roblox")
local place = R.deserializePlace(fs.readFile("build/grasslands.rbxlx"))
local remote = R.Instance.new("RemoteEvent")
remote.Name = "GameplayTestReport"
remote.Parent = place.ReplicatedStorage
local folder = R.Instance.new("Folder")
folder.Name = "UnitTest"
folder.Parent = place.ServerStorage
local cases = R.Instance.new("Folder")
cases.Name = "Cases"
cases.Parent = folder
local runner = R.Instance.new("ModuleScript")
runner.Name = "RunUnitTest"
runner.Source = fs.readFile("tests/RunUnitTest.luau")
runner.Parent = folder
for _, name in { "CatchRules", "CollectionRecord", "CollectionProfiles" } do
	local case = R.Instance.new("ModuleScript")
	case.Name = name .. "_Test"
	case.Source = fs.readFile("tests/cases/" .. name .. "_Test.luau")
	case.Parent = cases
end
local manual = R.Instance.new("Script")
manual.Name = "UnitTestRunner"
manual.Disabled = true
manual.Source = "require(game.ServerStorage.UnitTest.RunUnitTest)()"
manual.Parent = place.ServerScriptService
for _, side in { "server", "client" } do
	local script = R.Instance.new(if side == "server" then "Script" else "LocalScript")
	script.Name = "GameplayIntegrationTest"
	script.Source = fs.readFile("tests/gameplay.studio." .. side .. ".luau")
	script.Parent = if side == "server"
		then place.ServerScriptService
		else place.StarterPlayer.StarterPlayerScripts
end
fs.writeFile("build/grasslands-gameplay-test.rbxl", R.serializePlace(place))
print("Built dedicated gameplay test place; release is unchanged")
