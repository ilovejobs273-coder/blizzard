-- Starry TRD Rhelm - V6
-- Total Roblox Drama - Combined Vote Logger, Statue ESP & Bag ESP GUI
-- Votes: workspace.Chart.ChartGui.Store.Players.<Username>.Votes.<1..13>.Value (voter from .char)
-- Statue ESP: workspace.MainMap > [any descendant] > StatueScript
-- Bag ESP: workspace.MainMap > [any descendant] > BagScript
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

-- Shared by the parts that draw the menu. glow is the current theme's three bright colors.
local Look = { glow = { Color3.fromRGB(120, 90, 255), Color3.fromRGB(80, 175, 255), Color3.fromRGB(255, 115, 215) } }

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

-- Everything that has to stop when the script runs again. Without this, old copies
-- kept working in the background and slowed the game down.
local connections = {}
local function connect(signal, handler)
	local connection = signal:Connect(handler)
	table.insert(connections, connection)
	return connection
end
ScreenGui.Destroying:Connect(function()
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
end)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 560, 0, 344)
MainFrame.AnchorPoint = Vector2.new(0.5, 0)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, -172)
MainFrame.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

-- Shrinks the menu on small screens so it always fits
local MenuScale = Instance.new("UIScale")
MenuScale.Parent = MainFrame
do
	local camera = Workspace.CurrentCamera
	local function fit()
		local view = camera.ViewportSize
		if view.X > 0 and view.Y > 0 then
			MenuScale.Scale = math.clamp(math.min((view.X - 24) / 560, (view.Y - 70) / 344), 0.55, 1)
			MainFrame.Position = UDim2.new(0.5, 0, 0.5, math.round(-172 * MenuScale.Scale))
		end
	end
	if camera then
		fit()
		connect(camera:GetPropertyChangedSignal("ViewportSize"), fit)
	end
end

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
TopBar.Size = UDim2.new(1, 0, 0, 46)
TopBar.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 3
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 8)
TopCorner.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -120, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Starry TRD Rhelm"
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
ContentFrame.Size = UDim2.new(1, 0, 1, -46)
ContentFrame.Position = UDim2.new(0, 0, 0, 46)
ContentFrame.BackgroundTransparency = 1
ContentFrame.ZIndex = 3
ContentFrame.Parent = MainFrame

-- Footer
local FooterLabel = Instance.new("TextLabel")
FooterLabel.Size = UDim2.new(0, 112, 0, 16)
FooterLabel.Position = UDim2.new(0, 8, 1, -29)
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
	button.Size = UDim2.new(0, 100, 0, 31)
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
	page.Size = UDim2.new(1, -120, 1, -18)
	page.Position = UDim2.new(0, 120, 0, 10)
	page.BackgroundTransparency = 1
	page.Parent = ContentFrame
	return page
end

local MainTabBtn = makeTabButton("Main", UDim2.new(0, 14, 0, 15))
local TeamersTabBtn = makeTabButton("Teamers", UDim2.new(0, 14, 0, 49))
local SkinsTabBtn = makeTabButton("Skins", UDim2.new(0, 14, 0, 83))
local AvatarTabBtn = makeTabButton("Avatar", UDim2.new(0, 14, 0, 117))
local NameTabBtn = makeTabButton("Name", UDim2.new(0, 14, 0, 151))
local LogsTabBtn = makeTabButton("Logs", UDim2.new(0, 14, 0, 185))
local SettingsTabBtn = makeTabButton("Settings", UDim2.new(0, 14, 0, 219))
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

	local tabs = {
		Main = { MainTabBtn, MainPage },
		Teamers = { TeamersTabBtn, TeamersPage },
		Skins = { SkinsTabBtn, SkinsPage },
		Avatar = { AvatarTabBtn, AvatarPage },
		Name = { NameTabBtn, NamePage },
		Logs = { LogsTabBtn, LogsPage },
		Settings = { SettingsTabBtn, SettingsPage },
	}
	local changed = Look.currentTab ~= tabs[name][1]
	Look.currentTab = tabs[name][1]
	if Look.tab and changed then
		Look.tab(tabs[name][1], tabs[name][2])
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
ControlsBar.Size = UDim2.new(1, -16, 0, 46)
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
WinBtn.Size = UDim2.new(1, -16, 0, 46)
WinBtn.Position = UDim2.new(0, 8, 0, 108)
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
	button.Size = UDim2.new(0.5, -12, 0, 46)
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

local BringStatueBtn = makeBringButton("Bring Statue", UDim2.new(0, 8, 0, 54))
local BringBagBtn = makeBringButton("Bring Bag", UDim2.new(0.5, 4, 0, 54))

-- Shows the latest action on the Main tab
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -16, 0, 52)
StatusLabel.Position = UDim2.new(0, 8, 0, 164)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = ""
StatusLabel.TextWrapped = true
StatusLabel.TextSize = 12
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Parent = MainPage

-- Vote Log ScrollingFrame
local LogScroll = Instance.new("ScrollingFrame")
LogScroll.Name = "LogScroll"
LogScroll.Size = UDim2.new(1, -16, 1, 0)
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

-- Dragging Logic: the window glides after your mouse and can't leave the screen
do
	local dragging, dragInput, dragStart, startX, startY = false, nil, nil, 0, 0
	local nowX, nowY, goalX, goalY = 0, 0, nil, nil

	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startX, startY = MainFrame.Position.X.Offset, MainFrame.Position.Y.Offset
			nowX, nowY = startX, startY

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

	connect(UserInputService.InputChanged, function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			goalX, goalY = startX + delta.X, startY + delta.Y
			-- The top bar always stays where you can grab it again
			local camera = Workspace.CurrentCamera
			local view = camera and camera.ViewportSize
			if view and view.X > 0 then
				goalX = math.clamp(goalX, -view.X / 2, view.X / 2)
				goalY = math.clamp(goalY, -view.Y / 2, view.Y / 2 - 100)
			end
		end
	end)

	connect(RunService.RenderStepped, function(delta)
		if not goalX then
			return
		end
		local blend = 1 - math.exp(-delta * 24)
		nowX += (goalX - nowX) * blend
		nowY += (goalY - nowY) * blend
		if math.abs(goalX - nowX) < 0.5 and math.abs(goalY - nowY) < 0.5 then
			nowX, nowY = goalX, goalY
			if not dragging then
				goalX, goalY = nil, nil
			end
		end
		MainFrame.Position = UDim2.new(0.5, math.round(nowX), 0.5, math.round(nowY))
	end)
end

