--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalog = require(ReplicatedStorage.Shared.CreatureCatalog)
local remote = ReplicatedStorage:WaitForChild("CollectionState")
local gui = Instance.new("ScreenGui")
gui.Name = "GrasslandsCollection"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.ClipToDeviceSafeArea = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local sheet = Instance.new("StyleSheet")
sheet.Name = "FieldGuideStyle"
sheet.Parent = gui
local function rule(selector, properties)
	local item = Instance.new("StyleRule")
	item.Selector = selector
	item:SetProperties(properties)
	item.Parent = sheet
end
rule("TextLabel", {
	Font = Enum.Font.Gotham,
	TextSize = 15,
	TextColor3 = Color3.fromHex("F5F0DB"),
	BackgroundTransparency = 1,
})
rule("TextButton", {
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = Color3.fromHex("F5F0DB"),
	BackgroundColor3 = Color3.fromHex("496F3C"),
	BorderSizePixel = 0,
	AutoButtonColor = true,
})
rule("Frame", { BackgroundColor3 = Color3.fromHex("203328"), BorderSizePixel = 0 })
rule(".Entry", { BackgroundColor3 = Color3.fromHex("304439") })
rule(".Discovered", { BackgroundColor3 = Color3.fromHex("48653B") })
rule(".Muted", { TextColor3 = Color3.fromHex("BDCCAE"), TextSize = 13 })
local link = Instance.new("StyleLink")
link.StyleSheet = sheet
link.Parent = gui

local function make(className, name, parent, properties)
	local item = Instance.new(className)
	item.Name = name
	for key, value in properties do
		item[key] = value
	end
	item.Parent = parent
	return item
end
local function round(parent)
	make("UICorner", "Corners", parent, { CornerRadius = UDim.new(0, 10) })
end
local toggle = make("TextButton", "OpenIndex", gui, {
	Position = UDim2.fromOffset(14, 12),
	Size = UDim2.fromOffset(210, 44),
	Text = "Field guide   0 / 8",
})
round(toggle)
local notification = make("TextLabel", "Feedback", gui, {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 66),
	Size = UDim2.new(0.9, 0, 0, 48),
	Text = "Explore the meadow. Approach a creature and use Catch.",
	TextWrapped = true,
	TextStrokeTransparency = 0.35,
	TextStrokeColor3 = Color3.new(0, 0, 0),
})
local panel = make("Frame", "Index", gui, {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 14, 0.5, 20),
	Size = UDim2.new(0.9, -28, 0.76, 0),
	Visible = false,
})
round(panel)
make("UISizeConstraint", "MaximumSize", panel, { MaxSize = Vector2.new(410, 580) })
make("TextLabel", "Title", panel, {
	Position = UDim2.fromOffset(16, 8),
	Size = UDim2.new(1, -76, 0, 36),
	Text = "GRASSLANDS FIELD GUIDE",
	TextXAlignment = Enum.TextXAlignment.Left,
	TextSize = 17,
})
local close = make("TextButton", "Close", panel, {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -8, 0, 6),
	Size = UDim2.fromOffset(44, 40),
	Text = "X",
})
round(close)
local list = make("ScrollingFrame", "Species", panel, {
	Position = UDim2.fromOffset(12, 52),
	Size = UDim2.new(1, -24, 1, -158),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 6,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ScrollingDirection = Enum.ScrollingDirection.Y,
})
make(
	"UIListLayout",
	"Rows",
	list,
	{ Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }
)
local rows = {}
for i, entry in Catalog.Species do
	local row = make("Frame", entry.Id, list, { Size = UDim2.new(1, -10, 0, 54), LayoutOrder = i })
	row:AddTag("Entry")
	round(row)
	make("TextLabel", "SpeciesName", row, {
		Position = UDim2.fromOffset(12, 4),
		Size = UDim2.new(1, -24, 0, 24),
		Text = entry.DisplayName,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local status = make("TextLabel", "Discovery", row, {
		Position = UDim2.fromOffset(12, 28),
		Size = UDim2.new(1, -24, 0, 20),
		Text = "Not discovered",
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	status:AddTag("Muted")
	rows[entry.Id] = { frame = row, status = status }
end
local status = make("TextLabel", "SaveStatus", panel, {
	Position = UDim2.new(0, 12, 1, -100),
	Size = UDim2.new(1, -24, 0, 26),
	Text = "Loading...",
	TextWrapped = true,
})
local mode = make("TextLabel", "SaveMode", panel, {
	Position = UDim2.new(0, 12, 1, -74),
	Size = UDim2.new(1, -24, 0, 26),
	Text = "",
	TextWrapped = true,
})
mode:AddTag("Muted")
local save = make("TextButton", "SaveOrRetry", panel, {
	Position = UDim2.new(0, 12, 1, -46),
	Size = UDim2.new(1, -24, 0, 38),
	Text = "Save discoveries",
})
round(save)
local ready = false
local version = 0
panel:GetPropertyChangedSignal("Visible"):Connect(function()
	notification.Visible = not panel.Visible
end)
toggle.Activated:Connect(function()
	panel.Visible = not panel.Visible
end)
close.Activated:Connect(function()
	panel.Visible = false
end)
save.Activated:Connect(function()
	remote:FireServer(if ready then "Save" else "RetryLoad")
end)
remote.OnClientEvent:Connect(function(state)
	ready = state.ready
	local count = 0
	for id, row in rows do
		local found = state.discoveries[id] == true
		row.status.Text = if found then "DISCOVERED" else "Not discovered"
		if found then
			count += 1
			row.frame:AddTag("Discovered")
		else
			row.frame:RemoveTag("Discovered")
		end
	end
	toggle.Text = string.format("Field guide   %d / 8", count)
	gui:SetAttribute("DiscoveryCount", count)
	gui:SetAttribute("CollectionReady", ready)
	status.Text = if ready and string.find(state.mode, "Local demo", 1, true)
		then "Session collection ready"
		else state.status
	mode.Text = state.mode
	save.Text = if ready then "Save discoveries" else "Retry loading"
	if state.message then
		status.Text = state.message
		version += 1
		local current = version
		notification.Text = state.message
		task.delay(5, function()
			if current == version then
				notification.Text =
					"Approach a creature and use Catch. Open the field guide to see discoveries."
			end
		end)
	end
end)
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
-- Listener is attached first so the initial snapshot cannot be missed.
remote:FireServer("Sync")
