-- Headless Roblox API model for integration logic, NOT a rendering engine.
local Mock = {}
function Mock.install(env)
	local function event()
		local e = { listeners = {} }
		function e:Connect(fn)
			local c = { Connected = true, _mockType = "RBXScriptConnection" }
			function c:Disconnect()
				self.Connected = false
				e.listeners[self] = nil
			end
			e.listeners[c] = fn
			return c
		end
		function e:Fire(...)
			local list = {}
			for c, fn in pairs(self.listeners) do
				table.insert(list, { c, fn })
			end
			for _, pair in ipairs(list) do
				if pair[1].Connected then
					pair[2](...)
				end
			end
		end
		return e
	end
	local enumGroups = {}
	env.Enum = setmetatable({}, {
		__index = function(_, group)
			if not enumGroups[group] then
				enumGroups[group] = setmetatable({}, {
					__index = function(t, name)
						if group == "KeyCode" and name == "DefinitelyNotAKey" then
							return nil
						end
						local value = { Name = name, _mockType = "EnumItem" }
						rawset(t, name, value)
						return value
					end,
				})
			end
			return enumGroups[group]
		end,
	})
	env.typeof = function(v)
		return type(v) == "table" and v._mockType or type(v)
	end
	local vectorMt = {}
	vectorMt.__add = function(a, b)
		return setmetatable({ X = a.X + b.X, Y = a.Y + b.Y }, vectorMt)
	end
	vectorMt.__sub = function(a, b)
		return setmetatable({ X = a.X - b.X, Y = a.Y - b.Y }, vectorMt)
	end
	env.Vector2 = {
		new = function(x, y)
			return setmetatable({ X = x, Y = y }, vectorMt)
		end,
	}
	env.Vector2.zero = env.Vector2.new(0, 0)
	env.UDim = {
		new = function(s, o)
			return { Scale = s, Offset = o }
		end,
	}
	env.UDim2 = {
		new = function(xs, xo, ys, yo)
			return { X = env.UDim.new(xs or 0, xo or 0), Y = env.UDim.new(ys or 0, yo or 0) }
		end,
	}
	function env.UDim2.fromOffset(x, y)
		return env.UDim2.new(0, x, 0, y)
	end
	function env.UDim2.fromScale(x, y)
		return env.UDim2.new(x, 0, y, 0)
	end
	local colorMt = {}
	function colorMt:ToHex()
		return string.format(
			"%02x%02x%02x",
			math.floor(self.R * 255 + 0.5),
			math.floor(self.G * 255 + 0.5),
			math.floor(self.B * 255 + 0.5)
		)
	end
	function colorMt:ToHSV()
		local r, g, b = self.R, self.G, self.B
		local max, min = math.max(r, g, b), math.min(r, g, b)
		local d = max - min
		local h = 0
		if d > 0 then
			if max == r then
				h = ((g - b) / d) % 6
			elseif max == g then
				h = (b - r) / d + 2
			else
				h = (r - g) / d + 4
			end
			h /= 6
		end
		return h, max == 0 and 0 or d / max, max
	end
	colorMt.__index = colorMt
	env.Color3 = {
		new = function(r, g, b)
			return setmetatable({ R = r, G = g, B = b, _mockType = "Color3" }, colorMt)
		end,
	}
	function env.Color3.fromRGB(r, g, b)
		return env.Color3.new(r / 255, g / 255, b / 255)
	end
	function env.Color3.fromHex(s)
		s = s:gsub("#", "")
		return env.Color3.fromRGB(
			tonumber(s:sub(1, 2), 16),
			tonumber(s:sub(3, 4), 16),
			tonumber(s:sub(5, 6), 16)
		)
	end
	function env.Color3.fromHSV(h, s, v)
		local c = v * s
		local x = c * (1 - math.abs((h * 6) % 2 - 1))
		local m = v - c
		local r, g, b = 0, 0, 0
		local sector = math.floor(h * 6) % 6
		if sector == 0 then
			r, g = c, x
		elseif sector == 1 then
			r, g = x, c
		elseif sector == 2 then
			g, b = c, x
		elseif sector == 3 then
			g, b = x, c
		elseif sector == 4 then
			r, b = x, c
		else
			r, b = c, x
		end
		return env.Color3.new(r + m, g + m, b + m)
	end
	for _, name in ipairs({
		"TweenInfo",
		"NumberSequence",
		"NumberSequenceKeypoint",
		"ColorSequence",
		"ColorSequenceKeypoint",
	}) do
		env[name] = {
			new = function(...)
				return { ... }
			end,
		}
	end
	local queue = {}
	env.task = {}
	function env.task.delay(_, fn)
		local t = coroutine.create(fn)
		queue[t] = true
		return t
	end
	function env.task.cancel(t)
		queue[t] = nil
	end
	function env.task.defer(fn)
		fn()
	end
	function env.task.spawn(fn)
		fn()
	end
	function Mock.flush()
		local q = queue
		queue = {}
		for t in pairs(q) do
			local ok, e = coroutine.resume(t)
			assert(ok, e)
		end
	end
	function Mock.pending()
		local n = 0
		for _ in pairs(queue) do
			n += 1
		end
		return n
	end
	local objects = {}
	local eventNames = {
		Activated = true,
		MouseEnter = true,
		MouseLeave = true,
		SelectionGained = true,
		SelectionLost = true,
		InputBegan = true,
		FocusLost = true,
		Destroying = true,
		InputChanged = true,
		InputEnded = true,
	}
	local methods = {}
	function methods:IsA(class)
		if class == "GuiObject" then
			return self.ClassName == "Frame"
				or self.ClassName == "ScrollingFrame"
				or self.ClassName == "ImageLabel"
				or self.ClassName == "TextLabel"
				or self.ClassName == "TextButton"
				or self.ClassName == "TextBox"
		end
		return self.ClassName == class
	end
	function methods:GetChildren()
		return table.clone(self._children)
	end
	function methods:GetDescendants()
		local out = {}
		local function visit(o)
			for _, child in ipairs(o:GetChildren()) do
				table.insert(out, child)
				visit(child)
			end
		end
		visit(self)
		return out
	end
	function methods:ReleaseFocus()
		Mock.focus = nil
		self.FocusLost:Fire(false)
	end
	function methods:GetPropertyChangedSignal(name)
		if not self._signals[name] then
			self._signals[name] = event()
		end
		return self._signals[name]
	end
	function methods:Destroy()
		if self._destroyed then
			return
		end
		self.Destroying:Fire()
		self._destroyed = true
		for _, child in ipairs(self:GetChildren()) do
			child:Destroy()
		end
		self.Parent = nil
		for _, e in pairs(self._events) do
			for c in pairs(e.listeners) do
				c:Disconnect()
			end
		end
		for _, e in pairs(self._signals) do
			for c in pairs(e.listeners) do
				c:Disconnect()
			end
		end
	end
	function methods:CaptureFocus()
		Mock.focus = self
	end
	local mt = {}
	mt.__index = function(self, key)
		if methods[key] then
			return methods[key]
		end
		if key == "AbsoluteSize" then
			if self.ClassName == "ScreenGui" then
				return env.Vector2.new(1280, 800)
			end
			local size = self._props.Size or env.UDim2.fromOffset(100, 30)
			local parent = self.Parent
			local p = parent and parent.AbsoluteSize or env.Vector2.new(1280, 800)
			return env.Vector2.new(size.X.Scale * p.X + size.X.Offset, size.Y.Scale * p.Y + size.Y.Offset)
		elseif key == "AbsolutePosition" then
			local pos = self._props.Position or env.UDim2.new()
			return env.Vector2.new(pos.X.Offset + 80, pos.Y.Offset + 80)
		elseif key == "TextBounds" then
			return env.Vector2.new(math.min(100, #(self.Text or "") * 7), 16)
		elseif eventNames[key] then
			if not self._events[key] then
				self._events[key] = event()
			end
			return self._events[key]
		end
		return self._props[key]
	end
	mt.__newindex = function(self, key, value)
		local old = self._props[key]
		if old == value then
			return
		end
		if key == "Parent" then
			if old then
				local i = table.find(old._children, self)
				if i then
					table.remove(old._children, i)
				end
			end
			if value then
				table.insert(value._children, self)
			end
		end
		self._props[key] = value
		if self._signals[key] then
			self._signals[key]:Fire()
		end
	end
	env.Instance = {
		new = function(class)
			local o = setmetatable({
				_props = {
					ClassName = class,
					Name = class,
					Visible = true,
					Rotation = 0,
					Text = "",
					CanvasPosition = env.Vector2.zero,
					Position = env.UDim2.new(),
					Size = env.UDim2.fromOffset(100, 30),
				},
				_children = {},
				_events = {},
				_signals = {},
			}, mt)
			table.insert(objects, o)
			return o
		end,
	}
	local http = {}
	-- A minimal real JSON codec for profile protocol tests.
	local function escape(s)
		return '"'
			.. s:gsub('[%z\1-\31\\"]', function(c)
				return string.format("\\u%04x", string.byte(c))
			end)
			.. '"'
	end
	local function encode(value)
		if value == nil then
			return "null"
		end
		local t = type(value)
		if t == "boolean" or t == "number" then
			return tostring(value)
		end
		if t == "string" then
			return escape(value)
		end
		assert(t == "table", "Not JSON")
		local out = {}
		local n = 0
		local array = true
		for k in pairs(value) do
			n += 1
			if type(k) ~= "number" then
				array = false
			end
		end
		if array and n > 0 then
			for _, v in ipairs(value) do
				table.insert(out, encode(v))
			end
			return "[" .. table.concat(out, ",") .. "]"
		end
		for k, v in pairs(value) do
			table.insert(out, escape(tostring(k)) .. ":" .. encode(v))
		end
		table.sort(out)
		return "{" .. table.concat(out, ",") .. "}"
	end
	local function decode(text)
		local i = 1
		local parse
		local function ws()
			while text:sub(i, i):match("%s") do
				i += 1
			end
		end
		local function str()
			assert(text:sub(i, i) == '"')
			i += 1
			local out = ""
			while i <= #text do
				local c = text:sub(i, i)
				i += 1
				if c == '"' then
					return out
				end
				if c == "\\" then
					local e = text:sub(i, i)
					i += 1
					if e == "u" then
						local n = tonumber(text:sub(i, i + 3), 16)
						assert(n)
						out ..= utf8.char(n)
						i += 4
					else
						local escapes = {
							n = "\n",
							r = "\r",
							t = "\t",
							b = "\b",
							f = "\f",
							["\\"] = "\\",
							["/"] = "/",
							['"'] = '"',
						}
						assert(escapes[e])
						out ..= escapes[e]
					end
				else
					out ..= c
				end
			end
			error("Unclosed string")
		end
		parse = function()
			ws()
			local c = text:sub(i, i)
			if c == '"' then
				return str()
			end
			if c == "{" or c == "[" then
				i += 1
				ws()
				local out = {}
				local close = c == "{" and "}" or "]"
				if text:sub(i, i) == close then
					i += 1
					return out
				end
				while true do
					if c == "{" then
						ws()
						local key = str()
						ws()
						assert(text:sub(i, i) == ":")
						i += 1
						out[key] = parse()
					else
						table.insert(out, parse())
					end
					ws()
					local nextChar = text:sub(i, i)
					i += 1
					if nextChar == close then
						return out
					end
					assert(nextChar == ",", "Invalid JSON separator")
				end
			end
			for word, value in pairs({ ["true"] = true, ["false"] = false }) do
				if text:sub(i, i + #word - 1) == word then
					i += #word
					return value
				end
			end
			if text:sub(i, i + 3) == "null" then
				i += 4
				return nil
			end
			local number = text:sub(i):match("^%-?%d+%.?%d*[eE]?[%+%-]?%d*")
			assert(number and #number > 0, "Invalid JSON value")
			i += #number
			return assert(tonumber(number))
		end
		local result = parse()
		ws()
		assert(i > #text, "Trailing JSON")
		return result
	end
	function http:JSONEncode(value)
		return encode(value)
	end
	function http:JSONDecode(value)
		return decode(value)
	end
	Mock.Http = http
	local uis = { InputBegan = event(), InputEnded = event(), InputChanged = event() }
	function uis:IsKeyDown()
		return false
	end
	function uis:GetFocusedTextBox()
		return Mock.focus
	end
	local tween = {}
	function tween:Create(object, _, props)
		local t = { Completed = event() }
		function t:Play()
			for k, v in pairs(props) do
				object[k] = v
			end
			self.Completed:Fire()
		end
		function t:Cancel()
			self.Completed:Fire()
		end
		return t
	end
	local playerGui = env.Instance.new("PlayerGui")
	local player = {}
	function player:WaitForChild()
		return playerGui
	end
	local services = {
		HttpService = http,
		UserInputService = uis,
		GuiService = {},
		TweenService = tween,
		Lighting = env.Instance.new("Lighting"),
		Players = { LocalPlayer = player },
	}
	env.game = {
		GetService = function(_, name)
			return assert(services[name], name)
		end,
	}
	env.warn = function(...)
		print("WARN", ...)
	end
	Mock.Services = services
	Mock.Env = env
	Mock.Objects = objects
	Mock.Event = event
	return Mock
end
return Mock