-- Minimize Logic
local minimized = false
local fullSize = MainFrame.Size
MinimizeBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	MinimizeBtn.Text = minimized and "+" or "-"
	ContentFrame.Visible = false
	game:GetService("TweenService"):Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint), {
		Size = minimized and UDim2.new(0, fullSize.X.Offset, 0, 46) or fullSize,
	}):Play()
	-- The page comes back once the window has unfolded
	task.delay(0.2, function()
		ContentFrame.Visible = not minimized
	end)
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
		table.insert(conns, connect(valObj.Changed, function(newVal)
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
		table.insert(conns, connect(roundNode.ChildAdded, function(child)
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

	connect(votesFolder.ChildAdded, function(child)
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

	connect(playerEntry.ChildAdded, function(child)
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

	connect(storePlayers.ChildAdded, function(entry)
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
-- Remembers where the statue and bag scripts are. Searching the whole map again and
-- again caused little freezes, so now it searches once and then only watches for changes.
local mapScripts = { StatueScript = {}, BagScript = {} }
do
	local function add(object)
		local list = mapScripts[object.Name]
		if list and object:IsA("LuaSourceContainer") and not table.find(list, object) then
			table.insert(list, object)
		end
	end
	local function remove(object)
		local list = mapScripts[object.Name]
		local index = list and table.find(list, object)
		if index then
			table.remove(list, index)
		end
	end
	local function watchMap(map)
		for _, object in ipairs(map:GetDescendants()) do
			add(object)
		end
		connect(map.DescendantAdded, add)
		connect(map.DescendantRemoving, remove)
	end

	local map = Workspace:FindFirstChild("MainMap")
	if map then
		watchMap(map)
	end
	connect(Workspace.ChildAdded, function(child)
		if child.Name == "MainMap" then
			watchMap(child)
		end
	end)
end

local function findStatueTarget()
	for _, object in ipairs(mapScripts.StatueScript) do
		if object.Parent and object:IsDescendantOf(Workspace) then
			return object.Parent
		end
	end
	return nil
end

-- Like the Statue finder, but keeps every unique BagScript parent
local function findBagTargets()
	local targets, seen = {}, {}
	for _, object in ipairs(mapScripts.BagScript) do
		local target = object.Parent
		if target and not seen[target] and object:IsDescendantOf(Workspace) then
			seen[target] = true
			table.insert(targets, target)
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
DetectBtn.Size = UDim2.new(1, -16, 0, 46)
DetectBtn.Position = UDim2.new(0, 8, 0, 0)
DetectBtn.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
DetectBtn.Text = "Detect Teamers"
DetectBtn.TextColor3 = Color3.fromRGB(240, 244, 255)
DetectBtn.TextSize = 13
DetectBtn.Font = Enum.Font.GothamBold
DetectBtn.Parent = TeamersPage
addCorner(DetectBtn, 6)

local TeamScroll = Instance.new("ScrollingFrame")
TeamScroll.Size = UDim2.new(1, -16, 1, -54)
TeamScroll.Position = UDim2.new(0, 8, 0, 54)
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
					text ..= "  -  No other Starry users here yet"
				else
					text ..= "  -  Sharing with " .. Share.count .. (Share.count == 1 and " Starry user here" or " Starry users here")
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

	-- ---- Sharing names with other Starry users ----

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
		-- The wheel is smaller on small screens, so measure it as it is now
		local radius = Wheel.AbsoluteSize.X / 2
		local x = (position.X - (Wheel.AbsolutePosition.X + radius)) * RADIUS / radius
		local y = (position.Y - (Wheel.AbsolutePosition.Y + radius)) * RADIUS / radius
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
			local offset = Vector2.new(input.Position.X, input.Position.Y) - (Wheel.AbsolutePosition + Wheel.AbsoluteSize / 2)
			if offset.Magnitude <= Wheel.AbsoluteSize.X / 2 then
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
	-- glow: the three bright colors used for the sky, the border and the title
	local THEMES = {
		{ name = "Starry", colors = { rgb(14, 12, 36), rgb(24, 20, 56), rgb(42, 36, 90), rgb(62, 52, 124), rgb(30, 26, 68), rgb(10, 8, 28), rgb(118, 84, 250) }, glow = { rgb(120, 90, 255), rgb(80, 175, 255), rgb(255, 115, 215) } },
		{ name = "Aurora", colors = { rgb(6, 24, 32), rgb(10, 38, 46), rgb(16, 62, 70), rgb(28, 90, 96), rgb(12, 46, 54), rgb(4, 16, 22), rgb(0, 140, 120) }, glow = { rgb(50, 235, 170), rgb(70, 170, 255), rgb(160, 120, 255) } },
		{ name = "Sunset", colors = { rgb(36, 14, 34), rgb(56, 22, 48), rgb(88, 36, 66), rgb(122, 54, 84), rgb(64, 26, 54), rgb(24, 8, 24), rgb(222, 72, 80) }, glow = { rgb(255, 175, 85), rgb(255, 95, 125), rgb(175, 90, 255) } },
		{ name = "Christmas", colors = { rgb(12, 28, 22), rgb(22, 46, 34), rgb(32, 72, 50), rgb(52, 98, 70), rgb(24, 54, 40), rgb(7, 18, 14), rgb(200, 44, 56) }, glow = { rgb(255, 85, 85), rgb(255, 220, 120), rgb(75, 220, 125) } },
		{ name = "Ice", colors = { rgb(14, 30, 45), rgb(22, 48, 70), rgb(30, 68, 96), rgb(44, 90, 122), rgb(22, 50, 72), rgb(10, 24, 36), rgb(0, 130, 190) }, glow = { rgb(120, 220, 255), rgb(205, 240, 255), rgb(95, 145, 255) } },
		{ name = "Purple", colors = { rgb(30, 20, 44), rgb(46, 30, 68), rgb(62, 42, 92), rgb(82, 58, 118), rgb(46, 32, 66), rgb(22, 14, 34), rgb(155, 89, 230) }, glow = { rgb(190, 110, 255), rgb(255, 120, 220), rgb(125, 95, 255) } },
		{ name = "Red", colors = { rgb(36, 18, 20), rgb(56, 26, 30), rgb(78, 36, 42), rgb(104, 52, 58), rgb(56, 28, 32), rgb(26, 12, 14), rgb(215, 60, 70) }, glow = { rgb(255, 80, 90), rgb(255, 160, 90), rgb(255, 75, 160) } },
		{ name = "Black", colors = { rgb(8, 8, 8), rgb(16, 16, 16), rgb(28, 28, 28), rgb(44, 44, 44), rgb(20, 20, 20), rgb(4, 4, 4), rgb(90, 90, 90) }, glow = { rgb(235, 235, 245), rgb(140, 140, 160), rgb(220, 220, 235) } },
	}


	local settings = { theme = "Starry", kind = nil, value = nil }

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
				Look.glow = theme.glow
				if Look.theme then
					Look.theme(theme.glow)
				end
			end
		end
	end

	local Background = Instance.new("ImageLabel")
	Background.Size = UDim2.new(1, 0, 1, 0)
	Background.BackgroundTransparency = 1
	Background.ImageTransparency = 0.35
	Background.ScaleType = Enum.ScaleType.Crop
	Background.ZIndex = 1
	Background.Visible = false
	Background.Parent = MainFrame
	addCorner(Background, 14)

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
		LogScroll.BackgroundTransparency = 0.4
		Look.hasPicture = image ~= nil
		if Look.picture then
			Look.picture(image ~= nil)
		end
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
	Status.Position = UDim2.new(0, 8, 0, 169)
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
		local button = makeButton(theme.name, UDim2.new((index - 1) % 4 / 4, 8 - (index - 1) % 4 * 3, 0, math.floor((index - 1) / 4) * 32), UDim2.new(1 / 4, -7, 0, 26))
		-- Three dots show the theme's colors
		for dot = 1, 3 do
			local color = Instance.new("Frame")
			color.Size = UDim2.new(0, 6, 0, 6)
			color.Position = UDim2.new(0, 5 + (dot - 1) * 4, 0.5, -3)
			color.BackgroundColor3 = theme.glow[dot]
			color.BorderSizePixel = 0
			color.Parent = button
			addCorner(color, 3)
		end
		button.MouseButton1Click:Connect(function()
			setTheme(theme.name)
			saved(theme.name .. " theme")
		end)
	end

	-- Remembers if the intro should play the next time you run the script
	local IntroBtn = makeButton("", UDim2.new(0, 8, 0, 66), UDim2.new(0.5, -12, 0, 34))
	local function showIntroSetting()
		IntroBtn.Text = INTRO and "Intro: ON" or "Intro: OFF"
	end
	showIntroSetting()
	IntroBtn.MouseButton1Click:Connect(function()
		INTRO = not INTRO
		settings.intro = INTRO
		showIntroSetting()
		saved(INTRO and "Intro will play every time" or "Intro is off from now on")
	end)

	local ShareBtn = makeButton("", UDim2.new(0.5, 4, 0, 66), UDim2.new(0.5, -12, 0, 34))
	local function showShareSetting()
		ShareBtn.Text = Share.on and "Share: ON" or "Share: OFF"
		Share.showCount()
	end
	showShareSetting()
	Share.choose = function(on)
		Share.on, Share.chosen = on, true
		-- The number goes up when more gets shared, so people are asked again
		settings.share, settings.shareAsked = on, 2
		showShareSetting()
		saved(on and "Sharing with Starry users here" or "Sharing is off")
	end
	ShareBtn.MouseButton1Click:Connect(function()
		if Share.available then
			Share.choose(not Share.on)
		else
			Status.Text = "Your executor can't share outfits here"
		end
	end)

	local Input = Instance.new("TextBox")
	Input.Size = UDim2.new(1, -16, 0, 26)
	Input.Position = UDim2.new(0, 8, 0, 108)
	Input.BackgroundColor3 = BASE[3]
	Input.PlaceholderText = "Search words, decal ID, or file name"
	Input.Text = ""
	Input.ClearTextOnFocus = false
	Input.TextColor3 = rgb(240, 244, 255)
	Input.TextSize = 12
	Input.Font = Enum.Font.Gotham
	Input.Parent = SettingsPage
	addCorner(Input, 6)

	local SearchBtn = makeButton("Search Decals", UDim2.new(0, 8, 0, 140), UDim2.new(1 / 3, -8, 0, 26))
	local UseBtn = makeButton("Use ID / File", UDim2.new(1 / 3, 4, 0, 140), UDim2.new(1 / 3, -8, 0, 26))
	local RemoveBtn = makeButton("Remove Image", UDim2.new(2 / 3, 0, 0, 140), UDim2.new(1 / 3, -8, 0, 26))

	local Results = Instance.new("ScrollingFrame")
	Results.Size = UDim2.new(1, -16, 1, -188)
	Results.Position = UDim2.new(0, 8, 0, 188)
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

	setTheme("Starry")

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
			-- The old Default theme is now Starry
			setTheme(data.theme == "Default" and "Starry" or data.theme)
			if data.kind and setImage(data.kind, data.value) then
				settings.kind, settings.value = data.kind, data.value
			end
		end
	end)
end

-- ========================
-- SHARING: see the outfits and custom names of other Starry users in your server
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
		Card.Size = UDim2.new(1, -160, 0, 190)
		Card.Position = UDim2.new(0, 140, 0, 48)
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
		addText("You and other Starry TRD Rhelm users in your server can see each other's skins, custom outfits and custom names. "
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

do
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
	Look.loadPicture = function(fileName, data)
		local ok, image = pcall(function()
			writefile(fileName, decode(data))
			return getcustomasset(fileName)
		end)
		return ok and image or nil
	end
end

-- ========================
-- THE STARRY LOOK: night sky, glowing border, icons, switches and click effects
-- Only changes how the menu looks. If it fails, the plain menu still works.
-- ========================
local function addStarryLook()
	local TweenService = game:GetService("TweenService")
	local rgb = Color3.fromRGB
	local WHITE = rgb(255, 255, 255)

	-- The icons and the night sky, stored as text so everyone who runs this has them
	local ICON_DATA = [[iVBORw0KGgoAAAANSUhEUgAAAgAAAACACAMAAABKiSE5AAADAFBMVEX/////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////+/LkhhAAABAHRSTlMATMTvUP8OOlFkdzkNWllgCGEo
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]]
	local SKY_DATA = [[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]]
	local icons = Look.loadPicture("Starry_icons.png", ICON_DATA)
	local clouds = Look.loadPicture("Starry_sky.jpg", SKY_DATA)
	Look.icons = icons

	-- Places in the icon picture (each one is 64 x 64)
	local ICON = { Main = 0, Teamers = 1, Skins = 2, Avatar = 3, Name = 4, Logs = 5, Settings = 6, Statue = 7, Bag = 8, Bring = 9, Win = 10, Glow = 11, Star = 12, Moon = 13, Detect = 14, Share = 15 }
	local EMOJI = { Main = "\u{1F3E0}", Teamers = "\u{1F465}", Skins = "\u{1F3AD}", Avatar = "\u{1F455}", Name = "\u{270F}", Logs = "\u{1F4E5}", Settings = "\u{2699}", Statue = "\u{1F5FF}", Bag = "\u{1F45C}", Bring = "\u{1F9F2}", Win = "\u{1F3C6}", Star = "\u{2728}", Moon = "\u{1F319}", Detect = "\u{1F50E}", Share = "\u{1F517}", Glow = "" }

	local function make(class, parent, position, size, zIndex)
		local object = Instance.new(class)
		object.BorderSizePixel = 0
		object.BackgroundTransparency = 1
		object.Position = position
		object.Size = size
		object.ZIndex = zIndex or 1
		object.Parent = parent
		return object
	end

	-- An icon you can color. Without file support it's an emoji instead.
	local function makeIcon(parent, name, position, size, zIndex)
		if icons then
			local icon = make("ImageLabel", parent, position, UDim2.new(0, size, 0, size), zIndex)
			icon.Image = icons
			icon.ImageRectOffset = Vector2.new(ICON[name] % 8 * 64, math.floor(ICON[name] / 8) * 64)
			icon.ImageRectSize = Vector2.new(64, 64)
			return icon
		end
		local label = make("TextLabel", parent, position, UDim2.new(0, size, 0, size), zIndex)
		label.Text = EMOJI[name]
		label.TextSize = math.floor(size * 0.8)
		label.TextColor3 = WHITE
		return label
	end
	Look.makeIcon = makeIcon

	local function tween(object, seconds, goal, style)
		TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quint), goal):Play()
	end

	local function sequence(colors)
		local points = {}
		for index, color in ipairs(colors) do
			table.insert(points, ColorSequenceKeypoint.new((index - 1) / (#colors - 1), color))
		end
		return ColorSequence.new(points)
	end

	local function gradientOn(parent, rotation)
		local gradient = Instance.new("UIGradient")
		gradient.Rotation = rotation or 0
		gradient.Parent = parent
		return gradient
	end

	local glow = Look.glow

	-- ---- Window ----

	MainCorner.CornerRadius = UDim.new(0, 14)
	TopCorner.CornerRadius = UDim.new(0, 14)
	TopBar.BackgroundTransparency = 0.45

	local Sky = make("ImageLabel", MainFrame, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), 0)
	Sky.Image = clouds or ""
	Sky.ScaleType = Enum.ScaleType.Crop
	Sky.ImageTransparency = 0.1
	addCorner(Sky, 14)
	local skyColors = gradientOn(Sky, 25)

	-- Glow around the window: one bright line and two soft ones outside it
	local spinning = {}
	MainStroke.Color = WHITE
	MainStroke.Thickness = 2
	table.insert(spinning, gradientOn(MainStroke))
	for index = 1, 3 do
		local halo = make("Frame", MainFrame, UDim2.new(0, -index * 2, 0, -index * 2), UDim2.new(1, index * 4, 1, index * 4), 0)
		addCorner(halo, 14 + index * 2)
		local line = Instance.new("UIStroke")
		line.Color = WHITE
		line.Thickness = 2
		line.Transparency = 0.45 + index * 0.15
		line.Parent = halo
		table.insert(spinning, gradientOn(line))
	end

	-- ---- Living sky: twinkling stars that follow your mouse a little ----

	local Space = make("Frame", MainFrame, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), 2)
	Space.ClipsDescendants = true
	local layers = {}
	for depth = 1, 2 do
		layers[depth] = make("Frame", Space, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), 1)
	end

	local stars = {}
	for index = 1, 46 do
		local size = index % 5 == 0 and 3 or index % 2 == 0 and 2 or 1
		local star = make("Frame", layers[index % 2 + 1], UDim2.new(math.random(), 0, math.random(), 0), UDim2.new(0, size, 0, size))
		star.BackgroundColor3 = index % 4 == 0 and rgb(190, 215, 255) or WHITE
		addCorner(star, 2)
		table.insert(stars, { object = star, property = "BackgroundTransparency", speed = math.random(8, 26) / 10, shift = math.random() * 6, dim = 0.1 + math.random() * 0.3 })
	end
	if icons then
		for index = 1, 7 do
			local star = makeIcon(layers[index % 2 + 1], "Star", UDim2.new(0.05 + math.random() * 0.9, 0, 0.05 + math.random() * 0.9, 0), math.random(9, 16))
			star.AnchorPoint = Vector2.new(0.5, 0.5)
			table.insert(stars, { object = star, property = "ImageTransparency", speed = math.random(6, 14) / 10, shift = math.random() * 6, dim = 0.25, size = star.Size.X.Offset })
		end
	end

	-- A shooting star crosses the sky every few seconds
	local function shootingStar()
		local x, y = math.random(140, 330), math.random(56, 130)
		local trail = make("Frame", Space, UDim2.new(0, x, 0, y), UDim2.new(0, 70, 0, 2), 2)
		trail.BackgroundColor3 = WHITE
		trail.BackgroundTransparency = 0
		trail.Rotation = 24
		addCorner(trail, 1)
		local fade = gradientOn(trail)
		fade.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.8, 0.35), NumberSequenceKeypoint.new(1, 0) })
		tween(trail, 0.9, { Position = UDim2.new(0, x + 150, 0, y + 67), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
		task.delay(1, function()
			trail:Destroy()
		end)
	end

	-- ---- Title ----

	TitleLabel.Font = Enum.Font.FredokaOne
	TitleLabel.TextSize = 19
	TitleLabel.TextColor3 = WHITE
	TitleLabel.Position = UDim2.new(0, 46, 0, 0)
	local titleColors = gradientOn(TitleLabel)
	local moon = makeIcon(TopBar, "Moon", UDim2.new(0, 14, 0.5, -12), 24)
	local moonColors = icons and gradientOn(moon, 45)

	local Version = make("TextLabel", TopBar, UDim2.new(0, 238, 0.5, -8), UDim2.new(0, 28, 0, 16))
	Version.BackgroundColor3 = rgb(88, 101, 242)
	Version.BackgroundTransparency = 0.25
	Version.Text = "V6"
	Version.TextColor3 = WHITE
	Version.TextSize = 11
	Version.Font = Enum.Font.GothamBold
	addCorner(Version, 8)
	local function placeVersion()
		-- TextBounds is measured on screen, so undo the menu's own scale
		local words = TitleLabel.TextBounds.X / MenuScale.Scale
		if words > 0 then
			Version.Position = UDim2.new(0, 46 + math.ceil(words) + 10, 0.5, -8)
		end
	end
	TitleLabel:GetPropertyChangedSignal("TextBounds"):Connect(placeVersion)
	placeVersion()

	local line = make("Frame", MainFrame, UDim2.new(0, 0, 0, 46), UDim2.new(1, 0, 0, 1), 3)
	line.BackgroundColor3 = WHITE
	line.BackgroundTransparency = 0.3
	local lineColors = gradientOn(line)

	-- ---- Side menu ----

	local Side = make("Frame", ContentFrame, UDim2.new(0, 8, 0, 9), UDim2.new(0, 112, 1, -17), 0)
	Side.BackgroundColor3 = rgb(18, 20, 25)
	Side.BackgroundTransparency = 0.45
	addCorner(Side, 10)

	local Pill = make("Frame", ContentFrame, MainTabBtn.Position, MainTabBtn.Size, 1)
	Pill.BackgroundColor3 = rgb(88, 101, 242)
	Pill.BackgroundTransparency = 0.1
	addCorner(Pill, 8)
	local pillLine = Instance.new("UIStroke")
	pillLine.Color = WHITE
	pillLine.Transparency = 0.35
	pillLine.Parent = Pill
	local pillColors = gradientOn(pillLine, 45)

	local tabs = { [MainTabBtn] = "Main", [TeamersTabBtn] = "Teamers", [SkinsTabBtn] = "Skins", [AvatarTabBtn] = "Avatar", [NameTabBtn] = "Name", [LogsTabBtn] = "Logs", [SettingsTabBtn] = "Settings" }
	local tabIcons = {}
	for button, name in pairs(tabs) do
		button.BackgroundTransparency = 1
		button.AutoButtonColor = false
		button.ZIndex = 2
		button.TextSize = 12
		button.TextXAlignment = Enum.TextXAlignment.Left
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 34)
		padding.Parent = button
		tabIcons[button] = makeIcon(button, name, UDim2.new(0, -25, 0.5, -9), 18)
		button.MouseEnter:Connect(function()
			tween(padding, 0.2, { PaddingLeft = UDim.new(0, 38) })
		end)
		button.MouseLeave:Connect(function()
			tween(padding, 0.2, { PaddingLeft = UDim.new(0, 34) })
		end)
	end

	Look.tab = function(button, page)
		tween(Pill, 0.35, { Position = button.Position })
		for other, icon in pairs(tabIcons) do
			local color = other == button and WHITE or rgb(150, 158, 178)
			if icons then
				icon.ImageColor3 = color
			else
				icon.TextTransparency = other == button and 0 or 0.35
			end
		end
		if page then
			-- The page rises into place, without leaving the window
			local home = UDim2.new(0, 120, 0, 10)
			page.Position = UDim2.new(0, 120, 0, 18)
			tween(page, 0.25, { Position = home })
		end
	end

	-- ---- Buttons ----

	-- Little stars that fly out of wherever you click
	local function burst(x, y)
		for index = 1, 7 do
			local angle, reach = index / 7 * math.pi * 2 + math.random() * 0.6, math.random(16, 34)
			local size = math.random(6, 12)
			local star = makeIcon(MainFrame, "Star", UDim2.new(0, x, 0, y), size, 8)
			star.AnchorPoint = Vector2.new(0.5, 0.5)
			local goal = { Position = UDim2.new(0, x + math.cos(angle) * reach, 0, y + math.sin(angle) * reach), Rotation = 120 }
			if icons then
				star.ImageColor3 = glow[index % 3 + 1]:Lerp(WHITE, 0.4)
				goal.ImageTransparency = 1
			else
				goal.TextTransparency = 1
			end
			tween(star, 0.6, goal)
			task.delay(0.65, function()
				star:Destroy()
			end)
		end
	end

	local outlines = setmetatable({}, { __mode = "k" })

	local function outline(object, resting)
		local stroke = object:FindFirstChildOfClass("UIStroke")
		if not stroke then
			stroke = Instance.new("UIStroke")
			stroke.Parent = object
			outlines[stroke] = true
			stroke.Color = glow[2]
		end
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Transparency = resting
		return stroke
	end

	-- Main buttons get an icon, and ON/OFF buttons get a real switch
	local cards = { [EspBtn] = "Statue", [BagBtn] = "Bag", [BringStatueBtn] = "Bring", [BringBagBtn] = "Bring", [WinBtn] = "Win", [DetectBtn] = "Detect" }

	local function dressCard(button, iconName)
		button.TextTransparency = 1
		local left = 14
		if iconName then
			local badge = make("Frame", button, UDim2.new(0, 8, 0.5, -15), UDim2.new(0, 30, 0, 30), 2)
			badge.BackgroundColor3 = rgb(88, 101, 242)
			badge.BackgroundTransparency = 0.35
			addCorner(badge, 8)
			makeIcon(badge, iconName, UDim2.new(0.5, -9, 0.5, -9), 18)
			left = 48
		end
		local label = make("TextLabel", button, UDim2.new(0, left, 0, 0), UDim2.new(1, -left - 8, 1, 0), 2)
		label.Name = "CardText"
		label.Font = Enum.Font.GothamBold
		label.TextSize = 13
		label.TextColor3 = rgb(240, 244, 255)
		label.TextXAlignment = Enum.TextXAlignment.Left

		local track, knob
		local function update(instant)
			local name, state = button.Text:match("^(.-): (O[NF]+)$")
			label.Text = name or button.Text
			if state and not track then
				track = make("Frame", button, UDim2.new(1, -46, 0.5, -9), UDim2.new(0, 34, 0, 18), 2)
				track.BackgroundTransparency = 0
				track.BackgroundColor3 = rgb(70, 74, 96)
				addCorner(track, 9)
				knob = make("Frame", track, UDim2.new(0, 3, 0.5, -6), UDim2.new(0, 12, 0, 12), 2)
				knob.BackgroundColor3 = WHITE
				knob.BackgroundTransparency = 0
				addCorner(knob, 6)
			end
			if state then
				local on = state == "ON"
				local seconds = instant and 0 or 0.25
				tween(track, seconds, { BackgroundColor3 = on and rgb(52, 211, 130) or rgb(70, 74, 96) })
				tween(knob, seconds, { Position = UDim2.new(0, on and 19 or 3, 0.5, -6) })
			end
		end
		button:GetPropertyChangedSignal("Text"):Connect(update)
		update(true)
	end

	local dressed = setmetatable({}, { __mode = "k" })

	local function dressButton(button)
		if dressed[button] or tabs[button] then
			return
		end
		dressed[button] = true
		local stroke = outline(button, 0.75)
		button.AutoButtonColor = false
		if button.Text == "" and not cards[button] then
			-- Color squares only get the hover glow
			stroke.Transparency = 0.85
		else
			button.BackgroundTransparency = 0.15
		end
		if cards[button] or button.Size.Y.Offset >= 34 and button.Text:find(": O[NF]+$") then
			dressCard(button, cards[button])
		end

		local resting = stroke.Transparency
		button.MouseEnter:Connect(function()
			tween(stroke, 0.15, { Transparency = 0 })
		end)
		button.MouseLeave:Connect(function()
			tween(stroke, 0.3, { Transparency = resting })
		end)
		button.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local scale = math.max(MainFrame.AbsoluteSize.X / MainFrame.Size.X.Offset, 0.1)
				burst((input.Position.X - MainFrame.AbsolutePosition.X) / scale, (input.Position.Y - MainFrame.AbsolutePosition.Y) / scale)
			end
		end)
	end

	local function dressBox(box)
		if dressed[box] then
			return
		end
		dressed[box] = true
		local stroke = outline(box, 0.75)
		box.BackgroundTransparency = 0.25
		box.Focused:Connect(function()
			tween(stroke, 0.15, { Transparency = 0 })
		end)
		box.FocusLost:Connect(function()
			tween(stroke, 0.3, { Transparency = 0.75 })
		end)
	end

	local function dress(object)
		if object:IsA("TextButton") then
			dressButton(object)
		elseif object:IsA("TextBox") then
			dressBox(object)
		elseif object:IsA("ScrollingFrame") then
			object.ScrollBarImageColor3 = glow[2]
		elseif object.Name == "VoteCard" then
			object.BackgroundTransparency = 0.25
		end
	end
	for _, object in ipairs(MainFrame:GetDescendants()) do
		dress(object)
	end
	MainFrame.DescendantAdded:Connect(function(object)
		task.defer(function()
			if object.Parent then
				dress(object)
			end
		end)
	end)

	-- Auto Win is the big colorful one
	WinBtn.BackgroundColor3 = rgb(215, 215, 225)
	WinBtn.BackgroundTransparency = 0.1
	local winColors = gradientOn(WinBtn, 10)

	StatusLabel.BackgroundColor3 = rgb(18, 20, 25)
	StatusLabel.BackgroundTransparency = 0.4
	addCorner(StatusLabel, 8)

	-- ---- Themes ----

	local GREY = rgb(60, 60, 80)
	-- A soft flash of the new color, so changing themes doesn't snap
	local Veil = make("Frame", MainFrame, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), 7)
	addCorner(Veil, 14)

	Look.theme = function(colors)
		if colors ~= glow then
			Veil.BackgroundColor3 = colors[1]
			Veil.BackgroundTransparency = 0.75
			tween(Veil, 0.35, { BackgroundTransparency = 1 })
		end
		glow = colors
		if Look.dust then
			Look.dust()
		end
		local a, b, c = glow[1], glow[2], glow[3]
		skyColors.Color = sequence({ a, b, c })
		for _, gradient in ipairs(spinning) do
			gradient.Color = sequence({ a, b, c, a })
		end
		titleColors.Color = sequence({ a:Lerp(WHITE, 0.55), WHITE, c:Lerp(WHITE, 0.55), WHITE, b:Lerp(WHITE, 0.55) })
		if moonColors then
			moonColors.Color = sequence({ rgb(255, 236, 170), c:Lerp(WHITE, 0.4) })
		end
		lineColors.Color = sequence({ a, b, c })
		pillColors.Color = sequence({ WHITE, b, c })
		winColors.Color = sequence({ a:Lerp(GREY, 0.35), b:Lerp(GREY, 0.45), c:Lerp(GREY, 0.35) })
		for stroke in pairs(outlines) do
			stroke.Color = b
		end
		for _, object in ipairs(MainFrame:GetDescendants()) do
			if object:IsA("ScrollingFrame") then
				object.ScrollBarImageColor3 = b
			end
		end
	end
	Look.theme(glow)

	-- A picture the player picked takes the sky's place
	Look.picture = function(shown)
		Sky.Visible = not shown
	end
	Look.picture(Look.hasPicture)

	Look.tab(Look.currentTab or MainTabBtn, nil)

	-- ---- Keeping it alive ----

	-- Glowing dust that drifts up through the sky
	local dust = {}
	for index = 1, 16 do
		local size = index % 3 == 0 and 3 or 2
		local speck = make("Frame", Space, UDim2.new(0, 0, 0, -10), UDim2.new(0, size, 0, size), 1)
		addCorner(speck, 2)
		table.insert(dust, { object = speck, x = math.random(), y = math.random(), speed = math.random(25, 60) / 1000, sway = math.random() * 6, tint = index % 3 + 1 })
	end

	local clock, nextStar, turn = 0, 2, 0
	local drift = { Vector2.new(0, 0), Vector2.new(0, 0) }

	connect(RunService.RenderStepped, function(delta)
		clock += delta
		if not MainFrame.Visible then
			return
		end

		for index, gradient in ipairs(spinning) do
			gradient.Rotation = (clock * 50 + index * 12) % 360
		end
		titleColors.Offset = Vector2.new(math.sin(clock * 0.8) * 0.35, 0)

		-- Half of the stars take turns each frame. It looks the same and costs half as much.
		turn = 1 - turn
		for index = 1 + turn, #stars, 2 do
			local star = stars[index]
			local wave = 0.5 + 0.5 * math.sin(clock * star.speed + star.shift)
			star.object[star.property] = star.dim + (0.95 - star.dim) * wave
			if star.size then
				local size = star.size * (1.15 - 0.4 * wave)
				star.object.Size = UDim2.new(0, size, 0, size)
			end
		end
		for index = 1 + turn, #dust, 2 do
			local speck = dust[index]
			speck.y = (speck.y - delta * 2 * speck.speed) % 1
			speck.object.Position = UDim2.new(speck.x + math.sin(clock * 0.6 + speck.sway) * 0.02, 0, speck.y, 0)
			-- Fades in at the bottom and out at the top
			speck.object.BackgroundTransparency = 1 - 0.7 * math.sin(speck.y * math.pi)
		end

		local camera = Workspace.CurrentCamera
		local view = camera and camera.ViewportSize
		if view and view.X > 0 then
			local mouse = UserInputService:GetMouseLocation()
			local blend = 1 - math.exp(-delta * 6)
			for depth, layer in ipairs(layers) do
				local goal = Vector2.new((0.5 - mouse.X / view.X) * 14 * depth, (0.5 - mouse.Y / view.Y) * 14 * depth)
				drift[depth] = drift[depth]:Lerp(goal, blend)
				layer.Position = UDim2.new(0, math.round(drift[depth].X), 0, math.round(drift[depth].Y))
			end
		end

		if clock >= nextStar and ContentFrame.Visible then
			nextStar = clock + math.random(30, 70) / 10
			shootingStar()
		end
	end)

	Look.dust = function()
		for _, speck in ipairs(dust) do
			speck.object.BackgroundColor3 = glow[speck.tint]:Lerp(WHITE, 0.5)
		end
	end
	Look.dust()
end

do
	local ok, problem = pcall(addStarryLook)
	if not ok then
		addLog("The starry look failed to load: " .. tostring(problem), Color3.fromRGB(255, 120, 120))
	end
end

-- ========================
-- CHRISTMAS TOUCHES: lights and a countdown
-- ========================
local function addChristmas()
	local WHITE = Color3.fromRGB(255, 255, 255)

	local function makeShape(parent, position, size, color, radius, zIndex)
		local shape = Instance.new("Frame")
		shape.Position = position
		shape.Size = size
		shape.BackgroundColor3 = color
		shape.BorderSizePixel = 0
		shape.ZIndex = zIndex
		shape.Parent = parent
		if radius then
			addCorner(shape, radius)
		end
		return shape
	end

	-- Lights hanging under the top bar
	local Lights = makeShape(MainFrame, UDim2.new(0, 0, 0, 46), UDim2.new(1, 0, 0, 9), WHITE, nil, 4)
	Lights.BackgroundTransparency = 1
	local bulbs = {}
	local colors = { Color3.fromRGB(255, 80, 90), Color3.fromRGB(80, 225, 120), Color3.fromRGB(255, 210, 90), Color3.fromRGB(95, 180, 255) }
	for index = 1, 23 do
		table.insert(bulbs, makeShape(Lights, UDim2.new(0, index * 24 - 11, 0, 1), UDim2.new(0, 5, 0, 7), colors[(index - 1) % #colors + 1], 3, 4))
	end

	-- Countdown on the Main tab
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
	local Countdown = Instance.new("TextLabel")
	Countdown.Position = UDim2.new(0, 8, 0, 228)
	Countdown.Size = UDim2.new(1, -16, 0, 40)
	Countdown.BackgroundTransparency = 1
	Countdown.Text = greeting()
	Countdown.TextColor3 = Color3.fromRGB(255, 226, 140)
	Countdown.TextSize = 20
	Countdown.Font = Enum.Font.FredokaOne
	Countdown.Parent = MainPage

	task.spawn(function()
		local step = 0
		while ScreenGui.Parent do
			for index, bulb in ipairs(bulbs) do
				bulb.BackgroundTransparency = (index + step) % 2 == 0 and 0 or 0.65
			end
			step += 1
			task.wait(0.6)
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
-- INTRO: a trip through the stars that turns into the menu
-- ========================
local function playIntro(showMenu)
	local ContentProvider = game:GetService("ContentProvider")
	local LENGTH, FADE_AT, ARRIVE = 5, 4.35, 1.5
	local WHITE = Color3.fromRGB(255, 255, 255)

	-- The logo and the starry kingdom, stored as text so everyone who runs this has them
	local LOGO_DATA = [[iVBORw0KGgoAAAANSUhEUgAAAtAAAAD0CAMAAACFK+GnAAAA0lBMVEX///8AAAD///////////////////////8AADMZADMZGTMZGTMZGTMZGTPl5eUAAAAZGTMZGTMZGTPl5eUzM0wZADMAABl/f5nMzMwAGTPl
5eWysswzGTMAABl/f38zM0wAABnlzOVMTEyysrJmZn+ZmZlMTGZ/f5kZABlmZmbMzOUZABnl5f/MssyZmbKymbJMM0wzGUxmTGYAADN/Zn8ZADOysrKZf5kZADOysrKysrJ/f5kAABkAABn//+XM5eUZGRnl5czM
5cyyzMz/5f8AGRk6hveLAAAARnRSTlMkAEhttpH/2iQkSG2RJEgkttr/////trb/JJH/////tkj/////////JP///////////////7ZI/0gk2pFtJP//JP////8kkxHGSAAAMzhJREFUeAHs0sehAzAIREEWiaX/
in+OR2cbv6lhIgTMEQIIDRAaIDRAaBAaIDRAaIDQAKFBaDwDQkcIcxA6lzAHodcW5iB0WZiD0NshTEHoaKcwBaHTLmEKQi97C1MQum2nMAOh029KmIHQ5TctjEDoaL9LYQJCL38o3QcgTgq9/Sl0F4CKE0Knv5Tu
ArDXCaG3v3ToHgBdx4de/rF1B4BwHx062r9SwO2lO44NXf6jBdzetteRodP/lIBbC7+yY+YNjppgGHcuZkRoAaFla7DdoNi4qd17v/836zBHJhIM4kjv3//kDc/7vAdOr7/Z/IXDciiMuxzCoijQE4UFQojx3f96
x5BjeE/xCJrmUV+c56tEtemzzAwLc/znKxN61mWLDH0LXL77HhaIUMr80HsIQgXEeWxmVydf3345xuskF+NHGSmLwqpLrLqL4z6FpbFhaUTYANjmOl927MWVV0sMfQ1OKLmYqwJBcJ4EuCCUJYCSYnnm74HwoX0R
Cz244FCyr/LUa68W/QcwXiMsWXxvqyY6KqaZNZKPjtlDP/x47iNyFnwQukgmohRAIVNhRFk6CF7gN/Rg4BkFexEgae1SBOeHRSuGLd7ETjaICI1uOrYCfcckeOCnaENfAS/VRsUrP71aFywttIjQPdZuNG4EFJQF
SeBpuPYApARGNAgU6A3U03SmM6Fq8Ej58y9xhr4GE7zdKhbNVCEWLDlobu9MUi8J7OwKG7Izm0eCUoYzRSV4/jgpwRNaeeoqC3zf8FI2atn+FfZzEpy4C/eecDLifZW+TWPCUhFq028iWgQ9/FbgkGrBAaMYmmvo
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]]
	local REALM_DATA = [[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]]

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
	Window.AnchorPoint = MainFrame.AnchorPoint
	Window.Position = MainFrame.Position
	Window.Size = MainFrame.Size
	Window.ClipsDescendants = true
	local fit = Instance.new("UIScale")
	fit.Scale = MenuScale.Scale
	fit.Parent = Window
	addCorner(Window, 14)

	local Backdrop = make("Frame", Window, 1)
	Backdrop.BackgroundColor3 = Color3.fromRGB(8, 7, 24)
	addCorner(Backdrop, 14)

	local Border = Instance.new("UIStroke")
	Border.Color = WHITE
	Border.Thickness = 2
	Border.Transparency = 1
	Border.Parent = Window
	local borderColors = Instance.new("UIGradient")
	borderColors.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Look.glow[1]),
		ColorSequenceKeypoint.new(0.35, Look.glow[2]),
		ColorSequenceKeypoint.new(0.7, Look.glow[3]),
		ColorSequenceKeypoint.new(1, Look.glow[1]),
	})
	borderColors.Parent = Border

	local realmImage = Look.loadPicture("Starry_intro_realm.jpg", REALM_DATA)
	local logoImage = Look.loadPicture("Starry_intro_logo.png", LOGO_DATA)

	local Realm = make("ImageLabel", Window, 2)
	Realm.Image = realmImage or ""
	Realm.ImageTransparency = 1
	Realm.AnchorPoint = Vector2.new(0.5, 0.5)

	-- Stars rushing past
	local streaks = {}
	for index = 1, 54 do
		local streak = make("Frame", Window, 3)
		streak.AnchorPoint = Vector2.new(0.5, 0.5)
		streak.BackgroundColor3 = index % 3 == 0 and Look.glow[2]:Lerp(WHITE, 0.5) or index % 3 == 1 and Look.glow[3]:Lerp(WHITE, 0.6) or WHITE
		addCorner(streak, 1)
		local angle = index * 2.399963
		-- How far a star can go this way before it leaves the window
		local reach = math.min(WIDE / 2 / math.max(math.abs(math.cos(angle)), 0.001), TALL / 2 / math.max(math.abs(math.sin(angle)), 0.001))
		streak.Rotation = math.deg(angle) % 360
		table.insert(streaks, { object = streak, angle = angle, reach = reach - 8, shift = index * 0.37 % 1 })
	end

	-- Calm twinkling stars once you arrive
	local twinkles = {}
	for index = 1, 34 do
		local size = index % 6 == 0 and 3 or 2
		local star = make("Frame", Window, 3)
		star.Position = UDim2.new(math.random(), 0, math.random() * 0.55, 0)
		star.Size = UDim2.new(0, size, 0, size)
		star.BackgroundColor3 = WHITE
		addCorner(star, 2)
		table.insert(twinkles, { object = star, speed = math.random(15, 40) / 10, shift = math.random() * 6 })
	end

	-- Without file support the logo is drawn with Roblox fonts instead
	local function makeText(parent, text, font)
		local label = make("TextLabel", parent, 1)
		label.Text = text
		label.Font = font
		label.TextScaled = true
		label.TextColor3 = WHITE
		label.TextTransparency = 1
		return label
	end

	-- Where each letter starts in the logo picture (720 x 244)
	local CUTS = { 0, 122, 231, 354, 473, 592, 720 }
	local WORD, WORD_TALL = "STARRY", 162
	local Logo = make("Frame", Window, 5)
	Logo.AnchorPoint = Vector2.new(0.5, 0.5)
	Logo.Position = UDim2.new(0.5, 0, 0.35, 0)
	Logo.Size = UDim2.new(0, 430, 0, 430 * WORD_TALL / 720)

	local letters = {}
	for index = 1, #WORD do
		local left, right = CUTS[index], CUTS[index + 1]
		local letter
		if logoImage then
			letter = make("ImageLabel", Logo, 1)
			letter.Image = logoImage
			letter.ImageRectOffset = Vector2.new(left, 0)
			letter.ImageRectSize = Vector2.new(right - left, WORD_TALL)
			letter.ImageTransparency = 1
		else
			letter = makeText(Logo, WORD:sub(index, index), Enum.Font.LuckiestGuy)
		end
		letter.AnchorPoint = Vector2.new(0.5, 0.5)
		letter.Position = UDim2.new((left + right) / 1440, 0, 0.5, 0)
		local colors = Instance.new("UIGradient")
		colors.Parent = letter
		table.insert(letters, { object = letter, colors = colors, left = left / 720, right = right / 720 })
	end

	-- "TRD Rhelm" is uncovered by a shooting star
	local SUB_WIDE, SUB_TALL = 366, 78
	local subWide, subTall = SUB_WIDE * 0.62, SUB_TALL * 0.62
	local Curtain = make("Frame", Window, 4)
	Curtain.Position = UDim2.new(0.5, -subWide / 2, 0.5, 0)
	Curtain.ClipsDescendants = true
	local Subtitle
	if logoImage then
		Subtitle = make("ImageLabel", Curtain, 1)
		Subtitle.Image = logoImage
		Subtitle.ImageRectOffset = Vector2.new(0, WORD_TALL + 4)
		Subtitle.ImageRectSize = Vector2.new(SUB_WIDE, SUB_TALL)
	else
		Subtitle = makeText(Curtain, "TRD Rhelm", Enum.Font.IndieFlower)
	end
	Subtitle.Size = UDim2.new(0, subWide, 1, 0)

	local Comet = make("Frame", Window, 6)
	Comet.AnchorPoint = Vector2.new(1, 0.5)
	Comet.Size = UDim2.new(0, 110, 0, 3)
	Comet.BackgroundColor3 = WHITE
	addCorner(Comet, 2)
	local tail = Instance.new("UIGradient")
	tail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
	tail.Parent = Comet

	local function sprite(cell, size)
		local image = make("ImageLabel", Window, 6)
		image.Image = Look.icons or ""
		image.ImageRectOffset = Vector2.new(cell % 8 * 64, math.floor(cell / 8) * 64)
		image.ImageRectSize = Vector2.new(64, 64)
		image.AnchorPoint = Vector2.new(0.5, 0.5)
		image.Size = UDim2.new(0, size, 0, size)
		image.ImageTransparency = 1
		return image
	end
	local head = sprite(11, 46)
	local sparkles = {}
	for index, spot in ipairs({ { 0.17, 0.22, 34 }, { 0.36, 0.45, 20 }, { 0.55, 0.2, 26 }, { 0.72, 0.47, 22 }, { 0.84, 0.2, 36 }, { 0.68, 0.6, 18 } }) do
		local star = sprite(12, spot[3])
		star.Position = UDim2.new(spot[1], 0, spot[2], 0)
		table.insert(sparkles, { object = star, size = spot[3], start = 2.55 + index * 0.19 })
	end

	-- Behind the letters, so the logo stays easy to read
	local Flash = make("Frame", Window, 3)
	Flash.BackgroundColor3 = Color3.fromRGB(225, 215, 255)

	local SkipLabel = make("TextLabel", Window, 8)
	SkipLabel.Position = UDim2.new(0.5, -36, 1, -24)
	SkipLabel.Size = UDim2.new(0, 72, 0, 18)
	SkipLabel.Text = "Tap to skip"
	SkipLabel.TextSize = 11
	SkipLabel.Font = Enum.Font.GothamMedium
	SkipLabel.TextColor3 = Color3.fromRGB(200, 200, 230)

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

	-- The logo's colors flow from left to right and keep moving
	local function flow(position, clock)
		local glow = Look.glow
		local spot = (position * 1.4 - clock * 0.45) % 3
		local first = math.floor(spot)
		return glow[first % 3 + 1]:Lerp(glow[(first + 1) % 3 + 1], spot - first):Lerp(WHITE, 0.45)
	end

	-- time stays at 0 while things load. clock always runs, so the stars keep moving.
	local time, clock, started, finished = 0, 0, false, false

	local function draw(delta)
		local shown = 1 - progress(time, FADE_AT, LENGTH - FADE_AT)
		local appear = progress(clock, 0, 0.3) * shown
		local arrive = progress(time, ARRIVE, 0.5)

		Backdrop.BackgroundTransparency = 1 - appear
		Border.Transparency = 1 - appear
		borderColors.Rotation = clock * 60 % 360

		-- Slow zoom, a small shake on arrival and a push towards you at the end
		local width = WIDE * (1.03 + 0.07 * time / LENGTH + 0.2 * (1 - shown) ^ 2)
		local shake = time >= ARRIVE and (1 - arrive) * 5 or 0
		Realm.Size = UDim2.new(0, width, 0, width * 467 / 760)
		Realm.Position = UDim2.new(0.5, math.sin(clock * 70) * shake, 0.5, math.cos(clock * 57) * shake)
		Realm.ImageTransparency = 1 - progress(time, ARRIVE - 0.05, 0.3) * shown

		-- Faster and faster until you arrive
		local rush = 0.35 + 2.2 * progress(time, 0, ARRIVE) ^ 2
		for _, streak in ipairs(streaks) do
			streak.shift = (streak.shift + delta * rush) % 1
			local far = streak.shift ^ 1.8
			local length = math.max(2, far * 46 * rush)
			local distance = math.min(far * streak.reach, streak.reach - length / 2)
			streak.object.Size = UDim2.new(0, length, 0, far > 0.5 and 2 or 1)
			streak.object.Position = UDim2.new(0.5, math.cos(streak.angle) * distance, 0.5, math.sin(streak.angle) * distance)
			streak.object.BackgroundTransparency = 1 - math.min(far * 3, 1) * appear * (1 - progress(time, ARRIVE, 0.2))
		end
		for _, star in ipairs(twinkles) do
			local wave = 0.5 + 0.5 * math.sin(clock * star.speed + star.shift)
			star.object.BackgroundTransparency = 1 - (0.25 + 0.75 * wave) * arrive * shown
		end

		-- Letters land one by one, coming from right in front of you
		for index, letter in ipairs(letters) do
			local land = progress(time, 0.3 + (index - 1) * 0.16, 0.4)
			local ease = 1 - (1 - land) ^ 3
			local hop = math.sin(progress(time, 3.0 + index * 0.07, 0.35) * math.pi)
			local size = 1 + (1 - ease) * 1.5 + (time >= ARRIVE and 0.08 * (1 - arrive) ^ 2 or 0) + hop * 0.1
			letter.object.Size = UDim2.new((letter.right - letter.left) * size, 0, size, 0)
			letter.object.Rotation = (1 - ease) * (index % 2 == 0 and 14 or -14)
			letter.colors.Color = ColorSequence.new(flow(letter.left, clock), flow(letter.right, clock))
			local clear = 1 - math.min(land * 2.5, 1) * shown
			if logoImage then
				letter.object.ImageTransparency = clear
			else
				letter.object.TextTransparency = clear
			end
		end

		-- The shooting star
		local fly = progress(time, 1.95, 0.75)
		local cometX = -60 + (WIDE + 180) * fly
		local cometY = TALL * 0.5 + subTall * 0.55
		local alive = fly > 0 and fly < 1 and shown or 0
		local curtainLeft = WIDE / 2 - subWide / 2
		Curtain.Size = UDim2.new(0, math.clamp(cometX - curtainLeft, 0, subWide), 0, subTall)
		Comet.Position = UDim2.new(0, math.min(cometX, WIDE), 0, cometY)
		Comet.BackgroundTransparency = 1 - alive
		head.Position = UDim2.new(0, cometX, 0, cometY)
		head.ImageTransparency = 1 - alive
		if logoImage then
			Subtitle.ImageTransparency = 1 - shown
		else
			Subtitle.TextTransparency = 1 - shown
		end

		for _, star in ipairs(sparkles) do
			local pop = math.sin(progress(time, star.start, 0.6) * math.pi)
			star.object.Size = UDim2.new(0, star.size * pop, 0, star.size * pop)
			star.object.Rotation = pop * 40
			star.object.ImageTransparency = 1 - pop * shown
		end

		Flash.BackgroundTransparency = time >= ARRIVE and 1 - 0.55 * (1 - arrive) ^ 2 or 1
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

	local SkipBtn = make("TextButton", Window, 9)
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
			ContentProvider:PreloadAsync({ Realm, letters[1].object, music })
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
