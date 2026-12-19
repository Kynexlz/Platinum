--[[
	ScriptHub.lua  |  v3.0
	Black, clean window with dark grey buttons, toggles and sliders.  (Roblox / Luau)

	Load:
		local Hub = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOU/YOU/main/ScriptHub.lua"))()
		Hub:Open()

	Nothing is drawn until you call Open(), so everything below happens
	first and the window appears already built:

		local Hub = loadstring(game:HttpGet(URL))()
		Hub:SetTitle("Nova Hub")
		Hub:SetVersion("v1.0")
		Hub:AddTab("Player")                  -- a new page in the left column
		Hub:RenameTab("Scripts", "Farming")   -- rename a page
		Hub:RemoveTab("Config")               -- drop a page
		Hub:SetSection("Player", "Movement")  -- uppercase divider above the next rows
		Hub:AddButton("Player", "Speed 60", "Walk speed", function() end)
		Hub:AddToggle("Player", "Fly", "Float in place", false, function(on) end)
		Hub:AddSlider("Player", "Jump", 50, 400, 50, "", function(v) end)
		Hub:Open()

	SetSection, AddButton, AddToggle and AddSlider all return a row handle:
		row:SetText("new title")     row:SetDesc("new subtitle")
		row:SetValue(120)            row:Remove()

	Hide key: RightShift.  The file refuses to run twice (only one window).
]]

---------------------------------------------------------------------
-- single instance guard
---------------------------------------------------------------------
if getgenv and getgenv().ScriptHub and getgenv().ScriptHub.Unload then
	pcall(getgenv().ScriptHub.Unload)
end

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local LP = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
local parentGui = LP:WaitForChild("PlayerGui")

---------------------------------------------------------------------
-- reference palette
---------------------------------------------------------------------
local C = {
	sheet = Color3.fromRGB(22, 23, 25),   -- backdrop behind the panel
	panel = Color3.fromRGB(13, 14, 16),   -- window
	body  = Color3.fromRGB(13, 14, 16),   -- page background
	field = Color3.fromRGB(30, 31, 34),   -- button fill, track, thumb off
	divider = Color3.fromRGB(40, 41, 44),
	text  = Color3.fromRGB(240, 240, 240), -- title
	body2 = Color3.fromRGB(225, 226, 228), -- row titles
	muted = Color3.fromRGB(150, 152, 156), -- section labels, value text
	dim   = Color3.fromRGB(112, 114, 118), -- subtitles
	on    = Color3.fromRGB(255, 255, 255), -- toggle filled
	knob  = Color3.fromRGB(255, 255, 255),
	track = Color3.fromRGB(60, 62, 66),
	hover = Color3.fromRGB(24, 25, 28),
}

local FONT = Enum.Font.Gotham
local FONT_MID = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold

local WIDTH, PAD, GAP, RADIUS, ROW_GAP = 340, 36, 16, 12, 7

---------------------------------------------------------------------
-- helpers
---------------------------------------------------------------------
local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

local function corner(inst, r)
	make("UICorner", { CornerRadius = UDim.new(0, r) }, inst)
	return inst
end

local function pad(inst, lr, tb, b)
	make("UIPadding", {
		PaddingLeft = UDim.new(0, lr),
		PaddingRight = UDim.new(0, lr),
		PaddingTop = UDim.new(0, tb),
		PaddingBottom = UDim.new(0, b or tb),
	}, inst)
	return inst
end

local function column(inst, gap)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
	}, inst)
	return inst
end

