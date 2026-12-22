--!strict
-- Public structural types. Import with `local Types = require(Revenge.Types)`.
export type Subscription = { Connected: boolean, Disconnect: (self: Subscription) -> () }
export type ColorValue = { Hex: string, Alpha: number }
export type KeybindValue = { Key: string, Mode: "Toggle" | "Hold" | "Always" }
export type ThemeTokens = {
	Background: string?,
	Sidebar: string?,
	Panel: string?,
	Surface: string?,
	Border: string?,
	Text: string?,
	Secondary: string?,
	Muted: string?,
	Accent: string?,
	Success: string?,
	Warning: string?,
	Error: string?,
	Font: ("Gotham" | "SourceSans" | "Arial" | "RobotoMono")?,
	Scale: number?,
	Density: number?,
	Motion: number?,
	Transparency: number?,
	ReducedMotion: boolean?,
	Blur: boolean?,
}
export type ControlConfig<T> = {
	Id: string?,
	Label: string?,
	Default: T?,
	Disabled: boolean?,
	Tooltip: string?,
	Callback: ((T) -> ())?,
}
export type Control<T> = {
	Id: string,
	Label: string,
	Kind: string,
	Disabled: boolean,
	GetValue: (self: Control<T>) -> T,
	SetValue: (self: Control<T>, value: T, silent: boolean?) -> boolean,
	SetDisabled: (self: Control<T>, boolean) -> (),
	SetVisible: (self: Control<T>, boolean) -> (),
	SetLabel: (self: Control<T>, string) -> (),
	OnChanged: (self: Control<T>, (T) -> ()) -> Subscription,
	Tooltip: (self: Control<T>, string) -> Control<T>,
	Destroy: (self: Control<T>) -> (),
	AttachColor: (
		self: Control<T>,
		ControlConfig<ColorValue>
	) -> {
		GetValue: (any) -> ColorValue,
		SetValue: (any, ColorValue, boolean?) -> boolean,
		Destroy: (any) -> (),
		OnChanged: (any, (ColorValue) -> ()) -> Subscription,
	},
	AttachKeybind: (
		self: Control<T>,
		KeybindConfig
	) -> {
		GetValue: (any) -> KeybindValue,
		SetValue: (any, KeybindValue, boolean?) -> boolean,
		Destroy: (any) -> (),
		OnActivated: (any, (boolean) -> ()) -> Subscription,
	},
	AttachSettings: (self: Control<T>, (any, any) -> ()) -> any,
}
export type SliderConfig = ControlConfig<number> & { Min: number?, Max: number?, Step: number?, Unit: string? }
export type RangeConfig =
	ControlConfig<{ number }>
	& { Min: number?, Max: number?, Step: number?, Unit: string? }
