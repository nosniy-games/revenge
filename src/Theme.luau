--!nonstrict
local Core = require(script.Parent.Core)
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
			local limits =
				{ Scale = { 0.6, 1.8 }, Density = { 30, 56 }, Motion = { 0, 1 }, Transparency = { 0, 0.6 } }
			assert(value >= limits[key][1] and value <= limits[key][2], "Theme " .. key .. " out of bounds")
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
