-- ModuleScript: require(Revenge.Examples.Quickstart)(Revenge)
return function(Revenge, parent)
	local window = Revenge:CreateWindow({
		Title = "Revenge",
		Parent = parent,
		Footer = "REVENGE  /  Quickstart     •     Insert to toggle",
	})
	local tab = window:CreateTab({
		Name = "Overview",
		Icon = "home",
		Description = "A considered foundation for your next interface.",
	})
	local section = tab:CreateSection({ Name = "Your first controls" })
	local label = section:AddLabel({ Label = "Preview is ready" })
	section:AddToggle({
		Id = "preview.enabled",
		Label = "Enable preview",
		Default = true,
		Callback = function(value)
			label:SetLabel(value and "Preview enabled" or "Preview paused")
		end,
	})
	section:AddSlider({
		Id = "preview.size",
		Label = "Preview size",
		Min = 20,
		Max = 100,
		Default = 64,
		Unit = "%",
		Callback = function(value)
			window:SetStatus("Preview size: " .. value .. "%")
		end,
	})
	section:AddButton({
		Label = "Say hello",
		Text = "Notify",
		Style = "Accent",
		OnClick = function()
			window:Notify({
				Title = "Hello from Revenge",
				Text = "Your interface is ready to make your own.",
				Kind = "Success",
			})
		end,
	})
	return window
end
