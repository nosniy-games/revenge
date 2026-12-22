-- Complete client showcase. All content is a UI demonstration.
-- Studio: require(Revenge.Examples.Showcase)(require(Revenge))
return function(Revenge, parent)
	local window = Revenge:CreateWindow({
		Title = "Revenge",
		Parent = parent,
		Footer = "REVENGE  /  v" .. Revenge.Version .. "     •     Insert to toggle",
	})
	window:CreateCategory("Workspace")
	local overview = window:CreateTab({
		Name = "Overview",
		Icon = "home",
		Description = "Everything in its place. Make something worth using.",
	})
	local intro = overview:CreateSection({ Name = "Designed to feel complete" })
	intro:AddParagraph({
		Label = "A quieter kind of interface.",
		Text = "An original, open-source Luau component library. Precise spacing, a restrained palette, and controls that work together.",
	})
	local preview = intro:AddProgress({ Label = "Preview size · 64%", Default = 0.64 })
	local status = intro:AddLabel({ Label = "Preview enabled" })
	local enabled = intro:AddToggle({
		Id = "demo.preview",
		Label = "Enable preview",
		Default = true,
		Callback = function(value)
			status:SetLabel(value and "Preview enabled" or "Preview paused")
			preview:SetVisible(value)
		end,
	})
	enabled:AttachColor({
		Id = "demo.color",
		Label = "Preview color",
		Default = { Hex = "9A8CFF", Alpha = 1 },
		Callback = function(value)
			status.LabelObject.TextColor3 = Color3.fromHex(value.Hex)
			status.LabelObject.TextTransparency = 1 - value.Alpha
		end,
	})
	enabled:AttachKeybind({
		Id = "demo.bind",
		Label = "Preview shortcut",
		Default = { Key = "P", Mode = "Toggle" },
		OnActivated = function(value)
			enabled:SetValue(value)
		end,
	})
	enabled:AttachSettings(function(frame, scope)
		window.UI:Text(frame, "Preview settings", { TextSize = 17 }, nil, scope)
		window.UI:Text(
			frame,
			"Use the controls below to adjust the sample.",
			{ Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 0, 50), TextWrapped = true },
			"Secondary",
			scope
		)
		window.UI:Button(frame, "Reset size", function()
			window.Controls["demo.size"]:SetValue(64)
			window:ClosePopup()
		end, { Position = UDim2.fromOffset(0, 94), Size = UDim2.new(1, 0, 0, 32) }, nil, scope)
	end)
	intro:AddSlider({
		Id = "demo.size",
		Label = "Preview size",
		Min = 0,
		Max = 100,
		Default = 64,
		Unit = "%",
		Callback = function(v)
			preview:SetValue(v / 100)
			preview:SetLabel("Preview size · " .. v .. "%")
		end,
	})
	intro:AddButton({
		Label = "Preview notification",
		Text = "Try it",
		Style = "Accent",
		OnClick = function()
			window:Notify({
				Title = "Everything is connected",
				Text = "This toast shares the same theme as your controls.",
				Kind = "Success",
				Action = {
					Label = "Pause preview",
					Callback = function()
						enabled:SetValue(false)
					end,
				},
			})
		end,
	})
	local details = overview:CreateSection({ Name = "At a glance", Column = "Right" })
	details:AddLabel({ Label = "01    One visual language" })
	details:AddParagraph({
		Label = "Make it yours",
		Text = "Six presets, editable theme tokens, keyboard shortcuts, responsive columns, and versioned configuration profiles.",
	})
	details:AddCode({
		Label = "A small API",
		Text = 'local tab = window:CreateTab({Name = "Home"})\nlocal section = tab:CreateSection({Name = "Hello"})\nsection:AddToggle({Label = "Enabled"})',
	})
	details:AddDivider({})
	details:AddImage({ Label = "Asset fallback", Image = "", Fallback = "R /  REVENGE", Height = 70 })
	local components = window:CreateTab({
		Name = "Components",
		Icon = "grid",
		Description = "Consistent controls. Deliberate details.",
	})
	local inputPage = components:CreateSubTab({ Name = "Inputs" })
	local outputPage = components:CreateSubTab({ Name = "Feedback" })
	local inputs = inputPage:CreateSection({ Name = "Selection & values" })
	inputs:AddCheckbox({ Id = "demo.checkbox", Label = "Remember this workspace", Default = true })
	inputs:AddRadio({
		Id = "demo.radio",
		Label = "Update policy",
		Options = { "On demand", "Automatic" },
		Default = "On demand",
	})
	inputs:AddSegmented({
		Id = "demo.segment",
		Label = "Preview quality",
		Options = { "Low", "Balanced", "High" },
		Default = "Balanced",
	})
	inputs:AddRange({
		Id = "demo.range",
		Label = "Visible range",
		Min = 0,
		Max = 100,
		Default = { 20, 80 },
		Unit = "%",
	})
	inputs:AddSlider({
		Id = "demo.precision",
		Label = "Decimal precision",
		Min = 0,
		Max = 2,
		Step = 0.05,
		Default = 0.75,
	})
	local text = inputPage:CreateSection({ Name = "Text & options", Column = "Right" })
	text:AddTextbox({
		Id = "demo.name",
		Label = "Workspace name",
		Default = "My workspace",
		Placeholder = "Give it a name",
		Validate = function(v)
			return #v >= 3, "Use at least three characters"
		end,
		OnSubmit = function(v)
			window:SetStatus(v)
		end,
	})
	text:AddTextbox({
		Id = "demo.notes",
		Label = "Notes",
		Multiline = true,
		Default = "A little space for ideas.",
	})
	local dynamic = text:AddDropdown({
		Id = "demo.dynamic",
		Label = "Dynamic options",
		Options = { "Local", "Shared" },
		Default = "Local",
	})
	text:AddButton({
		Label = "Add an option",
		Text = "Add cloud",
		OnClick = function()
			dynamic:SetOptions({ "Local", "Shared", "Cloud" })
		end,
	})
	text:AddDropdown({
		Id = "demo.multi",
		Label = "Enabled channels",
		Options = { "Stable", "Preview", "Experimental" },
		Default = { "Stable" },
		Multi = true,
	})
	text:AddDropdown({ Label = "Empty dropdown", Options = {} })
	text:AddToggle({
		Label = "Disabled control",
		Default = true,
		Disabled = true,
		Tooltip = "This control is intentionally disabled.",
	})
	local feedback = outputPage:CreateSection({ Name = "Actions & feedback" })
	feedback:AddButton({
		Label = "Confirm an action",
		Text = "Confirm",
		Confirm = "Apply these sample changes?",
		OnClick = function()
			window:Notify({ Title = "Changes confirmed", Kind = "Success" })
		end,
	})
	feedback:AddButton({
		Label = "Destructive action",
		Text = "Clear",
		Style = "Destructive",
		Confirm = "Clear the preview notes?",
		OnClick = function()
			window.Controls["demo.notes"]:SetValue("")
			window:SetStatus("Preview notes cleared")
		end,
	})
	feedback:AddButton({ Label = "Loading state", Text = "Save", Loading = true })
	feedback:AddButton({
		Label = "Icon action",
		Icon = "+",
		Width = 32,
		OnClick = function()
			window:Notify({ Title = "One more idea", Text = "Icon buttons support the same API." })
		end,
	})
	feedback:AddSpinner({ Label = "Waiting for sample data" })
	feedback:AddProgress({ Label = "Release preparation", Default = 0.8 })
	local data = outputPage:CreateSection({ Name = "Data & menus", Column = "Right" })
	local tableControl = data:AddTable({
		Label = "Release channels",
		Columns = { "Name", "Version", "Users" },
		Rows = { { "Stable", "0.1", 128 }, { "Preview", "0.2", 32 }, { "Experimental", "next", 8 } },
		Callback = function(row)
			window:SetStatus("Selected " .. tostring(row[1]))
		end,
	})
	data:AddDropdown({
		Label = "Filter channel",
		Options = { "All", "Stable", "Preview", "Experimental" },
		Default = "All",
		Callback = function(value)
			local rows = {}
			local availableRows =
				{ { "Stable", "0.1", 128 }, { "Preview", "0.2", 32 }, { "Experimental", "next", 8 } }
			for _, row in ipairs(availableRows) do
				if value == "All" or value == "" or row[1] == value then
					table.insert(rows, row)
				end
			end
			tableControl:SetRows(rows)
		end,
	})
	data:AddButton({
		Label = "Filter to stable",
		Text = "Filter",
		OnClick = function()
			tableControl:SetRows({ { "Stable", "0.1", 128 } })
		end,
	})
	local context
	context = data:AddButton({
		Label = "Context menu",
		Text = "Open",
		OnClick = function()
			window:ContextMenu(context.Focus, {
				{
					Label = "Restore rows",
					Callback = function()
						tableControl:SetRows({ { "Stable", "0.1", 128 }, { "Preview", "0.2", 32 } })
					end,
				},
				{
					Label = "Notify",
					Callback = function()
						window:Notify({ Title = "Context action" })
					end,
				},
			})
		end,
	})
	local layouts = window:CreateTab({
		Name = "Layouts",
		Icon = "layers",
		Description = "Room to breathe, and room to grow.",
	})
	local long = layouts:CreateSection({ Name = "Adaptive composition" })
	long:AddToggle({
		Label = "A deliberately long label that wraps cleanly when the interface becomes narrow",
		Default = true,
		Tooltip = "Resize the window or rotate your device to see the one-column layout.",
	})
	long:AddParagraph({
		Label = "Responsive by default",
		Text = "Below 710 px, section columns merge. Below 580 px, the sidebar becomes an icon rail. Rows move controls below labels when needed.",
	})
	local collapsible = layouts:CreateSection({ Name = "Collapsible section", Column = "Right" })
	collapsible:AddLabel({ Label = "Click the section title to collapse or expand." })
	local appearance =
		window:CreateTab({ Name = "Appearance", Icon = "palette", Description = "One theme. Every surface." })
	Revenge:BuildAppearance(appearance)
	window:CreateCategory("Preferences")
	local profilesTab = window:CreateTab({
		Name = "Profiles",
		Icon = "folder",
		Description = "Keep the details that make it yours.",
	})
	local profiles = window:CreateProfiles({ Application = "Revenge", Project = "Showcase" })
	profiles:BuildPanel(profilesTab)
	local settings = window:CreateTab({
		Name = "Settings",
		Icon = "settings",
		Description = "Small details. Complete control.",
	})
	local general = settings:CreateSection({ Name = "Workspace" })
	general:AddToggle({
		Label = "Compact navigation",
		Callback = function(v)
			window:SetRail(v)
		end,
	})
	general:AddButton({
		Label = "Minimize window",
		Text = "Minimize",
		OnClick = function()
			window:Minimize(true)
		end,
	})
	general:AddDropdown({
		Label = "Menu shortcut",
		Options = { "Insert", "RightShift", "Home" },
		Default = "Insert",
		Callback = function(v)
			if v ~= "" then
				window:SetMenuKey(v)
			end
		end,
	})
	local watermark, bindPanel
	general:AddToggle({
		Label = "Show watermark",
		Callback = function(v)
			if watermark then
				watermark:Destroy()
				watermark = nil
			end
			if v then
				watermark = window:Watermark("REVENGE  /  Showcase")
			end
		end,
	})
	general:AddToggle({
		Label = "Show active shortcuts",
		Callback = function(v)
			if bindPanel then
				bindPanel:Destroy()
				bindPanel = nil
			end
			if v then
				bindPanel = window:KeybindPanel()
			end
		end,
	})
	general:AddButton({
		Label = "Unload Revenge",
		Text = "Unload",
		Style = "Destructive",
		Confirm = "Close this window and release all its resources?",
		OnClick = function()
			window:Destroy()
		end,
	})
	local about = settings:CreateSection({ Name = "About", Column = "Right" })
	about:AddParagraph({
		Label = "Revenge " .. Revenge.Version,
		Text = "Original Luau implementation. MIT licensed. Session profiles work in Studio; an optional storage adapter enables persistence.",
	})
	profiles:BindControls()
	local ok, err = pcall(function()
		profiles:Autoload()
	end)
	if not ok then
		window:Notify({ Title = "Autoload skipped", Text = tostring(err), Kind = "Warning" })
	end
	inputPage:Select()
	overview:Select()
	return window, profiles
end
