return function(Revenge, parent)
	local first = Revenge:CreateWindow({ Title = "Editor", Parent = parent, MenuKey = "Insert" })
	local second = Revenge:CreateWindow({ Title = "Inspector", Parent = parent, MenuKey = "Home" })
	second.Theme:Preset("Mint")
	local section = first:CreateTab({ Name = "Workspace", Icon = "home" }):CreateSection({ Name = "Windows" })
	section:AddButton({
		Label = "Close inspector",
		Text = "Close",
		OnClick = function()
			second:Destroy()
		end,
	})
	return first, second
end
