-- Starryz TRD Rhelna - V9
-- Total Roblox Drama - Combined Vote Logger, Statue ESP & Bag ESP GUI
-- Votes: workspace.Chart.ChartGui.Store.Players.<Username>.Votes.<1..13>.Value (voter from .char)
-- Statue ESP: workspace.MainMap > [any descendant] > StatueScript
-- Bag ESP: workspace.MainMap > [any descendant] > BagScript
-- Avatar tab: build any look from catalog items (client side only)

-- The name at the top of the menu, and the TikTok name under the tabs
local MENU_NAME = "Starryz TRD Rhelna"
local TIKTOK = ".gweniiiz"

-- Set this to false to take the Christmas decorations down after the holidays
local CHRISTMAS = true

-- The intro. Players can turn it on or off in Settings; INTRO is what they get before
-- they pick. INTRO_MUSIC is any public Roblox audio ID (this one is
-- "Carol Of The Bells (Epic) - Instrumental" by APM Music).
local INTRO = true
local INTRO_MUSIC = "9044550908"

-- The donut cursor. Players can turn it on or off in Settings too.
local CURSOR = true

-- Emulator keys: on = your keyboard, show = keys on the screen. Also in Settings.
local Keys = { on = true, show = false }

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
for _, name in ipairs({ "TRDVoteLoggerGui", "TRDStatueTracerGui", "TRDStatueHighlightGui", "TRDStatueESPGui", "TRDCombinedGui", "TRDIntroGui", "TRDCursorGui", "TRDKeysGui" }) do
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
TitleLabel.Text = MENU_NAME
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
FooterLabel.Text = "TikTok: " .. TIKTOK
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
					text ..= "  -  No other Starryz users here yet"
				else
					text ..= "  -  Sharing with " .. Share.count .. (Share.count == 1 and " Starryz user here" or " Starryz users here")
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

	-- ---- Sharing names with other Starryz users ----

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
	local IntroBtn = makeButton("", UDim2.new(0, 8, 0, 66), UDim2.new(1 / 4, -7, 0, 34))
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

	local ShareBtn = makeButton("", UDim2.new(1 / 4, 5, 0, 66), UDim2.new(1 / 4, -7, 0, 34))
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
		saved(on and "Sharing with Starryz users here" or "Sharing is off")
	end
	ShareBtn.MouseButton1Click:Connect(function()
		if Share.available then
			Share.choose(not Share.on)
		else
			Status.Text = "Your executor can't share outfits here"
		end
	end)

	local CursorBtn = makeButton("", UDim2.new(2 / 4, 2, 0, 66), UDim2.new(1 / 4, -7, 0, 34))
	local function showCursorSetting()
		CursorBtn.Text = CURSOR and "Cursor: ON" or "Cursor: OFF"
	end
	showCursorSetting()
	CursorBtn.MouseButton1Click:Connect(function()
		CURSOR = not CURSOR
		settings.cursor = CURSOR
		showCursorSetting()
		saved(CURSOR and "Donut cursor is on" or "Normal cursor")
	end)

	local KeysBtn = makeButton("Emulator Keys", UDim2.new(3 / 4, -1, 0, 66), UDim2.new(1 / 4, -7, 0, 34))
	Keys.color = BASE[3]
	Keys.save = function()
		settings.keys, settings.keysOnScreen = Keys.on, Keys.show
		saved("Emulator keys changed")
	end
	KeysBtn.MouseButton1Click:Connect(function()
		if Keys.open then
			Keys.open(true)
		else
			Status.Text = "Emulator keys don't work in this executor"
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
			if data.cursor ~= nil then
				CURSOR = data.cursor == true
				settings.cursor = CURSOR
				showCursorSetting()
			end
			if data.keys ~= nil then
				Keys.on, Keys.show = data.keys == true, data.keysOnScreen == true
				settings.keys, settings.keysOnScreen = Keys.on, Keys.show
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
-- SHARING: see the outfits and custom names of other Starryz users in your server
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
		addText("You and other " .. MENU_NAME .. " users in your server can see each other's skins, custom outfits and custom names. "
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
-- EMULATOR KEYS: Roblox thinks an emulator is a phone, so it can ignore your keyboard.
-- This makes the keys work anyway. Keys that already work are left alone.
-- ========================
local function addKeys()
	local GuiService = game:GetService("GuiService")
	local PromptService = game:GetService("ProximityPromptService")
	local K = Enum.KeyCode
	local WHITE, ICING = Color3.fromRGB(255, 255, 255), Color3.fromRGB(212, 234, 255)

	local WALK = {
		[K.W] = Vector3.new(0, 0, -1), [K.Up] = Vector3.new(0, 0, -1),
		[K.S] = Vector3.new(0, 0, 1), [K.Down] = Vector3.new(0, 0, 1),
		[K.A] = Vector3.new(-1, 0, 0), [K.D] = Vector3.new(1, 0, 0),
	}
	local NUMBERS = { [K.One] = 1, [K.Two] = 2, [K.Three] = 3, [K.Four] = 4, [K.Five] = 5, [K.Six] = 6, [K.Seven] = 7, [K.Eight] = 8, [K.Nine] = 9 }

	local clock = 0
	local held, screenKeys, ignoreUntil = {}, {}, {}
	local buttons = {}
	local showTest = function(_) end

	-- Only emulators, phones and tablets need this. A normal PC is left alone.
	local function helping()
		return (Keys.on and UserInputService.TouchEnabled) or Keys.show
	end
	local function busy()
		return GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() ~= nil
	end
	local function body()
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			return humanoid, character:FindFirstChild("HumanoidRootPart")
		end
		return nil, nil
	end

	-- The phone camera always swings around behind you, which fights with the keys. So once you
	-- use a key, only the arrows and dragging turn it. Players who never use a key keep it as is.
	local keysUsed, facing, phoneCamera = false, nil, nil
	local function pcCamera(on)
		if on and not keysUsed and UserInputService.TouchEnabled then
			keysUsed = true
			-- Some executors can simply switch the camera. The code further down covers the others.
			pcall(function()
				local before = LocalPlayer.DevTouchCameraMode
				LocalPlayer.DevTouchCameraMode = Enum.DevTouchCameraMovementMode.Classic
				phoneCamera = before
			end)
		elseif not on then
			keysUsed, facing = false, nil
			if phoneCamera then
				LocalPlayer.DevTouchCameraMode = phoneCamera
				phoneCamera = nil
			end
		end
	end
	connect(LocalPlayer.CharacterAdded, function()
		facing = nil
	end)

	-- Fingers that drag the camera: not on a button and not in the joystick corner
	local dragging = {}
	connect(UserInputService.InputBegan, function(input, used)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton2 then
			dragging[input] = true
		elseif kind == Enum.UserInputType.Touch and not used then
			local camera = Workspace.CurrentCamera
			local view = camera and camera.ViewportSize
			dragging[input] = not (view and input.Position.X < view.X * 0.4 and input.Position.Y > view.Y * 0.33) or nil
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		dragging[input] = nil
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			table.clear(dragging)
		end
	end)

	-- ---- Shift lock ----

	local locked, lockedHumanoid, oldOffset, oldRotate = false, nil, nil, true

	local function release()
		if lockedHumanoid then
			lockedHumanoid.CameraOffset = oldOffset
			lockedHumanoid.AutoRotate = oldRotate
			lockedHumanoid = nil
		end
	end

	-- ---- Buttons in the game that say "press E" ----

	local prompts, answered, holding = {}, {}, {}
	connect(PromptService.PromptShown, function(prompt)
		prompts[prompt] = true
	end)
	connect(PromptService.PromptHidden, function(prompt)
		prompts[prompt] = nil
	end)
	connect(PromptService.PromptButtonHoldBegan, function(prompt)
		answered[prompt] = clock
	end)
	connect(PromptService.PromptTriggered, function(prompt)
		answered[prompt] = clock
	end)

	local function usePrompts(code)
		for prompt in pairs(prompts) do
			if prompt.KeyboardKeyCode == code and prompt.Enabled then
				local pressedAt = clock
				-- Give Roblox a moment to do it by itself first
				task.delay(0.1, function()
					local done = answered[prompt] and answered[prompt] >= pressedAt
					if done or not prompts[prompt] or not (held[code] or prompt.HoldDuration == 0) then
						return
					end
					prompt:InputHoldBegin()
					if held[code] then
						holding[code] = prompt
					else
						prompt:InputHoldEnd()
					end
				end)
			end
		end
	end

	-- ---- Tools on 1 to 9 ----

	local slots = {}
	local function useTool(number)
		local character, bag = LocalPlayer.Character, LocalPlayer:FindFirstChildOfClass("Backpack")
		local humanoid = body()
		if not humanoid or not bag then
			return
		end
		for index = #slots, 1, -1 do
			if slots[index].Parent ~= bag and slots[index].Parent ~= character then
				table.remove(slots, index)
			end
		end
		for _, place in ipairs({ character, bag }) do
			for _, tool in ipairs(place:GetChildren()) do
				if tool:IsA("Tool") and not table.find(slots, tool) then
					table.insert(slots, tool)
				end
			end
		end
		local tool, before = slots[number], character:FindFirstChildOfClass("Tool")
		if not tool then
			return
		end
		task.delay(0.12, function()
			if character:FindFirstChildOfClass("Tool") ~= before then
				return -- Roblox already did it
			end
			if before == tool then
				humanoid:UnequipTools()
			else
				humanoid:EquipTool(tool)
			end
		end)
	end

	-- ---- Pressing and letting go ----

	local function light(code)
		local button = buttons[code]
		if button then
			local on = held[code] or code == K.LeftShift and locked
			button.BackgroundColor3 = on and Color3.fromRGB(124, 92, 255) or Color3.fromRGB(24, 20, 56)
			button.TextColor3 = on and WHITE or ICING
		end
	end

	local function press(code)
		if held[code] then
			return
		end
		held[code] = true
		showTest(code)
		if helping() and not busy() then
			pcCamera(true)
			if code == K.LeftShift or code == K.RightShift then
				locked = not locked
				light(K.LeftShift)
			elseif NUMBERS[code] then
				useTool(NUMBERS[code])
			end
			usePrompts(code)
		end
		light(code)
	end

	local function letGo(code)
		if not held[code] then
			return
		end
		held[code] = nil
		if holding[code] then
			holding[code]:InputHoldEnd()
			holding[code] = nil
		end
		light(code)
	end

	local function letGoAll()
		for code in pairs(table.clone(held)) do
			letGo(code)
		end
		table.clear(screenKeys)
	end

	connect(UserInputService.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		local code = input.KeyCode
		-- Clicks on the on-screen keys are already counted
		if screenKeys[code] or clock < (ignoreUntil[code] or 0) or UserInputService:GetFocusedTextBox() then
			return
		end
		press(code)
	end)
	connect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.Keyboard and not screenKeys[input.KeyCode] then
			letGo(input.KeyCode)
		end
	end)
	connect(UserInputService.WindowFocusReleased, letGoAll)
	connect(UserInputService.TextBoxFocused, letGoAll)

	-- ---- Walking and looking, every frame ----

	-- A new name every time, so an old copy can never switch off the new one
	local name = "TRDKeys" .. math.random(1, 1000000000)
	local gui = Instance.new("ScreenGui")
	gui.Name = "TRDKeysGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 500
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Enabled = false
	gui.Parent = guiParent

	Keys.stop = function()
		RunService:UnbindFromRenderStep(name .. "Walk")
		RunService:UnbindFromRenderStep(name .. "Look")
		release()
		pcCamera(false)
		gui:Destroy()
	end
	ScreenGui.Destroying:Connect(Keys.stop)

	local robloxWalks, walkTime, walking = true, 0, false

	-- Right after Roblox's own controls, so ours count
	RunService:BindToRenderStep(name .. "Walk", Enum.RenderPriority.Input.Value + 1, function(delta)
		clock += delta
		local humanoid = body()
		local direction = Vector3.new()
		if humanoid and helping() and not busy() then
			for code, way in pairs(WALK) do
				if held[code] then
					direction += way
				end
			end
			if held[K.Space] then
				humanoid.Jump = true
			end
		end

		if direction.Magnitude > 0 then
			walkTime += delta
			-- The first time, wait and see if Roblox already walks by itself
			if robloxWalks and walkTime > 0.12 and humanoid.MoveDirection.Magnitude < 0.05 then
				robloxWalks = false
			end
			if not robloxWalks then
				walking = true
				LocalPlayer:Move(direction, true)
			end
		else
			walkTime = 0
			if walking then
				walking = false
				LocalPlayer:Move(Vector3.new(), true)
			end
		end
	end)

	-- The shortest way from one direction to another
	local function between(from, to)
		return (to - from + math.pi) % (math.pi * 2) - math.pi
	end
	local lastGiven, lastShown = nil, nil
	RunService:BindToRenderStep(name .. "Look", Enum.RenderPriority.Camera.Value + 1, function(delta)
		local camera = Workspace.CurrentCamera
		local humanoid, root = body()
		if not camera then
			return
		end

		-- given is where Roblox's camera wants to look, facing is where it should look
		local look = camera.CFrame.LookVector
		local given = math.atan2(-look.X, -look.Z)
		local turn = given
		if keysUsed and helping() and camera.CameraType == Enum.CameraType.Custom then
			if facing and lastGiven then
				-- Roblox's camera starts from our direction or from its own, whichever is closer
				local change = between(lastShown, given)
				if math.abs(between(lastGiven, given)) < math.abs(change) then
					change = between(lastGiven, given)
				end
				if next(dragging) then
					facing += change
				end
			else
				facing = given
			end
			if not busy() then
				facing += ((held[K.Left] and 1 or 0) - (held[K.Right] and 1 or 0)) * delta * 2
			end
			turn = facing
			local missing = between(given, facing)
			if math.abs(missing) > 0.0001 then
				local center = CFrame.new(camera.Focus.Position)
				camera.CFrame = center * CFrame.Angles(0, missing, 0) * center:Inverse() * camera.CFrame
			end
		else
			facing = nil
		end
		lastGiven, lastShown = given, turn

		-- Shift lock: you always face where the camera looks. Roblox's own one goes first.
		local want = locked and helping() and humanoid and root and UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter
		if lockedHumanoid and (not want or lockedHumanoid ~= humanoid) then
			release()
		end
		if want then
			if not lockedHumanoid then
				lockedHumanoid, oldOffset, oldRotate = humanoid, humanoid.CameraOffset, humanoid.AutoRotate
			end
			local firstPerson = (camera.Focus.Position - camera.CFrame.Position).Magnitude < 1
			humanoid.CameraOffset = firstPerson and oldOffset or oldOffset + Vector3.new(1.75, 0, 0)
			humanoid.AutoRotate = false
			if not humanoid.Sit and not root.Anchored then
				root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, turn, 0)
			end
		end
	end)

	-- ---- Keys on the screen, for emulators that don't pass your keyboard on ----

	local Pad = Instance.new("Frame")
	Pad.AnchorPoint = Vector2.new(0, 1)
	Pad.Position = UDim2.new(0, 14, 1, -14)
	Pad.Size = UDim2.new(0, 192, 0, 168)
	Pad.BackgroundColor3 = Color3.fromRGB(12, 10, 34)
	Pad.BackgroundTransparency = 0.45
	Pad.BorderSizePixel = 0
	Pad.Active = true
	Pad.Parent = gui
	addCorner(Pad, 14)
	local padLine = Instance.new("UIStroke")
	padLine.Color = Color3.fromRGB(124, 92, 255)
	padLine.Thickness = 1.5
	padLine.Parent = Pad

	local Handle = Instance.new("TextLabel")
	Handle.Size = UDim2.new(1, 0, 0, 24)
	Handle.BackgroundTransparency = 1
	Handle.Text = "Hold here to move"
	Handle.TextColor3 = ICING
	Handle.TextTransparency = 0.35
	Handle.TextSize = 11
	Handle.Font = Enum.Font.GothamMedium
	Handle.Active = true
	Handle.Parent = Pad

	-- Sends a real key press if the executor can, so everything in the game notices it
	local function sendKey(code, down)
		pcall(function()
			game:GetService("VirtualInputManager"):SendKeyEvent(down, code, false, game)
		end)
	end

	local function isClick(input)
		return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
	end

	local function makeKey(name, text, x, y, wide)
		local button = Instance.new("TextButton")
		button.Name = name
		button.Position = UDim2.new(0, x, 0, y)
		button.Size = UDim2.new(0, wide, 0, 42)
		button.BackgroundTransparency = 0.1
		button.BorderSizePixel = 0
		button.AutoButtonColor = false
		button.Text = text
		button.TextSize = 15
		button.Font = Enum.Font.GothamBold
		button.Parent = Pad
		addCorner(button, 9)
		local line = Instance.new("UIStroke")
		line.Color = ICING
		line.Transparency = 0.65
		line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		line.Parent = button
		return button
	end

	local function addButton(code, text, x, y, wide)
		local button = makeKey(code.Name, text, x, y, wide)
		buttons[code] = button
		light(code)

		button.InputBegan:Connect(function(input)
			if isClick(input) and not screenKeys[code] then
				screenKeys[code] = input
				press(code)
				sendKey(code, true)
			end
		end)
	end
	for index, key in ipairs({ { K.Q, "Q" }, { K.W, "W" }, { K.E, "E" }, { K.R, "R" }, { K.A, "A" }, { K.S, "S" }, { K.D, "D" }, { K.F, "F" } }) do
		addButton(key[1], key[2], 8 + (index - 1) % 4 * 45, 26 + math.floor((index - 1) / 4) * 45, 41)
	end
	addButton(K.LeftShift, "Shift", 8, 116, 86)
	addButton(K.Space, "Jump", 98, 116, 86)

	-- The longer part on the right: arrow keys and chat. It's lower, so it doesn't cover the menu.
	local More = Instance.new("Frame")
	More.Name = "More"
	More.Position = UDim2.new(0, 190, 0, 65)
	More.Size = UDim2.new(0, 145, 0, 103)
	More.BackgroundColor3 = Pad.BackgroundColor3
	More.BackgroundTransparency = Pad.BackgroundTransparency
	More.BorderSizePixel = 0
	More.Active = true
	More.ZIndex = 0
	More.Parent = Pad
	addCorner(More, 14)
	local moreLine = padLine:Clone()
	moreLine.Parent = More

	addButton(K.Up, "\u{2191}", 241, 71, 41)
	addButton(K.Left, "\u{2190}", 196, 116, 41)
	addButton(K.Down, "\u{2193}", 241, 116, 41)
	addButton(K.Right, "\u{2192}", 286, 116, 41)
	for _, code in ipairs({ K.Up, K.Left, K.Down, K.Right }) do
		buttons[code].TextSize = 20
	end

	-- Opens the chat and puts you in the text box, so you can type right away
	local function openChat()
		pcall(function()
			game:GetService("StarterGui"):SetCore("ChatActive", true)
		end)
		task.wait(0.15)
		local box
		pcall(function()
			for _, object in ipairs(game:GetService("CoreGui").ExperienceChat:GetDescendants()) do
				if object:IsA("TextBox") then
					box = object
					break
				end
			end
		end)
		if not box then
			-- Older games keep their chat somewhere else
			pcall(function()
				for _, object in ipairs(LocalPlayer.PlayerGui.Chat:GetDescendants()) do
					if object:IsA("TextBox") then
						box = object
						break
					end
				end
			end)
		end
		if box then
			box:CaptureFocus()
		else
			sendKey(K.Slash, true)
			sendKey(K.Slash, false)
		end
	end
	local ChatKey = makeKey("Chat", "Chat", 196, 71, 41)
	ChatKey.TextSize = 12
	ChatKey.TextColor3 = ICING
	ChatKey.BackgroundColor3 = Color3.fromRGB(24, 20, 56)
	ChatKey.MouseButton1Click:Connect(openChat)

	-- Letting go counts anywhere, even if your finger slid off the key
	local dragInput, dragFrom, padFrom
	connect(UserInputService.InputEnded, function(input)
		if not isClick(input) then
			return
		end
		for code, by in pairs(table.clone(screenKeys)) do
			if by == input or by.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1 then
				ignoreUntil[code] = clock + 0.3
				screenKeys[code] = nil
				sendKey(code, false)
				letGo(code)
			end
		end
		if dragInput and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
			dragInput = nil
		end
	end)
	Handle.InputBegan:Connect(function(input)
		if isClick(input) then
			dragInput, dragFrom, padFrom = input, input.Position, Pad.Position
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if dragInput and (input == dragInput or dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
			local moved, space, size = input.Position - dragFrom, gui.AbsoluteSize, Pad.AbsoluteSize + Vector2.new(143, 0)
			Pad.Position = UDim2.new(
				0, math.clamp(padFrom.X.Offset + moved.X, 0, math.max(space.X - size.X, 0)),
				1, math.clamp(padFrom.Y.Offset + moved.Y, math.min(size.Y - space.Y, 0), 0)
			)
		end
	end)

	-- ---- The page in Settings ----

	local Panel = Instance.new("Frame")
	Panel.Name = "KeysPanel"
	Panel.Size = UDim2.new(1, 0, 1, 0)
	Panel.BackgroundTransparency = 1
	Panel.BorderSizePixel = 0
	Panel.Visible = false
	Panel.Parent = SettingsPage

	local function addText(text, y, height, size, font)
		local label = Instance.new("TextLabel")
		label.Position = UDim2.new(0, 10, 0, y)
		label.Size = UDim2.new(1, -20, 0, height)
		label.BackgroundTransparency = 1
		label.Text = text
		label.TextColor3 = Color3.fromRGB(240, 244, 255)
		label.TextSize = size
		label.Font = font
		label.TextWrapped = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Parent = Panel
		return label
	end
	local function addPanelButton(text, position, size)
		local button = Instance.new("TextButton")
		button.Position = position
		button.Size = size
		button.BackgroundColor3 = Keys.color
		button.BorderSizePixel = 0
		button.Text = text
		button.TextColor3 = Color3.fromRGB(240, 244, 255)
		button.TextSize = 11
		button.Font = Enum.Font.GothamBold
		button.Parent = Panel
		addCorner(button, 6)
		return button
	end

	local Title = addText("Emulator Keys", 0, 26, 15, Enum.Font.GothamBold)
	Title.Position = UDim2.new(0, 84, 0, 0)
	local BackBtn = addPanelButton("< Back", UDim2.new(0, 8, 0, 0), UDim2.new(0, 66, 0, 26))
	local KeyboardBtn = addPanelButton("", UDim2.new(0, 8, 0, 34), UDim2.new(0.5, -12, 0, 34))
	local ScreenBtn = addPanelButton("", UDim2.new(0.5, 4, 0, 34), UDim2.new(0.5, -12, 0, 34))
	local Test = addText("Press any key to test it", 76, 40, 16, Enum.Font.GothamBold)
	Test.TextXAlignment = Enum.TextXAlignment.Center
	addText("W A S D: walk\nArrow keys: walk and turn the camera\nSpace: jump, Shift: shift lock on and off\nE, F and more: use things in the game\nChat: open the chat and type", 118, 80, 12, Enum.Font.Gotham)
	local Help = addText("", 204, 60, 11, Enum.Font.Gotham)
	Help.TextColor3 = Color3.fromRGB(196, 202, 222)
	Help.TextYAlignment = Enum.TextYAlignment.Top

	local NAMES = { [K.LeftShift] = "Shift", [K.RightShift] = "Shift", [K.One] = "1", [K.Two] = "2", [K.Three] = "3", [K.Four] = "4", [K.Five] = "5", [K.Six] = "6", [K.Seven] = "7", [K.Eight] = "8", [K.Nine] = "9" }
	showTest = function(code)
		if code.Name == "Unknown" then
			Test.Text = "A key came in, but Roblox doesn't know it"
		else
			Test.Text = (NAMES[code] or code.Name) .. " works!"
		end
	end

	local function show()
		KeyboardBtn.Text = Keys.on and "My keyboard: ON" or "My keyboard: OFF"
		ScreenBtn.Text = Keys.show and "Keys on screen: ON" or "Keys on screen: OFF"
		gui.Enabled = Keys.show
		Help.Text = UserInputService.TouchEnabled
			and "Nothing happens when you press a key? Your emulator is keeping it. Turn off its key mapping (game controls), then try again. Or turn on Keys on screen and click those."
			or "You're on a normal PC, so your keys already work. This is for emulators and phones."
		if not helping() then
			locked = false
			pcCamera(false)
			letGoAll()
		end
		light(K.LeftShift)
	end
	Keys.refresh = show
	KeyboardBtn.MouseButton1Click:Connect(function()
		Keys.on = not Keys.on
		show()
		Keys.save()
	end)
	ScreenBtn.MouseButton1Click:Connect(function()
		Keys.show = not Keys.show
		show()
		Keys.save()
	end)

	Keys.open = function(open)
		for _, object in ipairs(SettingsPage:GetChildren()) do
			if object:IsA("GuiObject") then
				object.Visible = (object == Panel) == open
			end
		end
		Test.Text = "Press any key to test it"
		show()
	end
	BackBtn.MouseButton1Click:Connect(function()
		Keys.open(false)
	end)
	show()
end

do
	local ok, problem = pcall(addKeys)
	if not ok then
		if Keys.stop then
			pcall(Keys.stop)
		end
		for _, leftover in ipairs({ guiParent:FindFirstChild("TRDKeysGui") or false, SettingsPage:FindFirstChild("KeysPanel") or false }) do
			if leftover then
				leftover:Destroy()
			end
		end
		Keys.open = nil
		addLog("Emulator keys failed: " .. tostring(problem), Color3.fromRGB(255, 120, 120))
	end
end

-- ========================
-- CURSOR: an icing pointer with a donut on it, for mouse and touch
-- Only changes how the pointer looks. If it fails, the normal mouse stays.
-- ========================
local function addCursor()
	local GuiService = game:GetService("GuiService")
	local WHITE = Color3.fromRGB(255, 255, 255)

	-- The pointer, the donut and the star, stored as text so everyone who runs this has them
	local SWEET_DATA = [[iVBORw0KGgoAAAANSUhEUgAAAbgAAADCCAMAAAAM2ieSAAAB4FBMVEXYppzXpppmmm5hc5ytc5zVpZdlrtTWpWiXn5dwrJLWqpusb2Khxt7aoW7tzanhzKKbl3LUc5RRYHXty6rsyq3commnzaW3dWSil8ndomju
1dPYbG4fLFYUIEwRHUh0x5JqxefqoNYVIUzo4ODw19E8nMy2dGTs0M+2dGU0RG2tmo7tqsg6hLGujHykx3HSyHLsscZnm22gyqM9mmCziH7dr8cAADM9ZJdjpHZbqGq7jYhso5KshXaumYldoc55wXi5eobGdJ1l
oc3oyH4AAADxx87tuMjy1dflqLPsxqz05+jotrPYpa/UmajOl4/Wpo7P5v7ntpP+7bq5d2fy9vsWIk3NiZDtqcu52f7kp2jNlnnXtK/02+LombHmqYzKh3LaspfRiavrxpHy1a/x14/XuMbnmJLC3fvVxs7NeXLr
mcjXpXjqmHHLeavOepDx49dvh63niI9NmcbRxbath6jNZ2+ylq/miqv245COqchNptHnt3OziJP3xuXryKvpx3T2ueNPhrGMiKuNl7TkiW+vt86vx6tulbmNqIjUqMmPuJONt9BTl2hvpcrXisO2iHnYlsdRlbkV
IUxqpnW0l42yuKmya2avp5W1pbLw1HqQx5jU1c1Vp3ASHkmtqsaPeZUzTSFRAAAAoHRSTlMaYv7//5/+7v7+y/L/HR7k/f//oGSd/iX/YCD/6GEh///4juah/6NlY/8jIf+a//9sDin/GpoF/2agawxXqDP/PZOc
PwD+/v7+/v7+/v7+/v/+/v7//v7+//3+/v/+/v7+/v7+/v/////+//7///7+//////////////////8K///+///////////////+//7//63//v7+/v///v7/K///wrafjQAAPlZJREFUeNrtfYlfW1eWpiQQCIwN
eN+yOE7iVGpLV3f1dFd3z0zP6C3Se0+yYiIFniSQkGQh9sXYLF4AYzAYG5dxvJb9r8537n3atyeQEP6Nb1ViBy8cfd+95557Vovz8/okl+UzBJ+J+7w+E/d51ZG4e9lluWfJWYctc0aMxn6bL7/5+9+/+eLLT524
e6dc2RV1yViKotAPsvVwacsI0n2ikd/ni1+M9fd/HD4txy9cOF4X4k6c6s7hzeVzccqM1dn514uHRluuIKe6TzXq2P3jl+w6bOqOn+nHOnP8wMSdOJ1HGxHnUvgCbaqqyuLVa99ea/wnKiHIqdNYp07Xnb/Lv/xy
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]]
	Look.sweets = Look.loadPicture("Starryz_sweets.png", SWEET_DATA)

	local gui = Instance.new("ScreenGui")
	gui.Name = "TRDCursorGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 999999
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = guiParent

	local function make(class, zIndex)
		local object = Instance.new(class)
		object.BorderSizePixel = 0
		object.BackgroundTransparency = 1
		object.Active = false
		object.ZIndex = zIndex
		object.Parent = gui
		return object
	end

	local function sweet(x, y, size, zIndex)
		local image = make("ImageLabel", zIndex)
		image.Image = Look.sweets or ""
		image.ImageRectOffset = Vector2.new(x, y)
		image.ImageRectSize = Vector2.new(size, size)
		image.ImageTransparency = 1
		return image
	end

	-- The tip of the arrow is 10 pixels into its 96 pixel picture
	local Pointer = sweet(274, 0, 96, 3)
	Pointer.AnchorPoint = Vector2.new(10 / 96, 10 / 96)
	local Charm, charmFade
	if Look.sweets then
		Charm, charmFade = sweet(274, 98, 88, 2), "ImageTransparency"
	else
		-- Without pictures the normal mouse stays and a little donut follows it
		Charm, charmFade = make("TextLabel", 2), "TextTransparency"
		Charm.Text = "\u{1F369}"
		Charm.TextScaled = true
	end
	Charm.AnchorPoint = Vector2.new(0.5, 0.5)
	Charm[charmFade] = 1

	-- A ring shows where you tapped
	local Ring = make("Frame", 1)
	Ring.AnchorPoint = Vector2.new(0.5, 0.5)
	addCorner(Ring, 60)
	local ringLine = Instance.new("UIStroke")
	ringLine.Color = Color3.fromRGB(255, 160, 205)
	ringLine.Thickness = 3
	ringLine.Transparency = 1
	ringLine.Parent = Ring

	-- Sprinkles fall off when you move or click. The same 24 are used again and again.
	local CANDY = {
		Color3.fromRGB(255, 122, 184), Color3.fromRGB(255, 214, 92), Color3.fromRGB(94, 196, 255),
		Color3.fromRGB(110, 224, 150), WHITE, Color3.fromRGB(255, 150, 90),
	}
	local bits, nextBit = {}, 1
	for index = 1, 24 do
		local object = make("Frame", 1)
		object.AnchorPoint = Vector2.new(0.5, 0.5)
		object.Size = UDim2.new(0, 3, 0, 8)
		object.BackgroundColor3 = CANDY[index % #CANDY + 1]
		addCorner(object, 2)
		bits[index] = { object = object, age = 1, x = 0, y = 0, speedX = 0, speedY = 0, spin = 0 }
	end
	local function drop(x, y, speedX, speedY)
		local bit = bits[nextBit]
		nextBit = nextBit % #bits + 1
		bit.age, bit.x, bit.y, bit.speedX, bit.speedY, bit.spin = 0, x, y, speedX, speedY, math.random(-400, 400)
	end

	-- The normal mouse is hidden only while this one shows, and always comes back
	local normalHidden, normalBefore = false, true
	local function hideNormal(hide)
		if hide then
			if not normalHidden then
				normalHidden, normalBefore = true, UserInputService.MouseIconEnabled
			end
			if UserInputService.MouseIconEnabled then
				UserInputService.MouseIconEnabled = false
			end
		elseif normalHidden then
			normalHidden = false
			UserInputService.MouseIconEnabled = normalBefore
		end
	end

	local touching = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	local finger, lastTouch = nil, -10
	local focused, pressed = true, false
	local clock, ringAge, moved = 0, 1, 0
	local spot, charmSpot, spin = nil, nil, 0

	local function click(x, y)
		ringAge = 0
		for index = 1, 7 do
			local angle = index / 7 * math.pi * 2 + math.random()
			drop(x, y, math.cos(angle) * 110, math.sin(angle) * 110 - 50)
		end
	end

	-- Touches start below the top bar, but this layer covers the whole screen
	local function touchSpot(input)
		local inset = GuiService:GetGuiInset()
		return Vector2.new(input.Position.X + inset.X, input.Position.Y + inset.Y)
	end

	-- The walking joystick is in the bottom left corner, so the pointer stays out of its way
	local function onJoystick(position)
		local camera = Workspace.CurrentCamera
		local view = camera and camera.ViewportSize
		if not view or position.X > view.X * 0.4 or position.Y < view.Y * 0.33 then
			return false
		end
		if MainFrame.Visible then
			local inset = GuiService:GetGuiInset()
			local corner, size = MainFrame.AbsolutePosition, MainFrame.AbsoluteSize
			local x, y = position.X - inset.X - corner.X, position.Y - inset.Y - corner.Y
			if x >= 0 and y >= 0 and x <= size.X and y <= size.Y then
				return false
			end
		end
		return true
	end

	connect(UserInputService.InputBegan, function(input)
		if not CURSOR then
			return
		end
		if input.UserInputType == Enum.UserInputType.Touch then
			local position = touchSpot(input)
			if not onJoystick(position) then
				touching, finger, lastTouch, pressed = true, input, clock, true
				spot, charmSpot = position, position
				click(position.X, position.Y)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			touching, pressed = false, true
			local position = UserInputService:GetMouseLocation()
			click(position.X, position.Y)
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if input == finger then
			spot, lastTouch = touchSpot(input), clock
		elseif input.UserInputType == Enum.UserInputType.MouseMovement then
			touching = false
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if input == finger then
			finger, lastTouch, pressed = nil, clock, false
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			pressed = false
		end
	end)
	connect(UserInputService.WindowFocusReleased, function()
		focused = false
	end)
	connect(UserInputService.WindowFocused, function()
		focused = true
	end)

	connect(RunService.RenderStepped, function(delta)
		clock += delta
		-- Roblox's own menu and shift lock keep their normal mouse
		local shown = 0
		if CURSOR and focused and not GuiService.MenuIsOpen then
			if touching then
				-- Stays for a moment after you let go, then fades
				shown = finger and 1 or 1 - math.clamp((clock - lastTouch - 1) / 0.5, 0, 1)
			elseif UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
				shown = 1
			end
		end
		-- Waits until the new pointer has loaded, so you're never left without a mouse
		hideNormal(shown > 0 and not touching and Look.sweets ~= nil and Pointer.IsLoaded)

		local before = spot
		if not touching then
			spot = UserInputService:GetMouseLocation()
		end
		if spot and shown > 0 then
			before = before or spot
			local size = (touching and 54 or 38) * (pressed and 0.84 or 1)
			Pointer.Size = UDim2.new(0, size, 0, size)
			Pointer.Position = UDim2.new(0, spot.X, 0, spot.Y)

			-- The donut hangs behind the arrow, swings after it and rolls when you move
			local home = spot + Vector2.new(size * 0.6, size * 0.68)
			charmSpot = (charmSpot or home):Lerp(home, 1 - math.exp(-delta * 16))
			local away = charmSpot - home
			if away.Magnitude > 26 then
				charmSpot = home + away * (26 / away.Magnitude)
			end
			spin = (spin + (spot.X - before.X) * 2.4 + delta * 25) % 360
			Charm.Size = UDim2.new(0, size * 0.58, 0, size * 0.58)
			Charm.Position = UDim2.new(0, charmSpot.X, 0, charmSpot.Y)
			Charm.Rotation = spin

			moved += (spot - before).Magnitude
			if moved > 34 then
				moved = 0
				drop(charmSpot.X, charmSpot.Y, math.random(-20, 20), math.random(-10, 25))
			end
		end
		if Look.sweets then
			Pointer.ImageTransparency = 1 - shown
		end
		Charm[charmFade] = 1 - shown

		if ringAge < 1 and spot then
			ringAge = math.min(ringAge + delta / 0.35, 1)
			local size = (touching and 84 or 44) * (0.35 + 0.65 * (1 - (1 - ringAge) ^ 3))
			Ring.Size = UDim2.new(0, size, 0, size)
			Ring.Position = UDim2.new(0, spot.X, 0, spot.Y)
			ringLine.Transparency = 1 - (1 - ringAge) * shown
		end
		for _, bit in ipairs(bits) do
			if bit.age < 1 then
				bit.age = math.min(bit.age + delta / 0.55, 1)
				bit.speedY += 420 * delta
				bit.x += bit.speedX * delta
				bit.y += bit.speedY * delta
				bit.object.Position = UDim2.new(0, bit.x, 0, bit.y)
				bit.object.Rotation = bit.spin * bit.age
				bit.object.BackgroundTransparency = CURSOR and bit.age or 1
			end
		end
	end)

	Look.removeCursor = function()
		hideNormal(false)
		gui:Destroy()
	end
	ScreenGui.Destroying:Connect(Look.removeCursor)
end

do
	local ok, problem = pcall(addCursor)
	if not ok then
		if Look.removeCursor then
			Look.removeCursor()
		else
			local leftover = guiParent:FindFirstChild("TRDCursorGui")
			if leftover then
				leftover:Destroy()
			end
			pcall(function()
				UserInputService.MouseIconEnabled = true
			end)
		end
		addLog("Cursor failed: " .. tostring(problem), Color3.fromRGB(255, 120, 120))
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
	local moon, moonColors
	if Look.sweets then
		moon = make("ImageLabel", TopBar, UDim2.new(0, 12, 0.5, -13), UDim2.new(0, 26, 0, 26))
		moon.Image = Look.sweets
		moon.ImageRectOffset = Vector2.new(274, 98)
		moon.ImageRectSize = Vector2.new(88, 88)
	else
		moon = makeIcon(TopBar, "Moon", UDim2.new(0, 14, 0.5, -12), 24)
		moonColors = icons and gradientOn(moon, 45)
	end

	local Version = make("TextLabel", TopBar, UDim2.new(0, 238, 0.5, -8), UDim2.new(0, 28, 0, 16))
	Version.BackgroundColor3 = rgb(88, 101, 242)
	Version.BackgroundTransparency = 0.25
	Version.Text = "V9"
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
		local left = 10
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
				track = make("Frame", button, UDim2.new(1, -42, 0.5, -9), UDim2.new(0, 34, 0, 18), 2)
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
-- INTRO: the logo drops onto a pier at night, letter by letter, and the donut gets a bite
-- ========================
local function playIntro(showMenu)
	local ContentProvider = game:GetService("ContentProvider")
	local LENGTH, FADE_AT = 5, 4.35
	local WHITE, ICING = Color3.fromRGB(255, 255, 255), Color3.fromRGB(212, 234, 255)

	-- The logo letters and the pier, stored as text so everyone who runs this has them
	local LETTER_DATA = [[iVBORw0KGgoAAAANSUhEUgAAA9QAAAHQBAMAAACy9D+IAAAAMFBMVEX///////////////////////////////////////////////////////////////9Or7hAAAAAEHRSTlMAESIzRFVmd4iZqrvM3e7/dpUB
FQAAUMNJREFUeNrtvXl4JFd1N/y71a1ZwKBbrTE2i+3q1hiwSaAlzZBgB6zZDMQBy2s+yPthGRLC7mFLIAm24IWQsM0A+dhhRPKSBLzMsAQCs0iQAIEZqdvwsXrUXbYxiz3quvI2M1J3nfePququ6qrqru6uKi1T
53n8WNNLddX93XPu2Q+QUEIJJbQ6SJZX8c2zbATX7Opbz9+mAXKGa3TXB8O/p7NfkcvJHCSoVPpisbtr/MFbt9MPXyJWIIjU+FvSG3/+n5faPvScLygfvanpgS47OuV5waddvN/5Azvlx302jDu9/G2fuvXgDDVo
7vjBL/7VNeEthfSn79dsl69+/MYuLpL6WyIi+vEK5NfnKg1Qpibqfz9W543PbCCiquJYldcS1cY816tc5Q6kbyaiX17V411uvv5tnyVv+saf83D2/B8Umi9d+3Ol06ukp4yv6mMrD+pb9tb//D16sP73ZTTeWIT9
REQ/si/LPiKiat7jeo8h+rb93zcbi/auXkAYfAe1ot9sDwHoF5Y9L93hNjq7vl1+tfKgLjzY4Ed6pP7yfrq7/vdGAy3bU/+e8Tj3elzvMqJF2z8vNp9cf2PXIPxxidrRV3pl7LOP+Fz5dx1dua+xX3Q7HwzuzC4/
0ml62PrzLKKT9fXVGq9jj3HzEzYhbT6Oh3wrENkEwvr64delRGOvOkwB6MRoTyz9d5rvlTvB+g/tR8CBxuub3v7J9yiAzJcV6vUNSPcRna6DSY3XU+a931P/0lOsx9nrPqqJiIrNu4SIbBKjA3rhEQpGSz2cjU+7
o9WVgytYT3d876HGGy89duzom3kml1tWrDfWIU0TUbXB7PSo7fQlIjvL1zfvPa7rrXOgmrY/e+dgbPpbCkzVbk8I9odaywvrQdWMJzq/1zjG+m47duzYt16RyS0v1mfVcXkKEdXV7g02Dn+WpY/a3nQ9ju0UIKrV
9Xj7s3eqqLDXUSdU7VLLv7ndhQMePX1NCnzjdLvo2Lc+dWjm+1k5k1vOI/tZde7dY+e882143WTd/G7zhcd5PI5zX1ib4gbHs+c7urNzZqkzqnVzXksfbH/hk0F4Me0y1fbWNYH/vHbX22cXR8EyBltLQ8sB9R5L
LqcdqtdlRDTaOMOdisZljceZbL6eAe6oTUdr8eGWB1+ZOqVq51hLHwpy4Z8Gt6dtpFq6zsE3AWcfqY4DLKcAwB+8hwNgMUvzKTplZ1VrJ17ZYGJWP8qKzdhT3SJLz4zZ3/u2x1FtU/TMZW4lvF/yfaVzR9XBsY5V
70An/EW7226ZT4/6On4HzvoccGJqIQsQGIDUtbtGAWRj9pRz645ebv4T9f+bf6frmy9j/t/2VAOWSjL8YeORjcXeYupozt/aEBhq9o5/7WbLp/+9wy+86J3BPvcP7T7wjnH3a9ZyDR4VAB1St3JAyAC2bkvtAKQu
gwC9Q+3cuIpXVGKTCZHtzT7z/9thbNF1BkIp2P9X57qxgFCzD76zu6dZ/y8dfXzd54Ned2/r9y+e8BIy5v+zRwDgl4UBABo42A4gBygNxoqF6ucFc8rLPDxupM8NUZ/xITZhvpl2fKRZ33xnMKjZB7p2rf2vz3fy
6VcHXutXt3z33O96biTz/xdMA8B8IZMHsCAjNQzKgCFmqCXuGVGURhuc3XgnxV0QMUOrTilYz20fNv/XHBm6OBjUf/Sm7h/opR0sXztetcPW6qOpb3j+aEoxw4UCgIxZeRggcGxWADl+11nKe91T3AvqJqFtk/Qp
SyxkHVdr1pLS+SBQX/KdXhy9Xw7+2X/oRAC0kIzvz/sdjgAgmVZraWEIgGBshABAjjugnfZedwbAPH1tUJvSflOzpDdkFQeAbY6ndFEQqJ/z3Z6e6NLAmvuG3R1ctgVbv+iNaAl1xfhXRWQBENg2oMzid5ulAfJb
9wEXVytuGPOmVma+PN46wWSsPdTnfq9HOfW1oJ98b0fXfZWvq+fzaAk1KsDA4BD0uwc5ILBZgX67YEDd8I5LAfeEmrkEtR/UI/U3FJdy5966O9tCvf77vT7SM74dAVMD630+3vc/vDXUDMBT/3Ib6O5NeYCwhbMH
jkAmaLQ8DlKTD4XtX5IPV3sc9orF3zzgeeEHNfuE0vOjBBThf93hZd/j/fL7/H/NeIcAbLr28SBNygO0MAI6JgRnXMSOsNfe8jlGR91cLdVf2m77nsHPbq6W2v3I68ZDUDW/Eujwnejwshs9t/Gf7G4pMgFwARAV
QKpk+r/7C4wDGrCsAlzYUGAurh7ykwYKgLNt6JHwPrHTSmuon/yRMB7qGUHY+ukdc4XXLtz4VbSDmgDIumq4T4DUEGpFZrwulgXqYePfB2wAMh9cPbhaMd9Mt8n+ZWMtoZa+FspDSUHYuvNsUA9rn30dbaGGgKTU
6ipYpp/PqbIuSJgMERcpFtTmDjTvSEbQyAtzfPLsdsdAvuXbl+bDeaoAbJ3q/KQ4x/3SO0bbf40Alp+zxBwbASshowMC8YY7mtZEN/fZVd5Qe3E1t7+Z7SSn3wX1E78S0lMFYOv1nRu2fa4N9KR3oj1XawKSUhLW
C1nQEQyVhZeKxKJMXVAA3Q61g/mUAICxvB1Y3uasdmyTZqil74XmV2jP1pu7UGGbvSjsP4J8jYBM/2w9sjTE9DIbKnF4HNVbrr9uW2RQ54EjHlBzb9uK+WrlptmlNB7PdXK3hTq4nysEtu4moPL85g2VRwCuJoHB
/oK1fpICXeCCMjS37ZO+bueuazlYLgrmlvLApAfUHm5MP6i5/VpOqF/REdSpr4T4YBe3ERCsmwTTdc6LSl8N9C0SGK6oAOMEYICjJlLnqx6ryXYNc3nrVSzLZKaEDzUAexHaXQ5EruosFDre2BzUnMJgkewP9aVh
uoVTXw79qAYkpyr3pMB4ZCuWgY0BYE4M1FQSLn9T6hoOSDuz4GDRZC0YJ0YBAKpXOqCWbbC15GrjaFYgjTqkg9oJ1J2EpALQH7R++wldXdRpoP1LsJUFpOxxAcgMHBjgVMbgnBDus3pXHgCevQ0aUSQhTlPprgDA
19XWgSkKGicjx6MG0sD/ONyHW9ea5bqzc57q+IXRoF8b4CUAjAuADYGKkGdBQH8TU+8AADYwBAgsRAH1kvG/GgC6yYt7CQB+O+0+yt27oonr1dY11Q6oU58P97FY6+uNdnVRh9g/B0G5OnV+GYAMEmBDoIL0rILH
pzfljSr84R6Kz4NDrbpjMibUL7mhPVfzxv3pflztC/WlYW/jlhdku7vbP/Yd8vLAUGcerxr6GUFSUCtK56kQruXZYd5wjoPJPAr3SqUBtT8uS9MPuJ+gmat5A7wTnUItfTns52opJqQuNVy7y2Q8KNRsWC8CDBwC
koIKMic8Via1HQCYDDmynLNygw8bOYW8SYBXcdoPavv5Vwev0OlZ/Yzwn+6FnTjqAtLmwMqAHeqhijA2uYYcUEJ+ysPnbMhvxiFxFpEAN++Hin4sSAB06KrPEczrF8nUM59RbOE68lpv9s/hP1jf7gApdd2m4nkl
bvhCnS8BAPpJwzAwA1312NhGjgdpFp9FmJF0k1vMMjs6ov6C8QS1YjOAqYYLvBjUqDfpMfkInmgsYIpEd06UAIJBtcIEswD4AiCQg16WSsIdrJaMzg+1KYBDK0Ua8/rudGMnST5b1Ia9vuXS5v2baiyu6JCrd0bx
RM/xf2ukW72+sX1ygbk6x2cBQOYEKcv0ApU9ODY1BAB07DAAqkSbtlB7WeN8SHtwdROdKp52s4rSwsxqBTXbG8UTrdvdyvXfq6QYDQz1gK4CjGc4iZTCK6rngg5eAADzh2cFQCLivDPNwdVUtKCuAph3fbqK2nTj
eYRTmaupLX7EA+onK5E80buCxm6D084gx0MzVxteKhm6GOCY945T7wAAmitrIp78FJtgWdprYaFP19V0cjzGhEtWW99fRGdn9SuieZx1QR60QydKB4LBTDJh2YoAgGGQmuG8JBpv2dZiSADQjwgOCAGQENHnjFqM
WedqFJs2mXCYaTaurq9gzc3Crbha2h3NE60fD52rJf/EZ7fgE6YNzzggp4ZQWxhiVPDcaANZAKiUIThpkbO0c7NXS639a04hY/yZVZyx0BP+DiTHsj0xKsPin/x2tdJzOWMAqlqlW6ltADYPo8yGZX3W02Q2yuHm
BGQQde2jD0rOq2t6c254XYAvmqxOzQiOcCfv1gJC/ZaoHmm9n63VPdRjwW0t8/GlC+6+bggDO5SsJg2hIsDAXfJuhADQLIjxmIs+DKhTiqfxpAsA0x4IXm/984BvIMwLamk8qodI5cM1q23aGAuUaWRoZYef8Odb
rtvOeGEgz+fLgOzSuqRtAFArADIqIiqu5h42CANU8k7xd+kUjbMau6zXJgPFPKVe0gSC8eA/h9mzGECj/jAVyKQBgCH9MNv6l9dcIEjbKqMivI5q40SZE5rIGFCD4oPaltHI6x+ihtWs+jJrI0JGvg4kB9RPjU42
XRQ61KngAlyzFPCSds+1wxpO3LMdNDswwt366oACACUBlkU5Ig+4r9fHlbzK4aGIef/LSjH2CG9PekC9Ozqo0/mwoe4LDrX5rNmSLuYEoB28ZwhU2PrWvCBknNrCIABQCWBZlCJrfpTyUMtkB0tygDuU1nb3oXtK
epdvRYr6qIZl+4cJNXf2+2lBB0zZXNLF/XeQOHF4gaN2z46t2wDW1N0oBwC6CkhZmgXAwhfgNdHQUvOOpXAK8Cw2cLTgY08rw+N2dY+zel2U2uWuENONHHnv7ZvMmbHAAV6C+vhDhw5+usi4mHt4SBruFxlbqYQ5
Q4FQUYGMohejCWtRsfGbebeHoR5OG3Dk3fE2UD/gG+CqeUD9hCihXhd1PUxb2ZbRVYjcA//4qc8sZCra4RHwQRLcbSkIURFAhs8LgPEIyrmKvlmgkl07lOw5F9ZB4ssb9cypvUG4+sYooU6PhczVwSMl5rOm+gXK
gzRXBhumyt1DDFI/82w+VAJYjh8X3mdfz6T67dxtT7Dfx/rnT9hSztpxterCHPDwn5lQj0bqH9gdqgvcZm21pd+Z20oX0Ab6BcC2g1JLKpcha0avurpWxgHWX2ayPExzIqK8hGJDIgkH1M/9sfWLDID0nzZ1hllF
w22hdgXEptxQr4sW6q1hQz0Y9IN3mFDXVGgZDpA0BMoevBsMpAl52FasM0Qg6GUOaVg/AkC24kshc/WoZ+psC3WfuSO2BQ/VE4ArpD3throP0ba2R2ipwR3mKpkK+JAGaJl+YTgfHz8FgBFh8/XX5mE2/mfDAOOV
BSCjzE8DYFFUXpPXWckcahlzOQXgitjOe1tU1d2tzgupp4y+oMiMhgx1UEPNDOczXrbOvAEF0gmhAFyw1M6d118DMFk2Yl8AKoLxQWVOBTx85AgliTDnL9WaoZ6qg8O4YxF1L1sLwCdcCr8L6u3RQo13hizAg27N
RYttNEBD1mgvS0cggzRgyw6wZ+eZDCYDAxwAyuALg3QoGqvagIUF38ZFO2Os86vwseF++gVv//iWZ9e/tiTcQYeJiKEeQfgVjUHoqGWu/MTkapZjqBVSCiAg7VAqYmD7nVxjXDOgpjJDZrh2BADrn0VktR1o4R9n
nvJ39+Tlts/ofhbVN78JYLzomZ0i9RY67jGQ2TXUAW94n8XVZdO8Y3nwu9QBjorApu2g/pnNXAMJbvShoTIwkD+uApAjySKsis5NMwYATz17MgBXG1RqqiRxQB11B0Yvy7qX3wxYma1bDYSobC6PpIAOYxNHTWCz
AlS+9LACkCakIQBMFxyD5x9SAfRHAjWJVgKce0ab0wCw8ZfcJtTJo17EYyNMuaFej6hpPOTrBdPpTlr5/v1WFxSmsNo0ckBFsKsBceLwg4pNTpQY2PDxI1Hp3wA6gdq8hQHHewdcUO/zO+1pwg31UyOHeheWg45Z
jjkSAAQHBjiOq2wYKIENA3QQIgsIsAEFAFWAgfxMGQCLKAtc9dIzeMtsV+6Gn3yNZ7sfUlfdUCuRL/q6MANbQaV/fXqRbKVYIgfMIDUKKmBTHqQXwRVGMFvG9ZeBgdphFUB/RGmE061UStm5MORfid8y6DXkfYjH
BHU6H10uh7/8Lta52nppGHoBUh56AZs4cKLIjNYIRgmPrkLKHyv7JNqGQvvtUPPWu37JN4HKzq/uk2a3d3q4FL0HPIrUh0Cxkr91uZ1YVugCGQ69iBEAM5Blo2uvkResgumHI83+rnRgV9/vH7850ALqemuz29xQ
SzFAnY8f6lN7HbxAwuhipWIEmFelYYJ+BExGv7BSwEsAn1O1eCa1CLeXIONZde+lXRdb2FpODc4JdTqGbvc5xO5DaR7/IGQ+0I+KwAhQgpQHKqo1vWPQ8JUJVEqgaLtEM96MieSTRFv0h1p1eQTdYqHmAXUqeqSb
x3shrAwtf/r1pHOByIgFzwo2BMxAyjOcUJl0gdAANtxvOlBIRNtfNudxXDLHH6w5L457QC18YtL2DbPowR5xTBVLt85uRleJhGqLT5y4ollHFYxnQLNIKdBnMcBBx4Wc4UIAzKjWKvMAfSZ6djAo/oVJ8IjVeCYb
aC08KOfAu9gjHRNXM6WI4IlxAeZVCQBzPu9+bFqr2AvhNQaABEMWehkDCnQVOwCaAjJcq49C1QWLKPnby82nuAW4E++q1wWOtLe1rLNyzgPqXAxQYzRUqP3bBAE49Vp4JIOTAMtivsjTHPMqhgG9AJYhDcCAMg9g
TnDBRaRQb1DsBzVrqXhUvQzLoourhV/i3YSH8MjHAfUbEUlIMNDL+oLJ1QrmBXLAvMqyQKXIMEQagMF+AfAyBES0Mx6u90qFHPbm6g+0SC6iFlCbugBNe0A9GgfUm+KD2sWXtACAVCZzzIENASVICjAvIA+TaiUw
VQqRKy32zhS8jT9oaQLeyWlNT36gWU6PG/8/LTygVuKA2lUUVgxvdlFbQX8nB6DJ4DQrWB5UwAAHZoABZV4F2DABIJWiSRNtLutt/VSWy+Dj8M9rtznS9GkfBfx+L+0vliFyrqSjaYSRQR+I9KJiKmf9ZZ4agn4E
KQ6aAbbwigBSeQFgPu6piS3jAvpNXky/6HKF634XKSwb1C6NwM9SWrpu59Y/PYBATvCbAmaezcgANCZzvYhBDr2IDIeuIjXCZwAMKFSP6FOUPRKkzjoDt6jZ8Yc67cdKUmxbdrRFmw4b3X/5bYePfem6fYGuORfw
t+8SACqCQxfIccwDOYAEtmyjMoBBRRiFecaZEM3sDmm3syFgmz3KFC+unnMpYy6orzZfn1w+rt6K9h5eoPr8aQCo/sW+IFx9KqDM1QsAdMEXNCADzAk2BAhZulapFQA2TKJepSzArr+aR+JZcGBJHqqGA+qJFoWl
NplIPn0GFoUHu7N4uHpdoL7mXzCP39qfD+XbQ12b2Bu8sycJQAOyMNVwseucHZhXZUjDVNd4CEhtzWdmy4xrWuiJwe2WmouGWjbqwdU0GfigfABeUMfD1VKr0rH6i/W9rL/o3gAB60/u7aQnHBfrsCCDCkjlQTN9
r8zTIZXxVFYztDLGUQEGFcoMlhYuuC1kbdzymajB0tszXt3N6jc0PebjRrIaqnwOy3dWN+8oT67+dWMd7it2Fqhsr68zrgpAJr2IQQX0wzuA+SOahswFwmiXQIAGDIBltuy6/hrIGVmWo0hEaTpwuWdcwKt+9bdo
pDiYdNhHeB5YTqiDmO/vsCFzU5A0lA5G5WqCqwTBoasYBGj26MyxQwVQRSIBUMGasjcEMDk3zGVAlrNRJI26HV2196nNu3+d4ubqfe5SnqJ3R4mlohfUMZ3VzVmjXlxN9r34gyBQL16i+h0G7gQOPiuDQVRUDAMV
df7QbbdpgGBkRjDNnoQAALkiwDIyRTWnpUk6/fUlzUtSj4w0oK7udR9/qndi2SKWkaubx0h5eTUdzrxFNchVv7/5bz71yZGJABmKpGXmFwD0l5BSVJDAsUNlBiAnAMyrHNA0YR52jGbBBkeGw+Vmsh2uzt5k+I3a
fONvaoaaPibckR7Vm6HmQ+0e1ik1pdPUDrjz9h3OPJqYDJJHWHsvgAsCqcAXPaCCgBLSjxPQwOfJGkMHVmGmsZ8zymn6y2xw55BeK4DxUPSzAbSAmoDp8SZ/wznNj3rfTR5KrfCOkk4tK1en23tGC/6F4B2EQP1O
JE2uHQEEyhg5IaCDCQYyJTaVBKCRAIYJAHitnNl17ciWHQrkcJSzXcIASPd6As3jiVyTXucDLITlZd/rCTXFBHVfe8/otHc7l5BIlTELEpyz7TMCJLhhyG7uB9Bf5qRBAGzYCDqUFjbvyMryhTsyshyOdiacS+3Q
zqY9lsNyovCWuZPCc5GrxWXl6pTSioVdWlnQNtfBD8sy4wBpyA08rwCAkSEAhjmAitUE3DyqeSm1Iwsgc902DrAQBumRL9SGHu3e+dublm3Auz2Wgy73X7oYubo54OFOc27qVl8LOdSkMQWgAgauO6uogZnatTQs
7En0Rp21TLMD2zlAbOvV5jymsLha98k4UH3Gsqc861mZT1mA6WM77uPDEstjbS21TSBSuzur/ajMFABzbOCaORKG8Car3W09Fc1IE4Z+984sAMEyWxRYTTRC6W50h8977gHLRic+8uy1LPn4HLmfxIxVgDf3ZnBP
nKiFn35mp8qCbPTAuOAIVLM8U2AzFyBT7xVgQwYTz6eGzfNxMCtCYWtLi/cyK8gTapfHetydHa17S87pZRbgqXbFPdTxZLKONHBaUADMFzA/ReV6dc92cCwYEUzTVwYA5UHFqgjZzhFGx2gL6qLHE5jvUZtOfC93
mm4eX+nLOwrLl02Ap9sluupdJ6oEEq/GFLXKEe2gCs0IdAlI20jTGr6yAWN5+xdGeKUMyBws1x/OeDXh9IsW4SpJoKYHb4b6bLeE1LzdomKZBXizoejf2aG3nCQ/rtbvlgHoR2+9HagIczrH5n6HVrbZcKCQNETH
blPBQNqAEkZnidQFTbpxoQXU+72hXq+4VFzyFJw1LDNXs3EE6TIWSEqLbri6nAOA+S8VAU3TDJ4YAQCuW/Ppc+YJPcDnDh0qgEPTFrIIQYKnn2Vs7t/aUjN81c5D3jlaHgvYtA7DLQLEcULdNjVVDZaT1HV/WU3i
MOYqgQQDANpkzLYtCSYz2Yp1MM6ydGx2rsBAQmM5EdbcU32yoZVV6xqacPCmBtD9Pp2RX94O6t0tMnziFOBtmzqrXatlwaAuZXi9GF3IHMDClgsAoH/W7MScsm6Rz89opAEawfhkzxKcAGCyEZyq1ieazlihH9bk
UXD94rntCmtHfdqjxA7109ucqSIcqH2jshUJZk8UzGsSAJKuIQCsv2BWaw30m1xNxwoLXBhT1TKhjKjXAKD8s/qNVw9Ysb1TLhewmfXsdovnm8/qaY/ux94GHaRek++76c4fFOpsuGc15ow+RjIAvcwAYNP2MoCM
oZuTddZxYP6wxhmHRuF4yiyuvu95jRde8626O2GqWZVS2wxMYIrnOqRbVblKnrkp8eQcye3qcEe7u7Av/+l3Z+vFegWmAGzL48uALB9XrYHm5gXoWGEBkI0hejIPadyp09f7mxfXHSiq4TzU61tC2MoK4TH63WLf
piU7px3U5bigRmuoERxqgqfgagM1FYcAEAOAObYdkLbrKgfjM+bPW1oZ5g9rwIIMILR5Wy10zNdPG+XUJ5q42i1urSyklDd35Foo4JAi7ObTqdpMXTcsDFghToVcfUfNshGOzcpxxmT58bPMeH3AnJ5BcwXBAaVs
tICnMHwoLRSRr00b8B6pJ4jf7ifGR53JguS5oku+UOvLBG4+osRj1hpqMkfLbtq++ZrHH07JslyzujmaYS1UDmsApH4yLhcCW7OrRftwiNVpsGZG/fyhZt5Qj/rOQY0d6t0+I8e9s82YEvbvzxuGNQegT2Uuv25o
fkqWZX5CNSXssNmS9PisgCCjs11IafLt9/VnjYpoHaiakBTdjsWrWwq38VaFMxJijHdgS0skq2h1ArfS4II+wYmH8nVtZ2ZhZDs/WoAMzAlHsiivHC4DJFh/KH1brNTkdp+47z3CRFU3FbQGV/9m0vuoIs8gg8Cy
29VtbFM9+NCmpS67/t/Z2F53lQXomBBgVHBMamWYnxU2dYybjC16t7Vaf+IdaEA96dxh85PeD6x7vipWAFeznpLR2vdLaPcrVFDqKrh+O/DANDSQZkFtJIvKjz9k9J7Mhah/dyQZKoYThNwTTq1n455bXmoLdRUr
gyi4B0VvBW6LDXWk0eKHjn722GcEKhppZRMLYxgB02cBgB7MmlcLZUI97+AiZUMjszc80bwfuOLKP/aHOg2gpioxgSm1tKU0nzHV7Y1UqWkGgOrrL0tzYS3F/MFfzgIVDWTGG5jpK5srCADmdFTG3VKP8c4PcOpg
CpxwfVzUvLla84yGFP3TBYpKbJ5REVxNaBXz1FqK7Lwv1NV7bSw2Pw8DanP5HjGx/Z4AAO1cxaFR1RdfzshZgDSt3IlLIvDO0Pfu5i57SZz29jionr2NDvhDrcYloqXxvcGhTiuB/RGZoK4XfVopojlmaG2XAa7J
gGzIb4vH5WauzozkcjIHtEpplmSjTCCAlhJcIZrcPQ2cFNy+gUXVKXm55zrw9klA6rL4UFLhTU0NPgG4dEWxuVqOm/6whT/mBIBVjJrMhWzTbjCumtmyIydzyKxfm5NLmuAi0ECAC4NDXVqaAKg4aldIhPVMzLmO
qtcykFgJUHfizbwWgbk6G9ihelwGgAXbQSI4y04DQGY7GMD471Sbkc1koCx4XYBLW6/JcRmMy8hkMsdmCkwGD6C3dWB7PHI5AOwdtQZ6ej2x4vUq4x2l9sVIAz2MdlEDK3DNEvzBJlWYVAVZQHAYCd8wZp8aIzTN
Cs7GqrItO4YZB7gMQB7hXFMhU7iJPEYnsoOOKnm/QJDwqteiFjqxuiyhraHWpZp9owichRZcraRv550ijgqmUJB2GlZ1f8mR+89B5Ubq/eZrh1m/sELYbPOWHZw0EaDOR+50Myw2wVK0w8g8uXpdAPOntExRzJYS
5twQetN5UEFu9qrA4OqMaWrp5lE9DM1woOiNs1jaOcxJ8EaywuCuHTIA1lY+U6fhw+peM8NEN9ZtX3vplg4AdbB4Bx06dOhwj5IqG1wPe1OnnQeCUe2hZtcUQ0oBiYEhDoCxigoBQMqSyTMVta7rbBnmAMDrO5YN
7hzmjldCqzz6u5Mm1EV7FRY1tVn04iOfMzs41CfevGvXrp1P+3RP0r7lRC/JLrL7dnfeHTpYf4qmhTihYkAB2IgsA5D5nEoANEkRIECul3MJILVzCACzZyCxwZ3DpGmibfyrY6gfeRIa6WPCwogCrIM00RvUP7tw
DwDc/8rN+0OqseYtB+K+pBPXUydxxlLTh2tlPLgdlNoOcDCZZo2JPIOKqThTCcK0uLYMA6ZK1jiER3YEKb4WWte5DEUARQtVauEfrp8ir87yHqD+9SXWL9euuURElBV+SeMO130+9LFbPl0Q6QjH1iw2D0GWZZlT
CTIHiWFwY6YKlYVZfJHa4VHnwaQt2zm0NvYWy3e/ZkVAn8aS2la61Rd03dzc3NEvjXcHNV1h01m/fwmiCdan6/imvthRuJN3UfxapxmBTa/YMsw1xphstL8BWBZM5uDAfAEQ0AQwOGxHmjTN6BM/sHOI2vdNFr0k
pS35JPzqPrzDMrkt132Ke2i97T05zn5xP7vyy9HUelxhBiqe/fbWlvKJ1jkMneWNnCjm2bPP3kyaLINjzlDCUlbuKCqaqT9LOxUA4Ay0wFE5VsDABQuc5fjmHbNtgexHr5MrinYBzr2gbuKdvi9f1gXU9CLnv/+j
21iYzShhHpdI/celApAv/WqbyxwJc75mbX8emQyrzOYgg44JABAZq6LD9KiQwIDB1AzQtGP82BENMl/gyA2MjGRb66rSWz4neu62ULAdP945CM1i8hIvW1a04YPFJju2dul93WaCC99xTABw8VxZZNs3FCr2lErD
uFNHOio4QMenrgWgHzHWYrDuKyuYcS1mMDU41+dmyzRrRMUqKGXKVw1NtYZ6Sy/DX04Z//uds+Gklz7QfB5OTHS+Sr9waWk3IJoBeJmRHTm50+O2r7Nfpibn1okpAHSwABgnM4CFnBXWMl8QSBk2tcygzR0uzTSY
q3KsuKU1q8jalh4SsBeL0GElnBzoZFrEeOcMQW5g/7U7iWTbeaz3tiLdOvIXnJtJv00AlcMloymhDICkute2UjahHjRf4lSaNSZ31b9/ZKBNPiinXjIRp3FzvQS82Em+Q8YNNQWdDmzz2413d9sTYejuerEXNQyo
5JzfuOv2cuVosSJA2qxR1m4qErLRug4gsBFuRrq0SnOn8PkHd7QbhNlL/t7fLO21lo6cbDLdieCUgkzHOerx2rcQvmc0KC31+H26xxlq0b906ODtQi9rQivZ+2QwgGZN9qnzOWkl1dV5Y4vSxuzvBeqTho/xdjc3
T3cSJpaCfMWr6fapYqzZo6FCjdImJzTzt95WAJU1zXSNiZyFUcWa6LF5yBpwX3HXuJVS29o8qtZ7G6xT7lZuxU5SbqUADtqlA8HO7/DnEgf0oHTsPKvds8OZ91spA1QmTVPtjSYYMK+aCzRilXNRxQ3b3EJLxUwO
xb1YPQD8xtUDq/XkUPeCq+1Cpx70s+WDuvfS0WObtgHQeHMnTDIcYKbexhtHdaoOfqWkeigPm7eHG8OE94yWWYcA70zXC8LVt3nzerG3cfI9pNIf6Pks0L+9SwGwwB09SK2mJJZWxkCWH0xSLPA1j41GFbZre5CH
7om+0fCOii7mdAWB2mc+xk29ndDZnrY3WrlY22vkdNdD19TrPGyBEJNPJCsDxTyXNTPQBQZtruzuo8DABnYOhRrD9JKuE6cO9DCSTWrfSqjmw74/6A3qsa4fWVfRbb5RQxE78uyrAQg7aPMLIAPtjGwd1aZVzXZY
26dSEmykv1Rufix58Lph/7yjcGb7vOeFvWi+AaA+5bfJVERbhRq4YKsLqHH029cNAWSPSNbqXeOsGsz6UW2aWoxTqYyBfEVrUsMJGhu8diQnA7Ic2TCr6rRTbnXD1S2/M++3U/ei9+aTodha3UCt35Z+65A9MRTQ
y2bFZV1Am0c1Wf0oOagi2LXzBWgVV49QNnjttduzAMvIrrOah9sbzlS9l8LWgwt+b3y2i5tcF8KWPx6KgHjgc2dfp4CEDetZIRumnFVuW/eKjhj2EkOlLFLnz2oCTR4zAsAGt+zcOSxzyFk5EgGOpp4EJ8LmMl8P
++meQls8hJlk5nbNd5OpQEeLO+l2TUWmrjMdE48zuirITQ5waZhrRkxT02jQKL8WbrWLZVkmW9CggTWdiWFDfaTtcBN3+We6rQAnX6irPVVw8tBsrS4t9BO3ZXdJpRkBmZlI1KZv4IDVfrCe/U8YMPJMDPk9NFNu
1m+YGd1mOTkzWNLKxO3ohjTSx+1EUkMW4FXfuwwyjDMCqF1z2Lulo7c/uPO6vxgSkjVyRz+8YJTsyE1aWd3UIk2kzm+VcyLnRnZu2TE4ko1QO6uf0iJkqFsk4u7DcrjAF8PaRfqtR1hmy47Hayxj4nJXMWsbpGcW
6kGwEasBjhCQ9LLbLyLDCGUDLDM4smXHyDCvXxSMh94vbHFv59widW7atNfNg8Ag8V4SrUIyXm4rg20d0kgzgZs3uiqYnhWyLCoz0cyY55OdK5t5hs5926jezeW2jOzIAjKTI2PrfVFw9Vw0Eabura5j4S3YXZ8V
kIaobJ22dPBBw0Vq7EMrrWxz1soqg2B541XGwRtGeb+mMVYv8ZDl3EgWgGxI8Qi4Gj/3HDwfAGo9eB5Xr04U3l2SEFpkN3R/FtDBI+AyqF5gd2LKFk/RTauabe9vhJ0zjy9YtnJpruB3B2xgmIfo/fZY+smmCaJB
oa52B3U3Exe4d6OD7lNQeop81249UtYAzUrZpxlzdg8A6OZRbcpvmQGakM1XGbTZUsnW9tU4quvmjJkhxwAwiqC7/mtcZrXexvPenqvVcHq1925jeU3D7bn32vFbDxUAqljVGZqt/M+yqgcN+c05SINs9rPTaMbK
USEhA+DORxNdtscISidfTDc3QX2gV8doKzj3LwPUD4TaZo+O3TrljgIY2dZmWoKZVSYzowNOyW6IWZEXDuas76loBABEnY6mCExf3TLZJuDXBKvUzpnTMtNhDvHTvnA7KtKc8IudmZw+MNTYpBrrL1gO8zrzasyd
o6+VBABNGEYaRTEeZbaTo7YBtT+eSyKaJK9uD1gPv00mdMlhJo0Y3cxGhiAAJoNAEBWPpTLaZdSdoWTEOoF6n6x4+nBTIGNLdGfF6vE7yzwqEofCXzRbT4zMCCfNFgER7lg0kwHZUU1fKZXJHhARK6Ctp9TuQK6F
0mLP/dBKl8/zO4QY+W4tHI38hMFhUBkMHAIAVVw7VjDe5EQRpJUM6R/bXCv/3tDBubolmjUVcWcmfC4CTc9NJVGHeiSP+TIgmxqN5mpBSZxxcNnOU1QqCcTaqBcATvboLaOO4omRc3VX+RCd07wKIMNVjkxOpjnV
KK93p34aHUh504YjrVIWdsFKsXB3Ve0NahEy1OgNai8PUQTrqBcBZBQSbGSY04wR1iRbV0DUwxxigTEwA3PrTa3RPyVOUluOrO+x9XvXJR6sSwH+y3gWTS8AeGgbWGaEs9qUUVUtQNTUCCMLIjCZN+lEJlNTDzoN
QgjkL4YpwLs2IroNbN2CWM5qI6lpSz8bGeaoqOBGG1JNuEWxgCxbrXCsVPySFp33uwV9qqVKLXWa3YNwmtR1aVbXDsQFtQpg847BLVmQmfiteZY0CzNF1GFqVcpO+R3PWe063UqdaeBFrCT6DWKCWp8CkNo5MsxR
KfMG0lrzUU2MybzuFTX94+XejdKubnpvKyVGQk/TZysx+8DfERfUdBgAtmzPgubKMgcIQrhGO3BoArLciGpZKQ0CkDnFDTU+ECHU1Xj9okuTcUGN40Uzv5VmVeY9oBKSAgK4LabFQUClpEWcG+xHjxbbG1u8S2NL
75aru9P8TyM2qGtHTH6cMwwnE2nNKb8JkGVZdvQYJa3cbGrFNYqyqRNVZ1xNYUPdk5H3+gDzc8NatUMqAGiVuYIRtxAwplk3WdVgcnPn4JJtc8QrwHHftL+7qUcXCsUK9enJYFCHIi5PGMNI5w5rgPDsEco4NDCZ
NfKKmKF/i+ZFis2VQs8XvnWVUm+BsXih/vewO220Th2eAlA5eIcASCMBUFP3MYkTAM77mdMrahzVdhUuPq/Z4nOEX6Qq3kGJDRru4jvV3bHOpHjgtlmtMneopIEqBlOTcEhwDghAMAfS0EplAUCz6d8ivgnh+Hmj
2W+ts3WK6pQZ7eI73xPxjh852j9Ex6agCf5wud+d/smy0IiRBnBmY113rxRdU2Nkop9d/FPumUW9XFB3oUrVroxZ8ugH56gEgLSU6IerdQrjBGgMR17O7CullYTg0GxCW59RY3UzPf3n3MuJvFwCvAv6rghhAHyH
eWdWzmDZo397BkIAeqlg5PpbTD1X1qipIncm3oX63dOKALA0vcxQdw1D9crl22Uk3HONmAKCIIGKw9SqlMqurIRKzLd7//P3A/hGh5qwHrbTq2uovy4QN1fD6TN0yu+MQmZ2KKsfSVTXv+MOVTdhfc0f3PbNGzrU
aaor5axeugHLBzVpRpWGXS5nRb2llNl9VAMEVcrLkGrkvuEfXtexfRu6XS26TEL5e7GMUHtMImMyNCOjX5IbzrN+vVQWWJnUI9RdC/BOufp7E1hOqMl1YYlM+Y2BRrCDQSsZBrVIoO5SgJ+6AssKteXrJFuqkTAl
+Eh/oweWVppdqUzdFmotGq7uMERRe+EyL6Axp8eWKCjVT6DU1Xav6HzZSBFdhVAjGq7uDGp95zSWl6v1ZtdmDkQGk2+yzVUS2qwAzOqAM56rO99h+sdHppd9nZqglrL1DbXTkerv9nYP5FcI1Onl4eq+oK4L0mY+
vvxANzoIW0xdD0ymrnYI+rJLw9l8cdGjidgKhFqEvVN4B1xNIyqtEFFYcjR9k7JEZPzrwjzrF/WkspK7UiuTc82dWpkCXHQy8yVsWipoItLJEB1W9li/xXIEIQCZgV0Lzuo9ysykYMf+zJqdLWWcmWpZKAXDcZLR
gUVYPlGzqajMN22zqZlW9yvHfXNpbWjg0VJqBWw3C2pbj4JM1kRTzspbObNnJbhLtRg4Nm1bA1ArkYY70vmVs+1KlqIhD+bMmCWTB7ZezVuUahlZSQyDqwJqHnKVdK3YeS/klcDVRmUPWGYwl+Vm4picGdw1ZK4Q
kwEqlTyaG3FgYJBHlNe6krl6saNPX7+CDmuj3U0uKwOaRhrAMtncUANAmXvN6oEMBrlRjMgu/6tr+Kq0q8ei1bQ2BDFQeExQX2XKDxKGip3JNjUH9prVA8ZJVph1n9JnbgR+dvEq5OqU0iXUAYUu271y2HpGmKW1
gjQBMDmbkx3jl7VKRXgeL4wzmEMiXncjgIvyqxBqFvUX37xyoD5RNGrmQQJgMs9kZJmB2SprveQ3GHim3nc29eGo+vSsQGOLOhsytgGx9nJoqVDOAoPDRkm9LMuynJU5R7+9AYpPwCDDm3roilUIddffDjpPLT3e
DSjRLOVhwTLDMhiTM3JWlgdzWZlx0VAVKmVv+SXkpgYCtelVCHU68lZW745gOmr3EhxMlrksZzOZ3MDIsAx7DxSt5Ak155A5M8FewgMCX9glVqEGvilyqJ+oqOg0zhqRP7V2eBSyzLQMmJyVpWH0M9iZuiREI/Jh
sw9YBuDGlqi+6ps3THyguBojW9u6PatHA0udz1+2Ylznx1SF5cqyyLIcl01NizlaJXDyUkANM4XPA/gkilCKQOorV6wyrh5F5Ekol3SOrB5VdOvIy5nMaCGXrd+/bMtK0CA7LQvGNYCDM9nRbZQD2PjC9tJqZZ3V
Sgx7cfeK4Wr9kAomZ7znKmluB4rRSJwxGRz1QR8CCoAMy6+ueHVqNIY7fFPHyEYW+zx+xES10YDSlpXg+nhuZBsYB7jd06JBAaBBjTjWHzJXr+/8K513BXkSXyEaOKAfKphl1lZXQiJnVbV9l0m5wRFrko+9LQoH
cOqXRWludBVFtqRwugm2ptSXsWLortuNLieaZg7jEfajGs2D9DJbFMjgjl7hBAXA0tOwgY+tIq5mvY8uDaKY8RWTvEJHD2sAKpXSzKwxq8XKiKq46nfYYI5nhgDZ0NZYXeSY0nwz+MrSwFveTq6L6tUubnHv+Iph
6/lDGJKhzZXmHhUcGmkLGUcDcGFPH8xyPnQAMPwnvPl0uSruRo89GVsxQfCScSxzxr9NM9MqWWhzpfLZ6gUgIVjdf9L8yUxWNtIsObcPcqlz9RgOrB6o2XjXdlBHsmvdxMTKOa7nD2Z4RROolC/QGnNYKuXmZoVS
NschZC47e5qBzDNTysed99yLWpbm3TZN6PCQfxtWEGlzM2UB1DStYU5YrW5s4OVy3Eie5s5zi8yHXwf2iTetGrXs3Lj0ufUT8Uy+7YjKhmltztlr1spYLicDZE49120GuPnwfcCfvl9ZLVAPx6a6vxWhpatFUsWl
uaayZIxsw7Ihviuq7T1WV2ml8dUCdT62X92gdDIPNZ7mrSVR1z6oUiaXpSUbzlLOuelfs2krrxs3svIUYDNfBVB3oZVZwpYFGWBrv8t/QQdJJ9OxrNy8aG5AaDuqM8NZXj/CCRUB2BoZSv/7nQbUk1h3dGIVQJ1W
uh6I5vGrp1pOVfqjiQ6Mq3iMGK0x0FhvNrUMpgY0I7GQSs1zIDJSHqCvT+Pt/KpVEO7oZtj4jC9Xm0PC/ejt6H4GUTRkDbkVgCm/qZmptZIAAwkqN6sqlAZw3xXSSydiP6u7MfF2oesGdR4bTLu/tW39+cDQxmSv
micOAWQY1bKdqbPc6KAiA6xpDgQDM8rRdPzJF7wm9648Ab67+1xOj/id2qZD2kv91Zep5ZmeYEplwVARgskyOSwtBmiaxsBBoLJTVzS5OoMbgdrelQ91erR7qD0SRottzOP0V3zfumt5SnXnYcUxSTjTagZzWSuu
DUC4ZkYziBwqkMCBn4qYofZlGR5qiraVFsu9pHCbZ740H3fHxDZ0QjXVM1dL+FwWgFwftdc8cg8SNAVvA6CAXrYK7OqRLr7TYrS5oDY2kvQ1BAtaxsXVVPBRXnPDWW5HWDihJjAUBd0BpJUOK1Mj5Wp/6uaMqbVS
2NplLTz5w8FS/GOGmgRzTCm3LK36YB5y3BGBUMP03CkB9kSsJG+Zb8VNXz7sZPxSu2+/zseQp4mgoiNcmllwbC3m8IlC08yZDsLRRpyKJ7B4/MB9lwB9X4m1B0jXXH1OV26HnlLCJD/NbP/yhD/MQe0ayzrWbzAr
209oremxX/MG1C4UVNRFOg/cvwqgfkXoULcPWzzDh62d6zUbG9SzZr5vxp7+byhlIJOpNVOA18Xj901nHt2sgt76Rys/3NFd5bO/kk1FVKfbl3ogwITXYpwl1wCgZWTR4JfBYdmQ31ZcU/js8I9eidMfUFc+V2/k
4VbDVkUQ3/WlPMBhHZuhijmzyaxkkzaSgTSorIGZxrUtbTh92w8/vq1+ozGK7+6hfmtXvzbdUjefavv91IT365+M3wUOALUpo7u/NMzr5UmDuSwz5Hcjxqk1NuBrr9n6qsPfGO2o8jhUqDtuv5OeQNcjMHyhvqtr
DeHUZJtp5hGZW4cNHVwM8gZTZ82+KIZWRsKpoowBYC84fKPB1QOrIDWhu8YtpLZUv6vdnxuv8R/NjsjbhPdjULG6GQ3mTPldMbIRhGY55e2ueekzowBKAXvwLS/Ub+xyhlHLVNKq6FqCn3xD/c8TMa5e7QjAAZK2
m/P0MsNGoJrKmgAEiIQwjmkzM8E81aVvAFiE3ndwPG4B3uG31nV3g0utdXOabH+Jl/u8/k+T3ZcK9SDBjwkOMCxsUQCAbd4xrHAAXKto0MjMX7Dt8I2WArdhAji978iXdn5ihatlL+jux9pZzge6rwikvzTXszYZ
I9Q4XjS4ZGCYAywzuCPHAM6EpgmCgCagGVNyTTq7/tdfA3jFdWNYP7aiuTr9eYQ0wsjpuA4wEHadnz928WnGgr4nVq1Wv8M4h6WdOVmWs7mRLAcD1adtaeTk6kZ20YYxgPq66fIXK9SXcISsgBsW9+/QQ5rq/X8o
APz6llihxnGzV/DmHcO53GAuI8uMg1vFHoZN3fBz99liRB+BkSGsrGS1rOsyWNUf80kAOK320pPjF3/4mZkvXoqYg9ZHTO/hzpHhkeEsl8GZrJnpg5ohrhoxTHso64lxwtyAurPKrUu7TV2un8VzPn606fbXuMb/
rV/8xZb/R40ZajpsJvsPjGwZyWUZZJmTZvQlJBg5wZpnnDA9DnD87wNPU2KFuiP7Lt0tU+vTvkEs0+LeE3n/29DprikzUjmYy5rtcLRKSWu4Tuzh6pLLYJ299tSXV4gAZx0l9AVNTKj5BDCPh9X5P0bF7JDJ1iwr
Wx0oS2USDcFtm0nveO4LARVKTVy4Yisx138ePUNd7b78aqVBjWMGW2tkTWvRKiUhwAWRI1zNmxNk1gMCV6Xz0kpVy1L/0z0DwF+Am1ug/WEt5VcY1LVDqiNXkCozZQ0Qln9M+Bke0ihKuPRTsSWidAz1a7tf6pp/
oFEP7kQZW2lsffSImSxo8K5WKmlO7Mt1AUlNTSdqSN0YW8Kr1KEWdMWHu/8trb3LdDrK+s+oTutbjRZXRr01Vcy2VmYUE5wLnzj6NpwOlFMXE9TrnYf1xV/r4bem/JM65y17CSuhA2KntvXtmpEQLkCiUippmrCY
vGmHU1Mz3toBxFfJ0w5q6Xu2ADr7s5/08lvTTR4TGxWCRyDlFQc1HT1itjMToLLJ1A1vKPeDOg28Hljau1LO6ovmfmj25JZePfN/evotm3qyx+ct2rsKocb8bbOaIbO10txs2S6+AWZNtOcevWTu2zP/SqyYDkds
69Y/nVEZMjt7FZ02qCvwyS/8wMRqnPd3/BDlOOMVmpsvlUjIpGkCbQW4lJ+mN79LxAt1m3DH5s1hFiR7+VDqb51alaMd6RC0HK9QqVIqaQKaIwmDGmpZk46Sn37alTOl8kqCOhw6bf/bKc4a9Vq1yfEVMSyv0218
UNNkrhlIB+6DmZf+h4PmvvRpdY1N5LHbj/oBrzoJL4VtlQxspeO3HTt0bGa2LFrZmE2ob1vHAbb5b+beFR/UcpzTvj18JbZd8EOsNs+oCej8zMzsrIfrgJEv1JtMCSW9Y40JcIeUOuhXrtXWDS5xsULB9kmv8fcc
pZcQe7w6lt5Z034HtwPq2gGsLaJGf7Nmrk5X36DFDbUSxyM7MKxNeDQ+AhBvxmd84wJNg9IpkCTlo4NXxlZ4Gx/UNaea+UHA23l21xrjaju8dVBvNioSx6AVgX+6QqwxqJ3/fFT4yPZTYm1xdd3EFoa+8rEDgP4+
ALU9GAVuBPSvxzixZYqip4ebfvOWxlvOMN6e1teprS6oU59QbCMR9pHOH0NUW09Ei2eRipRGdHecAjyOwOCxpn+/z8bIjjc+1HU/lRXJ1VZTSs2wQkhYD0A1ZLCRI64iPSk2W2u66d8nGwf0Ifj3QFjtUOszdqin
UW2sdg0SXhGz/49pMQhwV/bIY6x3dKdQYYWW13l0lR3WDkP2LLoXGywBnqJHmUa/1R5aY1DX3La7dSjf2/T6ZR2d+avr5K6MYwNRdT0RLTLtZB/RWMuuyKsR6pPun11n/Gy1WVNY3/JCD65qhVwG1hMtrSPS72La
qfW0uErGn/bWnW7xIgGA3trcIWVRRaijFrGyvKcE6AT8+tskJB0/W3tQe3Ul++1T9+HEW/a0aTm3pqA2931V4O9UCKl6+w3x/nIcAtzbeGQ7vNzvZ7W60PRqx7mP6EHcsoS/w5TOV8386q7SRT2q25qopcNMrAGv
+CzevQtKt93fVjrUkx18tjqx7OMaopTeAntRm8b5EHhlzCNQ4xDgutLJDT22xZXyqx1q7DkNAOxnmCL93TFjzaI/qjurVkmHdaEVSUbTIOk+phE98J6hWH9bij/Y0YZu8b3QaawRSj3cR0RU+89XxPqr0UPdod7s
L8FPrRWo0/dsNJ7orpfHqJbFoJt12M73UXWNRDtanZpmmGPze5U1BXWHXE2+VsjRNQN13Wp8wvhaCmLqnTo+vhmG0bbCuZp6aqO/Urm62qnj49T0WjWrG1xdh3ogPqg3Rf4zv+v4Gy8LOMEYayCZNB0f1NGbdnd0
/I37vOXAWkoy1ON1WcbkGJ3ufB28dZUTa4enOcVbcRgP1NSF2P2G56t71g7Uch1hxtcO1EtdKFOLXhU9QVqGrxaombQWubqrrJrXe11o7RzVOmMA1lwQ8/ZuvnSfh9T/BdYQV7N4p3hKQPSFmNRVBJ5e5H5t3xqC
eoGWgavzK82B4sfW1b3AGjS2INYO1F3uexdb/2YNAc24Hj9Xs6ihfqDL793XrITfvJaYunnudhyUjjpYPdrtnTUl/y+tJaDZb1G2srFi4+qoG8ksTXf7zdM3Of75vbUEtat+KRYBHjXU3X/1Y3YZp9+wlqDGd9Ci
wf4qtat78FtXL7Jh/d/qmoL6zphbNcXB1ft7+O5vG1r4/VdijfZIic8xGjVn92QMf9cKcCw9X6zV3kfxCfCIkyCqPcldepPR/+eBpxaxFknECnXEmQm9+j2+fuHfHjr2nqeqaw1kBgBLF04jxskF+6K1qvciIS96
MZ8iOolnEtF4XFytrJzCvDOLBFCDWDvG1lIxwdQfaj2+ARVS5HvqdAIp/EteSvFwdDxQfzCBFP457cVYoY42iS3RyvxptptUWvTQ+l2KFOolkUDqTReIk9APQMRVsiJFHdj6nwRTH3oeFsVJgXLndapdc3WkZSR0
Q4KpD50Pes65ANUHta9yqJfUBFMfWgB+/nOggphm3UoRK+C/SyD1ox/BSiZcXBN54HckkPrR3fU2EMdjM7YSU2tZ6N/qUB9YCwL80eSoRpvknJq6NqD+QIJoW9obU5QgDYwm8ntZ6ZMjiIurI0z4P5W4ygIs0svi
gppFyNXvS4DECsp6SUVnwNfSyQKvHJKitLWSUPXKgjpCujVZ3xUlwKMbolw9O9HKzhAB/psE6TMF6sT/vcIE+IaTifw+Q7g6MsXsewnSK4yrz4po+qY+qCbLe2ac1b9OkF5pUEdUXeDVdSyh5RXgj4tmdOwjZyWL
u9K4OqKeeLcla7viuPoxjyRK2RnC1dFMM7ovQboFf73ki2/hWJYZuxGMwMwngPpS+nNE9MCbsDZ6Ed6bAOrP00aXCn33moA6YeoW9CJrkGt+LQQxf3VegqjvgXk/X55VkqAn7pNY6TV1hexJSmdc+daef3t/clLH
eV5qRPp//vX7ykT07eC9wwFs7P1YvDI5qWOk3yfS3wkgPUX0aNAvPfdHAM435mJIr7rKeDHX2AlbAsqHC8KG+scJoGjVJO6/AADrNAqcqzt1sgH1zaY+d3FlAgAgo+92+jEAaRt24cJ8eox98Jdj3tc5P2Skq0oC
aCt7Z8k8rJ8buCc+004D2KgrAB5DRHcCkMp0d9/3AXb44wWi03gVP6t6Ob2lfN8NS39HdLrTCfDdie+xBFB/Oovoyw3UJwLqzrQIgF0DALcQ0UkATyF68CzKmx6w05I2+SwqUYV0jci3v6GkJeI7NrqMakpDH570
guNtL29+KUX1YvuURiWqcWAP0eT5NI6NRET0SB89dJkdhUnPPPBw5wTriaHVisZwSrX+PuBVBCvd/t7PjLmcH/X8kQ38dyqkPNg4arsFFCNfjF6bQp9i7z6tev/8TWEy9XcSOFudumUbv11GB7x9ab8CgBeM2Q74
pcZ3vkkaTWA96R/B+XQAzyQiOo2zqFbvCvzRm6nGoz+sl3iCZ2utbNRm5U56mt1U5cCGhtBGqgH1LaQR0STOo++kdtxE912+j4joUdil92gfnfSurw6168q/JmmircvZbcdl3mNq3kUcQEopSv+GvtFpAGzwvClb
ExMFHIBADns+Pc7wpG8CgoMcldMqwzd9ara6H47kou8mbcpaUsrenVHxgPqfzU1w6RiQB6RXH7rrILclCilmc1IF991o4l8GyGr0TYAAnu45hFQCehyuYaelP0nQbBNysAWX8m7laV0e+vsBjo8AUME++7HtSI2R
cEJNB8AxjHr/4eqHrSJ5DSSAN55W/aA+GNKD0N8n4rs1ZVFpqGiKu+Hk04HTfwuIVB5YmkZ63ITXavlrMPIpFQreYi36FKobvpWHACrQQSpGxlrqhaHQhxMs25rV0zbHiFtP3kO0+CGi0XVES3lgg+EOYVr9kwUi
OjHGLi8TEd1GRFR9MhER1a4g+gHdr1X30QzpX0C0EY+TCZTt6Aab0t3nMeOzYKykstHwfvYREVU5K+u87na5/8hvTL/J4iaNiE4b+2FR0uif6LflpVuIiLwOa6Ni61uhiO9XJ1C2I/vxnG7O4MxAUsxxVRJwC4Dq
NDD/VkGNjmNFDGTPRh8qABZPqACqxlV0fRK3C32apgC0aFvFCiEw9UcSJNE+rrXbFmZ6uM7gNwJYV/qXJxgreQ/OMqNe6et2ZAGUdQXA+0eBZxKRzh+nb58imsA++ke6h2lE/66dxHlVXrj3eace22YM0lN6R/pX
CZDtacoG9S10d/0AXQRwA+mzRBqRPobznKdhmfJAmu40xjzX+Lqv4ffoJ8CVp9jUBN5AP8X/+yOk3oQ37N34q9Sh92o2R3sEIY8lJQEyCNTjtnO5rqLt07mpG5++iOirwDMbHG98NA+sp4cAvIHo/wcA5DiQHkUG
kHZwU0VngAKGs195VYt7eF6vQeok8yQIFWis4e00YE+/CZiivKltP4TX/H8ArqQHnV8bBfroHgCp9/8b7z3lqReeHk1gDAZ1faE2Uo1LeeBlVY4pUtge85gGANzUEO6GMMgDrDwRzk30xNbV8QTFgFDnGwbuaZx3
H1CgCUyR8mSyQ72HHN6VPToHMBiWd7YXN8ruBMSAZ3WNP+OdFuoP44Yal4juxBQpZiT5YYDtAPY745vPWwyzRV2th5SC7yUNggPSdFVc+zYAwPo8jkGRRlNADiCRB349DaSBJx0cRZPP9PufCLUb4U+6Tkb57qUJ
hgHpMz9Aft0oALwA2AuB0bQ5/YoDt04DfRzvZmPgTqiX3hDubTyzS+n93wmCwYljH/3IyBFbAi6jHz2XaDGj1bCPaPQmIvrni4gmDUMaUSYzdqORvSfBryO6iZY48Fyie4HzqaYR0QwtYQ/V+A1EpGtEu9FwekdC
XeUd1RLdu3Ph+d84RyOasC35KeyhRStrSFdQWMJK4+pqkvTdKa0noqNlI4Gs3sbgYdxCJ7Hxh3cYmWJ4w69WGtSJ5wTdJI0SEdGPrKClRkR34kp6GMA6M1RhhrhWjgD/gpIg1zm92Dj58gBwA9HSRUQ0gfOMusw9
RKeiv4VOob7/zQls3VCf1iiCeSzRvWyKagrWGdj3lfXxlQa1/oOEpdF9hwwzEMgKtBvnav8FIGu8OTCEFQb1iRsTyLp2W91BJyzWvfj7ADbzmO9gXQfq2NVJEUcvmtngci9f0E4ZtXcnshursbKkQcUgRjJ9aeZQ
IVm3VQ51O6lCYr4w98P9yaKtfqh9Pew/vJNArPKtopYs2GruHNyw9/zi39W+ZJ3W1vS8dcAfe37mVLJM4dLm4WW+gcdS1dveSnJMwhWkH1z2GP96WvROB09MK4TeTnZ5s/EkbQn7PJBO5tWG3nlyWUoZbWe1rqb4
tMdH3pvAEyZdwgFgw9gye8vyHtW3jyboINxUcCKzo+Dyza9WXU6Ue5+H2iUJOqFqRHngB58DnrasLhQ3zf73rhPFBJ4w6QnAT/+QZcbWKeoycrW7kckkHUqQDpeGUbsC9GewGtUsD9QuL3j1QAINQu+b8GsVOFnE
+HJC7Qp31BJkQicFNwOgvdjS+XfZUHhcLZwynBJkwif9AAAcQReBhQ0/4KGd1WI2gSJimj4lAOABo1LLkzIv8YH0wr5RAGHMJr6hivUOk/qRBJnwTZ682TPBo1Qn9Y9vAvDEiqud9wu+9G4AuIzGAVxS+TmHtA0A
MMABQLq6IePfywGMcABIX4WzP/ML/oRb/90Vnt7w4ab8srsTZBBd4r9r/dmHSB818r4eMl8auPwqAE8kYyDAeXrecKzuxfNOggHrtZ8AwFk1DqQUANhIE8ClxniQG5a2lok+OuXdkiidhLQQVwMcl2v0yUR0rwGB
CfXrNKrlDfBPAUj/B4yKgQexryrNjGM/0W52FZ5FH/s5brgbAB5HB5DSSB9Nj5q5gjUi0j0sO+aAOinIQoQdzCaa134/ES0anQa/3cjh3QuJiMgSAqxMGp1GgT5Ad68nokc2nMKVRDrf/6jVTv48IvrVi++FrRnd
AZcG3uRGSZrDRkeq1de5TuvHAKS4BKBm9No+x7DOmL2/4Drl/k+jb6eCNyPzBAAbP7ZO4QCg9lk9xq8G8KTPn2MYz/odADDkAXVCsUFtV8ue/lHgqUYCmAQs7lIb2WBFGD2iTa5+GqauEezvOQBtGL9U2Y1sQgGA
YkoxO1uOYQaM913NIYB/eilOPc9LaWeO3ITRBJHI6Eq6E0yBUXTJCrqC/UQa6fz8xkymxxBRTQE+dP+r60r5TXR7fcrVPl25jIhOl4mqeBaNGu0OrbyDX1K1QHo+Tfc81tkFLYEaMbeLvhNPuQ/Ay34F9nqiCYno
1M2k82eSrtQrfo5/80YAEmcFS0feZ5tyVTiF86x6G5xPYwAKNJqmR3CDkVQyRTSWpuoU3d1OgCdnNSJti3LNuRzsnWfjSR8BrkoDc0PQhYyaajnWrtny/H0AdMEUq+Vw44T/IOMEGbMw3JocHGAcagpkzoqYMzBM
jWJfG6hJTfCIgKR69xhF4uw5CsO1ADangYvGUAW3hR7qkxzWc0zbAxUCgADv42/E2wSwJCRkIQBwEgzrpHH9HQBmgF9MSwCW9rYR4ElSWST0+3reFOD7aOz3iU6jQETVF5ndCG9ydpK1TvYlexLLqTcQ0X+lNLqL
anwf0Xem6ONlygNMo3f9EdEMnU5pRGP76R/eeoXNI+MLdeIXjYT20G4AV9I09tC/FIhOGi0zpsy+jrdYzSedvrVHbVDru88nIv2LxiF9GdHem4ioxg38NCNNbD+Rso800qyB4k0CnJIYJqKflWgIYgGBP8sDuiGU
RwFgcS8U2yQXizYo6Ntm6U93FX6+FwDY9QBQxTGgOAXUxzpxADiBSeiqME5wPGnU46yeTmKYEVNKwTQABSpUsCaO+rjnSCZcD6QP5c2JDkuTFwDQ94OmAfwQi8D0LwHcb3GoCuBzOIxa/UrShz3niCTRDkTcsaAK
APtpt9mn7E6JSCciotJ/AKzsHnVsVGJMIvUDjitJpyrOokfX0clzDbN7/xJYwagikDSiH/0e0SKQ0h7BZUR6me7SPKG8LIE6YtpotDAq0KjZ6vNAiugnBSKqbTOOZVfoYYOZTvxYmsBGIqrxtPZlVrgTN9NXAfze
j4FnaL9G3z/8/VaN9FFpSv8wgJsn8Riir15Eoy/ynJ78rARqRD2s/FGjx7+C8w1NLE20d389vFRwT986yxxJ/Tg6AOwnehTYzLGJgw3XT+dBzqaIah/QPwKkhky3Knv1m8H+CuyVPIF6Geg8ehjABqoBj7MG09LY
HjpM9GsO4KZHvZsH1hQ8lvYC587e5R1x7COimjzcgb8ugTpaOp8eAnAeLZoQ6kofUX4P/YVG9BMA6VF4CvCvAOkTirMkHs25BqcDpxHCFVlLKBrajiVAt3ySuspxdC/wdG6MUWui0ypOvOXFQPVCtYVhVP1fxw79
Qwe3cEvC1XFwNSvTt43OsrQESTuFKVKe4l/f/PR/U8Iv5BlNsIiYCAzYoGA/UAWAJeiT28FJPCS4H8P+/CUR3IiWcHUcGviVRqRy329eT3cCaQVTVeBFFGcrEpZAHYddndYMBSqtpCuGHL3lUYD96WgCNdaUt0wf
elmjvjpn/O/ssbjvI4E6ckoZbtDx5b6PBOroqWzo3VjeotuEYqBpAPgpEq7GmTCSxxznkECNtT/Q4TtIoD4T6E/op3ylQK0lUEe6yFtWwowEphHRIxuJTu9PoMaa7Rxcp7tOTuIvJ5O1WeOyRSOiaaRfgRsSrj4D
uFqg+tkkcH1GQA2g/SCPhNYM1AlXJ1AntEag5gAOAGAJ1GsdeSKjoVZf4kJZ41wtAaiKJOJ1BkDNYKassmRpzgCoEzpjoE5qbc+YszqhRIAntNagTuBOuDqhBOqEViHUuWRFzhSolWRFzrzIFpKQ9RkEdTlZnjMB
agKWv4IsoTigrgG1ZBzmGQF1dRKLyeqcGWf1h+i1yeqsKfKdX/3jTNLj/0zRwBOkzyBjK6EE6oQSqBNKoE4ogTqhBOqEEqgTSqBOKIE6IT+ok5T/M4IuSOYjnilcPW/+l9Cah7oKoJSsypkAdQ1G04SEzgiokzyj
M4KY2R8jIZwBLegfTRbhzKAX18aTRTgzKJVP1iChhBJKKKGEVhL9X16FaibBmhYyAAAAAElFTkSuQmCC]]
	local PIER_DATA = [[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]]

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
	local WIDE = MainFrame.Size.X.Offset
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
	Backdrop.BackgroundColor3 = Color3.fromRGB(14, 14, 46)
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

	local pierImage = Look.loadPicture("Starryz_intro_pier.jpg", PIER_DATA)
	local letterImage = Look.loadPicture("Starryz_intro_letters.png", LETTER_DATA)
	local sweetImage = Look.sweets

	local Pier = make("ImageLabel", Window, 2)
	Pier.Image = pierImage or ""
	Pier.ImageTransparency = 1
	Pier.AnchorPoint = Vector2.new(0.5, 0.5)

	-- ---- The logo ----

	-- Where each piece is inside the pictures (x, y, width, height)...
	local CUTS = {
		S = { 728, 0, 16, 106 }, T1 = { 747, 0, 21, 106 }, A = { 771, 0, 26, 112 }, R1 = { 800, 0, 29, 125 }, R2 = { 832, 0, 36, 141 },
		Y = { 871, 0, 40, 154 }, Z = { 914, 0, 46, 178 }, T = { 373, 0, 79, 236 }, R = { 231, 0, 139, 294 }, D = { 0, 0, 228, 371 },
		Drip = { 0, 367, 228, 97 }, DripSide = { 0, 371, 228, 93 }, Rhelna = { 455, 0, 270, 258 }, TikTok = { 728, 182, 52, 128 }, Owners = { 728, 314, 252, 102 },
		Whole = { 0, 0, 135, 194 }, Bitten = { 137, 0, 135, 194 }, Star = { 376, 0, 64, 64 },
	}
	-- ...and where it goes in the finished logo
	local SPOTS = {
		S = { 49, 163, 13, 85 }, T1 = { 56, 164, 17, 85 }, A = { 66, 166, 21, 90 }, R1 = { 83, 164, 23, 100 }, R2 = { 101, 161, 29, 113 },
		Y = { 126, 158, 32, 123 }, Z = { 152, 156, 37, 142 }, T = { 215, 139, 63, 189 }, R = { 270, 137, 111, 235 }, D = { 382, 117, 182, 297 },
		Drip = { 382, 410.8, 182, 77.6 }, DripSide = { 382, 414, 182, 74.4 }, Rhelna = { 46, 270, 216, 206 }, TikTok = { 355, 386, 42, 102 }, Owners = { 430, 414, 180, 73 },
		Whole = { 254, 349, 108, 155 }, Bitten = { 254, 349, 108, 155 }, Star = { 184, 276, 32, 32 },
	}
	-- Used when the executor can't show pictures
	local WORDS = {
		S = "S", T1 = "T", A = "A", R1 = "R", R2 = "R", Y = "Y", Z = "Z", T = "T", R = "R", D = "D", Drip = "", DripSide = "", Rhelna = "Rhelna",
		TikTok = "TikTok", Owners = "Owner-1: @.gweniiiz\nOwner-2: @kovu_lover", Whole = "\u{1F369}", Bitten = "\u{1F369}", Star = "\u{2B50}",
	}
	local SCALE, CENTER_X, CENTER_Y = 0.84, 317, 306

	local function piece(name, zIndex, sweet)
		local cut, spot = CUTS[name], SPOTS[name]
		local picture = sweet and sweetImage or not sweet and letterImage
		local object
		if picture then
			object = make("ImageLabel", Window, zIndex)
			object.Image = picture
			object.ImageRectOffset = Vector2.new(cut[1], cut[2])
			object.ImageRectSize = Vector2.new(cut[3], cut[4])
			object.ImageColor3 = sweet and WHITE or ICING
			object.ImageTransparency = 1
		else
			object = make("TextLabel", Window, zIndex)
			object.Text = WORDS[name]
			object.Font = name == "Rhelna" and Enum.Font.IndieFlower or Enum.Font.LuckiestGuy
			object.TextScaled = true
			object.TextColor3 = ICING
			object.TextTransparency = 1
		end
		object.AnchorPoint = Vector2.new(0.5, 0.5)
		return {
			object = object,
			property = picture and "ImageTransparency" or "TextTransparency",
			x = (spot[1] + spot[3] / 2 - CENTER_X) * SCALE,
			y = (spot[2] + spot[4] / 2 - CENTER_Y) * SCALE,
			wide = spot[3] * SCALE,
			tall = spot[4] * SCALE,
			cut = cut,
		}
	end

	local zoom, shakeX, shakeY = 1, 0, 0
	local function put(item, alpha, moveX, moveY, sizeX, sizeY, turn)
		local object = item.object
		object.Position = UDim2.new(0.5, (item.x + (moveX or 0)) * zoom + shakeX, 0.5, (item.y + (moveY or 0)) * zoom + shakeY)
		object.Size = UDim2.new(0, item.wide * (sizeX or 1) * zoom, 0, item.tall * (sizeY or sizeX or 1) * zoom)
		object.Rotation = turn or 0
		object[item.property] = 1 - alpha
	end

	-- Shows only the first part of a piece, from the left or from the top
	local function reveal(item, amount, fromTop, alpha, shift, shiftY)
		local cut = item.cut
		local shareX, shareY = fromTop and 1 or amount, fromTop and amount or 1
		if item.property == "ImageTransparency" then
			item.object.ImageRectSize = Vector2.new(math.max(cut[3] * shareX, 1), math.max(cut[4] * shareY, 1))
			put(item, amount > 0 and alpha or 0, (shift or 0) - item.wide * (1 - shareX) / 2, (shiftY or 0) - item.tall * (1 - shareY) / 2, shareX, shareY)
		else
			put(item, amount * alpha)
		end
	end

	-- Each letter lands at its own time. depth is how far its see-through side sticks out.
	local letters = {}
	for index, name in ipairs({ "S", "T1", "A", "R1", "R2", "Y", "Z", "T", "R", "D" }) do
		local big = index > 7
		local letter = {
			front = piece(name, 6),
			side = piece(name, 4),
			big = big,
			start = big and 0.95 + (index - 8) * 0.27 or 0.25 + (index - 1) * 0.075,
			depth = big and 10 + (index - 8) * 2.5 or 3 + index * 0.8,
			index = index,
		}
		letter.land = letter.start + (big and 0.22 or 0.3)
		table.insert(letters, letter)
	end
	local drip, dripSide = piece("Drip", 6), piece("DripSide", 4)
	local script, scriptShade = piece("Rhelna", 5), piece("Rhelna", 4)
	-- A dark copy underneath makes it easier to read
	local shadeColor = scriptShade.property == "ImageTransparency" and "ImageColor3" or "TextColor3"
	scriptShade.object[shadeColor] = Color3.fromRGB(18, 14, 58)
	local tiktok, owners = piece("TikTok", 7), piece("Owners", 7)
	if tiktok.property == "ImageTransparency" then
		tiktok.object.ImageColor3 = Color3.fromRGB(168, 255, 236)
	end
	local whole, bitten = piece("Whole", 8, true), piece("Bitten", 8, true)
	local star = piece("Star", 9, true)

	-- ---- Sprinkles ----

	local CANDY = {
		Color3.fromRGB(255, 122, 184), Color3.fromRGB(255, 214, 92), Color3.fromRGB(94, 196, 255),
		Color3.fromRGB(110, 224, 150), Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 150, 90),
	}
	local function sprinkle(zIndex, long)
		local object = make("Frame", Window, zIndex)
		object.AnchorPoint = Vector2.new(0.5, 0.5)
		object.Size = UDim2.new(0, 3, 0, long)
		object.BackgroundColor3 = CANDY[math.random(#CANDY)]
		addCorner(object, 2)
		return object
	end

	-- Some fall slowly behind the logo the whole time
	local falling = {}
	for _ = 1, 26 do
		table.insert(falling, { object = sprinkle(3, math.random(7, 11)), x = math.random(), y = math.random(), speed = math.random(12, 30) / 100, spin = math.random(-140, 140), sway = math.random() * 6 })
	end

	-- Others burst out when the D lands, when the star lands and when the donut gets bitten
	local bits = {}
	local function burst(when, x, y, count, power)
		for index = 1, count do
			local angle = index / count * math.pi * 2 + math.random() * 0.5
			local speed = power * (0.5 + math.random() * 0.6)
			table.insert(bits, { object = sprinkle(10, math.random(6, 10)), start = when, x = x, y = y, speedX = math.cos(angle) * speed, speedY = math.sin(angle) * speed - power * 0.45, spin = math.random(-500, 500) })
		end
	end
	local BITE_AT = 3.2
	local bigD = letters[10]
	burst(bigD.land, bigD.front.x, bigD.front.y + 60, 18, 230)
	burst(2.85, star.x, star.y, 8, 110)
	burst(BITE_AT, whole.x + 34, whole.y + 22, 20, 190)

	local SkipLabel = make("TextLabel", Window, 11)
	SkipLabel.Position = UDim2.new(0, 12, 1, -24)
	SkipLabel.Size = UDim2.new(0, 72, 0, 18)
	SkipLabel.Text = "Tap to skip"
	SkipLabel.TextSize = 11
	SkipLabel.Font = Enum.Font.GothamMedium
	SkipLabel.TextXAlignment = Enum.TextXAlignment.Left
	SkipLabel.TextColor3 = Color3.fromRGB(215, 220, 245)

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
	local function easeOut(amount)
		return 1 - (1 - amount) ^ 3
	end
	-- Goes a little too far, then settles
	local function springy(amount)
		return 1 + 2.7 * (amount - 1) ^ 3 + 1.7 * (amount - 1) ^ 2
	end
	-- Squashes and stretches for a moment after something lands
	local function wobble(now, start, strength)
		local since = now - start
		if since < 0 or since > 0.7 then
			return 0
		end
		return math.sin(since * 22) * math.exp(-since * 7) * strength
	end

	-- time stays at 0 while things load. clock always runs, so the sprinkles keep falling.
	local time, clock, started, finished = 0, 0, false, false

	local function draw(delta)
		local shown = 1 - progress(time, FADE_AT, LENGTH - FADE_AT)
		local appear = progress(clock, 0, 0.35) * shown

		Backdrop.BackgroundTransparency = 1 - appear
		Border.Transparency = 1 - appear
		borderColors.Rotation = clock * 60 % 360

		-- Every big letter shakes the screen, the D the most
		local shake = 0
		for index = 8, 10 do
			local letter = letters[index]
			if time >= letter.land then
				shake += (1 - progress(time, letter.land, 0.35)) ^ 2 * (index - 6) * 1.6
			end
		end
		shakeX, shakeY = math.sin(clock * 71) * shake, math.cos(clock * 58) * shake
		zoom = 1 + 0.14 * (1 - shown) ^ 2

		-- The pier: slow zoom, and a push towards you at the end
		local width = WIDE * (1.2 - 0.12 * easeOut(progress(time, 0, 1.2)) + 0.012 * time + 0.22 * (1 - shown) ^ 2)
		Pier.Size = UDim2.new(0, width, 0, width * 430 / 700)
		Pier.Position = UDim2.new(0.5, shakeX * 0.6 - time * 2, 0.5, shakeY * 0.6)
		Pier.ImageTransparency = 1 - appear

		for _, bit in ipairs(falling) do
			bit.y = (bit.y + delta * bit.speed) % 1
			bit.object.Position = UDim2.new(bit.x + math.sin(clock + bit.sway) * 0.02, 0, bit.y * 1.1 - 0.05, 0)
			bit.object.Rotation = (clock * bit.spin + bit.sway * 60) % 360
			bit.object.BackgroundTransparency = 1 - 0.75 * appear
		end

		for _, letter in ipairs(letters) do
			local fall = progress(time, letter.start, letter.land - letter.start)
			local alpha = math.min(fall * 3, 1) * shown
			local squash = wobble(time, letter.land, letter.big and 0.09 or 0.13)
			local hop = math.sin(progress(time, 3.55 + letter.index * 0.045, 0.3) * math.pi)
			if letter.big then
				-- The big letters slam in from right in front of you
				local size = 1 + (1 - fall ^ 2) * 1.6
				put(letter.front, alpha, 0, -hop * 5, size + squash, size - squash)
			else
				put(letter.front, alpha, 0, (1 - springy(fall)) * -90 - hop * 6, 1 + squash, 1 - squash, (1 - fall) * (letter.index % 2 == 0 and 25 or -25))
			end
			-- Then the see-through side slides out from behind
			local slide = easeOut(progress(time, letter.land, 0.35))
			put(letter.side, 0.42 * math.min(slide * 4, 1) * shown, letter.depth * slide, -hop * (letter.big and 5 or 6), 1 + squash, 1 - squash)
		end

		-- The icing on the D runs down
		local run = easeOut(progress(time, bigD.land + 0.1, 0.9))
		reveal(drip, run, true, shown)
		reveal(dripSide, run, true, 0.42 * shown, bigD.depth)

		-- A star writes "Rhelna", then flies up to its place next to the Z
		local write = progress(time, 1.95, 0.6)
		reveal(script, write, false, shown)
		reveal(scriptShade, write, false, 0.7 * shown, 1.5, 2.5)
		local fly = progress(time, 2.55, 0.3)
		local lineX = script.x - script.wide / 2 + script.wide * write
		local lineY = script.y - script.tall * 0.38 + script.tall * 0.68 * write + math.sin(write * 24) * 9
		local path = easeOut(fly)
		local starX, starY = lineX + (star.x - lineX) * path, lineY + (star.y - lineY) * path - math.sin(fly * math.pi) * 34
		local twinkle = 1 + 0.12 * math.sin(clock * 5)
		put(star, time >= 1.95 and shown or 0, starX - star.x, starY - star.y, (1.25 - 0.25 * path) * twinkle, nil, (1 - path) * clock * 500 % 360 - 8)

		-- The donut drops in, and then something takes a bite
		local drop = progress(time, 2.62, 0.28)
		local squash = wobble(time, 2.9, 0.16) + wobble(time, BITE_AT, 0.12)
		local lift = (1 - drop ^ 2) * -300
		local bite = time >= BITE_AT
		local visible = drop > 0 and shown or 0
		put(whole, bite and 0 or visible, 0, lift, 1 + squash, 1 - squash, (1 - drop) * -120)
		put(bitten, bite and visible or 0, 0, lift, 1 + squash, 1 - squash, wobble(time, BITE_AT, 14))

		reveal(tiktok, easeOut(progress(time, 3.3, 0.45)), true, shown)
		reveal(owners, easeOut(progress(time, 3.4, 0.55)), false, shown)

		for _, bit in ipairs(bits) do
			local since = time - bit.start
			local alive = since >= 0 and since < 0.9
			bit.object.BackgroundTransparency = alive and 1 - (1 - (since / 0.9) ^ 2) * shown or 1
			if alive then
				bit.object.Position = UDim2.new(0.5, bit.x + bit.speedX * since, 0.5, bit.y + bit.speedY * since + 260 * since ^ 2)
				bit.object.Rotation = bit.spin * since
			end
		end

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
			ContentProvider:PreloadAsync({ Pier, bigD.front.object, whole.object, music })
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
