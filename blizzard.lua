-- Total Roblox Drama - Combined Vote Logger, Statue ESP & Bag ESP GUI
-- Votes: workspace.Chart.ChartGui.Store.Players.<Username>.Votes.<1..13>.Value (voter from .char)
-- Statue ESP: workspace.MainMap > [any descendant] > StatueScript
-- Bag ESP: workspace.MainMap > [any descendant] matching "BagScript" or "bag"
-- Avatar tab: build any look from catalog items (client side only)

-- Set this to false to take the Christmas decorations down after the holidays
local CHRISTMAS = true

-- The intro. Players can turn it on or off in Settings; INTRO is what they get before
-- they pick. INTRO_MUSIC is any public Roblox audio ID (this one is
-- "Carol Of The Bells (Epic) - Instrumental" by APM Music).
local INTRO = true
local INTRO_MUSIC = "9044550908"

-- Where shared outfits are sent. You can switch to your own ntfy server if this gets popular.
local SHARE_SERVER = "https://ntfy.sh"

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local function getGuiParent()
	local ok, parent = pcall(function()
		return gethui and gethui()
	end)
	if ok and parent then
		return parent
	end
	return CoreGui
end

local guiParent = getGuiParent()

-- Clean up previous instances
for _, name in ipairs({ "TRDVoteLoggerGui", "TRDStatueTracerGui", "TRDStatueHighlightGui", "TRDStatueESPGui", "TRDCombinedGui", "TRDIntroGui" }) do
	local old = guiParent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

for _, name in ipairs({ "TRDStatueHighlight", "TRDBagHighlight" }) do
	local old = Workspace:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

-- Build Combined GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TRDCombinedGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = guiParent

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 440, 0, 318)
MainFrame.Position = UDim2.new(0.5, -220, 0.22, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(65, 70, 85)
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

-- Top Bar (Drag Handle)
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 38)
TopBar.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 8)
TopCorner.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -120, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Blizzard"
TitleLabel.TextColor3 = Color3.fromRGB(240, 244, 255)
TitleLabel.TextSize = 14
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local ClearBtn = Instance.new("TextButton")
ClearBtn.Size = UDim2.new(0, 54, 0, 24)
ClearBtn.Position = UDim2.new(1, -96, 0.5, -12)
ClearBtn.BackgroundColor3 = Color3.fromRGB(58, 63, 78)
ClearBtn.Text = "Clear"
ClearBtn.TextColor3 = Color3.fromRGB(230, 235, 245)
ClearBtn.TextSize = 12
ClearBtn.Font = Enum.Font.GothamMedium
ClearBtn.Parent = TopBar

local ClearCorner = Instance.new("UICorner")
ClearCorner.CornerRadius = UDim.new(0, 5)
ClearCorner.Parent = ClearBtn

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 28, 0, 24)
MinimizeBtn.Position = UDim2.new(1, -36, 0.5, -12)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(72, 79, 98)
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.TextSize = 16
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.Parent = TopBar

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 5)
MinCorner.Parent = MinimizeBtn

-- Content Container (hidden on minimize)
local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, 0, 1, -38)
ContentFrame.Position = UDim2.new(0, 0, 0, 38)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

-- Footer
local FooterLabel = Instance.new("TextLabel")
FooterLabel.Size = UDim2.new(1, -16, 0, 16)
FooterLabel.Position = UDim2.new(0, 8, 1, -18)
FooterLabel.BackgroundTransparency = 1
FooterLabel.Text = "TikTok: gregstrd"
FooterLabel.TextColor3 = Color3.fromRGB(140, 148, 170)
FooterLabel.TextSize = 11
FooterLabel.Font = Enum.Font.Gotham
FooterLabel.Parent = ContentFrame

-- Tabs
local function addCorner(object, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = object
end

local function makeTabButton(text, position)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1 / 7, -6, 0, 28)
	button.Position = position
	button.BorderSizePixel = 0
	button.Text = text
	button.TextSize = 13
	button.Font = Enum.Font.GothamBold
	button.Parent = ContentFrame
	addCorner(button, 6)
	return button
end

local function makePage()
	local page = Instance.new("Frame")
	page.Size = UDim2.new(1, 0, 1, -62)
	page.Position = UDim2.new(0, 0, 0, 44)
	page.BackgroundTransparency = 1
	page.Parent = ContentFrame
	return page
end

local MainTabBtn = makeTabButton("Main", UDim2.new(0, 6, 0, 8))
local TeamersTabBtn = makeTabButton("Teamers", UDim2.new(1 / 7, 5, 0, 8))
local SkinsTabBtn = makeTabButton("Skins", UDim2.new(2 / 7, 4, 0, 8))
local AvatarTabBtn = makeTabButton("Avatar", UDim2.new(3 / 7, 3, 0, 8))
local NameTabBtn = makeTabButton("Name", UDim2.new(4 / 7, 2, 0, 8))
local LogsTabBtn = makeTabButton("Logs", UDim2.new(5 / 7, 1, 0, 8))
local SettingsTabBtn = makeTabButton("Settings", UDim2.new(6 / 7, 0, 0, 8))
for _, tab in ipairs({ MainTabBtn, TeamersTabBtn, SkinsTabBtn, AvatarTabBtn, NameTabBtn, LogsTabBtn, SettingsTabBtn }) do
	tab.TextSize = 11
end
local MainPage = makePage()
local LogsPage = makePage()
local TeamersPage = makePage()
local SkinsPage = makePage()
local AvatarPage = makePage()
local NamePage = makePage()
local SettingsPage = makePage()

local unreadVotes = 0

local function showTab(name)
	local onLogs = name == "Logs"
	MainPage.Visible = name == "Main"
	TeamersPage.Visible = name == "Teamers"
	SkinsPage.Visible = name == "Skins"
	AvatarPage.Visible = name == "Avatar"
	NamePage.Visible = name == "Name"
	SettingsPage.Visible = name == "Settings"
	LogsPage.Visible = onLogs
	ClearBtn.Visible = onLogs

	for button, active in pairs({ [MainTabBtn] = name == "Main", [TeamersTabBtn] = name == "Teamers", [SkinsTabBtn] = name == "Skins", [AvatarTabBtn] = name == "Avatar", [NameTabBtn] = name == "Name", [SettingsTabBtn] = name == "Settings", [LogsTabBtn] = onLogs }) do
		button.BackgroundColor3 = active and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(34, 38, 48)
		button.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 158, 178)
	end

	if onLogs then
		unreadVotes = 0
		LogsTabBtn.Text = "Logs"
	end
end

TeamersTabBtn.MouseButton1Click:Connect(function()
	showTab("Teamers")
end)
SkinsTabBtn.MouseButton1Click:Connect(function()
	showTab("Skins")
end)
AvatarTabBtn.MouseButton1Click:Connect(function()
	showTab("Avatar")
end)
NameTabBtn.MouseButton1Click:Connect(function()
	showTab("Name")
end)
SettingsTabBtn.MouseButton1Click:Connect(function()
	showTab("Settings")
end)
MainTabBtn.MouseButton1Click:Connect(function()
	showTab("Main")
end)
LogsTabBtn.MouseButton1Click:Connect(function()
	showTab("Logs")
end)
showTab("Main")

-- Controls Row (Statue & Bag ESP Toggles)
local ControlsBar = Instance.new("Frame")
ControlsBar.Size = UDim2.new(1, -16, 0, 36)
ControlsBar.Position = UDim2.new(0, 8, 0, 0)
ControlsBar.BackgroundTransparency = 1
ControlsBar.Parent = MainPage

local EspBtn = Instance.new("TextButton")
EspBtn.Name = "StatueESPBtn"
EspBtn.Size = UDim2.new(0.5, -4, 1, 0)
EspBtn.Position = UDim2.new(0, 0, 0, 0)
EspBtn.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
EspBtn.Text = "Statue ESP: OFF"
EspBtn.TextColor3 = Color3.fromRGB(240, 244, 255)
EspBtn.TextSize = 13
EspBtn.Font = Enum.Font.GothamBold
EspBtn.Parent = ControlsBar

local EspCorner = Instance.new("UICorner")
EspCorner.CornerRadius = UDim.new(0, 6)
EspCorner.Parent = EspBtn

local EspStroke = Instance.new("UIStroke")
EspStroke.Color = Color3.fromRGB(75, 83, 104)
EspStroke.Thickness = 1
EspStroke.Parent = EspBtn

local BagBtn = Instance.new("TextButton")
BagBtn.Name = "BagESPBtn"
BagBtn.Size = UDim2.new(0.5, -4, 1, 0)
BagBtn.Position = UDim2.new(0.5, 4, 0, 0)
BagBtn.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
BagBtn.Text = "Bag ESP: OFF"
BagBtn.TextColor3 = Color3.fromRGB(240, 244, 255)
BagBtn.TextSize = 13
BagBtn.Font = Enum.Font.GothamBold
BagBtn.Parent = ControlsBar

local BagCorner = Instance.new("UICorner")
BagCorner.CornerRadius = UDim.new(0, 6)
BagCorner.Parent = BagBtn

local BagStroke = Instance.new("UIStroke")
BagStroke.Color = Color3.fromRGB(75, 83, 104)
BagStroke.Thickness = 1
BagStroke.Parent = BagBtn

-- Auto Win Button
local WinBtn = Instance.new("TextButton")
WinBtn.Name = "AutoWinBtn"
WinBtn.Size = UDim2.new(1, -16, 0, 36)
WinBtn.Position = UDim2.new(0, 8, 0, 88)
WinBtn.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
WinBtn.Text = "Auto Win"
WinBtn.TextColor3 = Color3.fromRGB(240, 244, 255)
WinBtn.TextSize = 13
WinBtn.Font = Enum.Font.GothamBold
WinBtn.Parent = MainPage

local WinCorner = Instance.new("UICorner")
WinCorner.CornerRadius = UDim.new(0, 6)
WinCorner.Parent = WinBtn

local WinStroke = Instance.new("UIStroke")
WinStroke.Color = Color3.fromRGB(75, 83, 104)
WinStroke.Thickness = 1
WinStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
WinStroke.Parent = WinBtn

-- Bring Statue / Bring Bag Buttons
local function makeBringButton(text, position)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(0.5, -12, 0, 36)
	button.Position = position
	button.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
	button.Text = text
	button.TextColor3 = Color3.fromRGB(240, 244, 255)
	button.TextSize = 13
	button.Font = Enum.Font.GothamBold
	button.Parent = MainPage

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = button

	return button
end

local BringStatueBtn = makeBringButton("Bring Statue", UDim2.new(0, 8, 0, 44))
local BringBagBtn = makeBringButton("Bring Bag", UDim2.new(0.5, 4, 0, 44))

-- Shows the latest action on the Main tab
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -16, 0, 40)
StatusLabel.Position = UDim2.new(0, 8, 0, 134)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = ""
StatusLabel.TextWrapped = true
StatusLabel.TextSize = 12
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Parent = MainPage

-- Vote Log ScrollingFrame
local LogScroll = Instance.new("ScrollingFrame")
LogScroll.Name = "LogScroll"
LogScroll.Size = UDim2.new(1, -16, 1, -8)
LogScroll.Position = UDim2.new(0, 8, 0, 0)
LogScroll.BackgroundColor3 = Color3.fromRGB(18, 20, 25)
LogScroll.BorderSizePixel = 0
LogScroll.ScrollBarThickness = 5
LogScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
LogScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
LogScroll.Parent = LogsPage

local LogCorner = Instance.new("UICorner")
LogCorner.CornerRadius = UDim.new(0, 6)
LogCorner.Parent = LogScroll

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 4)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = LogScroll

local LogPad = Instance.new("UIPadding")
LogPad.PaddingTop = UDim.new(0, 6)
LogPad.PaddingBottom = UDim.new(0, 6)
LogPad.PaddingLeft = UDim.new(0, 8)
LogPad.PaddingRight = UDim.new(0, 8)
LogPad.Parent = LogScroll

-- Dragging Logic
do
	local dragging, dragInput, dragStart, startPos

	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = MainFrame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	TopBar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			MainFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- Minimize Logic
local minimized = false
local fullSize = MainFrame.Size
MinimizeBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	if minimized then
		ContentFrame.Visible = false
		MainFrame.Size = UDim2.new(fullSize.X.Scale, fullSize.X.Offset, 0, 38)
		MinimizeBtn.Text = "+"
	else
		MainFrame.Size = fullSize
		ContentFrame.Visible = true
		MinimizeBtn.Text = "-"
	end
end)

-- Logging Helper
local logCount = 0
local lastLoggedKey = {}

local function addLog(text, color)
	logCount += 1
	local entry = Instance.new("TextLabel")
	entry.Size = UDim2.new(1, -4, 0, 0)
	entry.AutomaticSize = Enum.AutomaticSize.Y
	entry.BackgroundTransparency = 1
	entry.TextWrapped = true
	entry.TextXAlignment = Enum.TextXAlignment.Left
	entry.TextSize = 12
	entry.Font = Enum.Font.Gotham
	entry.TextColor3 = color or Color3.fromRGB(220, 225, 235)
	entry.LayoutOrder = logCount
	entry.Text = text
	entry.Parent = LogScroll

	StatusLabel.Text = text
	StatusLabel.TextColor3 = entry.TextColor3

	task.defer(function()
		LogScroll.CanvasPosition = Vector2.new(0, math.max(0, LogScroll.AbsoluteCanvasSize.Y))
	end)
end

local function escapeRich(text)
	return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function addVote(roundName, voter, target)
	logCount += 1

	local card = Instance.new("Frame")
	card.Name = "VoteCard"
	card.Size = UDim2.new(1, -4, 0, 36)
	card.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
	card.BorderSizePixel = 0
	card.LayoutOrder = logCount
	card.Parent = LogScroll
	addCorner(card, 8)

	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.new(0, 38, 0, 24)
	badge.Position = UDim2.new(0, 6, 0.5, -12)
	badge.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
	badge.BorderSizePixel = 0
	badge.Text = "R" .. roundName
	badge.TextColor3 = Color3.fromRGB(255, 255, 255)
	badge.TextSize = 12
	badge.Font = Enum.Font.GothamBold
	badge.Parent = card
	addCorner(badge, 6)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -60, 1, 0)
	label.Position = UDim2.new(0, 52, 0, 0)
	label.BackgroundTransparency = 1
	label.RichText = true
	label.Text = string.format(
		'<b>%s</b>  <font color="#8C94AA">voted</font>  <font color="#FF7B7B"><b>%s</b></font>',
		escapeRich(voter),
		escapeRich(target)
	)
	label.TextColor3 = Color3.fromRGB(240, 244, 255)
	label.TextSize = 13
	label.Font = Enum.Font.Gotham
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Parent = card

	if not LogsPage.Visible then
		unreadVotes += 1
		LogsTabBtn.Text = "Logs (" .. unreadVotes .. ")"
	end

	task.defer(function()
		LogScroll.CanvasPosition = Vector2.new(0, math.max(0, LogScroll.AbsoluteCanvasSize.Y))
	end)
end

ClearBtn.MouseButton1Click:Connect(function()
	for _, child in ipairs(LogScroll:GetChildren()) do
		if child:IsA("TextLabel") or child:IsA("Frame") then
			child:Destroy()
		end
	end
	table.clear(lastLoggedKey)
end)

-- ========================
-- VOTE LOGGER MODULE
-- ========================
local function getVoterCharacterName(playerEntry)
	local charObj = playerEntry:FindFirstChild("char") or playerEntry:FindFirstChild("Char")
	if charObj and charObj:IsA("ValueBase") then
		local val = tostring(charObj.Value or ""):match("^%s*(.-)%s*$")
		if val ~= "" and val:lower() ~= "none" and val:lower() ~= "nil" then
			return val
		end
	end
	return playerEntry.Name
end

local hookedConnections = {}

local function recordVote(playerEntry, roundName, votedCharacterName)
	local target = tostring(votedCharacterName or ""):match("^%s*(.-)%s*$")
	if target == "" or target:lower() == "none" or target:lower() == "nil" then
		return
	end

	local voterChar = getVoterCharacterName(playerEntry)
	local key = playerEntry.Name .. ":" .. roundName .. ":" .. target:lower()
	if lastLoggedKey[key] then
		return
	end
	lastLoggedKey[key] = true

	addVote(roundName, voterChar, target)
end

local function watchRoundNode(playerEntry, roundNode)
	if hookedConnections[roundNode] then
		return
	end

	local conns = {}

	local function bindValueObject(valObj)
		if not valObj:IsA("ValueBase") then
			return
		end
		recordVote(playerEntry, roundNode.Name, valObj.Value)
		table.insert(conns, valObj.Changed:Connect(function(newVal)
			recordVote(playerEntry, roundNode.Name, newVal)
		end))
	end

	if roundNode:IsA("ValueBase") then
		bindValueObject(roundNode)
	else
		local valueChild = roundNode:FindFirstChild("Value")
		if valueChild then
			bindValueObject(valueChild)
		end
		table.insert(conns, roundNode.ChildAdded:Connect(function(child)
			if child.Name == "Value" then
				bindValueObject(child)
			end
		end))
	end

	hookedConnections[roundNode] = conns
end

local function isValidRoundNumber(name)
	local num = tonumber(name)
	return num ~= nil and num >= 1 and num <= 13 and math.floor(num) == num
end

local function watchVotesFolder(playerEntry, votesFolder)
	for _, child in ipairs(votesFolder:GetChildren()) do
		if isValidRoundNumber(child.Name) then
			watchRoundNode(playerEntry, child)
		end
	end

	votesFolder.ChildAdded:Connect(function(child)
		if isValidRoundNumber(child.Name) then
			watchRoundNode(playerEntry, child)
		end
	end)
end

local function watchPlayerEntry(playerEntry)
	local votesFolder = playerEntry:FindFirstChild("Votes")
	if votesFolder then
		watchVotesFolder(playerEntry, votesFolder)
	end

	playerEntry.ChildAdded:Connect(function(child)
		if child.Name == "Votes" then
			watchVotesFolder(playerEntry, child)
		end
	end)
end

local function startVoteWatcher()
	local chart = Workspace:WaitForChild("Chart", 15)
	local chartGui = chart and chart:WaitForChild("ChartGui", 15)
	local store = chartGui and chartGui:WaitForChild("Store", 15)
	local storePlayers = store and store:WaitForChild("Players", 15)

	if not storePlayers then
		addLog("Vote watcher: could not find ChartGui.Store.Players", Color3.fromRGB(255, 120, 120))
		return
	end

	addLog("Watching votes (using char names)...", Color3.fromRGB(140, 195, 255))

	for _, entry in ipairs(storePlayers:GetChildren()) do
		watchPlayerEntry(entry)
	end

	storePlayers.ChildAdded:Connect(function(entry)
		watchPlayerEntry(entry)
	end)
end

-- ========================
-- SHARED ESP HELPER
-- ========================
local function getPrimaryPart(target)
	if not target then
		return nil
	end
	if target:IsA("BasePart") then
		return target
	end
	if target:IsA("Model") then
		return target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart", true)
	end
	return target:FindFirstChildWhichIsA("BasePart", true)
end

