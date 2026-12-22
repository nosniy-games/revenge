-- Revenge UI | MIT | Roblox client library
-- Studio: paste into a ModuleScript. Executor: loadstring this file.
local __modules, __cache = {}, {}
local function __require(name)
	if __cache[name] ~= nil then
		return __cache[name]
	end
	local value = assert(__modules[name], "Missing Revenge module: " .. name)()
	__cache[name] = value
	return value
end
__modules["Icons"] = function()
	-- Original 16×16 line segments; no network-loaded icon font or atlas.
	return {
		home = {
			{ 2, 7, 8, 2 },
			{ 8, 2, 14, 7 },
			{ 4, 7, 4, 14 },
			{ 4, 14, 12, 14 },
			{ 12, 14, 12, 7 },
			{
				7,
				14,
				7,
				10,
			},
			{
				7,
				10,
				9,
				10,
			},
			{
				9,
				10,
				9,
				14,
			},
		},
		grid = {
			{ 2, 2, 6, 2 },
			{ 6, 2, 6, 6 },
			{ 6, 6, 2, 6 },
			{ 2, 6, 2, 2 },
			{ 10, 2, 14, 2 },
			{ 14, 2, 14, 6 },
			{ 14, 6, 10, 6 },
			{ 10, 6, 10, 2 },
			{ 2, 10, 6, 10 },
			{ 6, 10, 6, 14 },
			{ 6, 14, 2, 14 },
			{ 2, 14, 2, 10 },
			{ 10, 10, 14, 10 },
			{ 14, 10, 14, 14 },
			{ 14, 14, 10, 14 },
			{ 10, 14, 10, 10 },
		},
		layers = {
			{ 2, 5, 8, 2 },
			{ 8, 2, 14, 5 },
			{ 14, 5, 8, 8 },
			{ 8, 8, 2, 5 },
			{ 2, 9, 8, 12 },
			{
				8,
				12,
				14,
				9,
			},
			{
				2,
				12,
				8,
				15,
			},
			{
				8,
				15,
				14,
				12,
			},
		},
		palette = {
			{ 3, 3, 12, 3 },
			{ 12, 3, 14, 6 },
			{ 14, 6, 14, 10 },
			{ 14, 10, 10, 10 },
			{ 10, 10, 10, 14 },
			{ 10, 14, 5, 14 },
			{ 5, 14, 2, 10 },
			{ 2, 10, 2, 6 },
			{ 2, 6, 3, 3 },
			{ 5, 6, 5, 7 },
			{ 9, 5, 9, 6 },
			{ 11, 7, 11, 8 },
			{ 5, 10, 6, 10 },
		},
		folder = {
			{ 2, 4, 6, 4 },
			{ 6, 4, 8, 6 },
			{ 8, 6, 14, 6 },
			{ 14, 6, 14, 13 },
			{ 14, 13, 2, 13 },
			{
				2,
				13,
				2,
				4,
			},
		},
		settings = {
			{ 8, 1, 8, 4 },
			{ 8, 12, 8, 15 },
			{ 1, 8, 4, 8 },
			{ 12, 8, 15, 8 },
			{ 3, 3, 5, 5 },
			{ 11, 11, 13, 13 },
			{ 3, 13, 5, 11 },
			{ 11, 5, 13, 3 },
			{ 5, 5, 11, 5 },
			{ 11, 5, 11, 11 },
			{ 11, 11, 5, 11 },
			{ 5, 11, 5, 5 },
		},
	}
