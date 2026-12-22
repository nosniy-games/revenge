--!strict
local Types = require("../src/Types")
local function consumer(library: Types.Library)
	local window = library:CreateWindow({ Title = "Typed example", Theme = { Scale = 1, Accent = "9A8CFF" } })
	local tab = window:CreateTab({ Name = "Home", Icon = "home" })
	local section = tab:CreateSection({ Name = "Controls" })
	local toggle = section:AddToggle({
		Id = "enabled",
		Label = "Enabled",
		Default = false,
		Callback = function(value: boolean)
			print(value)
		end,
	})
	local subscription = toggle:OnChanged(function(value: boolean)
		print(value)
	end)
	toggle:SetValue(true, true)
	subscription:Disconnect()
	local profiles = window:CreateProfiles({ Application = "Typed", Project = "Example" })
	local json: string = profiles:Export()
	local issues: { string } = profiles:Import(json, true)
	return window, issues
end
return consumer
