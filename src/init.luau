--!nonstrict
local Window = require(script.Window)
local Controls = require(script.Controls)
local Core = require(script.Core)
local Theme = require(script.Theme)
local Profiles = require(script.Profiles)
Controls.install(Window.Section)
local Revenge = { Version = "0.1.0", Themes = Core.copy(Theme.Presets) }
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