end
__modules["Core"] = function()
	-- Original Revenge utilities. All asynchronous resources belong to a Scope.
	local Core = {}
	function Core.copy(value)
		if type(value) ~= "table" then
			return value
		end
		local out = {}
		for k, v in pairs(value) do
			out[k] = Core.copy(v)
		end
		return out
	end
	function Core.equal(a, b)
		if type(a) ~= type(b) then
			return false
		end
		if type(a) ~= "table" then
			return a == b
		end
		for k, v in pairs(a) do
			if not Core.equal(v, b[k]) then
				return false
			end
		end
		for k in pairs(b) do
			if a[k] == nil then
				return false
			end
		end
		return true
	end
	function Core.call(fn, ...)
		if not fn then
			return
		end
		local ok, err = pcall(fn, ...)
		if not ok then
			warn("[Revenge callback] " .. tostring(err))
		end
	end
	function Core.signal()
		local listeners, closed = {}, false
		local signal = {}
		function signal:Connect(fn)
			assert(type(fn) == "function", "OnChanged expects a function")
			local token = { Connected = not closed }
			function token:Disconnect()
				self.Connected = false
				listeners[self] = nil
			end
			if not closed then
				listeners[token] = fn
			end
			return token
		end
		function signal:Fire(...)
			local snapshot = {}
			for token, fn in pairs(listeners) do
				table.insert(snapshot, { token, fn })
			end
			for _, item in ipairs(snapshot) do
				if item[1].Connected then
					Core.call(item[2], ...)
				end
			end
		end
		function signal:Destroy()
			closed = true
			for token in pairs(listeners) do
				token.Connected = false
			end
			table.clear(listeners)
		end
		return signal
	end
	function Core.scope()
		local self = { alive = true, items = {} }
		function self:Give(item)
			if self.alive then
				self.items[item] = true
			else
				self:Clean(item)
			end
			return item
		end
		function self:Clean(item)
			self.items[item] = nil
			pcall(function()
				if type(item) == "function" then
					item()
				elseif type(item) == "thread" then
					task.cancel(item)
				elseif typeof(item) == "RBXScriptConnection" then
					item:Disconnect()
				elseif item.Destroy then
					item:Destroy()
				elseif item.Cancel then
					item:Cancel()
				elseif item.Disconnect then
					item:Disconnect()
				end
			end)
		end
		function self:Connect(event, fn)
			return self:Give(event:Connect(function(...)
				if self.alive then
					fn(...)
				end
			end))
		end
		function self:Delay(seconds, fn)
			local thread
			thread = task.delay(seconds, function()
				self.items[thread] = nil
				if self.alive then
					fn()
				end
			end)
			return self:Give(thread)
		end
		function self:Destroy()
			if not self.alive then
				return
			end
			self.alive = false
			local items = self.items
			self.items = {}
			for item in pairs(items) do
				self:Clean(item)
			end
		end
		return self
	end
	function Core.keyName(value, allowMouse, allowNone)
		if typeof(value) == "EnumItem" then
			value = value.Name
		end
		assert(type(value) == "string", "Use a key name or Enum.KeyCode value")
		if allowNone and value == "None" then
			return value
		end
		if allowMouse and (value == "MouseButton1" or value == "MouseButton2" or value == "MouseButton3") then
			return value
		end
		local ok, item = pcall(function()
			return Enum.KeyCode[value]
		end)
		assert(ok and item ~= nil, "Unknown key: " .. value)
		return value
	end
	function Core.hex(color)
		return string.upper(color:ToHex())
	end
	function Core.color(hex)
		assert(type(hex) == "string" and hex:match("^#?%x%x%x%x%x%x$"), "Expected six-digit HEX")
		return Color3.fromHex(hex:gsub("#", ""))
	end
	function Core.finite(n)
		return type(n) == "number" and n == n and math.abs(n) < math.huge
	end
	function Core.slug(name)
		assert(
			type(name) == "string" and #name >= 1 and #name <= 64 and name:match("^[%w_%- ]+$"),
			"Use 1–64 letters, numbers, spaces, - or _"
		)
		return name
	end
	return Core
end
__modules["Theme"] = function()
	local Core = __require("Core")
	local Theme = {}
	Theme.Default = {
		Background = "101115",
		Sidebar = "0C0D11",
		Panel = "17181E",
		Surface = "1D1F27",
		Border = "292C36",
		Text = "ECEEF4",
		Secondary = "A0A5B5",
		Muted = "737A8B",
		Accent = "9A8CFF",
		Success = "79D5AA",
		Warning = "EAC584",
		Error = "F18D9A",
		Font = "Gotham",
		Scale = 1,
		Density = 38,
		Motion = 0.15,
		Transparency = 0,
		ReducedMotion = false,
		Blur = false,
	}
	Theme.Presets = {
		Violet = {},
		Ocean = { Accent = "80B9F3" },
		Mint = { Accent = "81D9BC" },
		Rose = { Accent = "E8A0C0" },
		Ember = { Accent = "F0B587" },
		Slate = { Accent = "BBC7DB", Background = "11151B", Sidebar = "0E1218", Panel = "191F28" },
	}
	function Theme.validate(patch)
		assert(type(patch) == "table", "Theme must be a table")
		local out = {}
		for key, value in pairs(patch) do
			assert(Theme.Default[key] ~= nil, "Unknown theme token: " .. tostring(key))
			local default = Theme.Default[key]
			if type(default) == "number" then
				assert(Core.finite(value), key .. " must be finite")
				local limits = {
					Scale = { 0.6, 1.8 },
					Density = { 30, 56 },
					Motion = { 0, 1 },
					Transparency = { 0, 0.6 },
				}
				assert(
					value >= limits[key][1] and value <= limits[key][2],
					"Theme " .. key .. " out of bounds"
				)
			elseif type(default) == "boolean" then
				assert(type(value) == "boolean", key .. " must be boolean")
			elseif key == "Font" then
				assert(
					value == "Gotham" or value == "SourceSans" or value == "Arial" or value == "RobotoMono",
					"Unsupported font"
				)
			else
				Core.color(value)
			end
			out[key] = value
		end
		return out
	end
	function Theme.new()
		local self = { Tokens = Core.copy(Theme.Default), Changed = Core.signal(), Bound = Core.signal() }
		function self:Set(patch)
			for key, value in pairs(Theme.validate(patch)) do
				self.Tokens[key] = value
			end
			self.Bound:Fire(self.Tokens)
			self.Changed:Fire(self.Tokens)
		end
		function self:Preset(name)
			assert(Theme.Presets[name], "Unknown theme preset")
			local tokens = Core.copy(Theme.Default)
			for key, value in pairs(Theme.Presets[name]) do
				tokens[key] = value
			end
			self:Set(tokens)
		end
		function self:Reset()
			self:Set(Theme.Default)
		end
		function self:Color(token)
			return Core.color(self.Tokens[token])
		end
		function self:Destroy()
			self.Bound:Destroy()
			self.Changed:Destroy()
		end
		return self
	end
	return Theme
