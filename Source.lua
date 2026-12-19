--[[
    Platinum ScriptHub
    Single-file Roblox GUI library. Executor-friendly layout.

    local Hub = loadstring(readfile("Platinum.lua"))()
    Hub:Button("Execute", function() print("ran") end)
    Hub:Toggle("Auto Execute", false, function(state) print("auto", state) end)
    Hub:Slider("Speed", 0, 100, 50, function(v) print("speed", v) end)
    Hub:Destroy()
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
local parentGui = (typeof(gethui) == "function" and gethui()) or LP:WaitForChild("PlayerGui")

-- // palette
local BG       = Color3.fromRGB(0, 0, 0)
local CONTROL  = Color3.fromRGB(43, 43, 43)
local KNOB     = Color3.fromRGB(239, 239, 239)
local TRACK    = Color3.fromRGB(58, 58, 58)
local TEXT     = Color3.fromRGB(234, 234, 234)
local MUTED    = Color3.fromRGB(160, 160, 160)

local Hub = {}
local connections = {}
local gui, list

local function new(class, props, children)
	local obj = Instance.new(class)
	for k, v in pairs(props or {}) do obj[k] = v end
	for _, c in ipairs(children or {}) do c.Parent = obj end
	return obj
end

local function stroke(parent, thickness)
	return new("UIStroke", {
		Color = Color3.fromRGB(33, 33, 33),
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(connections, c)
	return c
end

-- // build
gui = new("ScreenGui", {
	Name = "Platinum",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 100,
	Parent = parentGui,
})

local main = new("Frame", {
	Name = "Main",
	Size = UDim2.fromOffset(300, 330),
	Position = UDim2.new(0.5, -150, 0.5, -165),
	BackgroundColor3 = BG,
	BorderSizePixel = 0,
	Parent = gui,
})
new("UICorner", { CornerRadius = UDim.new(0, 14), Parent = main })
stroke(main, 1)

-- // title bar
local bar = new("Frame", {
	Name = "Bar",
	Size = UDim2.new(1, 0, 0, 42),
	BackgroundColor3 = Color3.fromRGB(12, 12, 12),
	BorderSizePixel = 0,
	Parent = main,
})
new("UICorner", { CornerRadius = UDim.new(0, 14), Parent = bar })
new("Frame", {
	Size = UDim2.new(1, 0, 0, 14),
	Position = UDim2.new(0, 0, 1, -14),
	BackgroundColor3 = Color3.fromRGB(12, 12, 12),
	BorderSizePixel = 0,
	Parent = bar,
})
new("Frame", {
	Size = UDim2.new(1, -2, 0, 1),
	Position = UDim2.new(0, 1, 1, -1),
	BackgroundColor3 = Color3.fromRGB(33, 33, 33),
	BorderSizePixel = 0,
	Parent = bar,
})

local gem = new("Frame", {
	Size = UDim2.fromOffset(9, 9),
	Position = UDim2.new(0, 16, 0, 17),
	BackgroundColor3 = TEXT,
	BorderSizePixel = 0,
	Rotation = 45,
	Parent = bar,
})
new("UICorner", { CornerRadius = UDim.new(0, 2), Parent = gem })

local title = new("TextButton", {
	Name = "Title",
	Text = "Platinum",
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	TextColor3 = TEXT,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 34, 0, 0),
	Size = UDim2.new(1, -60, 1, 0),
	Parent = bar,
})

-- // tabs
local tabs = new("Frame", {
	Size = UDim2.fromOffset(96, 20),
	Position = UDim2.new(1, -108, 0, 11),
	BackgroundTransparency = 1,
	Parent = bar,
})
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 4),
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Parent = tabs,
})

local pages = {}
local tabButtons = {}
local activeTab

local function makeTab(name)
	local tab = new("TextButton", {
		Text = name,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = MUTED,
		BackgroundColor3 = CONTROL,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Size = UDim2.fromOffset(44, 20),
		Parent = tabs,
	})
	new("UICorner", { CornerRadius = UDim.new(0, 6), Parent = tab })

	local page = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Color3.fromRGB(70, 70, 70),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
		Parent = main,
	})
	new("UIListLayout", { Padding = UDim.new(0, 8), Parent = page })
	new("UIPadding", {
		PaddingTop = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
		Parent = page,
	})

	pages[name] = page
	tabButtons[name] = tab

	connect(tab.MouseButton1Click, function()
		Hub:SetPage(name)
	end)

	if not activeTab then
		activeTab = page
		tab.BackgroundTransparency = 0
		tab.TextColor3 = TEXT
		page.Visible = true
	end
	return page
