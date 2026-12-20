-- Platinum · UI kit template
--
-- Copy this file (or just the theme + builders) into any script and build the
-- window from the demo at the bottom. No asset ids, no libraries.
--
-- Style rules this kit reproduces:
--   black panel, 1px white stroke at 70% transparency, 152px wide
--   green header bar (24, 104, 58) with a 1px dark green stroke
--   title in Jura Bold 15px, white, with a black 1.5px text stroke
--   X button is 14x14, red (198, 44, 44), anchored on the panel's top right
--   corner so half of it hangs outside the frame
--   toggle rows are solid colour blocks with a 26x12 switch, never a checkbox
--   dropdown lists are ScrollingFrames capped at 130px tall, ZIndex 20+, and
--   float over the rows below them
--   every connection you add goes through window:track() so unload is clean

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local FONT = "rbxasset://fonts/families/Jura.json"
local WHITE = Color3.fromRGB(245, 245, 245)
local MUTED = Color3.fromRGB(140, 140, 140)

-- theme

local THEME = {
	width = 152,
	pad = 6,
	rowTop = 34,
	rowHeight = 24,
	rowStep = 28,
	dropdownHeight = 20,
	dropdownStep = 22,
	listMax = 130,
	itemHeight = 16,
	itemStep = 18,
	fieldHeight = 26,
	fieldStep = 28,
	panel = Color3.fromRGB(0, 0, 0),
	panelStroke = Color3.fromRGB(255, 255, 255),
	panelStrokeTransparency = 0.7,
	header = Color3.fromRGB(24, 104, 58),
	headerStroke = Color3.fromRGB(13, 62, 34),
	headerStrokeTransparency = 0.15,
	row = Color3.fromRGB(10, 10, 10),
	rowStroke = Color3.fromRGB(255, 255, 255),
	rowStrokeTransparency = 0.7,
	list = Color3.fromRGB(12, 12, 12),
	field = Color3.fromRGB(26, 26, 26),
	item = Color3.fromRGB(215, 215, 215),
	switchTrack = Color3.fromRGB(28, 28, 28),
	knobOff = Color3.fromRGB(110, 110, 110),
	close = Color3.fromRGB(198, 44, 44),
	closeStroke = Color3.fromRGB(110, 18, 18),
}

-- each row colour set: off = untoggled fill, on = toggled fill,
-- outline = stroke colour, outlineOff / outlineOn = stroke transparency
local COLORS = {
	blue = {
		off = Color3.fromRGB(14, 52, 110),
		on = Color3.fromRGB(26, 92, 180),
		outline = Color3.fromRGB(6, 24, 56),
		outlineOff = 0.1,
		outlineOn = 0.25,
	},
	purple = {
		off = Color3.fromRGB(38, 18, 62),
		on = Color3.fromRGB(62, 28, 100),
		outline = Color3.fromRGB(0, 0, 0),
		outlineOff = 0.15,
		outlineOn = 0.3,
	},
	amber = {
		off = Color3.fromRGB(86, 48, 10),
		on = Color3.fromRGB(176, 96, 20),
		outline = Color3.fromRGB(44, 24, 6),
		outlineOff = 0.1,
		outlineOn = 0.25,
	},
	green = {
		off = Color3.fromRGB(18, 70, 38),
		on = Color3.fromRGB(32, 124, 68),
		outline = Color3.fromRGB(10, 40, 22),
		outlineOff = 0.1,
		outlineOn = 0.25,
	},
}

local function font(object, weight, size)
	object.FontFace = Font.new(FONT, weight)

	if size then
		object.TextSize = size
	end

	return object
end

local function formatNumber(value)
	if value == math.floor(value) then
		return tostring(value)
	end

	return (string.format("%.4f", value):gsub("0+$", ""):gsub("%.$", ""))
end

-- window

