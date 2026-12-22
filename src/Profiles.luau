--!nonstrict
local Core = require(script.Parent.Core)
local Theme = require(script.Parent.Theme)
local Profiles = {}
Profiles.__index = Profiles
local Http = game:GetService("HttpService")
local function encode(v)
	return Http:JSONEncode(v)
end
local function decode(v)
	assert(type(v) == "string" and #v <= 1024 * 1024, "Profile JSON must be a string under 1 MiB")
	return Http:JSONDecode(v)
end
function Profiles.new(window, options)
	local application = Core.slug(options.Application or "Revenge")
	local project = Core.slug(options.Project or "Default")
	local self = setmetatable({
		Window = window,
		Application = application,
		Project = project,
		Memory = {},
		Changed = Core.signal(),
		Scope = Core.scope(),
		Adapter = options.Adapter,
		AutosaveName = nil,
		Applying = false,
		Pending = nil,
	}, Profiles)
	window.Scope:Give(self.Scope)
	self.Scope:Give(self.Changed)
	local capabilities = window.Capabilities or {}
	if not self.Adapter and capabilities.Filesystem then
		local fs = capabilities.Filesystem
		local root = "RevengeProfiles"
		local directory = root .. "/" .. application .. "/" .. project
		local ok, err = pcall(function()
			for _, path in ipairs({ root, root .. "/" .. application, directory }) do
				if not fs.IsFolder(path) then
					fs.MakeFolder(path)
				end
			end
		end)
		if ok then
			self.Adapter = {
				Read = function(name)
					local path = directory .. "/" .. name .. ".json"
					if fs.IsFile(path) then
						return fs.Read(path)
					end
					return nil
				end,
				Write = function(name, data)
					fs.Write(directory .. "/" .. name .. ".json", data)
				end,
				Delete = function(name)
					local path = directory .. "/" .. name .. ".json"
					if fs.IsFile(path) then
						fs.Delete(path)
					end
				end,
				List = function()
					local names = {}
					for _, path in ipairs(fs.List(directory)) do
						local name = path:gsub("\\", "/"):match("([^/]+)%.json$")
						if name and name ~= "__autoload" then
							table.insert(names, name)
						end
					end
					return names
				end,
			}
		else
			window:Notify({
				Title = "Using session profiles",
				Text = "Storage unavailable: " .. tostring(err),
				Kind = "Warning",
			})
		end
	end
	self.Persistent = self.Adapter ~= nil
	function self:Read(name)
		Core.slug(name)
		if self.Adapter then
			return self.Adapter.Read(name)
		end
		return self.Memory[name]
	end
	function self:Write(name, data)
		Core.slug(name)
		if self.Adapter then
			self.Adapter.Write(name, data)
		else
			self.Memory[name] = data
		end
	end
	function self:List()
		local out = self.Adapter and self.Adapter.List() or {}
		if not self.Adapter then
			for name in pairs(self.Memory) do
				if name ~= "__autoload" then
					table.insert(out, name)
				end
			end
		end
		local valid, seen = {}, {}
		for _, name in ipairs(out) do
			if pcall(Core.slug, name) and name ~= "__autoload" and not seen[name] then
				seen[name] = true
				table.insert(valid, name)
			end
		end
		table.sort(valid)
		return valid
	end
	function self:Snapshot()
		local values = {}
		for id, control in pairs(window.Controls) do
			if
				control.Persistent
				and control.Kind ~= "Button"
				and control.Kind ~= "Label"
				and control.Kind ~= "Divider"
			then
				values[id] = { Kind = control.Kind, Value = control:GetValue() }
			end
		end
		return {
			Version = 1,
			Application = self.Application,
			Project = self.Project,
			Values = values,
			Theme = Core.copy(window.Theme.Tokens),
		}
	end
	function self:Export()
		return encode(self:Snapshot())
	end
	function self:Validate(data)
		assert(type(data) == "table" and data.Version == 1, "Unsupported profile schema (expected Version 1)")
		assert(
			data.Application == self.Application and data.Project == self.Project,
			"Profile belongs to a different application/project"
		)
		assert(type(data.Values) == "table", "Profile Values must be an object")
		local tokens = Theme.validate(data.Theme or {})
		local changes, issues = {}, {}
		for id, saved in pairs(data.Values) do
			assert(
				type(id) == "string" and type(saved) == "table" and type(saved.Kind) == "string",
				"Invalid control record"
			)
			local control = window.Controls[id]
			if not control or not control.Persistent then
				table.insert(issues, "Skipped obsolete Id: " .. id)
			else
				assert(saved.Kind == control.Kind, "Type changed for " .. id)
				local value = saved.Value
				if control.Kind == "Dropdown" or control.Kind == "Radio" or control.Kind == "Segmented" then
					local list = control.Config.Options or {}
					if control.Config.Multi then
						assert(type(value) == "table", "Invalid multi-selection for " .. id)
						local filtered = {}
						for _, option in ipairs(value) do
							if table.find(list, option) then
								table.insert(filtered, option)
							else
								table.insert(issues, "Removed option " .. tostring(option) .. " from " .. id)
							end
						end
						value = filtered
					elseif type(value) == "string" and value ~= "" and not table.find(list, value) then
						value = ""
						table.insert(issues, "Cleared removed option for " .. id)
					end
				end
				local ok, normalized = pcall(control.Validate, value)
				assert(ok, "Invalid value for " .. id .. ": " .. tostring(normalized))
				table.insert(changes, { Control = control, Value = normalized })
			end
		end
		table.sort(changes, function(a, b)
			return a.Control.Id < b.Control.Id
		end)
		return changes, tokens, issues
	end
	function self:Import(json, silent)
		local changes, tokens, issues = self:Validate(decode(json))
		self.Applying = true
		local changed, activations = {}, {}
		-- Apply all values silently first so callbacks observe the complete new state.
		for _, change in ipairs(changes) do
			local before = change.Control.Active
			if change.Control:SetValue(change.Value, true) then
				table.insert(changed, change.Control)
				if before ~= nil and before ~= change.Control.Active then
					activations[change.Control] = change.Control.Active
				end
			end
		end
		window.Theme:Set(tokens)
		if not silent then
			for _, control in ipairs(changed) do
				control._busy = true
				control.Changed:Fire(control:GetValue())
				if activations[control] ~= nil then
					control.Activated:Fire(activations[control])
					Core.call(control.Config.OnActivated, activations[control])
				end
				control._busy = false
			end
		end
		self.Applying = false
		window.Changed:Fire()
		self.Changed:Fire("import")
		return issues
	end
	function self:Save(name, overwrite)
		Core.slug(name)
		assert(name ~= "__autoload", "Reserved profile name")
		assert(overwrite or self:Read(name) == nil, "Profile exists; pass overwrite=true after confirmation")
		self:Write(name, self:Export())
		self.Changed:Fire("save", name)
		return name
	end
	function self:Load(name, silent)
		local json = self:Read(name)
		assert(json, "Profile not found: " .. name)
		return self:Import(json, silent)
	end
	function self:Delete(name)
		Core.slug(name)
		assert(name ~= "__autoload", "Reserved profile name")
		assert(self:Read(name), "Profile not found: " .. name)
		if self.Adapter then
			self.Adapter.Delete(name)
		else
			self.Memory[name] = nil
		end
		if self.AutosaveName == name then
			self:SetAutosave(nil)
		end
		local ok, autoload = pcall(function()
			local raw = self:Read("__autoload")
			return raw and decode(raw).Name
		end)
		if ok and autoload == name then
			self:SetAutoload(nil)
		end
		self.Changed:Fire("delete", name)
	end
	function self:Rename(oldName, newName)
		Core.slug(oldName)
		Core.slug(newName)
		assert(newName ~= "__autoload", "Reserved profile name")
		assert(not self:Read(newName), "Destination profile exists")
		local json = self:Read(oldName)
		assert(json, "Profile not found")
		self:Validate(decode(json))
		self:Write(newName, json)
		local wasAutosave = self.AutosaveName == oldName
		local raw = self:Read("__autoload")
		local wasAutoload = raw and decode(raw).Name == oldName
		self:Delete(oldName)
		if wasAutosave then
			self:SetAutosave(newName)
		end
		if wasAutoload then
			self:SetAutoload(newName)
		end
		self.Changed:Fire("rename", newName)
	end
	function self:SetAutoload(name)
		if name then
			Core.slug(name)
			assert(self:Read(name), "Save the profile before enabling autoload")
		end
		self:Write("__autoload", encode({ Name = name or false }))
	end
	function self:Autoload(silent)
		local raw = self:Read("__autoload")
		if not raw then
			return false
		end
		local metadata = decode(raw)
		if metadata.Name == false then
			return false
		end
		Core.slug(metadata.Name)
		self:Load(metadata.Name, silent)
		return true
	end
	function self:SetAutosave(name)
		if name then
			Core.slug(name)
			assert(name ~= "__autoload", "Reserved profile name")
		end
		self.AutosaveName = name
		if self.Pending then
			self.Scope:Clean(self.Pending)
			self.Pending = nil
		end
	end
	function self:ScheduleSave()
		if self.Applying or not self.AutosaveName then
			return
		end
		if self.Pending then
			self.Scope:Clean(self.Pending)
		end
		self.Pending = self.Scope:Delay(options.Debounce or 0.75, function()
			self.Pending = nil
			local ok, err = pcall(function()
				self:Save(self.AutosaveName, true)
			end)
			if not ok then
				window:Notify({ Title = "Autosave failed", Text = tostring(err), Kind = "Error" })
				self:SetAutosave(nil)
			end
		end)
	end
	function self:BindControls()
		if self.ControlScope then
			self.ControlScope:Destroy()
			self.Scope.items[self.ControlScope] = nil
		end
		self.ControlScope = Core.scope()
		self.Scope:Give(self.ControlScope)
		for _, control in pairs(window.Controls) do
			if control.Persistent then
				self.ControlScope:Give(control:OnChanged(function()
					self:ScheduleSave()
				end))
			end
		end
	end
	function self:Destroy()
		self.Scope:Destroy()
		window.Scope.items[self.Scope] = nil
	end
	self.Scope:Give(window.Theme.Changed:Connect(function()
		self:ScheduleSave()
	end))
	self:BindControls()
	return self
end
function Profiles:BuildPanel(tab)
	local section = tab:CreateSection({ Name = "Configuration profiles" })
	local window = self.Window
	local selected = section:AddDropdown({ Label = "Saved profiles", Options = self:List() })
	local name = section:AddTextbox({
		Label = "Profile name",
		Default = "My profile",
		Validate = function(v)
			return pcall(Core.slug, v), "Use letters, numbers, spaces, - or _"
		end,
	})
	local rename = section:AddTextbox({ Label = "Rename to", Default = "Renamed profile" })
	local function run(fn)
		local ok, err = pcall(fn)
		if ok then
			selected:SetOptions(self:List())
			window:Notify({
				Title = "Profiles updated",
				Text = self.Persistent and "Saved to storage." or "Stored for this session.",
				Kind = "Success",
			})
		else
			window:Notify({ Title = "Profile operation failed", Text = tostring(err), Kind = "Error" })
		end
	end
	section:AddButton({
		Label = "Save current settings",
		Text = "Save",
		OnClick = function()
			local target = name:GetValue()
			local ok, existing = pcall(function()
				return self:Read(target)
			end)
			if not ok then
				run(function()
					error(existing)
				end)
				return
			end
			if existing then
				window:Confirm({
					Title = "Overwrite profile?",
					Text = target,
					OnConfirm = function()
						run(function()
							self:Save(target, true)
						end)
					end,
				})
			else
				run(function()
					self:Save(target)
				end)
			end
		end,
	})
	section:AddButton({
		Label = "Apply selected profile",
		Text = "Load",
		OnClick = function()
			run(function()
				self:Load(selected:GetValue())
			end)
		end,
	})
	section:AddButton({
		Label = "Rename selected profile",
		Text = "Rename",
		OnClick = function()
			run(function()
				self:Rename(selected:GetValue(), rename:GetValue())
			end)
		end,
	})
	section:AddButton({
		Label = "Delete selected profile",
		Text = "Delete",
		Style = "Destructive",
		OnClick = function()
			local target = selected:GetValue()
			window:Confirm({
				Title = "Delete profile?",
				Text = target,
				Destructive = true,
				OnConfirm = function()
					run(function()
						self:Delete(target)
					end)
				end,
			})
		end,
	})
	section:AddToggle({
		Label = "Autosave to profile name",
		Callback = function(v)
			run(function()
				self:SetAutosave(v and name:GetValue() or nil)
			end)
		end,
	})
	section:AddToggle({
		Label = "Autoload selected profile",
		Callback = function(v)
			run(function()
				self:SetAutoload(v and selected:GetValue() or nil)
			end)
		end,
	})
	local transfer = tab:CreateSection({ Name = "Import / export", Column = "Right" })
	transfer:AddParagraph({
		Label = self.Persistent and "Persistent storage connected" or "Session storage",
		Text = "JSON includes versioned control values and theme. Import validates the entire profile before applying it.",
	})
	local json = transfer:AddTextbox({ Label = "Profile JSON", Multiline = true, MaxLength = 1024 * 1024 })
	transfer:AddButton({
		Label = "Export current settings",
		Text = "Export",
		OnClick = function()
			json:SetValue(self:Export())
		end,
	})
	transfer:AddButton({
		Label = "Import JSON",
		Text = "Import",
		OnClick = function()
			run(function()
				self:Import(json:GetValue())
			end)
		end,
	})
	return section
end
return Profiles