end

local mainPage = makeTab("Main")
local visualsPage = makeTab("Visuals")

-- // footer
local foot = new("Frame", {
	Size = UDim2.new(1, 0, 0, 26),
	Position = UDim2.new(0, 0, 1, -26),
	BackgroundColor3 = Color3.fromRGB(12, 12, 12),
	BorderSizePixel = 0,
	Parent = main,
})
new("Frame", {
	Size = UDim2.new(1, -2, 0, 1),
	Position = UDim2.new(0, 1, 0, 0),
	BackgroundColor3 = Color3.fromRGB(33, 33, 33),
	BorderSizePixel = 0,
	Parent = foot,
})
new("TextLabel", {
	Text = "v1.0",
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = MUTED,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 14, 0, 0),
	Size = UDim2.fromOffset(60, 26),
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = foot,
})
local status = new("TextLabel", {
	Text = "idle",
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = MUTED,
	BackgroundTransparency = 1,
	Position = UDim2.new(1, -134, 0, 0),
	Size = UDim2.fromOffset(120, 26),
	TextXAlignment = Enum.TextXAlignment.Right,
	Parent = foot,
})

main.Size = UDim2.fromOffset(300, 330)
for _, page in pairs(pages) do
	page.Position = UDim2.new(0, 0, 0, 42)
	page.Size = UDim2.new(1, 0, 1, -68)
end

-- // dragging
do
	local dragging, dragStart, startPos
	connect(bar.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, input.Position, main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	connect(UIS.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

-- // rename by double-clicking the title
do
	local editing = false
	connect(UIS.InputBegan, function(input)
		if not editing then return end
		if input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KeypadEnter then
			editing = false
			title.Text = title.Text ~= "" and title.Text or "Platinum"
		end
	end)
	connect(title.MouseButton2Click, function()
		editing = not editing
		if editing then title.Text = "" end
	end)
	connect(UIS.InputBegan, function(input)
		if not editing then return end
		if input.KeyCode == Enum.KeyCode.Backspace then
			title.Text = title.Text:sub(1, -2)
		elseif #title.Text < 22 then
			local ch = input.KeyCode.Name
			if ch == "Space" then ch = " "
			elseif #ch > 1 then ch = "" end
			if ch ~= "" then title.Text = title.Text .. ch end
		end
	end)
	connect(UIS.TextInput, function(text)
		if not editing then return end
		if #title.Text < 22 then title.Text = title.Text .. text end
	end)
end

-- // shared row builder
local function row(height, textLabel, prebuilt)
	local frame = prebuilt or new("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = CONTROL,
		BorderSizePixel = 0,
	})
	new("UICorner", { CornerRadius = UDim.new(0, 9), Parent = frame })
	stroke(frame, 1)
	if textLabel then
		new("TextLabel", {
			Text = textLabel,
			Font = Enum.Font.Gotham,
			TextSize = 13,
			TextColor3 = TEXT,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 11, 0, 0),
			Size = UDim2.new(1, -70, 1, 0),
			Parent = frame,
		})
	end
	return frame
end

local function resolvePage()
	return (Hub.page == "Visuals") and visualsPage or mainPage
end

-- // BUTTON
function Hub:Button(text, callback)
	local btn = new("TextButton", {
		Name = text,
		Text = text,
		Font = Enum.Font.GothamSemibold,
		TextSize = 13,
		TextColor3 = TEXT,
		BackgroundColor3 = CONTROL,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 34),
		Parent = resolvePage(),
	})
	new("UICorner", { CornerRadius = UDim.new(0, 9), Parent = btn })
	local s = stroke(btn, 1)

	connect(btn.MouseButton1Click, function()
		status.Text = "executed"
		TweenService:Create(s, TweenInfo.new(0.12), { Color = TEXT }):Play()
		task.delay(0.2, function()
			TweenService:Create(s, TweenInfo.new(0.2), { Color = Color3.fromRGB(33, 33, 33) }):Play()
		end)
		local ok, err = pcall(callback)
		if not ok then
			status.Text = "error"
			warn("[Platinum] " .. tostring(err))
		end
	end)
	return btn
end