local function createWindow()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local oldGui = playerGui:FindFirstChild("Platinum")

	if oldGui then
		oldGui:Destroy()
	end

	local window = {
		connections = {},
		cursor = THEME.rowTop,
		unloaded = false,
	}

	local gui = Instance.new("ScreenGui")
	gui.Name = "Platinum"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui

	local panel = Instance.new("Frame")
	panel.Name = "Main"
	panel.Size = UDim2.fromOffset(THEME.width, THEME.rowTop)
	panel.Position = UDim2.new(0, 24, 0, 120)
	panel.BackgroundColor3 = THEME.panel
	panel.BorderSizePixel = 0
	panel.Parent = gui

	local panelStroke = Instance.new("UIStroke")
	panelStroke.Thickness = 1
	panelStroke.Color = THEME.panelStroke
	panelStroke.Transparency = THEME.panelStrokeTransparency
	panelStroke.Parent = panel

	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, -12, 0, 22)
	header.Position = UDim2.new(0, 6, 0, 6)
	header.BackgroundColor3 = THEME.header
	header.BorderSizePixel = 0
	header.Parent = panel

	local headerStroke = Instance.new("UIStroke")
	headerStroke.Thickness = 1
	headerStroke.Color = THEME.headerStroke
	headerStroke.Transparency = THEME.headerStrokeTransparency
	headerStroke.Parent = header

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.fromScale(1, 1)
	title.BackgroundTransparency = 1
	title.Text = "Platinum"
	title.TextColor3 = WHITE
	font(title, Enum.FontWeight.Bold, 15)
	title.Parent = header

	local titleStroke = Instance.new("UIStroke")
	titleStroke.Thickness = 1.5
	titleStroke.Color = Color3.fromRGB(0, 0, 0)
	titleStroke.Transparency = 0.2
	titleStroke.Parent = title

	local closeButton = Instance.new("TextButton")
	closeButton.Name = "Close"
	closeButton.Size = UDim2.fromOffset(14, 14)
	closeButton.AnchorPoint = Vector2.new(0.5, 0.5)
	closeButton.Position = UDim2.new(1, 6, 0, -6)
	closeButton.ZIndex = 5
	closeButton.BackgroundColor3 = THEME.close
	closeButton.BorderSizePixel = 0
	closeButton.AutoButtonColor = false
	closeButton.Text = "X"
	closeButton.TextColor3 = WHITE
	font(closeButton, Enum.FontWeight.Bold, 12)
	closeButton.Parent = header

	local closeStroke = Instance.new("UIStroke")
	closeStroke.Thickness = 1
	closeStroke.Color = THEME.closeStroke
	closeStroke.Transparency = 0.1
	closeStroke.Parent = closeButton

	window.gui = gui
	window.panel = panel
	window.header = header
	window.title = title
	window.closeButton = closeButton

	function window:track(connection)
		table.insert(self.connections, connection)
		return connection
	end

	function window:resize()
		panel.Size = UDim2.fromOffset(THEME.width, self.cursor + 4)
	end

	function window:setTitle(value)
		title.Text = value
	end

	function window:unload()
		if self.unloaded then
			return
		end

		self.unloaded = true

		for _, connection in ipairs(self.connections) do
			connection:Disconnect()
		end

		table.clear(self.connections)

		if self.onUnload then
			self.onUnload()
		end

		gui:Destroy()
	end

	local dragging = false
	local dragStartMouse = nil
	local dragStartPosition = nil

	local function startDrag(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end

		dragging = true
		dragStartMouse = input.Position
		dragStartPosition = panel.Position
	end

	window:track(header.InputBegan:Connect(startDrag))
	window:track(title.InputBegan:Connect(startDrag))

	window:track(UserInputService.InputChanged:Connect(function(input)
		if not dragging or input.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end

		local delta = input.Position - dragStartMouse

		panel.Position = UDim2.new(
			dragStartPosition.X.Scale,
			dragStartPosition.X.Offset + delta.X,
			dragStartPosition.Y.Scale,
			dragStartPosition.Y.Offset + delta.Y
		)
	end))

	window:track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end))

	window:track(closeButton.MouseButton1Click:Connect(function()
		window:unload()
	end))

	return window
end

-- toggle

