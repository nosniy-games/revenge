--!nonstrict
local Core = require(script.Parent.Core)
local Theme = require(script.Parent.Theme)
local UI = require(script.Parent.UI)
local Window = {}
Window.__index = Window
local Tab, Section = {}, {}
Tab.__index = Tab
Section.__index = Section
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local function point(input)
	return Vector2.new(input.Position.X, input.Position.Y)
end
function Window.new(options, controls, profiles)
	options = options or {}
	assert(type(options) == "table", "CreateWindow expects a table")
	for _, key in ipairs({ "Width", "Height", "DisplayOrder" }) do
		if options[key] ~= nil then
			assert(Core.finite(options[key]) and options[key] > 0, key .. " must be positive")
		end
	end
	if options.MenuKey then
		assert(Enum.KeyCode[options.MenuKey], "Invalid MenuKey")
	end
	local self = setmetatable({
		Scope = Core.scope(),
		Theme = Theme.new(),
		Controls = {},
		Tabs = {},
		Tweens = {},
		ButtonActions = {},
		Keybinds = {},
		Capturing = nil,
		Drag = nil,
		Visible = true,
		Minimized = false,
		Rail = false,
		MenuKey = options.MenuKey or "Insert",
		Title = options.Title or "Revenge",
		_controls = controls,
		_profiles = profiles,
		Changed = Core.signal(),
		Recents = {},
		Notifications = {},
		_nextOrder = 0,
	}, Window)
	self.Scope:Give(self.Theme)
	self.Scope:Give(self.Changed)
	local parent = options.Parent
	if not parent then
		local player = game:GetService("Players").LocalPlayer
		assert(player, "Revenge needs a client LocalScript or an explicit GUI Parent")
		parent = player:WaitForChild("PlayerGui")
	end
	self.Gui = Instance.new("ScreenGui")
	self.Gui.Name = "Revenge"
	self.Gui.ResetOnSpawn = false
	self.Gui.IgnoreGuiInset = true
	self.Gui.DisplayOrder = options.DisplayOrder or 50
	self.Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	self.Gui.Parent = parent
	self.Scope:Give(self.Gui)
	self.UI = UI.new(self)
	local ui = self.UI
	self.Root = ui:Frame(self.Gui, {
		Name = "Window",
		Size = UDim2.fromOffset(options.Width or 820, options.Height or 560),
		Position = UDim2.fromOffset(80, 80),
		ClipsDescendants = true,
	}, "Background")
	ui:Corner(self.Root, 12)
	ui:Stroke(self.Root)
	self.Scale = ui:Make("UIScale", { Scale = 1 }, self.Root)
	self.Header =
		ui:Frame(self.Root, { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, Active = true })
	ui:Text(
		self.Header,
		"R /",
		{ Position = UDim2.fromOffset(18, 0), Size = UDim2.fromOffset(36, 52), TextSize = 18 },
		"Accent"
	)
	self.TitleLabel = ui:Text(
		self.Header,
		self.Title,
		{ Position = UDim2.fromOffset(57, 0), Size = UDim2.new(0.5, -90, 0, 52), TextSize = 16 }
	)
	self.Search = ui:Input(
		self.Header,
		"Search controls…",
		{ Position = UDim2.new(1, -296, 0, 11), Size = UDim2.fromOffset(206, 30) }
	)
	ui:Button(self.Header, "−", function()
		self:Minimize()
	end, { Position = UDim2.new(1, -78, 0, 11), Size = UDim2.fromOffset(28, 30) })
	ui:Button(self.Header, "×", function()
		self:SetVisible(false)
	end, { Position = UDim2.new(1, -44, 0, 11), Size = UDim2.fromOffset(28, 30) })
	self.Sidebar = ui:Frame(
		self.Root,
		{ Position = UDim2.fromOffset(0, 52), Size = UDim2.new(0, 188, 1, -84) },
		"Sidebar"
	)
	self.Nav =
		ui:Scroll(self.Sidebar, { Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 1, -54) })
	ui:List(self.Nav, 6)
	self.RailButton = ui:Button(self.Sidebar, "‹  Collapse", function()
		self:SetRail(not self.Rail)
	end, { Position = UDim2.new(0, 12, 1, -38), Size = UDim2.new(1, -24, 0, 28) })
	self.Content = ui:Frame(self.Root, {
		Position = UDim2.fromOffset(202, 66),
		Size = UDim2.new(1, -216, 1, -112),
		BackgroundTransparency = 1,
	})
	self.Footer = ui:Text(
		self.Root,
		options.Footer or "REVENGE   /   Interface, considered.",
		{ Position = UDim2.new(0, 18, 1, -28), Size = UDim2.new(1, -60, 0, 22), TextSize = 11 },
		"Secondary"
	)
	self.Resize = ui:Button(
		self.Root,
		"◢",
		nil,
		{ Position = UDim2.new(1, -28, 1, -28), Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1 }
	)
	self.Overlay = ui:Frame(
		self.Gui,
		{ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 100, Visible = false }
	)
	self.Dismiss = ui:Make("TextButton", {
		Text = "",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		ZIndex = 100,
	}, self.Overlay)
	self.ToastHost = ui:Frame(self.Gui, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(300, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 200,
	})
	local toasts = ui:List(self.ToastHost, 8)
	toasts.VerticalAlignment = Enum.VerticalAlignment.Bottom
	self.Scope:Connect(self.Dismiss.Activated, function()
		self:ClosePopup()
	end)
	self.Scope:Connect(self.Search:GetPropertyChangedSignal("Text"), function()
		self:SearchControls(self.Search.Text)
	end)
	self.Scope:Connect(self.Header.InputBegan, function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			-- Child inputs consume their own drag; don't steal a textbox/button press.
			local p = point(input)
			local localX = (p.X - self.Header.AbsolutePosition.X) / self.Scale.Scale
			if localX < self.Root.Size.X.Offset - 310 then
				self:StartDrag(input, function(delta, origin)
					self.Root.Position = UDim2.fromOffset(origin.X + delta.X, origin.Y + delta.Y)
					self:Clamp()
				end, Vector2.new(self.Root.Position.X.Offset, self.Root.Position.Y.Offset))
			end
		end
	end)
	self.Scope:Connect(self.Resize.InputBegan, function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			self:StartDrag(input, function(delta, origin)
				self.Root.Size = UDim2.fromOffset(
					math.max(340, origin.X + delta.X / self.Scale.Scale),
					math.max(300, origin.Y + delta.Y / self.Scale.Scale)
				)
				self:Clamp()
				self:Layout()
			end, Vector2.new(self.Root.Size.X.Offset, self.Root.Size.Y.Offset))
		end
	end)
	self.Scope:Connect(UIS.InputChanged, function(input)
		local drag = self.Drag
		if
			drag
			and (
				(drag.input.UserInputType == Enum.UserInputType.Touch and input == drag.input)
				or (
					drag.input.UserInputType ~= Enum.UserInputType.Touch
					and input.UserInputType == Enum.UserInputType.MouseMovement
				)
			)
		then
			drag.fn(point(input) - drag.start, drag.origin, input)
		end
	end)
	self.Scope:Connect(UIS.InputBegan, function(input, processed)
		self:InputBegan(input, processed)
	end)
	self.Scope:Connect(UIS.InputEnded, function(input)
		if
			self.Drag and (input == self.Drag.input or input.UserInputType == Enum.UserInputType.MouseButton1)
		then
			self.Drag = nil
		end
		for control in pairs(self.Keybinds) do
			local value = control:GetValue()
			if value.Mode == "Hold" and self:InputName(input) == value.Key then
				control:SetActive(false)
			end
		end
	end)
	self.Scope:Connect(self.Gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		self:Clamp()
		self:Layout()
		if self.Popup then
			self:PositionPopup()
		end
	end)
	self.Scope:Give(self.Theme.Changed:Connect(function(tokens)
		self.Scale.Scale = tokens.Scale
		self.Root.BackgroundTransparency = tokens.Transparency
		if tokens.Blur and not self.Blur then
			self.Blur = Instance.new("BlurEffect")
			self.Blur.Name = "RevengeBlur"
			self.Blur.Size = 12
			self.Blur.Parent = game:GetService("Lighting")
			self.Scope:Give(self.Blur)
		end
		if self.Blur then
			self.Blur.Enabled = tokens.Blur and self.Visible and not self.Minimized
		end
		self:Clamp()
		self:Layout()
	end))
	if options.Theme then
		self.Theme:Set(options.Theme)
	end
	self:Clamp()
	self:Layout()
	return self
