-- The check script concatenates Mock + bundle + examples into this environment.
return function(Revenge, quickstart, showcase, studio, Mock)
	local tests = studio(Revenge)
	local function check(ok, message)
		assert(ok, message)
		tests += 1
	end
	local window, profiles = showcase(Revenge)
	check(#window.Tabs == 6, "showcase navigation")
	local function get(id)
		return assert(window.Controls[id], id)
	end
	get("demo.preview"):SetValue(false)
	check(get("demo.preview"):GetValue() == false, "preview callback")
	get("demo.size"):SetValue(25)
	check(get("demo.size"):GetValue() == 25, "slider callback")
	get("demo.color"):SetValue({ Hex = "FF0000", Alpha = 0.4 })
	check(get("demo.color"):GetValue().Alpha == 0.4, "color callback")
	local snapshot = profiles:Export()
	local original = get("demo.size"):GetValue()
	get("demo.size"):SetValue(84)
	profiles:Import(snapshot)
	check(get("demo.size"):GetValue() == original, "showcase roundtrip")
	profiles:Save("One")
	check(not pcall(function()
		profiles:Save("One")
	end), "overwrite must be explicit")
	profiles:Rename("One", "Two")
	check(profiles:List()[1] == "Two", "rename")
	profiles:SetAutoload("Two")
	check(profiles:Autoload(true), "autoload")
	profiles:Delete("Two")
	check(#profiles:List() == 0, "delete")
	local data = Mock.Http:JSONDecode(profiles:Export())
	data.Values["demo.checkbox"].Value = "bad"
	data.Values["demo.size"].Value = 99
	check(not pcall(function()
		profiles:Import(Mock.Http:JSONEncode(data))
	end), "invalid type accepted")
	check(get("demo.size"):GetValue() == original, "invalid import partially applied")
	data = Mock.Http:JSONDecode(profiles:Export())
	data.Values["obsolete"] = { Kind = "Toggle", Value = true }
	local issues = profiles:Import(Mock.Http:JSONEncode(data), true)
	check(#issues == 1, "obsolete Id handling")
	get("demo.dynamic"):SetOptions({ "Local" })
	check(get("demo.dynamic"):GetValue() == "Local", "option retain")
	get("demo.dynamic"):SetOptions({})
	check(get("demo.dynamic"):GetValue() == "", "option removal")
	local recursive = 0
	local c = get("demo.checkbox")
	local sub = c:OnChanged(function(v)
		recursive += 1
		c:SetValue(not v)
	end)
	c:SetValue(not c:GetValue())
	check(recursive == 1, "callback recursion")
	sub:Disconnect()
	local bind = get("demo.bind")
	bind:SetValue({ Key = "P", Mode = "Hold" })
	local input = { UserInputType = Mock.Env.Enum.UserInputType.Keyboard, KeyCode = Mock.Env.Enum.KeyCode.P }
	window:InputBegan(input, false)
	check(bind.Active, "hold press")
	Mock.Services.UserInputService.InputEnded:Fire(input)
	check(not bind.Active, "hold release")
	Mock.focus = get("demo.name").Focus
	window:InputBegan(input, false)
	check(not bind.Active, "hotkey during typing")
	Mock.focus = nil
	window:InputBegan(
		{ UserInputType = Mock.Env.Enum.UserInputType.Keyboard, KeyCode = Mock.Env.Enum.KeyCode.Insert },
		false
	)
	check(not window.Visible, "menu binding")
	window:SetVisible(true)
	bind.Focus.Activated:Fire()
	check(window.Capturing == bind, "capture begins")
	window:InputBegan(
		{ UserInputType = Mock.Env.Enum.UserInputType.Keyboard, KeyCode = Mock.Env.Enum.KeyCode.Escape },
		false
	)
	check(window.Capturing == nil, "capture cancel")
	get("demo.multi").Focus.Activated:Fire()
	check(window.Popup ~= nil, "dropdown opens")
	window:ClosePopup()
	get("demo.color").Focus.Activated:Fire()
	check(window.Popup ~= nil, "color opens")
	window.Theme:Set({ Accent = "F0B587" })
	window:ClosePopup()
	window:Confirm({ Title = "Check", Text = "A modal" })
	check(window.Popup ~= nil, "modal opens")
	window.Dismiss.Activated:Fire()
	check(window.Popup == nil, "outside dismissal")
	local toast = window:Notify({ Title = "Check", Duration = 0 })
	toast:SetProgress(0.5)
	toast:Destroy()
	profiles:BindControls()
	profiles:SetAutosave("Auto")
	get("demo.size"):SetValue(50)
	Mock.flush()
	check(profiles:Read("Auto") ~= nil, "debounced autosave")
	profiles:SetAutosave(nil)
	local statusCount = 0
	for _ in pairs(window.Scope.items) do
		statusCount += 1
	end
	for _ = 1, 10 do
		get("demo.color").Focus.Activated:Fire()
		window:ClosePopup()
	end
	local afterCount = 0
	for _ in pairs(window.Scope.items) do
		afterCount += 1
	end
	check(afterCount == statusCount, "popup resources grew: " .. statusCount .. " -> " .. afterCount)
	-- Silent keybind changes and theme redraws must not trigger application actions.
	local activations = 0
	local activationSubscription = bind:OnActivated(function()
		activations += 1
	end)
	bind:SetValue({ Key = "P", Mode = "Always" }, true)
	check(bind.Active and activations == 0, "silent activation leaked callback")
	bind:SetValue({ Key = "P", Mode = "Toggle" }, true)
	bind:SetActive(true)
	local beforeTheme = activations
	window.Theme:Set({ Accent = "81D9BC" })
	check(bind.Active and activations == beforeTheme, "theme reset active binding")
	activationSubscription:Disconnect()
	local colorControl = get("demo.color")
	check(
		colorControl.Focus.BackgroundColor3:ToHex():upper() == colorControl:GetValue().Hex,
		"theme overwrote color swatch"
	)
	get("demo.preview"):SetDisabled(true)
	check(bind.Disabled and colorControl.Disabled, "disabled attachments remain active")
	get("demo.preview"):SetDisabled(false)
	window.Root.Size = Mock.Env.UDim2.fromOffset(260, 420)
	window:Layout()
	get("demo.preview"):Relayout()
	local row = get("demo.preview")
	for _, object in ipairs(row.Right:GetChildren()) do
		if object:IsA("GuiObject") then
			check(
				object.Position.X.Offset >= 0
					and object.Position.X.Offset + object.Size.X.Offset <= row.Right.Size.X.Offset + 0.01,
				"attachment exceeded narrow row"
			)
		end
	end
	window:FocusNext(false)
	check(Mock.Services.GuiService.SelectedObject ~= nil, "keyboard focus navigation")
	local parent = row
	local temporary = parent:AttachColor({ Label = "Temporary" })
	local temporaryFocus = temporary.Focus
	temporary:Destroy()
	check(
		temporaryFocus._destroyed and not table.find(parent.Attachments, temporary),
		"detached attachment leaked"
	)
	window:Minimize(true)
	check(window.Root.Size.Y.Offset == 52, "minimize")
	window:Minimize(false)
	check(window.Root.Size.Y.Offset > 52, "restore")
	for _ = 1, 5 do
		local panel = window:KeybindPanel()
		panel:Destroy()
	end
	window:Destroy()
	check(Mock.pending() == 0, "pending tasks after destroy")
	local quick = quickstart(Revenge)
	check(#quick.Tabs == 1, "quickstart navigation")
	quick:Destroy()
	for _, object in ipairs(Mock.Objects) do
		if object.ClassName == "ScreenGui" then
			check(object._destroyed, "ScreenGui leak")
		end
	end
	for _, name in ipairs({ "InputBegan", "InputChanged", "InputEnded" }) do
		check(next(Mock.Services.UserInputService[name].listeners) == nil, "global input connection leaked")
	end
	print("Revenge headless integration checks passed:", tests)
	return tests
end
