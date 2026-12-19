--[[
	ScriptHub.lua  |  v2.4
	Black, clean hub UI with dark grey buttons, toggles and sliders.  (Roblox / Luau)

	Usage:
		loadstring(game:HttpGet("https://raw.githubusercontent.com/YOU/YOU/main/ScriptHub.lua"))()

	The library never opens the window by itself. The executor gets a
	table back and decides what to do with it:

		local Hub = loadstring(game:HttpGet(<url>))()
		Hub:Open()
		Hub:Notify("ScriptHub loaded")
		Hub:AddButton("Scripts", "Speed", "Walk speed", function() ... end)

	API:
		Hub:Open()  Hub:Close()  Hub:Toggle()  Hub:Destroy()
		Hub:Notify(text, ms)
		Hub:AddTab(name, icon)
		Hub:AddLabel(tab, text)
		Hub:AddButton(tab, title, desc, callback)
		Hub:AddToggle(tab, title, desc, default, callback)
		Hub:AddSlider(tab, title, min, max, value, suffix, callback)
		Hub:SetTheme("Dark" | "Black")

	Toggle key: RightShift
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local LP = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait()

if getgenv and getgenv().ScriptHub and getgenv().ScriptHub.Destroy then
	pcall(getgenv().ScriptHub.Destroy)
end

---------------------------------------------------------------------
-- theme
---------------------------------------------------------------------
local Themes = {
	Dark = {
		bg = Color3.fromRGB(0, 0, 0),
		panel = Color3.fromRGB(14, 14, 14),
		surface = Color3.fromRGB(24, 24, 24),
		surface2 = Color3.fromRGB(34, 34, 34),
		border = Color3.fromRGB(48, 48, 48),
		text = Color3.fromRGB(245, 245, 245),
		muted = Color3.fromRGB(140, 140, 140),
		accent = Color3.fromRGB(255, 255, 255),
	},
	Black = {
		bg = Color3.fromRGB(0, 0, 0),
		panel = Color3.fromRGB(6, 6, 6),
		surface = Color3.fromRGB(16, 16, 16),
		surface2 = Color3.fromRGB(26, 26, 26),
		border = Color3.fromRGB(38, 38, 38),
		text = Color3.fromRGB(240, 240, 240),
		muted = Color3.fromRGB(128, 128, 128),
		accent = Color3.fromRGB(255, 255, 255),
	},
}
local T = Themes.Dark

local FONT = Enum.Font.Gotham
local FONT_MED = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold

---------------------------------------------------------------------
-- helpers
---------------------------------------------------------------------
local gui, frame, bar, status, tabBar, content, footer, runningLabel, notifyBox, notifyLabel

local function new(className, props, parent)
	local inst = Instance.new(className)
	for k, v in pairs(props) do
		inst[k] = v
	end
	if parent then inst.Parent = parent end
	return inst
end

local function corner(inst, r)
	new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, inst)
	return inst
end

local function stroke(inst, color, thickness)
	new("UIStroke", { Color = color or T.border, Thickness = thickness or 1 }, inst)
	return inst
end

local function padding(inst, all, lr, tb)
	new("UIPadding", {
		PaddingTop = UDim.new(0, tb or all),
		PaddingBottom = UDim.new(0, tb or all),
		PaddingLeft = UDim.new(0, lr or all),
		PaddingRight = UDim.new(0, lr or all),
	}, inst)
	return inst
end

local function list(inst, fill, gap)
	new("UIListLayout", {
		FillDirection = fill or Enum.FillDirection.Vertical,
		Padding = UDim.new(0, gap or 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, inst)
	return inst
end

local function clear(container)
	for _, k in ipairs(container:GetChildren()) do
		if k:IsA("GuiObject") then k:Destroy() end
	end
end

---------------------------------------------------------------------
-- screen + window
---------------------------------------------------------------------
gui = new("ScreenGui", {
	Name = "ScriptHub",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, LP:WaitForChild("PlayerGui"))

frame = new("Frame", {
	Name = "Window",
	Position = UDim2.fromOffset(60, 90),
	Size = UDim2.fromOffset(470, 320),
	BackgroundColor3 = T.bg,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Visible = false,
}, gui)
corner(frame, 12)
stroke(frame, T.border)

bar = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = T.panel, BorderSizePixel = 0 }, frame)
padding(bar, 0, 12, 0)
new("Frame", { Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = T.border, BorderSizePixel = 0 }, bar)

corner(new("Frame", { Position = UDim2.fromOffset(0, 14), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = T.accent, BorderSizePixel = 0 }, bar), 3)

new("TextLabel", {
	Position = UDim2.fromOffset(13, 0),
	Size = UDim2.new(1, -140, 1, 0),
	BackgroundTransparency = 1,
	Font = FONT_BOLD,
	Text = "SCRIPTHUB",
	TextSize = 12,
	TextColor3 = T.text,
	TextXAlignment = Enum.TextXAlignment.Left,
}, bar)

new("TextLabel", {
	Position = UDim2.new(1, -126, 0, 0),
	Size = UDim2.fromOffset(64, 34),
	BackgroundTransparency = 1,
	Font = FONT,
	Text = "v2.4",
	TextSize = 10,
	TextColor3 = T.muted,
	TextXAlignment = Enum.TextXAlignment.Right,
}, bar)

status = new("TextLabel", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -60, 0, 0),
	Size = UDim2.fromOffset(56, 34),
	BackgroundTransparency = 1,
	Font = FONT_MED,
	Text = "READY",
	TextSize = 10,
	TextColor3 = T.muted,
	TextXAlignment = Enum.TextXAlignment.Right,
}, bar)

