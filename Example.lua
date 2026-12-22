-- Executor: loadstring(game:HttpGet("https://raw.githubusercontent.com/nosniy-games/revenge/main/Example.lua"))()
-- Studio: Library.lua in ReplicatedStorage > ModuleScript "Revenge"; this file in a LocalScript.
local Revenge
if game:GetService("RunService"):IsStudio() then
	local Module = game:GetService("ReplicatedStorage"):WaitForChild("Revenge", 10)
	assert(
		Module and Module:IsA("ModuleScript"),
		"Put Library.lua in a ModuleScript named Revenge under ReplicatedStorage."
	)
	Revenge = require(Module)
else
	assert(
		type(loadstring) == "function",
		"This host needs loadstring; in Studio use a LocalScript in Play mode."
	)
	local Source = game:HttpGet("https://raw.githubusercontent.com/nosniy-games/revenge/main/Library.lua")
	local Load, Error = loadstring(Source)
	assert(Load, Error)
	Revenge = Load()
end

local Window = Revenge:CreateWindow({
	Title = "Revenge",
	MenuKey = Enum.KeyCode.Insert,
	Footer = "REVENGE / Example     •     Insert to toggle",
})

local Main =
	Window:CreateTab({ Name = "Main", Icon = "home", Description = "A clean starting point. Make it yours." })
local General = Main:CreateSection({ Name = "General" })
local Preview = General:AddLabel({ Label = "Preview enabled" })

local Enabled = General:AddToggle({
	Id = "preview.enabled",
	Label = "Enable preview",
	Default = true,
	Callback = function(Value)
		Preview:SetLabel(Value and "Preview enabled" or "Preview paused")
	end,
})
Enabled:AttachColor({
	Id = "preview.color",
	Label = "Preview color",
	Default = { Hex = "9A8CFF", Alpha = 1 },
	Callback = function(Value)
		Preview.LabelObject.TextColor3 = Color3.fromHex(Value.Hex)
		Preview.LabelObject.TextTransparency = 1 - Value.Alpha
	end,
})
local Shortcut = Enabled:AttachKeybind({
	Id = "preview.key",
	Label = "Preview shortcut",
	Default = { Key = Enum.KeyCode.P, Mode = "Toggle" },
	OnActivated = function(Value)
		Enabled:SetValue(Value)
	end,
})
Shortcut:SetActive(true)
Enabled:OnChanged(function(Value)
	if Shortcut:GetValue().Mode == "Toggle" then
		Shortcut:SetActive(Value)
	end
end)
Enabled:AttachSettings(function(Frame, Scope)
	Window.UI:Text(Frame, "Preview settings", { TextSize = 17 }, nil, Scope)
	Window.UI:Button(Frame, "Reset preview", function()
		Enabled:SetValue(true)
		Window:ClosePopup()
	end, { Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 0, 32) }, nil, Scope)
end)

local Progress = General:AddProgress({ Label = "Preview size", Default = 0.64 })
General:AddSlider({
	Id = "preview.size",
	Label = "Size",
	Min = 0,
	Max = 100,
	Default = 64,
	Unit = "%",
	Callback = function(Value)
		Progress:SetValue(Value / 100)
	end,
})
General:AddRange({ Id = "preview.range", Label = "Visible range", Min = 0, Max = 100, Default = { 20, 80 } })
General:AddButton({
	Label = "Try a notification",
	Text = "Notify",
	Style = "Accent",
	OnClick = function()
		Window:Notify({ Title = "Hello from Revenge", Text = "Your interface is ready.", Kind = "Success" })
	end,
})

