--!nonstrict
-- Revenge 1.0.0 | Copyright (c) 2026 nosniy-games | MIT (full license in README.md)
-- Original implementation. No downloaded UI code or assets are required.

export type ChangeSource = "user" | "programmatic" | "profile"
export type ColorValue = { Hex: string, Alpha: number }
export type Binding = { Key: string, Mode: "toggle" | "hold" | "always" }
export type RangeValue = { number }
export type Subscription = { Disconnect: (self: Subscription) -> () }
export type CommonOptions = {
    Id: string?, Label: string?, Default: any?, Disabled: boolean?, Visible: boolean?,
    Tooltip: string?, Callback: ((any, ChangeSource) -> ())?,
    [string]: any,
}
export type Storage = { Read: (string) -> string?, Write: (string, string) -> () }
export type WindowOptions = {
    Title: string?, Subtitle: string?, Parent: Instance?, Namespace: string?, Project: string?,
    MenuKey: Enum.KeyCode?, Width: number?, Height: number?, Theme: { [string]: any }?,
    User: string?, Status: string?, Storage: Storage?, Autoload: string?,
}
export type Control = {
    SetValue: (self: Control, any, boolean?, ChangeSource?) -> (boolean, string?),
    GetValue: (self: Control) -> any, GetElement: (self: Control) -> GuiObject,
    SetDisabled: (self: Control, boolean) -> (), SetVisible: (self: Control, boolean) -> (),
    SetLabel: (self: Control, string) -> (), OnChanged: (self: Control, (any, ChangeSource) -> ()) -> Subscription,
    SetOptions: (self: Control, { string }) -> (), SetRows: (self: Control, { { string } }) -> (),
    SetLoading: (self: Control, boolean) -> (), SetError: (self: Control, string?) -> (),
    AddKeybind: (self: Control, CommonOptions) -> Control,
    AddColorPicker: (self: Control, CommonOptions) -> Control,
    AddSettings: (self: Control, (any) -> ()) -> Control, Destroy: (self: Control) -> (),
}

export type PopupHandle = { Close: (self: PopupHandle) -> () }
export type NotificationHandle = { Dismiss: (self: NotificationHandle) -> (), SetProgress: (self: NotificationHandle, number) -> () }
export type ProfileHandle = {
    List: (self: ProfileHandle) -> { string }, Save: (self: ProfileHandle, string, boolean?) -> (boolean, string?),
    Load: (self: ProfileHandle, string, boolean?) -> (boolean, ({ string } | string)?),
    Rename: (self: ProfileHandle, string, string) -> (boolean, string?), Delete: (self: ProfileHandle, string, boolean?) -> (boolean, string?),
    Export: (self: ProfileHandle, string?) -> (string?, string?), Import: (self: ProfileHandle, string, boolean?) -> (boolean, string?),
    SetAutosave: (self: ProfileHandle, string?, number?) -> (), SetAutoload: (self: ProfileHandle, string?) -> (),
    Autoload: (self: ProfileHandle, boolean?) -> (boolean, ({ string } | string)?),
}
export type SectionHandle = {
    SetCollapsed: (self: SectionHandle, boolean) -> (),
    AddButton: (self: SectionHandle, CommonOptions) -> Control, AddToggle: (self: SectionHandle, CommonOptions) -> Control,
    AddCheckbox: (self: SectionHandle, CommonOptions) -> Control, AddRadio: (self: SectionHandle, CommonOptions) -> Control,
    AddSegmented: (self: SectionHandle, CommonOptions) -> Control, AddSlider: (self: SectionHandle, CommonOptions) -> Control,
    AddRangeSlider: (self: SectionHandle, CommonOptions) -> Control, AddTextbox: (self: SectionHandle, CommonOptions) -> Control,
    AddDropdown: (self: SectionHandle, CommonOptions) -> Control, AddColorPicker: (self: SectionHandle, CommonOptions) -> Control,
    AddKeybind: (self: SectionHandle, CommonOptions) -> Control, AddLabel: (self: SectionHandle, CommonOptions) -> Control,
    AddParagraph: (self: SectionHandle, CommonOptions) -> Control, AddDivider: (self: SectionHandle, CommonOptions?) -> Control,
    AddCode: (self: SectionHandle, CommonOptions) -> Control, AddProgress: (self: SectionHandle, CommonOptions) -> Control,
    AddSpinner: (self: SectionHandle, CommonOptions) -> Control, AddImage: (self: SectionHandle, CommonOptions) -> Control,
    AddTable: (self: SectionHandle, CommonOptions) -> Control,
}
export type TabHandle = {
    Select: (self: TabHandle) -> (), SetColumns: (self: TabHandle, number) -> (),
    CreateSubTab: (self: TabHandle, { Name: string, Columns: number? }) -> TabHandle,
    CreateSection: (self: TabHandle, { Name: string, Column: number?, Collapsed: boolean? }) -> SectionHandle,
}
export type WindowHandle = {
    CreateTab: (self: WindowHandle, { Name: string, Columns: number? }) -> TabHandle, AddCategory: (self: WindowHandle, string) -> (),
    SetVisible: (self: WindowHandle, boolean) -> (), SetMinimized: (self: WindowHandle, boolean) -> (),
    SetSidebarCollapsed: (self: WindowHandle, boolean) -> (), SetMenuKey: (self: WindowHandle, Enum.KeyCode) -> (),
    SetStatus: (self: WindowHandle, string) -> (), SetUser: (self: WindowHandle, string) -> (),
    SetWatermark: (self: WindowHandle, string, boolean?) -> (), SetKeybindPanel: (self: WindowHandle, boolean) -> (),
    GetCapabilities: (self: WindowHandle) -> { [string]: any }, Copy: (self: WindowHandle, string) -> boolean,
    Paste: (self: WindowHandle) -> (string?, string?), Search: (self: WindowHandle, string) -> { Control },
    GetTheme: (self: WindowHandle) -> { [string]: any }, SetTheme: (self: WindowHandle, { [string]: any }) -> (),
    GetThemePresets: (self: WindowHandle) -> { string }, ApplyTheme: (self: WindowHandle, string) -> (), ResetTheme: (self: WindowHandle) -> (),
    GetProfiles: (self: WindowHandle) -> ProfileHandle, ClosePopup: (self: WindowHandle) -> (),
    Modal: (self: WindowHandle, { [string]: any }) -> PopupHandle, Confirm: (self: WindowHandle, { [string]: any }) -> (),
    Popover: (self: WindowHandle, GuiObject, { [string]: any }) -> PopupHandle, ContextMenu: (self: WindowHandle, { [string]: any }) -> (),
    Notify: (self: WindowHandle, { [string]: any }) -> NotificationHandle,
    CreateAppearancePanel: (self: WindowHandle, TabHandle) -> SectionHandle,
    CreateProfilesPanel: (self: WindowHandle, TabHandle) -> SectionHandle, Destroy: (self: WindowHandle) -> (),
}

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local GS = game:GetService("GuiService")
local TS = game:GetService("TweenService")
local HS = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Revenge = { Version = "1.0.0" }
local Window, Tab, Section, Control, Profiles = {}, {}, {}, {}, {}
Window.__index, Tab.__index, Section.__index, Control.__index, Profiles.__index = Window, Tab, Section, Control, Profiles
local activeWindow
local memoryStorage = {}
local nextWindow = 0
local defaults = {
    Window = "101115", Sidebar = "0C0D11", Section = "17181E", Control = "1D1F27",
    Border = "292C36", Text = "ECEEF4", Secondary = "A0A5B5", Muted = "737A8B",
    Accent = "9A8CFF", Danger = "F07586", Success = "70CBA5", Warning = "E9BB70",
    Font = "Gotham", Scale = 1, Density = 1, Animation = 0.15, Transparency = 0, Blur = 0,
}
local themeRanges = { Scale = { 0.65, 1.5 }, Density = { 0.85, 1.25 }, Animation = { 0, 0.3 }, Transparency = { 0, 0.35 }, Blur = { 0, 24 } }
local presets = {
    Violet = {}, Ocean = { Accent = "72B9F8", Window = "10151C", Section = "17202B" },
    Sage = { Accent = "91C5A3", Window = "111714", Section = "19221C" },
    Rose = { Accent = "ECA0B9", Window = "191219", Section = "231B23" },
    Graphite = { Accent = "BEC6D8", Window = "121316", Section = "1B1D22" },
}
local function clone(v)
    if type(v) ~= "table" then return v end
    local t = {}; for k, x in pairs(v) do t[k] = clone(x) end; return t