local function createESPController(config)
	local highlight = Instance.new("Highlight")
	highlight.Name = config.highlightName
	highlight.FillColor = config.color
	highlight.FillTransparency = 0.35
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.OutlineTransparency = 0
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Enabled = false
	highlight.Parent = Workspace

	local box = Instance.new("SelectionBox")
	box.Name = config.boxName
	box.Color3 = config.color
	box.LineThickness = 0.06
	box.SurfaceTransparency = 0.75
	box.SurfaceColor3 = config.color
	box.Visible = false
	box.Parent = guiParent

	local billboard = Instance.new("BillboardGui")
	billboard.Name = config.tagName
	billboard.Size = UDim2.new(0, 140, 0, 34)
	billboard.StudsOffset = Vector3.new(0, 3, 0)
	billboard.AlwaysOnTop = true
	billboard.Enabled = false
	billboard.Parent = guiParent

	local tagLabel = Instance.new("TextLabel")
	tagLabel.Size = UDim2.new(1, 0, 1, 0)
	tagLabel.BackgroundColor3 = Color3.fromRGB(15, 18, 24)
	tagLabel.BackgroundTransparency = 0.25
	tagLabel.TextColor3 = config.color
	tagLabel.TextStrokeTransparency = 0.2
	tagLabel.Font = Enum.Font.GothamBold
	tagLabel.TextSize = 13
	tagLabel.Text = config.label
	tagLabel.Parent = billboard

	local tagCorner = Instance.new("UICorner")
	tagCorner.CornerRadius = UDim.new(0, 6)
	tagCorner.Parent = tagLabel

	local enabled = false
	local conn = nil
	local lastScan = 0
	local currentTarget = nil
	local currentPart = nil

	local function clear()
		currentTarget = nil
		currentPart = nil
		highlight.Enabled = false
		highlight.Adornee = nil
		box.Visible = false
		box.Adornee = nil
		billboard.Enabled = false
		billboard.Adornee = nil
	end

	local function attach(target)
		local part = getPrimaryPart(target)
		if not target or not part then
			clear()
			return
		end

		currentTarget = target
		currentPart = part

		highlight.Adornee = target:IsA("Model") and target or (target.Parent and target.Parent:IsA("Model") and target.Parent or target)
		highlight.Enabled = true

		box.Adornee = part
		box.Visible = true

		billboard.Adornee = part
		billboard.Enabled = true
	end

	local function stop()
		enabled = false
		if conn then
			conn:Disconnect()
			conn = nil
		end
		clear()
		config.button.Text = config.name .. ": OFF"
		config.button.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
		config.stroke.Color = Color3.fromRGB(75, 83, 104)
	end

	local function start()
		enabled = true
		lastScan = 0
		config.button.Text = config.name .. ": ON"
		config.button.BackgroundColor3 = config.activeBg
		config.stroke.Color = config.color

		conn = RunService.RenderStepped:Connect(function()
			if not enabled then
				return
			end

			if (not currentTarget or not currentTarget.Parent or not currentPart or not currentPart.Parent) and (tick() - lastScan >= 0.75) then
				lastScan = tick()
				attach(config.finder())
			end

			if currentPart and currentPart.Parent then
				local char = LocalPlayer.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				if root then
					local dist = math.floor((currentPart.Position - root.Position).Magnitude)
					tagLabel.Text = string.format("%s [%dm]", config.label, dist)
				else
					tagLabel.Text = config.label
				end
			end
		end)
	end

	config.button.MouseButton1Click:Connect(function()
		if enabled then
			stop()
		else
			start()
		end
	end)

	return {
		destroy = function()
			stop()
			highlight:Destroy()
			box:Destroy()
			billboard:Destroy()
		end,
	}
end

-- ========================
-- FINDERS
-- ========================
local function findStatueTarget()
	local mainMap = Workspace:FindFirstChild("MainMap")
	if not mainMap then
		return nil
	end

	for _, desc in ipairs(mainMap:GetDescendants()) do
		if desc.Name == "StatueScript" and desc:IsA("LuaSourceContainer") and desc.Parent then
			return desc.Parent
		end
	end

	return nil
end

local function findBagTargets()
	local mainMap = Workspace:FindFirstChild("MainMap")
	if not mainMap then
		return {}
	end

	local targets = {}
	local seen = {}

	-- Match the Statue finder: use the parent of each matching script.
	-- Unlike the Statue finder, keep every unique BagScript parent.
	for _, desc in ipairs(mainMap:GetDescendants()) do
		if desc.Name == "BagScript" and desc:IsA("LuaSourceContainer") and desc.Parent then
			local target = desc.Parent
			if not seen[target] then
				seen[target] = true
				table.insert(targets, target)
			end
		end
	end

	return targets
end

-- Multi-target version of the same Highlight / SelectionBox / Billboard
-- method used by createESPController for the Statue.
local function createMultiBagESPController()
	local enabled = false
	local conn = nil
	local lastScan = 0
	local activeTargets = {}
	local bagColor = Color3.fromRGB(255, 180, 40)

	local function removeTarget(target)
		local objects = activeTargets[target]
		if not objects then
			return
		end

		for _, object in ipairs(objects) do
			object:Destroy()
		end
		activeTargets[target] = nil
	end

	local function attachTarget(target)
		if activeTargets[target] then
			return
		end

		local part = getPrimaryPart(target)
		if not target or not part then
			return
		end

		local highlight = Instance.new("Highlight")
		highlight.Name = "TRDBagHighlight"
		highlight.FillColor = bagColor
		highlight.FillTransparency = 0.35
		highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
		highlight.OutlineTransparency = 0
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Adornee = target:IsA("Model") and target or (target.Parent and target.Parent:IsA("Model") and target.Parent or target)
		highlight.Parent = Workspace

		local box = Instance.new("SelectionBox")
		box.Name = "TRDBagBox"
		box.Color3 = bagColor
		box.LineThickness = 0.06
		box.SurfaceTransparency = 0.75
		box.SurfaceColor3 = bagColor
		box.Adornee = part
		box.Visible = true
		box.Parent = guiParent

		local billboard = Instance.new("BillboardGui")
		billboard.Name = "TRDBagTag"
		billboard.Size = UDim2.new(0, 140, 0, 34)
		billboard.StudsOffset = Vector3.new(0, 3, 0)
		billboard.AlwaysOnTop = true
		billboard.Adornee = part
		billboard.Enabled = true
		billboard.Parent = guiParent

		local tagLabel = Instance.new("TextLabel")
		tagLabel.Size = UDim2.new(1, 0, 1, 0)
		tagLabel.BackgroundColor3 = Color3.fromRGB(15, 18, 24)
		tagLabel.BackgroundTransparency = 0.25
		tagLabel.TextColor3 = bagColor
		tagLabel.TextStrokeTransparency = 0.2
		tagLabel.Font = Enum.Font.GothamBold
		tagLabel.TextSize = 13
		tagLabel.Text = "BAG"
		tagLabel.Parent = billboard

		local tagCorner = Instance.new("UICorner")
		tagCorner.CornerRadius = UDim.new(0, 6)
		tagCorner.Parent = tagLabel

		activeTargets[target] = { highlight, box, billboard, tagLabel, part }
	end

	local function scanTargets()
		local found = {}
		for _, target in ipairs(findBagTargets()) do
			if target and target.Parent then
				found[target] = true
				attachTarget(target)
			end
		end

		for target, objects in pairs(activeTargets) do
			local part = objects[5]
			if not found[target] or not target.Parent or not part or not part.Parent then
				removeTarget(target)
			end
		end
	end

	local function stop()
		enabled = false
		if conn then
			conn:Disconnect()
			conn = nil
		end

		for target in pairs(activeTargets) do
			removeTarget(target)
		end

		BagBtn.Text = "Bag ESP: OFF"
		BagBtn.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
		BagStroke.Color = Color3.fromRGB(75, 83, 104)
	end

	local function start()
		enabled = true
		lastScan = 0
		BagBtn.Text = "Bag ESP: ON"
		BagBtn.BackgroundColor3 = Color3.fromRGB(82, 60, 22)
		BagStroke.Color = bagColor

		scanTargets()

		conn = RunService.RenderStepped:Connect(function()
			if not enabled then
				return
			end

			if tick() - lastScan >= 0.75 then
				lastScan = tick()
				scanTargets()
			end

			local character = LocalPlayer.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			for _, objects in pairs(activeTargets) do
				local tagLabel = objects[4]
				local part = objects[5]
				if part and part.Parent then
					if root then
						local dist = math.floor((part.Position - root.Position).Magnitude)
						tagLabel.Text = string.format("BAG [%dm]", dist)
					else
						tagLabel.Text = "BAG"
					end
				end
			end
		end)
	end

	BagBtn.MouseButton1Click:Connect(function()
		if enabled then
			stop()
		else
			start()
		end
	end)

	return {
		destroy = stop,
		getTargets = function()
			local list = {}
			for target in pairs(activeTargets) do
				table.insert(list, target)
			end
			return list
		end,
	}
end

-- ========================
-- AUTO WIN
-- ========================
-- The win pad's name is random each server, so find it by its TouchInterest:
-- Workspace.Assets.Challenge.Challenge.Build.<random>...TouchInterest
local function findWinPads()
	local pads = {}
	local builds, parts = 0, 0
	local assets = nil
	for _, child in ipairs(Workspace:GetChildren()) do
		if child.Name:lower() == "assets" then
			assets = child
			break
		end
	end
	if not assets then
		return pads, "no 'assets' folder in Workspace"
	end

	-- Search every branch, because several folders can share a name
	for _, desc in ipairs(assets:GetDescendants()) do
		if desc.Name:lower() == "build" then
			builds += 1
			for _, child in ipairs(desc:GetDescendants()) do
				if child:IsA("BasePart") then
					parts += 1
					if child:FindFirstChildWhichIsA("TouchTransmitter") and not table.find(pads, child) then
						table.insert(pads, child)
					end
				end
			end
		end
	end

	local info = string.format("build folders: %d, parts inside: %d, streaming: %s", builds, parts, tostring(Workspace.StreamingEnabled))
	return pads, info
end

local winIndex = 0

