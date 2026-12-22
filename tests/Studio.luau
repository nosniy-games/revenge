-- Client runtime smoke/integration checks. Run in Studio Play with a LocalScript:
-- require(Revenge.Examples.RuntimeTests)(require(Revenge))
return function(Revenge, parent)
	local count = 0
	local function check(value, message)
		assert(value, message)
		count += 1
	end
	local window = Revenge:CreateWindow({ Parent = parent, Theme = { ReducedMotion = true } })
	local tab = window:CreateTab({ Name = "Runtime tests" })
	local section = tab:CreateSection({ Name = "State and lifecycle" })
	local calls = 0
	local toggle = section:AddToggle({
		Id = "false",
		Label = "Boolean",
		Default = false,
		Callback = function()
			calls += 1
		end,
	})
	check(calls == 0, "construction fired callback")
	toggle:SetValue(true)
	toggle:SetValue(true)
	check(calls == 1, "duplicate callback")
	toggle:SetValue(false, true)
	check(calls == 1 and toggle:GetValue() == false, "silent false")
	local slider = section:AddSlider({ Id = "zero", Label = "Number", Min = 0, Max = 10, Default = 0 })
	local text = section:AddTextbox({ Id = "empty", Label = "Text", Default = "" })
	local drop = section:AddDropdown({
		Id = "selection",
		Label = "Options",
		Options = { "A", "B" },
		Multi = true,
		Default = {},
	})
	local color =
		section:AddColorPicker({ Id = "color", Label = "Color", Default = { Hex = "9A8CFF", Alpha = 0.25 } })
	local bind = section:AddKeybind({ Id = "bind", Label = "Key", Default = { Key = "P", Mode = "Hold" } })
	local profiles = window:CreateProfiles({ Application = "Tests", Project = "Runtime" })
	local json = profiles:Export()
	toggle:SetValue(true, true)
	slider:SetValue(8, true)
	text:SetValue("changed", true)
	drop:SetValue({ "A" }, true)
	color:SetValue({ Hex = "FFFFFF", Alpha = 1 }, true)
	bind:SetValue({ Key = "Q", Mode = "Always" }, true)
	profiles:Import(json, true)
	check(toggle:GetValue() == false, "false lost")
	check(slider:GetValue() == 0, "zero lost")
	check(text:GetValue() == "", "empty string lost")
	check(#drop:GetValue() == 0, "empty selection lost")
	check(color:GetValue().Alpha == 0.25, "alpha lost")
	check(bind:GetValue().Mode == "Hold", "mode lost")
	check(not pcall(function()
		profiles:Import('{"Version":999}')
	end), "invalid config accepted")
	check(not pcall(function()
		section:AddToggle({ Id = "false" })
	end), "duplicate Id accepted")
	window:OpenPopup(toggle.Focus, 300, 220)
	check(window.Overlay.Visible, "popup not shown")
	window:ClosePopup()
	check(not window.Overlay.Visible, "popup not dismissed")
	window.Theme:Set({ Accent = "81D9BC" })
	check(window.Theme.Tokens.Accent == "81D9BC", "theme did not change")
	drop:SetOptions({})
	check(#drop:GetValue() == 0, "empty options")
	toggle:SetLabel(string.rep("A long label ", 12))
	window.Root.Size = UDim2.fromOffset(360, 400)
	window:Layout()
	check(not tab.Right.Visible, "narrow layout")
	local second = Revenge:CreateWindow({ Parent = parent })
	window:Destroy()
	check(not window.Scope.alive, "scope alive after destroy")
	check(second.Scope.alive, "independent window destroyed")
	second:Destroy()
	for _ = 1, 3 do
		local w = Revenge:CreateWindow({ Parent = parent })
		w:Destroy()
		check(next(w.Scope.items) == nil, "resource leak")
	end
	print("Revenge Studio integration checks passed:", count)
	return count
end
