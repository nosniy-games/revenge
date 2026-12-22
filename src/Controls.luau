--!nonstrict
local Core = require(script.Parent.Core)
local State = require(script.Parent.State)
local Controls = {}
local UIS = game:GetService("UserInputService")
local function defaultFor(kind, config)
	if config.Default ~= nil then
		return
	end
	local defaults = {
		Toggle = false,
		Checkbox = false,
		Slider = config.Min or 0,
		Range = { config.Min or 0, config.Max or 100 },
		Textbox = "",
		Dropdown = config.Multi and {} or "",
		Radio = "",
		Segmented = "",
		ColorPicker = { Hex = "9A8CFF", Alpha = 1 },
		Keybind = { Key = "None", Mode = "Toggle" },
		Progress = 0,
	}
	config.Default = defaults[kind]
end
local function base(section, kind, config)
	config = table.clone(config or {})
	defaultFor(kind, config)
	local window, ui = section.Window, section.Window.UI
	if config.Id then
		assert(type(config.Id) == "string" and config.Id ~= "", "Id must be a nonempty string")
		assert(not window.Controls[config.Id], "Duplicate persistent Id: " .. config.Id)
	end
	local control = State.new(kind, config)
	control.Kind = kind
	control.Config = config
	control.Label = config.Label or kind
	control.Window = window
	control.Scope = Core.scope()
	control.Section = section
	control.Disabled = config.Disabled == true
	control.Attachments = {}
	section.Scope:Give(control.Scope)
	control.Scope:Give(control.Changed)
	control.Scope:Give(function()
		control._dead = true
	end)
	window._nextOrder += 1
	control.Id = config.Id or ("__transient." .. window._nextOrder)
	control.Persistent = config.Id ~= nil
	window.Controls[control.Id] = control
	table.insert(section.Controls, control)
	local scope = control.Scope
	control.Row = ui:Frame(section.Body, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = window._nextOrder,
	}, nil, scope)
	ui:List(control.Row, 5)
	control.Header =
		ui:Frame(control.Row, { Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1 }, nil, scope)
	control.LabelObject = ui:Text(
		control.Header,
		control.Label,
		{ TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Center },
		nil,
		scope
	)
	control.Right = ui:Frame(control.Header, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 4),
		Size = UDim2.fromOffset(100, 30),
		BackgroundTransparency = 1,
	}, nil, scope)
	control.InlineWidths = setmetatable({}, { __mode = "k" })
	control.Width = 100
	function control:Relayout()
		if self.Destroyed then
			return
		end
		local width = self.Header.AbsoluteSize.X
		if width < 1 then
			return
		end
		local objects, total = {}, 0
		for _, object in ipairs(self.Right:GetChildren()) do
			if object:IsA("GuiObject") and object.Visible then
				local wanted = self.InlineWidths[object] or object.Size.X.Offset
				self.InlineWidths[object] = wanted
				table.insert(objects, { Object = object, Width = math.min(wanted, width) })
				total += wanted + 5
			end
		end
		total = math.max(0, total - 5)
		local stacked = width - total < 95
		local available = stacked and width or total
		local lines, used = { {} }, 0
		for _, item in ipairs(objects) do
			if used > 0 and used + item.Width > available then
				table.insert(lines, {})
				used = 0
			end
			table.insert(lines[#lines], item)
			used += item.Width + 5
		end
		for row, line in ipairs(lines) do
			local lineWidth = 0
			for _, item in ipairs(line) do
				lineWidth += item.Width + 5
			end
			local x = available - math.max(0, lineWidth - 5)
			for _, item in ipairs(line) do
				item.Object.Size = UDim2.fromOffset(item.Width, 28)
				item.Object.Position = UDim2.fromOffset(x, (row - 1) * 34)
				x += item.Width + 5
			end
		end
		self.LabelObject.Size = UDim2.new(1, stacked and 0 or -total - 10, 0, 0)
		self.LabelObject.AutomaticSize = Enum.AutomaticSize.Y
		local height = math.max(22, self.LabelObject.TextBounds.Y)
		local controlsHeight = #objects > 0 and #lines * 34 or 0
		self.Right.Position = UDim2.new(1, 0, 0, stacked and height + 7 or 4)
		self.Right.Size = UDim2.fromOffset(available, controlsHeight)
		self.Header.Size = UDim2.new(
			1,
			0,
			0,
			math.max(
				window.Theme.Tokens.Density,
				stacked and height + controlsHeight + 12 or math.max(height + 12, controlsHeight + 4)
			)
		)
	end
	scope:Connect(control.Header:GetPropertyChangedSignal("AbsoluteSize"), function()
		control:Relayout()
	end)
	scope:Connect(control.LabelObject:GetPropertyChangedSignal("TextBounds"), function()
		control:Relayout()
	end)
	scope:Give(window.Theme.Changed:Connect(function()
		control:Relayout()
		if control.Render then
			control.Render(control:GetValue())
		end
	end))
	function control:SetLabel(text)
		assert(type(text) == "string", "Label must be text")
		self.Label = text
		self.LabelObject.Text = text
		self:Relayout()
	end
	function control:SetDisabled(disabled)
		self.Disabled = disabled
		self.LabelObject.TextTransparency = disabled and 0.5 or 0
		if self.Focus then
			self.Focus.Selectable = not disabled
		end
		for _, child in ipairs(self.Attachments) do
			if child.SetDisabled then
				child:SetDisabled(disabled)
			end
		end
		if self.Render then
			self.Render(self:GetValue())
		end
	end
	function control:SetVisible(visible)
		self.Row.Visible = visible
	end
	function control:OnChanged(fn)
		return self.Changed:Connect(fn)
	end
	function control:Destroy()
		if self.Destroyed then
			return
		end
		self.Destroyed = true
		self._dead = true
		if window.Capturing == self then
			window.Capturing = nil
		end
		if self.Active then
			self:SetActive(false)
		end
		window.Controls[self.Id] = nil
		window.Keybinds[self] = nil
		local index = table.find(section.Controls, self)
		if index then
			table.remove(section.Controls, index)
		end
		self.Scope:Destroy()
		section.Scope.items[self.Scope] = nil
		if self.Focus then
			self.Focus:Destroy()
		end
		self.Row:Destroy()
		local parent = self._attachmentParent
		if parent then
			local childIndex = table.find(parent.Attachments, self)
			if childIndex then
				table.remove(parent.Attachments, childIndex)
			end
			parent.InlineWidths[self.Focus] = nil
			if not parent.Destroyed then
				parent:Relayout()
			end
		end
		window.Changed:Fire()
	end
	function control:Tooltip(text)
		local tip
		local function hide()
			if tip then
				tip:Destroy()
				tip = nil
			end
		end
		scope:Connect(self.Header.MouseEnter, function()
			hide()
			tip = ui:Frame(window.Gui, {
				Position = UDim2.fromOffset(
					self.Header.AbsolutePosition.X,
					self.Header.AbsolutePosition.Y - 55
				),
				Size = UDim2.fromOffset(260, 48),
				ZIndex = 90,
			}, "Surface", scope)
			ui:Corner(tip)
			ui:Padding(tip, 8)
			ui:Text(
				tip,
				text,
				{ Size = UDim2.fromScale(1, 1), TextWrapped = true, TextSize = 11 },
				"Text",
				scope
			)
		end)
		scope:Connect(self.Header.MouseLeave, hide)
		scope:Give(hide)
		return self
	end
	function control:AttachKeybind(options)
		local child = Controls.Keybind(section, options)
		child._attachmentParent = self
		child.Row.Visible = false
		child.Focus.Parent = self.Right
		child.Width = 62
		child.Focus.Size = UDim2.fromOffset(62, 28)
		table.insert(self.Attachments, child)
		child:SetDisabled(self.Disabled or child.Disabled)
		scope:Give(function()
			child:Destroy()
		end)
		self:Relayout()
		return child
	end
	function control:AttachColor(options)
		local child = Controls.ColorPicker(section, options)
		child._attachmentParent = self
		child.Row.Visible = false
		child.Focus.Parent = self.Right
		child.Width = 30
		child.Focus.Size = UDim2.fromOffset(30, 28)
		table.insert(self.Attachments, child)
		child:SetDisabled(self.Disabled or child.Disabled)
		scope:Give(function()
			child:Destroy()
		end)
		self:Relayout()
		return child
	end
	function control:AttachSettings(render)
		local button = ui:Button(self.Right, "⋯", function()
			if not self.Disabled then
				window:Popover(self.Header, render)
			end
		end, { Size = UDim2.fromOffset(28, 28) }, nil, scope)
		table.insert(self.Attachments, { Width = 28 })
		self:Relayout()
		return button
	end
	if config.Tooltip then
		control:Tooltip(config.Tooltip)
	end
	control:Relayout()
	return control
end
local function buttonFor(control, text, fn, width, token)
	control.Width = width or 100
	local button = control.Window.UI:Button(control.Right, text, function()
		if not control.Disabled then
			fn()
		end
	end, { Size = UDim2.fromOffset(control.Width, 28) }, token, control.Scope)
	control.Focus = button
	control:Relayout()
	return button
end
local function commit(control, value)
	local ok, reason = pcall(function()
		control:SetValue(value)
	end)
	if not ok then
		control.Window:Notify({ Title = "Check this value", Text = tostring(reason), Kind = "Error" })
		if control.Render then
			control.Render(control:GetValue())
		end
	end
	return ok
end
function Controls.Toggle(section, config)
	local control = base(section, "Toggle", config)
	local ui = control.Window.UI
	local track = buttonFor(control, "", function()
		control:SetValue(not control:GetValue())
	end, 38)
	ui:Corner(track, 14)
	local dot = ui:Frame(
		track,
		{ Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(5, 6) },
		"Text",
		control.Scope
	)
	ui:Corner(dot, 10)
	control.Render = function(value)
		track.BackgroundColor3 = ui.Theme:Color(value and "Accent" or "Surface")
		ui:Tween(dot, { Position = UDim2.fromOffset(value and 18 or 4, 6) })
		track.TextTransparency = control.Disabled and 0.5 or 0
	end
	control.Render(control:GetValue())
	return control
end
function Controls.Checkbox(section, config)
	local control = base(section, "Checkbox", config)
	local button = buttonFor(control, "", function()
		control:SetValue(not control:GetValue())
	end, 28)
	control.Render = function(value)
		button.Text = value and "✓" or ""
		button.TextColor3 = control.Window.Theme:Color("Accent")
	end
	control.Render(control:GetValue())
	return control
end
function Controls.Button(section, config)
	config = config or {}
	local control = base(section, "Button", config)
	control.Loading = config.Loading == true
	local button
	local function activate()
		if control.Loading then
			return
		end
		local function run()
			Core.call(config.OnClick or config.Callback)
		end
		if config.Confirm then
			control.Window:Confirm({
				Title = control.Label,
				Text = type(config.Confirm) == "string" and config.Confirm or "Continue with this action?",
				OnConfirm = run,
				Destructive = config.Style == "Destructive",
			})
		else
			run()
		end
	end
	local style = ({ Accent = "Accent", Destructive = "Error" })[config.Style]
	button = buttonFor(control, config.Text or config.Icon or "Run", activate, config.Width or 100, style)
	-- Action callbacks are only invoked by activation, never as state callbacks.
	control.Changed:Destroy()
	control.Changed = Core.signal()
	control.Scope:Give(control.Changed)
	function control:SetLoading(loading)
		self.Loading = loading
		button.Text = loading and "Working…" or (config.Text or config.Icon or "Run")
	end
	control:SetLoading(control.Loading)
	return control
end
local function numeric(section, kind, config)
	local control = base(section, kind, config)
	local ui, scope = control.Window.UI, control.Scope
	local c = control.Config
	local min, max = c.Min or 0, c.Max or 100
	control.Width = kind == "Range" and 130 or 92
	local input = ui:Input(control.Right, "", { Size = UDim2.fromOffset(control.Width, 28) }, scope)
	control.Focus = input
	local holder =
		ui:Frame(control.Row, { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1 }, nil, scope)
	local track = ui:Button(
		holder,
		"",
		nil,
		{ Position = UDim2.fromOffset(0, 7), Size = UDim2.new(1, 0, 0, 8) },
		nil,
		scope
	)
	local fill = ui:Frame(track, { Size = UDim2.new(), ZIndex = 2 }, "Accent", scope)
	ui:Corner(fill, 4)
	local knobs = {}
	for i = 1, (kind == "Range" and 2 or 1) do
		local knob = ui:Button(track, "", nil, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(14, 14),
			ZIndex = 3,
		}, "Text", scope)
		ui:Corner(knob, 8)
		knobs[i] = knob
		scope:Connect(knob.SelectionGained, function()
			control.ActiveHandle = i
		end)
	end
	local function updateAt(x, handle)
		local t = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		local number = min + t * (max - min)
		if kind == "Range" then
			local value = control:GetValue()
			value[handle] = number
			control:SetValue(value)
		else
			control:SetValue(number)
		end
	end
	local function began(inputObject)
		if control.Disabled then
			return
		end
		if
			inputObject.UserInputType == Enum.UserInputType.MouseButton1
			or inputObject.UserInputType == Enum.UserInputType.Touch
		then
			local handle = 1
			if kind == "Range" then
				local x = inputObject.Position.X
				if math.abs(x - knobs[2].AbsolutePosition.X) < math.abs(x - knobs[1].AbsolutePosition.X) then
					handle = 2
				end
			end
			updateAt(inputObject.Position.X, handle)
			control.Window:StartDrag(inputObject, function(_, _, current)
				updateAt(current.Position.X, handle)
			end, Vector2.zero)
		end
	end
	scope:Connect(track.InputBegan, began)
	for _, knob in ipairs(knobs) do
		scope:Connect(knob.InputBegan, began)
	end
	control.Render = function(value)
		local a, b = 0, (kind == "Range" and value[2] or value)
		if kind == "Range" then
			a = (value[1] - min) / (max - min)
		end
		b = (b - min) / (max - min)
		fill.Position = UDim2.fromScale(a, 0)
		fill.Size = UDim2.fromScale(b - a, 1)
		knobs[1].Position = UDim2.fromScale(kind == "Range" and a or b, 0.5)
		if knobs[2] then
			knobs[2].Position = UDim2.fromScale(b, 0.5)
		end
		input.Text = kind == "Range" and (tostring(value[1]) .. ", " .. tostring(value[2]))
			or (tostring(value) .. (c.Unit or ""))
	end
	scope:Connect(input.FocusLost, function()
		if control.Disabled then
			control.Render(control:GetValue())
			return
		end
		if kind == "Range" then
			local a, b = input.Text:match("^%s*([%d%.%-]+)%s*,%s*([%d%.%-]+)%s*$")
			commit(control, { tonumber(a), tonumber(b) })
		else
			local text = input.Text
			if c.Unit and c.Unit ~= "" and text:sub(-#c.Unit) == c.Unit then
				text = text:sub(1, #text - #c.Unit)
			end
			commit(control, tonumber(text))
		end
		control.Render(control:GetValue())
	end)
	scope:Connect(UIS.InputBegan, function(key, processed)
		if control.Disabled or UIS:GetFocusedTextBox() then
			return
		end
		local selected = game:GetService("GuiService").SelectedObject
		if not table.find(knobs, selected) then
			return
		end
		local delta = key.KeyCode == Enum.KeyCode.Right and 1
			or (key.KeyCode == Enum.KeyCode.Left and -1 or 0)
		if delta == 0 then
			return
		end
		local value = control:GetValue()
		if kind == "Range" then
			local i = control.ActiveHandle or 1
			value[i] += delta * (c.Step or 1)
		else
			value += delta * (c.Step or 1)
		end
		control:SetValue(value)
	end)
	control.Render(control:GetValue())
	control:Relayout()
	return control
end
function Controls.Slider(section, c)
	return numeric(section, "Slider", c)
end
function Controls.Range(section, c)
	return numeric(section, "Range", c)
end
function Controls.Textbox(section, config)
	local control = base(section, "Textbox", config)
	local ui, scope = control.Window.UI, control.Scope
	control.Width = 0
	control.Right.Visible = false
	local multiline = control.Config.Multiline
	local box = ui:Input(control.Row, control.Config.Placeholder, {
		Size = UDim2.new(1, 0, 0, multiline and 90 or 34),
		MultiLine = multiline == true,
		TextYAlignment = multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
	}, scope)
	local errorLabel = ui:Text(control.Row, "", {
		Visible = false,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		TextWrapped = true,
		TextSize = 11,
	}, "Error", scope)
	control.Focus = box
	control.Render = function(v)
		if box.Text ~= v then
			box.Text = v
		end
		box.TextEditable = not control.Disabled
	end
	local function submit()
		if control.Disabled then
			return
		end
		local ok, err = pcall(function()
			control:SetValue(box.Text)
		end)
		errorLabel.Visible = not ok
		errorLabel.Text = ok and "" or tostring(err):gsub("^.-:%d+: ", "")
		return ok
	end
	scope:Connect(box.FocusLost, function(enter)
		if submit() and enter then
			Core.call(control.Config.OnSubmit, control:GetValue())
		end
	end)
	if control.Config.Live then
		scope:Connect(box:GetPropertyChangedSignal("Text"), submit)
	end
	control.Render(control:GetValue())
	return control
end
local function selection(section, kind, config)
	local control = base(section, kind, config)
	local ui = control.Window.UI
	local button
	local function open()
		local frame = control.Window:OpenPopup(button, 280, 310)
		local scope = control.Window.Popup.Scope
		local search = ui:Input(frame, "Filter options…", { Size = UDim2.new(1, 0, 0, 32) }, scope)
		local actions = ui:Frame(
			frame,
			{ Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 },
			nil,
			scope
		)
		ui:List(actions, 6, true)
		ui:Button(actions, "Clear", function()
			control:SetValue(control.Config.Multi and {} or "")
		end, { Size = UDim2.fromOffset(80, 26) }, nil, scope)
		if control.Config.Multi then
			ui:Button(actions, "Select all", function()
				control:SetValue(control.Config.Options)
			end, { Size = UDim2.fromOffset(95, 26) }, nil, scope)
		end
		local list =
			ui:Scroll(frame, { Position = UDim2.fromOffset(0, 72), Size = UDim2.new(1, 0, 1, -72) }, scope)
		ui:List(list, 4)
		local rows, rowScope = {}, nil
		local function render()
			if rowScope then
				rowScope:Destroy()
				scope.items[rowScope] = nil
			end
			rowScope = Core.scope()
			scope:Give(rowScope)
			for _, r in ipairs(rows) do
				r:Destroy()
			end
			table.clear(rows)
			for _, option in ipairs(control.Config.Options or {}) do
				if option:lower():find(search.Text:lower(), 1, true) then
					local value = control:GetValue()
					local selected = control.Config.Multi and table.find(value, option) ~= nil
						or value == option
					local row = ui:Button(
						list,
						(selected and "✓  " or "    ") .. option,
						function()
							if control.Config.Multi then
								local nextValue = control:GetValue()
								local index = table.find(nextValue, option)
								if index then
									table.remove(nextValue, index)
								else
									table.insert(nextValue, option)
								end
								control:SetValue(nextValue)
							else
								control:SetValue(option)
								control.Window:ClosePopup()
							end
						end,
						{ Size = UDim2.new(1, -4, 0, 32), TextXAlignment = Enum.TextXAlignment.Left },
						selected and "Surface" or "Panel",
						rowScope
					)
					table.insert(rows, row)
				end
			end
			if #rows == 0 then
				table.insert(rows, ui:Text(list, "No options found", nil, "Secondary", rowScope))
			end
		end
		scope:Connect(search:GetPropertyChangedSignal("Text"), render)
		scope:Give(control:OnChanged(render))
		render()
		search:CaptureFocus()
	end
	button = buttonFor(control, "Select  ▾", open, 128)
	control.Render = function(value)
		button.Text = (
			type(value) == "table" and (#value == 0 and "Select" or table.concat(value, ", "))
			or (value == "" and "Select" or value)
		) .. "  ▾"
		button.TextTruncate = Enum.TextTruncate.AtEnd
	end
	function control:SetOptions(list)
		local validated = State.options(list)
		self.Config.Options = validated
		local value = self:GetValue()
		if self.Config.Multi then
			local nextValue = {}
			for _, item in ipairs(validated) do
				if table.find(value, item) then
					table.insert(nextValue, item)
				end
			end
			self:SetValue(nextValue)
		elseif not table.find(validated, value) then
			self:SetValue("")
		end
		self.Window:ClosePopup()
	end
	control.Render(control:GetValue())
	return control
end
function Controls.Dropdown(section, config)
	return selection(section, "Dropdown", config)
end
local function choices(section, kind, config)
	local control = base(section, kind, config)
	local ui, scope = control.Window.UI, control.Scope
	control.Width = 0
	control.Right.Visible = false
	local rows = ui:Frame(
		control.Row,
		{ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 },
		nil,
		scope
	)
	ui:List(rows, 4)
	local buttons = {}
	for _, option in ipairs(control.Config.Options or {}) do
		buttons[option] = ui:Button(rows, option, function()
			if not control.Disabled then
				control:SetValue(option)
			end
		end, { Size = UDim2.new(1, 0, 0, 30), TextXAlignment = Enum.TextXAlignment.Left }, nil, scope)
	end
	control.Render = function(value)
		for option, button in pairs(buttons) do
			button.Text = (value == option and "●   " or "○   ") .. option
			button.TextColor3 = ui.Theme:Color(value == option and "Accent" or "Text")
		end
	end
	control.Render(control:GetValue())
	return control
end
function Controls.Radio(section, config)
	return choices(section, "Radio", config)
end
function Controls.Segmented(section, config)
	local control = base(section, "Segmented", config)
	local ui, scope = control.Window.UI, control.Scope
	control.Width = 0
	control.Right.Visible = false
	local options = control.Config.Options or {}
	local buttons = {}
	local holder =
		ui:Frame(control.Row, { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1 }, nil, scope)
	for i, option in ipairs(options) do
		buttons[i] = ui:Button(holder, option, function()
			if not control.Disabled then
				control:SetValue(option)
			end
		end, {}, nil, scope)
	end
	local function layout()
		local vertical = holder.AbsoluteSize.X < #options * 65
		holder.Size = UDim2.new(1, 0, 0, vertical and #options * 34 or 32)
		for i, button in ipairs(buttons) do
			button.Size = vertical and UDim2.new(1, 0, 0, 30)
				or UDim2.new(1 / math.max(1, #options), -4, 1, 0)
			button.Position = vertical and UDim2.fromOffset(0, (i - 1) * 34)
				or UDim2.new((i - 1) / math.max(1, #options), 0, 0, 0)
		end
	end
	scope:Connect(holder:GetPropertyChangedSignal("AbsoluteSize"), layout)
	control.Render = function(value)
		for i, option in ipairs(options) do
			buttons[i].BackgroundColor3 = ui.Theme:Color(value == option and "Accent" or "Surface")
			buttons[i].TextColor3 = ui.Theme:Color(value == option and "Background" or "Text")
		end
	end
	layout()
	control.Render(control:GetValue())
	return control
end
function Controls.Keybind(section, config)
	local control = base(section, "Keybind", config)
	local ui, scope = control.Window.UI, control.Scope
	control.Active = false
	control.Activated = Core.signal()
	scope:Give(control.Activated)
	control.Window.Keybinds[control] = true
	local mode
	local button = buttonFor(control, "", function()
		control.Window:ClosePopup()
		control.Window.Capturing = control
		control.Focus.Text = "Press key…"
	end, 100)
	function control:SetActive(active, silent)
		if self.Disabled then
			active = false
		end
		if self.Active == active then
			return
		end
		self.Active = active
		if not silent then
			self.Activated:Fire(active)
			Core.call(self.Config.OnActivated, active)
		end
		self.Window.Changed:Fire()
	end
	function control:OnActivated(fn)
		return self.Activated:Connect(fn)
	end
	function control:GetConflicts()
		local out, value = {}, self:GetValue()
		for other in pairs(self.Window.Keybinds) do
			if other ~= self and value.Key ~= "None" and other:GetValue().Key == value.Key then
				table.insert(out, other.Id)
			end
		end
		if value.Key == self.Window.MenuKey then
			table.insert(out, "window.menu")
		end
		return out
	end
	control.Render = function(value, silent)
		button.Text = value.Key .. (#control:GetConflicts() > 0 and " !" or "")
		if mode then
			mode.Text = "Mode: " .. value.Mode
		end
		if
			control._lastMode ~= value.Mode
			or control._lastKey ~= value.Key
			or control.Disabled
			or value.Mode == "Always"
		then
			control._lastMode = value.Mode
			control._lastKey = value.Key
			control:SetActive(value.Mode == "Always", silent)
		end
		control.Window.Changed:Fire()
	end
	mode = ui:Button(control.Row, "Mode: " .. control:GetValue().Mode, function()
		if control.Disabled then
			return
		end
		local modes = { "Toggle", "Hold", "Always" }
		local value = control:GetValue()
		value.Mode = modes[(table.find(modes, value.Mode) or 0) % 3 + 1]
		control:SetValue(value)
	end, { Size = UDim2.new(1, 0, 0, 28) }, nil, scope)
	scope:Give(control:OnChanged(function(value)
		mode.Text = "Mode: " .. value.Mode
		control.Window.Changed:Fire()
	end))
	scope:Give(control.Window.Changed:Connect(function()
		if not control.Destroyed then
			button.Text = control:GetValue().Key .. (#control:GetConflicts() > 0 and " !" or "")
		end
	end))
	control.Render(control:GetValue())
	return control
end
function Controls.ColorPicker(section, config)
	local control = base(section, "ColorPicker", config)
	local window, ui = control.Window, control.Window.UI
	local button
	local function open()
		local frame = window:OpenPopup(button, 300, 430)
		local scope = window.Popup.Scope
		local value = control:GetValue()
		local color = Core.color(value.Hex)
		local h, s, v = color:ToHSV()
		local sv = ui:Button(frame, "", nil, { Size = UDim2.new(1, 0, 0, 145) }, nil, scope)
		local white =
			ui:Frame(sv, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1) }, nil, scope)
		-- Explicit gradients override theme-bound backgrounds during picker updates.
		white.BackgroundColor3 = Color3.new(1, 1, 1)
		ui:Make("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, white)
		local black = ui:Frame(sv, { Size = UDim2.fromScale(1, 1) }, nil, scope)
		black.BackgroundColor3 = Color3.new(0, 0, 0)
		ui:Make("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0),
			}),
		}, black)
		local marker = ui:Frame(
			sv,
			{ Size = UDim2.fromOffset(8, 8), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5 },
			"Text",
			scope
		)
		ui:Corner(marker, 4)
		ui:Stroke(marker)
		local hue = ui:Button(
			frame,
			"",
			nil,
			{ Position = UDim2.fromOffset(0, 154), Size = UDim2.new(1, 0, 0, 20) },
			nil,
			scope
		)
		local huePoints = {}
		for i = 0, 6 do
			table.insert(huePoints, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
		end
		hue.BackgroundColor3 = Color3.new(1, 1, 1)
		ui:Make("UIGradient", { Color = ColorSequence.new(huePoints) }, hue)
		local alpha = ui:Button(
			frame,
			"Opacity",
			nil,
			{ Position = UDim2.fromOffset(0, 182), Size = UDim2.new(1, 0, 0, 24) },
			nil,
			scope
		)
		local hex = ui:Input(
			frame,
			"HEX",
			{ Position = UDim2.fromOffset(0, 214), Size = UDim2.new(0.56, -4, 0, 30) },
			scope
		)
		local opacity = ui:Input(
			frame,
			"Opacity 0–1",
			{ Position = UDim2.new(0.56, 4, 0, 214), Size = UDim2.new(0.44, -4, 0, 30) },
			scope
		)
		local rgb = ui:Input(
			frame,
			"R, G, B",
			{ Position = UDim2.fromOffset(0, 252), Size = UDim2.new(1, 0, 0, 30) },
			scope
		)
		local presets = ui:Frame(
			frame,
			{ Position = UDim2.fromOffset(0, 292), Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 },
			nil,
			scope
		)
		ui:List(presets, 5, true)
		local recents = ui:Frame(
			frame,
			{ Position = UDim2.fromOffset(0, 328), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1 },
			nil,
			scope
		)
		ui:List(recents, 5, true)
		local function setHSV()
			control:SetValue({ Hex = Core.hex(Color3.fromHSV(h, s, v)), Alpha = control:GetValue().Alpha })
		end
		local function drag(target, fn)
			scope:Connect(target.InputBegan, function(input)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					local function update(current)
						local pos, size = target.AbsolutePosition, target.AbsoluteSize
						fn(
							math.clamp((current.Position.X - pos.X) / size.X, 0, 1),
							math.clamp((current.Position.Y - pos.Y) / size.Y, 0, 1)
						)
					end
					update(input)
					window:StartDrag(input, function(_, _, current)
						update(current)
					end, Vector2.zero)
				end
			end)
		end
		drag(sv, function(x, y)
			s = x
			v = 1 - y
			setHSV()
		end)
		drag(hue, function(x)
			h = x
			setHSV()
		end)
		drag(alpha, function(x)
			local current = control:GetValue()
			current.Alpha = x
			control:SetValue(current)
		end)
		local function refresh(current)
			local c = Core.color(current.Hex)
			h, s, v = c:ToHSV()
			sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
			white.BackgroundColor3 = Color3.new(1, 1, 1)
			black.BackgroundColor3 = Color3.new(0, 0, 0)
			hue.BackgroundColor3 = Color3.new(1, 1, 1)
			marker.Position = UDim2.fromScale(s, 1 - v)
			hex.Text = "#" .. current.Hex
			opacity.Text = string.format("%.2f", current.Alpha)
			rgb.Text = string.format(
				"%d, %d, %d",
				math.floor(c.R * 255 + 0.5),
				math.floor(c.G * 255 + 0.5),
				math.floor(c.B * 255 + 0.5)
			)
			alpha.Text = "Opacity  " .. math.floor(current.Alpha * 100 + 0.5) .. "%"
		end
		scope:Connect(hex.FocusLost, function()
			commit(control, { Hex = hex.Text, Alpha = control:GetValue().Alpha })
		end)
		scope:Connect(opacity.FocusLost, function()
			commit(control, { Hex = control:GetValue().Hex, Alpha = tonumber(opacity.Text) })
		end)
		scope:Connect(rgb.FocusLost, function()
			local r, g, b = rgb.Text:match("^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*$")
			r, g, b = tonumber(r), tonumber(g), tonumber(b)
			if r and g and b and r <= 255 and g <= 255 and b <= 255 then
				control:SetValue({ Hex = Core.hex(Color3.fromRGB(r, g, b)), Alpha = control:GetValue().Alpha })
			else
				window:Notify({
					Title = "Invalid RGB",
					Text = "Use three values from 0 to 255.",
					Kind = "Error",
				})
			end
		end)
		local function swatch(parent, preset)
			local b = ui:Button(parent, "", function()
				control:SetValue({ Hex = preset, Alpha = control:GetValue().Alpha })
			end, { Size = UDim2.fromOffset(25, 25) }, nil, scope)
			b.BackgroundColor3 = Core.color(preset)
			scope:Give(window.Theme.Changed:Connect(function()
				b.BackgroundColor3 = Core.color(preset)
			end))
		end
		for _, preset in
			ipairs(control.Config.Presets or { "9A8CFF", "80B9F3", "81D9BC", "E8A0C0", "F0B587", "ECEEF4" })
		do
			swatch(presets, preset)
		end
		for _, recent in ipairs(window.Recents) do
			swatch(recents, recent)
		end
		ui:Button(frame, "Copy", function()
			if window.Capabilities.Clipboard then
				Core.call(window.Capabilities.Clipboard, "#" .. control:GetValue().Hex)
			else
				window:Notify({
					Title = "Clipboard unavailable",
					Text = "Select the HEX field to copy manually.",
				})
			end
		end, { Position = UDim2.new(0, 0, 1, -32), Size = UDim2.new(0.48, 0, 0, 28) }, nil, scope)
		ui:Button(frame, "Use color", function()
			local hexValue = control:GetValue().Hex
			local i = table.find(window.Recents, hexValue)
			if i then
				table.remove(window.Recents, i)
			end
			table.insert(window.Recents, 1, hexValue)
			if #window.Recents > 6 then
				table.remove(window.Recents)
			end
			window:ClosePopup()
		end, { Position = UDim2.new(0.52, 0, 1, -32), Size = UDim2.new(0.48, 0, 0, 28) }, "Accent", scope)
		scope:Give(control:OnChanged(refresh))
		scope:Give(window.Theme.Changed:Connect(function()
			refresh(control:GetValue())
		end))
		refresh(value)
	end
	button = buttonFor(control, "", open, 36)
	control.Render = function(value)
		button.BackgroundColor3 = Core.color(value.Hex)
		button.BackgroundTransparency = 1 - value.Alpha
	end
	control.Render(control:GetValue())
	return control
end
function Controls.Label(section, config)
	local control = base(section, "Label", config)
	control.Width = 0
	control.Right.Visible = false
	return control
end
function Controls.Paragraph(section, config)
	local control = Controls.Label(section, config)
	local ui = control.Window.UI
	control.Text = ui:Text(control.Row, config.Text or "", {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextSize = 12,
	}, "Secondary", control.Scope)
	function control:SetText(text)
		self.Text.Text = text
	end
	return control
end
function Controls.Divider(section, config)
	local control = base(section, "Divider", config or {})
	control.Header.Visible = false
	control.Window.UI:Frame(control.Row, { Size = UDim2.new(1, 0, 0, 1) }, "Border", control.Scope)
	return control
end
function Controls.Code(section, config)
	local control = Controls.Paragraph(section, config)
	control.Text.Font = Enum.Font.RobotoMono
	control.Scope:Give(control.Window.Theme.Changed:Connect(function()
		control.Text.Font = Enum.Font.RobotoMono
	end))
	buttonFor(control, "Copy", function()
		if control.Window.Capabilities.Clipboard then
			Core.call(control.Window.Capabilities.Clipboard, control.Text.Text)
		else
			control.Window:Notify({
				Title = "Clipboard unavailable",
				Text = "Use the source example in the repository.",
			})
		end
	end, 64)
	control.Right.Visible = true
	return control
end
function Controls.Progress(section, config)
	config = config or {}
	local control = base(section, "Progress", config)
	local ui = control.Window.UI
	control.Validate = function(v)
		assert(Core.finite(v) and v >= 0 and v <= 1, "Progress must be 0–1")
		return v
	end
	control.value = control.Validate(control.value)
	control.Width = 0
	control.Right.Visible = false
	local track = ui:Frame(control.Row, { Size = UDim2.new(1, 0, 0, 6) }, "Surface", control.Scope)
	ui:Corner(track)
	local fill = ui:Frame(track, { Size = UDim2.fromScale(0, 1) }, "Accent", control.Scope)
	ui:Corner(fill)
	control.Render = function(v)
		ui:Tween(fill, { Size = UDim2.fromScale(v, 1) })
	end
	control.Render(control:GetValue())
	return control
end
function Controls.Spinner(section, config)
	local control = Controls.Label(section, config or {})
	local window, ui = control.Window, control.Window.UI
	local label = ui:Text(
		control.Right,
		"◌",
		{ Size = UDim2.fromOffset(28, 28), TextSize = 24 },
		"Accent",
		control.Scope
	)
	control.Width = 28
	control.Right.Visible = true
	control:Relayout()
	local function tick()
		if not control.Scope.alive then
			return
		end
		if not window.Theme.Tokens.ReducedMotion and control.Row.Visible then
			label.Rotation = (label.Rotation + 45) % 360
		end
		control.Scope:Delay(0.12, tick)
	end
	tick()
	return control
end
function Controls.Image(section, config)
	local control = Controls.Label(section, config)
	local ui, scope = control.Window.UI, control.Scope
	local holder =
		ui:Frame(control.Row, { Size = UDim2.new(1, 0, 0, config.Height or 120) }, "Surface", scope)
	ui:Corner(holder)
	local fallback = ui:Text(
		holder,
		config.Fallback or "No preview available",
		{ Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center },
		"Secondary",
		scope
	)
	local image = ui:Make("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = config.Image or "",
		ScaleType = Enum.ScaleType.Fit,
	}, holder, nil, scope)
	if config.AspectRatio then
		ui:Make(
			"UIAspectRatioConstraint",
			{ AspectRatio = config.AspectRatio, DominantAxis = Enum.DominantAxis.Width },
			holder
		)
	end
	scope:Connect(image:GetPropertyChangedSignal("IsLoaded"), function()
		fallback.Visible = not image.IsLoaded
	end)
	function control:SetImage(asset)
		image.Image = asset
		fallback.Visible = not image.IsLoaded
	end
	return control
end
function Controls.Table(section, config)
	local control = base(section, "Table", config)
	local window, ui, scope = control.Window, control.Window.UI, control.Scope
	control.Width = 0
	control.Right.Visible = false
	control.Rows = Core.copy(config.Rows or {})
	control.SortColumn = 1
	control.Descending = false
	local search = ui:Input(control.Row, "Search rows…", nil, scope)
	local headings =
		ui:Frame(control.Row, { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 }, nil, scope)
	ui:List(headings, 4, true)
	local body = ui:Scroll(control.Row, { Size = UDim2.new(1, 0, 0, config.Height or 170) }, scope)
	ui:List(body, 4)
	local renderScope, objects = nil, {}
	local function render()
		if renderScope then
			renderScope:Destroy()
			scope.items[renderScope] = nil
		end
		renderScope = Core.scope()
		scope:Give(renderScope)
		for _, object in ipairs(objects) do
			object:Destroy()
		end
		table.clear(objects)
		local sorted = Core.copy(control.Rows)
		table.sort(sorted, function(a, b)
			local av, bv = a[control.SortColumn], b[control.SortColumn]
			if type(av) ~= "number" or type(bv) ~= "number" then
				av, bv = tostring(av or ""), tostring(bv or "")
			end
			if control.Descending then
				return av > bv
			else
				return av < bv
			end
		end)
		for _, row in ipairs(sorted) do
			local fields = {}
			for _, v in ipairs(row) do
				table.insert(fields, tostring(v))
			end
			local text = table.concat(fields, "   ·   ")
			if text:lower():find(search.Text:lower(), 1, true) then
				local b = ui:Button(
					body,
					"",
					function()
						if not control.Disabled then
							control:SetValue(row)
						end
					end,
					{ Size = UDim2.new(1, -4, 0, 32) },
					Core.equal(row, control:GetValue()) and "Surface" or "Panel",
					renderScope
				)
				local columns = #(config.Columns or { "Value" })
				for i = 1, columns do
					ui:Text(b, tostring(row[i] or ""), {
						Position = UDim2.new((i - 1) / columns, 6, 0, 0),
						Size = UDim2.new(1 / columns, -10, 1, 0),
						TextSize = 11,
						TextTruncate = Enum.TextTruncate.AtEnd,
					}, nil, renderScope)
				end
				table.insert(objects, b)
			end
		end
		if #objects == 0 then
			table.insert(objects, ui:Text(body, "No matching rows", nil, "Secondary", renderScope))
		end
	end
	for i, name in ipairs(config.Columns or { "Value" }) do
		ui:Button(headings, name, function()
			if control.SortColumn == i then
				control.Descending = not control.Descending
			else
				control.SortColumn = i
				control.Descending = false
			end
			render()
		end, { Size = UDim2.new(1 / #(config.Columns or { "Value" }), -4, 0, 26) }, nil, scope)
	end
	function control:SetRows(rows)
		assert(type(rows) == "table", "Rows must be an array")
		self.Rows = Core.copy(rows)
		render()
	end
	control.Render = render
	scope:Connect(search:GetPropertyChangedSignal("Text"), render)
	render()
	return control
end
function Controls.install(Section)
	for name, constructor in pairs(Controls) do
		if name ~= "install" then
			Section["Add" .. name] = function(section, config)
				local control = constructor(section, config or {})
				control:SetDisabled(control.Disabled)
				return control
			end
		end
	end
end
return Controls
