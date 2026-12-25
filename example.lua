--!nonstrict
-- Revenge complete showcase | MIT | Run as a LocalScript next to the library ModuleScript.
-- LOADING BEGIN: Studio uses the sibling ModuleScript; optional runtimes use this same repo.
local Revenge
local module = script and script.Parent and script.Parent:FindFirstChild("library")
if module then
    Revenge = require(module)
else
    local loader = getfenv().loadstring
    assert(type(loader) == "function", "Studio: put a ModuleScript named library beside this LocalScript")
    local ok, source = pcall(function() return game:HttpGet("https://raw.githubusercontent.com/nosniy-games/revenge/main/library.lua") end)
    assert(ok, "HTTP loading unavailable; use the documented Studio setup")
    local chunk, err = loader(source); assert(chunk, err); Revenge = chunk()
end
-- LOADING END
local Players = game:GetService("Players")
local parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local build
build = function()
    local window = Revenge:CreateWindow({ Title = "Revenge", Subtitle = "DESIGNED TO FIT.  BUILT TO EXPLORE.",
        Parent = parent, Namespace = "Revenge", Project = "Showcase", User = "@" .. Players.LocalPlayer.Name,
        Status = "All systems ready", Width = 820, Height = 560 })
    local profiles = window:GetProfiles()
    local palette = window:GetTheme()
    local caps = window:GetCapabilities()
    local controls = {}
    local changes = 0
    local function notice(title, text, kind)
        return window:Notify({ Title = title, Text = text or "", Type = kind or "info" })
    end

    window:AddCategory("Explore")
    local overview = window:CreateTab({ Name = "Overview" })
    local components = window:CreateTab({ Name = "Components" })
    local inputs = components:CreateSubTab({ Name = "Inputs" })
    local data = components:CreateSubTab({ Name = "Data" })
    local overlays = components:CreateSubTab({ Name = "Overlays" })
    local layouts = window:CreateTab({ Name = "Layouts" })
    window:AddCategory("Personalize")
    local appearance = window:CreateTab({ Name = "Appearance" })
    local profileTab = window:CreateTab({ Name = "Profiles" })
    local settings = window:CreateTab({ Name = "Settings" })

    local welcome = overview:CreateSection({ Name = "A place for every detail", Column = 1 })
    welcome:AddLabel({ Label = "REVENGE  /  INTERACTIVE SHOWCASE" })
    welcome:AddParagraph({ Label = "A compact interface with room to breathe. Explore real controls, change the preview, and save a profile. Everything here uses the public API.", Height = 84 })
    welcome:AddDivider()
    welcome:AddButton({ Label = "Explore components", Variant = "accent", Callback = function() components:Select() end })
    welcome:AddButton({ Label = "Find preview controls", Callback = function() window:Search("preview") end })
    welcome:AddParagraph({ Label = "Insert toggles the most recently used window. Tab / Shift+Tab moves focus; Enter activates buttons. Touch: drag the titlebar, tap controls, and use the bottom corner to resize.", Height = 94 })

    local previewSection = overview:CreateSection({ Name = "Live preview", Column = 2 })
    local previewHost = previewSection:AddParagraph({ Label = "", Height = 102 })
    local preview = Instance.new("Frame")
    preview.Name = "SampleCard"; preview.Size = UDim2.fromOffset(92, 72)
    preview.Position = UDim2.new(0.5, -46, 0, 10); preview.BackgroundColor3 = Color3.fromHex(palette.Accent)
    preview.BorderSizePixel = 0; preview.Parent = previewHost:GetElement()
    local rounding = Instance.new("UICorner"); rounding.CornerRadius = UDim.new(0, 12); rounding.Parent = preview
    local previewText = Instance.new("TextLabel"); previewText.BackgroundTransparency = 1
    previewText.Size = UDim2.fromScale(1, 1); previewText.Text = "Hello, Revenge"; previewText.TextSize = 12
    previewText.Font = Enum.Font.Gotham; previewText.TextColor3 = Color3.fromHex("101115"); previewText.Parent = preview
    controls.enabled = previewSection:AddToggle({ Id = "preview.enabled", Label = "Enable preview", Default = true,
        Tooltip = "Changes the sample card, without affecting gameplay.", Callback = function(value) preview.Visible = value end })
    controls.tint = controls.enabled:AddColorPicker({ Id = "preview.tint", Label = "Preview tint", Default = { Hex = palette.Accent, Alpha = 1 },
        Callback = function(v) preview.BackgroundColor3 = Color3.fromHex(v.Hex); preview.BackgroundTransparency = 1 - v.Alpha end })
    controls.binding = controls.enabled:AddKeybind({ Id = "preview.bind", Label = "Preview shortcut", Default = { Key = "P", Mode = "toggle" },
        OnTriggered = function(active) previewText.Text = active and "Shortcut active" or "Hello, Revenge" end })
    controls.enabled:AddSettings(function(section)
        section:AddSlider({ Label = "Corner radius", Min = 0, Max = 30, Default = 12, Callback = function(v) rounding.CornerRadius = UDim.new(0, v) end })
        section:AddLabel({ Label = "This row has three inline attachments." })
    end)
    controls.size = previewSection:AddSlider({ Id = "preview.size", Label = "Preview width", Min = 50, Max = 180, Step = 1, Default = 92, Unit = "px",
        Callback = function(value) preview.Size = UDim2.fromOffset(value, 72); preview.Position = UDim2.new(0.5, -value / 2, 0, 10) end })
    controls.text = previewSection:AddTextbox({ Id = "preview.text", Label = "Preview caption", Default = "Hello, Revenge", MaxLength = 24,
        Callback = function(value) previewText.Text = value end })
    local changeLabel = previewSection:AddLabel({ Label = "Changes observed: 0" })
    local subscription = controls.enabled:OnChanged(function(_, source)
        changes += 1; changeLabel:SetLabel("Changes observed: " .. changes .. " / " .. source)
    end)
    previewSection:AddButton({ Label = "Disconnect change observer", Callback = function() subscription:Disconnect(); changeLabel:SetLabel("Observer disconnected") end })

    local buttonSection = components:CreateSection({ Name = "Actions", Column = 1 })
    buttonSection:AddButton({ Label = "Standard action", Callback = function() notice("Action completed", "A harmless showcase interaction.", "success") end })
    buttonSection:AddButton({ Label = "Accent action", Variant = "accent", Callback = function() controls.enabled:SetValue(not controls.enabled:GetValue()); overview:Select() end })
    buttonSection:AddButton({ Label = "Destructive variant", Variant = "destructive", Confirm = "Reset the preview caption?", Callback = function() controls.text:SetValue("Hello, Revenge"); notice("Caption reset", "Only the sample text changed.") end })
    buttonSection:AddButton({ Label = "Icon action", Variant = "icon", Icon = "+", Tooltip = "An icon-only action with a focusable target.", Callback = function() notice("Icon action", "The plus action was activated.") end })
    local disabled = buttonSection:AddButton({ Label = "Disabled action", Disabled = true })
    local loading = buttonSection:AddButton({ Label = "Loading action", Loading = true })
    buttonSection:AddButton({ Label = "Toggle loading / disabled states", Callback = function()
        controls.actionState = not controls.actionState; disabled:SetDisabled(not controls.actionState); loading:SetLoading(not controls.actionState)
    end })
    local check = buttonSection:AddCheckbox({ Id = "example.checked", Label = "Show sample caption", Default = true, Callback = function(v) previewText.Visible = v end })
    buttonSection:AddButton({ Label = "Read values", Callback = function()
        notice("Current values", "Enabled: " .. tostring(controls.enabled:GetValue()) .. " / caption: " .. controls.text:GetValue() .. " / checkbox: " .. tostring(check:GetValue()))
    end })

    local choice = components:CreateSection({ Name = "Selection", Column = 2 })
    choice:AddRadio({ Id = "example.align", Label = "Caption alignment", Options = { "Left", "Center", "Right" }, Default = "Center",
        Callback = function(v) if v ~= "" then previewText.TextXAlignment = Enum.TextXAlignment[v] end end })
    choice:AddSegmented({ Id = "example.density", Label = "Card style", Options = { "Soft", "Square" }, Default = "Soft",
        Callback = function(v) rounding.CornerRadius = UDim.new(0, v == "Square" and 2 or 12) end })
    choice:AddDropdown({ Id = "example.single", Label = "Sample category", Options = { "Design", "Code", "Research" }, Default = "Design",
        Callback = function(v) window:SetStatus("Category: " .. (v == "" and "None" or v)) end })
    local multi = choice:AddDropdown({ Id = "example.tags", Label = "Visible tags", Multi = true, Options = { "Design", "Code", "Research" }, Default = { "Design", "Code" } })
    choice:AddButton({ Label = "Change available options", Callback = function() multi:SetOptions({ "Design", "Code", "Audio", "Writing" }); notice("Options updated", "Selections keep the stable option order.") end })
    local empty = choice:AddDropdown({ Label = "Empty dropdown", Options = {} })
    choice:AddButton({ Label = "Populate empty dropdown", Callback = function() empty:SetOptions({ "Now available", "Another option" }); empty:SetValue("Now available") end })

    local numeric = inputs:CreateSection({ Name = "Numbers & color", Column = 1 })
    numeric:AddSlider({ Id = "example.decimal", Label = "Caption size", Min = 10, Max = 20, Step = 0.5, Default = 12, Unit = "pt", Callback = function(v) previewText.TextSize = v end })
    local range = numeric:AddRangeSlider({ Id = "example.range", Label = "Accepted range", Min = 0, Max = 100, Step = 5, Default = { 20, 80 }, Unit = "%",
        Callback = function(v) window:SetStatus("Range: " .. v[1] .. "–" .. v[2]) end })
    numeric:AddButton({ Label = "Validate an inverted range", Callback = function() local ok, err = range:SetValue({ 90, 10 }); notice("Validation result", ok and "Accepted" or err, "warning") end })
    numeric:AddColorPicker({ Id = "example.color", Label = "Caption color", Default = { Hex = "101115", Alpha = 1 },
        Presets = { "101115", "ECEEF4", "9A8CFF", "72B9F8" }, Callback = function(v) previewText.TextColor3 = Color3.fromHex(v.Hex); previewText.TextTransparency = 1 - v.Alpha end })
    local keyModes = numeric:AddKeybind({ Id = "example.hold", Label = "Hold shortcut", Default = { Key = "H", Mode = "hold" },
        OnTriggered = function(active) window:SetStatus(active and "H is held" or "H released") end })
    numeric:AddKeybind({ Label = "Always active", Default = { Key = "None", Mode = "always" } })
    numeric:AddKeybind({ Label = "Conflict example", Default = { Key = "H", Mode = "toggle" } })
    numeric:AddButton({ Label = "Set / clear binding", Callback = function() keyModes:SetValue({ Key = keyModes:GetValue().Key == "None" and "H" or "None", Mode = "hold" }) end })
    numeric:AddParagraph({ Label = "Tap a keybind for capture, mode, and clear actions. Escape cancels capture. Backspace clears. Conflicting keys show !. Bindings are suppressed while typing or a popup is open.", Height = 98 })

    local text = inputs:CreateSection({ Name = "Text & validation", Column = 2 })
    local validated = text:AddTextbox({ Id = "example.name", Label = "Display name", Placeholder = "At least 3 characters", Default = "Revenge",
        Validate = function(v) return #v >= 3, "Use at least 3 characters" end,
        OnSubmit = function(v) notice("Submitted", "Hello, " .. v, "success") end })
    text:AddButton({ Label = "Show validation error", Callback = function() validated:SetValue("x") end })
    text:AddButton({ Label = "Set / clear explicit error", Callback = function()
        controls.errorShown = not controls.errorShown; validated:SetError(controls.errorShown and "Example application error" or nil)
    end })
    text:AddTextbox({ Id = "example.notes", Label = "Multiline notes", Multiline = true, Default = "Keep notes here.\nProfiles restore these lines." })
    text:AddCode({ Label = "Code example", Code = 'local tab = window:CreateTab({ Name = "Hello" })\nlocal section = tab:CreateSection({ Name = "World" })', Height = 136 })

    local tableSection = data:CreateSection({ Name = "Searchable data", Column = 1 })
    local sampleRows = { { "Aurora", "Design", "12" }, { "Atlas", "Code", "7" }, { "Cedar", "Research", "21" }, { "Nova", "Design", "4" } }
    local tableControl = tableSection:AddTable({ Label = "Projects", Columns = { "Project", "Category", "Tasks" }, Rows = sampleRows,
        Callback = function(v) window:SetStatus("Selected project: " .. v) end })
    local filter = tableSection:AddDropdown({ Label = "Filter category", Options = { "All", "Design", "Code", "Research" }, Default = "All",
        Callback = function(v)
            local rows = {}; for _, row in ipairs(sampleRows) do if v == "All" or row[2] == v then table.insert(rows, row) end end
            tableControl:SetRows(rows)
        end })
    tableSection:AddButton({ Label = "Show empty table state", Callback = function() tableControl:SetRows({}) end })
    tableSection:AddButton({ Label = "Restore rows", Callback = function() filter:SetValue("All", true); tableControl:SetRows(sampleRows) end })

    local status = data:CreateSection({ Name = "Feedback & media", Column = 2 })
    local progress = status:AddProgress({ Id = "example.progress", Label = "Preparation", Default = 0.4 })
    status:AddSlider({ Label = "Progress value", Min = 0, Max = 1, Step = 0.05, Default = 0.4, Callback = function(v) progress:SetValue(v) end })
    status:AddSpinner({ Label = "Preparing sample" })
    status:AddImage({ Label = "Fit image", Image = "rbxasset://textures/ui/GuiImagePlaceholder.png", Height = 112, AspectRatio = 16 / 9, Fallback = "Your image fits here · 16:9" })
    status:AddImage({ Label = "Crop / fallback", Image = "rbxasset://textures/ui/GuiImagePlaceholder.png", Height = 90, Crop = true, Fallback = "Unavailable images have a readable fallback" })
    status:AddImage({ Label = "Missing image", Image = "", Height = 70, Fallback = "Image unavailable · readable fallback" })
    status:AddParagraph({ Label = "Table headers sort. Search filters real rows. The image component uses Fit by default and supports Crop; this showcase needs no external image asset.", Height = 84 })

    local feedback = overlays:CreateSection({ Name = "Notifications", Column = 1 })
    for _, kind in ipairs({ "info", "success", "warning", "error" }) do
        feedback:AddButton({ Label = "Show " .. kind, Callback = function() notice("Semantic " .. kind, "Dismiss with ×, or wait four seconds.", kind) end })
    end
    feedback:AddButton({ Label = "Notification with action", Callback = function()
        window:Notify({ Title = "Action available", Text = "Open the live preview.", Duration = 8, Action = { Label = "Open preview", Callback = function() overview:Select() end } })
    end })
    local tracked
    feedback:AddButton({ Label = "Create persistent progress notice", Callback = function()
        if tracked then tracked:Dismiss() end
        tracked = window:Notify({ Title = "Preparation", Text = "Advance or dismiss using the buttons below.", Duration = 0, Progress = 0.25 })
    end })
    feedback:AddButton({ Label = "Set notification progress", Callback = function() if tracked and not tracked.dead then tracked:SetProgress(0.8) end end })
    feedback:AddButton({ Label = "Dismiss tracked notification", Callback = function() if tracked then tracked:Dismiss() end end })

    local dialogs = overlays:CreateSection({ Name = "Dialogs & popovers", Column = 2 })
    dialogs:AddButton({ Label = "Confirmation dialog", Callback = function()
        window:Confirm({ Title = "Reset caption?", Text = "This changes only the preview.", Callback = function(yes) if yes then controls.text:SetValue("Hello, Revenge") end end })
    end })
    dialogs:AddButton({ Label = "General modal", Callback = function()
        local modal
        modal = window:Modal({ Title = "A useful little workspace", Text = "Modal content uses the same controls and live theme.", Height = 300,
            Build = function(sec)
                sec:AddTextbox({ Label = "Temporary note", Placeholder = "Not included in profiles" })
                sec:AddButton({ Label = "Close via modal handle", Callback = function() modal:Close() end })
            end })
    end })
    local popoverButton
    popoverButton = dialogs:AddButton({ Label = "Anchored popover", Callback = function()
        local handle
        handle = window:Popover(popoverButton:GetElement(), { Title = "Preview settings", Build = function(sec)
            sec:AddToggle({ Label = "Show caption", Default = previewText.Visible, Callback = function(v) previewText.Visible = v end })
            sec:AddButton({ Label = "Close via popover handle", Callback = function() handle:Close() end })
        end })
    end })
    local context
    context = dialogs:AddButton({ Label = "Open context menu", Callback = function()
        window:ContextMenu({ Anchor = context:GetElement(), Title = "Sample actions", Items = {
            { Label = "View preview", Callback = function() overview:Select() end },
            { Label = "Unavailable action", Disabled = true },
            { Label = "Close all popups", Callback = function() window:ClosePopup() end },
        } })
    end })
    dialogs:AddButton({ Label = "Restyle an open modal", Callback = function()
        window:Modal({ Title = "Live theme propagation", Text = "These controls and the open overlay update together.", Height = 220,
            Build = function(sec) sec:AddButton({ Label = "Apply Ocean theme", Callback = function() window:ApplyTheme("Ocean") end }) end })
    end })

    local arrangement = layouts:CreateSection({ Name = "Layout controls", Column = 1 })
    arrangement:AddButton({ Label = "One column", Callback = function() layouts:SetColumns(1) end })
    arrangement:AddButton({ Label = "Two columns", Callback = function() layouts:SetColumns(2) end })
    arrangement:AddButton({ Label = "Collapse sidebar to icons", Callback = function() window:SetSidebarCollapsed(true) end })
    arrangement:AddButton({ Label = "Restore labeled sidebar", Callback = function() window:SetSidebarCollapsed(false) end })
    arrangement:AddParagraph({ Label = "Resize from the lower-right corner. Columns stack automatically when narrow; navigation becomes an icon rail. Section headers collapse their content.", Height = 90 })
    local collapsible = layouts:CreateSection({ Name = "Collapsible section", Column = 2 })
    collapsible:AddParagraph({ Label = "This section can be collapsed from its header or the action beside it." })
    arrangement:AddButton({ Label = "Collapse section", Callback = function() collapsible:SetCollapsed(true) end })
    arrangement:AddButton({ Label = "Expand section", Callback = function() collapsible:SetCollapsed(false) end })
    local long = collapsible:AddToggle({ Label = "A deliberately long label to inspect available row space", Default = false,
        Tooltip = "Long labels are truncated; their full description is available here." })
    long:AddColorPicker({ Label = "Long-label tint" })
    local dynamic = collapsible:AddLabel({ Label = "Dynamic label" })
    arrangement:AddButton({ Label = "Set label / toggle visibility", Callback = function()
        controls.visible = not controls.visible; dynamic:SetLabel("Updated through SetLabel"); dynamic:SetVisible(controls.visible)
    end })
    local disposable = collapsible:AddLabel({ Label = "Disposable component" })
    arrangement:AddButton({ Label = "Destroy / recreate component", Callback = function()
        if disposable then disposable:Destroy(); disposable = nil else disposable = collapsible:AddLabel({ Label = "Recreated component" }) end
    end })

    window:CreateAppearancePanel(appearance)
    local themeInfo = appearance:CreateSection({ Name = "Theme behavior", Column = 2 })
    themeInfo:AddParagraph({ Label = "Presets, color tokens, font, scale, density, transparency, motion, and optional blur update existing controls. Reduced Motion is respected. Profiles include theme values.", Height = 104 })
    themeInfo:AddButton({ Label = "Read theme / preset names", Callback = function()
        notice("Theme API", "Accent #" .. window:GetTheme().Accent .. " / " .. table.concat(window:GetThemePresets(), ", "))
    end })
    themeInfo:AddButton({ Label = "Set accent directly", Callback = function() window:SetTheme({ Accent = "B5A5FF" }) end })
    themeInfo:AddButton({ Label = "Reset default theme", Callback = function() window:ResetTheme() end })
    window:CreateProfilesPanel(profileTab)
    local profileInfo = profileTab:CreateSection({ Name = "Profiles in practice", Column = 2 })
    profileInfo:AddParagraph({ Label = "Named profiles include persistent control IDs and theme settings. Storage is scoped to Revenge / Showcase. Memory profiles survive window recreation during this module session; they do not survive leaving Roblox.", Height = 118 })
    profileInfo:AddButton({ Label = "Save baseline / modify / restore", Callback = function()
        profiles:Save("Baseline", true); controls.size:SetValue(150); controls.text:SetValue("Modified")
        notice("Baseline saved", "Load Baseline in the Profiles panel to restore the preview.")
    end })
    profileInfo:AddButton({ Label = "Silent profile load", Callback = function()
        local ok, warnings = profiles:Load("Baseline", true)
        notice("Silent load", ok and "Values restored; application callbacks deliberately suppressed." or tostring(warnings))
    end })
    profileInfo:AddButton({ Label = "Malformed JSON example", Callback = function() local ok, err = profiles:Import("{broken"); notice("Import result", ok and "Imported" or err, "warning") end })

    local api = settings:CreateSection({ Name = "API & capabilities", Column = 1 })
    api:AddParagraph({ Label = "Clipboard copy: " .. tostring(caps.Clipboard) .. "\nClipboard paste: " .. tostring(caps.Paste) .. "\nStorage: " .. caps.Storage, Height = 76 })
    api:AddButton({ Label = "Copy sample text", Callback = function() window:Copy("Revenge " .. Revenge.Version) end })
    api:AddButton({ Label = "Paste / report availability", Callback = function() local text, err = window:Paste(); notice("Clipboard", text or err) end })
    api:AddButton({ Label = "Silent value update", Callback = function()
        controls.text:SetValue("Silent state", true); notice("Silent update", "Control value changed; the preview callback did not run.")
    end })
    api:AddButton({ Label = "Normal value update", Callback = function() controls.text:SetValue("Hello again") end })
    api:AddButton({ Label = "Rename / disable preview control", Callback = function()
        controls.disabled = not controls.disabled; controls.enabled:SetLabel(controls.disabled and "Preview locked" or "Enable preview"); controls.enabled:SetDisabled(controls.disabled)
    end })
    api:AddButton({ Label = "Set user / status / watermark", Callback = function()
        window:SetUser("@Revenge User"); window:SetStatus("Custom footer details"); window:SetWatermark("Revenge  /  Showcase", true)
    end })
    api:AddToggle({ Label = "Watermark", Default = false, Callback = function(v) window:SetWatermark("Revenge  /  Showcase", v) end })
    api:AddToggle({ Label = "Active-keybind panel", Default = false, Callback = function(v) window:SetKeybindPanel(v) end })
    api:AddButton({ Label = "Use RightControl menu key", Callback = function() window:SetMenuKey(Enum.KeyCode.RightControl); notice("Menu key changed", "RightControl now toggles the active window.") end })
    api:AddButton({ Label = "Restore Insert menu key", Callback = function() window:SetMenuKey(Enum.KeyCode.Insert) end })

    local lifecycle = settings:CreateSection({ Name = "Windows & lifecycle", Column = 2 })
    local companion
    lifecycle:AddButton({ Label = "Open independent control window", Callback = function()
        if companion then companion:Destroy() end
        companion = Revenge:CreateWindow({ Title = "Window controls", Parent = parent, Width = 390, Height = 400,
            Namespace = "Revenge", Project = "Companion", MenuKey = Enum.KeyCode.F7 })
        local sec = companion:CreateTab({ Name = "Controls", Columns = 1 }):CreateSection({ Name = "Main window" })
        sec:AddButton({ Label = "Hide main", Callback = function() window:SetVisible(false) end })
        sec:AddButton({ Label = "Show main", Callback = function() window:SetVisible(true) end })
        sec:AddButton({ Label = "Minimize main", Callback = function() window:SetMinimized(true) end })
        sec:AddButton({ Label = "Restore main", Callback = function() window:SetMinimized(false) end })
        sec:AddButton({ Label = "Destroy this companion", Confirm = true, Callback = function() companion:Destroy(); companion = nil end })
    end })
    lifecycle:AddButton({ Label = "Unload main / open recreation window", Variant = "destructive", Confirm = "Unload the main window and open a small recovery window?", Callback = function()
        local recovery = Revenge:CreateWindow({ Title = "Revenge unloaded", Parent = parent, Width = 380, Height = 290, Project = "Recovery" })
        local sec = recovery:CreateTab({ Name = "Recreate", Columns = 1 }):CreateSection({ Name = "Fresh start" })
        sec:AddParagraph({ Label = "The original window has been destroyed. Recreate it to check cleanup and session profile storage." })
        sec:AddButton({ Label = "Recreate showcase", Variant = "accent", Callback = function() recovery:Destroy(); build() end })
        if companion then companion:Destroy(); companion = nil end
        window:Destroy()
    end })
    lifecycle:AddParagraph({ Label = "Each window owns its input handlers, popup, theme, tasks, and controls. The companion can remain usable while the main window is hidden or minimized.", Height = 98 })

    overview:Select()
    window:SetWatermark("Revenge  /  Showcase", false)
    -- Autoload must run after all persistent IDs exist. This example leaves it opt-in.
    return window
end

build()
