return function(window, section)
	local control = section:AddToggle({ Label = "Preview", Default = true })
	control:AttachSettings(function(frame, scope)
		local ui = window.UI
		ui:Text(frame, "Preview details", { TextSize = 17 }, nil, scope)
		ui:Text(frame, "Every helper accepts the popup scope for cleanup.", {
			Position = UDim2.fromOffset(0, 32),
			Size = UDim2.new(1, 0, 0, 60),
			TextWrapped = true,
		}, "Secondary", scope)
		ui:Button(frame, "Disable preview", function()
			control:SetValue(false)
			window:ClosePopup()
		end, { Position = UDim2.fromOffset(0, 104), Size = UDim2.new(1, 0, 0, 32) }, nil, scope)
	end)
	return control
end