end
function Window:InputName(input)
	return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name
		or input.UserInputType.Name
end
function Window:StartDrag(input, fn, origin)
	self.Drag = { input = input, fn = fn, start = point(input), origin = origin }
end
function Window:InputBegan(input, processed)
	local key = self:InputName(input)
	if self.Capturing then
		local control = self.Capturing
		if key == "Escape" then
			self.Capturing = nil
			control.Render(control:GetValue())
			return
		end
		if key == "Backspace" or key == "Delete" then
			key = "None"
		end
		if input.UserInputType == Enum.UserInputType.Keyboard or key:match("^MouseButton[123]$") then
			self.Capturing = nil
			local value = control:GetValue()
			value.Key = key
			control:SetValue(value)
			control.Render(control:GetValue())
		end
		return
	end
	if key == "Escape" and self.Popup then
		self:ClosePopup()
		return
	end
	if key == "Tab" then
		self:FocusNext(UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift))
		return
	end
	if processed or UIS:GetFocusedTextBox() then
		return
	end
	local selected = GuiService.SelectedObject
	if (key == "Return" or key == "Space") and selected then
		if self.ButtonActions[selected] then
			Core.call(self.ButtonActions[selected])
			return
		elseif selected:IsA("TextBox") then
			selected:CaptureFocus()
			return
		end
	end
	if key == self.MenuKey then
		self:SetVisible(not self.Visible)
		return
	end
	if self.Popup then
		return
	end
	for control in pairs(self.Keybinds) do
		local value = control:GetValue()
		if not control.Disabled and value.Key == key and value.Mode ~= "Always" then
			control:SetActive(value.Mode == "Hold" or not control.Active)
		end
	end
