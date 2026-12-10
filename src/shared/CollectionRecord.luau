--!strict
-- Pure, versioned, monotonic discoveries. Unsupported/corrupt data fails closed.
local Record = {}

function Record.decode(value, known)
	if value == nil then
		return { version = 1, discoveries = {} }
	end
	if type(value) ~= "table" or value.version ~= 1 or type(value.discoveries) ~= "table" then
		return nil, "Unsupported collection record"
	end
	local copy = { version = 1, discoveries = {} }
	for id, found in value.discoveries do
		if type(id) ~= "string" or not known[id] or found ~= true then
			return nil, "Invalid discovery"
		end
		copy.discoveries[id] = true
	end
	return copy
end

function Record.merge(a, b)
	local result = { version = 1, discoveries = table.clone(a.discoveries) }
	for id in b.discoveries do
		result.discoveries[id] = true
	end
	return result
end

function Record.count(record)
	local count = 0
	for _ in record.discoveries do
		count += 1
	end
	return count
end

return Record
