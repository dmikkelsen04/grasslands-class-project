--!strict
-- Inject storage, record codec and wait so failure paths also run outside Roblox.
local Profiles = {}
Profiles.__index = Profiles

function Profiles.new(store, record, known, waitForRetry)
	return setmetatable(
		{ store = store, record = record, known = known, wait = waitForRetry },
		Profiles
	)
end

function Profiles:_retry(callback)
	local result
	for attempt = 1, 3 do
		local ok, value = pcall(callback)
		if ok then
			return true, value
		end
		result = value
		if attempt < 3 then
			self.wait(attempt)
		end
	end
	return false, tostring(result)
end

function Profiles:Load(userId)
	local profile =
		{ userId = userId, ready = false, status = "Load failed", revision = 0, savedRevision = 0 }
	local ok, raw = self:_retry(function()
		return self.store:GetAsync("User_" .. tostring(userId))
	end)
	if not ok then
		return profile
	end
	local record = self.record.decode(raw, self.known)
	if not record then
		profile.status = "Unsupported save data"
		return profile
	end
	profile.data = record
	profile.ready = true
	profile.status = "Saved"
	return profile
end

function Profiles:Award(profile, id)
	if not profile or not profile.ready or not self.known[id] then
		return false, false
	end
	local isNew = not profile.data.discoveries[id]
	if isNew then
		profile.data.discoveries[id] = true
		profile.revision += 1
		profile.status = "Unsaved discoveries"
	end
	return true, isNew
end

function Profiles:Save(profile)
	if not profile or not profile.ready or profile.saving then
		return false
	end
	if profile.savedRevision == profile.revision then
		return true
	end
	profile.saving = true
	profile.status = "Saving..."
	local revision = profile.revision
	local snapshot = self.record.decode(profile.data, self.known)
	local ok, result = self:_retry(function()
		return self.store:UpdateAsync("User_" .. tostring(profile.userId), function(previous, info)
			local valid = self.record.decode(previous, self.known)
			if not valid then
				-- Cancel rather than replace unknown or damaged records.
				return nil
			end
			local users = if profile.userId > 0 then { profile.userId } else {}
			return self.record.merge(valid, snapshot),
				users,
				if info then info:GetMetadata() else {}
		end)
	end)
	profile.saving = false
	local saved = if ok and result ~= nil then self.record.decode(result, self.known) else nil
	if not saved then
		profile.status = "Save failed - retrying"
		return false
	end
	-- Preserve discoveries earned while the network request yielded.
	profile.data = self.record.merge(saved, profile.data)
	profile.savedRevision = revision
	profile.status = if profile.revision == revision then "Saved" else "Unsaved discoveries"
	return true
end

return Profiles
