--!nonstrict
local Core = require(script.Parent.Core)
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
			return math.clamp(min + math.floor((math.clamp(v, min, max) - min) / step + 0.5) * step, min, max)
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
			assert(type(v) == "table" and type(v.Key) == "string", "Expected {Key, Mode}")
			assert(v.Mode == "Toggle" or v.Mode == "Hold" or v.Mode == "Always", "Invalid keybind mode")
			assert(
				v.Key == "None"
					or Enum.KeyCode[v.Key]
					or v.Key == "MouseButton1"
					or v.Key == "MouseButton2"
					or v.Key == "MouseButton3",
				"Unsupported binding"
			)
			return { Key = v.Key, Mode = v.Mode }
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
	local self =
		{ Changed = Core.signal(), Validate = State.validator(kind, config), _busy = false, _dead = false }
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