local function tween(inst, goal, time)
	TS:Create(inst, TweenInfo.new(time or 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
end

local pages = {}
local pageOrder = {}
local state = { title = "SCRIPTHUB", version = "v2.4" }
local isOpen = false
local dragState = nil

---------------------------------------------------------------------
-- shell
---------------------------------------------------------------------
local sheet = make("ScreenGui", {
	Name = "ScriptHub",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parentGui)

local panel = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(WIDTH, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundColor3 = C.panel,
	BorderSizePixel = 0,
	Visible = false,
}, sheet)
corner(panel, 24)
make("UIStroke", { Color = C.divider, Thickness = 1 }, panel)
pad(panel, PAD, PAD, PAD)
column(panel, 0)

-- header: dot + title + version, close on the right
local header = make("Frame", {
	Size = UDim2.new(1, 0, 0, 22),
	BackgroundTransparency = 1,
	LayoutOrder = 1,
}, panel)

local dot = make("Frame", {
	Position = UDim2.fromOffset(0, 7),
	Size = UDim2.fromOffset(7, 7),
	BackgroundColor3 = C.text,
	BorderSizePixel = 0,
	AnchorPoint = Vector2.new(0, 0.5),
}, header)
dot.Position = UDim2.fromOffset(0, 11)
corner(dot, 4)

local titleLabel = make("TextLabel", {
	Position = UDim2.fromOffset(17, 0),
	Size = UDim2.new(1, -50, 1, 0),
	BackgroundTransparency = 1,
	Font = FONT_BOLD,
	Text = state.title,
	TextSize = 13,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, header)

local versionLabel = make("TextLabel", {
	Position = UDim2.new(1, -34, 0, 0),
	Size = UDim2.fromOffset(26, 22),
	BackgroundTransparency = 1,
	Font = FONT,
	Text = state.version,
	TextSize = 13,
	TextColor3 = C.muted,
	TextXAlignment = Enum.TextXAlignment.Right,
}, header)

local closeBtn = make("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 4, 0, 0),
	Size = UDim2.fromOffset(22, 22),
	BackgroundTransparency = 1,
	Font = FONT,
	Text = "X",
	TextSize = 15,
	TextColor3 = C.muted,
	AutoButtonColor = false,
}, header)

-- footer status line
local footer = make("Frame", {
	Size = UDim2.new(1, 0, 0, 14),
	LayoutOrder = 4,
	BackgroundTransparency = 1,
}, panel)
local statusLabel = make("TextLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Font = FONT,
	Text = "",
	TextSize = 10,
	TextColor3 = C.muted,
	TextXAlignment = Enum.TextXAlignment.Left,
}, footer)

---------------------------------------------------------------------
-- page machinery
---------------------------------------------------------------------
local function selectPage(name)
	for other, data in pairs(pages) do
		local active = other == name
		data.btn.BackgroundColor3 = active and C.field or C.body
		data.btn.TextColor3 = active and C.text or C.muted
		data.container.Visible = active
	end
end

local function addTab(name, order)
	if pages[name] then return end
	local btn = make("TextButton", {
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundColor3 = C.body,
		BorderSizePixel = 0,
		Font = FONT_MID,
		Text = name,
		TextSize = 11,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
		LayoutOrder = order or (#pageOrder + 1),
	}, tabColumn)
	corner(btn, 6)
	pad(btn, 8, 0, 0)

	local container = make("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
		LayoutOrder = order or (#pageOrder + 1),
	}, stack)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, ROW_GAP),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
	}, container)

	pages[name] = { btn = btn, container = container }
	table.insert(pageOrder, name)
	btn.MouseButton1Click:Connect(function() selectPage(name) end)
	btn.MouseEnter:Connect(function()
		if pages[name].btn.BackgroundColor3 ~= C.field then btn.BackgroundColor3 = C.hover end
	end)
	btn.MouseLeave:Connect(function()
		if pages[name].btn.BackgroundColor3 ~= C.field then btn.BackgroundColor3 = C.body end
	end)
	selectPage(name)
end

local function removeTab(name)
	local data = pages[name]
	if not data then return end
	data.btn:Destroy()
	data.container:Destroy()
	pages[name] = nil
	for i, v in ipairs(pageOrder) do
		if v == name then table.remove(pageOrder, i) break end
	end
	for _, other in ipairs(pageOrder) do selectPage(other) return end
end

local function page(tabName)
	local data = pages[tabName]
	if not data then
		warn("[ScriptHub] no such tab: " .. tostring(tabName))
	end
	return data and data.container
end

---------------------------------------------------------------------
-- page + stack (left column, content)
---------------------------------------------------------------------
local body = make("Frame", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	LayoutOrder = 3,
}, panel)

local tabColumn = make("Frame", {
	Size = UDim2.fromOffset(84, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
}, body)
column(tabColumn, 3)

local contentFrame = make("Frame", {
	Position = UDim2.fromOffset(96, 0),
	Size = UDim2.new(1, -96, 1, 0),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
}, body)

local stack = make("Frame", {
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
}, contentFrame)
column(stack, 0)

---------------------------------------------------------------------
-- row primitives
---------------------------------------------------------------------
local function rowFrame(tabName, height)
	local container = page(tabName)
	if not container then return end
	return make("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
	}, container)
end

local function divider(inst)
	return make("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.divider,
		BorderSizePixel = 0,
	}, inst)
end

