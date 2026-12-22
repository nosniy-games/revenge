-- Persistence integration example. This memory adapter can be replaced by
-- application-owned storage. Never put server secrets in a client adapter.
return function(window)
	local records = {}
	local profiles = window:CreateProfiles({
		Application = "MyApp",
		Project = "Editor",
		Adapter = {
			Read = function(name)
				return records[name]
			end,
			Write = function(name, json)
				records[name] = json
			end,
			Delete = function(name)
				records[name] = nil
			end,
			List = function()
				local out = {}
				for name in pairs(records) do
					table.insert(out, name)
				end
				return out
			end,
		},
	})
	return profiles
end