-- // TOGGLE
function Hub:Toggle(text, default, callback)
	local holder = row(36, text)
	holder.Parent = resolvePage()

	local track = new("Frame", {
		Size = UDim2.fromOffset(34, 18),
		Position = UDim2.new(1, -46, 0.5, -9),
		BackgroundColor3 = TRACK,
		BorderSizePixel = 0,
		Parent = holder,
	})
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = track })
	new("UIStroke", { Color = Color3.fromRGB(33, 33, 33), Thickness = 1, Parent = track })

	local knob = new("Frame", {
		Size = UDim2.fromOffset(12, 12),
		Position = UDim2.new(0, 2, 0.5, -6),
		BackgroundColor3 = Color3.fromRGB(220, 220, 220),
		BorderSizePixel = 0,
		Parent = track,
	})
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = knob })

	local button = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = holder })
	local state = default and true or false

	local function render(animated)
		local info = TweenInfo.new(animated and 0.16 or 0, Enum.EasingStyle.Quad)
		TweenService:Create(track, info, { BackgroundColor3 = state and KNOB or TRACK }):Play()
		TweenService:Create(knob, info, { Position = UDim2.new(0, state and 18 or 2, 0.5, -6) }):Play()
	end
	render(false)

	connect(button.MouseButton1Click, function()
		state = not state
		render(true)
		status.Text = "auto " .. (state and "on" or "off")
		callback(state)
	end)

	function holder.Get() return state end
	return holder
end

-- // SLIDER
function Hub:Slider(text, min, max, default, callback)
	local holder = row(52)
	holder.Parent = resolvePage()

	local label = new("TextLabel", {
		Text = text,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextColor3 = TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 11, 0, 6),
		Size = UDim2.new(0.6, 0, 0, 16),
		Parent = holder,
	})
	local readout = new("TextLabel", {
		Text = tostring(default),
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(207, 207, 207),
		TextXAlignment = Enum.TextXAlignment.Right,
		BackgroundTransparency = 1,
		Position = UDim2.new(0.6, 0, 0, 6),
		Size = UDim2.new(0.4, -11, 0, 16),
		Parent = holder,
	})
	local track = new("Frame", {
		Size = UDim2.new(1, -22, 0, 4),
		Position = UDim2.new(0, 11, 0, 36),
		BackgroundColor3 = TRACK,
		BorderSizePixel = 0,
		Parent = holder,
	})
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = track })
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = KNOB, BorderSizePixel = 0, Parent = track })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = fill })
	local knob = new("Frame", {
		Size = UDim2.fromOffset(13, 13),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = KNOB,
		BorderSizePixel = 0,
		Parent = track,
	})
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = knob })
	local handle = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 0.5, -9), Parent = track })

	local value = math.clamp(default, min, max)

	local function render()
		local ratio = (max > min) and (value - min) / (max - min) or 0
		readout.Text = tostring(math.floor(value + 0.5))
		fill.Size = UDim2.fromScale(ratio, 1)
		knob.Position = UDim2.new(ratio, 0, 0.5, 0)
	end
	render()

	local sliding = false
	local function apply(input)
		local ratio = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		value = min + (max - min) * ratio
		render()
		callback(math.floor(value + 0.5))
	end

	connect(handle.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		sliding = true
		apply(input)
	end)
	connect(UIS.InputChanged, function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			apply(input)
		end
	end)
	connect(UIS.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)

	function holder.Set(v)
		value = math.clamp(v, min, max)
		render()
		callback(math.floor(value + 0.5))
	end
	function holder.Get() return math.floor(value + 0.5) end
	return holder
end

-- // helpers
function Hub:SetTitle(text)
	title.Text = text
end

function Hub:SetPage(name)
	if not pages[name] then return end
	for key, tab in pairs(tabButtons) do
		tab.BackgroundTransparency = (key == name) and 0 or 1
		tab.TextColor3 = (key == name) and TEXT or MUTED
	end
	for key, page in pairs(pages) do page.Visible = key == name end
end

function Hub:Destroy()
	for _, c in ipairs(connections) do c:Disconnect() end
	pcall(function() gui:Destroy() end)
end

-- // default content
Hub:Button("Execute", function()
	print("[Platinum] executed")
end)

Hub:Toggle("Auto Execute", false, function(state)
	print("[Platinum] auto execute", state)
end)

Hub:Slider("Speed", 0, 100, 50, function(v)
	print("[Platinum] speed", v)
end)

return Hub