local function createToggle(window, text, colors, onChanged)
	local row = Instance.new("TextButton")
	row.Name = text
	row.Size = UDim2.new(1, -12, 0, THEME.rowHeight)
	row.Position = UDim2.new(0, 6, 0, window.cursor)
	row.BackgroundColor3 = colors.off
	row.BorderSizePixel = 0
	row.AutoButtonColor = false
	row.Text = ""
	row.Parent = window.panel

	window.cursor = window.cursor + THEME.rowStep
	window:resize()

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1
	stroke.Color = colors.outline
	stroke.Transparency = colors.outlineOff
	stroke.Parent = row

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.new(1, -44, 1, 0)
	label.Position = UDim2.fromOffset(8, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = MUTED
	font(label, Enum.FontWeight.Medium, 12)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local trackSwitch = Instance.new("Frame")
	trackSwitch.Name = "Switch"
	trackSwitch.Size = UDim2.fromOffset(26, 12)
	trackSwitch.Position = UDim2.new(1, -34, 0.5, -6)
	trackSwitch.BackgroundColor3 = THEME.switchTrack
	trackSwitch.BorderSizePixel = 0
	trackSwitch.Parent = row

	local trackStroke = Instance.new("UIStroke")
	trackStroke.Thickness = 1
	trackStroke.Color = THEME.rowStroke
	trackStroke.Transparency = 0.8
	trackStroke.Parent = trackSwitch

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = trackSwitch

	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.Size = UDim2.fromOffset(8, 8)
	knob.Position = UDim2.new(0, 2, 0.5, -4)
	knob.BackgroundColor3 = THEME.knobOff
	knob.BorderSizePixel = 0
	knob.Parent = trackSwitch

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	local toggle = { row = row, state = false }

	local function refresh(on)
		TweenService:Create(knob, TweenInfo.new(0.15), {
			Position = if on then UDim2.new(1, -10, 0.5, -4) else UDim2.new(0, 2, 0.5, -4),
			BackgroundColor3 = if on then WHITE else THEME.knobOff,
		}):Play()

		row.BackgroundColor3 = if on then colors.on else colors.off
		label.TextColor3 = if on then WHITE else MUTED
		stroke.Transparency = if on then colors.outlineOn else colors.outlineOff
	end

	function toggle:set(value, silent)
		self.state = value == true
		refresh(self.state)

		if not silent and onChanged then
			onChanged(self.state)
		end
	end

	window:track(row.MouseButton1Click:Connect(function()
		toggle:set(not toggle.state)
	end))

	return toggle
end

-- button

local function createButton(window, text, colors, onClick)
	local row = Instance.new("TextButton")
	row.Name = text
	row.Size = UDim2.new(1, -12, 0, THEME.rowHeight)
	row.Position = UDim2.new(0, 6, 0, window.cursor)
	row.BackgroundColor3 = colors.off
	row.BorderSizePixel = 0
	row.AutoButtonColor = false
	row.Text = ""
	row.Parent = window.panel

	window.cursor = window.cursor + THEME.rowStep
	window:resize()

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1
	stroke.Color = colors.outline
	stroke.Transparency = colors.outlineOff
	stroke.Parent = row

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.new(1, -16, 1, 0)
	label.Position = UDim2.fromOffset(8, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = WHITE
	font(label, Enum.FontWeight.Medium, 12)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	window:track(row.MouseButton1Click:Connect(function()
		row.BackgroundColor3 = colors.on
		stroke.Transparency = colors.outlineOn

		task.delay(0.12, function()
			if row.Parent then
				row.BackgroundColor3 = colors.off
				stroke.Transparency = colors.outlineOff
			end
		end)

		if onClick then
			onClick()
		end
	end))

	return row
end

-- dropdown

local function createDropdown(window, label)
	local y = window.cursor

	local button = Instance.new("TextButton")
	button.Name = label .. "Button"
	button.Size = UDim2.new(1, -12, 0, THEME.dropdownHeight)
	button.Position = UDim2.new(0, 6, 0, y)
	button.BackgroundColor3 = THEME.row
	button.BorderSizePixel = 0
	button.AutoButtonColor = false
	button.Text = ""
	button.Parent = window.panel

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1
	stroke.Color = THEME.rowStroke
	stroke.Transparency = THEME.rowStrokeTransparency
	stroke.Parent = button

	local text = Instance.new("TextLabel")
	text.Name = "Text"
	text.Size = UDim2.new(1, -22, 1, 0)
	text.Position = UDim2.fromOffset(8, 0)
	text.BackgroundTransparency = 1
	text.Text = label
	text.TextColor3 = Color3.fromRGB(200, 200, 200)
	font(text, Enum.FontWeight.Medium, 11)
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextTruncate = Enum.TextTruncate.AtEnd
	text.Parent = button

	local arrow = Instance.new("TextLabel")
	arrow.Name = "Arrow"
	arrow.Size = UDim2.fromOffset(14, 20)
	arrow.Position = UDim2.new(1, -18, 0, 0)
	arrow.BackgroundTransparency = 1
	arrow.Text = "v"
	arrow.TextColor3 = Color3.fromRGB(160, 160, 160)
	font(arrow, Enum.FontWeight.Bold, 11)
	arrow.Parent = button

	local list = Instance.new("ScrollingFrame")
	list.Name = label .. "List"
	list.Size = UDim2.new(1, -12, 0, 0)
	list.Position = UDim2.new(0, 6, 0, y + THEME.dropdownStep)
	list.BackgroundColor3 = THEME.list
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 2
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.CanvasSize = UDim2.new(0, 0, 0, 0)
	list.Visible = false
	list.ZIndex = 20
	list.Parent = window.panel

	local listStroke = Instance.new("UIStroke")
	listStroke.Thickness = 1
	listStroke.Color = THEME.rowStroke
	listStroke.Transparency = THEME.rowStrokeTransparency
	listStroke.Parent = list

	window.cursor = window.cursor + THEME.dropdownStep
	window:resize()

	local dropdown = { button = button, text = text, arrow = arrow, list = list, open = false }
	local boxes = {}
	local fields = nil
	local onSave = nil

	local function clearList()
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end

		table.clear(boxes)
	end

	local function save()
		if fields then
			for _, entry in ipairs(fields) do
				local box = boxes[entry.name]

				if box then
					local number = tonumber(box.Text)

					if number then
						entry.value = number
					else
						box.Text = formatNumber(entry.value or 0)
					end
				end
			end
		end

		if onSave then
			onSave(fields)
		end
	end

	function dropdown:setOpen(open)
		if self.open == open then
			return
		end

		if not open then
			save()
		end

		self.open = open
		list.Visible = open
		arrow.Text = if open then "^" else "v"
	end

	function dropdown:setText(value)
		text.Text = value
	end

	-- a picker list: options is { "Weapon A", "Weapon B" }
	function dropdown:setOptions(options, onSelect)
		clearList()
		fields = nil

		for index, option in ipairs(options) do
			local row = Instance.new("TextButton")
			row.Name = tostring(option)
			row.Size = UDim2.new(1, -4, 0, THEME.itemHeight)
			row.Position = UDim2.new(0, 2, 0, (index - 1) * THEME.itemStep + 2)
			row.BackgroundTransparency = 1
			row.Text = "  " .. tostring(option)
			row.TextColor3 = THEME.item
			font(row, Enum.FontWeight.Medium, 11)
			row.TextXAlignment = Enum.TextXAlignment.Left
			row.TextTruncate = Enum.TextTruncate.AtEnd
			row.ZIndex = 21
			row.Parent = list

			window:track(row.MouseButton1Click:Connect(function()
				text.Text = label .. ": " .. tostring(option)
				dropdown:setOpen(false)

				if onSelect then
					onSelect(option)
				end
			end))
		end

		list.CanvasSize = UDim2.new(0, 0, 0, #options * THEME.itemStep + 2)
		list.Size = UDim2.new(1, -12, 0, math.min(#options * THEME.itemStep + 2, THEME.listMax))
	end

	-- a number list: entries is { { name = "LimbDamage", value = 22.5, onChange = fn } }
	-- values are written back into entries when a box loses focus, and saved
	-- again (onSaveCallback) when the list closes
	function dropdown:setFields(entries, onSaveCallback)
		clearList()
		fields = entries
		onSave = onSaveCallback

		for index, entry in ipairs(entries) do
			local row = Instance.new("Frame")
			row.Name = entry.name
			row.Size = UDim2.new(1, -4, 0, THEME.fieldHeight)
			row.Position = UDim2.new(0, 2, 0, (index - 1) * THEME.fieldStep + 2)
			row.BackgroundTransparency = 1
			row.ZIndex = 21
			row.Parent = list

			local fieldLabel = Instance.new("TextLabel")
			fieldLabel.Name = "Stat"
			fieldLabel.Size = UDim2.new(1, -4, 0, 12)
			fieldLabel.Position = UDim2.fromOffset(2, 0)
			fieldLabel.BackgroundTransparency = 1
			fieldLabel.Text = entry.name
			fieldLabel.TextColor3 = Color3.fromRGB(205, 205, 205)
			font(fieldLabel, Enum.FontWeight.Medium, 10)
			fieldLabel.TextXAlignment = Enum.TextXAlignment.Left
			fieldLabel.TextTruncate = Enum.TextTruncate.AtEnd
			fieldLabel.ZIndex = 22
			fieldLabel.Parent = row

			local box = Instance.new("TextBox")
			box.Name = "Value"
			box.Size = UDim2.new(1, -4, 0, 12)
			box.Position = UDim2.fromOffset(2, 13)
			box.BackgroundColor3 = THEME.field
			box.BorderSizePixel = 0
			box.ClearTextOnFocus = false
			box.Text = formatNumber(entry.value or 0)
			box.TextColor3 = Color3.fromRGB(240, 240, 240)
			font(box, Enum.FontWeight.Medium, 10)
			box.TextXAlignment = Enum.TextXAlignment.Left
			box.ZIndex = 22
			box.Parent = row

			window:track(box.FocusLost:Connect(function()
				local number = tonumber(box.Text)

				if number then
					entry.value = number

					if entry.onChange then
						entry.onChange(number)
					end
				else
					box.Text = formatNumber(entry.value or 0)
				end
			end))

			boxes[entry.name] = box
		end

		list.CanvasSize = UDim2.new(0, 0, 0, #entries * THEME.fieldStep + 4)
		list.Size = UDim2.new(1, -12, 0, math.min(#entries * THEME.fieldStep + 4, THEME.listMax))
	end

	window:track(button.MouseButton1Click:Connect(function()
		dropdown:setOpen(not dropdown.open)
	end))

	return dropdown
end