local closeBtn = new("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 0),
	Size = UDim2.fromOffset(34, 34),
	BackgroundTransparency = 1,
	Font = FONT,
	Text = "X",
	TextSize = 13,
	TextColor3 = T.muted,
	AutoButtonColor = false,
}, bar)

tabBar = new("Frame", { Position = UDim2.fromOffset(0, 34), Size = UDim2.fromOffset(96, 236), BackgroundColor3 = T.panel, BorderSizePixel = 0 }, frame)
stroke(tabBar, T.border)
padding(tabBar, 0, 8, 10)
list(tabBar, nil, 4)

content = new("Frame", { Position = UDim2.fromOffset(96, 34), Size = UDim2.new(1, -96, 1, -34), BackgroundColor3 = T.bg, BorderSizePixel = 0 }, frame)
padding(content, 12)
list(content, nil, 6)

footer = new("Frame", { Position = UDim2.new(0, 96, 1, -26), Size = UDim2.new(1, -96, 0, 26), BackgroundColor3 = T.panel, BorderSizePixel = 0 }, frame)
stroke(footer, T.border)
padding(footer, 0, 10, 0)

runningLabel = new("TextLabel", { Size = UDim2.new(1, -70, 1, 0), BackgroundTransparency = 1, Font = FONT, Text = "0 running", TextSize = 10, TextColor3 = T.muted, TextXAlignment = Enum.TextXAlignment.Left }, footer)
new("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(80, 26), BackgroundTransparency = 1, Font = FONT, Text = "R-SHIFT", TextSize = 10, TextColor3 = T.muted, TextXAlignment = Enum.TextXAlignment.Right }, footer)

---------------------------------------------------------------------
-- state
---------------------------------------------------------------------
local tabs = {}
local tabOrder = {}
local open = false
local running = 0

local function tween(inst, goal, time)
	TS:Create(inst, TweenInfo.new(time or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
end

local function setRunning(n)
	running = n
	runningLabel.Text = n .. " running"
end

local function showWindow()
	if open then return end
	open = true
	frame.Visible = true
	frame.Size = UDim2.fromOffset(452, 292)
	tween(frame, { Size = UDim2.fromOffset(470, 320) }, 0.18)
	status.Text = "READY"
	status.TextColor3 = T.muted
	if #tabOrder == 0 then Hub.AddTab("Scripts") end
end

local function hideWindow()
	if not open then return end
	open = false
	tween(frame, { Size = UDim2.fromOffset(452, 292) }, 0.12)
	task.delay(0.13, function()
		if not open then frame.Visible = false end
	end)
	status.Text = "HIDDEN"
	status.TextColor3 = T.muted
end

local function toggleWindow()
	if open then hideWindow() else showWindow() end
end

-- drag
local dragging, dragStart, startPos = false, nil, nil
bar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position
	end
end)
UIS.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		frame.Position = UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)
	end
end)
UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

