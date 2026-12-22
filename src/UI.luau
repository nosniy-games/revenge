--!nonstrict
local Core = require(script.Parent.Core)
local Icons = require(script.Parent.Icons)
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
		local tween = game:GetService("TweenService")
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
