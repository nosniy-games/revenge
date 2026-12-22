--!nonstrict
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