WinBtn.MouseButton1Click:Connect(function()
	local character = LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		addLog("Auto Win: your character isn't loaded", Color3.fromRGB(255, 120, 120))
		return
	end

	local pads, info = findWinPads()
	if #pads == 0 then
		addLog("Auto Win: no TouchInterest found (" .. info .. ")", Color3.fromRGB(255, 120, 120))
		return
	end

	-- If there are several touch parts, each click tries the next one
	winIndex = winIndex % #pads + 1
	local pad = pads[winIndex]

	root.AssemblyLinearVelocity = Vector3.zero
	character:PivotTo(CFrame.new(pad.Position + Vector3.new(0, 3, 0)))

	addLog(string.format("Auto Win: teleported to %s (%d/%d)", pad.Name, winIndex, #pads), Color3.fromRGB(255, 225, 120))
end)

-- ========================
-- BRING STATUE / BAG
-- ========================
local function bringToMe(target, label)
	local character = LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local main = getPrimaryPart(target)
	if not root or not main then
		addLog("Bring " .. label .. ": not found", Color3.fromRGB(255, 120, 120))
		return
	end

	-- Shift every part by the same amount so the object stays in one piece
	local offset = (root.Position + root.CFrame.LookVector * 2) - main.Position
	local parts = {}
	if target:IsA("BasePart") then
		table.insert(parts, target)
	end
	for _, desc in ipairs(target:GetDescendants()) do
		if desc:IsA("BasePart") then
			table.insert(parts, desc)
		end
	end

	local goals = {}
	for _, part in ipairs(parts) do
		goals[part] = part.CFrame + offset
	end
	for part, goal in pairs(goals) do
		part.CFrame = goal
	end

	addLog("Brought " .. label .. " to you", Color3.fromRGB(255, 225, 120))
end

BringStatueBtn.MouseButton1Click:Connect(function()
	bringToMe(findStatueTarget(), "statue")
end)

-- ========================
-- TEAMER DETECTOR
-- ========================
local DetectBtn = Instance.new("TextButton")
DetectBtn.Size = UDim2.new(1, -16, 0, 36)
DetectBtn.Position = UDim2.new(0, 8, 0, 0)
DetectBtn.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
DetectBtn.Text = "Detect Teamers"
DetectBtn.TextColor3 = Color3.fromRGB(240, 244, 255)
DetectBtn.TextSize = 13
DetectBtn.Font = Enum.Font.GothamBold
DetectBtn.Parent = TeamersPage
addCorner(DetectBtn, 6)

local TeamScroll = Instance.new("ScrollingFrame")
TeamScroll.Size = UDim2.new(1, -16, 1, -52)
TeamScroll.Position = UDim2.new(0, 8, 0, 44)
TeamScroll.BackgroundTransparency = 1
TeamScroll.BorderSizePixel = 0
TeamScroll.ScrollBarThickness = 4
TeamScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
TeamScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
TeamScroll.Parent = TeamersPage

local TeamLayout = Instance.new("UIListLayout")
TeamLayout.SortOrder = Enum.SortOrder.LayoutOrder
TeamLayout.Padding = UDim.new(0, 4)
TeamLayout.Parent = TeamScroll

local teamLines = 0

local function addTeamLine(text)
	teamLines += 1
	local line = Instance.new("TextLabel")
	line.Size = UDim2.new(1, -6, 0, 0)
	line.AutomaticSize = Enum.AutomaticSize.Y
	line.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
	line.BorderSizePixel = 0
	line.Text = text
	line.TextWrapped = true
	line.TextColor3 = Color3.fromRGB(240, 244, 255)
	line.TextSize = 13
	line.Font = Enum.Font.Gotham
	line.TextXAlignment = Enum.TextXAlignment.Left
	line.LayoutOrder = teamLines
	line.Parent = TeamScroll
	addCorner(line, 8)

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = line
end

-- In-game character name only, never the username
local function getCharacterName(player)
	local node = Workspace
	for _, name in ipairs({ "Chart", "ChartGui", "Store", "Players", player.Name }) do
		node = node:FindFirstChild(name)
		if not node then
			return nil
		end
	end
	local charName = getVoterCharacterName(node)
	if charName == player.Name then
		return nil
	end
	return charName
end

local function areFriends(a, b)
	local ok, result = pcall(function()
		return a:IsFriendsWithAsync(b.UserId)
	end)
	if not ok then
		ok, result = pcall(function()
			return a:IsFriendsWith(b.UserId)
		end)
	end
	return ok, ok and result == true
end

-- Downloads a player's friends list as a set of user IDs
local function getFriendIds(player)
	local ids, count = {}, 0
	local ok = pcall(function()
		local pages = Players:GetFriendsAsync(player.UserId)
		while true do
			for _, friend in ipairs(pages:GetCurrentPage()) do
				ids[friend.Id] = true
				count += 1
			end
			if pages.IsFinished then
				break
			end
			pages:AdvanceToNextPageAsync()
		end
	end)
	return ids, ok, count
end

local function joinNames(names)
	if #names <= 2 then
		return table.concat(names, " and ")
	end
	return table.concat(names, ", ", 1, #names - 1) .. ", and " .. names[#names]
end

local detecting = false

DetectBtn.MouseButton1Click:Connect(function()
	if detecting then
		return
	end
	detecting = true
	DetectBtn.Text = "Checking..."
	for _, child in ipairs(TeamScroll:GetChildren()) do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	local list, names, skipped = {}, {}, 0
	for _, player in ipairs(Players:GetPlayers()) do
		local charName = getCharacterName(player)
		if charName then
			table.insert(list, player)
			names[player] = charName
		else
			skipped += 1
		end
	end

	local links, friendIds, listsLoaded = {}, {}, 0
	for _, player in ipairs(list) do
		links[player] = {}
		local ids, ok, count = getFriendIds(player)
		friendIds[player] = ids
		if ok and count > 0 then
			listsLoaded += 1
		end
	end

	-- Check every pair once: friends lists first, then Roblox's direct check
	local failed = 0
	for i = 1, #list do
		for j = i + 1, #list do
			local a, b = list[i], list[j]
			local friends = friendIds[a][b.UserId] or friendIds[b][a.UserId]
			if not friends then
				local okA, resultA = areFriends(a, b)
				local okB, resultB = areFriends(b, a)
				friends = resultA or resultB
				if not okA and not okB then
					failed += 1
				end
			end
			if friends then
				table.insert(links[a], b)
				table.insert(links[b], a)
			end
		end
	end

	-- Group everyone who is connected through friends
	local visited, teams = {}, 0
	for _, start in ipairs(list) do
		if not visited[start] and #links[start] > 0 then
			visited[start] = true
			local group = { start }
			local index = 1
			while index <= #group do
				for _, friend in ipairs(links[group[index]]) do
					if not visited[friend] then
						visited[friend] = true
						table.insert(group, friend)
					end
				end
				index += 1
			end

			local others = {}
			for k = 2, #group do
				table.insert(others, names[group[k]])
			end
			teams += 1
			addTeamLine(names[start] .. " is teaming with " .. joinNames(others))
		end
	end

	if teams == 0 then
		addTeamLine("No friends found among the players checked.")
	end
	addTeamLine(string.format("Checked %d players, loaded %d friends lists.", #list, listsLoaded))
	if failed > 0 then
		addTeamLine(failed .. " friend checks failed. Wait a bit and try again.")
	end
	if skipped > 0 then
		addTeamLine(skipped .. " player(s) skipped: no character name.")
	end

	DetectBtn.Text = "Detect Teamers"
	detecting = false
end)

-- Filled in by the Avatar tab and the sharing section
local Share = { on = false, count = 0, showCount = function() end }

-- ========================
-- SKIN CHANGER (client side only)
-- ========================
do
	local ReplicatedStorage = game:GetService("ReplicatedStorage")

	local SkinScroll = Instance.new("ScrollingFrame")
	SkinScroll.Size = UDim2.new(1, -16, 1, -40)
	SkinScroll.Position = UDim2.new(0, 8, 0, 32)
	SkinScroll.BackgroundTransparency = 1
	SkinScroll.BorderSizePixel = 0
	SkinScroll.ScrollBarThickness = 4
	SkinScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	SkinScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	SkinScroll.Parent = SkinsPage

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.5, -6, 0, 30)
	grid.CellPadding = UDim2.new(0, 6, 0, 6)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = SkinScroll

	local COLOR_PARTS = {
		HeadColor3 = { "Head" },
		TorsoColor3 = { "Torso", "UpperTorso", "LowerTorso" },
		LeftArmColor3 = { "Left Arm", "LeftUpperArm", "LeftLowerArm", "LeftHand" },
		RightArmColor3 = { "Right Arm", "RightUpperArm", "RightLowerArm", "RightHand" },
		LeftLegColor3 = { "Left Leg", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot" },
		RightLegColor3 = { "Right Leg", "RightUpperLeg", "RightLowerLeg", "RightFoot" },
	}

	-- What we changed on the current character, so it can be undone
	local state = nil
	local currentSkin = nil
	local resetFace = nil

	-- Filled in by the custom avatar section below
	local avatarOn = false
	local function nothing() end
	local updateAvatar, stopAvatar, setAvatarFace = nothing, nothing, nothing

	local function isAppearance(object)
		return object:IsA("Shirt") or object:IsA("Pants") or object:IsA("ShirtGraphic")
			or object:IsA("BodyColors") or object:IsA("Accessory") or object:IsA("CharacterMesh")
	end

	local function restore()
		if not state then
			return
		end
		for _, object in ipairs(state.added) do
			object:Destroy()
		end
		for _, face in ipairs(state.faces) do
			face.decal.Texture = face.texture
		end
		for object, transparency in pairs(state.hidden) do
			object.Transparency = transparency
		end
		for _, mesh in ipairs(state.meshes) do
			mesh.part:ApplyMesh(mesh.backup)
			mesh.part.Size = mesh.size
			mesh.backup:Destroy()
		end
		if state.character.Parent then
			for _, moved in ipairs(state.moved) do
				moved.object.Parent = moved.parent
			end
			for _, object in ipairs(state.removed) do
				object.Parent = state.character
			end
			for part, color in pairs(state.colors) do
				part.Color = color
			end
		end
		state = nil
	end

	-- Undoes the last outfit, then takes off what the character has on
	local function startOutfit(character, keepsPiece)
		restore()
		state = { character = character, added = {}, removed = {}, colors = {}, hidden = {}, meshes = {}, moved = {}, faces = {} }

		for _, object in ipairs(character:GetChildren()) do
			if isAppearance(object) and not (keepsPiece and keepsPiece(object)) then
				table.insert(state.removed, object)
				object.Parent = nil
			end
		end
	end

	local function findAttachment(character, name)
		-- A custom head has its own spots for hats and hair
		local onHead = state.head and state.head:FindFirstChild(name)
		if onHead and onHead:IsA("Attachment") then
			return onHead
		end
		for _, desc in ipairs(character:GetDescendants()) do
			if desc:IsA("Attachment") and desc.Name == name and desc.Parent:IsA("BasePart") then
				-- Skip attachments that belong to other accessories
				if desc.Parent.Parent == character then
					return desc
				end
			end
		end
		return nil
	end

	local function weld(part0, part1, c0, c1)
		local joint = Instance.new("Weld")
		joint.Part0 = part0
		joint.Part1 = part1
		joint.C0 = c0
		joint.C1 = c1
		joint.Parent = part1
	end

	-- Welds hair, beards and similar items on by hand (needed client side)
	local function attach(character, template)
		local item = template:Clone()
		if not item then
			return
		end

		local parts = {}
		if item:IsA("BasePart") then
			table.insert(parts, item)
		end
		for _, desc in ipairs(item:GetDescendants()) do
			if desc:IsA("BasePart") then
				table.insert(parts, desc)
			end
		end

		local handle = item:FindFirstChild("Handle") or parts[1]
		local head = character:FindFirstChild("Head")
		if not handle or not head then
			item:Destroy()
			return
		end

		-- Keep multi-part items in one piece
		for _, part in ipairs(parts) do
			for _, joint in ipairs(part:GetChildren()) do
				if joint:IsA("JointInstance") or joint:IsA("WeldConstraint") then
					joint:Destroy()
				end
			end
		end
		for _, part in ipairs(parts) do
			if part ~= handle then
				weld(handle, part, handle.CFrame:ToObjectSpace(part.CFrame), CFrame.new())
			end
			part.Anchored = false
			part.CanCollide = false
			part.Massless = true
		end

		-- Catalog items can have extra attachments, so use the one that matches
		local own, target
		for _, child in ipairs(handle:GetChildren()) do
			if child:IsA("Attachment") and not target then
				own, target = child, findAttachment(character, child.Name)
			end
		end
		if target then
			handle.CFrame = target.WorldCFrame * own.CFrame:Inverse()
			weld(target.Parent, handle, target.CFrame, own.CFrame)
		else
			local point = item:IsA("Accessory") and item.AttachmentPoint or CFrame.new()
			handle.CFrame = head.CFrame * point:Inverse()
			weld(head, handle, CFrame.new(), point)
		end

		item.Parent = character
		table.insert(state.added, item)
	end

	local function wear(skin, character)
		character = character or LocalPlayer.Character
		local clothes = skin:FindFirstChild("Clothes")
		if not character or not clothes then
			addLog("Skins: no character or Clothes folder", Color3.fromRGB(255, 120, 120))
			return
		end

		startOutfit(character)

		local function apply(folder)
			for _, object in ipairs(folder:GetChildren()) do
				if object:IsA("Folder") then
					apply(object)
				elseif object:IsA("BodyColors") then
					for property, names in pairs(COLOR_PARTS) do
						for _, name in ipairs(names) do
							local part = character:FindFirstChild(name)
							if part then
								state.colors[part] = state.colors[part] or part.Color
								part.Color = object[property]
							end
						end
					end
				elseif object:IsA("Shirt") or object:IsA("Pants") or object:IsA("ShirtGraphic") or object:IsA("CharacterMesh") then
					local copy = object:Clone()
					copy.Parent = character
					table.insert(state.added, copy)
				else
					attach(character, object)
				end
			end
		end
		apply(clothes)
	end

	local function makeSkinButton(text, order, onClick)
		local button = Instance.new("TextButton")
		button.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
		button.Text = text
		button.TextColor3 = Color3.fromRGB(240, 244, 255)
		button.TextSize = 12
		button.TextTruncate = Enum.TextTruncate.AtEnd
		button.Font = Enum.Font.GothamBold
		button.LayoutOrder = order
		button.Parent = SkinScroll
		addCorner(button, 6)
		button.MouseButton1Click:Connect(onClick)
		return button
	end

	makeSkinButton("Reset", 0, function()
		currentSkin = nil
		stopAvatar()
		restore()
		if resetFace then
			resetFace()
		end
	end)

	local products = ReplicatedStorage:FindFirstChild("AccessProducts")
	local characters = products and products:FindFirstChild("Characters")
	local skins = characters and characters:GetChildren() or {}
	table.sort(skins, function(a, b)
		return a.Name < b.Name
	end)

	local order = 0
	local characterButtons, extraButtons = {}, {}
	local function addSkinEntry(list, label, skin)
		order += 1
		table.insert(list, makeSkinButton(label, order, function()
			currentSkin = skin
			stopAvatar()
			wear(skin)
		end))
	end

	for _, character in ipairs(skins) do
		addSkinEntry(characterButtons, character.Name, character)

		-- Extra skins: Characters.<name>.Skins.<skin name>.Clothes
		local extraFolder = character:FindFirstChild("Skins")
		if extraFolder then
			local extras = extraFolder:GetChildren()
			table.sort(extras, function(a, b)
				return a.Name < b.Name
			end)
			for _, extra in ipairs(extras) do
				if extra:FindFirstChild("Clothes") then
					addSkinEntry(extraButtons, character.Name .. " - " .. extra.Name, extra)
				end
			end
		end
	end

	-- Faces
	local currentFace = nil
	local faceOriginals = setmetatable({}, { __mode = "k" })

	local function restoreFace()
		for decal, original in pairs(faceOriginals) do
			if original == false then
				decal:Destroy()
			else
				decal.Texture = original
			end
		end
		table.clear(faceOriginals)
	end

	local function applyFace()
		local character = LocalPlayer.Character
		local head = state and state.head or character and character:FindFirstChild("Head")
		if not head or not currentFace then
			return
		end
		-- Headless has no face, and 3D heads already have one built in
		if state and (state.headless or state.head and state.head:FindFirstChildOfClass("FaceControls")) then
			return
		end

		local decals = {}
		for _, child in ipairs(head:GetChildren()) do
			if child:IsA("Decal") and child.Face == Enum.NormalId.Front then
				table.insert(decals, child)
			end
		end
		if #decals == 0 then
			local decal = Instance.new("Decal")
			decal.Name = "face"
			decal.Face = Enum.NormalId.Front
			decal.Parent = head
			faceOriginals[decal] = false
			table.insert(decals, decal)
		end

		for _, decal in ipairs(decals) do
			if faceOriginals[decal] == nil then
				faceOriginals[decal] = decal.Texture
			end
			decal.Texture = currentFace
		end
	end

	-- Same as applyFace, but for another player's character
	local function wearFace(character, texture)
		local head = state.head or character:FindFirstChild("Head")
		if not texture or not head or state.headless or head:FindFirstChildOfClass("FaceControls") then
			return
		end
		local found = false
		for _, child in ipairs(head:GetChildren()) do
			if child:IsA("Decal") and child.Face == Enum.NormalId.Front then
				found = true
				table.insert(state.faces, { decal = child, texture = child.Texture })
				child.Texture = texture
			end
		end
		if not found then
			local decal = Instance.new("Decal")
			decal.Face = Enum.NormalId.Front
			decal.Texture = texture
			decal.Parent = head
			table.insert(state.added, decal)
		end
	end

	local function textureFromId(id)
		local texture = nil
		pcall(function()
			local object = game:GetObjects("rbxassetid://" .. id)[1]
			if object:IsA("Decal") then
				texture = object.Texture
			end
		end)
		return texture or string.format("rbxthumb://type=Asset&id=%s&w=420&h=420", id)
	end

	local faceItems = {}

	local faceBox = Instance.new("TextBox")
	faceBox.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
	faceBox.PlaceholderText = "Face ID + Enter"
	faceBox.Text = ""
	faceBox.ClearTextOnFocus = false
	faceBox.TextColor3 = Color3.fromRGB(240, 244, 255)
	faceBox.TextSize = 12
	faceBox.Font = Enum.Font.Gotham
	faceBox.LayoutOrder = 1
	faceBox.Parent = SkinScroll
	addCorner(faceBox, 6)
	table.insert(faceItems, faceBox)

	faceBox.FocusLost:Connect(function()
		local id = faceBox.Text:match("%d+")
		if id then
			currentFace = textureFromId(id)
			applyFace()
			setAvatarFace(currentFace)
		end
	end)

	resetFace = function()
		currentFace = nil
		faceBox.Text = ""
		restoreFace()
	end

	-- Look for face decals the game already has
	local SKIP = { Characters = true, Skins = true, Clothes = true, Head = true, face = true, Face = true }
	local seenFaces = {}
	for _, desc in ipairs(products and products:GetDescendants() or {}) do
		local isFace = desc:IsA("Decal") and desc.Texture ~= ""
			and (desc.Name:lower():find("face") or desc.Parent.Name == "Head")
		if isFace and not seenFaces[desc.Texture] then
			seenFaces[desc.Texture] = true

			local words = {}
			local node = desc
			while node and node ~= products do
				if not SKIP[node.Name] then
					table.insert(words, 1, node.Name)
				end
				node = node.Parent
			end

			order += 1
			local texture = desc.Texture
			local label = #words > 0 and table.concat(words, " - ") or ("Face " .. order)
			table.insert(faceItems, makeSkinButton(label, order + 1, function()
				currentFace = texture
				applyFace()
				setAvatarFace(texture)
			end))
		end
	end

	-- Characters / Skins / Faces switch
	local function makeSwitch(text, position)
		local button = Instance.new("TextButton")
		button.Size = UDim2.new(1 / 3, -8, 0, 24)
		button.Position = position
		button.BorderSizePixel = 0
		button.Text = text
		button.TextSize = 12
		button.Font = Enum.Font.GothamBold
		button.Parent = SkinsPage
		addCorner(button, 6)
		return button
	end

	local switches = {
		Characters = makeSwitch("Characters", UDim2.new(0, 8, 0, 0)),
		Skins = makeSwitch("Skins", UDim2.new(1 / 3, 4, 0, 0)),
		Faces = makeSwitch("Faces", UDim2.new(2 / 3, 0, 0, 0)),
	}
	local lists = { Characters = characterButtons, Skins = extraButtons, Faces = faceItems }

	local function showList(selected)
		for name, list in pairs(lists) do
			for _, item in ipairs(list) do
				item.Visible = name == selected
			end
		end
		for name, button in pairs(switches) do
			local active = name == selected
			button.BackgroundColor3 = active and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(34, 38, 48)
			button.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 158, 178)
		end
		SkinScroll.CanvasPosition = Vector2.new(0, 0)
	end

	for name, button in pairs(switches) do
		button.MouseButton1Click:Connect(function()
			showList(name)
		end)
	end
	showList("Characters")

	if #skins == 0 then
		makeSkinButton("No skins found", 1, function() end)
	end

	-- ========================
	-- CUSTOM AVATAR (client side only)
	-- Build any look from catalog items, item IDs or a copied player
	-- ========================
	-- This is a function because Luau only allows 200 local variables per function
	local function buildAvatarTab()
		local HttpService = game:GetService("HttpService")
		local MarketplaceService = game:GetService("MarketplaceService")
		local AvatarEditorService = game:GetService("AvatarEditorService")
		local AssetService = game:GetService("AssetService")
		local OUTFIT_FILE = "Blizzard_outfits.json"

		-- Item types that fill a single slot (you can only wear one of each)
		local SLOTS = {
			TShirt = "GraphicTShirt",
			Shirt = "Shirt",
			Pants = "Pants",
			Head = "Head",
			DynamicHead = "Head",
			Torso = "Torso",
			LeftArm = "LeftArm",
			RightArm = "RightArm",
			LeftLeg = "LeftLeg",
			RightLeg = "RightLeg",
		}
		-- Item types you can stack as many of as you want
		local ACCESSORIES = {
			Hat = "Hat",
			HairAccessory = "Hair",
			FaceAccessory = "Face",
			NeckAccessory = "Neck",
			ShoulderAccessory = "Shoulder",
			FrontAccessory = "Front",
			BackAccessory = "Back",
			WaistAccessory = "Waist",
			TShirtAccessory = "TShirt",
			ShirtAccessory = "Shirt",
			PantsAccessory = "Pants",
			JacketAccessory = "Jacket",
			SweaterAccessory = "Sweater",
			ShortsAccessory = "Shorts",
			LeftShoeAccessory = "LeftShoe",
			RightShoeAccessory = "RightShoe",
			DressSkirtAccessory = "DressSkirt",
			EyebrowAccessory = "Eyebrow",
			EyelashAccessory = "Eyelash",
		}
		-- Everything else is layered 3D clothing, which only R15 bodies support
		local RIGID = { Hat = true, Hair = true, Face = true, Neck = true, Shoulder = true, Front = true, Back = true, Waist = true }
		local LIMBS = { "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }
		local COLOR_KEYS = { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" }

		local typeNames = {}
		for _, item in ipairs(Enum.AvatarAssetType:GetEnumItems()) do
			typeNames[item.Value] = item.Name
		end

		local function typeName(value)
			local number = tonumber(value)
			if number then
				return typeNames[number]
			end
			return tostring(value):match("%w+$")
		end

		local function wearable(kind)
			return kind == "Face" or SLOTS[kind] ~= nil or ACCESSORIES[kind] ~= nil
		end

		-- Roblox renamed these functions to end in Async, so try both names
		local function callAsync(service, name, ...)
			local args = table.pack(...)
			local ok, result = pcall(function()
				return service[name .. "Async"](service, table.unpack(args, 1, args.n))
			end)
			if ok then
				return result
			end
			return service[name](service, table.unpack(args, 1, args.n))
		end

		local function toId(value)
			return string.format("%.0f", tonumber(value))
		end

		-- parts: one-slot items, items: accessories, colors: hex per body part
		local function emptyLook()
			return { parts = {}, items = {}, colors = {}, headless = false }
		end

		local function copyLook(source)
			return HttpService:JSONDecode(HttpService:JSONEncode(source))
		end

		local look = emptyLook()
		local lastGood = emptyLook()

		local function lookIsEmpty()
			return not next(look.parts) and #look.items == 0 and not next(look.colors) and not look.face and not look.headless
		end

		local function findItem(id)
			for index, item in ipairs(look.items) do
				if item.id == id then
					return index
				end
			end
			return nil
		end

		-- An entry is { kind = "Hat", id = "123", name = "Cool Hat" }
		local function isWorn(entries)
			for _, entry in ipairs(entries) do
				local worn
				if entry.kind == "Face" then
					worn = look.face ~= nil and look.face.id == entry.id
				elseif SLOTS[entry.kind] then
					local part = look.parts[SLOTS[entry.kind]]
					worn = part ~= nil and part.id == entry.id
				else
					worn = findItem(entry.id) ~= nil
				end
				if not worn then
					return false
				end
			end
			return #entries > 0
		end

		local function addEntries(entries)
			-- A new head or face replaces the old head, face and headless
			for _, entry in ipairs(entries) do
				if entry.kind == "Face" or SLOTS[entry.kind] == "Head" then
					look.parts.Head = nil
					look.face = nil
					look.headless = false
				end
			end
			for _, entry in ipairs(entries) do
				if entry.kind == "Face" then
					look.face = { id = entry.id, name = entry.name, texture = entry.texture }
				elseif SLOTS[entry.kind] then
					look.parts[SLOTS[entry.kind]] = { id = entry.id, name = entry.name }
				elseif not findItem(entry.id) then
					table.insert(look.items, { id = entry.id, name = entry.name, type = ACCESSORIES[entry.kind] })
				end
			end
		end

		local function removeEntries(entries)
			for _, entry in ipairs(entries) do
				if entry.kind == "Face" then
					look.face = nil
				elseif SLOTS[entry.kind] then
					look.parts[SLOTS[entry.kind]] = nil
				else
					local index = findItem(entry.id)
					if index then
						table.remove(look.items, index)
					end
				end
			end
		end

		-- ---- Building and wearing ----

		local buildId = 0
		local built = { key = nil, model = nil }
		local avatarFace = false

		-- Has Roblox build a dummy wearing the look, so its pieces can be copied
		local function buildModel(look, rigType)
			local key = HttpService:JSONEncode({ rigType.Name, look.parts, look.items })
			if built.key == key then
				return built.model, key
			end

			local description = Instance.new("HumanoidDescription")
			description.BodyTypeScale = 0
			description.ProportionScale = 0
			pcall(function()
				description.UseAvatarSettings = false
			end)

			for property, part in pairs(look.parts) do
				description[property] = tonumber(part.id)
			end

			local accessories, tweaks = {}, {}
			for order, item in ipairs(look.items) do
				local layered = item.layered or not RIGID[item.type]
				if not layered or rigType == Enum.HumanoidRigType.R15 then
					tweaks[item.id] = item.adjust
					table.insert(accessories, {
						AssetId = tonumber(item.id),
						AccessoryType = Enum.AccessoryType[item.type],
						IsLayered = layered,
						Order = layered and order or nil,
						Puffiness = item.puffiness,
					})
				end
			end
			if #accessories > 0 then
				description:SetAccessories(accessories, true)
			end
			-- Put back position, rotation and size tweaks from copied players
			for _, child in ipairs(description:GetChildren()) do
				if child:IsA("AccessoryDescription") then
					for property, axes in pairs(tweaks[toId(child.AssetId)] or {}) do
						child[property] = Vector3.new(axes[1], axes[2], axes[3])
					end
				end
			end

			local model = callAsync(Players, "CreateHumanoidModelFromDescription", description, rigType)
			description:Destroy()
			return model, key
		end

		-- Where the neck sits, measured from the middle of the head
		local function neckPoint(character, head)
			local rig = head:FindFirstChild("NeckRigAttachment")
			if rig and rig:IsA("Attachment") then
				return rig.Position
			end
			for _, desc in ipairs(character:GetDescendants()) do
				if desc:IsA("Motor6D") and desc.Part1 == head then
					return desc.C1.Position
				end
			end
			return Vector3.new(0, -head.Size.Y / 2, 0)
		end

		local function hideHead(head)
			state.hidden[head] = head.Transparency
			head.Transparency = 1
			for _, child in ipairs(head:GetChildren()) do
				if child:IsA("Decal") then
					state.hidden[child] = child.Transparency
					child.Transparency = 1
				end
			end
		end

		-- Puts a copy of the new head over the real one, which is hidden
		local function wearHead(character, head, model, source)
			local offset = neckPoint(character, head) - neckPoint(model, source)
			local copy = source:Clone()
			for _, desc in ipairs(copy:GetDescendants()) do
				if desc:IsA("JointInstance") or desc:IsA("Constraint") or desc:IsA("WeldConstraint") then
					desc:Destroy()
				end
			end
			copy.Name = "AvatarHead"
			copy.Anchored = false
			copy.CanCollide = false
			copy.CanTouch = false
			copy.CanQuery = false
			copy.Massless = true
			copy.Color = head.Color
			copy.CFrame = head.CFrame * CFrame.new(offset)
			weld(head, copy, CFrame.new(offset), CFrame.new())
			copy.Parent = character

			hideHead(head)
			table.insert(state.added, copy)
			state.head = copy
		end

		-- R15 only: swaps the shape of one body part
		local function swapMesh(part, source)
			if not part or not source or not part:IsA("MeshPart") or not source:IsA("MeshPart") then
				return
			end
			local backup = part:Clone()
			if not backup then
				return
			end
			backup:ClearAllChildren()

			local size = part.Size
			part:ApplyMesh(source)
			part.Size = size
			table.insert(state.meshes, { part = part, backup = backup, size = size })

			for _, child in ipairs(part:GetChildren()) do
				if child:IsA("SurfaceAppearance") or child:IsA("WrapTarget") then
					table.insert(state.moved, { object = child, parent = part })
					child.Parent = nil
				end
			end
			for _, child in ipairs(source:GetChildren()) do
				if child:IsA("SurfaceAppearance") or child:IsA("WrapTarget") then
					local copy = child:Clone()
					copy.Parent = part
					table.insert(state.added, copy)
				end
			end
		end

		-- With "Keep Game Outfit" on, only the pieces you replaced come off.
		-- Colors, faces and headless alone never take your clothes off.
		local function pieceKeeper(look)
			return function(object)
				if not look.keep and (next(look.parts) or #look.items > 0) then
					return false
				elseif object:IsA("BodyColors") then
					return false
				elseif object:IsA("Shirt") then
					return not look.parts.Shirt
				elseif object:IsA("Pants") then
					return not look.parts.Pants
				elseif object:IsA("ShirtGraphic") then
					return not look.parts.GraphicTShirt
				elseif object:IsA("CharacterMesh") then
					return not look.parts[object.BodyPart.Name]
				end
				return true
			end
		end

		-- Puts a finished look on a character and returns how many items didn't fit
		local function dress(character, humanoid, head, model, look)
			startOutfit(character, pieceKeeper(look))

			-- Head first, so hats and hair line up with it
			local newHead = model and model:FindFirstChild("Head")
			if look.headless then
				state.headless = true
				hideHead(head)
			elseif look.parts.Head and newHead then
				wearHead(character, head, model, newHead)
			end

			local isR15 = humanoid.RigType == Enum.HumanoidRigType.R15
			local shapes, accessoryCount = {}, 0
			for _, object in ipairs(model and model:GetChildren() or {}) do
				if object:IsA("Shirt") or object:IsA("Pants") or object:IsA("ShirtGraphic") or object:IsA("CharacterMesh") then
					if object:IsA("CharacterMesh") then
						shapes[object.BodyPart.Name] = true
					end
					local copy = object:Clone()
					copy.Parent = character
					table.insert(state.added, copy)
				elseif object:IsA("Accessory") then
					accessoryCount += 1
					attach(character, object)
				end
			end

			local missing = math.max(#look.items - accessoryCount, 0)
			for _, limb in ipairs(LIMBS) do
				if look.parts[limb] and model then
					if isR15 then
						for _, name in ipairs(COLOR_PARTS[limb .. "Color3"]) do
							swapMesh(character:FindFirstChild(name), model:FindFirstChild(name))
						end
					elseif not shapes[limb] then
						missing += 1
					end
				end
			end

			for key, hex in pairs(look.colors) do
				local color = Color3.fromHex(hex)
				for _, name in ipairs(COLOR_PARTS[key .. "3"]) do
					local part = character:FindFirstChild(name)
					if part then
						state.colors[part] = state.colors[part] or part.Color
						part.Color = color
					end
				end
				if key == "HeadColor" and state.head then
					state.head.Color = color
				end
			end

			return missing
		end

		-- Returns true and how many items didn't fit, false and a reason,
		-- or nil if a newer change took over while this one was loading
		local function wearAvatar()
			local character = LocalPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local head = character and character:FindFirstChild("Head")
			if not humanoid or not head then
				return false, "Your character isn't loaded"
			end

			buildId += 1
			local id = buildId
			local model = nil
			if next(look.parts) or #look.items > 0 then
				local ok, result, key = pcall(buildModel, look, humanoid.RigType)
				if id ~= buildId then
					if ok and result and result ~= built.model then
						result:Destroy()
					end
					return nil
				end
				if not ok or not result then
					return false, "Roblox couldn't load that item, so it was left out"
				end
				if result ~= built.model then
					if built.model then
						built.model:Destroy()
					end
					built.key, built.model = key, result
				end
				model = result
			end
			if character ~= LocalPlayer.Character then
				return false, "You respawned, try again"
			end

			avatarOn = true
			currentSkin = nil
			local missing = dress(character, humanoid, head, model, look)

			if look.face then
				avatarFace = true
				currentFace = look.face.texture
			elseif avatarFace then
				avatarFace = false
				resetFace()
			end
			applyFace()

			return true, missing
		end

		-- ---- Avatar tab ----

		local ACCENT, IDLE, BUTTON = Color3.fromRGB(88, 101, 242), Color3.fromRGB(34, 38, 48), Color3.fromRGB(42, 47, 60)
		local WHITE, GREY = Color3.fromRGB(240, 244, 255), Color3.fromRGB(150, 158, 178)

		local function style(object, position, size, parent)
			object.Position = position
			object.Size = size
			object.BackgroundColor3 = BUTTON
			object.BorderSizePixel = 0
			object.TextColor3 = WHITE
			object.TextSize = 11
			object.Font = Enum.Font.GothamBold
			object.Parent = parent
			addCorner(object, 6)
			return object
		end

		local function makeButton(text, position, size, parent, onClick)
			local button = Instance.new("TextButton")
			button.Text = text
			button.TextTruncate = Enum.TextTruncate.AtEnd
			style(button, position, size, parent)
			if onClick then
				button.MouseButton1Click:Connect(onClick)
			end
			return button
		end

		local function makeBox(placeholder, position, size, parent)
			local box = Instance.new("TextBox")
			box.PlaceholderText = placeholder
			box.Text = ""
			box.ClearTextOnFocus = false
			box.ClipsDescendants = true
			style(box, position, size, parent)
			box.Font = Enum.Font.Gotham
			return box
		end

		local function makeScroll(position, size, parent)
			local scroll = Instance.new("ScrollingFrame")
			scroll.Position = position
			scroll.Size = size
			scroll.BackgroundTransparency = 1
			scroll.BorderSizePixel = 0
			scroll.ScrollBarThickness = 4
			scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
			scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
			scroll.Parent = parent
			return scroll
		end

		local function makeGrid(scroll, width, height)
			local layout = Instance.new("UIGridLayout")
			layout.CellSize = UDim2.new(0, width, 0, height)
			layout.CellPadding = UDim2.new(0, 6, 0, 6)
			layout.SortOrder = Enum.SortOrder.LayoutOrder
			layout.Parent = scroll
			local padding = Instance.new("UIPadding")
			padding.PaddingTop = UDim.new(0, 2)
			padding.PaddingLeft = UDim.new(0, 2)
			padding.Parent = scroll
		end

		local function clearButtons(parent)
			for _, child in ipairs(parent:GetChildren()) do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end
		end

		local Status = Instance.new("TextLabel")
		Status.Size = UDim2.new(1, -16, 0, 14)
		Status.Position = UDim2.new(0, 8, 0, 28)
		Status.BackgroundTransparency = 1
		Status.Text = "Tip: Copy Player with an empty box starts from your own avatar"
		Status.TextColor3 = GREY
		Status.TextSize = 11
		Status.TextTruncate = Enum.TextTruncate.AtEnd
		Status.Font = Enum.Font.Gotham
		Status.Parent = AvatarPage

		local function say(text)
			Status.Text = text
		end

		local views, viewButtons = {}, {}
		local refresh
		local wornCount = 0
		local VIEW_NAMES = { "Items", "Wearing", "Body", "Outfits" }

		local function showView(selected)
			for name, view in pairs(views) do
				local active = name == selected
				view.Visible = active
				viewButtons[name].BackgroundColor3 = active and ACCENT or IDLE
				viewButtons[name].TextColor3 = active and WHITE or GREY
			end
		end

		for index, name in ipairs(VIEW_NAMES) do
			local view = Instance.new("Frame")
			view.Size = UDim2.new(1, -16, 1, -50)
			view.Position = UDim2.new(0, 8, 0, 46)
			view.BackgroundTransparency = 1
			view.Parent = AvatarPage
			views[name] = view
			viewButtons[name] = makeButton(name, UDim2.new((index - 1) / 5, 9 - index, 0, 0), UDim2.new(1 / 5, -7, 0, 24), AvatarPage, function()
				showView(name)
			end)
		end
		local PowerBtn = makeButton("Avatar: OFF", UDim2.new(4 / 5, 4, 0, 0), UDim2.new(1 / 5, -12, 0, 24), AvatarPage)

		-- Wearing view
		makeButton("Clear All", UDim2.new(0, 0, 0, 0), UDim2.new(0, 80, 0, 24), views.Wearing, function()
			look = emptyLook()
			lastGood = emptyLook()
			stopAvatar()
			restore()
			applyFace()
			say("Cleared. Back to your game character.")
		end)
		local KeepBtn = makeButton("Keep Game Outfit: OFF", UDim2.new(0, 86, 0, 0), UDim2.new(0, 150, 0, 24), views.Wearing, function()
			look.keep = not look.keep
			if avatarOn then
				updateAvatar(look.keep and "Wearing it over your game outfit" or "Game outfit hidden")
			else
				refresh()
			end
		end)
		local WearingHint = Instance.new("TextLabel")
		WearingHint.Size = UDim2.new(1, 0, 0, 14)
		WearingHint.Position = UDim2.new(0, 0, 0, 28)
		WearingHint.BackgroundTransparency = 1
		WearingHint.TextColor3 = GREY
		WearingHint.TextSize = 11
		WearingHint.Font = Enum.Font.Gotham
		WearingHint.Parent = views.Wearing
		local WearingScroll = makeScroll(UDim2.new(0, 0, 0, 46), UDim2.new(1, 0, 1, -46), views.Wearing)
		makeGrid(WearingScroll, 62, 62)

		-- Body view (buttons are filled in by refresh)
		local HeadlessBtn = makeButton("Headless: OFF", UDim2.new(1 / 3, 2, 0, 0), UDim2.new(1 / 3, -4, 0, 24), views.Body)

		local thumbs = {}

		local function thumbUrl(kind, id)
			return string.format("rbxthumb://type=%s&id=%s&w=150&h=150", kind, id)
		end

		local function makeThumb(parent, image, order, name, onClick)
			local thumb = Instance.new("ImageButton")
			thumb.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
			thumb.BorderSizePixel = 0
			thumb.Image = image
			thumb.LayoutOrder = order
			thumb.Parent = parent
			addCorner(thumb, 6)
			thumb.MouseEnter:Connect(function()
				say(name)
			end)
			thumb.MouseButton1Click:Connect(onClick)
			return thumb
		end

		Share.showCount = function()
			local text = wornCount > 0 and "Tap an item to take it off" or "Nothing on yet"
			if Share.on then
				if Share.count == 0 then
					text ..= "  -  No other Blizzard users here yet"
				else
					text ..= "  -  Sharing with " .. Share.count .. (Share.count == 1 and " Blizzard user here" or " Blizzard users here")
				end
			end
			WearingHint.Text = text
		end

		-- Redraws everything that depends on the current look
		refresh = function()
			PowerBtn.Text = avatarOn and "Avatar: ON" or "Avatar: OFF"
			PowerBtn.BackgroundColor3 = avatarOn and Color3.fromRGB(28, 110, 70) or BUTTON
			KeepBtn.Text = look.keep and "Keep Game Outfit: ON" or "Keep Game Outfit: OFF"
			KeepBtn.BackgroundColor3 = look.keep and ACCENT or BUTTON
			HeadlessBtn.Text = look.headless and "Headless: ON" or "Headless: OFF"
			HeadlessBtn.BackgroundColor3 = look.headless and ACCENT or BUTTON

			for thumb, info in pairs(thumbs) do
				info.outline.Enabled = info.entries ~= nil and isWorn(info.entries)
			end

			clearButtons(WearingScroll)
			local count = 0
			local function addWorn(kind, item, image)
				count += 1
				local name = item.name or kind
				makeThumb(WearingScroll, image or thumbUrl("Asset", item.id), count, name, function()
					removeEntries({ { kind = kind, id = item.id } })
					updateAvatar("Took off " .. name)
				end)
			end
			if look.face then
				addWorn("Face", look.face, look.face.texture)
			end
			for _, kind in ipairs({ "Head", "Shirt", "Pants", "TShirt", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }) do
				if look.parts[SLOTS[kind]] then
					addWorn(kind, look.parts[SLOTS[kind]])
				end
			end
			for _, item in ipairs(look.items) do
				addWorn("Accessory", item)
			end
			wornCount = count
			Share.showCount()
		end

		updateAvatar = function(message)
			say("Loading...")
			local ok, detail = wearAvatar()
			if ok == nil then
				return
			end
			if ok then
				lastGood = copyLook(look)
				if detail > 0 then
					message ..= string.format(" (%d item(s) don't fit this body type)", detail)
				end
				say(message)
			else
				look = copyLook(lastGood)
				say(detail)
			end
			refresh()
		end

		local function toggleEntries(entries, name)
			if #entries == 0 then
				say("There's nothing wearable in that")
			elseif isWorn(entries) then
				removeEntries(entries)
				updateAvatar("Took off " .. name)
			else
				say("Loading...")
				for _, entry in ipairs(entries) do
					if entry.kind == "Face" then
						entry.texture = entry.texture or textureFromId(entry.id)
					end
				end
				addEntries(entries)
				updateAvatar("Added " .. name)
			end
		end

		-- ---- Finding items ----

		local function entriesFromList(list)
			local entries = {}
			for _, item in ipairs(list or {}) do
				local kind = typeName(item.AssetType)
				if kind and wearable(kind) then
					table.insert(entries, { kind = kind, id = toId(item.Id), name = item.Name })
				end
			end
			return entries
		end

		-- Returns the bundle's wearable items and its name
		local function loadBundle(id)
			local ok, details = pcall(callAsync, AvatarEditorService, "GetItemDetails", tonumber(id), Enum.AvatarItemType.Bundle)
			if ok and details and details.BundledItems then
				return entriesFromList(details.BundledItems), details.Name
			end
			ok, details = pcall(function()
				return AssetService:GetBundleDetailsAsync(tonumber(id))
			end)
			if ok and details then
				return entriesFromList(details.Items), details.Name
			end
			return nil
		end

		-- Accepts a plain ID or a catalog / bundle link
		local function loadFromId(text)
			local bundleId = text:match("bundles?/(%d+)")
			local id = bundleId or text:match("catalog/(%d+)") or text:match("%d+")
			if not id then
				return nil
			end
			if not bundleId then
				local ok, info = pcall(callAsync, MarketplaceService, "GetProductInfo", tonumber(id), Enum.InfoType.Asset)
				if ok and info then
					local kind = typeNames[info.AssetTypeId]
					-- Images (1) and decals (13) can be used as a face
					if info.AssetTypeId == 1 or info.AssetTypeId == 13 then
						kind = "Face"
					end
					if kind and wearable(kind) then
						return { { kind = kind, id = toId(id), name = info.Name } }, info.Name
					end
				end
			end
			return loadBundle(id)
		end

		local ItemBox = makeBox("Search words, item ID or link, or username", UDim2.new(0, 0, 0, 0), UDim2.new(1, -110, 0, 26), views.Items)
		local FilterBtn = makeButton("Type: All", UDim2.new(1, -104, 0, 0), UDim2.new(0, 104, 0, 26), views.Items)
		local ItemScroll = makeScroll(UDim2.new(0, 0, 0, 62), UDim2.new(1, 0, 1, -62), views.Items)
		makeGrid(ItemScroll, 62, 62)
		local FilterScroll = makeScroll(UDim2.new(0, 0, 0, 62), UDim2.new(1, 0, 1, -62), views.Items)
		makeGrid(FilterScroll, 98, 24)
		FilterScroll.Visible = false

		local FILTERS = {
			{ name = "All" },
			{ name = "Hair", assets = { "HairAccessory" } },
			{ name = "Hats", assets = { "Hat" } },
			{ name = "Heads", bundles = { "DynamicHead", "DynamicHeadAvatar" } },
			{ name = "Bodies", bundles = { "BodyParts" } },
			{ name = "Shirts", assets = { "Shirt" } },
			{ name = "Pants", assets = { "Pants" } },
			{ name = "T-Shirts", assets = { "TShirt" } },
			{ name = "Face Items", assets = { "FaceAccessory" } },
			{ name = "Back", assets = { "BackAccessory" } },
			{ name = "Neck", assets = { "NeckAccessory" } },
			{ name = "Shoulder", assets = { "ShoulderAccessory" } },
			{ name = "Front", assets = { "FrontAccessory" } },
			{ name = "Waist", assets = { "WaistAccessory" } },
			{ name = "3D Clothes", assets = { "TShirtAccessory", "ShirtAccessory", "PantsAccessory", "JacketAccessory", "SweaterAccessory", "ShortsAccessory", "DressSkirtAccessory" } },
			{ name = "3D Shoes", bundles = { "Shoes" } },
		}
		local filter = FILTERS[1]
		local searchId = 0

		local function toEnums(enum, names)
			local list = {}
			for _, name in ipairs(names) do
				table.insert(list, enum[name])
			end
			return list
		end

		local function showResults(pages, id, shown)
			for _, item in ipairs(pages:GetCurrentPage()) do
				local isBundle = typeName(item.ItemType) == "Bundle"
				local entries
				if isBundle then
					entries = item.BundledItems and entriesFromList(item.BundledItems)
				else
					entries = entriesFromList({ item })
				end

				-- Skip emotes, gear and animations. Unopened bundles load on tap.
				if not entries and typeName(item.BundleType) ~= "Animations" or entries and #entries > 0 then
					shown += 1
					local info = { entries = entries }
					local thumb = makeThumb(ItemScroll, thumbUrl(isBundle and "BundleThumbnail" or "Asset", toId(item.Id)), shown, item.Name, function()
						info.entries = info.entries or loadBundle(toId(item.Id)) or {}
						toggleEntries(info.entries, item.Name)
					end)
					info.outline = Instance.new("UIStroke")
					info.outline.Color = Color3.fromRGB(0, 255, 140)
					info.outline.Thickness = 2
					info.outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					info.outline.Enabled = entries ~= nil and isWorn(entries)
					info.outline.Parent = thumb
					thumbs[thumb] = info
				end
			end

			if not pages.IsFinished then
				local more
				more = makeButton("More", UDim2.new(), UDim2.new(), ItemScroll, function()
					more:Destroy()
					local ok = pcall(function()
						pages:AdvanceToNextPageAsync()
					end)
					if id ~= searchId then
						return
					end
					if ok then
						showResults(pages, id, shown)
					else
						say("Couldn't load more. Wait a bit and search again.")
					end
				end)
				more.LayoutOrder = shown + 1
			end
			return shown
		end

		local function search()
			searchId += 1
			local id = searchId
			FilterScroll.Visible = false
			ItemScroll.Visible = true
			ItemScroll.CanvasPosition = Vector2.new(0, 0)
			table.clear(thumbs)
			clearButtons(ItemScroll)
			say("Searching...")

			local ok, pages = pcall(function()
				local params = CatalogSearchParams.new()
				params.SearchKeyword = ItemBox.Text
				params.IncludeOffSale = true
				if filter.assets then
					params.AssetTypes = toEnums(Enum.AvatarAssetType, filter.assets)
				end
				if filter.bundles then
					params.BundleTypes = toEnums(Enum.BundleType, filter.bundles)
				end
				return callAsync(AvatarEditorService, "SearchCatalog", params)
			end)
			if id ~= searchId then
				return
			end
			if not ok or not pages then
				say("Search failed. Wait a bit, or paste an item ID instead.")
				return
			end
			say(showResults(pages, id, 0) > 0 and "Tap an item to wear it, tap again to take it off" or "Nothing found")
		end

		for index, option in ipairs(FILTERS) do
			local button = makeButton(option.name, UDim2.new(), UDim2.new(), FilterScroll, function()
				filter = option
				FilterBtn.Text = "Type: " .. option.name
				search()
			end)
			button.LayoutOrder = index
		end
		FilterBtn.MouseButton1Click:Connect(function()
			FilterScroll.Visible = not FilterScroll.Visible
			ItemScroll.Visible = not FilterScroll.Visible
		end)

		ItemBox.FocusLost:Connect(function(enterPressed)
			if enterPressed then
				search()
			end
		end)
		makeButton("Search", UDim2.new(0, 0, 0, 32), UDim2.new(1 / 3, -4, 0, 24), views.Items, search)

		makeButton("Add ID / Link", UDim2.new(1 / 3, 2, 0, 32), UDim2.new(1 / 3, -4, 0, 24), views.Items, function()
			if not ItemBox.Text:match("%d") then
				say("Paste an item ID or catalog link in the box first")
				return
			end
			say("Looking up item...")
			local entries, name = loadFromId(ItemBox.Text)
			if entries then
				toggleEntries(entries, name or "item")
			else
				say("That ID isn't something you can wear")
			end
		end)

		-- ---- Copying a player ----

		local function findUserId(text)
			if text == "" then
				return LocalPlayer.UserId
			end
			if text:match("^%d+$") then
				return tonumber(text)
			end
			for _, player in ipairs(Players:GetPlayers()) do
				if player.Name:lower() == text:lower() or player.DisplayName:lower() == text:lower() then
					return player.UserId
				end
			end
			return callAsync(Players, "GetUserIdFromName", text)
		end

		local function lookFromDescription(description)
			local new = emptyLook()
			for _, property in pairs(SLOTS) do
				if description[property] ~= 0 then
					new.parts[property] = { id = toId(description[property]) }
				end
			end
			for _, key in ipairs(COLOR_KEYS) do
				new.colors[key] = description[key]:ToHex()
			end
			if description.Face ~= 0 then
				local id = toId(description.Face)
				new.face = { id = id, texture = textureFromId(id) }
			end

			local accessories = description:GetAccessories(true)
			table.sort(accessories, function(a, b)
				return (a.Order or 0) < (b.Order or 0)
			end)
			for _, info in ipairs(accessories) do
				table.insert(new.items, {
					id = toId(info.AssetId),
					type = info.AccessoryType.Name,
					layered = info.IsLayered or nil,
					puffiness = info.Puffiness,
				})
			end

			-- Remember any position, rotation or size tweaks the player made
			for _, child in ipairs(description:GetChildren()) do
				if child:IsA("AccessoryDescription") and not child.IsLayered then
					for _, item in ipairs(new.items) do
						if item.id == toId(child.AssetId) then
							item.adjust = {}
							for _, property in ipairs({ "Position", "Rotation", "Scale" }) do
								local value = child[property]
								item.adjust[property] = { value.X, value.Y, value.Z }
							end
						end
					end
				end
			end
			return new
		end

		makeButton("Copy Player", UDim2.new(2 / 3, 4, 0, 32), UDim2.new(1 / 3, -4, 0, 24), views.Items, function()
			local text = ItemBox.Text:match("^%s*@?(.-)%s*$")
			say("Loading avatar...")
			local ok, new = pcall(function()
				return lookFromDescription(callAsync(Players, "GetHumanoidDescriptionFromUserId", findUserId(text)))
			end)
			if not ok then
				say("Couldn't find that player")
				return
			end
			look = new
			updateAvatar("Copied " .. (text == "" and "your avatar" or text))
		end)

		-- ---- Body: colors and headless ----

		local PAINT = { { "Whole Body" }, { "Head", "HeadColor" }, { "Torso", "TorsoColor" }, { "Left Arm", "LeftArmColor" }, { "Right Arm", "RightArmColor" }, { "Left Leg", "LeftLegColor" }, { "Right Leg", "RightLegColor" } }
		local paintIndex = 1

		local function paintBody(color)
			local target = PAINT[paintIndex]
			for _, key in ipairs(target[2] and { target[2] } or COLOR_KEYS) do
				look.colors[key] = color:ToHex()
			end
			updateAvatar("Painted " .. target[1]:lower())
		end

		local PaintBtn
		PaintBtn = makeButton("Paint: Whole Body", UDim2.new(0, 0, 0, 0), UDim2.new(1 / 3, -4, 0, 24), views.Body, function()
			paintIndex = paintIndex % #PAINT + 1
			PaintBtn.Text = "Paint: " .. PAINT[paintIndex][1]
		end)

		HeadlessBtn.MouseButton1Click:Connect(function()
			look.headless = not look.headless
			updateAvatar(look.headless and "Headless on" or "Headless off")
		end)

		local ColorBox = makeBox("#FF8800 or 255,136,0", UDim2.new(2 / 3, 4, 0, 0), UDim2.new(1 / 3, -4, 0, 24), views.Body)
		ColorBox.FocusLost:Connect(function()
			local text = ColorBox.Text
			local hex = text:match("^%s*#?(%x%x%x%x%x%x)%s*$")
			local r, g, b = text:match("(%d+)%D+(%d+)%D+(%d+)")
			if hex then
				paintBody(Color3.fromHex(hex))
			elseif r then
				paintBody(Color3.fromRGB(math.min(tonumber(r), 255), math.min(tonumber(g), 255), math.min(tonumber(b), 255)))
			elseif text ~= "" then
				say("Type a color like #FF8800 or 255,136,0")
			end
		end)

		local SwatchScroll = makeScroll(UDim2.new(0, 0, 0, 30), UDim2.new(1, 0, 1, -30), views.Body)
		makeGrid(SwatchScroll, 28, 28)
		local SWATCHES = {
			"FFE4CC", "FFDBAC", "F1C27D", "E0AC69", "D7A06E", "C68642", "A3785A", "8D5524", "6B4226", "4A2C1A", "2E1A12",
			"FF5959", "FF9A3C", "FFE14D", "8CE04F", "2FBF71", "35C9C9", "3FA7FF", "3F5BFF", "8A4FFF", "D24BFF", "FF6FC2",
			"FFFFFF", "C8C8C8", "8C8C8C", "505050", "111111", "F5CD30", "0D69AC", "A4BD47", "7F9F5F", "8B0000", "FFB3D9",
		}
		for index, hex in ipairs(SWATCHES) do
			local swatch = makeButton("", UDim2.new(), UDim2.new(), SwatchScroll, function()
				paintBody(Color3.fromHex(hex))
			end)
			swatch.BackgroundColor3 = Color3.fromHex(hex)
			swatch.LayoutOrder = index
		end

		-- ---- Saved outfits ----

		local outfits = {}
		pcall(function()
			for _, outfit in ipairs(HttpService:JSONDecode(readfile(OUTFIT_FILE))) do
				if outfit.name and outfit.look and outfit.look.parts and outfit.look.items and outfit.look.colors then
					table.insert(outfits, outfit)
				end
			end
		end)

		local function saveOutfits()
			if not writefile then
				return false
			end
			return (pcall(function()
				writefile(OUTFIT_FILE, HttpService:JSONEncode(outfits))
			end))
		end

		local OutfitBox = makeBox("Outfit name", UDim2.new(0, 0, 0, 0), UDim2.new(1, -110, 0, 26), views.Outfits)
		local OutfitScroll = makeScroll(UDim2.new(0, 0, 0, 32), UDim2.new(1, 0, 1, -32), views.Outfits)
		local OutfitLayout = Instance.new("UIListLayout")
		OutfitLayout.Padding = UDim.new(0, 4)
		OutfitLayout.SortOrder = Enum.SortOrder.LayoutOrder
		OutfitLayout.Parent = OutfitScroll

		local function listOutfits()
			clearButtons(OutfitScroll)
			for index, outfit in ipairs(outfits) do
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -8, 0, 28)
				row.BackgroundTransparency = 1
				row.LayoutOrder = index
				row.Parent = OutfitScroll

				makeButton(outfit.name, UDim2.new(0, 0, 0, 0), UDim2.new(1, -66, 1, 0), row, function()
					look = copyLook(outfit.look)
					updateAvatar("Wearing " .. outfit.name)
				end)

				-- Deleting takes two taps
				local deleteBtn
				deleteBtn = makeButton("Delete", UDim2.new(1, -60, 0, 0), UDim2.new(0, 60, 1, 0), row, function()
					if deleteBtn.Text == "Delete" then
						deleteBtn.Text = "Sure?"
						task.delay(3, function()
							deleteBtn.Text = "Delete"
						end)
						return
					end
					table.remove(outfits, table.find(outfits, outfit))
					saveOutfits()
					listOutfits()
					say("Deleted " .. outfit.name)
				end)
			end
		end

		makeButton("Save Outfit", UDim2.new(1, -104, 0, 0), UDim2.new(0, 104, 0, 26), views.Outfits, function()
			if lookIsEmpty() then
				say("Put something on first")
				return
			end
			local name = OutfitBox.Text:match("^%s*(.-)%s*$")
			if name == "" then
				name = "Outfit " .. (#outfits + 1)
			end

			-- Saving with a name you already used replaces that outfit
			local new = { name = name, look = copyLook(look) }
			local replaced = false
			for index, outfit in ipairs(outfits) do
				if outfit.name == name then
					outfits[index] = new
					replaced = true
				end
			end
			if not replaced then
				table.insert(outfits, new)
			end
			local saved = saveOutfits()
			listOutfits()
			say("Saved " .. name .. (saved and "" or " (only until you leave: no file support)"))
		end)

		-- ---- On / off, and staying in sync with the Skins tab ----

		stopAvatar = function()
			avatarOn = false
			buildId += 1
			if avatarFace then
				avatarFace = false
				resetFace()
			end
			refresh()
		end

		PowerBtn.MouseButton1Click:Connect(function()
			if avatarOn then
				stopAvatar()
				restore()
				applyFace()
				say("Back to your game character")
			elseif lookIsEmpty() then
				say("Add an item or copy a player first")
			else
				updateAvatar("Avatar on")
			end
		end)

		-- Picking a face in the Skins tab also changes the custom avatar
		setAvatarFace = function(texture)
			if avatarOn then
				look.parts.Head = nil
				look.headless = false
				look.face = { name = "Face", texture = texture }
				updateAvatar("Face changed")
			end
		end

		-- ---- Sharing: turning a look into a short message and back ----

		local SHARED_PARTS = { "Shirt", "Pants", "GraphicTShirt", "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }

		-- Faces are sent as an ID: "t" for a picture, "d" for a decal thumbnail
		local function packFace(texture)
			local id = texture and texture:match("%d%d%d%d%d+")
			return id and ((texture:find("rbxthumb") and "d" or "t") .. id) or ""
		end

		local function unpackFace(text)
			local kind, id = text:match("^([td])(%d+)$")
			if not kind or #id > 20 then
				return nil
			end
			return kind == "t" and "rbxassetid://" .. id or string.format("rbxthumb://type=Asset&id=%s&w=420&h=420", id)
		end

		-- What you have on right now: { parts, items, colors, face, flags, skin }
		Share.current = function()
			local parts, items, colors, skin, flags = {}, {}, {}, {}, 0
			local face = packFace(currentFace)
			if avatarOn then
				for _, property in ipairs(SHARED_PARTS) do
					if look.parts[property] then
						table.insert(parts, { property, look.parts[property].id })
					end
				end
				for _, item in ipairs(look.items) do
					local tweak = {}
					for _, property in ipairs(item.adjust and { "Position", "Rotation", "Scale" } or {}) do
						for axis = 1, 3 do
							table.insert(tweak, math.round(item.adjust[property][axis] * 1000) / 1000)
						end
					end
					table.insert(items, { item.id, item.type, item.layered and 1 or 0, item.puffiness or -1, tweak })
				end
				for _, key in ipairs(next(look.colors) and COLOR_KEYS or {}) do
					table.insert(colors, look.colors[key] or "")
				end
				flags = 1 + (look.headless and 2 or 0) + (look.keep and 4 or 0)
			elseif currentSkin then
				local isExtra = currentSkin.Parent and currentSkin.Parent.Name == "Skins"
				skin = isExtra and { currentSkin.Parent.Parent.Name, currentSkin.Name } or { currentSkin.Name }
			end
			return { parts, items, colors, face, flags, skin }
		end

		-- Messages come from other people, so only accept exactly what we expect
		local function isId(value)
			return type(value) == "string" and #value <= 20 and value:match("^%d+$") ~= nil
		end

		local accessoryTypes = {}
		for _, name in pairs(ACCESSORIES) do
			accessoryTypes[name] = true
		end

		local function unpackLook(data)
			local new = emptyLook()
			for _, part in ipairs(data[1]) do
				if table.find(SHARED_PARTS, part[1]) and isId(part[2]) then
					new.parts[part[1]] = { id = part[2] }
				end
			end
			for index, item in ipairs(data[2]) do
				if index <= 30 and isId(item[1]) and accessoryTypes[item[2]] then
					local entry = { id = item[1], type = item[2], layered = item[3] == 1 or nil }
					if type(item[4]) == "number" and item[4] >= 0 and item[4] <= 1 then
						entry.puffiness = item[4]
					end
					local tweak, fine = item[5], type(item[5]) == "table" and #item[5] == 9
					for axis = 1, fine and 9 or 0 do
						local limit = axis <= 3 and 1 or axis <= 6 and 360 or 2
						local value = tweak[axis]
						fine = fine and type(value) == "number" and math.abs(value) <= limit and (axis <= 6 or value >= 0.3)
					end
					if fine then
						entry.adjust = {
							Position = { tweak[1], tweak[2], tweak[3] },
							Rotation = { tweak[4], tweak[5], tweak[6] },
							Scale = { tweak[7], tweak[8], tweak[9] },
						}
					end
					table.insert(new.items, entry)
				end
			end
			for index, key in ipairs(COLOR_KEYS) do
				local hex = data[3][index]
				if type(hex) == "string" and hex:match("^%x%x%x%x%x%x$") then
					new.colors[key] = hex
				end
			end
			new.headless = data[5] % 4 >= 2
			new.keep = data[5] % 8 >= 4
			return new
		end

		local function findSkin(names)
			local skin = characters and type(names[1]) == "string" and characters:FindFirstChild(names[1])
			if skin and type(names[2]) == "string" then
				local extras = skin:FindFirstChild("Skins")
				skin = extras and extras:FindFirstChild(names[2])
			end
			return skin and skin:FindFirstChild("Clothes") and skin or nil
		end

		-- ---- Sharing: dressing other players on your screen ----

		-- Each player's changes are kept apart, so they can be undone one by one
		local others = {}

		local function withState(theirs, work)
			local mine = state
			state = theirs
			pcall(work)
			theirs, state = state, mine
			return theirs
		end

		Share.undress = function(player)
			local entry = others[player]
			if entry then
				others[player] = nil
				entry.gone = true
				withState(entry.state, restore)
			end
		end

		-- Returns false if their character isn't loaded yet
		Share.dress = function(player, data)
			Share.undress(player)
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local head = character and character:FindFirstChild("Head")
			if not humanoid or not head then
				return false
			end

			local ok, theirLook = pcall(unpackLook, data)
			if not ok then
				return true
			end
			local skin = data[5] == 0 and findSkin(data[6])
			local texture = unpackFace(data[4])
			if not skin and not texture and not theirLook.headless and not next(theirLook.parts)
				and #theirLook.items == 0 and not next(theirLook.colors) then
				return true
			end
			local entry = { state = nil }
			others[player] = entry

			local model = nil
			if not skin and (next(theirLook.parts) or #theirLook.items > 0) then
				local built2, result = pcall(buildModel, theirLook, humanoid.RigType)
				if not built2 or not result then
					return true
				end
				model = result
			end

			if not entry.gone and player.Character == character then
				entry.state = withState(nil, function()
					if skin then
						wear(skin, character)
					else
						dress(character, humanoid, head, model, theirLook)
					end
					wearFace(character, texture)
				end)
			end
			if model and model ~= built.model then
				model:Destroy()
			end
			return true
		end

		-- Running the script again puts your game character back first
		ScreenGui.Destroying:Connect(function()
			avatarOn = false
			buildId += 1
			restore()
			restoreFace()
			for player in pairs(others) do
				Share.undress(player)
			end
		end)

		listOutfits()
		showView("Items")
		refresh()
	end

	-- If the Avatar tab ever fails to load, the rest of the menu still works
	local avatarOk, avatarError = pcall(buildAvatarTab)
	if not avatarOk then
		addLog("Avatar tab failed to load: " .. tostring(avatarError), Color3.fromRGB(255, 120, 120))
	end

	-- Put the skin back on after respawning (stops once the menu is closed)
	local connection
	connection = LocalPlayer.CharacterAdded:Connect(function()
		if not SkinScroll:IsDescendantOf(game) then
			connection:Disconnect()
			return
		end
		state = nil
		task.wait(1.5)
		if avatarOn then
			updateAvatar("Avatar back on after respawning")
		elseif currentSkin then
			wear(currentSkin)
		end
		applyFace()
	end)
end

-- ========================
-- NAME CHANGER (client side only)
-- ========================
do
	local UserInputService = game:GetService("UserInputService")

	local customName, customColor, customFont = nil, nil, nil
	local originals = setmetatable({}, { __mode = "k" })

	-- Your name tag: Workspace.<username>.Head.NameGUI.name
	local function getNameLabel(character)
		character = character or LocalPlayer.Character
		local head = character and character:FindFirstChild("Head")
		local gui = head and head:FindFirstChild("NameGUI")
		local label = gui and gui:FindFirstChild("name")
		if label and label:IsA("TextLabel") then
			return label
		end
		return gui and gui:FindFirstChildWhichIsA("TextLabel", true)
	end

	-- Paints a name tag, remembering in store how it looked before
	local function paintTag(label, store, name, color, font)
		if not label or not (name or color or font) then
			return
		end

		if not store[label] then
			local gradient = label:FindFirstChildOfClass("UIGradient")
			store[label] = {
				text = label.Text,
				color = label.TextColor3,
				rich = label.RichText,
				font = label.FontFace,
				gradient = gradient,
				gradientOn = gradient and gradient.Enabled,
			}
		end
		local original = store[label]

		if font then
			label.Font = font
		end
		-- With only a font picked, the name and its colors stay as they are
		if not name and not color then
			return
		end

		label.RichText = false
		label.Text = name or (original.text:gsub("<[^>]+>", ""))
		label.TextColor3 = color or original.color
		-- A gradient would tint over the chosen color
		if original.gradient then
			original.gradient.Enabled = color == nil and original.gradientOn
		end
	end

	local function restoreTags(store)
		for label, original in pairs(store) do
			label.RichText = original.rich
			label.Text = original.text
			label.TextColor3 = original.color
			label.FontFace = original.font
			if original.gradient then
				original.gradient.Enabled = original.gradientOn
			end
		end
		table.clear(store)
	end

	local function applyName()
		paintTag(getNameLabel(), originals, customName, customColor, customFont)
	end

	-- ---- Sharing names with other Blizzard users ----

	-- A short list of bad words, scrambled so nobody has to read them here
	local BLOCKED = {}
	for word in ("shpx fuvg ovgpu phag avttre avttn snttbg snttl ergneq juber fyhg chffl cravf intvan cbea uragnv encvfg uvgyre anmv xvxr genaal puvax qvyqb oybjwbo betnfz qvpxurnq nffubyr onfgneq xlf xvyylbhefrys wrexbss bayls"):gmatch("%a+") do
		word = word:gsub("%a", function(letter)
			return string.char((string.byte(letter) - 97 + 13) % 26 + 97)
		end)
		table.insert(BLOCKED, word)
	end
	local LOOKALIKES = { ["0"] = "o", ["1"] = "i", ["3"] = "e", ["4"] = "a", ["5"] = "s", ["7"] = "t", ["!"] = "i" }

	-- Returns the name if it's fine to show to other people, or nil
	Share.cleanName = function(text)
		if type(text) ~= "string" or #text > 120 or not utf8.len(text) then
			return nil
		end
		-- Plain letters, numbers, simple marks and emoji only
		local kept, count = {}, 0
		for _, code in utf8.codes(text) do
			local symbol = utf8.char(code)
			local emoji = code >= 0x1F300 and code <= 0x1FAFF or code >= 0x2600 and code <= 0x27BF or code == 0x2B50 or code == 0xFE0F or code == 0x200D
			if count < 24 and (emoji or symbol:match("^[%w _%-!']$")) then
				count += 1
				table.insert(kept, symbol)
			end
		end
		local name = table.concat(kept):match("^%s*(.-)%s*$")
		if name == "" then
			return nil
		end

		local letters = name:lower():gsub(".", LOOKALIKES):gsub("[^a-z]", "")
		-- Also check with stretched letters squeezed: "hellllo" becomes "helo" and "hello"
		local squeezed, doubled = "", ""
		for letter in letters:gmatch(".") do
			if squeezed:sub(-1) ~= letter then
				squeezed ..= letter
			end
			if doubled:sub(-2) ~= letter .. letter then
				doubled ..= letter
			end
		end
		for _, word in ipairs(BLOCKED) do
			-- Short ones only count as a whole word, so "skyscraper" is fine
			if #word <= 3 then
				for whole in name:lower():gmatch("%a+") do
					if whole == word then
						return nil
					end
				end
			elseif doubled:find(word, 1, true) or not word:find("(%a)%1") and squeezed:find(word, 1, true) then
				return nil
			end
		end
		return name
	end

	-- What gets sent: { name, color, font }, or {} if you haven't changed anything
	Share.currentName = function()
		local name = customName and Share.cleanName(customName) or ""
		if name == "" and not customColor and not customFont then
			return {}
		end
		return { name, customColor and customColor:ToHex() or "", customFont and customFont.Name or "" }
	end

	local theirOriginals = setmetatable({}, { __mode = "k" })
	local theirNames = {}

	local function applyTheirNames()
		for player, tag in pairs(theirNames) do
			paintTag(getNameLabel(player.Character), theirOriginals, tag.name, tag.color, tag.font)
		end
	end

	-- Shows another player's shared name, or puts their real one back
	Share.setName = function(player, data)
		local old = theirNames[player]
		if old and old.data == data then
			return
		end
		local label = player.Character and getNameLabel(player.Character)
		if old and label and theirOriginals[label] then
			restoreTags({ [label] = theirOriginals[label] })
			theirOriginals[label] = nil
		end
		theirNames[player] = nil
		if type(data) ~= "table" then
			return
		end

		local tag = { data = data, name = Share.cleanName(data[1]) }
		if type(data[2]) == "string" and data[2]:match("^%x%x%x%x%x%x$") then
			tag.color = Color3.fromHex(data[2])
		end
		if type(data[3]) == "string" and data[3]:match("^%w+$") then
			pcall(function()
				tag.font = Enum.Font[data[3]]
			end)
		end
		if tag.name or tag.color or tag.font then
			theirNames[player] = tag
			applyTheirNames()
		end
	end

	-- Running the script again puts everyone's real name back first
	ScreenGui.Destroying:Connect(function()
		table.clear(theirNames)
		customName, customColor, customFont = nil, nil, nil
		restoreTags(theirOriginals)
		restoreTags(originals)
	end)

	local NameBox = Instance.new("TextBox")
	NameBox.Size = UDim2.new(1, -166, 0, 36)
	NameBox.Position = UDim2.new(0, 158, 0, 4)
	NameBox.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
	NameBox.PlaceholderText = "New name (press Enter)"
	NameBox.Text = ""
	NameBox.ClearTextOnFocus = false
	NameBox.TextColor3 = Color3.fromRGB(240, 244, 255)
	NameBox.TextSize = 13
	NameBox.Font = Enum.Font.GothamBold
	NameBox.Parent = NamePage
	addCorner(NameBox, 6)

	local ResetName = Instance.new("TextButton")
	ResetName.Size = UDim2.new(1, -166, 0, 32)
	ResetName.Position = UDim2.new(0, 158, 0, 48)
	ResetName.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
	ResetName.Text = "Reset Name"
	ResetName.TextColor3 = Color3.fromRGB(240, 244, 255)
	ResetName.TextSize = 13
	ResetName.Font = Enum.Font.GothamBold
	ResetName.Parent = NamePage
	addCorner(ResetName, 6)

	local Preview = Instance.new("TextLabel")
	Preview.Size = UDim2.new(1, -166, 0, 32)
	Preview.Position = UDim2.new(0, 158, 0, 92)
	Preview.BackgroundTransparency = 1
	Preview.Text = "Pick a color on the wheel"
	Preview.TextColor3 = Color3.fromRGB(240, 244, 255)
	Preview.TextSize = 13
	Preview.TextTruncate = Enum.TextTruncate.AtEnd
	Preview.Font = Enum.Font.GothamBold
	Preview.Parent = NamePage

	-- Color wheel drawn from small squares, so no image is needed
	local SIZE, CELL = 140, 5
	local RADIUS = SIZE / 2

	local Wheel = Instance.new("Frame")
	Wheel.Size = UDim2.new(0, SIZE, 0, SIZE)
	Wheel.Position = UDim2.new(0, 8, 0, 4)
	Wheel.BackgroundTransparency = 1
	Wheel.Active = true
	Wheel.Parent = NamePage

	local function colorAt(x, y)
		local hue = (math.atan2(y, x) / (2 * math.pi)) % 1
		local saturation = math.min(math.sqrt(x * x + y * y) / RADIUS, 1)
		return Color3.fromHSV(hue, saturation, 1)
	end

	for px = 0, SIZE - CELL, CELL do
		for py = 0, SIZE - CELL, CELL do
			local x, y = px + CELL / 2 - RADIUS, py + CELL / 2 - RADIUS
			if x * x + y * y <= RADIUS * RADIUS then
				local square = Instance.new("Frame")
				square.Size = UDim2.new(0, CELL, 0, CELL)
				square.Position = UDim2.new(0, px, 0, py)
				square.BackgroundColor3 = colorAt(x, y)
				square.BorderSizePixel = 0
				square.Parent = Wheel
			end
		end
	end

	local function updatePreview()
		Preview.Text = customName or LocalPlayer.Name
		Preview.TextColor3 = customColor or Color3.fromRGB(240, 244, 255)
		Preview.Font = customFont or Enum.Font.GothamBold
	end

	-- Font list: every button is written in its own font
	local FontScroll = Instance.new("ScrollingFrame")
	FontScroll.Size = UDim2.new(1, -166, 1, -130)
	FontScroll.Position = UDim2.new(0, 158, 0, 128)
	FontScroll.BackgroundTransparency = 1
	FontScroll.BorderSizePixel = 0
	FontScroll.ScrollBarThickness = 4
	FontScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	FontScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	FontScroll.Parent = NamePage

	local fontGrid = Instance.new("UIGridLayout")
	fontGrid.CellSize = UDim2.new(1 / 3, -6, 0, 26)
	fontGrid.CellPadding = UDim2.new(0, 4, 0, 4)
	fontGrid.SortOrder = Enum.SortOrder.LayoutOrder
	fontGrid.Parent = FontScroll

	local fontButtons = {}

	local function pickFont(font)
		customFont = font
		for button, buttonFont in pairs(fontButtons) do
			local active = buttonFont == (font or "Default")
			button.BackgroundColor3 = active and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(42, 47, 60)
		end
		-- Default puts the game's own font back
		local label = getNameLabel()
		if not font and label and originals[label] then
			label.FontFace = originals[label].font
		end
		updatePreview()
		applyName()
	end

	local function addFontButton(text, font, order)
		local button = Instance.new("TextButton")
		button.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
		button.BorderSizePixel = 0
		button.Text = text
		button.TextColor3 = Color3.fromRGB(240, 244, 255)
		button.TextSize = 13
		button.TextTruncate = Enum.TextTruncate.AtEnd
		button.Font = font or Enum.Font.GothamBold
		button.LayoutOrder = order
		button.Parent = FontScroll
		addCorner(button, 6)
		fontButtons[button] = font or "Default"
		button.MouseButton1Click:Connect(function()
			pickFont(font)
		end)
	end

	addFontButton("Game Font", nil, 0)
	local FONTS = {
		"Bangers", "LuckiestGuy", "FredokaOne", "Creepster", "PermanentMarker", "Arcade", "IndieFlower", "AmaticSC",
		"Cartoon", "SciFi", "Fantasy", "GrenzeGotisch", "Fondamento", "SpecialElite", "PatrickHand", "Kalam", "DenkOne",
		"Michroma", "Sarpanch", "Jura", "Oswald", "Highway", "Bodoni", "Garamond", "Antique", "Merriweather",
		"JosefinSans", "Nunito", "TitilliumWeb", "Ubuntu", "GothamBold", "GothamBlack", "BuilderSansExtraBold",
		"RobotoCondensed", "RobotoMono", "Code", "SourceSansBold", "ArialBold", "Legacy",
	}
	-- Short labels for the ones too long to fit on a button
	local FONT_LABELS = {
		PermanentMarker = "Marker", SpecialElite = "Typewriter", GrenzeGotisch = "Gothic", BuilderSansExtraBold = "Builder",
		RobotoCondensed = "Condensed", RobotoMono = "Mono", SourceSansBold = "Source Sans", TitilliumWeb = "Titillium",
	}
	for order, name in ipairs(FONTS) do
		-- Skips any font this version of Roblox doesn't have
		local ok, font = pcall(function()
			return Enum.Font[name]
		end)
		if ok and font then
			-- "LuckiestGuy" shows as "Luckiest Guy"
			addFontButton(FONT_LABELS[name] or (name:gsub("(%l)(%u)", "%1 %2")), font, order)
		end
	end

	local function pick(position)
		local x = position.X - (Wheel.AbsolutePosition.X + RADIUS)
		local y = position.Y - (Wheel.AbsolutePosition.Y + RADIUS)
		customColor = colorAt(x, y)
		updatePreview()
		applyName()
	end

	local function isPress(input)
		return input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
	end

	local dragging = false
	Wheel.InputBegan:Connect(function(input)
		if isPress(input) then
			local offset = Vector2.new(input.Position.X, input.Position.Y) - (Wheel.AbsolutePosition + Vector2.new(RADIUS, RADIUS))
			if offset.Magnitude <= RADIUS then
				dragging = true
				pick(input.Position)
			end
		end
	end)

	local moved = UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			pick(input.Position)
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(input)
		if isPress(input) then
			dragging = false
		end
	end)

	NameBox.FocusLost:Connect(function()
		customName = NameBox.Text ~= "" and NameBox.Text or nil
		-- Put the real name back first if the box was emptied
		local label = getNameLabel()
		if label and originals[label] and not customName then
			label.Text = originals[label].text
			label.RichText = originals[label].rich
		end
		updatePreview()
		applyName()
		if customName and Share.on and not Share.cleanName(customName) then
			Preview.Text = "Only you can see that name"
			task.delay(3, updatePreview)
		end
	end)

	ResetName.MouseButton1Click:Connect(function()
		customName, customColor = nil, nil
		pickFont(nil)
		NameBox.Text = ""
		restoreTags(originals)
		updatePreview()
	end)

	-- Re-apply after respawns or if the game changes the tag back
	task.spawn(function()
		while Wheel:IsDescendantOf(game) do
			applyName()
			applyTheirNames()
			task.wait(0.2)
		end
		moved:Disconnect()
		ended:Disconnect()
	end)
end

-- ========================
-- SETTINGS: THEMES AND BACKGROUND
-- ========================
do
	local HttpService = game:GetService("HttpService")
	local InsertService = game:GetService("InsertService")
	local SAVE_FILE = "Blizzard_settings.json"

	local rgb = Color3.fromRGB
	-- Order: window, top bar, button, small button, card, log, accent
	local BASE = { rgb(24, 26, 32), rgb(34, 38, 48), rgb(42, 47, 60), rgb(58, 63, 78), rgb(32, 36, 46), rgb(18, 20, 25), rgb(88, 101, 242) }
	local THEMES = {
		{ name = "Default", colors = BASE },
		{ name = "Ice", colors = { rgb(14, 30, 45), rgb(22, 48, 70), rgb(30, 68, 96), rgb(44, 90, 122), rgb(22, 50, 72), rgb(10, 24, 36), rgb(0, 150, 210) } },
		{ name = "Purple", colors = { rgb(30, 20, 44), rgb(46, 30, 68), rgb(62, 42, 92), rgb(82, 58, 118), rgb(46, 32, 66), rgb(22, 14, 34), rgb(155, 89, 230) } },
		{ name = "Red", colors = { rgb(36, 18, 20), rgb(56, 26, 30), rgb(78, 36, 42), rgb(104, 52, 58), rgb(56, 28, 32), rgb(26, 12, 14), rgb(215, 60, 70) } },
		{ name = "Black", colors = { rgb(8, 8, 8), rgb(16, 16, 16), rgb(28, 28, 28), rgb(44, 44, 44), rgb(20, 20, 20), rgb(4, 4, 4), rgb(90, 90, 90) } },
	}

	local settings = { theme = "Default", kind = nil, value = nil }

	-- Theme colors: remember each object's original color and swap it
	local logical = setmetatable({}, { __mode = "k" })
	local applied = setmetatable({}, { __mode = "k" })
	local palette = BASE

	local function paint(object)
		local original = logical[object]
		for index, color in ipairs(BASE) do
			if original == color then
				applied[object] = palette[index]
				object.BackgroundColor3 = palette[index]
				return
			end
		end
		applied[object] = original
	end

	local function watch(object)
		if not object:IsA("GuiObject") or logical[object] then
			return
		end
		logical[object] = object.BackgroundColor3
		paint(object)
		object:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
			local current = object.BackgroundColor3
			-- Ignore our own changes
			if current ~= applied[object] then
				logical[object] = current
				paint(object)
			end
		end)
	end

	local function setTheme(name)
		for _, theme in ipairs(THEMES) do
			if theme.name == name then
				settings.theme = name
				palette = theme.colors
				for object in pairs(logical) do
					paint(object)
				end
			end
		end
	end

	local Background = Instance.new("ImageLabel")
	Background.Size = UDim2.new(1, 0, 1, 0)
	Background.BackgroundTransparency = 1
	Background.ImageTransparency = 0.35
	Background.ScaleType = Enum.ScaleType.Crop
	Background.ZIndex = 0
	Background.Visible = false
	Background.Parent = MainFrame
	addCorner(Background, 8)

	local function setImage(kind, value)
		local image = nil
		if kind == "decal" then
			image = string.format("rbxthumb://type=Asset&id=%s&w=420&h=420", value)
		elseif kind == "file" and isfile and getcustomasset then
			pcall(function()
				if isfile(value) then
					image = getcustomasset(value)
				end
			end)
		end

		Background.Image = image or ""
		Background.Visible = image ~= nil
		-- Let the picture show through
		TopBar.BackgroundTransparency = image and 0.3 or 0
		LogScroll.BackgroundTransparency = image and 0.4 or 0
		return image ~= nil
	end

	-- Some executors only allow certain file types, so there's a second one to try.
	-- Settings also stay in memory, so running the script again always remembers them.
	local SAVE_FILES = { SAVE_FILE, "Blizzard_settings.txt" }
	local memory = getgenv and getgenv() or shared

	local function save()
		local text = HttpService:JSONEncode(settings)
		pcall(function()
			memory.BlizzardSettings = text
		end)
		for _, file in ipairs(SAVE_FILES) do
			-- Read it back, because some executors fail without saying so
			local ok, stored = pcall(function()
				writefile(file, text)
				return readfile(file)
			end)
			if ok and stored == text then
				return true
			end
		end
		return false
	end

	local function loadSaved()
		local texts = { memory and memory.BlizzardSettings or false }
		for _, file in ipairs(SAVE_FILES) do
			local ok, text = pcall(function()
				return readfile(file)
			end)
			table.insert(texts, ok and text or false)
		end
		for _, text in ipairs(texts) do
			local ok, data = pcall(function()
				return HttpService:JSONDecode(text)
			end)
			if text and ok and type(data) == "table" then
				return data
			end
		end
		return nil
	end

	-- Layout
	local function makeButton(text, position, size)
		local button = Instance.new("TextButton")
		button.Position = position
		button.Size = size
		button.BackgroundColor3 = BASE[3]
		button.BorderSizePixel = 0
		button.Text = text
		button.TextColor3 = rgb(240, 244, 255)
		button.TextSize = 11
		button.Font = Enum.Font.GothamBold
		button.Parent = SettingsPage
		addCorner(button, 6)
		return button
	end

	local Status = Instance.new("TextLabel")
	Status.Size = UDim2.new(1, -16, 0, 16)
	Status.Position = UDim2.new(0, 8, 0, 92)
	Status.BackgroundTransparency = 1
	Status.Text = ""
	Status.TextColor3 = rgb(150, 158, 178)
	Status.TextSize = 11
	Status.TextTruncate = Enum.TextTruncate.AtEnd
	Status.Font = Enum.Font.Gotham
	Status.Parent = SettingsPage

	local function saved(message)
		Status.Text = message .. (save() and " (saved)" or " (until you leave: your executor can't save files)")
	end

	for index, theme in ipairs(THEMES) do
		local button = makeButton(theme.name, UDim2.new((index - 1) / 6, 8 - (index - 1) * 2, 0, 0), UDim2.new(1 / 6, -8, 0, 26))
		button.MouseButton1Click:Connect(function()
			setTheme(theme.name)
			saved(theme.name .. " theme")
		end)
	end

	-- Remembers if the intro should play the next time you run the script
	local IntroBtn = makeButton("", UDim2.new(5 / 6, -2, 0, 0), UDim2.new(1 / 6, -8, 0, 26))
	local function showIntroSetting()
		IntroBtn.Text = INTRO and "Intro: ON" or "Intro: OFF"
		IntroBtn.BackgroundColor3 = INTRO and rgb(28, 110, 70) or BASE[3]
	end
	showIntroSetting()
	IntroBtn.MouseButton1Click:Connect(function()
		INTRO = not INTRO
		settings.intro = INTRO
		showIntroSetting()
		saved(INTRO and "Intro will play every time" or "Intro is off from now on")
	end)

	local ShareBtn = makeButton("", UDim2.new(5 / 6, -2, 0, 32), UDim2.new(1 / 6, -8, 0, 26))
	local function showShareSetting()
		ShareBtn.Text = Share.on and "Share: ON" or "Share: OFF"
		ShareBtn.BackgroundColor3 = Share.on and rgb(28, 110, 70) or BASE[3]
		Share.showCount()
	end
	showShareSetting()
	Share.choose = function(on)
		Share.on, Share.chosen = on, true
		-- The number goes up when more gets shared, so people are asked again
		settings.share, settings.shareAsked = on, 2
		showShareSetting()
		saved(on and "Sharing with Blizzard users here" or "Sharing is off")
	end
	ShareBtn.MouseButton1Click:Connect(function()
		if Share.available then
			Share.choose(not Share.on)
		else
			Status.Text = "Your executor can't share outfits here"
		end
	end)

	local Input = Instance.new("TextBox")
	Input.Size = UDim2.new(5 / 6, -16, 0, 26)
	Input.Position = UDim2.new(0, 8, 0, 32)
	Input.BackgroundColor3 = BASE[3]
	Input.PlaceholderText = "Search words, decal ID, or file name"
	Input.Text = ""
	Input.ClearTextOnFocus = false
	Input.TextColor3 = rgb(240, 244, 255)
	Input.TextSize = 12
	Input.Font = Enum.Font.Gotham
	Input.Parent = SettingsPage
	addCorner(Input, 6)

	local SearchBtn = makeButton("Search Decals", UDim2.new(0, 8, 0, 64), UDim2.new(1 / 3, -8, 0, 26))
	local UseBtn = makeButton("Use ID / File", UDim2.new(1 / 3, 4, 0, 64), UDim2.new(1 / 3, -8, 0, 26))
	local RemoveBtn = makeButton("Remove Image", UDim2.new(2 / 3, 0, 0, 64), UDim2.new(1 / 3, -8, 0, 26))

	local Results = Instance.new("ScrollingFrame")
	Results.Size = UDim2.new(1, -16, 1, -112)
	Results.Position = UDim2.new(0, 8, 0, 110)
	Results.BackgroundTransparency = 1
	Results.BorderSizePixel = 0
	Results.ScrollBarThickness = 4
	Results.CanvasSize = UDim2.new(0, 0, 0, 0)
	Results.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Results.Parent = SettingsPage

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0, 64, 0, 64)
	grid.CellPadding = UDim2.new(0, 6, 0, 6)
	grid.Parent = Results

	local function choose(kind, value)
		if setImage(kind, value) then
			settings.kind, settings.value = kind, value
			saved("Background set")
		else
			setImage(settings.kind, settings.value)
			Status.Text = "Couldn't load that image"
		end
	end

	UseBtn.MouseButton1Click:Connect(function()
		local text = Input.Text:match("^%s*(.-)%s*$")
		if text:match("^%d+$") then
			choose("decal", text)
		elseif text ~= "" then
			choose("file", text)
		end
	end)

	RemoveBtn.MouseButton1Click:Connect(function()
		settings.kind, settings.value = nil, nil
		setImage(nil, nil)
		saved("Image removed")
	end)

	local function searchDecals(query)
		local ids = {}
		-- Roblox's built-in free decal search
		pcall(function()
			local page = InsertService:GetFreeDecalsAsync(query, 0)[1]
			for _, result in ipairs(page.Results) do
				table.insert(ids, result.AssetId)
			end
		end)
		-- Backup: the Creator Store web search
		if #ids == 0 then
			pcall(function()
				local url = "https://apis.roblox.com/toolbox-service/v1/marketplace/13?limit=30&keyword=" .. HttpService:UrlEncode(query)
				for _, result in ipairs(HttpService:JSONDecode(game:HttpGet(url)).data) do
					table.insert(ids, result.id)
				end
			end)
		end
		return ids
	end

	local searching = false
	SearchBtn.MouseButton1Click:Connect(function()
		if searching or Input.Text == "" then
			return
		end
		searching = true
		Status.Text = "Searching..."
		for _, child in ipairs(Results:GetChildren()) do
			if child:IsA("ImageButton") then
				child:Destroy()
			end
		end

		local ids = searchDecals(Input.Text)
		for _, id in ipairs(ids) do
			local thumb = Instance.new("ImageButton")
			thumb.BackgroundColor3 = BASE[5]
			thumb.BorderSizePixel = 0
			thumb.Image = string.format("rbxthumb://type=Asset&id=%d&w=150&h=150", id)
			thumb.Parent = Results
			addCorner(thumb, 6)
			thumb.MouseButton1Click:Connect(function()
				choose("decal", tostring(id))
			end)
		end

		Status.Text = #ids > 0 and "Tap a picture to use it" or "Search returned nothing. You can still paste a decal ID."
		searching = false
	end)

	-- Theme everything in the menu, including things added later
	watch(MainFrame)
	for _, object in ipairs(MainFrame:GetDescendants()) do
		watch(object)
	end
	MainFrame.DescendantAdded:Connect(function(object)
		task.defer(watch, object)
	end)

	-- Load the saved theme
	pcall(function()
		local data = loadSaved()
		if data then
			if data.share == false or data.share and data.shareAsked == 2 then
				Share.on, Share.chosen = data.share == true, true
				settings.share, settings.shareAsked = Share.on, 2
				showShareSetting()
			end
			if data.intro ~= nil then
				INTRO = data.intro == true
				settings.intro = INTRO
				showIntroSetting()
			end
			setTheme(data.theme)
			if data.kind and setImage(data.kind, data.value) then
				settings.kind, settings.value = data.kind, data.value
			end
		end
	end)
end

-- ========================
-- SHARING: see the outfits and custom names of other Blizzard users in your server
-- Everyone who turned it on posts what they changed to a message room only people
-- in this server can work out, then reads what the others posted. Your Roblox
-- username is never sent.
-- ========================
local function startSharing()
	local HttpService = game:GetService("HttpService")
	if game.JobId == "" or not Share.current then
		return
	end

	-- SHA-256, so room and player codes can't be turned back into who or where
	local function sha256(text)
		local band, bxor, bnot = bit32.band, bit32.bxor, bit32.bnot
		local rotate, shift = bit32.rrotate, bit32.rshift
		local constants, state = {}, {}
		local number = 2
		while #constants < 64 do
			local prime = true
			for divisor = 2, math.floor(math.sqrt(number)) do
				if number % divisor == 0 then
					prime = false
					break
				end
			end
			if prime then
				if #state < 8 then
					table.insert(state, math.floor(number ^ (1 / 2) % 1 * 2 ^ 32))
				end
				table.insert(constants, math.floor(number ^ (1 / 3) % 1 * 2 ^ 32))
			end
			number += 1
		end

		local length = #text * 8
		text ..= "\128" .. string.rep("\0", (55 - #text) % 64) .. "\0\0\0\0"
		for index = 3, 0, -1 do
			text ..= string.char(shift(length, index * 8) % 256)
		end

		for block = 1, #text, 64 do
			local words = {}
			for index = 1, 16 do
				local a, b, c, d = string.byte(text, block + index * 4 - 4, block + index * 4 - 1)
				words[index] = a * 2 ^ 24 + b * 2 ^ 16 + c * 2 ^ 8 + d
			end
			for index = 17, 64 do
				local x, y = words[index - 15], words[index - 2]
				local s0 = bxor(rotate(x, 7), rotate(x, 18), shift(x, 3))
				local s1 = bxor(rotate(y, 17), rotate(y, 19), shift(y, 10))
				words[index] = (words[index - 16] + s0 + words[index - 7] + s1) % 2 ^ 32
			end
			local a, b, c, d, e, f, g, h = table.unpack(state)
			for index = 1, 64 do
				local s1 = bxor(rotate(e, 6), rotate(e, 11), rotate(e, 25))
				local pick = bxor(band(e, f), band(bnot(e), g))
				local first = (h + s1 + pick + constants[index] + words[index]) % 2 ^ 32
				local s0 = bxor(rotate(a, 2), rotate(a, 13), rotate(a, 22))
				local most = bxor(band(a, b), band(a, c), band(b, c))
				h, g, f, e, d, c, b, a = g, f, e, (d + first) % 2 ^ 32, c, b, a, (first + s0 + most) % 2 ^ 32
			end
			for index, value in ipairs({ a, b, c, d, e, f, g, h }) do
				state[index] = (state[index] + value) % 2 ^ 32
			end
		end
		return string.format(string.rep("%08x", 8), table.unpack(state))
	end

	local room = SHARE_SERVER .. "/blizzard-" .. sha256("room|" .. game.JobId):sub(1, 40)
	local codes = {}
	local function codeFor(player)
		codes[player.UserId] = codes[player.UserId] or sha256(game.JobId .. "|" .. player.UserId):sub(1, 16)
		return codes[player.UserId]
	end

	local web = request or http_request or (syn and syn.request) or (http and http.request)

	local function post(text)
		if web then
			local answer = web({ Url = room, Method = "POST", Body = text, Headers = { ["Content-Type"] = "text/plain", Firebase = "no" } })
			assert(answer.StatusCode == 200, "post failed")
		else
			game:HttpGet(room .. "/publish?firebase=no&message=" .. HttpService:UrlEncode(text))
		end
	end

	local function read(since)
		local url = room .. "/json?poll=1&since=" .. since
		if web then
			local answer = web({ Url = url, Method = "GET" })
			assert(answer.StatusCode == 200, "read failed")
			return answer.Body
		end
		return game:HttpGet(url)
	end

	Share.available = true

	-- ---- Asking first ----

	if Share.chosen == nil then
		local Card = Instance.new("Frame")
		Card.Size = UDim2.new(1, -40, 0, 178)
		Card.Position = UDim2.new(0, 20, 0, 46)
		Card.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
		Card.BorderSizePixel = 0
		Card.Active = true
		Card.ZIndex = 5
		Card.Parent = ContentFrame
		addCorner(Card, 8)
		local outline = Instance.new("UIStroke")
		outline.Color = Color3.fromRGB(88, 101, 242)
		outline.Thickness = 2
		outline.Parent = Card

		local function addText(text, y, height, size, font)
			local label = Instance.new("TextLabel")
			label.Position = UDim2.new(0, 14, 0, y)
			label.Size = UDim2.new(1, -28, 0, height)
			label.BackgroundTransparency = 1
			label.Text = text
			label.TextWrapped = true
			label.TextColor3 = Color3.fromRGB(240, 244, 255)
			label.TextSize = size
			label.Font = font
			label.Parent = Card
		end
		addText("See each other's outfits and names?", 10, 20, 15, Enum.Font.GothamBold)
		addText("You and other Blizzard users in your server can see each other's skins, custom outfits and custom names. "
			.. "They're sent through ntfy.sh, a free message site. Your Roblox username isn't sent, but the site can see your IP, like any website. "
			.. "You can change this in Settings.", 34, 92, 12, Enum.Font.Gotham)

		local function addChoice(text, x, on)
			local button = Instance.new("TextButton")
			button.Position = UDim2.new(x, x == 0 and 14 or 4, 1, -42)
			button.Size = UDim2.new(0.5, -18, 0, 30)
			button.BackgroundColor3 = on and Color3.fromRGB(28, 110, 70) or Color3.fromRGB(58, 63, 78)
			button.BorderSizePixel = 0
			button.Text = text
			button.TextColor3 = Color3.fromRGB(240, 244, 255)
			button.TextSize = 13
			button.Font = Enum.Font.GothamBold
			button.Parent = Card
			addCorner(button, 6)
			button.MouseButton1Click:Connect(function()
				Card:Destroy()
				Share.choose(on)
			end)
		end
		addChoice("Turn On", 0, true)
		addChoice("No Thanks", 0.5, false)
	end

	-- ---- Sending and reading ----

	-- An outfit is six things (see Share.current) and the custom name is the seventh
	local NO_OUTFIT = HttpService:JSONEncode({ {}, {}, {}, "", 0, {} })
	local NOTHING = HttpService:JSONEncode({ {}, {}, {}, "", 0, {}, {} })
	local latest, latestCount = {}, 0
	local worn, busy = {}, {}
	local lastSent, waiting, since = nil, nil, "all"
	local lastRead, nextRead, nextPost, trouble = -1000, 0, 0, 0

	-- After an error, wait longer each time instead of hammering the site
	local function failed()
		trouble = math.min(trouble + 1, 5)
		local pause = 15 * 2 ^ trouble
		nextRead, nextPost = tick() + pause, tick() + pause
	end

	local function sendMine()
		local current = Share.current()
		current[7] = Share.currentName and Share.currentName() or {}
		local mine = HttpService:JSONEncode(current)
		-- Wait until you stop changing things before sending
		if mine == lastSent or mine ~= waiting then
			waiting = mine
			return
		end
		if tick() < nextPost then
			return
		end
		local message = '["' .. codeFor(LocalPlayer) .. '",' .. mine .. "]"
		if #message > 4000 then
			lastSent = mine
			return
		end
		if pcall(post, message) then
			lastSent, trouble, nextPost = mine, 0, tick() + 5
		else
			failed()
		end
	end

	local function readOthers()
		local ok, body = pcall(read, since)
		if not ok or type(body) ~= "string" then
			failed()
			return
		end
		trouble = 0
		for line in body:gmatch("[^\r\n]+") do
			pcall(function()
				local event = HttpService:JSONDecode(line)
				if event.event ~= "message" then
					return
				end
				since = event.id
				local data = HttpService:JSONDecode(event.message)
				local code, outfit = data[1], data[2]
				if type(code) == "string" and #code == 16 and type(outfit) == "table" then
					if not latest[code] then
						latestCount += 1
					end
					if latest[code] or latestCount <= 200 then
						-- Names are kept apart, so a new name doesn't reload the outfit
						local name = table.remove(outfit, 7)
						latest[code] = { text = HttpService:JSONEncode(outfit), outfit = outfit, name = name }
					end
				end
			end)
		end
	end

	local known = {}
	local function undo(player)
		worn[player] = nil
		Share.undress(player)
		if Share.setName then
			Share.setName(player, nil)
		end
	end

	-- Dresses everyone whose outfit or character changed since last time
	local function dressOthers()
		local count, here = 0, {}
		for _, player in ipairs(Players:GetPlayers()) do
			local found = player ~= LocalPlayer and latest[codeFor(player)]
			if found then
				count += 1
				here[player] = true
				if Share.setName then
					pcall(Share.setName, player, found.name)
				end
				local last = worn[player]
				local changed = not last or last.text ~= found.text or last.character ~= player.Character
				if changed and not busy[player] then
					busy[player] = true
					task.spawn(function()
						local character = player.Character
						local ok, done = pcall(function()
							if found.text == NO_OUTFIT then
								Share.undress(player)
								return true
							end
							return Share.dress(player, found.outfit)
						end)
						if not ok or done then
							worn[player] = { text = found.text, character = character }
						end
						busy[player] = nil
						if not Share.on or not ScreenGui.Parent then
							worn[player] = nil
							Share.undress(player)
						end
					end)
				end
			end
		end
		for player in pairs(known) do
			if not here[player] then
				undo(player)
			end
		end
		known = here
		if count ~= Share.count then
			Share.count = count
			Share.showCount()
		end
	end

	task.spawn(function()
		local wasOn = false
		while ScreenGui.Parent do
			if Share.on then
				wasOn = true
				sendMine()
				-- Check often only when someone else here is sharing
				local gap = Share.count > 0 and 10 or 25
				if tick() >= nextRead and tick() >= lastRead + gap and #Players:GetPlayers() > 1 then
					lastRead = tick()
					readOthers()
				end
				if Share.on then
					dressOthers()
				end
			elseif wasOn then
				-- Turned off: take your outfit down and undress everyone
				wasOn = false
				for player in pairs(known) do
					undo(player)
				end
				known = {}
				if lastSent and lastSent ~= NOTHING then
					pcall(post, '["' .. codeFor(LocalPlayer) .. '",' .. NOTHING .. "]")
				end
				lastSent, waiting, latest, latestCount, since, lastRead = nil, nil, {}, 0, "all", -1000
				Share.count = 0
				Share.showCount()
			end
			task.wait(2)
		end
	end)
end

do
	-- If sharing can't start, the rest of the menu still works
	local ok, problem = pcall(startSharing)
	if not ok then
		addLog("Outfit sharing failed to start: " .. tostring(problem), Color3.fromRGB(255, 120, 120))
	end
end

-- ========================
-- CHRISTMAS DECORATIONS
-- Only decorates: themes and background pictures stay up to the player
-- ========================
local function addChristmas()
	local TweenService = game:GetService("TweenService")

	local SNOW, RED, GREEN, GOLD = Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 105, 105), Color3.fromRGB(125, 230, 135), Color3.fromRGB(255, 214, 92)
	-- Wrapping paper for text: candy stripes, or gold on bright buttons
	local CANDY = { SNOW, RED, SNOW, GREEN }
	local GOLDEN = { SNOW, GOLD }
	local RIBBON_RED, RIBBON_GREEN, RIBBON_GOLD = Color3.fromRGB(214, 48, 58), Color3.fromRGB(38, 150, 76), Color3.fromRGB(240, 186, 60)

	-- Hard-edged stripes between two points (0 to 1). Phase slides them along.
	local function stripes(colors, count, from, to, phase)
		local points = {}
		local width, shift = (to - from) / count, phase % 1
		for index = 0, count do
			local left = math.max(from + (index - shift) * width, from)
			local right = math.min(from + (index + 1 - shift) * width, to)
			if right - left > 0.002 then
				local color = colors[(index + math.floor(phase)) % #colors + 1]
				table.insert(points, ColorSequenceKeypoint.new(#points == 0 and 0 or left + 0.001, color))
				table.insert(points, ColorSequenceKeypoint.new(right, color))
			end
		end
		points[#points] = ColorSequenceKeypoint.new(1, points[#points].Value)
		return ColorSequence.new(points)
	end

	local function addGradient(parent)
		local gradient = Instance.new("UIGradient")
		gradient.Rotation = 25
		gradient.Parent = parent
		return gradient
	end

	local function makeShape(parent, x, y, width, height, color, radius)
		local shape = Instance.new("Frame")
		shape.Position = UDim2.new(0, x, 0, y)
		shape.Size = UDim2.new(0, width, 0, height)
		shape.BackgroundColor3 = color
		shape.BorderSizePixel = 0
		shape.Parent = parent
		if radius then
			addCorner(shape, radius)
		end
		return shape
	end

	local function makeBow(parent, position, color)
		local bow = Instance.new("Frame")
		bow.Position = position
		bow.Size = UDim2.new(0, 22, 0, 12)
		bow.BackgroundTransparency = 1
		bow.ZIndex = 3
		bow.Parent = parent
		makeShape(bow, 0, 1, 11, 8, color, 4).Rotation = 22
		makeShape(bow, 11, 1, 11, 8, color, 4).Rotation = -22
		makeShape(bow, 8, 3, 6, 6, color:Lerp(SNOW, 0.45), 3)
		return bow
	end

	local function makeText(parent, text, position, size, textSize)
		local label = Instance.new("TextLabel")
		label.Position = position
		label.Size = size
		label.BackgroundTransparency = 1
		label.Text = text
		label.TextSize = textSize
		label.TextColor3 = SNOW
		label.Font = Enum.Font.GothamBold
		label.Parent = parent
		return label
	end

	-- ---- Gift-wrapped text ----

	-- Everything in here has its stripes sliding along
	local moving = {}

	-- How bright a color looks, from 0 to 1
	local function brightness(color)
		return 0.3 * color.R + 0.59 * color.G + 0.11 * color.B
	end

	-- Paints stripes across just the words, not the empty space beside them
	local function wrapWords(gradient, source, colors, phase, leftAligned)
		local total, words = source.AbsoluteSize.X, source.TextBounds.X
		local share = total > 0 and words > 0 and math.clamp(words / total, 0.03, 1) or 1
		local count = math.clamp(math.round((words > 0 and words or 60) / 9), 1, 9)
		local from = leftAligned and 0 or (1 - share) / 2
		gradient.Color = stripes(colors, count, from, from + share, phase)
	end

	local tabs = { [MainTabBtn] = true, [TeamersTabBtn] = true, [SkinsTabBtn] = true, [AvatarTabBtn] = true, [NameTabBtn] = true, [LogsTabBtn] = true, [SettingsTabBtn] = true }

	-- A gradient would also tint the button itself, so the striped words go on
	-- a see-through label on top and the button's own words are hidden
	local function wrapButton(button)
		if button.Text == "" or button.TextTransparency == 1 then
			return
		end
		local label = makeText(button, button.Text, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), button.TextSize)
		label.Name = "GiftText"
		label.Font = button.Font
		label.TextTruncate = button.TextTruncate
		button.TextTransparency = 1
		local gradient = addGradient(label)

		-- The open tab gets a bow on its corner
		local bow = tabs[button] and makeBow(button, UDim2.new(1, -16, 0, -6), RIBBON_RED)

		local function paint(phase)
			local bright = brightness(button.BackgroundColor3) > 0.3
			wrapWords(gradient, button, bright and GOLDEN or CANDY, phase or 0, false)
			-- Buttons with grey words (closed tabs) stay a bit dimmer
			label.TextTransparency = brightness(button.TextColor3) < 0.75 and 0.25 or 0
			if bow then
				bow.Visible = button.TextColor3 == SNOW
			end
		end

		button:GetPropertyChangedSignal("Text"):Connect(function()
			label.Text = button.Text
			paint()
		end)
		for _, property in ipairs({ "TextSize", "TextBounds", "AbsoluteSize", "BackgroundColor3", "TextColor3" }) do
			button:GetPropertyChangedSignal(property):Connect(function()
				label.TextSize = button.TextSize
				paint()
			end)
		end
		button.MouseEnter:Connect(function()
			moving[button] = paint
		end)
		button.MouseLeave:Connect(function()
			moving[button] = nil
			paint()
		end)
		paint()
	end

	for _, object in ipairs(MainFrame:GetDescendants()) do
		if object:IsA("TextButton") then
			wrapButton(object)
		end
	end
	MainFrame.DescendantAdded:Connect(function(object)
		if object:IsA("TextButton") then
			task.defer(function()
				if object.Parent then
					wrapButton(object)
				end
			end)
		end
	end)

	-- Title and footer have no background, so they can be striped directly
	TitleLabel.Position = UDim2.new(0, 34, 0, 0)
	TitleLabel.TextColor3 = SNOW
	local titleGradient = addGradient(TitleLabel)
	moving[TitleLabel] = function(phase)
		wrapWords(titleGradient, TitleLabel, CANDY, phase, true)
	end
	makeText(TopBar, "\u{1F384}", UDim2.new(0, 9, 0, 0), UDim2.new(0, 22, 1, 0), 16)
	makeText(TopBar, "\u{1F381}", UDim2.new(0, 102, 0, 0), UDim2.new(0, 22, 1, 0), 15)

	FooterLabel.TextColor3 = SNOW
	local footerGradient = addGradient(FooterLabel)
	local function paintFooter()
		wrapWords(footerGradient, FooterLabel, CANDY, 0, false)
	end
	FooterLabel:GetPropertyChangedSignal("TextBounds"):Connect(paintFooter)
	paintFooter()
	makeText(ContentFrame, "\u{2B50}", UDim2.new(0.5, -72, 1, -18), UDim2.new(0, 16, 0, 16), 11)
	makeText(ContentFrame, "\u{2B50}", UDim2.new(0.5, 56, 1, -18), UDim2.new(0, 16, 0, 16), 11)

	-- ---- Countdown ----

	local function greeting()
		local now = os.date("*t")
		if now.month == 12 and now.day == 25 then
			return "Merry Christmas!"
		elseif now.month == 12 and now.day > 25 then
			return "Happy Holidays!"
		end
		local today = os.time({ year = now.year, month = now.month, day = now.day, hour = 12 })
		local christmas = os.time({ year = now.year, month = 12, day = 25, hour = 12 })
		local days = math.round((christmas - today) / 86400)
		return days == 1 and "1 day until Christmas!" or days .. " days until Christmas!"
	end
	local Countdown = makeText(TopBar, greeting(), UDim2.new(0, 132, 0, 0), UDim2.new(0, 200, 1, 0), 12)
	Countdown.TextColor3 = GOLD
	Countdown.TextXAlignment = Enum.TextXAlignment.Left

	-- ---- Presents: a ribbon and bow on the big buttons ----

	local ribbonColors = { RIBBON_RED, RIBBON_GREEN, RIBBON_GOLD }
	for index, button in ipairs({ EspBtn, BagBtn, BringBagBtn, BringStatueBtn, WinBtn, DetectBtn }) do
		local color = ribbonColors[(index - 1) % #ribbonColors + 1]
		local ribbon = makeShape(button, 18, 0, 6, 0, color)
		ribbon.Size = UDim2.new(0, 6, 1, 0)
		makeBow(button, UDim2.new(0, 10, 0.5, -6), color)
	end

	-- ---- Candy cane border ----

	MainStroke.Color = SNOW
	MainStroke.Thickness = 2
	local borderGradient = addGradient(MainStroke)
	borderGradient.Rotation = 35
	moving[MainStroke] = function(phase)
		borderGradient.Color = stripes({ SNOW, RIBBON_RED, SNOW, RIBBON_GREEN }, 9, 0, 1, phase / 2)
	end

	-- ---- Lights under the top bar and snow on top ----

	local Lights = makeShape(MainFrame, 0, 37, 0, 10, SNOW)
	Lights.Size = UDim2.new(1, 0, 0, 10)
	Lights.BackgroundTransparency = 1
	Lights.ZIndex = 2
	local wire = makeShape(Lights, 0, 0, 0, 1, Color3.fromRGB(30, 92, 52))
	wire.Size = UDim2.new(1, 0, 0, 1)

	local bulbs = {}
	local bulbColors = { Color3.fromRGB(255, 70, 70), Color3.fromRGB(70, 220, 100), Color3.fromRGB(255, 205, 70), Color3.fromRGB(80, 170, 255) }
	for index = 1, 20 do
		table.insert(bulbs, makeShape(Lights, index * 22 - 14, 1, 5, 7, bulbColors[(index - 1) % #bulbColors + 1], 3))
	end

	-- Puffy snow piled on the window's top edge
	for index = 0, 32 do
		local size = 10 + (index * 7) % 9
		makeShape(MainFrame, 4 + index * 13, -math.floor(size / 2) - 1, size + 4, size, Color3.fromRGB(243, 248, 255), 9).ZIndex = 2
	end

	-- ---- Falling snow, behind the buttons and in front of the background ----

	local SnowArea = makeShape(MainFrame, 0, 0, 0, 0, SNOW)
	SnowArea.Size = UDim2.new(1, 0, 1, 0)
	SnowArea.BackgroundTransparency = 1
	SnowArea.ClipsDescendants = true
	SnowArea.ZIndex = 0

	for index = 1, 18 do
		task.spawn(function()
			local size = math.random(2, 5)
			local flake = makeShape(SnowArea, 0, -10, size, size, SNOW, 3)
			flake.BackgroundTransparency = math.random(30, 65) / 100
			task.wait(index * 0.4)
			while flake.Parent and ScreenGui.Parent do
				local x = math.random()
				flake.Position = UDim2.new(x, 0, 0, -8)
				local seconds = math.random(60, 110) / 10
				TweenService:Create(flake, TweenInfo.new(seconds, Enum.EasingStyle.Linear), {
					Position = UDim2.new(x, math.random(-30, 30), 1, 8),
				}):Play()
				task.wait(seconds)
			end
		end)
	end

	-- Slides the stripes and blinks the lights until the menu is closed
	task.spawn(function()
		local step = 0
		while ScreenGui.Parent do
			for object, paint in pairs(moving) do
				if object.Parent then
					paint(step * 0.12)
				else
					moving[object] = nil
				end
			end
			if step % 6 == 0 then
				for index, bulb in ipairs(bulbs) do
					bulb.BackgroundTransparency = (index + step / 6) % 2 == 0 and 0 or 0.6
				end
			end
			step += 1
			task.wait(0.1)
		end
	end)
end

if CHRISTMAS then
	-- If the decorations ever fail, the rest of the menu still works
	local ok, problem = pcall(addChristmas)
	if not ok then
		addLog("Christmas decorations failed: " .. tostring(problem), Color3.fromRGB(255, 120, 120))
	end
end

-- Initialize both ESP buttons
local statueESP = createESPController({
	name = "Statue ESP",
	label = "STATUE",
	highlightName = "TRDStatueHighlight",
	boxName = "TRDStatueBox",
	tagName = "TRDStatueTag",
	color = Color3.fromRGB(0, 255, 140),
	activeBg = Color3.fromRGB(28, 74, 52),
	button = EspBtn,
	stroke = EspStroke,
	finder = findStatueTarget,
})

local bagESP = createMultiBagESPController()

-- ========================
-- BRING BAG (same method as the statue, one bag only)
-- ========================
local function findBagTarget()
	for _, target in ipairs(findBagTargets()) do
		if getPrimaryPart(target) then
			-- If BagScript sits in one piece of a model, move the whole bag
			local model = target.Parent
			if target:IsA("BasePart") and model and model:IsA("Model") and model.Name ~= "MainMap" then
				local count = 0
				for _, desc in ipairs(model:GetDescendants()) do
					if desc.Name == "BagScript" and desc:IsA("LuaSourceContainer") then
						count += 1
					end
				end
				-- A model with several BagScripts is a group of bags, not one bag
				if count == 1 then
					return model
				end
			end
			return target
		end
	end
	return nil
end

BringBagBtn.MouseButton1Click:Connect(function()
	bringToMe(findBagTarget(), "bag")
end)

ScreenGui.Destroying:Connect(function()
	statueESP.destroy()
	bagESP.destroy()
end)

task.spawn(startVoteWatcher)

-- ========================
-- INTRO: logo, blizzard and music in a window that turns into the menu
-- ========================
local function playIntro(showMenu)
	local ContentProvider = game:GetService("ContentProvider")
	local LENGTH, FADE_AT = 5, 4.35
	local ASPECT = 2671 / 2297

	local function decode(text)
		local alphabet, values = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", {}
		for index = 1, 64 do
			values[string.byte(alphabet, index)] = index - 1
		end
		local bytes, bits, count = {}, 0, 0
		for index = 1, #text do
			local value = values[string.byte(text, index)]
			if value then
				bits = bits * 64 + value
				count += 6
				if count >= 8 then
					count -= 8
					local byte = math.floor(bits / 2 ^ count)
					bits -= byte * 2 ^ count
					table.insert(bytes, string.char(byte))
				end
			end
		end
		return table.concat(bytes)
	end

	-- Saves a picture in the executor's folder so Roblox can show it
	local function loadPicture(fileName, data)
		local ok, image = pcall(function()
			writefile(fileName, decode(data))
			return getcustomasset(fileName)
		end)
		return ok and image or nil
	end

	-- Your logo and the night picture, stored as text so everyone who runs this has them
	local LOGO_DATA = [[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]]
	local NIGHT_DATA = [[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]]

	local gui = Instance.new("ScreenGui")
	gui.Name = "TRDIntroGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 1000
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = guiParent

	local function make(class, parent, zIndex)
		local object = Instance.new(class)
		object.BorderSizePixel = 0
		object.BackgroundTransparency = 1
		object.Size = UDim2.new(1, 0, 1, 0)
		object.ZIndex = zIndex
		object.Parent = parent
		return object
	end

	-- Same size and spot as the menu
	local WIDE, TALL = MainFrame.Size.X.Offset, MainFrame.Size.Y.Offset
	local Window = make("Frame", gui, 1)
	Window.Position = MainFrame.Position
	Window.Size = MainFrame.Size
	Window.ClipsDescendants = true

	local Backdrop = make("Frame", Window, 1)
	Backdrop.BackgroundColor3 = Color3.fromRGB(7, 12, 22)

	local Border = Instance.new("UIStroke")
	Border.Color = Color3.fromRGB(205, 228, 255)
	Border.Thickness = 2
	Border.Transparency = 1
	Border.Parent = Window

	-- Everything on the stage is placed as a fraction of the original picture
	local Stage = make("Frame", Window, 2)
	Stage.AnchorPoint = Vector2.new(0.5, 0.5)

	local nightImage = loadPicture("Blizzard_intro_night.jpg", NIGHT_DATA)
	local logoImage = loadPicture("Blizzard_intro_logo.png", LOGO_DATA)

	local Night = make("ImageLabel", Stage, 1)
	Night.Image = nightImage or ""
	Night.ImageTransparency = 1

	-- Logo letters: where each one starts in the logo picture (900 x 186)
	local CUTS = { 0, 116, 236, 294, 418, 541, 658, 776, 900 }
	local WORD = "BLIZZARD"
	local Logo = make("Frame", Stage, 2)
	Logo.AnchorPoint = Vector2.new(0.5, 0.5)

	-- Without file support the logo is drawn with Roblox fonts instead
	local function makeText(parent, text, font)
		local label = make("TextLabel", parent, 1)
		label.Text = text
		label.Font = font
		label.TextScaled = true
		label.TextColor3 = Color3.fromRGB(255, 255, 255)
		label.TextTransparency = 1
		return label
	end

	local letters = {}
	for index = 1, #WORD do
		local left, right = CUTS[index], CUTS[index + 1]
		local letter
		if logoImage then
			letter = make("ImageLabel", Logo, 1)
			letter.Image = logoImage
			letter.ImageRectOffset = Vector2.new(left, 0)
			letter.ImageRectSize = Vector2.new(right - left, 186)
			letter.ImageTransparency = 1
		else
			letter = makeText(Logo, WORD:sub(index, index), Enum.Font.LuckiestGuy)
		end
		letter.AnchorPoint = Vector2.new(0.5, 0.5)
		letter.Size = UDim2.new((right - left) / 900, 0, 1, 0)
		table.insert(letters, { object = letter, x = (left + right) / 1800, size = letter.Size })
	end

	-- "TRD Script" is uncovered from left to right
	local Curtain = make("Frame", Stage, 3)
	Curtain.Position = UDim2.new(0.3482, 0, 0.5207, 0)
	Curtain.ClipsDescendants = true
	local Subtitle
	if logoImage then
		Subtitle = make("ImageLabel", Curtain, 1)
		Subtitle.Image = logoImage
		Subtitle.ImageRectOffset = Vector2.new(0, 190)
		Subtitle.ImageRectSize = Vector2.new(443, 102)
	else
		Subtitle = makeText(Curtain, "TRD Script", Enum.Font.IndieFlower)
	end

	local flakes = {}
	for index = 1, 60 do
		local size = math.random(2, 4)
		local flake = make("Frame", Window, 3)
		flake.Size = UDim2.new(0, size, 0, size)
		flake.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		addCorner(flake, 2)
		table.insert(flakes, { object = flake, size = size, x = math.random(), y = math.random(), speed = size / 14 + 0.06, clear = 0.8 - size * 0.15 })
	end

	local Flash = make("Frame", Window, 4)
	Flash.BackgroundColor3 = Color3.fromRGB(205, 228, 255)

	local SkipLabel = make("TextLabel", Window, 5)
	SkipLabel.Position = UDim2.new(1, -78, 1, -24)
	SkipLabel.Size = UDim2.new(0, 72, 0, 18)
	SkipLabel.Text = "Tap to skip"
	SkipLabel.TextSize = 11
	SkipLabel.Font = Enum.Font.GothamMedium
	SkipLabel.TextColor3 = Color3.fromRGB(190, 205, 225)

	local music = Instance.new("Sound")
	music.Name = "TRDIntroMusic"
	music.SoundId = "rbxassetid://" .. INTRO_MUSIC
	music.Volume = 0.8
	music.Parent = gui

	-- ---- Animation ----

	-- How far along something is, from 0 to 1
	local function progress(now, start, length)
		return math.clamp((now - start) / length, 0, 1)
	end

	local function bounce(p)
		if p < 1 / 2.75 then
			return 7.5625 * p * p
		elseif p < 2 / 2.75 then
			return 7.5625 * (p - 1.5 / 2.75) ^ 2 + 0.75
		elseif p < 2.5 / 2.75 then
			return 7.5625 * (p - 2.25 / 2.75) ^ 2 + 0.9375
		end
		return 7.5625 * (p - 2.625 / 2.75) ^ 2 + 0.984375
	end

	local SLAM = 1.5
	-- time stays at 0 while things load. clock always runs, so snow keeps falling.
	local time, clock, started, finished = 0, 0, false, false

	local function draw(delta)
		local shown = 1 - progress(time, FADE_AT, LENGTH - FADE_AT)
		local slam = progress(time, SLAM, 0.45)

		Backdrop.BackgroundTransparency = 1 - progress(clock, 0, 0.3) * shown
		Border.Transparency = 1 - progress(clock, 0, 0.3) * shown

		-- Slow zoom, a shake when the logo lands and a push towards you at the end
		local width = math.max(WIDE, TALL * ASPECT) * 1.15
		width *= 1 + 0.06 * time / LENGTH + 0.25 * (1 - shown) ^ 2
		local shake = time >= SLAM and (1 - slam) * 6 or 0
		Stage.Size = UDim2.new(0, width, 0, width / ASPECT)
		Stage.Position = UDim2.new(0.5, math.sin(clock * 70) * shake, 0.5, math.cos(clock * 57) * shake)

		Night.ImageTransparency = 1 - progress(time, SLAM - 0.05, 0.25) * shown

		local pulse = time >= SLAM and 1 + 0.1 * (1 - slam) ^ 2 or 1
		Logo.Position = UDim2.new(0.4918, 0, 0.4258, 0)
		Logo.Size = UDim2.new(0.6144 * pulse, 0, 0.148 * pulse, 0)
		for index, letter in ipairs(letters) do
			local fall = progress(time, 0.15 + (index - 1) * 0.12, 0.5)
			local wave = math.sin(progress(time, 2.9 + index * 0.07, 0.35) * math.pi)
			local object = letter.object
			object.Position = UDim2.new(letter.x, 0, 0.5 - (1 - bounce(fall)) * 1.3 - wave * 0.16, 0)
			object.Rotation = (1 - bounce(fall)) * (index % 2 == 0 and 16 or -16)
			local clear = 1 - math.min(fall * 4, 1) * shown
			if logoImage then
				object.ImageTransparency = clear
			else
				object.TextTransparency = clear
			end
		end

		local written = progress(time, 1.95, 0.7)
		Curtain.Size = UDim2.new(0.3021 * written, 0, 0.0805, 0)
		Subtitle.Size = UDim2.new(1 / math.max(written, 0.01), 0, 1, 0)
		if logoImage then
			Subtitle.ImageTransparency = 1 - shown
		else
			Subtitle.TextTransparency = 1 - shown
		end

		-- The wind picks up when the logo lands
		local gust = 1 + 9 * math.sin(progress(time, SLAM - 0.1, 1.5) * math.pi)
		for _, flake in ipairs(flakes) do
			flake.x = (flake.x + delta * flake.speed * 0.35 * gust) % 1.1
			flake.y = (flake.y + delta * flake.speed * (1 + gust * 0.12)) % 1.1
			-- Flakes stretch into streaks in the strong wind
			flake.object.Size = UDim2.new(0, flake.size * (1 + (gust - 1) * 0.35), 0, flake.size)
			flake.object.Position = UDim2.new(flake.x - 0.05, 0, flake.y - 0.05, 0)
			flake.object.BackgroundTransparency = 1 - (1 - flake.clear) * shown
		end

		Flash.BackgroundTransparency = time >= SLAM and 1 - 0.6 * (1 - slam) ^ 2 or 1
		SkipLabel.TextTransparency = 1 - 0.7 * shown
		music.Volume = 0.8 * shown
	end

	local connection
	connection = RunService.RenderStepped:Connect(function(delta)
		clock += delta
		if started then
			time = math.min(time + delta, LENGTH)
		end
		-- The menu waits underneath while the intro fades away
		if time >= FADE_AT then
			showMenu()
		end
		if not gui.Parent or time >= LENGTH then
			finished = true
			connection:Disconnect()
			return
		end
		draw(delta)
	end)

	local SkipBtn = make("TextButton", Window, 6)
	SkipBtn.Text = ""
	SkipBtn.AutoButtonColor = false
	SkipBtn.MouseButton1Click:Connect(function()
		started = true
		time = math.max(time, FADE_AT)
	end)

	-- Give the pictures and music a moment to load, but never wait long
	local function waitFor(seconds, check)
		local limit = tick() + seconds
		while tick() < limit and not started and not check() do
			task.wait()
		end
	end
	local loaded = false
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ Night, letters[1].object, music })
		end)
		loaded = true
	end)
	waitFor(3, function()
		return loaded
	end)
	waitFor(0.5, function()
		return music.IsLoaded
	end)
	if not music.IsLoaded and not started then
		-- Backup song: another Carol of the Bells from Roblox's library
		music.SoundId = "rbxassetid://1838776351"
		waitFor(1.5, function()
			return music.IsLoaded
		end)
	end

	music:Play()
	started = true
	local limit = tick() + LENGTH + 1
	while not finished and tick() < limit do
		task.wait()
	end
	connection:Disconnect()
	gui:Destroy()
end

if INTRO then
	local menuShown = false
	MainFrame.Visible = false

	local function showMenu()
		if menuShown or not ScreenGui.Parent then
			return
		end
		menuShown = true
		MainFrame.Visible = true
	end

	-- The menu opens no matter what happens to the intro
	task.delay(12, showMenu)
	task.spawn(function()
		local ok, problem = pcall(playIntro, showMenu)
		if not ok then
			local leftover = guiParent:FindFirstChild("TRDIntroGui")
			if leftover then
				leftover:Destroy()
			end
			addLog("Intro failed: " .. tostring(problem), Color3.fromRGB(255, 120, 120))
		end
		showMenu()
	end)
end