local function labelBlock(row, title, desc, widthOffset)
	local left = make("Frame", {
		Size = UDim2.new(1, widthOffset, 1, 0),
		BackgroundTransparency = 1,
	}, row)
	local nameLabel = make("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Font = FONT_MID,
		Text = title,
		TextSize = 12,
		TextColor3 = C.body2,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, left)
	local descLabel
	if desc then
		nameLabel.Position = UDim2.fromOffset(0, -2)
		descLabel = make("TextLabel", {
			Position = UDim2.fromOffset(0, 14),
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			Font = FONT,
			Text = desc,
			TextSize = 10,
			TextColor3 = C.dim,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, left)
	end
	return nameLabel, descLabel
end

---------------------------------------------------------------------
-- components
---------------------------------------------------------------------
local function addSection(tabName, text)
	local container = page(tabName)
	if not container then return end
	local row = make("Frame", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
	}, container)
	local label = make("TextLabel", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -2),
		Size = UDim2.new(1, 0, 0, 12),
		BackgroundTransparency = 1,
		Font = FONT_MID,
		Text = string.upper(text),
		TextSize = 10,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	return {
		SetText = function(_, v) label.Text = string.upper(v) end,
		Remove = function() row:Destroy() end,
	}
end

local function addButton(tabName, title, desc, callback)
	local row = rowFrame(tabName, desc and 46 or 40)
	if not row then return end
	local nameLabel, descLabel = labelBlock(row, title, desc, -60)

	local pill = make("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(52, 22),
		BackgroundColor3 = C.field,
		BorderSizePixel = 0,
		Font = FONT_MID,
		TextSize = 11,
		TextColor3 = C.body2,
		Text = "Run",
		AutoButtonColor = false,
	}, row)
	corner(pill, 6)
	divider(row)

	pill.MouseButton1Click:Connect(function()
		if pill.Text ~= "Run" then return end
		pill.Text = "..."
		task.spawn(function()
			if callback then pcall(callback) end
			task.wait(0.25)
			pill.Text = "Run"
		end)
	end)

	return {
		SetText = function(_, v) nameLabel.Text = v end,
		SetDesc = function(_, v) descLabel.Text = v end,
		Remove = function() row:Destroy() end,
	}
end

local function addToggle(tabName, title, desc, default, callback)
	local row = rowFrame(tabName, desc and 56 or 46)
	if not row then return end
	local nameLabel, descLabel = labelBlock(row, title, desc, -60)

	local on = default == true
	local switch = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(38, 20),
		BackgroundColor3 = on and C.on or C.field,
		BorderSizePixel = 0,
	}, row)
	corner(switch, 10)

	local knob = make("Frame", {
		Position = UDim2.fromOffset(on and 20 or 2, 2),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = C.knob,
		BorderSizePixel = 0,
	}, switch)
	corner(knob, 8)

	local hit = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" }, switch)
	divider(row)

	local function paint(value)
		switch.BackgroundColor3 = value and C.on or C.field
		tween(knob, { Position = UDim2.fromOffset(value and 20 or 2, 2) }, 0.12)
	end

	hit.MouseButton1Click:Connect(function()
		on = not on
		paint(on)
		if callback then pcall(callback, on) end
	end)

	return {
		SetText = function(_, v) nameLabel.Text = v end,
		SetDesc = function(_, v) descLabel.Text = v end,
		SetValue = function(_, v) on = v; paint(on) end,
		Remove = function() row:Destroy() end,
	}
end

local function addSlider(tabName, title, min, max, value, suffix, callback)
	min = math.min(min, max)
	max = math.max(min, max)
	value = math.clamp(value or min, min, max)

	local row = rowFrame(tabName, 62)
	if not row then return end

	local nameLabel = make("TextLabel", {
		Size = UDim2.new(1, -60, 0, 16),
		BackgroundTransparency = 1,
		Font = FONT_MID,
		Text = title,
		TextSize = 12,
		TextColor3 = C.body2,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)

	local valueLabel = make("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(52, 16),
		BackgroundTransparency = 1,
		Font = FONT,
		Text = tostring(value) .. (suffix or ""),
		TextSize = 11,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, row)

	local track = make("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 3),
		BackgroundColor3 = C.track,
		BorderSizePixel = 0,
	}, row)
	corner(track, 2)

	local startPct = (value - min) / math.max(max - min, 1)
	local knob = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(startPct, 0, 0.5, 0),
		Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = C.knob,
		BorderSizePixel = 0,
	}, track)
	corner(knob, 4)

	local hit = make("TextButton", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 4),
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Text = "",
	}, row)
	divider(row)

	local holding = false

	local function apply(x, fire)
		local pct = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local v = math.floor(min + (max - min) * pct + 0.5)
		knob.Position = UDim2.new(pct, 0, 0.5, 0)
		valueLabel.Text = tostring(v) .. (suffix or "")
		if fire and callback then pcall(callback, v) end
	end

	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			holding = true
			apply(input.Position.X, true)
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if holding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			apply(input.Position.X, true)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			holding = false
		end
	end)

	return {
		SetText = function(_, v) nameLabel.Text = v end,
		SetValue = function(_, v) apply(track.AbsolutePosition.X + track.AbsoluteSize.X * ((v - min) / math.max(max - min, 1)), false) end,
		Remove = function() row:Destroy() end,
	}