export type TextboxConfig = ControlConfig<string> & {
	Placeholder: string?,
	Multiline: boolean?,
	Live: boolean?,
	MaxLength: number?,
	Validate: ((string) -> (boolean, string?))?,
	OnSubmit: ((string) -> ())?,
}
export type DropdownConfig<T> = ControlConfig<T> & { Options: { string }, Multi: boolean? }
export type Dropdown<T> = Control<T> & { SetOptions: (self: Dropdown<T>, { string }) -> () }
export type ButtonConfig = {
	Id: string?,
	Label: string?,
	Disabled: boolean?,
	Tooltip: string?,
	Text: string?,
	Icon: string?,
	Width: number?,
	Style: ("Normal" | "Accent" | "Destructive")?,
	Loading: boolean?,
	Confirm: (boolean | string)?,
	OnClick: (() -> ())?,
	Callback: (() -> ())?,
}
export type Button = Control<any> & { SetLoading: (self: Button, boolean) -> () }
export type KeybindConfig = ControlConfig<KeybindValue> & { OnActivated: ((boolean) -> ())? }
export type Keybind = Control<KeybindValue> & {
	Active: boolean,
	SetActive: (self: Keybind, boolean) -> (),
	OnActivated: (self: Keybind, (boolean) -> ()) -> Subscription,
	GetConflicts: (self: Keybind) -> { string },
}
export type Section = {
	AddButton: (self: Section, ButtonConfig) -> Button,
	AddToggle: (self: Section, ControlConfig<boolean>) -> Control<boolean>,
	AddCheckbox: (self: Section, ControlConfig<boolean>) -> Control<boolean>,
	AddSlider: (self: Section, SliderConfig) -> Control<number>,
	AddRange: (self: Section, RangeConfig) -> Control<{ number }>,
	AddTextbox: (self: Section, TextboxConfig) -> Control<string>,
	AddDropdown: <T>(self: Section, DropdownConfig<T>) -> Dropdown<T>,
	AddRadio: (self: Section, DropdownConfig<string>) -> Control<string>,
	AddSegmented: (self: Section, DropdownConfig<string>) -> Control<string>,
	AddColorPicker: (
		self: Section,
		ControlConfig<ColorValue> & { Presets: { string }? }
	) -> Control<ColorValue>,
	AddKeybind: (self: Section, KeybindConfig) -> Keybind,
	AddLabel: (self: Section, ControlConfig<any>) -> Control<any>,
	AddParagraph: (
		self: Section,
		ControlConfig<any> & { Text: string? }
	) -> Control<any> & { SetText: (any, string) -> () },
	AddDivider: (self: Section, ControlConfig<any>?) -> Control<any>,
	AddCode: (self: Section, ControlConfig<any> & { Text: string? }) -> Control<any>,
	AddProgress: (self: Section, ControlConfig<number>) -> Control<number>,
	AddSpinner: (self: Section, ControlConfig<any>) -> Control<any>,
	AddImage: (
		self: Section,
		ControlConfig<any> & { Image: string?, Height: number?, AspectRatio: number?, Fallback: string? }
	) -> Control<any> & { SetImage: (any, string) -> () },
	AddTable: (
		self: Section,
		ControlConfig<{ any }> & { Columns: { string }, Rows: { { any } }, Height: number? }
	) -> Control<{ any }> & { SetRows: (any, { { any } }) -> () },
	SetCollapsed: (self: Section, boolean) -> (),
	SetVisible: (self: Section, boolean) -> (),
	Destroy: (self: Section) -> (),
}
export type TabConfig = { Name: string, Icon: string?, Description: string?, Width: number? }
export type Tab = {
	Window: Window,
	CreateSection: (self: Tab, { Name: string?, Column: ("Left" | "Right")? }) -> Section,
	CreateSubTab: (self: Tab, TabConfig) -> Tab,
	Select: (self: Tab) -> Tab,
	SetVisible: (self: Tab, boolean) -> (),
	Destroy: (self: Tab) -> (),
}
export type StorageAdapter = {
	Read: (string) -> string?,
	Write: (string, string) -> (),
	Delete: (string) -> (),
	List: () -> { string },
}
export type ProfileOptions = {
	Application: string?,
	Project: string?,
	Adapter: StorageAdapter?,
	Debounce: number?,
}
export type Profiles = {
	Persistent: boolean,
	List: (self: Profiles) -> { string },
	Export: (self: Profiles) -> string,
	Import: (self: Profiles, string, boolean?) -> { string },
	Save: (self: Profiles, string, boolean?) -> string,
	Load: (self: Profiles, string, boolean?) -> { string },
	Delete: (self: Profiles, string) -> (),
	Rename: (self: Profiles, string, string) -> (),
	SetAutosave: (self: Profiles, string?) -> (),
	SetAutoload: (self: Profiles, string?) -> (),
	Autoload: (self: Profiles, boolean?) -> boolean,
	BindControls: (self: Profiles) -> (),
	BuildPanel: (self: Profiles, Tab) -> Section,
	Destroy: (self: Profiles) -> (),
}
export type ModalConfig = {
	Title: string?,
	Text: string?,
	ConfirmText: string?,
	CancelText: string?,
	Destructive: boolean?,
	Width: number?,
	Height: number?,
	OnConfirm: (() -> ())?,
	OnCancel: (() -> ())?,
	Render: ((any, any) -> ())?,
}
export type NotificationConfig = {
	Title: string?,
	Text: string?,
	Kind: ("Accent" | "Success" | "Warning" | "Error")?,
	Duration: number?,
	Action: { Label: string, Callback: () -> () }?,
}
export type WindowConfig = {
	Title: string?,
	Parent: any?,
	Width: number?,
	Height: number?,
	Footer: string?,
	MenuKey: string?,
	DisplayOrder: number?,
	Theme: ThemeTokens?,
	Capabilities: { [string]: any }?,
}
export type Window = {
	Theme: {
		Set: (any, ThemeTokens) -> (),
		Preset: (any, string) -> (),
		Reset: (any) -> (),
		Tokens: ThemeTokens,
	},
	Controls: { [string]: Control<any> },
	CreateCategory: (self: Window, string) -> any,
	CreateTab: (self: Window, TabConfig) -> Tab,
	CreateProfiles: (self: Window, ProfileOptions?) -> Profiles,
	SetRail: (self: Window, boolean) -> (),
	SetVisible: (self: Window, boolean) -> (),
	SetMenuKey: (self: Window, string) -> (),
	Minimize: (self: Window, boolean?) -> (),
	SetStatus: (self: Window, string) -> (),
	Destroy: (self: Window) -> (),
	Notify: (self: Window, NotificationConfig) -> { SetProgress: (any, number) -> (), Destroy: (any) -> () },
	Confirm: (self: Window, ModalConfig) -> any,
	Modal: (self: Window, ModalConfig) -> any,
	ContextMenu: (self: Window, any, { { Label: string, Callback: () -> () } }) -> any,
	Popover: (self: Window, any, (any, any) -> ()) -> any,
	ClosePopup: (self: Window) -> (),
	Watermark: (self: Window, string) -> { SetText: (any, string) -> (), Destroy: (any) -> () },
	KeybindPanel: (self: Window) -> { Destroy: (any) -> () },
}
export type Library = {
	Version: string,
	CreateWindow: (self: Library, WindowConfig?) -> Window,
	BuildAppearance: (self: Library, Tab) -> Section,
}
return {}
