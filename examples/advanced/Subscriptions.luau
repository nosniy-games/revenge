return function(section)
	local toggle = section:AddToggle({ Id = "advanced.enabled", Label = "Enabled" })
	local subscription = toggle:OnChanged(function(value)
		print("Changed:", value)
	end)
	toggle:SetValue(true) -- notifies once
	toggle:SetValue(false, true) -- silent, still renders
	subscription:Disconnect()
	return toggle
end