end

---------------------------------------------------------------------
-- open / close / drag
---------------------------------------------------------------------
local function show()
	if isOpen then return end
	isOpen = true
	panel.Visible = true
	statusLabel.Text = ""
end

local function hide()
	if not isOpen then return end
	isOpen = false
	task.delay(0.08, function()
		if not isOpen then
			panel.Visible = false
		end
	end)
end

local function toggle()
	if isOpen then hide() else show() end
end

local function beginDrag(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
	dragState = { start = input.Position, origin = panel.Position }
end

header.InputBegan:Connect(beginDrag)

UIS.InputChanged:Connect(function(input)
	if not dragState then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local d = input.Position - dragState.start
		panel.Position = UDim2.fromOffset(dragState.origin.X.Offset + d.X, dragState.origin.Y.Offset + d.Y)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragState = nil
	end
end)

UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then toggle() end
end)

closeBtn.MouseEnter:Connect(function() closeBtn.TextColor3 = C.text end)
closeBtn.MouseLeave:Connect(function() closeBtn.TextColor3 = C.muted end)
closeBtn.MouseButton1Click:Connect(hide)

---------------------------------------------------------------------
-- public API
---------------------------------------------------------------------
local Hub = {}

function Hub:Open() show() end
function Hub:Close() hide() end
function Hub:Toggle() toggle() end
function Hub:IsOpen() return isOpen end

function Hub:SetTitle(text)
	state.title = text
	titleLabel.Text = text
end

function Hub:SetVersion(text)
	state.version = text
	versionLabel.Text = text
	versionLabel.Size = UDim2.fromOffset(6 + #tostring(text) * 7, 22)
	titleLabel.Size = UDim2.new(1, -(44 + #tostring(text) * 7), 1, 0)
end

function Hub:SetStatus(text)
	statusLabel.Text = text or ""
end

function Hub:AddTab(name) addTab(name) return Hub end
function Hub:RenameTab(old, new)
	local data = pages[old]
	if not data then return end
	data.btn.Text = new
	pages[new] = data
	pages[old] = nil
	for i, v in ipairs(pageOrder) do
		if v == old then pageOrder[i] = new break end
	end
	selectPage(new)
end
function Hub:RemoveTab(name) removeTab(name) return Hub end
function Hub:SelectTab(name) selectPage(name) end

function Hub:SetSection(tab, text) return addSection(tab, text) end
function Hub:AddButton(tab, title, desc, cb) return addButton(tab, title, desc, cb) end
function Hub:AddToggle(tab, title, desc, def, cb) return addToggle(tab, title, desc, def, cb) end
function Hub:AddSlider(tab, title, min, max, value, suffix, cb)
	return addSlider(tab, title, min, max, value, suffix, cb)
end

function Hub:RemoveRow(row)
	if row and row.Remove then row:Remove() end
end

function Hub:ClearTab(tab)
	local data = pages[tab]
	if not data then return end
	for _, child in ipairs(data.container:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
end

function Hub:Unload()
	if getgenv and getgenv().ScriptHub == Hub then
		getgenv().ScriptHub = nil
	end
	sheet:Destroy()
end

function Hub.Destroy()
	Hub:Unload()
end

---------------------------------------------------------------------
-- default content
---------------------------------------------------------------------
addTab("Scripts")
addTab("Config")

addSection("Scripts", "Visuals")
addButton("Scripts", "Player ESP", "Box, name, distance", function() end)
addButton("Scripts", "Tracer Lines", "From crosshair", function() end)
addButton("Scripts", "Silencers", "Toggle weapon outlines", function() end)
addSection("Scripts", "Camera")
addToggle("Scripts", "Free Cam", "Detach camera", false, function() end)

addSection("Config", "Aim")
addSlider("Config", "Sens", 1, 100, 52, "%", function() end)
addSlider("Config", "fov", 20, 500, 353, "", function() end)
addSlider("Config", "cam. sens", 1, 100, 32, "", function() end)
addSection("Config", "Misc")
addToggle("Config", "Auto Execute", "Run saved config on join", false, function() end)
addButton("Config", "Save Config", "Write to disk", function() end)

selectPage("Scripts")

if getgenv then getgenv().ScriptHub = Hub end

return Hub