end
local function equal(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for k, v in pairs(a) do if not equal(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end; return true
end
local function safe(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, err = pcall(fn, ...); if not ok then warn("[Revenge callback] " .. tostring(err)) end
end
local function finite(v) return type(v) == "number" and v == v and math.abs(v) < math.huge end
local function hex(v)
    if typeof(v) == "Color3" then return v:ToHex():upper() end
    if type(v) ~= "string" then return nil end
    v = v:gsub("#", ""):upper()
    if #v == 3 then v = v:gsub("(.)", "%1%1") end
    return (#v == 6 and v:match("^%x+$")) and v or nil
end
local function validThemeValue(k, v)
    if defaults[k] == nil then return false end
    if k == "Font" then return v == "Gotham" or v == "SourceSans" or v == "Code" end
    if type(defaults[k]) == "string" then return hex(v) ~= nil end
    local r = themeRanges[k]; return finite(v) and r ~= nil and v >= r[1] and v <= r[2]
end
local function color(v) return Color3.fromHex(v) end
local function name(input)
    if input.KeyCode ~= Enum.KeyCode.Unknown then return input.KeyCode.Name end
    return input.UserInputType.Name
end
local function pointer(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function scope()
    local s = { connections = {}, tasks = {}, tweens = {}, dead = false }
    function s:connect(signal, fn)
        local c = signal:Connect(function(...) if not self.dead then fn(...) end end)
        table.insert(self.connections, c); return c
    end
    function s:delay(seconds, fn)
        local t; t = task.delay(seconds, function() self.tasks[t] = nil; if not self.dead then fn() end end)
        self.tasks[t] = true; return t
    end
    function s:destroy()
        if self.dead then return end; self.dead = true
        for _, c in ipairs(self.connections) do c:Disconnect() end
        for t in pairs(self.tasks) do pcall(task.cancel, t) end
        for _, tw in pairs(self.tweens) do tw:Cancel() end
        table.clear(self.connections); table.clear(self.tasks); table.clear(self.tweens)
    end
    return s
end
local function create(class, props, parent)
    local i = Instance.new(class)
    for k, v in pairs(props or {}) do i[k] = v end
    i.Parent = parent; return i
end
local function corner(i, r) create("UICorner", { CornerRadius = UDim.new(0, r or 6) }, i) end
local function padding(i, n)
    create("UIPadding", { PaddingLeft = UDim.new(0, n), PaddingRight = UDim.new(0, n),
        PaddingTop = UDim.new(0, n), PaddingBottom = UDim.new(0, n) }, i)
end
local function list(i, gap, horizontal)
    return create("UIListLayout", { Padding = UDim.new(0, gap or 0), SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical }, i)
end
local function contains(i, p)
    local a, b = i.AbsolutePosition, i.AbsoluteSize
    return p.X >= a.X and p.X <= a.X + b.X and p.Y >= a.Y and p.Y <= a.Y + b.Y
end
local function scroll(parent)
    return create("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
        ScrollingDirection = Enum.ScrollingDirection.Y, ClipsDescendants = true }, parent)
end

-- Styling, focus, and input are owned by one window; there are no RenderStepped loops.
function Window:_bind(i, property, token, transform)
    self.styledInstances = self.styledInstances or {}
    if not self.styledInstances[i] then
        self.styledInstances[i] = i.Destroying:Connect(function()
            for index = #self.styles, 1, -1 do if self.styles[index][1] == i then table.remove(self.styles, index) end end
            self.styledInstances[i] = nil
        end)
    end
    table.insert(self.styles, { i, property, token, transform })
    local v = self.theme[token]; i[property] = transform and transform(v) or (hex(v) and color(v) or v)
end
function Window:_frame(parent, token, size)
    local f = create("Frame", { BorderSizePixel = 0, Size = size or UDim2.fromScale(1, 1) }, parent)
    self:_bind(f, "BackgroundColor3", token or "Section")
    self:_bind(f, "BackgroundTransparency", "Transparency"); return f
end
function Window:_text(parent, text, size, token)
    local t = create("TextLabel", { BackgroundTransparency = 1, Text = text or "", TextSize = size or 12,
        Size = UDim2.new(1, 0, 0, 20), TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, BorderSizePixel = 0 }, parent)
    self:_bind(t, "TextColor3", token or "Text")
    self:_bind(t, "Font", "Font", function(v) return Enum.Font[v] end); return t
end
function Window:_stroke(i, token)
    local s = create("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, i)
    self:_bind(s, "Color", token or "Border"); return s
end
function Window:_animate(i, props, owner)
    owner = owner or self.scope
    if owner.dead then return end
    if owner.tweens[i] then owner.tweens[i]:Cancel() end
    local duration = self.theme.Animation
    local ok, reduced = pcall(function() return GS.ReducedMotionEnabled end)
    if duration == 0 or (ok and reduced) then for k, v in pairs(props) do i[k] = v end; return end
    local tw = TS:Create(i, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    owner.tweens[i] = tw; tw:Play()
end
function Window:_unstyle(instance, property)
    for index = #self.styles, 1, -1 do
        local entry = self.styles[index]
        if entry[1] == instance and entry[2] == property then table.remove(self.styles, index) end
    end
end
function Window:_button(parent, text, fn, owner, variant)
    owner = owner or self.scope
    local b = create("TextButton", { Text = text or "", TextSize = 12, AutoButtonColor = false,
        Size = UDim2.new(1, 0, 0, 28), BorderSizePixel = 0, Selectable = true }, parent)
    corner(b, 5)
    local role = variant == "accent" and "Accent" or (variant == "destructive" and "Danger" or "Control")
    self:_bind(b, "BackgroundColor3", role)
    self:_bind(b, "BackgroundTransparency", "Transparency")
    self:_bind(b, "TextColor3", (role == "Accent" or role == "Danger") and "Sidebar" or "Text")
    self:_bind(b, "Font", "Font", function(v) return Enum.Font[v] end)
    local stroke = self:_stroke(b)
    owner:connect(b.MouseEnter, function() self:_animate(stroke, { Color = color(self.theme.Accent) }, owner) end)
    owner:connect(b.MouseLeave, function() if GS.SelectedObject ~= b then self:_animate(stroke, { Color = color(self.theme.Border) }, owner) end end)
    owner:connect(b.InputBegan, function(i) if pointer(i) then activeWindow = self; self:_animate(stroke, { Thickness = 2 }, owner) end end)
    owner:connect(b.InputEnded, function(i) if pointer(i) then self:_animate(stroke, { Thickness = 1 }, owner) end end)
    owner:connect(b.SelectionGained, function() stroke.Color = color(self.theme.Accent) end)
    owner:connect(b.SelectionLost, function() stroke.Color = color(self.theme.Border) end)
    owner:connect(b.Activated, function() activeWindow = self; safe(fn) end)
    return b
end
function Window:_input(parent, text, owner)
    local b = create("TextBox", { Text = text or "", PlaceholderText = "Enter value", ClearTextOnFocus = false,
        TextSize = 12, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 28), Selectable = true,
        TextXAlignment = Enum.TextXAlignment.Left }, parent)
    corner(b, 5); padding(b, 7)
    self:_bind(b, "BackgroundColor3", "Control"); self:_bind(b, "BackgroundTransparency", "Transparency")
    self:_bind(b, "TextColor3", "Text"); self:_bind(b, "PlaceholderColor3", "Muted")
    self:_bind(b, "Font", "Font", function(v) return Enum.Font[v] end)
    local s = self:_stroke(b)
    owner = owner or self.scope
    owner:connect(b.Focused, function() activeWindow = self; s.Color = color(self.theme.Accent) end)
    owner:connect(b.FocusLost, function() s.Color = color(self.theme.Border) end)
    return b
end
function Window:_startDrag(i, update, owner)
    if self.drag or self.capture then return end
    self.drag = { input = i, update = update, owner = owner or self.scope }
    for _, tab in ipairs(self.tabs) do if tab.page then tab.page.ScrollingEnabled = false end end
    update(Vector2.new(i.Position.X, i.Position.Y) / self.theme.Scale)
end
function Window:_stopDrag()
    self.drag = nil
    for _, tab in ipairs(self.tabs) do if tab.page then tab.page.ScrollingEnabled = true end end
end
function Window:_viewport()
    return self.screen.AbsoluteSize / self.theme.Scale
end
function Window:_clamp()
    if self.dead then return end
    local v = self:_viewport()
    local width = math.clamp(self.width, math.min(340, v.X - 16), math.max(1, v.X - 16))
    local height = math.clamp(self.height, math.min(260, v.Y - 16), math.max(1, v.Y - 16))
    self.main.Size = UDim2.fromOffset(width, self.minimized and 44 or height)
    local p = self.main.Position
    self.main.Position = UDim2.fromOffset(math.clamp(p.X.Offset, 8, math.max(8, v.X - width - 8)),
        math.clamp(p.Y.Offset, 8, math.max(8, v.Y - (self.minimized and 44 or height) - 8)))
    local rail = self.rail or width < 620
    self.sidebar.Size = UDim2.new(0, rail and 54 or 184, 1, -74)
    self.content.Position = UDim2.fromOffset(rail and 66 or 196, 54)
    self.content.Size = UDim2.new(1, rail and -78 or -208, 1, -86)
    for _, t in ipairs(self.tabs) do
        if t.nav then t.nav.Text = rail and "" or t.Name; t.icon.Visible = true end
    end
    for _, c in ipairs(self.categories) do c.Visible = not rail end
    self.footer.Visible = not self.minimized
    self.sidebar.Visible = not self.minimized; self.content.Visible = not self.minimized
    self.resize.Visible = not self.minimized
    for _, t in ipairs(self.tabs) do t:_layout() end
end

function Revenge:CreateWindow(options: WindowOptions?)
    local o = options or {}; nextWindow += 1
    for _, value in ipairs({ o.Namespace or "Revenge", o.Project or "Default" }) do
        assert(type(value) == "string" and #value >= 1 and #value <= 64 and not value:match("[/%c]"), "Namespace and Project must be 1–64 printable bytes without /")
    end
    local parent = o.Parent
    if not parent then
        assert(Players.LocalPlayer, "Revenge must run on a client; pass Parent or use a LocalScript")
        parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    end
    assert(typeof(parent) == "Instance", "Parent must be an Instance")
    local self = setmetatable({ scope = scope(), styles = {}, tabs = {}, categories = {}, controls = {}, ids = {},
        theme = clone(defaults), width = o.Width or 820, height = o.Height or 560, rail = false,
        menuKey = o.MenuKey or Enum.KeyCode.Insert, keybinds = {}, recent = {}, notifications = {},
        namespace = o.Namespace or "Revenge", project = o.Project or "Default", dead = false }, Window)
    self.screen = create("ScreenGui", { Name = "Revenge_" .. nextWindow, ResetOnSpawn = false,
        IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 50 + nextWindow }, parent)
    self.canvas = create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, self.screen)
    self.scaleObject = create("UIScale", { Scale = 1 }, self.canvas)
    self.main = self:_frame(self.canvas, "Window", UDim2.fromOffset(self.width, self.height)); corner(self.main, 12); self:_stroke(self.main)
    self.main.Active = true
    local titlebar = self:_frame(self.main, "Window", UDim2.new(1, -8, 0, 42)); titlebar.Position = UDim2.fromOffset(4, 2); corner(titlebar, 10)
    local brand = self:_text(titlebar, o.Title or "Revenge", 17); brand.Position = UDim2.fromOffset(16, 2); brand.Size = UDim2.new(1, -160, 0, 22)
    local subtitle = self:_text(titlebar, o.Subtitle or "INTERFACE LIBRARY  /  1.0", 10, "Muted"); subtitle.Position = UDim2.fromOffset(16, 23); subtitle.Size = UDim2.new(1, -160, 0, 16)
    local rail = self:_button(titlebar, "≡", function() self:SetSidebarCollapsed(not self.rail) end); rail.Position = UDim2.new(1, -112, 0, 8); rail.Size = UDim2.fromOffset(28, 26)
    local mini = self:_button(titlebar, "−", function() self:SetMinimized(not self.minimized) end); mini.Position = UDim2.new(1, -76, 0, 8); mini.Size = UDim2.fromOffset(28, 26)
    local close = self:_button(titlebar, "×", function() self:SetVisible(false) end); close.Position = UDim2.new(1, -40, 0, 8); close.Size = UDim2.fromOffset(28, 26)
    self.sidebar = self:_frame(self.main, "Sidebar"); self.sidebar.Position = UDim2.fromOffset(0, 48); corner(self.sidebar, 8)
    self.navScroll = scroll(self.sidebar); padding(self.navScroll, 10); list(self.navScroll, 5)
    self.content = create("Frame", { BackgroundTransparency = 1 }, self.main)
    self.search = self:_input(self.content, ""); self.search.PlaceholderText = "Search controls…"; self.search.Size = UDim2.new(1, 0, 0, 30)
    self.body = create("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 1, -40) }, self.content)
    self.footer = self:_text(self.main, "", 10, "Muted"); self.footer.Position = UDim2.new(0, 14, 1, -25); self.footer.Size = UDim2.new(1, -42, 0, 18)
    self.user, self.status = o.User or "@Revenge", o.Status or "Ready"
    self:SetStatus(self.status)
    self.resize = self:_button(self.main, "⌟", function() end); self.resize.Position = UDim2.new(1, -24, 1, -24); self.resize.Size = UDim2.fromOffset(20, 20)
    self.overlays = create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 20 }, self.canvas)
    self.toasts = create("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -18),
        Size = UDim2.new(0, 286, 1, -36), ZIndex = 30 }, self.canvas)
    local toastList = list(self.toasts, 8); toastList.VerticalAlignment = Enum.VerticalAlignment.Bottom
    self.watermark = self:_text(self.canvas, "Revenge", 11, "Secondary"); self.watermark.Position = UDim2.fromOffset(16, 12); self.watermark.Visible = false
    self.keyPanel = self:_frame(self.canvas, "Section", UDim2.fromOffset(184, 26)); self.keyPanel.Position = UDim2.fromOffset(16, 42); corner(self.keyPanel, 6); self:_stroke(self.keyPanel)
    self.keyText = self:_text(self.keyPanel, "ACTIVE BINDS", 10, "Secondary"); self.keyText.Position = UDim2.fromOffset(10, 3); self.keyText.Size = UDim2.new(1, -20, 1, -6); self.keyText.TextYAlignment = Enum.TextYAlignment.Top
    self.keyPanel.Visible = false
    self.profile = setmetatable({ window = self, scope = scope(), storage = o.Storage, names = {}, autoload = o.Autoload }, Profiles)
    self.profile:_init()
    self.scope:connect(titlebar.InputBegan, function(i)
        if not pointer(i) then return end
        local p = Vector2.new(i.Position.X, i.Position.Y)
        if contains(rail, p) or contains(mini, p) or contains(close, p) then return end
        local origin, start = self.main.Position, p / self.theme.Scale
        self:_startDrag(i, function(pos) self.main.Position = UDim2.fromOffset(origin.X.Offset + pos.X - start.X, origin.Y.Offset + pos.Y - start.Y); self:_clamp() end)
    end)
    self.scope:connect(self.resize.InputBegan, function(i)
        if not pointer(i) then return end
        local start = Vector2.new(i.Position.X, i.Position.Y) / self.theme.Scale
        local size = self.main.AbsoluteSize / self.theme.Scale
        self:_startDrag(i, function(pos) self.width = math.max(340, size.X + pos.X - start.X); self.height = math.max(260, size.Y + pos.Y - start.Y); self:_clamp() end)
    end)
    self.scope:connect(UIS.InputChanged, function(i)
        if self.drag and not self.drag.owner.dead and (i == self.drag.input or i.UserInputType == Enum.UserInputType.MouseMovement) then
            self.drag.update(Vector2.new(i.Position.X, i.Position.Y) / self.theme.Scale)
        end
    end)
    self.scope:connect(UIS.InputEnded, function(i)
        if self.drag and (i == self.drag.input or i.UserInputType == Enum.UserInputType.MouseButton1) then self:_stopDrag() end
        for _, b in ipairs(self.keybinds) do
            if not b.dead and b.value.Mode == "hold" and b.value.Key == name(i) and b.active then b:_activate(false) end
        end
    end)
    self.scope:connect(UIS.InputBegan, function(i, processed) self:_inputBegan(i, processed) end)
    self.scope:connect(self.search.Focused, function() self:Search(self.search.Text) end)
    self.scope:connect(self.search:GetPropertyChangedSignal("Text"), function()
        if UIS:GetFocusedTextBox() == self.search then self:Search(self.search.Text) end
    end)
    self.scope:connect(self.screen:GetPropertyChangedSignal("AbsoluteSize"), function()
        local v = self.screen.AbsoluteSize; self.canvas.Size = UDim2.fromOffset(v.X / self.theme.Scale, v.Y / self.theme.Scale)
        self:ClosePopup(); self:_clamp()
    end)
    self.scope:connect(self.screen.Destroying, function() self:Destroy() end)
    self.scope:connect(self.main.InputBegan, function(i) if pointer(i) then activeWindow = self end end)
    self.scope:connect(self.main:GetPropertyChangedSignal("AbsolutePosition"), function() if self.popup then self:ClosePopup() end end)
    self:SetTheme(o.Theme or {})
    local v = self:_viewport(); self.main.Position = UDim2.fromOffset((v.X - self.width) / 2, (v.Y - self.height) / 2); self:_clamp()
    activeWindow = self
    return self
end

function Window:_inputBegan(i, processed)
    if self.dead then return end
    local k = name(i)
    if self.capture then
        if k == "Escape" then local binding = self.capture; self.capture = nil; binding:_render(); self:SetStatus("Binding canceled"); return end
        if k == "Backspace" or k == "Delete" then k = "None" end
        local b = self.capture; self.capture = nil
        b:SetValue({ Key = k, Mode = b.value.Mode }, false, "user"); self:SetStatus("Binding updated"); return
    end
    if k == "Escape" and self.popup and activeWindow == self then self:ClosePopup(); return end
    if self.popup and activeWindow == self and pointer(i) then
        local p = Vector2.new(i.Position.X, i.Position.Y)
        if not contains(self.popup.frame, p) and not (self.popup.anchor and contains(self.popup.anchor, p)) then self:ClosePopup(); return end
    end
    local focused = UIS:GetFocusedTextBox()
    if focused then return end
    if not processed and i.KeyCode == self.menuKey and activeWindow == self then self:SetVisible(not self.main.Visible); return end
    if k == "Tab" and activeWindow == self and self.main.Visible then
        local targets = {}
        for _, obj in ipairs(self.main:GetDescendants()) do
            if obj:IsA("GuiButton") or obj:IsA("TextBox") then
                local visible, p = true, obj
                while p and p ~= self.main do if p:IsA("GuiObject") and not p.Visible then visible = false end; p = p.Parent end
                if visible and obj.Selectable and obj.Interactable then table.insert(targets, obj) end
            end
        end
        table.sort(targets, function(a, b)
            if math.abs(a.AbsolutePosition.Y - b.AbsolutePosition.Y) > 4 then return a.AbsolutePosition.Y < b.AbsolutePosition.Y end
            return a.AbsolutePosition.X < b.AbsolutePosition.X
        end)
        if #targets > 0 then
            local at = table.find(targets, GS.SelectedObject) or 0
            local backwards = UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift)
            GS.SelectedObject = targets[((at - 1 + (backwards and -1 or 1)) % #targets) + 1]
        end; return
    end
    if processed or self.popup then return end
    for _, b in ipairs(self.keybinds) do
        if not b.dead and not b.disabled and b.value.Key == k and b.value.Mode ~= "always" then
            b:_activate(b.value.Mode == "hold" or not b.active)
        end
    end
end

function Window:SetVisible(value)
    self.main.Visible = value == true
    if self.blur then self.blur.Enabled = self.main.Visible and not self.minimized end
    if not value then self:ClosePopup(); self:_stopDrag() end
end
function Window:SetMinimized(value) self.minimized = value == true; if self.blur then self.blur.Enabled = not self.minimized and self.main.Visible end; self:ClosePopup(); self:_clamp() end
function Window:SetSidebarCollapsed(value) self.rail = value == true; self:_clamp() end
function Window:SetMenuKey(key) assert(typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode, "Menu key must be KeyCode"); self.menuKey = key; self:_refreshKeys() end
function Window:SetStatus(text) self.status = tostring(text); self.footer.Text = self.user .. "   /   " .. self.status end
function Window:SetUser(text) self.user = tostring(text); self:SetStatus(self.status) end
function Window:SetWatermark(text, visible) self.watermark.Text = tostring(text); self.watermark.Visible = visible ~= false end
function Window:SetKeybindPanel(visible) self.keyPanel.Visible = visible == true; self:_refreshKeys() end
function Window:_refreshKeys()
    local lines = { "ACTIVE BINDS" }
    for _, b in ipairs(self.keybinds) do
        if not b.dead and b.active and not b.disabled then table.insert(lines, b.label .. "  [" .. b.value.Key .. "]") end
    end
    self.keyText.Text = table.concat(lines, "\n"); self.keyPanel.Size = UDim2.fromOffset(184, 14 + #lines * 17)
    for _, b in ipairs(self.keybinds) do if not b.dead and b.render then b.render() end end
end
function Window:GetCapabilities()
    local env = getfenv()
    return { Clipboard = type(env.setclipboard) == "function", Paste = type(env.getclipboard) == "function",
        Persistence = self.profile.storage ~= nil, Storage = self.profile.storage and "Adapter" or "Memory (this session only)",
        Loadstring = type(env.loadstring) == "function", Filesystem = type(env.readfile) == "function" and type(env.writefile) == "function" }
end
function Window:Copy(text)
    local fn = getfenv().setclipboard
    if type(fn) ~= "function" then self:Notify({ Title = "Clipboard unavailable", Text = "Select and copy the text field manually.", Type = "warning" }); return false end
    local ok = pcall(fn, tostring(text)); if not ok then self:SetStatus("Clipboard copy failed; select and copy the text manually.") end; return ok
end
function Window:Paste()
    local fn = getfenv().getclipboard
    if type(fn) ~= "function" then return nil, "Clipboard reading is unavailable; paste into the text field manually." end
    local ok, result = pcall(fn); if ok and type(result) == "string" then return result end
    return nil, "Clipboard reading failed"
end
function Window:GetTheme() return clone(self.theme) end
function Window:GetThemePresets() return { "Violet", "Ocean", "Sage", "Rose", "Graphite" } end
function Window:SetTheme(changes)
    assert(type(changes) == "table", "Theme must be a table")
    local candidate = clone(self.theme)
    for k, v in pairs(changes) do
        assert(defaults[k] ~= nil, "Unknown theme token: " .. tostring(k))
        if k == "Font" then assert(v == "Gotham" or v == "SourceSans" or v == "Code", "Font: Gotham, SourceSans or Code")
        elseif type(defaults[k]) == "string" then v = hex(v); assert(v, "Invalid theme color: " .. k)
        else
            assert(finite(v), "Theme number must be finite: " .. k)
            local r = themeRanges[k]; assert(v >= r[1] and v <= r[2], "Theme token out of range: " .. k)
        end
        candidate[k] = v
    end
    self.theme = candidate
    local alive = {}
    for _, entry in ipairs(self.styles) do
        local i, prop, token, transform = unpack(entry)
        if i.Parent then
            local v = self.theme[token]; i[prop] = transform and transform(v) or (hex(v) and color(v) or v)
            table.insert(alive, entry)
        end
    end
    self.styles = alive
    self.scaleObject.Scale = self.theme.Scale
    local v = self.screen.AbsoluteSize; self.canvas.Size = UDim2.fromOffset(v.X / self.theme.Scale, v.Y / self.theme.Scale)
    if self.theme.Blur > 0 then
        if not self.blur then self.blur = create("BlurEffect", { Name = self.screen.Name .. "_Blur" }, Lighting) end
        self.blur.Size = self.theme.Blur; self.blur.Enabled = self.main.Visible and not self.minimized
    elseif self.blur then self.blur:Destroy(); self.blur = nil end
    for _, c in ipairs(self.controls) do
        if not c.dead then
            if not c.attachment then c.row.Size = UDim2.new(1, 0, 0, (c.height or 36) * self.theme.Density) end
            c:_render(); c:_layoutAttachments()
        end
    end
    for token, control in pairs(self.appearanceBindings or {}) do
        if not control.dead then
            local value = self.theme[token]
            control:SetValue(control.kind == "ColorPicker" and { Hex = value, Alpha = 1 } or value, true)
        end
    end
    if self.popup and self.popup.update then self.popup.update() end
    for _, t in ipairs(self.tabs) do
        if t.nav then
            local selected = self.selected == t or (self.selected and self.selected.parent == t)
            t.nav.BackgroundColor3 = color(self.theme[selected and "Section" or "Sidebar"])
            t.nav.TextColor3 = color(self.theme[selected and "Accent" or "Secondary"])
        end
    end
    self:_clamp()
end
function Window:ApplyTheme(name) assert(presets[name], "Unknown preset"); local t = clone(defaults); for k, v in pairs(presets[name]) do t[k] = v end; self:SetTheme(t) end
function Window:ResetTheme() self:SetTheme(clone(defaults)) end
function Window:GetProfiles() return self.profile end

-- Navigation and columns.
function Window:AddCategory(name)
    local c = self:_text(self.navScroll, tostring(name):upper(), 9, "Muted")
    c.Size = UDim2.new(1, 0, 0, 24); c.LayoutOrder = #self.navScroll:GetChildren(); table.insert(self.categories, c); self:_clamp()
end
function Window:CreateTab(o)
    o = o or {}; local tab = setmetatable({ window = self, Name = o.Name or "Tab", sections = {}, children = {}, Columns = o.Columns or 2 }, Tab)
    local nav = self:_button(self.navScroll, tab.Name, function() tab:Select() end)
    nav.TextXAlignment = Enum.TextXAlignment.Left; padding(nav, 30); nav.Size = UDim2.new(1, 0, 0, 34); nav.LayoutOrder = #self.navScroll:GetChildren()
    tab.nav = nav
    -- Locally drawn line icons; no image permission or asset availability dependency.
    tab.icon = create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(-20, 3) }, nav)
    local motif = (#self.tabs % 5) + 1
    local function line(x, y, width, height, rotation)
        local f = self:_frame(tab.icon, "Secondary", UDim2.fromOffset(width, height)); f.Position = UDim2.fromOffset(x, y); f.Rotation = rotation or 0; corner(f, 1)
    end
    if motif == 1 then
        for x = 0, 1 do for y = 0, 1 do
            local f = create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(5, 5), Position = UDim2.fromOffset(x * 8, y * 8) }, tab.icon); self:_stroke(f, "Secondary"); corner(f, 1)
        end end
    elseif motif == 2 then
        for y = 0, 2 do line(0, 2 + y * 5, 14, 1); line(y % 2 == 0 and 3 or 9, y * 5, 2, 5) end
    elseif motif == 3 then
        line(1, 2, 6, 1, -40); line(1, 7, 6, 1, 40); line(8, 2, 6, 1, 40); line(8, 7, 6, 1, -40)
    elseif motif == 4 then
        line(0, 0, 5, 13); line(8, 0, 5, 6); line(8, 8, 5, 5)
    else
        line(0, 3, 14, 1); line(0, 12, 14, 1); line(0, 3, 1, 10); line(13, 3, 1, 10); line(1, 0, 6, 1)
    end
    tab.page = scroll(self.body); tab.page.Visible = false; padding(tab.page, 2)
    tab.columns = {}
    for index = 1, 2 do
        local col = create("Frame", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(0.5, -7, 0, 0) }, tab.page)
        list(col, 12); tab.columns[index] = col
    end
    table.insert(self.tabs, tab)
    self.scope:connect(tab.page:GetPropertyChangedSignal("AbsoluteSize"), function() tab:_layout() end)
    self.scope:connect(tab.page:GetPropertyChangedSignal("CanvasPosition"), function() if self.popup and self.popup.anchor then self:ClosePopup() end end)
    if not self.selected then tab:Select() end
    self:_clamp(); return tab
end
function Tab:Select()
    local w = self.window; w:ClosePopup()
    for _, t in ipairs(w.tabs) do
        t.page.Visible = t == self
        if t.nav then t.nav.BackgroundColor3 = color(w.theme[t == self and "Section" or "Sidebar"]); t.nav.TextColor3 = color(w.theme[t == self and "Accent" or "Secondary"]) end
    end
    if self.parent then
        self.parent.subbar.Visible = true; self.parent.nav.TextColor3 = color(w.theme.Accent)
    end
    for _, t in ipairs(w.tabs) do if t.subbar then t.subbar.Visible = t == self or self.parent == t end end
    w.selected = self; self:_layout()
end
function Tab:CreateSubTab(o)
    assert(not self.parent, "Secondary tabs cannot be nested")
    local w = self.window
    if not self.subbar then
        self.subbar = create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), Visible = false }, w.body); list(self.subbar, 6, true)
        local home = w:_button(self.subbar, self.Name, function() self:Select() end); home.Size = UDim2.fromOffset(95, 26)
    end
    local t = w:CreateTab(o); t.parent = self; t.nav:Destroy(); t.nav = nil
    local b = w:_button(self.subbar, o.Name, function() t:Select() end); b.Size = UDim2.fromOffset(100, 26)
    table.insert(self.children, t); self:Select(); return t
