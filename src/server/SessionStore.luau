--!strict
-- Explicit local-demo storage. Never used as a fallback after a cloud error.
local SessionStore = {}
function SessionStore.new()
	local data = {}
	return {
		GetAsync = function(_, key)
			return data[key]
		end,
		UpdateAsync = function(_, key, transform)
			local nextValue = transform(data[key])
			if nextValue ~= nil then
				data[key] = nextValue
			end
			return nextValue
		end,
	}
end
return SessionStore