local Inputs = Main:CreateSection({ Name = "Inputs", Column = "Right" })
Inputs:AddTextbox({
	Id = "workspace.name",
	Label = "Workspace name",
	Default = "My workspace",
	Placeholder = "Enter a name",
	Validate = function(Value)
		return #Value >= 3, "Use at least three characters."
	end,
	Callback = function(Value)
		Window:SetStatus(Value)
	end,
})
Inputs:AddCheckbox({ Id = "workspace.remember", Label = "Remember settings", Default = true })
Inputs:AddDropdown({
	Id = "workspace.mode",
	Label = "Mode",
	Options = { "Local", "Shared", "Cloud" },
	Default = "Local",
})
Inputs:AddDropdown({
	Id = "workspace.channels",
	Label = "Channels",
	Options = { "Stable", "Preview", "Experimental" },
	Multi = true,
	Default = { "Stable" },
})
Inputs:AddSegmented({
	Id = "workspace.quality",
	Label = "Quality",
	Options = { "Low", "Balanced", "High" },
	Default = "Balanced",
})
Inputs:AddRadio({
	Id = "workspace.updates",
	Label = "Updates",
	Options = { "Manual", "Automatic" },
	Default = "Manual",
})
Inputs:AddToggle({ Label = "Disabled example", Default = true, Disabled = true })
Inputs:AddButton({
	Label = "Confirm an action",
	Text = "Confirm",
	Confirm = "Apply the example settings?",
	OnClick = function()
		Window:Notify({ Title = "Confirmed", Kind = "Success" })
	end,
})

local Components =
	Window:CreateTab({ Name = "Components", Icon = "grid", Description = "More controls, same style." })
local Display = Components:CreateSection({ Name = "Content" })
Display:AddParagraph({
	Label = "Revenge UI",
	Text = "Single-file library, shared themes, responsive sections, and consistent controls.",
})
Display:AddDivider({})
Display:AddCode({
	Label = "Small API",
	Text = "Enabled:SetValue(true)\nEnabled:SetValue(false, true) -- silent",
})
Display:AddImage({ Label = "Image fallback", Image = "", Fallback = "R / REVENGE", Height = 90 })
Display:AddSpinner({ Label = "Loading example" })
local Data = Components:CreateSection({ Name = "Data & menus", Column = "Right" })
Data:AddTable({
	Label = "Release channels",
	Columns = { "Name", "Version", "Users" },
	Rows = {
		{ "Stable", "0.1", 128 },
		{ "Preview", "0.2", 32 },
		{ "Experimental", "next", 8 },
	},
	Callback = function(Row)
		Window:SetStatus("Selected " .. Row[1])
	end,
})
local Menu
Menu = Data:AddButton({
	Label = "Context menu",
	Text = "Open",
	OnClick = function()
		Window:ContextMenu(Menu.Focus, {
			{
				Label = "Enable preview",
				Callback = function()
					Enabled:SetValue(true)
				end,
			},
			{
				Label = "Pause preview",
				Callback = function()
					Enabled:SetValue(false)
				end,
			},
		})
	end,
})

local Appearance =
	Window:CreateTab({ Name = "Appearance", Icon = "palette", Description = "One theme. Every surface." })
Revenge:BuildAppearance(Appearance)

local Configs = Window:CreateTab({ Name = "Configs", Icon = "folder", Description = "Save your setup." })
local Profiles = Window:CreateProfiles({ Application = "Revenge", Project = "Example" })
Profiles:BuildPanel(Configs)

local Settings =
	Window:CreateTab({ Name = "Settings", Icon = "settings", Description = "Keep it comfortable." })
local Options = Settings:CreateSection({ Name = "Window" })
Options:AddToggle({
	Label = "Compact sidebar",
	Callback = function(Value)
		Window:SetRail(Value)
	end,
})
Options:AddDropdown({
	Label = "Menu key",
	Options = { "Insert", "Home", "RightShift" },
	Default = "Insert",
	Callback = function(Value)
		if Value ~= "" then
			Window:SetMenuKey(Value)
		end
	end,
})
Options:AddButton({
	Label = "Minimize",
	Text = "Minimize",
	OnClick = function()
		Window:Minimize()
	end,
})
Options:AddButton({
	Label = "Unload",
	Text = "Unload",
	Style = "Destructive",
	Confirm = "Close Revenge?",
	OnClick = function()
		Window:Destroy()
	end,
})

Profiles:BindControls()
local OK, Error = pcall(function()
	Profiles:Autoload()
end)
if not OK then
	Window:Notify({ Title = "Autoload skipped", Text = tostring(Error), Kind = "Warning" })
end
Main:Select()
Window.Profiles = Profiles
return Window