end
__modules["State"] = function()
	local Core = __require("Core")
	local State = {}
	local function options(list)
		assert(type(list) == "table", "Options must be an array")
		local seen, out = {}, {}
		for _, v in ipairs(list) do
			assert(type(v) == "string" and not seen[v], "Options must be unique strings")
			seen[v] = true
			table.insert(out, v)
		end
		return out
	end
	State.options = options
	function State.validator(kind, config)
		if kind == "Toggle" or kind == "Checkbox" then
			return function(v)
				assert(type(v) == "boolean", "Expected boolean")
				return v
			end
		elseif kind == "Slider" or kind == "Range" then
			local min, max, step = config.Min or 0, config.Max or 100, config.Step or 1
			assert(Core.finite(min) and Core.finite(max) and max > min, "Max must exceed Min")
			assert(Core.finite(step) and step > 0, "Step must be positive")
			local function number(v)
				assert(Core.finite(v), "Expected finite number")
				return math.clamp(
					min + math.floor((math.clamp(v, min, max) - min) / step + 0.5) * step,
					min,
					max
				)
			end
			if kind == "Range" then
				return function(v)
					assert(type(v) == "table" and #v == 2, "Expected {low, high}")
					local a, b = number(v[1]), number(v[2])
					return { math.min(a, b), math.max(a, b) }
				end
			end
			return number
		elseif kind == "Dropdown" or kind == "Radio" or kind == "Segmented" then
			options(config.Options or {})
			return function(v)
				local list = config.Options or {}
				if config.Multi then
					assert(type(v) == "table", "Expected array selection")
					local seen = {}
					for k, item in pairs(v) do
						assert(
							type(k) == "number" and k >= 1 and k <= #v and k % 1 == 0,
							"Selection must be an array"
						)
						assert(
							type(item) == "string" and table.find(list, item),
							"Unknown option: " .. tostring(item)
						)
						seen[item] = true
					end
					local out = {}
					for _, item in ipairs(list) do
						if seen[item] then
							table.insert(out, item)
						end
					end
					return out
				end
				assert(
					type(v) == "string" and (v == "" or table.find(list, v)),
					"Unknown option: " .. tostring(v)
				)
				return v
			end
		elseif kind == "ColorPicker" then
			return function(v)
				assert(type(v) == "table", "Expected {Hex, Alpha}")
				local hex = Core.hex(Core.color(v.Hex))
				assert(Core.finite(v.Alpha) and v.Alpha >= 0 and v.Alpha <= 1, "Alpha is opacity from 0 to 1")
				return { Hex = hex, Alpha = v.Alpha }
			end
		elseif kind == "Keybind" then
			return function(v)
				assert(type(v) == "table", "Expected {Key, Mode}")
				local key = Core.keyName(v.Key, true, true)
				assert(v.Mode == "Toggle" or v.Mode == "Hold" or v.Mode == "Always", "Invalid keybind mode")
				return { Key = key, Mode = v.Mode }
			end
		elseif kind == "Textbox" then
			return function(v)
				assert(type(v) == "string", "Expected string")
				assert(#v <= (config.MaxLength or 4096), "Text is too long")
				if config.Validate then
					local ok, reason = config.Validate(v)
					assert(ok, reason or "Invalid value")
				end
				return v
			end
		end
		return function(v)
			return v
		end
	end
	function State.new(kind, config)
		local self = {
			Changed = Core.signal(),
			Validate = State.validator(kind, config),
			_busy = false,
			_dead = false,
		}
		self.value = Core.copy(self.Validate(config.Default))
		function self:GetValue()
			return Core.copy(self.value)
		end
		function self:SetValue(value, silent)
			assert(not self._dead, "Control was destroyed")
			if self._busy then
				return false
			end -- Reentrant writes never recurse.
			local normalized = self.Validate(value)
			if Core.equal(normalized, self.value) then
				return false
			end
			self.value = Core.copy(normalized)
			if self.Render then
				self.Render(self.value, silent)
			end
			if not silent then
				self._busy = true
				self.Changed:Fire(self:GetValue())
				self._busy = false
			end
			return true
		end
		function self:OnChanged(fn)
			return self.Changed:Connect(fn)
		end
		function self:Destroy()
			self._dead = true
			self.Changed:Destroy()
		end
		if config.Callback then
			self:OnChanged(config.Callback)
		end
		return self
	end
	return State
end
__modules["UI"] = function()
	local Core = __require("Core")
	local Icons = __require("Icons")
	local UI = {}
	function UI.new(window)
		local self = { Window = window, Theme = window.Theme }
		function self:Make(class, props, parent, tokens, scope)
			scope = scope or window.Scope
			local object = Instance.new(class)
			for key, value in pairs(props or {}) do
				object[key] = value
			end
			object.Parent = parent
			if object:IsA("GuiObject") then
				object.BorderSizePixel = 0
			end
			local function apply()
				if not object.Parent then
					return
				end
				for property, token in pairs(tokens or {}) do
					object[property] = self.Theme:Color(token)
				end
				if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
					object.Font = Enum.Font[self.Theme.Tokens.Font]
				end
			end
			apply()
			local subscription = self.Theme.Bound:Connect(apply)
			scope:Give(subscription)
			local destroying
			destroying = object.Destroying:Connect(function()
				subscription:Disconnect()
				scope.items[subscription] = nil
				if destroying then
					destroying:Disconnect()
					scope.items[destroying] = nil
				end
			end)
			scope:Give(destroying)
			return object
		end
		function self:Icon(parent, name, props, scope)
			local lines = Icons[name]
			if not lines then
				return nil
			end
			local icon = self:Frame(
				parent,
				props or { Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1 },
				nil,
				scope
			)
			for _, line in ipairs(lines) do
				local dx, dy = line[3] - line[1], line[4] - line[2]
				self:Frame(icon, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset((line[1] + line[3]) / 2, (line[2] + line[4]) / 2),
					Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 1.4),
					Rotation = math.deg(math.atan2(dy, dx)),
				}, "Secondary", scope)
			end
			return icon
		end
		function self:Corner(object, radius)
			self:Make("UICorner", { CornerRadius = UDim.new(0, radius or 6) }, object)
		end
		function self:Stroke(object, token)
			return self:Make(
				"UIStroke",
				{ Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
				object,
				{ Color = token or "Border" }
			)
		end
		function self:Padding(object, amount)
			return self:Make("UIPadding", {
				PaddingTop = UDim.new(0, amount),
				PaddingBottom = UDim.new(0, amount),
				PaddingLeft = UDim.new(0, amount),
				PaddingRight = UDim.new(0, amount),
			}, object)
		end
		function self:List(object, gap, horizontal)
			return self:Make("UIListLayout", {
				Padding = UDim.new(0, gap or 8),
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
			}, object)
		end
		function self:Frame(parent, props, token, scope)
			return self:Make("Frame", props or {}, parent, { BackgroundColor3 = token or "Panel" }, scope)
		end
		function self:Text(parent, text, props, token, scope)
			local p = {
				BackgroundTransparency = 1,
				Text = text or "",
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				Size = UDim2.new(1, 0, 0, 22),
			}
			for key, value in pairs(props or {}) do
				p[key] = value
			end
			return self:Make("TextLabel", p, parent, { TextColor3 = token or "Text" }, scope)
		end
		function self:Button(parent, text, callback, props, token, scope)
			scope = scope or window.Scope
			local p = {
				Text = text,
				AutoButtonColor = false,
				TextSize = 13,
				Size = UDim2.new(0, 100, 0, 30),
				Selectable = true,
			}
			for k, v in pairs(props or {}) do
				p[k] = v
			end
			local button = self:Make("TextButton", p, parent, {
				BackgroundColor3 = token or "Surface",
				TextColor3 = (token == "Accent" or token == "Error") and "Background" or "Text",
			}, scope)
			self:Corner(button, 6)
			local stroke = self:Stroke(button)
			window.ButtonActions[button] = callback
			local actionCleanup
			actionCleanup = button.Destroying:Connect(function()
				window.ButtonActions[button] = nil
				actionCleanup:Disconnect()
				scope.items[actionCleanup] = nil
			end)
			scope:Give(actionCleanup)
			scope:Connect(button.Activated, function()
				if callback then
					Core.call(callback)
				end
			end)
			scope:Connect(button.MouseEnter, function()
				stroke.Color = self.Theme:Color("Accent")
			end)
			scope:Connect(button.MouseLeave, function()
				stroke.Color = self.Theme:Color("Border")
			end)
			scope:Connect(button.SelectionGained, function()
				stroke.Color = self.Theme:Color("Accent")
			end)
			scope:Connect(button.SelectionLost, function()
				stroke.Color = self.Theme:Color("Border")
			end)
			return button
		end
		function self:Input(parent, placeholder, props, scope)
			local p = {
				Text = "",
				PlaceholderText = placeholder or "",
				ClearTextOnFocus = false,
				TextSize = 13,
				Size = UDim2.new(1, 0, 0, 32),
				TextXAlignment = Enum.TextXAlignment.Left,
				Selectable = true,
			}
			for k, v in pairs(props or {}) do
				p[k] = v
			end
			local box = self:Make(
				"TextBox",
				p,
				parent,
				{ BackgroundColor3 = "Surface", TextColor3 = "Text", PlaceholderColor3 = "Secondary" },
				scope
			)
			self:Corner(box)
			self:Padding(box, 8)
			self:Stroke(box)
			return box
		end
		function self:Scroll(parent, props, scope)
			local p = {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 3,
				ScrollingDirection = Enum.ScrollingDirection.Y,
			}
			for k, v in pairs(props or {}) do
				p[k] = v
			end
			return self:Make("ScrollingFrame", p, parent, { ScrollBarImageColor3 = "Accent" }, scope)
		end
		function self:Tween(object, props)
			local old = window.Tweens[object]
			if old then
				old:Cancel()
				window.Tweens[object] = nil
			end
			if self.Theme.Tokens.ReducedMotion or self.Theme.Tokens.Motion == 0 then
				for k, v in pairs(props) do
					object[k] = v
				end
				return
			end
			local tween =
				game:GetService("TweenService")
					:Create(object, TweenInfo.new(self.Theme.Tokens.Motion, Enum.EasingStyle.Quad), props)
			window.Tweens[object] = tween
			local connection
			connection = tween.Completed:Connect(function()
				connection:Disconnect()
				window.Scope.items[connection] = nil
				if window.Tweens[object] == tween then
					window.Tweens[object] = nil
				end
			end)
			window.Scope:Give(connection)
			tween:Play()
		end
		return self
	end
	return UI
end
__modules["Window"] = function()
	local Core = __require("Core")
	local Theme = __require("Theme")
	local UI = __require("UI")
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
		options = table.clone(options)
		options.MenuKey = Core.keyName(options.MenuKey or "Insert")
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
			{
				Position = UDim2.new(1, -28, 1, -28),
				Size = UDim2.fromOffset(26, 26),
				BackgroundTransparency = 1,
			}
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
				self.Drag
				and (input == self.Drag.input or input.UserInputType == Enum.UserInputType.MouseButton1)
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
		self.MenuKey = Core.keyName(key)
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
			{
				Position = UDim2.fromOffset(8, 10),
				Size = UDim2.fromOffset(16, 16),
				BackgroundTransparency = 1,
			},
			tab.Scope
		)
		tab.Page = self.UI:Frame(
			self.Content,
			{ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false },
			nil,
			tab.Scope
		)
		tab.Heading = self.UI:Text(
			tab.Page,
			config.Name,
			{ TextSize = 21, Size = UDim2.new(1, 0, 0, 28) },
			nil,
			tab.Scope
		)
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
			{
				Size = UDim2.new(0.5, -7, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
			},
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
				tab.Button.BackgroundColor3 =
					self.Theme:Color(self.Selected == tab and "Surface" or "Sidebar")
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
				{
					Position = UDim2.fromOffset(0, 58),
					Size = UDim2.new(1, 0, 0, 32),
					BackgroundTransparency = 1,
				}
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
							count = count + 1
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
		local frame =
			ui:Frame(self.ToastHost, { Size = UDim2.new(1, 0, 0, 110), ZIndex = 200 }, "Panel", scope)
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
end
__modules["Controls"] = function()
	local Core = __require("Core")
	local State = __require("State")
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
		window._nextOrder = window._nextOrder + 1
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
					total = total + wanted + 5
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
				used = used + item.Width + 5
			end
			for row, line in ipairs(lines) do
				local lineWidth = 0
				for _, item in ipairs(line) do
					lineWidth = lineWidth + item.Width + 5
				end
				local x = available - math.max(0, lineWidth - 5)
				for _, item in ipairs(line) do
					item.Object.Size = UDim2.fromOffset(item.Width, 28)
					item.Object.Position = UDim2.fromOffset(x, (row - 1) * 34)
					x = x + item.Width + 5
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
					Text = type(config.Confirm) == "string" and config.Confirm
						or "Continue with this action?",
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
					if
						math.abs(x - knobs[2].AbsolutePosition.X) < math.abs(x - knobs[1].AbsolutePosition.X)
					then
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
				value[i] = value[i] + delta * (c.Step or 1)
			else
				value = value + delta * (c.Step or 1)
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
				{
					Position = UDim2.fromOffset(0, 38),
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundTransparency = 1,
				},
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
			local list = ui:Scroll(
				frame,
				{ Position = UDim2.fromOffset(0, 72), Size = UDim2.new(1, 0, 1, -72) },
				scope
			)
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
			local white = ui:Frame(
				sv,
				{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1) },
				nil,
				scope
			)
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
				{
					Position = UDim2.fromOffset(0, 292),
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundTransparency = 1,
				},
				nil,
				scope
			)
			ui:List(presets, 5, true)
			local recents = ui:Frame(
				frame,
				{
					Position = UDim2.fromOffset(0, 328),
					Size = UDim2.new(1, 0, 0, 26),
					BackgroundTransparency = 1,
				},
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
					control:SetValue({
						Hex = Core.hex(Color3.fromRGB(r, g, b)),
						Alpha = control:GetValue().Alpha,
					})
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
				ipairs(
					control.Config.Presets or { "9A8CFF", "80B9F3", "81D9BC", "E8A0C0", "F0B587", "ECEEF4" }
				)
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
end
__modules["Profiles"] = function()
	local Core = __require("Core")
	local Theme = __require("Theme")
	local Profiles = {}
	Profiles.__index = Profiles
	local Http = game:GetService("HttpService")
	local function encode(v)
		return Http:JSONEncode(v)
	end
	local function decode(v)
		assert(type(v) == "string" and #v <= 1024 * 1024, "Profile JSON must be a string under 1 MiB")
		return Http:JSONDecode(v)
	end
	function Profiles.new(window, options)
		local application = Core.slug(options.Application or "Revenge")
		local project = Core.slug(options.Project or "Default")
		local self = setmetatable({
			Window = window,
			Application = application,
			Project = project,
			Memory = {},
			Changed = Core.signal(),
			Scope = Core.scope(),
			Adapter = options.Adapter,
			AutosaveName = nil,
			Applying = false,
			Pending = nil,
		}, Profiles)
		window.Scope:Give(self.Scope)
		self.Scope:Give(self.Changed)
		local capabilities = window.Capabilities or {}
		if not self.Adapter and capabilities.Filesystem then
			local fs = capabilities.Filesystem
			local root = "RevengeProfiles"
			local directory = root .. "/" .. application .. "/" .. project
			local ok, err = pcall(function()
				for _, path in ipairs({ root, root .. "/" .. application, directory }) do
					if not fs.IsFolder(path) then
						fs.MakeFolder(path)
					end
				end
			end)
			if ok then
				self.Adapter = {
					Read = function(name)
						local path = directory .. "/" .. name .. ".json"
						if fs.IsFile(path) then
							return fs.Read(path)
						end
						return nil
					end,
					Write = function(name, data)
						fs.Write(directory .. "/" .. name .. ".json", data)
					end,
					Delete = function(name)
						local path = directory .. "/" .. name .. ".json"
						if fs.IsFile(path) then
							fs.Delete(path)
						end
					end,
					List = function()
						local names = {}
						for _, path in ipairs(fs.List(directory)) do
							local name = path:gsub("\\", "/"):match("([^/]+)%.json$")
							if name and name ~= "__autoload" then
								table.insert(names, name)
							end
						end
						return names
					end,
				}
			else
				window:Notify({
					Title = "Using session profiles",
					Text = "Storage unavailable: " .. tostring(err),
					Kind = "Warning",
				})
			end
		end
		self.Persistent = self.Adapter ~= nil
		function self:Read(name)
			Core.slug(name)
			if self.Adapter then
				return self.Adapter.Read(name)
			end
			return self.Memory[name]
		end
		function self:Write(name, data)
			Core.slug(name)
			if self.Adapter then
				self.Adapter.Write(name, data)
			else
				self.Memory[name] = data
			end
		end
		function self:List()
			local out = self.Adapter and self.Adapter.List() or {}
			if not self.Adapter then
				for name in pairs(self.Memory) do
					if name ~= "__autoload" then
						table.insert(out, name)
					end
				end
			end
			local valid, seen = {}, {}
			for _, name in ipairs(out) do
				if pcall(Core.slug, name) and name ~= "__autoload" and not seen[name] then
					seen[name] = true
					table.insert(valid, name)
				end
			end
			table.sort(valid)
			return valid
		end
		function self:Snapshot()
			local values = {}
			for id, control in pairs(window.Controls) do
				if
					control.Persistent
					and control.Kind ~= "Button"
					and control.Kind ~= "Label"
					and control.Kind ~= "Divider"
				then
					values[id] = { Kind = control.Kind, Value = control:GetValue() }
				end
			end
			return {
				Version = 1,
				Application = self.Application,
				Project = self.Project,
				Values = values,
				Theme = Core.copy(window.Theme.Tokens),
			}
		end
		function self:Export()
			return encode(self:Snapshot())
		end
		function self:Validate(data)
			assert(
				type(data) == "table" and data.Version == 1,
				"Unsupported profile schema (expected Version 1)"
			)
			assert(
				data.Application == self.Application and data.Project == self.Project,
				"Profile belongs to a different application/project"
			)
			assert(type(data.Values) == "table", "Profile Values must be an object")
			local tokens = Theme.validate(data.Theme or {})
			local changes, issues = {}, {}
			for id, saved in pairs(data.Values) do
				assert(
					type(id) == "string" and type(saved) == "table" and type(saved.Kind) == "string",
					"Invalid control record"
				)
				local control = window.Controls[id]
				if not control or not control.Persistent then
					table.insert(issues, "Skipped obsolete Id: " .. id)
				else
					assert(saved.Kind == control.Kind, "Type changed for " .. id)
					local value = saved.Value
					if
						control.Kind == "Dropdown"
						or control.Kind == "Radio"
						or control.Kind == "Segmented"
					then
						local list = control.Config.Options or {}
						if control.Config.Multi then
							assert(type(value) == "table", "Invalid multi-selection for " .. id)
							local filtered = {}
							for _, option in ipairs(value) do
								if table.find(list, option) then
									table.insert(filtered, option)
								else
									table.insert(
										issues,
										"Removed option " .. tostring(option) .. " from " .. id
									)
								end
							end
							value = filtered
						elseif type(value) == "string" and value ~= "" and not table.find(list, value) then
							value = ""
							table.insert(issues, "Cleared removed option for " .. id)
						end
					end
					local ok, normalized = pcall(control.Validate, value)
					assert(ok, "Invalid value for " .. id .. ": " .. tostring(normalized))
					table.insert(changes, { Control = control, Value = normalized })
				end
			end
			table.sort(changes, function(a, b)
				return a.Control.Id < b.Control.Id
			end)
			return changes, tokens, issues
		end
		function self:Import(json, silent)
			local changes, tokens, issues = self:Validate(decode(json))
			self.Applying = true
			local changed, activations = {}, {}
			-- Apply all values silently first so callbacks observe the complete new state.
			for _, change in ipairs(changes) do
				local before = change.Control.Active
				if change.Control:SetValue(change.Value, true) then
					table.insert(changed, change.Control)
					if before ~= nil and before ~= change.Control.Active then
						activations[change.Control] = change.Control.Active
					end
				end
			end
			window.Theme:Set(tokens)
			if not silent then
				for _, control in ipairs(changed) do
					control._busy = true
					control.Changed:Fire(control:GetValue())
					if activations[control] ~= nil then
						control.Activated:Fire(activations[control])
						Core.call(control.Config.OnActivated, activations[control])
					end
					control._busy = false
				end
			end
			self.Applying = false
			window.Changed:Fire()
			self.Changed:Fire("import")
			return issues
		end
		function self:Save(name, overwrite)
			Core.slug(name)
			assert(name ~= "__autoload", "Reserved profile name")
			assert(
				overwrite or self:Read(name) == nil,
				"Profile exists; pass overwrite=true after confirmation"
			)
			self:Write(name, self:Export())
			self.Changed:Fire("save", name)
			return name
		end
		function self:Load(name, silent)
			local json = self:Read(name)
			assert(json, "Profile not found: " .. name)
			return self:Import(json, silent)
		end
		function self:Delete(name)
			Core.slug(name)
			assert(name ~= "__autoload", "Reserved profile name")
			assert(self:Read(name), "Profile not found: " .. name)
			if self.Adapter then
				self.Adapter.Delete(name)
			else
				self.Memory[name] = nil
			end
			if self.AutosaveName == name then
				self:SetAutosave(nil)
			end
			local ok, autoload = pcall(function()
				local raw = self:Read("__autoload")
				return raw and decode(raw).Name
			end)
			if ok and autoload == name then
				self:SetAutoload(nil)
			end
			self.Changed:Fire("delete", name)
		end
		function self:Rename(oldName, newName)
			Core.slug(oldName)
			Core.slug(newName)
			assert(newName ~= "__autoload", "Reserved profile name")
			assert(not self:Read(newName), "Destination profile exists")
			local json = self:Read(oldName)
			assert(json, "Profile not found")
			self:Validate(decode(json))
			self:Write(newName, json)
			local wasAutosave = self.AutosaveName == oldName
			local raw = self:Read("__autoload")
			local wasAutoload = raw and decode(raw).Name == oldName
			self:Delete(oldName)
			if wasAutosave then
				self:SetAutosave(newName)
			end
			if wasAutoload then
				self:SetAutoload(newName)
			end
			self.Changed:Fire("rename", newName)
		end
		function self:SetAutoload(name)
			if name then
				Core.slug(name)
				assert(self:Read(name), "Save the profile before enabling autoload")
			end
			self:Write("__autoload", encode({ Name = name or false }))
		end
		function self:Autoload(silent)
			local raw = self:Read("__autoload")
			if not raw then
				return false
			end
			local metadata = decode(raw)
			if metadata.Name == false then
				return false
			end
			Core.slug(metadata.Name)
			self:Load(metadata.Name, silent)
			return true
		end
		function self:SetAutosave(name)
			if name then
				Core.slug(name)
				assert(name ~= "__autoload", "Reserved profile name")
			end
			self.AutosaveName = name
			if self.Pending then
				self.Scope:Clean(self.Pending)
				self.Pending = nil
			end
		end
		function self:ScheduleSave()
			if self.Applying or not self.AutosaveName then
				return
			end
			if self.Pending then
				self.Scope:Clean(self.Pending)
			end
			self.Pending = self.Scope:Delay(options.Debounce or 0.75, function()
				self.Pending = nil
				local ok, err = pcall(function()
					self:Save(self.AutosaveName, true)
				end)
				if not ok then
					window:Notify({ Title = "Autosave failed", Text = tostring(err), Kind = "Error" })
					self:SetAutosave(nil)
				end
			end)
		end
		function self:BindControls()
			if self.ControlScope then
				self.ControlScope:Destroy()
				self.Scope.items[self.ControlScope] = nil
			end
			self.ControlScope = Core.scope()
			self.Scope:Give(self.ControlScope)
			for _, control in pairs(window.Controls) do
				if control.Persistent then
					self.ControlScope:Give(control:OnChanged(function()
						self:ScheduleSave()
					end))
				end
			end
		end
		function self:Destroy()
			self.Scope:Destroy()
			window.Scope.items[self.Scope] = nil
		end
		self.Scope:Give(window.Theme.Changed:Connect(function()
			self:ScheduleSave()
		end))
		self:BindControls()
		return self
	end
	function Profiles:BuildPanel(tab)
		local section = tab:CreateSection({ Name = "Configuration profiles" })
		local window = self.Window
		local selected = section:AddDropdown({ Label = "Saved profiles", Options = self:List() })
		local name = section:AddTextbox({
			Label = "Profile name",
			Default = "My profile",
			Validate = function(v)
				return pcall(Core.slug, v), "Use letters, numbers, spaces, - or _"
			end,
		})
		local rename = section:AddTextbox({ Label = "Rename to", Default = "Renamed profile" })
		local function run(fn)
			local ok, err = pcall(fn)
			if ok then
				selected:SetOptions(self:List())
				window:Notify({
					Title = "Profiles updated",
					Text = self.Persistent and "Saved to storage." or "Stored for this session.",
					Kind = "Success",
				})
			else
				window:Notify({ Title = "Profile operation failed", Text = tostring(err), Kind = "Error" })
			end
		end
		section:AddButton({
			Label = "Save current settings",
			Text = "Save",
			OnClick = function()
				local target = name:GetValue()
				local ok, existing = pcall(function()
					return self:Read(target)
				end)
				if not ok then
					run(function()
						error(existing)
					end)
					return
				end
				if existing then
					window:Confirm({
						Title = "Overwrite profile?",
						Text = target,
						OnConfirm = function()
							run(function()
								self:Save(target, true)
							end)
						end,
					})
				else
					run(function()
						self:Save(target)
					end)
				end
			end,
		})
		section:AddButton({
			Label = "Apply selected profile",
			Text = "Load",
			OnClick = function()
				run(function()
					self:Load(selected:GetValue())
				end)
			end,
		})
		section:AddButton({
			Label = "Rename selected profile",
			Text = "Rename",
			OnClick = function()
				run(function()
					self:Rename(selected:GetValue(), rename:GetValue())
				end)
			end,
		})
		section:AddButton({
			Label = "Delete selected profile",
			Text = "Delete",
			Style = "Destructive",
			OnClick = function()
				local target = selected:GetValue()
				window:Confirm({
					Title = "Delete profile?",
					Text = target,
					Destructive = true,
					OnConfirm = function()
						run(function()
							self:Delete(target)
						end)
					end,
				})
			end,
		})
		section:AddToggle({
			Label = "Autosave to profile name",
			Callback = function(v)
				run(function()
					self:SetAutosave(v and name:GetValue() or nil)
				end)
			end,
		})
		section:AddToggle({
			Label = "Autoload selected profile",
			Callback = function(v)
				run(function()
					self:SetAutoload(v and selected:GetValue() or nil)
				end)
			end,
		})
		local transfer = tab:CreateSection({ Name = "Import / export", Column = "Right" })
		transfer:AddParagraph({
			Label = self.Persistent and "Persistent storage connected" or "Session storage",
			Text = "JSON includes versioned control values and theme. Import validates the entire profile before applying it.",
		})
		local json =
			transfer:AddTextbox({ Label = "Profile JSON", Multiline = true, MaxLength = 1024 * 1024 })
		transfer:AddButton({
			Label = "Export current settings",
			Text = "Export",
			OnClick = function()
				json:SetValue(self:Export())
			end,
		})
		transfer:AddButton({
			Label = "Import JSON",
			Text = "Import",
			OnClick = function()
				run(function()
					self:Import(json:GetValue())
				end)
			end,
		})
		return section
	end
	return Profiles
end
__modules["init"] = function()
	local Window = __require("Window")
	local Controls = __require("Controls")
	local Core = __require("Core")
	local Theme = __require("Theme")
	local Profiles = __require("Profiles")
	Controls.install(Window.Section)
	local Revenge = { Version = "0.1.1", Themes = Core.copy(Theme.Presets) }
	-- Optional environment facilities are accessed only after capability detection.
	local function capabilities(overrides)
		local result = { Clipboard = nil, Filesystem = nil }
		if type(setclipboard) == "function" then
			result.Clipboard = setclipboard
		end
		if
			type(readfile) == "function"
			and type(writefile) == "function"
			and type(isfile) == "function"
			and type(isfolder) == "function"
			and type(makefolder) == "function"
			and type(listfiles) == "function"
			and type(delfile) == "function"
		then
			result.Filesystem = {
				Read = readfile,
				Write = writefile,
				IsFile = isfile,
				IsFolder = isfolder,
				MakeFolder = makefolder,
				List = listfiles,
				Delete = delfile,
			}
		end
		for key, value in pairs(overrides or {}) do
			result[key] = value
		end
		return result
	end
	function Revenge:CreateWindow(options)
		options = options or {}
		local window = Window.new(options, Controls, Profiles)
		window.Capabilities = capabilities(options.Capabilities)
		return window
	end
	function Revenge:BuildAppearance(tab)
		local window = tab.Window
		local section = tab:CreateSection({ Name = "Design system" })
		local names = {}
		for name in pairs(Theme.Presets) do
			table.insert(names, name)
		end
		table.sort(names)
		section:AddDropdown({
			Label = "Theme preset",
			Options = names,
			Default = "Violet",
			Callback = function(value)
				if value ~= "" then
					window.Theme:Preset(value)
				end
			end,
		})
		local function color(token, label)
			return section:AddColorPicker({
				Label = label or token,
				Default = { Hex = window.Theme.Tokens[token], Alpha = 1 },
				Callback = function(value)
					window.Theme:Set({ [token] = value.Hex })
				end,
			})
		end
		local colors = {}
		for _, token in ipairs({
			"Accent",
			"Background",
			"Sidebar",
			"Panel",
			"Surface",
			"Border",
			"Text",
			"Secondary",
			"Muted",
			"Success",
			"Warning",
			"Error",
		}) do
			colors[token] = color(token)
		end
		local settings = tab:CreateSection({ Name = "Comfort & motion", Column = "Right" })
		local scale = settings:AddSlider({
			Label = "Interface scale",
			Min = 0.6,
			Max = 1.8,
			Step = 0.05,
			Default = window.Theme.Tokens.Scale,
			Callback = function(v)
				window.Theme:Set({ Scale = v })
			end,
		})
		local density = settings:AddSlider({
			Label = "Row density",
			Min = 30,
			Max = 56,
			Default = window.Theme.Tokens.Density,
			Callback = function(v)
				window.Theme:Set({ Density = v })
			end,
		})
		local motion = settings:AddSlider({
			Label = "Animation duration",
			Min = 0,
			Max = 1,
			Step = 0.01,
			Default = window.Theme.Tokens.Motion,
			Unit = "s",
			Callback = function(v)
				window.Theme:Set({ Motion = v })
			end,
		})
		local transparency = settings:AddSlider({
			Label = "Window transparency",
			Min = 0,
			Max = 0.6,
			Step = 0.05,
			Default = window.Theme.Tokens.Transparency,
			Callback = function(v)
				window.Theme:Set({ Transparency = v })
			end,
		})
		local reduce = settings:AddToggle({
			Label = "Reduced motion",
			Default = window.Theme.Tokens.ReducedMotion,
			Callback = function(v)
				window.Theme:Set({ ReducedMotion = v })
			end,
		})
		local blur = settings:AddToggle({
			Label = "Background blur",
			Default = window.Theme.Tokens.Blur,
			Callback = function(v)
				window.Theme:Set({ Blur = v })
			end,
		})
		local font = settings:AddDropdown({
			Label = "Font",
			Options = { "Gotham", "SourceSans", "Arial", "RobotoMono" },
			Default = window.Theme.Tokens.Font,
			Callback = function(v)
				if v ~= "" then
					window.Theme:Set({ Font = v })
				end
			end,
		})
		settings:AddButton({
			Label = "Restore default theme",
			Text = "Reset",
			Confirm = "Reset all theme tokens?",
			OnClick = function()
				window.Theme:Reset()
			end,
		})
		window.Scope:Give(window.Theme.Changed:Connect(function(tokens)
			for token, control in pairs(colors) do
				control:SetValue({ Hex = tokens[token], Alpha = 1 }, true)
			end
			for token, control in pairs({
				Scale = scale,
				Density = density,
				Motion = motion,
				Transparency = transparency,
				ReducedMotion = reduce,
				Blur = blur,
				Font = font,
			}) do
				control:SetValue(tokens[token], true)
			end
		end))
		return section
	end
	return Revenge
end
return __require("init")