closeBtn.MouseEnter:Connect(function() closeBtn.TextColor3 = T.text end)
closeBtn.MouseLeave:Connect(function() closeBtn.TextColor3 = T.muted end)

---------------------------------------------------------------------
-- notifications
---------------------------------------------------------------------
notifyBox = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 60, 1, -44), Size = UDim2.fromOffset(220, 30), BackgroundColor3 = T.surface2, BorderSizePixel = 0, Visible = false }, gui)
corner(notifyBox, 8)
stroke(notifyBox, T.border)
notifyLabel = new("TextLabel", { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), BackgroundTransparency = 1, Font = FONT, Text = "Script executed", TextSize = 11, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Left }, notifyBox)

local notifySeq = 0
local function notify(text, ms)
	notifySeq = notifySeq + 1
	local id = notifySeq
	notifyLabel.Text = text or "Script executed"
	notifyBox.Visible = true
	tween(notifyBox, { Size = UDim2.fromOffset(220, 30) }, 0.15)
	task.delay((ms or 1400) / 1000, function()
		if id == notifySeq then notifyBox.Visible = false end
	end)
end

---------------------------------------------------------------------
-- components
---------------------------------------------------------------------
local function page(tabName)
	local tab = tabs[tabName]
	if not tab then
		warn("[ScriptHub] unknown tab: " .. tostring(tabName))
		return nil
	end
	return tab.container
end

local function addLabel(tabName, text)
	local c = page(tabName)
	if not c then return end
	new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Font = FONT_MED,
		Text = text,
		TextSize = 9,
		TextColor3 = T.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, c)
end

local function row(tabName, title, desc)
	local c = page(tabName)
	if not c then return end
	local card = new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = T.surface, BorderSizePixel = 0 }, c)
	corner(card, 8)
	stroke(card, T.border)
	padding(card, 0, 10, 0)

	local left = new("Frame", { Size = UDim2.new(1, -60, 1, 0), BackgroundTransparency = 1 }, card)
	new("TextLabel", { Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Font = FONT_MED, Text = title, TextSize = 12, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Left }, left)
	if desc then
		new("TextLabel", { Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 12), BackgroundTransparency = 1, Font = FONT, Text = desc, TextSize = 10, TextColor3 = T.muted, TextXAlignment = Enum.TextXAlignment.Left }, left)
	end
	return card
end

local function addTOggle(tabName, title, desc, default, callback)
	local card = row(tabName, title, desc)
	if not card then return end

	local on = default == true
	local switch = new("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(34, 18),
		BackgroundColor3 = on and T.accent or T.surface2,
		BorderSizePixel = 0,
	}, card)
	corner(switch, 9)
	local outline = stroke(switch, on and T.accent or T.border)

	local knob = new("Frame", { Position = UDim2.fromOffset(on and 18 or 2, 2), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = on and T.bg or T.muted, BorderSizePixel = 0 }, switch)
	corner(knob, 7)

	local btn = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" }, switch)
	btn.MouseButton1Click:Connect(function()
		on = not on
		switch.BackgroundColor3 = on and T.accent or T.surface2
		outline.Color = on and T.accent or T.border
		knob.BackgroundColor3 = on and T.bg or T.muted
		tween(knob, { Position = UDim2.fromOffset(on and 18 or 2, 2) }, 0.12)
		if callback then pcall(callback, on) end
	end)
	return switch
end

local function addButton(tabName, title, desc, callback)
	local card = row(tabName, title, desc)
	if not card then return end

	local btn = new("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(46, 24),
		BackgroundColor3 = T.surface2,
		BorderSizePixel = 0,
		Font = FONT_MED,
		Text = "Run",
		TextSize = 11,
		TextColor3 = T.text,
		AutoButtonColor = false,
	}, card)
	corner(btn, 6)
	stroke(btn, T.border)

	btn.MouseButton1Click:Connect(function()
		btn.Text = "..."
		btn.TextColor3 = T.accent
		if callback then pcall(callback) end
		setRunning(running + 1)
		task.delay(0.9, function()
			btn.Text = "Run"
			btn.TextColor3 = T.text
			setRunning(math.max(0, running - 1))
			notify("Ran " .. title)
		end)
	end)
	return btn
end