end
function Window:FocusNext(reverse)
	if not self.Visible then
		return
	end
	local root = self.Popup and self.Popup.Frame or self.Root
	local candidates = {}
	for _, object in ipairs(root:GetDescendants()) do
		if (object:IsA("TextButton") or object:IsA("TextBox")) and object.Selectable then
			local visible, ancestor = true, object
			while ancestor and ancestor ~= self.Gui do
				if ancestor:IsA("GuiObject") and not ancestor.Visible then
					visible = false
					break
				end
				ancestor = ancestor.Parent
			end
			if visible then
				table.insert(candidates, object)
			end
		end
	end
	if #candidates == 0 then
		return
	end
	local index = table.find(candidates, GuiService.SelectedObject)
	local nextIndex = index and ((index - 1 + (reverse and -1 or 1)) % #candidates + 1)
		or (reverse and #candidates or 1)
	local focused = UIS:GetFocusedTextBox()
	if focused then
		focused:ReleaseFocus()
	end
	GuiService.SelectedObject = candidates[nextIndex]
end
function Window:Clamp()
	local viewport = self.Gui.AbsoluteSize
	if viewport.X < 1 then
		return
	end
	local scale = self.Scale.Scale
	local width = math.min(self.Root.Size.X.Offset, math.max(240, (viewport.X - 16) / scale))
	local height = self.Minimized and 52
		or math.min(self.Root.Size.Y.Offset, math.max(120, (viewport.Y - 16) / scale))
	self.Root.Size = UDim2.fromOffset(width, height)
	self.Root.Position = UDim2.fromOffset(
		math.clamp(self.Root.Position.X.Offset, 8, math.max(8, viewport.X - width * scale - 8)),
		math.clamp(self.Root.Position.Y.Offset, 8, math.max(8, viewport.Y - height * scale - 8))
	)
end
function Window:Layout()
	local width = self.Root.Size.X.Offset
	local rail = self.Rail or width < 580
	local sidebar = rail and 58 or 188
	self.Sidebar.Size = UDim2.new(0, sidebar, 1, -84)
	self.Content.Position = UDim2.fromOffset(sidebar + 14, 66)
	self.Content.Size = UDim2.new(1, -sidebar - 28, 1, -112)
	self.RailButton.Text = rail and "›" or "‹  Collapse"
	self.Search.Visible = width > 540
	for _, tab in ipairs(self.Tabs) do
		if tab.IconFrame then
			tab.Button.Text = rail and "" or ("       " .. tab.Name)
			tab.Button.TextXAlignment = Enum.TextXAlignment.Left
		else
			tab.Button.Text = rail and tab.Icon or (tab.Icon .. "   " .. tab.Name)
		end
		tab:Layout()
	end
end
function Window:SetRail(rail)
	self.Rail = rail
	self:Layout()
end
function Window:SetVisible(visible)
	self.Visible = visible
	self.Root.Visible = visible
	if not visible then
		self:ClosePopup()
		self.Drag = nil
		if self.Capturing then
			self.Capturing.Render(self.Capturing:GetValue())
			self.Capturing = nil
		end
		for c in pairs(self.Keybinds) do
			if c:GetValue().Mode == "Hold" then
				c:SetActive(false)
			end
		end
	end
	if self.Blur then
		self.Blur.Enabled = visible and not self.Minimized and self.Theme.Tokens.Blur
	end
end
function Window:SetMenuKey(key)
	assert(Enum.KeyCode[key], "Invalid menu key")
	self.MenuKey = key
end
function Window:Minimize(value)
	if value == nil then
		value = not self.Minimized
	end
	if value == self.Minimized then
		return
	end
	if value then
		self._expanded = self.Root.Size
		self.Root.Size = UDim2.fromOffset(self.Root.Size.X.Offset, 52)
	else
		self.Root.Size = self._expanded
	end
	self.Minimized = value
	self.Sidebar.Visible = not value
	self.Content.Visible = not value
	self.Footer.Visible = not value
	self.Resize.Visible = not value
	self:ClosePopup()
	self:Clamp()
end
function Window:SetStatus(text)
	self.Footer.Text = text
end
function Window:CreateCategory(name)
	return self.UI:Text(
		self.Nav,
		string.upper(name),
		{ TextSize = 10, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = #self.Tabs * 2 },
		"Secondary"
	)
end
function Window:CreateTab(config)
	assert(type(config.Name) == "string", "Tab Name required")
	local tab = setmetatable({
		Window = self,
		Name = config.Name,
		Icon = config.Icon or "◈",
		Sections = {},
		SubTabs = {},
		Scope = Core.scope(),
	}, Tab)
	self.Scope:Give(tab.Scope)
	tab.Button = self.UI:Button(self.Nav, tab.Icon .. "   " .. tab.Name, function()
		tab:Select()
	end, { Size = UDim2.new(1, -3, 0, 36), LayoutOrder = #self.Tabs * 2 + 1 }, nil, tab.Scope)
	tab.IconFrame = self.UI:Icon(
		tab.Button,
		tab.Icon,
		{ Position = UDim2.fromOffset(8, 10), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1 },
		tab.Scope
	)
	tab.Page = self.UI:Frame(
		self.Content,
		{ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false },
		nil,
		tab.Scope
	)
	tab.Heading =
		self.UI:Text(tab.Page, config.Name, { TextSize = 21, Size = UDim2.new(1, 0, 0, 28) }, nil, tab.Scope)
	tab.Subtitle = self.UI:Text(
		tab.Page,
		config.Description or "",
		{ Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 20), TextSize = 12 },
		"Secondary",
		tab.Scope
	)
	tab.Body = self.UI:Scroll(
		tab.Page,
		{ Position = UDim2.fromOffset(0, 64), Size = UDim2.new(1, 0, 1, -64) },
		tab.Scope
	)
	tab.Left = self.UI:Frame(
		tab.Body,
		{ Size = UDim2.new(0.5, -7, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 },
		nil,
		tab.Scope
	)
	tab.Right = self.UI:Frame(tab.Body, {
		Position = UDim2.new(0.5, 7, 0, 0),
		Size = UDim2.new(0.5, -10, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, nil, tab.Scope)
	self.UI:List(tab.Left, 12)
	self.UI:List(tab.Right, 12)
	tab.Scope:Give(self.Theme.Changed:Connect(function()
		if tab.Button.Parent then
			tab.Button.BackgroundColor3 = self.Theme:Color(self.Selected == tab and "Surface" or "Sidebar")
			tab.Button.TextColor3 = self.Theme:Color(self.Selected == tab and "Accent" or "Secondary")
		end
	end))
	table.insert(self.Tabs, tab)
	if not self.Selected then
		tab:Select()
	end
	self:Layout()
	return tab
end
function Tab:Select()
	local window = self.Window
	window:ClosePopup()
	for _, tab in ipairs(window.Tabs) do
		tab.Page.Visible = tab == self
		tab.Button.BackgroundColor3 = window.Theme:Color(tab == self and "Surface" or "Sidebar")
		tab.Button.TextColor3 = window.Theme:Color(tab == self and "Accent" or "Secondary")
	end
	window.Selected = self
	return self
end
function Tab:Layout()
	local single = self.Window.Root.Size.X.Offset < 710
	self.Left.Size = UDim2.new(single and 1 or 0.5, single and -5 or -7, 0, 0)
	self.Right.Visible = not single
	for _, sub in ipairs(self.SubTabs) do
		sub:Layout()
	end
	for i, section in ipairs(self.Sections) do
		section.Frame.Parent = (single or section.Column ~= "Right") and self.Left or self.Right
		section.Frame.LayoutOrder = i
	end
end
function Tab:CreateSubTab(config)
	-- Secondary pages share one sidebar entry, with an independent section tree.
	if not self.SubNav then
		self.SubNav = self.Window.UI:Frame(
			self.Page,
			{ Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1 }
		)
		self.Window.UI:List(self.SubNav, 6, true)
		self.Body.Visible = false
	end
	local sub = self.Window:CreateTab(config)
	sub.Button:Destroy()
	table.remove(self.Window.Tabs, table.find(self.Window.Tabs, sub))
	sub.ParentTab = self
	sub.Page.Parent = self.Page
	sub.Page.Position = UDim2.fromOffset(0, 96)
	sub.Page.Size = UDim2.new(1, 0, 1, -96)
	sub.Heading.Visible = false
	sub.Subtitle.Visible = false
	sub.Body.Position = UDim2.new()
	sub.Body.Size = UDim2.fromScale(1, 1)
	sub.Button = self.Window.UI:Button(self.SubNav, config.Name, function()
		sub:Select()
	end, { Size = UDim2.fromOffset(config.Width or 110, 28) }, nil, sub.Scope)
	function sub:Select()
		self.ParentTab:Select()
		for _, s in ipairs(self.ParentTab.SubTabs) do
			s.Page.Visible = s == self
			s.Button.TextColor3 = self.Window.Theme:Color(s == self and "Accent" or "Secondary")
		end
		return self
	end
	table.insert(self.SubTabs, sub)
	sub:Select()
	self:Select()
	return sub
end
function Tab:SetVisible(value)
	self.Button.Visible = value
	if not value and self.Window.Selected == self then
		for _, t in ipairs(self.Window.Tabs) do
			if t ~= self and t.Button.Visible then
				t:Select()
				break
			end
		end
	end
end
function Tab:Destroy()
	for i = #self.SubTabs, 1, -1 do
		self.SubTabs[i]:Destroy()
	end
	for i = #self.Sections, 1, -1 do
		self.Sections[i]:Destroy()
	end
	self.Scope:Destroy()
	self.Button:Destroy()
	self.Page:Destroy()
	local list = self.ParentTab and self.ParentTab.SubTabs or self.Window.Tabs
	local index = table.find(list, self)
	if index then
		table.remove(list, index)
	end
	if self.Window.Selected == self then
		self.Window.Selected = nil
		if #list > 0 then
			list[1]:Select()
		end
	end
end
function Tab:CreateSection(config)
	local window, ui = self.Window, self.Window.UI
	local section = setmetatable({
		Window = window,
		Tab = self,
		Column = config.Column or "Left",
		Controls = {},
		Collapsed = false,
		Scope = Core.scope(),
	}, Section)
	self.Scope:Give(section.Scope)
	section.Frame = ui:Frame(
		self.Left,
		{ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y },
		"Panel",
		section.Scope
	)
	ui:Corner(section.Frame, 8)
	ui:Stroke(section.Frame)
	ui:Padding(section.Frame, 12)
	ui:List(section.Frame, 8)
	section.Header = ui:Button(section.Frame, (config.Name or "Section") .. "  −", function()
		section:SetCollapsed(not section.Collapsed)
	end, {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = -1,
	}, nil, section.Scope)
	section.Name = config.Name or "Section"
	section.Body = ui:Frame(
		section.Frame,
		{ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 },
		nil,
		section.Scope
	)
	ui:List(section.Body, 6)
	table.insert(self.Sections, section)
	self:Layout()
	return section
end
function Section:SetCollapsed(value)
	self.Collapsed = value
	self.Body.Visible = not value
	self.Header.Text = self.Name .. (value and "  +" or "  −")
end
function Section:SetVisible(value)
	self.Frame.Visible = value
end
function Section:Destroy()
	for i = #self.Controls, 1, -1 do
		self.Controls[i]:Destroy()
	end
	self.Scope:Destroy()
	self.Frame:Destroy()
	local index = table.find(self.Tab.Sections, self)
	if index then
		table.remove(self.Tab.Sections, index)
	end
end
function Window:SearchControls(query)
	self:ClosePopup()
	if query == "" then
		return
	end
	local popup = self:OpenPopup(self.Search, 330, 300)
	local list = self.UI:Scroll(popup, { Size = UDim2.new(1, 0, 1, 0) }, self.Popup.Scope)
	self.UI:List(list, 5)
	local count = 0
	for _, tab in ipairs(self.Tabs) do
		local pages = { tab }
		for _, s in ipairs(tab.SubTabs) do
			table.insert(pages, s)
		end
		for _, page in ipairs(pages) do
			for _, section in ipairs(page.Sections) do
				for _, control in ipairs(section.Controls) do
					if
						string.find(string.lower(control.Label), string.lower(query), 1, true)
						and not control.Destroyed
					then
						count += 1
						self.UI:Button(
							list,
							control.Label,
							function()
								self:ClosePopup()
								page:Select()
								section:SetVisible(true)
								section:SetCollapsed(false)
								control:SetVisible(true)
								task.defer(function()
									if not self.Scope.alive or control.Destroyed then
										return
									end
									page.Body.CanvasPosition = Vector2.new(
										0,
										math.max(
											0,
											control.Row.AbsolutePosition.Y
												- page.Body.AbsolutePosition.Y
												+ page.Body.CanvasPosition.Y
												- 20
										)
									)
									GuiService.SelectedObject = control.Focus or section.Header
								end)
							end,
							{ Size = UDim2.new(1, -4, 0, 32), TextTruncate = Enum.TextTruncate.AtEnd },
							nil,
							self.Popup.Scope
						)
					end
				end
			end
		end
	end
	if count == 0 then
		self.UI:Text(list, "No matching controls", nil, "Secondary", self.Popup.Scope)
	end
end
function Window:PositionPopup()
	if not self.Popup then
		return
	end
	local popup, viewport = self.Popup, self.Gui.AbsoluteSize
	local w = math.min(popup.Width, math.max(120, viewport.X - 24))
	local h = math.min(popup.Height, math.max(80, viewport.Y - 24))
	local x, y
	if popup.Anchor then
		local pos, size = popup.Anchor.AbsolutePosition, popup.Anchor.AbsoluteSize
		x, y = pos.X, pos.Y + size.Y + 6
		if y + h > viewport.Y - 12 then
			y = pos.Y - h - 6
		end
	else
		x, y = (viewport.X - w) / 2, (viewport.Y - h) / 2
	end
	popup.Frame.Position = UDim2.fromOffset(
		math.clamp(x, 12, math.max(12, viewport.X - w - 12)),
		math.clamp(y, 12, math.max(12, viewport.Y - h - 12))
	)
	popup.Frame.Size = UDim2.fromOffset(w, h)
end
function Window:OpenPopup(anchor, width, height)
	self:ClosePopup()
	local scope = Core.scope()
	local frame = self.UI:Frame(self.Overlay, { ZIndex = 110 }, "Panel", scope)
	self.UI:Corner(frame, 8)
	self.UI:Stroke(frame)
	self.UI:Padding(frame, 12)
	self.Popup = {
		Frame = frame,
		Scope = scope,
		Anchor = anchor,
		Width = width,
		Height = height,
		Focus = GuiService.SelectedObject,
	}
	self.Overlay.Visible = true
	self:PositionPopup()
	if anchor then
		scope:Connect(anchor.Destroying, function()
			if self.Popup and self.Popup.Frame == frame then
				self:ClosePopup()
			end
		end)
	end
	return frame
end
function Window:ClosePopup()
	local popup = self.Popup
	if not popup then
		return
	end
	self.Popup = nil
	self.Drag = nil
	popup.Scope:Destroy()
	popup.Frame:Destroy()
	self.Overlay.Visible = false
	if popup.Focus and popup.Focus.Parent then
		GuiService.SelectedObject = popup.Focus
	end
end
function Window:Modal(config)
	local frame = self:OpenPopup(nil, config.Width or 400, config.Height or 240)
	local scope = self.Popup.Scope
	local ui = self.UI
	ui:Text(frame, config.Title or "Revenge", { TextSize = 18 }, nil, scope)
	ui:Text(frame, config.Text or "", {
		Position = UDim2.fromOffset(0, 36),
		Size = UDim2.new(1, 0, 1, -100),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, "Secondary", scope)
	ui:Button(frame, config.CancelText or "Cancel", function()
		self:ClosePopup()
		Core.call(config.OnCancel)
	end, { Position = UDim2.new(0, 0, 1, -34), Size = UDim2.new(0.48, 0, 0, 32) }, nil, scope)
	ui:Button(
		frame,
		config.ConfirmText or "Confirm",
		function()
			self:ClosePopup()
			Core.call(config.OnConfirm)
		end,
		{ Position = UDim2.new(0.52, 0, 1, -34), Size = UDim2.new(0.48, 0, 0, 32) },
		config.Destructive and "Error" or "Accent",
		scope
	)
	if config.Render then
		Core.call(config.Render, frame, scope)
	end
	return frame
end
function Window:Confirm(config)
	return self:Modal(config)
end
function Window:ContextMenu(anchor, items)
	local frame = self:OpenPopup(anchor, 210, #items * 36 + 24)
	self.UI:List(frame, 4)
	for _, item in ipairs(items) do
		self.UI:Button(frame, item.Label, function()
			self:ClosePopup()
			Core.call(item.Callback)
		end, { Size = UDim2.new(1, 0, 0, 32) }, nil, self.Popup.Scope)
	end
	return frame
end
function Window:Popover(anchor, render)
	local frame = self:OpenPopup(anchor, 300, 280)
	Core.call(render, frame, self.Popup.Scope)
	return frame
end
function Window:Notify(config)
	if not self.Scope.alive then
		return
	end
	while #self.Notifications >= 5 do
		self.Notifications[1]:Destroy()
	end
	local scope, ui = Core.scope(), self.UI
	self.Scope:Give(scope)
	local frame = ui:Frame(self.ToastHost, { Size = UDim2.new(1, 0, 0, 110), ZIndex = 200 }, "Panel", scope)
	ui:Corner(frame, 8)
	ui:Stroke(frame)
	ui:Padding(frame, 12)
	ui:Text(
		frame,
		config.Title or "Revenge",
		{ Size = UDim2.new(1, -26, 0, 22) },
		config.Kind or "Accent",
		scope
	)
	ui:Text(frame, config.Text or "", {
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(1, -24, 0, 42),
		TextSize = 12,
		TextWrapped = true,
	}, "Secondary", scope)
	local toast = { Frame = frame }
	function toast:Destroy()
		if not scope.alive then
			return
		end
		scope:Destroy()
		frame:Destroy()
		self._window.Scope.items[scope] = nil
		local index = table.find(self._window.Notifications, self)
		if index then
			table.remove(self._window.Notifications, index)
		end
	end
	toast._window = self
	ui:Button(frame, "×", function()
		toast:Destroy()
	end, { Position = UDim2.new(1, -22, 0, 0), Size = UDim2.fromOffset(22, 22) }, nil, scope)
	if config.Action then
		ui:Button(frame, config.Action.Label, function()
			Core.call(config.Action.Callback)
			toast:Destroy()
		end, { Position = UDim2.new(0, 0, 1, -26), Size = UDim2.fromOffset(130, 24) }, nil, scope)
	end
	local bar = ui:Frame(
		frame,
		{ Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 2) },
		config.Kind or "Accent",
		scope
	)
	function toast:SetProgress(progress)
		bar.Size = UDim2.new(math.clamp(progress, 0, 1), 0, 0, 2)
	end
	table.insert(self.Notifications, toast)
	if (config.Duration or 4) > 0 then
		scope:Delay(config.Duration or 4, function()
			toast:Destroy()
		end)
	end
	return toast
end
function Window:Watermark(text)
	local label = self.UI:Text(
		self.Gui,
		text,
		{ Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(260, 30), ZIndex = 20 },
		"Secondary"
	)
	return {
		SetText = function(_, value)
			label.Text = value
		end,
		Destroy = function()
			label:Destroy()
		end,
	}
end
function Window:KeybindPanel()
	local frame = self.UI:Frame(self.Gui, {
		Position = UDim2.new(1, -226, 0, 16),
		Size = UDim2.fromOffset(210, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 20,
	}, "Panel")
	self.UI:Corner(frame, 8)
	self.UI:Padding(frame, 12)
	self.UI:List(frame, 4)
	self.UI:Text(frame, "ACTIVE BINDINGS", { TextSize = 10 }, "Secondary")
	local labels = {}
	local subscription = self.Changed:Connect(function()
		for control, label in pairs(labels) do
			if not self.Keybinds[control] then
				label:Destroy()
				labels[control] = nil
			end
		end
		for control in pairs(self.Keybinds) do
			if not labels[control] then
				labels[control] = self.UI:Text(frame, "")
			end
			labels[control].Text = control.Label .. "  [" .. control:GetValue().Key .. "]"
			labels[control].Visible = control.Active == true
		end
	end)
	self.Scope:Give(subscription)
	self.Changed:Fire()
	return {
		Destroy = function()
			subscription:Disconnect()
			self.Scope.items[subscription] = nil
			frame:Destroy()
		end,
	}
end
function Window:CreateProfiles(options)
	return self._profiles.new(self, options or {})
end
function Window:Destroy()
	if not self.Scope.alive then
		return
	end
	self:ClosePopup()
	self.Drag = nil
	self.Capturing = nil
	if self.OnDestroy then
		Core.call(self.OnDestroy)
	end
	local controls = {}
	for _, control in pairs(self.Controls) do
		table.insert(controls, control)
	end
	for _, control in ipairs(controls) do
		control:Destroy()
	end
	for object, tween in pairs(self.Tweens) do
		tween:Cancel()
		self.Tweens[object] = nil
	end
	self.Scope:Destroy()
	table.clear(self.Controls)
	table.clear(self.Keybinds)
end
Window.Section = Section
return Window
