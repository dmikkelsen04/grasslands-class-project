-- Test-only observer. No client can award discoveries through this channel.
local Players = game:GetService("Players")
local remote = game.ReplicatedStorage:WaitForChild("GameplayTestReport")
local gui = Players.LocalPlayer.PlayerGui:WaitForChild("GrasslandsCollection")
while task.wait(0.25) do
	local rows = 0
	for _, row in gui.Index.Species:GetChildren() do
		if row:IsA("Frame") then
			rows += 1
		end
	end
	local ready = 0
	for _, model in workspace.Creatures:GetChildren() do
		if model:GetAttribute("AnimationReady") then
			ready += 1
		end
	end
	remote:FireServer({
		count = gui:GetAttribute("DiscoveryCount"),
		ready = gui:GetAttribute("CollectionReady"),
		rows = rows,
		animations = ready,
	})
end