end
function Tab:SetColumns(count) assert(count == 1 or count == 2, "Columns must be 1 or 2"); self.Columns = count; self:_layout() end
function Tab:_layout()
    local w = self.window
    if not self.page or not self.page.Parent then return end
    local hasbar = self.parent ~= nil or self.subbar ~= nil
    self.page.Position = UDim2.fromOffset(0, hasbar and 36 or 0); self.page.Size = UDim2.new(1, 0, 1, hasbar and -36 or 0)
    local narrow = self.page.AbsoluteSize.X / w.theme.Scale < 440 or self.Columns == 1
    local left, right = self.columns[1], self.columns[2]
    left.Size = UDim2.new(narrow and 1 or 0.5, narrow and -5 or -8, 0, 0)
    right.Size = UDim2.new(0.5, -8, 0, 0); right.Position = UDim2.new(0.5, 6, 0, 0); right.Visible = not narrow
    for idx, sec in ipairs(self.sections) do
        local col = narrow and left or self.columns[sec.column]
        sec.frame.Parent = col; sec.frame.LayoutOrder = idx
    end
end
function Tab:CreateSection(o)
    o = o or {}; local w = self.window
    local s = setmetatable({ window = w, tab = self, Name = o.Name or "Section", column = o.Column or ((#self.sections % 2) + 1), controls = {}, collapsed = o.Collapsed == true }, Section)
    assert(s.column == 1 or s.column == 2, "Section Column must be 1 or 2")
    s.frame = w:_frame(self.columns[s.column], "Section", UDim2.new(1, 0, 0, 0)); s.frame.AutomaticSize = Enum.AutomaticSize.Y; corner(s.frame, 8); w:_stroke(s.frame); padding(s.frame, 11); list(s.frame, 7)
    s.header = w:_button(s.frame, s.Name .. "   −", function() s:SetCollapsed(not s.collapsed) end); s.header.LayoutOrder = -2; s.header.Size = UDim2.new(1, 0, 0, 24); s.header.TextXAlignment = Enum.TextXAlignment.Left
    s.container = create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, s.frame); list(s.container, 3)
    table.insert(self.sections, s); s:SetCollapsed(s.collapsed); self:_layout(); return s
end
function Section:SetCollapsed(value) self.collapsed = value == true; self.container.Visible = not self.collapsed; self.header.Text = self.Name .. (self.collapsed and "   +" or "   −") end

-- One overlay owner. Every close path disposes connections, restores focus, and releases capture.
function Window:ClosePopup()
    local p = self.popup; if not p then return end
    self.popup = nil
    if self.drag and (self.drag.owner == p.scope or self.drag.owner.dead) then self:_stopDrag() end
    p.scope:destroy(); p.frame:Destroy()
    if p.blocker then p.blocker:Destroy() end
    if p.focus and p.focus.Parent then GS.SelectedObject = p.focus end
end
function Window:_popup(anchor, title, width, height, modal)
    self:ClosePopup(); self:_stopDrag(); activeWindow = self
    local p = { scope = scope(), anchor = anchor, focus = GS.SelectedObject }
    local v = self:_viewport(); width = math.min(width or 280, v.X - 24); height = math.min(height or 300, v.Y - 24)
    if modal then p.blocker = self:_frame(self.overlays, "Sidebar"); p.blocker.BackgroundTransparency = 0.3; p.blocker.Active = true end
    p.frame = self:_frame(self.overlays, "Section", UDim2.fromOffset(width, height)); p.frame.ZIndex = 2; corner(p.frame, 8); self:_stroke(p.frame); padding(p.frame, 12)
    local x, y = (v.X - width) / 2, (v.Y - height) / 2
    if anchor then
        local pos = anchor.AbsolutePosition / self.theme.Scale; local sz = anchor.AbsoluteSize / self.theme.Scale
        x = math.clamp(pos.X, 8, math.max(8, v.X - width - 8)); y = pos.Y + sz.Y + 5
        if y + height > v.Y - 8 then y = math.max(8, pos.Y - height - 5) end
    end
    p.frame.Position = UDim2.fromOffset(x, y)
    local heading = self:_text(p.frame, title or "", 13); heading.Size = UDim2.new(1, -30, 0, 20)
    local close = self:_button(p.frame, "×", function() self:ClosePopup() end, p.scope); close.Position = UDim2.new(1, -23, 0, -3); close.Size = UDim2.fromOffset(23, 23)
    p.body = scroll(p.frame); p.body.Position = UDim2.fromOffset(0, 30); p.body.Size = UDim2.new(1, 0, 1, -30); list(p.body, 7)
    self.popup = p; GS.SelectedObject = close; return p
end
function Window:Modal(o)
    local p = self:_popup(nil, o.Title or "Details", o.Width or 360, o.Height or 260, true)
    local text = self:_text(p.body, o.Text or "", 12, "Secondary"); text.TextWrapped = true; text.TextTruncate = Enum.TextTruncate.None; text.AutomaticSize = Enum.AutomaticSize.Y
    if o.Build then safe(o.Build, self:_popupSection(p)) end
    return { Close = function() if self.popup == p then self:ClosePopup() end end }
end
function Window:Confirm(o)
    local p = self:_popup(nil, o.Title or "Confirm", 340, 210, true)
    local text = self:_text(p.body, o.Text or "Continue?", 12, "Secondary"); text.TextWrapped = true; text.TextTruncate = Enum.TextTruncate.None; text.Size = UDim2.new(1, -6, 0, 58)
    self:_button(p.body, o.ConfirmText or "Confirm", function() self:ClosePopup(); safe(o.Callback, true) end, p.scope, "accent")
    self:_button(p.body, "Cancel", function() self:ClosePopup(); safe(o.Callback, false) end, p.scope)
end
function Window:_popupSection(p)
    return setmetatable({ window = self, container = p.body, controls = {}, popup = p,
        tab = self.selected, Name = "Popup", collapsed = false }, Section)
end
function Window:Popover(anchor, o)
    assert(typeof(anchor) == "Instance" and anchor:IsA("GuiObject"), "Popover anchor must be GuiObject")
    local p = self:_popup(anchor, o.Title or "Settings", o.Width or 280, o.Height or 260)
    safe(o.Build, self:_popupSection(p)); return { Close = function() if self.popup == p then self:ClosePopup() end end }
end
function Window:ContextMenu(o)
    local p = self:_popup(o.Anchor, o.Title or "Actions", 240, math.min(320, 55 + #o.Items * 34))
    for _, item in ipairs(o.Items) do
        local b = self:_button(p.body, item.Label, function() self:ClosePopup(); safe(item.Callback) end, p.scope)
        b.Interactable = not item.Disabled; b.TextTransparency = item.Disabled and 0.6 or 0
    end
end
function Window:Search(query)
    query = tostring(query or ""):lower()
    if query == "" then if self.popup and self.popup.search then self:ClosePopup() end; return {} end
    local matches = {}
    for _, c in ipairs(self.controls) do
        if not c.dead and not c.transient and c.visible and (c.label:lower():find(query, 1, true) or (c.id or ""):lower():find(query, 1, true)) then table.insert(matches, c) end
    end
    local p = self:_popup(self.search, "Search · " .. #matches .. " results", 340, math.min(320, 62 + math.max(1, #matches) * 35)); p.search = true
    -- Keep typing in the search field while results update.
    GS.SelectedObject = nil
    if #matches == 0 then self:_text(p.body, "No matching controls", 12, "Muted") end
    for _, c in ipairs(matches) do
        self:_button(p.body, c.label .. "  /  " .. c.section.tab.Name, function()
            c.section.tab:Select(); c.section:SetCollapsed(false)
            self.scope:delay(0.05, function()
                if c.dead then return end
                local page = c.section.tab.page
                page.CanvasPosition = Vector2.new(0, math.max(0, (c.row.AbsolutePosition.Y - page.AbsolutePosition.Y) / self.theme.Scale + page.CanvasPosition.Y - 16))
                local stroke = self:_stroke(c.row, "Accent"); self.scope:delay(1.2, function() stroke:Destroy() end)
            end)
        end, p.scope)
    end
    return matches
end

function Window:Notify(o)
    if #self.notifications >= 5 then self.notifications[1]:Dismiss() end
    local owner = scope(); local f = self:_frame(self.toasts, "Section", UDim2.fromOffset(286, o.Action and 114 or 86)); corner(f, 8); self:_stroke(f)
    local semantic = ({ success = "Success", warning = "Warning", error = "Danger", info = "Accent" })[o.Type or "info"] or "Accent"
    local bar = self:_frame(f, semantic, UDim2.new(0, 3, 1, -16)); bar.Position = UDim2.fromOffset(0, 8)
    local title = self:_text(f, o.Title or "Notification", 12); title.Position = UDim2.fromOffset(13, 10); title.Size = UDim2.new(1, -50, 0, 18)
    local text = self:_text(f, o.Text or "", 11, "Secondary"); text.Position = UDim2.fromOffset(13, 32); text.Size = UDim2.new(1, -26, 0, 35); text.TextWrapped = true; text.TextTruncate = Enum.TextTruncate.None
    local n = { dead = false }
    function n:Dismiss()
        if self.dead then return end; self.dead = true; owner:destroy(); f:Destroy()
        local idx = table.find(self.window.notifications, self); if idx then table.remove(self.window.notifications, idx) end
    end
    n.window = self
    local dismiss = self:_button(f, "×", function() n:Dismiss() end, owner); dismiss.Position = UDim2.new(1, -30, 0, 8); dismiss.Size = UDim2.fromOffset(22, 22)
    local track = self:_frame(f, "Control", UDim2.new(1, -26, 0, 3)); track.Position = UDim2.new(0, 13, 1, -10)
    local fill = self:_frame(track, semantic, UDim2.fromScale(math.clamp(o.Progress or 1, 0, 1), 1))
    function n:SetProgress(value) assert(finite(value), "Progress must be finite"); fill.Size = UDim2.fromScale(math.clamp(value, 0, 1), 1) end
    if o.Action then
        local action = self:_button(f, o.Action.Label, function() safe(o.Action.Callback); n:Dismiss() end, owner)
        action.Position = UDim2.fromOffset(13, 72); action.Size = UDim2.new(1, -26, 0, 25)
    end
    local duration = o.Duration == nil and 4 or o.Duration
    assert(finite(duration) and duration >= 0, "Notification Duration must be nonnegative")
    if duration > 0 then
        if o.Progress == nil then local tw = TS:Create(fill, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }); owner.tweens[fill] = tw; tw:Play() end
        owner:delay(duration, function() n:Dismiss() end)
    end
    table.insert(self.notifications, n); return n
end

-- Shared control state. Construction is silent. Only validated, different values emit.
function Section:_control(kind, o, height, attachmentParent)
    o = o or {}; local w = self.window
    if kind == "Dropdown" or kind == "Radio" or kind == "Segmented" then
        assert(o.Options == nil or type(o.Options) == "table", "Options must be a string array")
        local seen = {}; for _, item in ipairs(o.Options or {}) do assert(type(item) == "string" and not seen[item], "Options must be unique strings"); seen[item] = true end
    end
    if o.Id then assert(type(o.Id) == "string" and o.Id ~= "", "Id must be nonempty string"); assert(not w.ids[o.Id], "Duplicate persistent Id: " .. o.Id) end
    local c = setmetatable({ section = self, window = w, kind = kind, options = o, id = o.Id, label = o.Label or kind,
        scope = scope(), listeners = {}, value = nil, disabled = o.Disabled == true, ownDisabled = o.Disabled == true, visible = o.Visible ~= false,
        height = height or 36, attachments = {}, transient = self.popup ~= nil, attachment = attachmentParent ~= nil }, Control)
    c.row = w:_frame(attachmentParent or self.container, "Section", UDim2.new(1, 0, 0, c.height * w.theme.Density)); c.row.BackgroundTransparency = 1; w:_unstyle(c.row, "BackgroundTransparency"); c.row.LayoutOrder = (#self.controls + 1) * 2
    if not attachmentParent then
        c.text = w:_text(c.row, c.label, 12, "Secondary"); c.text.Size = UDim2.new(0.52, -8, 1, 0)
        c.right = create("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0.52, 0, 0, 4), Size = UDim2.new(0.48, 0, 1, -8) }, c.row)
    else c.right = c.row end
    c.scope:connect(c.row.Destroying, function() c:Destroy() end)
    if o.Tooltip then
        c.scope:connect(c.row.MouseEnter, function()
            c.tooltipTask = c.scope:delay(0.6, function()
                if w.popup then return end
                local p = w:_popup(c.row, c.label, 250, 110); p.tooltip = c
                local t = w:_text(p.body, o.Tooltip, 11, "Secondary"); t.TextWrapped = true; t.TextTruncate = Enum.TextTruncate.None; t.AutomaticSize = Enum.AutomaticSize.Y
            end)
        end)
        c.scope:connect(c.row.MouseLeave, function()
            if c.tooltipTask then pcall(task.cancel, c.tooltipTask); c.scope.tasks[c.tooltipTask] = nil; c.tooltipTask = nil end
            if w.popup and w.popup.tooltip == c then w:ClosePopup() end
        end)
    end
    if o.Id then w.ids[o.Id] = c end
    table.insert(w.controls, c); table.insert(self.controls, c)
    c.row.Visible = c.visible
    if self.popup then self.popup.scope:connect(c.row.Destroying, function() c:Destroy() end) end
    return c
end
function Control:_render() if self.render then self.render() end; self:_syncDisabled() end
function Control:SetValue(value, silent, source)
    if self.dead then return false, "Control destroyed" end
    if not self.validate then return false, "This control has no value" end
    local normalized, err = self.validate(value)
    if err then self:SetError(err); return false, err end
    self:SetError(nil)
    if equal(self.value, normalized) then self:_render(); return true end
    self.value = clone(normalized); self.silentUpdate = silent == true; self:_render(); self.silentUpdate = nil
    if not silent then
        if self.emitting then return true end
        self.emitting = true
        safe(self.options.Callback, clone(self.value), source or "programmatic")
        local listeners = table.clone(self.listeners)
        for _, listener in ipairs(listeners) do if listener.connected then safe(listener.fn, clone(self.value), source or "programmatic") end end
        self.emitting = false
        if self.id and not self.transient and self.window.profile.autosave and source ~= "profile" then self.window.profile:_schedule() end
    end
    return true
end
function Control:GetValue() return clone(self.value) end
function Control:GetElement() return self.row end
function Control:SetDisabled(value)
    self.ownDisabled = value == true; self:_syncDisabled()
end
function Control:_syncDisabled()
    self.disabled = self.ownDisabled == true or (self.hostControl ~= nil and self.hostControl.disabled == true)
    for _, obj in ipairs(self.row:GetDescendants()) do
        if obj:IsA("GuiButton") or obj:IsA("TextBox") then obj.Interactable = not self.disabled and not self.loading; obj.Selectable = not self.disabled and not self.loading end
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then obj.TextTransparency = self.disabled and 0.55 or 0 end
    end
    if self.kind == "Keybind" and self.value then
        self:_activate(not self.disabled and (self.value.Mode == "always" or self.active), self.silentUpdate)
    end
    for _, attachment in ipairs(self.attachments) do attachment:_syncDisabled() end
end
function Control:SetVisible(value) self.visible = value == true; self.row.Visible = self.visible end
function Control:SetLabel(text) self.label = tostring(text); if self.text then self.text.Text = self.label end; self:_render() end
function Control:OnChanged(fn)
    assert(type(fn) == "function", "OnChanged requires function")
    local entry = { fn = fn, connected = true }; table.insert(self.listeners, entry)
    return { Disconnect = function() entry.connected = false; local at = table.find(self.listeners, entry); if at then table.remove(self.listeners, at) end end }
end
function Control:SetLoading(value) self.loading = value == true; self:_render() end
function Control:SetError(message)
    self.error = message
    if message then
        if not self.errorLabel then
            self.errorLabel = self.window:_text(self.section.container, "", 9, "Danger")
            self.errorLabel.Size = UDim2.new(1, 0, 0, 16)
            self.errorLabel.LayoutOrder = (self.hostControl or self).row.LayoutOrder + 1
        end
        self.errorLabel.Text = tostring(message); self.errorLabel.Visible = true
    elseif self.errorLabel then self.errorLabel.Visible = false end
end
function Control:SetOptions(options)
    assert(self.kind == "Dropdown" or self.kind == "Radio" or self.kind == "Segmented", "SetOptions applies to selections")
    local seen = {}; local result = {}
    for _, item in ipairs(options) do assert(type(item) == "string" and not seen[item], "Options must be unique strings"); seen[item] = true; table.insert(result, item) end
    self.items = result
    if self.kind == "Radio" then self.height = 30 + #result * 28; self.row.Size = UDim2.new(1, 0, 0, self.height * self.window.theme.Density) end
    local current = self:GetValue()
    if self.options.Multi then
        local filtered = {}; for _, x in ipairs(current or {}) do if seen[x] then table.insert(filtered, x) end end
        self:SetValue(filtered)
    elseif current ~= "" and not seen[current] then self:SetValue("") end
    self:_render()
end
function Control:SetRows(rows)
    assert(self.kind == "Table" and type(rows) == "table", "SetRows applies to tables and needs row arrays")
    local seen = {}
    for _, row in ipairs(rows) do assert(type(row) == "table" and row[1] ~= nil and not seen[tostring(row[1])], "Rows need unique first-column IDs"); seen[tostring(row[1])] = true end
    self.rows = clone(rows)
    if self.value ~= "" and not seen[self.value] then self:SetValue("") else self:_render() end
end
function Control:_attach(kind, o)
    assert(not self.attachment, "Attachments cannot have nested attachments")
    if not self.attachmentBar then
        self.attachmentBar = create("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 4), Size = UDim2.new(0, 0, 1, -8) }, self.row)
        list(self.attachmentBar, 5, true)
    end
    local c
    if kind == "Keybind" then c = self.section:_keybind(o, self.attachmentBar)
    elseif kind == "ColorPicker" then c = self.section:_colorPicker(o, self.attachmentBar)
    else
        c = self.section:_control("Settings", { Label = "Settings" }, 28, self.attachmentBar)
        c.button = self.window:_button(c.right, "≡", function() self.window:Popover(c.button, { Title = self.label .. " settings", Build = o }) end, c.scope)
    end
    c.hostControl = self
    c.row.Size = UDim2.fromOffset(kind == "Keybind" and 58 or 26, 28)
    table.insert(self.attachments, c)
    local total = 0; for _, a in ipairs(self.attachments) do total += a.row.Size.X.Offset + 5 end
    c:_syncDisabled()
    self.attachmentWidth = total
    self.attachmentBar.Size = UDim2.new(0, total, 0, 28)
    self:_layoutAttachments()
    if not self.attachmentLayoutConnection then
        self.attachmentLayoutConnection = self.scope:connect(self.row:GetPropertyChangedSignal("AbsoluteSize"), function() self:_layoutAttachments() end)
    end
    return c
end
function Control:_layoutAttachments()
    if not self.attachmentBar then return end
    local width = self.row.AbsoluteSize.X / self.window.theme.Scale
    local reserved = self.attachmentWidth or 0
    local stacked = width - reserved < 140
    self.height = stacked and 68 or 36
    self.row.Size = UDim2.new(1, 0, 0, self.height * self.window.theme.Density)
    local top = stacked and 34 or 4
    self.attachmentBar.Position = UDim2.new(1, 0, 0, top)
    local textWidth = stacked and width or math.max(70, width - reserved - 48)
    self.text.Size = UDim2.new(stacked and 1 or 0, stacked and 0 or textWidth - 6, 0, stacked and 27 or 36)
    self.right.Position = UDim2.fromOffset(stacked and 0 or textWidth, top)
    self.right.Size = UDim2.new(1, -(stacked and 0 or textWidth) - reserved, 0, 28)
end
function Control:AddKeybind(o) return self:_attach("Keybind", o) end
function Control:AddColorPicker(o) return self:_attach("ColorPicker", o) end
function Control:AddSettings(build) return self:_attach("Settings", build) end
function Control:Destroy()
    if self.dead then return end; self.dead = true
    if self.active then self:_activate(false) end
    if self.window.capture == self then self.window.capture = nil end
    if self.window.drag and self.window.drag.owner == self.scope then self.window:_stopDrag() end
    if self.window.popup and self.window.popup.anchor and self.window.popup.anchor:IsDescendantOf(self.row) then self.window:ClosePopup() end
    for _, a in ipairs(self.attachments) do a:Destroy() end
    self.scope:destroy(); table.clear(self.listeners)
    if self.errorLabel then self.errorLabel:Destroy() end
    if self.id and self.window.ids[self.id] == self then self.window.ids[self.id] = nil end
    self.row:Destroy()
    for _, array in ipairs({ self.window.controls, self.section.controls, self.window.keybinds }) do
        local at = table.find(array, self); if at then table.remove(array, at) end
    end
end

local function boolValidator(v) if type(v) ~= "boolean" then return nil, "Expected true or false" end; return v end
function Section:AddToggle(o)
    local c = self:_control("Toggle", o); c.validate = boolValidator
    local w = self.window
    c.button = w:_button(c.right, "", function() c:SetValue(not c.value, false, "user") end, c.scope)
    c.button.Size = UDim2.fromOffset(34, 18); c.button.AnchorPoint = Vector2.new(1, 0.5); c.button.Position = UDim2.fromScale(1, 0.5); corner(c.button, 9)
    local knob = w:_frame(c.button, "Text", UDim2.fromOffset(12, 12)); corner(knob, 6); knob.Position = UDim2.fromOffset(3, 3)
    c.render = function()
        c.button.BackgroundColor3 = color(w.theme[c.value and "Accent" or "Control"])
        w:_animate(knob, { Position = UDim2.fromOffset(c.value and 19 or 3, 3) }, c.scope)
    end
    c:SetValue(o.Default == true, true); c:_render(); return c
end
function Section:AddCheckbox(o)
    local c = self:_control("Checkbox", o); c.validate = boolValidator
    c.button = self.window:_button(c.right, "", function() c:SetValue(not c.value, false, "user") end, c.scope)
    c.button.Size = UDim2.fromOffset(20, 20); c.button.AnchorPoint = Vector2.new(1, 0.5); c.button.Position = UDim2.fromScale(1, 0.5)
    c.render = function() c.button.Text = c.value and "✓" or ""; c.button.TextColor3 = color(self.window.theme.Accent) end
    c:SetValue(o.Default == true, true); c:_render(); return c
end
function Section:AddButton(o)
    local c = self:_control("Button", o, 36); c.text.Visible = false; c.right.Position = UDim2.fromOffset(0, 4); c.right.Size = UDim2.new(1, 0, 1, -8)
    local function fire()
        if c.disabled or c.loading then return end
        local run = function() safe(o.Callback) end
        if o.Confirm then self.window:Confirm({ Title = c.label, Text = type(o.Confirm) == "string" and o.Confirm or "Continue?", Callback = function(yes) if yes then run() end end }) else run() end
    end
    c.button = self.window:_button(c.right, c.label, fire, c.scope, o.Variant)
    if o.Variant == "icon" then c.button.Size = UDim2.fromOffset(28, 28); c.button.Text = o.Icon or "+" end
    c.render = function() c.button.Text = c.loading and "Working…" or (o.Variant == "icon" and (o.Icon or "+") or c.label) end
    c.loading = o.Loading == true; c:_render(); return c
end

local function selectionValidator(c, v)
    if c.options.Multi then
        if type(v) ~= "table" then return nil, "Expected selection array" end
        local selected = {}
        for k, x in pairs(v) do
            if type(k) ~= "number" or k % 1 ~= 0 or k < 1 or type(x) ~= "string" or not table.find(c.items, x) then return nil, "Unknown selection" end
            selected[x] = true
        end
        local ordered = {}; for _, x in ipairs(c.items) do if selected[x] then table.insert(ordered, x) end end; return ordered
    end
    if type(v) ~= "string" or (v ~= "" and not table.find(c.items, v)) then return nil, "Unknown option" end; return v
end
function Section:AddDropdown(o)
    local c = self:_control("Dropdown", o); local w = self.window; c.items = clone(o.Options or {})
    c.validate = function(v) return selectionValidator(c, v) end
    c.button = w:_button(c.right, "", function()
        local p = w:_popup(c.button, c.label, 280, 310)
        local input = w:_input(p.body, "", p.scope); input.PlaceholderText = "Filter options…"; input.LayoutOrder = -3
        local clear = w:_button(p.body, "Clear selection", function() c:SetValue(o.Multi and {} or "", false, "user") end, p.scope); clear.LayoutOrder = -2
        if o.Multi then
            local all = w:_button(p.body, "Select all", function() c:SetValue(clone(c.items), false, "user") end, p.scope); all.LayoutOrder = -1
        end
        local rows, rowScope = {}, scope()
        p.scope:connect(p.frame.Destroying, function() rowScope:destroy() end)
        local function build()
            rowScope:destroy(); rowScope = scope()
            for _, r in ipairs(rows) do r:Destroy() end; rows = {}
            for _, item in ipairs(c.items) do
                if item:lower():find(input.Text:lower(), 1, true) then
                    local selected = o.Multi and table.find(c.value or {}, item) ~= nil or c.value == item
                    local b = w:_button(p.body, (selected and "✓  " or "    ") .. item, function()
                        if o.Multi then
                            local value = clone(c.value); local at = table.find(value, item)
                            if at then table.remove(value, at) else table.insert(value, item) end
                            c:SetValue(value, false, "user"); build()
                        else c:SetValue(item, false, "user"); w:ClosePopup() end
                    end, rowScope); table.insert(rows, b)
                end
            end
            if #rows == 0 then table.insert(rows, w:_text(p.body, "No options found", 12, "Muted")) end
        end
        p.scope:connect(input:GetPropertyChangedSignal("Text"), build)
        p.scope:connect(c.button:GetPropertyChangedSignal("Text"), build); build()
    end, c.scope)
    c.render = function()
        c.button.Text = o.Multi and (#(c.value or {}) == 0 and "Choose…" or table.concat(c.value, ", ")) or ((c.value == nil or c.value == "") and "Choose…" or c.value)
        c.button.TextTruncate = Enum.TextTruncate.AtEnd
    end
    c:SetValue(o.Default ~= nil and o.Default or (o.Multi and {} or ""), true); c:_render(); return c
end
function Section:_choice(kind, o)
    local c = self:_control(kind, o, kind == "Radio" and (30 + #(o.Options or {}) * 28) or 64)
    c.items = clone(o.Options or {}); c.validate = function(v) return selectionValidator(c, v) end
    c.text.Size = UDim2.new(1, 0, 0, 22); c.right.Position = UDim2.fromOffset(0, 26); c.right.Size = UDim2.new(1, 0, 1, -26)
    list(c.right, 5, kind == "Segmented")
    local buttons, owner = {}, scope()
    c.scope:connect(c.row.Destroying, function() owner:destroy() end)
    c.render = function()
        owner:destroy(); owner = scope()
        for _, b in ipairs(buttons) do b:Destroy() end; buttons = {}
        for _, item in ipairs(c.items) do
            local b = self.window:_button(c.right, (kind == "Radio" and (c.value == item and "●  " or "○  ") or "") .. item,
                function() c:SetValue(item, false, "user") end, owner, c.value == item and "accent" or nil)
            b.Size = kind == "Segmented" and UDim2.new(1 / math.max(1, #c.items), -5, 0, 26) or UDim2.new(1, 0, 0, 24)
            table.insert(buttons, b)
        end
    end
    c:SetValue(o.Default or "", true); c:_render(); return c
end
function Section:AddRadio(o) return self:_choice("Radio", o) end
function Section:AddSegmented(o) return self:_choice("Segmented", o) end

function Section:_slider(o, range)
    local c = self:_control(range and "RangeSlider" or "Slider", o, 58); local w = self.window
    local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
    assert(finite(min) and finite(max) and min < max and finite(step) and step > 0, "Invalid slider bounds/step")
    local function snap(v) return math.clamp(min + math.floor((v - min) / step + 0.5) * step, min, max) end
    c.validate = function(v)
        if range then
            if type(v) ~= "table" or not finite(v[1]) or not finite(v[2]) or #v ~= 2 then return nil, "Expected {min,max}" end
            if v[1] > v[2] then return nil, "Range start exceeds end" end
            return { snap(v[1]), snap(v[2]) }
        end
        if not finite(v) then return nil, "Expected finite number" end; return snap(v)
    end
    c.text.Size = UDim2.new(0.55, 0, 0, 22)
    c.right.Position = UDim2.fromOffset(0, 27); c.right.Size = UDim2.new(1, 0, 0, 23)
    local track = w:_button(c.right, "", function() end, c.scope); track.Position = UDim2.fromOffset(0, 9); track.Size = UDim2.new(1, -4, 0, 5); corner(track, 3)
    local fill = w:_frame(track, "Accent"); corner(fill, 3)
    local handles = {}; for index = 1, range and 2 or 1 do local h = w:_frame(track, "Text", UDim2.fromOffset(11, 11)); h.AnchorPoint = Vector2.new(0.5, 0.5); corner(h, 6); handles[index] = h end
    local valueInput = w:_input(c.row, "", c.scope); valueInput.AnchorPoint = Vector2.new(1, 0); valueInput.Position = UDim2.fromScale(1, 0); valueInput.Size = UDim2.new(0.43, 0, 0, 24); valueInput.TextXAlignment = Enum.TextXAlignment.Right
    local function format(v) return string.format("%.4f", v):gsub("0+$", ""):gsub("%.$", "") end
    c.render = function()
        if c.value == nil then return end
        local a, b = range and c.value[1] or min, range and c.value[2] or c.value
        local x, y = (a - min) / (max - min), (b - min) / (max - min)
        fill.Position = UDim2.fromScale(x, 0); fill.Size = UDim2.fromScale(y - x, 1)
        handles[1].Position = UDim2.fromScale(range and x or y, 0.5)
        if range then handles[2].Position = UDim2.fromScale(y, 0.5) end
        valueInput.Text = (range and (format(a) .. " : " .. format(b)) or format(b)) .. (o.Unit or "")
    end
    c.scope:connect(valueInput.FocusLost, function()
        local text = valueInput.Text
        if o.Unit and o.Unit ~= "" and text:sub(-#o.Unit) == o.Unit then text = text:sub(1, -#o.Unit - 1) end
        local value = tonumber(text)
        if range then local a, b = text:match("^%s*([%d%.%-]+)%s*:%s*([%d%.%-]+)%s*$"); value = { tonumber(a), tonumber(b) } end
        local ok = c:SetValue(value, false, "user"); if not ok then c:_render() end
    end)
    c.scope:connect(track.InputBegan, function(i)
        if not pointer(i) or c.disabled then return end
        local index = 1
        if range then
            local raw = min + math.clamp((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1) * (max - min)
            index = math.abs(raw - c.value[1]) < math.abs(raw - c.value[2]) and 1 or 2
        end
        w:_startDrag(i, function(pos)
            local v = min + math.clamp((pos.X * w.theme.Scale - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1) * (max - min)
            if range then local next = clone(c.value); next[index] = index == 1 and math.min(v, next[2]) or math.max(v, next[1]); c:SetValue(next, false, "user")
            else c:SetValue(v, false, "user") end
        end, c.scope)
    end)
    c.scope:connect(track.InputBegan, function(i)
        if i.KeyCode == Enum.KeyCode.Left or i.KeyCode == Enum.KeyCode.Right then
            local delta = i.KeyCode == Enum.KeyCode.Left and -step or step
            if range then local v = clone(c.value); local idx = UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 1 or 2; v[idx] = math.clamp(v[idx] + delta, idx == 2 and v[1] or min, idx == 1 and v[2] or max); c:SetValue(v, false, "user")
            else c:SetValue(c.value + delta, false, "user") end
        end
    end)
    c:SetValue(o.Default ~= nil and o.Default or (range and { min, max } or min), true); c:_render(); return c
end
function Section:AddSlider(o) return self:_slider(o, false) end
function Section:AddRangeSlider(o) return self:_slider(o, true) end
function Section:AddTextbox(o)
    local c = self:_control("Textbox", o, o.Multiline and 110 or 64); local w = self.window
    c.text.Size = UDim2.new(1, 0, 0, 22); c.right.Position = UDim2.fromOffset(0, 26); c.right.Size = UDim2.new(1, 0, 1, -30)
    c.input = w:_input(c.right, "", c.scope); c.input.Size = UDim2.fromScale(1, 1); c.input.PlaceholderText = o.Placeholder or "Enter text…"; c.input.MultiLine = o.Multiline == true
    c.input.TextYAlignment = o.Multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
    c.input.TextWrapped = o.Multiline == true
    c.validate = function(v)
        if type(v) ~= "string" then return nil, "Expected text" end
        if #v > (o.MaxLength or 20000) then return nil, "Text is too long" end
        if o.Validate then local ok, valid, message = pcall(o.Validate, v); if not ok or valid == false then return nil, message or "Invalid value" end end
        return v
    end
    c.render = function() c.input.Text = c.value or "" end
    c.scope:connect(c.input.FocusLost, function(enter)
        local ok = c:SetValue(c.input.Text, false, "user")
        if ok and enter then safe(o.OnSubmit, c.value) end
    end)
    c:SetValue(o.Default or "", true); c:_render(); return c
end

function Section:_keybind(o, parent)
    local c = self:_control("Keybind", o, 36, parent); local w = self.window
    c.active = false
    c.validate = function(v)
        if type(v) ~= "table" or type(v.Key) ~= "string" or not table.find({ "toggle", "hold", "always" }, v.Mode) then return nil, "Expected {Key,Mode}" end
        local ok = v.Key == "None" or v.Key == "MouseButton1" or v.Key == "MouseButton2" or v.Key == "MouseButton3"
        if not ok then ok = pcall(function() assert(Enum.KeyCode[v.Key] and v.Key ~= "Unknown") end) end
        if not ok then return nil, "Unknown key" end
        return { Key = v.Key, Mode = v.Mode }
    end
    c.button = w:_button(c.right, "", function()
        local p = w:_popup(c.button, c.label, 250, 250)
        w:_button(p.body, "Rebind next key / mouse input", function()
            w:ClosePopup(); w.capture = c; c.button.Text = "…"; w:SetStatus("Press key · Escape cancels · Backspace clears")
        end, p.scope)
        for _, mode in ipairs({ "toggle", "hold", "always" }) do
            w:_button(p.body, "Mode: " .. mode, function()
                c:SetValue({ Key = c.value.Key, Mode = mode }, false, "user"); w:ClosePopup()
            end, p.scope)
        end
        w:_button(p.body, "Clear binding", function() c:SetValue({ Key = "None", Mode = c.value.Mode }, false, "user"); w:ClosePopup() end, p.scope)
    end, c.scope)
    c.button.Size = UDim2.new(1, 0, 1, 0)
    c.scope:connect(c.button.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton2 then
            w:ContextMenu({ Anchor = c.button, Title = "Keybind mode", Items = {
                { Label = "Toggle", Callback = function() c:SetValue({ Key = c.value.Key, Mode = "toggle" }, false, "user") end },
                { Label = "Hold", Callback = function() c:SetValue({ Key = c.value.Key, Mode = "hold" }, false, "user") end },
                { Label = "Always", Callback = function() c:SetValue({ Key = c.value.Key, Mode = "always" }, false, "user") end },
                { Label = "Clear", Callback = function() c:SetValue({ Key = "None", Mode = c.value.Mode }, false, "user") end },
            } })
        end
    end)
    c.render = function()
        if not c.value then return end
        local conflict = c.value.Key ~= "None" and c.value.Key == w.menuKey.Name
        for _, other in ipairs(w.keybinds) do if other ~= c and not other.dead and other.value and other.value.Key == c.value.Key and c.value.Key ~= "None" then conflict = true end end
        c.button.Text = c.value.Key .. (conflict and " !" or "")
        c.button.TextTruncate = Enum.TextTruncate.AtEnd
        c.button.TextColor3 = color(w.theme[conflict and "Warning" or "Text"])
        if c.lastKey ~= c.value.Key or c.lastMode ~= c.value.Mode then
            c.lastKey, c.lastMode = c.value.Key, c.value.Mode
            c:_activate(c.value.Mode == "always" and not c.disabled, c.silentUpdate)
            w:_refreshKeys()
        end
    end
    table.insert(w.keybinds, c)
    c:SetValue(o.Default or { Key = "None", Mode = "toggle" }, true)
    c:_render(); w:_refreshKeys(); return c
end
function Control:_activate(value, silent)
    if self.active == value then return end
    self.active = value; if not silent then safe(self.options.OnTriggered, value) end; self.window:_refreshKeys()
end
function Section:AddKeybind(o) return self:_keybind(o) end

function Section:_colorPicker(o, parent)
    local c = self:_control("ColorPicker", o, 36, parent); local w = self.window
    c.validate = function(v)
        if type(v) ~= "table" or not hex(v.Hex) or not finite(v.Alpha) or v.Alpha < 0 or v.Alpha > 1 then return nil, "Expected {Hex,Alpha 0..1}" end
        return { Hex = hex(v.Hex), Alpha = v.Alpha }
    end
    c.button = w:_button(c.right, "", function()
        local p = w:_popup(c.button, c.label, 282, 450)
        local h, s, v = color(c.value.Hex):ToHSV()
        local sv = w:_button(p.body, "", function() end, p.scope); sv.Size = UDim2.new(1, -5, 0, 120); sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        local white = create("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1) }, sv); corner(white, 5)
        create("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }) }, white)
        local black = create("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.new() }, sv); corner(black, 5)
        create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }) }, black)
        local marker = create("Frame", { Size = UDim2.fromOffset(7, 7), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1 }, sv); corner(marker, 4); w:_stroke(marker, "Text")
        local function apply() c:SetValue({ Hex = Color3.fromHSV(h, s, v):ToHex(), Alpha = c.value.Alpha }, false, "user") end
        p.scope:connect(sv.InputBegan, function(i)
            if pointer(i) then w:_startDrag(i, function(pos)
                s = math.clamp((pos.X * w.theme.Scale - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
                v = 1 - math.clamp((pos.Y * w.theme.Scale - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1); apply()
            end, p.scope) end
        end)
        local sec = w:_popupSection(p)
        local hue = sec:AddSlider({ Label = "Hue", Min = 0, Max = 360, Step = 1, Default = h * 360, Callback = function(value) h = value / 360; apply() end })
        local alpha = sec:AddSlider({ Label = "Opacity", Min = 0, Max = 1, Step = 0.01, Default = c.value.Alpha, Callback = function(value) c:SetValue({ Hex = c.value.Hex, Alpha = value }, false, "user") end })
        local input = w:_input(p.body, "#" .. c.value.Hex, p.scope); input.PlaceholderText = "#HEX or R,G,B (0–255)"
        p.scope:connect(input.FocusLost, function()
            local text = input.Text; local r, g, b = text:match("^(%d+)%s*,%s*(%d+)%s*,%s*(%d+)$")
            if r then
                r, g, b = tonumber(r), tonumber(g), tonumber(b)
                if r <= 255 and g <= 255 and b <= 255 then text = Color3.fromRGB(r, g, b):ToHex() else c:SetError("RGB channels must be 0–255"); return end
            end
            c:SetValue({ Hex = text, Alpha = c.value.Alpha }, false, "user")
        end)
        local function sync()
            if not c.value or p.scope.dead then return end
            h, s, v = color(c.value.Hex):ToHSV(); marker.Position = UDim2.fromScale(s, 1 - v); sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            input.Text = "#" .. c.value.Hex; hue:SetValue(h * 360, true); alpha:SetValue(c.value.Alpha, true)
        end
        local sub = c:OnChanged(sync); p.scope:connect(p.frame.Destroying, function() sub:Disconnect() end)
        local palette = clone(o.Presets or { "9A8CFF", "72B9F8", "91C5A3", "ECA0B9", "ECEEF4" })
        for _, recent in ipairs(w.recent) do if not table.find(palette, recent) then table.insert(palette, recent) end end
        local paletteRow = create("Frame", { Size = UDim2.new(1, 0, 0, 25), BackgroundTransparency = 1 }, p.body); list(paletteRow, 5, true)
        for idx, item in ipairs(palette) do
            if idx > 8 then break end
            local b = w:_button(paletteRow, "", function() c:SetValue({ Hex = item, Alpha = c.value.Alpha }, false, "user") end, p.scope)
            w:_unstyle(b, "BackgroundColor3")
            b.Size = UDim2.fromOffset(24, 24); b.BackgroundColor3 = color(hex(item) or "FFFFFF")
        end
        w:_button(p.body, "Copy HEX", function() w:Copy("#" .. c.value.Hex) end, p.scope)
        w:_button(p.body, "Paste HEX", function()
            local text, err = w:Paste(); if text then c:SetValue({ Hex = text, Alpha = c.value.Alpha }, false, "user") else w:SetStatus(err) end
        end, p.scope)
        p.update = sync
        sync()
    end, c.scope)
    c.button.Size = UDim2.fromOffset(24, 22); c.button.AnchorPoint = Vector2.new(1, 0.5); c.button.Position = UDim2.fromScale(1, 0.5)
    c.render = function() if c.value then c.button.BackgroundColor3 = color(c.value.Hex); c.button.BackgroundTransparency = 1 - c.value.Alpha end end
    c:SetValue(o.Default or { Hex = "9A8CFF", Alpha = 1 }, true)
    c:OnChanged(function(value)
        local at = table.find(w.recent, value.Hex); if at then table.remove(w.recent, at) end
        table.insert(w.recent, 1, value.Hex); while #w.recent > 6 do table.remove(w.recent) end
    end)
    c:_render(); return c
end
function Section:AddColorPicker(o) return self:_colorPicker(o) end

function Section:AddLabel(o)
    local c = self:_control("Label", o, 26); c.right.Visible = false; c.text.Size = UDim2.fromScale(1, 1); c.text.TextColor3 = color(self.window.theme.Text); return c
end
function Section:AddParagraph(o)
    local c = self:_control("Paragraph", o, o.Height or 72); c.right.Visible = false
    c.text.Size = UDim2.fromScale(1, 1); c.text.TextWrapped = true; c.text.TextTruncate = Enum.TextTruncate.None; c.text.TextYAlignment = Enum.TextYAlignment.Top; return c
end
function Section:AddDivider(o)
    local c = self:_control("Divider", o or { Label = "" }, 16); c.text.Visible = false; c.right.Visible = false
    local line = self.window:_frame(c.row, "Border", UDim2.new(1, 0, 0, 1)); line.Position = UDim2.fromScale(0, 0.5); return c
end
function Section:AddCode(o)
    local c = self:_control("Code", o, o.Height or 130); c.text.Visible = false; c.right.Visible = false
    local f = self.window:_frame(c.row, "Sidebar"); corner(f, 5); padding(f, 8)
    local input = self.window:_input(f, o.Code or "", c.scope); input.MultiLine = true; input.TextEditable = false; input.Size = UDim2.new(1, 0, 1, -32); input.TextYAlignment = Enum.TextYAlignment.Top; input.TextWrapped = true; input.Font = Enum.Font.Code
    local copy = self.window:_button(f, "Copy code", function() self.window:Copy(o.Code or "") end, c.scope); copy.Position = UDim2.new(0, 0, 1, -26); copy.Size = UDim2.new(1, 0, 0, 26)
    return c
end
function Section:AddProgress(o)
    local c = self:_control("Progress", o, 48); c.text.Size = UDim2.new(1, 0, 0, 22)
    c.right.Position = UDim2.fromOffset(0, 30); c.right.Size = UDim2.new(1, 0, 0, 5)
    local track = self.window:_frame(c.right, "Control"); corner(track, 3)
    local fill = self.window:_frame(track, "Accent"); corner(fill, 3)
    c.validate = function(v) if not finite(v) then return nil, "Expected finite number" end; return math.clamp(v, 0, 1) end
    c.render = function() fill.Size = UDim2.fromScale(c.value or 0, 1); c.text.Text = c.label .. "  " .. math.floor((c.value or 0) * 100) .. "%" end
    c:SetValue(o.Default or 0, true); c:_render(); return c
end
function Section:AddSpinner(o)
    local c = self:_control("Spinner", o); c.right.Visible = false
    local ring = self.window:_text(c.row, "◜", 24, "Accent"); ring.Size = UDim2.fromOffset(25, 25); ring.AnchorPoint = Vector2.new(1, 0.5); ring.Position = UDim2.fromScale(1, 0.5); ring.TextXAlignment = Enum.TextXAlignment.Center
    local function motion()
        if c.scope.tweens[ring] then c.scope.tweens[ring]:Cancel() end
        local ok, reduced = pcall(function() return GS.ReducedMotionEnabled end)
        if self.window.theme.Animation == 0 or (ok and reduced) then ring.Rotation = 0; return end
        local tw = TS:Create(ring, TweenInfo.new(0.8, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 360 }); c.scope.tweens[ring] = tw; tw:Play()
    end
    c.render = motion; motion(); return c
end
function Section:AddImage(o)
    local c = self:_control("Image", o, o.Height or 140); c.text.Visible = false; c.right.Visible = false
    local f = self.window:_frame(c.row, "Control"); corner(f, 6)
    local fallback = self.window:_text(f, o.Fallback or "Image unavailable", 12, "Muted"); fallback.Size = UDim2.fromScale(1, 1); fallback.TextXAlignment = Enum.TextXAlignment.Center
    local img = create("ImageLabel", { BackgroundTransparency = 1, Image = o.Image or "", Size = UDim2.fromScale(1, 1), ScaleType = o.Crop and Enum.ScaleType.Crop or Enum.ScaleType.Fit }, f); corner(img, 6)
    if o.AspectRatio then create("UIAspectRatioConstraint", { AspectRatio = o.AspectRatio, DominantAxis = Enum.DominantAxis.Height }, img) end
    c.scope:connect(img:GetPropertyChangedSignal("IsLoaded"), function() fallback.Visible = not img.IsLoaded end)
    fallback.Visible = not img.IsLoaded; return c
end
function Section:AddTable(o)
    local c = self:_control("Table", o, o.Height or 260); local w = self.window
    c.text.Size = UDim2.new(1, 0, 0, 22); c.right.Position = UDim2.fromOffset(0, 26); c.right.Size = UDim2.new(1, 0, 1, -26)
    local filter = w:_input(c.right, "", c.scope); filter.PlaceholderText = "Search rows…"
    local header = create("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, -4, 0, 26) }, c.right); list(header, 3, true)
    local rows = scroll(c.right); rows.Position = UDim2.fromOffset(0, 65); rows.Size = UDim2.new(1, 0, 1, -65); list(rows, 4)
    c.rows = clone(o.Rows or {}); c.sortColumn, c.sortAsc = 1, true
    c.validate = function(v)
        if type(v) ~= "string" then return nil, "Table selection is a string ID" end
        if v ~= "" then local found = false; for _, row in ipairs(c.rows) do if tostring(row[1]) == v then found = true end end; if not found then return nil, "Unknown row ID" end end
        return v
    end
    for idx, column in ipairs(o.Columns or { "Name", "Value" }) do
        local b = w:_button(header, column .. " ↕", function() c.sortAsc = c.sortColumn ~= idx or not c.sortAsc; c.sortColumn = idx; c:_render() end, c.scope)
        b.Size = UDim2.new(1 / #(o.Columns or { "Name", "Value" }), -3, 1, 0); b.TextTruncate = Enum.TextTruncate.AtEnd
    end
    local owner = scope(); c.scope:connect(c.row.Destroying, function() owner:destroy() end)
    c.render = function()
        owner:destroy(); owner = scope()
        for _, child in ipairs(rows:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
        local data = clone(c.rows)
        table.sort(data, function(a, b)
            local x, y = tostring(a[c.sortColumn] or ""), tostring(b[c.sortColumn] or "")
            if tonumber(x) and tonumber(y) then x, y = tonumber(x), tonumber(y) end
            return c.sortAsc and x < y or (not c.sortAsc and x > y)
        end)
        local count = 0
        for _, row in ipairs(data) do
            local text = {}; for _, item in ipairs(row) do table.insert(text, tostring(item)) end
            if table.concat(text, " "):lower():find(filter.Text:lower(), 1, true) then
                local b = w:_button(rows, table.concat(text, "   ·   "), function() c:SetValue(tostring(row[1]), false, "user") end, owner, c.value == tostring(row[1]) and "accent" or nil)
                b.TextTruncate = Enum.TextTruncate.AtEnd; count += 1
            end
        end
        if count == 0 then w:_text(rows, "No rows match", 12, "Muted") end
    end
    c.scope:connect(filter:GetPropertyChangedSignal("Text"), function() c:_render() end)
    c:SetValue(o.Default or "", true); c:_render(); return c
end

-- Profiles: one versioned namespace document, optionally backed by an application adapter.
function Profiles:_key() return "Revenge/" .. self.window.namespace .. "/" .. self.window.project end
function Profiles:_init()
    self.document = { Schema = 1, Namespace = self.window.namespace, Project = self.window.project, Profiles = {} }
    if self.storage then
        assert(type(self.storage.Read) == "function" and type(self.storage.Write) == "function", "Storage needs Read and Write functions")
        local ok, raw = pcall(self.storage.Read, self:_key())
        if ok and raw then
            local decoded, doc = pcall(HS.JSONDecode, HS, raw)
            local valid = decoded and type(doc) == "table" and doc.Schema == 1 and doc.Namespace == self.document.Namespace and doc.Project == self.document.Project and type(doc.Profiles) == "table"
            if valid then
                local count = 0
                for n, record in pairs(doc.Profiles) do
                    count += 1
                    if count > 100 or not self:_name(n) or type(record) ~= "table" or type(record.Values) ~= "table" or type(record.Theme) ~= "table" then valid = false; break end
                    for k, value in pairs(record.Theme) do if not validThemeValue(k, value) then valid = false; break end end
                end
            end
            if valid then self.document = doc else self.lastError = "Saved data is malformed or belongs to another schema/namespace" end
        elseif not ok then self.lastError = "Storage read failed; using memory"; self.storage = nil end
    elseif memoryStorage[self:_key()] then self.document = clone(memoryStorage[self:_key()]) end
end
function Profiles:_updatePanels(message)
    for _, panel in ipairs(self.panels or {}) do
        if not panel.Names.dead then panel.Names:SetOptions(self:List()); panel.Result:SetLabel(message) end
    end
end
function Profiles:_persist()
    local raw = HS:JSONEncode(self.document)
    memoryStorage[self:_key()] = clone(self.document)
    if self.storage then
        local ok, err = pcall(self.storage.Write, self:_key(), raw)
        if not ok then self.lastError = "Storage write failed: " .. tostring(err); self:_updatePanels(self.lastError); return false, self.lastError end
    end
    self:_updatePanels("Profile changes saved")
    return true
end
function Profiles:_name(name)
    if type(name) ~= "string" or #name < 1 or #name > 64 or name:match("[%c]") then return nil, "Profile name must be 1–64 printable characters" end; return name
end
function Profiles:_snapshot()
    local values = {}
    for id, c in pairs(self.window.ids) do if not c.transient and c.validate then values[id] = c:GetValue() end end
    return { Values = values, Theme = self.window:GetTheme() }
end
function Profiles:List()
    local result = {}; for n in pairs(self.document.Profiles) do table.insert(result, n) end; table.sort(result); return result
end
function Profiles:Save(name, overwrite)
    local valid, err = self:_name(name); if not valid then return false, err end
    if self.document.Profiles[name] and not overwrite then
        self.window:Confirm({ Title = "Overwrite profile?", Text = name, Callback = function(yes) if yes then self:Save(name, true); self.window:SetStatus("Profile saved: " .. name) end end })
        return false, "Overwrite confirmation opened"
    end
    if not self.document.Profiles[name] then local count = 0; for _ in pairs(self.document.Profiles) do count += 1 end; if count >= 100 then return false, "At most 100 profiles" end end
    self.document.Profiles[name] = self:_snapshot(); return self:_persist()
end
function Profiles:Load(name, silent)
    local profile = self.document.Profiles[name]
    if type(profile) ~= "table" or type(profile.Values) ~= "table" or type(profile.Theme) ~= "table" then return false, "Missing or malformed profile" end
    local normalized, warnings = {}, {}
    for id, v in pairs(profile.Values) do
        local c = self.window.ids[id]
        if c and c.validate and not c.transient then
            local value, err = c.validate(v)
            if err then table.insert(warnings, id .. ": " .. err) else normalized[id] = value end
        else table.insert(warnings, "Skipped unknown ID: " .. tostring(id)) end
    end
    local ok, err = pcall(function() self.window:SetTheme(profile.Theme) end)
    if not ok then return false, "Invalid profile theme: " .. tostring(err) end
    -- Apply all validated values before notifying, so callbacks see a coherent snapshot.
    local changed = {}
    for id, value in pairs(normalized) do local c = self.window.ids[id]; if not equal(c.value, value) then changed[id] = value; c:SetValue(value, true, "profile") end end
    if not silent then
        local ids = {}; for id in pairs(changed) do table.insert(ids, id) end; table.sort(ids)
        for _, id in ipairs(ids) do
            local c = self.window.ids[id]
            if c and not c.dead then
                safe(c.options.Callback, c:GetValue(), "profile")
                for _, listener in ipairs(table.clone(c.listeners)) do if listener.connected then safe(listener.fn, c:GetValue(), "profile") end end
            end
        end
    end
    self.window:_refreshKeys(); return true, warnings
end
function Profiles:Rename(old, new)
    local valid, err = self:_name(new); if not valid then return false, err end
    if not self.document.Profiles[old] then return false, "Profile not found" end
    if self.document.Profiles[new] then return false, "Destination profile already exists" end
    self.document.Profiles[new] = self.document.Profiles[old]; self.document.Profiles[old] = nil
    if self.autoload == old then self.autoload = new end
    if self.autosave == old then self.autosave = new end
    return self:_persist()
end
function Profiles:Delete(name, confirmed)
    if not self.document.Profiles[name] then return false, "Profile not found" end
    if not confirmed then
        self.window:Confirm({ Title = "Delete profile?", Text = name, Callback = function(yes) if yes then self:Delete(name, true) end end })
        return false, "Delete confirmation opened"
    end
    self.document.Profiles[name] = nil
    if self.autoload == name then self.autoload = nil end
    if self.autosave == name then self.autosave = nil end
    return self:_persist()
end
function Profiles:Export(name)
    if name and not self.document.Profiles[name] then return nil, "Profile not found" end
    local doc = clone(self.document); if name then doc.Profiles = { [name] = clone(doc.Profiles[name]) } end
    return HS:JSONEncode(doc)
end
function Profiles:Import(json, overwrite)
    if type(json) ~= "string" or #json > 1024 * 1024 then return false, "JSON must be text under 1 MiB" end
    local ok, doc = pcall(HS.JSONDecode, HS, json)
    if not ok or type(doc) ~= "table" or doc.Schema ~= 1 or doc.Namespace ~= self.document.Namespace or doc.Project ~= self.document.Project or type(doc.Profiles) ~= "table" then return false, "Invalid JSON/schema/namespace/project" end
    local count = 0
    for _ in pairs(self.document.Profiles) do count += 1 end
    for n, p in pairs(doc.Profiles) do
        if not self.document.Profiles[n] then count += 1 end
        if count > 100 then return false, "At most 100 profiles" end
        if not self:_name(n) or type(p) ~= "table" or type(p.Values) ~= "table" or type(p.Theme) ~= "table" then return false, "Invalid profile record" end
        if self.document.Profiles[n] and not overwrite then return false, "Profile exists: " .. n .. "; pass overwrite=true deliberately" end
        for id, value in pairs(p.Values) do
            local c = self.window.ids[id]
            if c and c.validate then local _, err = c.validate(value); if err then return false, id .. ": " .. err end end
        end
        -- Check theme without applying it or firing callbacks.
        for key, value in pairs(p.Theme) do
            if not validThemeValue(key, value) then return false, "Invalid theme token: " .. tostring(key) end
        end
    end
    for n, p in pairs(doc.Profiles) do self.document.Profiles[n] = clone(p) end
    return self:_persist()
end
function Profiles:SetAutosave(name, seconds)
    if name ~= nil then assert(self:_name(name)); assert(finite(seconds or 0.6) and (seconds or 0.6) >= 0.1, "Autosave delay must be >=0.1") end
    self.autosave, self.debounce = name, seconds or 0.6
    if self.pending then pcall(task.cancel, self.pending); self.scope.tasks[self.pending] = nil; self.pending = nil end
end
function Profiles:_schedule()
    if self.pending then pcall(task.cancel, self.pending); self.scope.tasks[self.pending] = nil end
    self.pending = self.scope:delay(self.debounce or 0.6, function() self.pending = nil; if self.autosave then self:Save(self.autosave, true) end end)
end
function Profiles:SetAutoload(name) if name ~= nil then assert(self:_name(name)) end; self.autoload = name end
function Profiles:Autoload(silent) if not self.autoload then return false, "Autoload not configured" end; return self:Load(self.autoload, silent) end

-- Ready-made panels use the same public components as application content.
function Window:CreateAppearancePanel(tab)
    local section = tab:CreateSection({ Name = "Appearance", Column = 1 })
    self.appearanceBindings = self.appearanceBindings or {}
    section:AddDropdown({ Label = "Theme preset", Options = self:GetThemePresets(), Default = "Violet", Callback = function(v) if v ~= "" then self:ApplyTheme(v) end end })
    for _, token in ipairs({ "Accent", "Window", "Sidebar", "Section", "Control", "Border", "Text", "Secondary", "Muted" }) do
        self.appearanceBindings[token] = section:AddColorPicker({ Label = token, Default = { Hex = self.theme[token], Alpha = 1 }, Callback = function(v) self:SetTheme({ [token] = v.Hex }) end })
    end
    self.appearanceBindings.Font = section:AddDropdown({ Label = "Font", Options = { "Gotham", "SourceSans", "Code" }, Default = self.theme.Font, Callback = function(v) if v ~= "" then self:SetTheme({ Font = v }) end end })
    for _, spec in ipairs({ { "Scale", 0.65, 1.5, 0.05 }, { "Density", 0.85, 1.25, 0.05 }, { "Animation", 0, 0.3, 0.01 }, { "Transparency", 0, 0.35, 0.01 }, { "Blur", 0, 24, 1 } }) do
        local key = spec[1]
        self.appearanceBindings[key] = section:AddSlider({ Label = key, Min = spec[2], Max = spec[3], Step = spec[4], Default = self.theme[key], Callback = function(v) self:SetTheme({ [key] = v }) end })
    end
    section:AddButton({ Label = "Reset appearance", Callback = function() self:ResetTheme() end }); return section
end
function Window:CreateProfilesPanel(tab)
    local p = self.profile
    local section = tab:CreateSection({ Name = "Profiles", Column = 1 })
    section:AddParagraph({ Label = "Storage: " .. self:GetCapabilities().Storage .. ". Supply a Storage adapter for persistence across sessions.", Height = 58 })
    if p.lastError then section:AddParagraph({ Label = p.lastError }) end
    local nameBox = section:AddTextbox({ Label = "Profile name", Default = "Studio", MaxLength = 64 })
    local names = section:AddDropdown({ Label = "Saved profiles", Options = p:List() })
    local result = section:AddLabel({ Label = "Ready" })
    p.panels = p.panels or {}; table.insert(p.panels, { Names = names, Result = result })
    local function report(ok, err) result:SetLabel(ok and "Done" or tostring(err)); names:SetOptions(p:List()) end
    section:AddButton({ Label = "Save / overwrite", Callback = function() report(p:Save(nameBox:GetValue())) end })
    section:AddButton({ Label = "Load selection", Callback = function() report(p:Load(names:GetValue())) end })
    section:AddButton({ Label = "Rename selection", Callback = function() report(p:Rename(names:GetValue(), nameBox:GetValue())) end })
    section:AddButton({ Label = "Delete selection", Variant = "destructive", Callback = function() report(p:Delete(names:GetValue())) end })
    section:AddToggle({ Label = "Autosave to name", Callback = function(v) p:SetAutosave(v and nameBox:GetValue() or nil) end })
    section:AddToggle({ Label = "Autoload selection", Callback = function(v) p:SetAutoload(v and names:GetValue() or nil) end })
    section:AddButton({ Label = "Run autoload", Callback = function() report(p:Autoload()) end })
    local json = section:AddTextbox({ Label = "Profile JSON", Multiline = true, MaxLength = 1024 * 1024, Placeholder = "Export here, or paste JSON to import" })
    section:AddButton({ Label = "Export JSON", Callback = function() local text, err = p:Export(); if text then json:SetValue(text); self:Copy(text) else report(false, err) end end })
    section:AddButton({ Label = "Import JSON", Callback = function() report(p:Import(json:GetValue())) end })
    section:AddButton({ Label = "Import and overwrite", Confirm = "Overwrite matching profiles with this JSON?", Callback = function() report(p:Import(json:GetValue(), true)) end })
    return section
end

function Window:Destroy()
    if self.dead then return end; self.dead = true
    self:ClosePopup(); self.capture = nil; self:_stopDrag()
    self.scope:destroy(); self.profile.scope:destroy()
    for _, n in ipairs(table.clone(self.notifications)) do n:Dismiss() end
    for _, c in ipairs(table.clone(self.controls)) do c:Destroy() end
    if self.blur then self.blur:Destroy() end
    if GS.SelectedObject and GS.SelectedObject:IsDescendantOf(self.screen) then GS.SelectedObject = nil end
    self.screen:Destroy(); table.clear(self.styles); table.clear(self.ids)
    if activeWindow == self then activeWindow = nil end
end

return Revenge