local function addSlider(tabName, title, min, max, value, suffix, callback)
	local c = page(tabName)
	if not c then return end
	min, max = math.min(min, max), math.max(min, max)

	local card = new("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = T.surface, BorderSizePixel = 0 }, c)
	corner(card, 8)
	stroke(card, T.border)
	padding(card, 0, 10, 6)

	new("TextLabel", { Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, -60, 0, 14), BackgroundTransparency = 1, Font = FONT_MED, Text = title, TextSize = 12, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Left }, card)
	local valueLabel = new("TextLabel", { Position = UDim2.new(1, -60, 0, 4), Size = UDim2.fromOffset(60, 14), BackgroundTransparency = 1, Font = FONT_MED, Text = tostring(value) .. (suffix or ""), TextSize = 10, TextColor3 = T.muted, TextXAlignment = Enum.TextXAlignment.Right }, card)

	local track = new("Frame", { Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = T.surface2, BorderSizePixel = 0 }, card)
	corner(track, 2)
	local startPct = (value - min) / (max - min)
	local fill = new("Frame", { Size = UDim2.new(startPct, 0, 1, 0), BackgroundColor3 = T.accent, BorderSizePixel = 0 }, track)
	corner(fill, 2)
	local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(startPct, 0, 0.5, 0), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = T.text, BorderSizePixel = 0 }, track)
	corner(knob, 5)

	local hit = new("TextButton", { Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "" }, card)
	local holding = false

	local function apply(x)
		local pct = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local v = math.floor(min + (max - min) * pct + 0.5)
		fill.Size = UDim2.new(pct, 0, 1, 0)
		knob.Position = UDim2.new(pct, 0, 0.5, 0)
		valueLabel.Text = tostring(v) .. (suffix or "")
		if callback then pcall(callback, v) end
	end

	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			holding = true
			apply(input.Position.X)
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if holding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			apply(input.Position.X)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			holding = false
		end
	end)
	return { Set = function(_, v) apply(track.AbsolutePosition.X + track.AbsoluteSize.X * ((v - min) / (max - min))) end }
end

---------------------------------------------------------------------
-- tabs
---------------------------------------------------------------------
local function selectTab(name)
	for other, data in pairs(tabs) do
		data.btn.BackgroundColor3 = (other == name) and T.surface2 or T.panel
		data.btn.TextColor3 = (other == name) and T.text or T.muted
		data.container.Visible = (other == name)
	end
end

local function addTab(name)
	if tabs[name] then return end

	local btn = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundColor3 = T.panel,
		Font = FONT_MED,
		Text = name,
		TextSize = 11,
		TextColor3 = T.muted,
		BorderSizePixel = 0,
		AutoButtonColor = false,
	}, tabBar)
	corner(btn, 6)

	local container = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, content)
	padding(container, 0, 0, 0)
	list(container, nil, 6)

	tabs[name] = { btn = btn, container = container }
	table.insert(tabOrder, name)
	btn.MouseButton1Click:Connect(function() selectTab(name) end)
	selectTab(name)
end

---------------------------------------------------------------------
-- public API
---------------------------------------------------------------------
local Hub = {}

function Hub:Open() showWindow() end
function Hub:Close() hideWindow() end
function Hub:Toggle() toggleWindow() end
function Hub:Notify(text, ms) notify(text, ms) end
function Hub:AddTab(name) addTab(name) end
function Hub:AddLabel(tab, text) addLabel(tab, text) end
function Hub:AddButton(tab, title, desc, cb) return addButton(tab, title, desc, cb) end
function Hub:AddToggle(tab, title, desc, def, cb) return addTOggle(tab, title, desc, def, cb) end
function Hub:AddSlider(tab, title, min, max, value, suffix, cb) return addSlider(tab, title, min, max, value, suffix, cb) end

function Hub:SetTheme(name)
	T = Themes[name] or Themes.Dark
	frame.BackgroundColor3 = T.bg
	for _, data in pairs(tabs) do
		data.btn.BackgroundColor3 = T.panel
	end
	contentsPanel()
end
function contentsPanel() end

function Hub.Destroy()
	gui:Destroy()
	if getgenv and getgenv().ScriptHub == Hub then getgenv().ScriptHub = nil end
end

UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		toggleWindow()
	end
end)

closeBtn.MouseButton1Click:Connect(function()
	hideWindow()
	notify("Hub hidden - R-SHIFT to reopen")
end)

if getgenv then getgenv().ScriptHub = Hub end

return Hub
