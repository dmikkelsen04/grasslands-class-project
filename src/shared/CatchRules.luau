--!strict
-- Inputs are measured by the server, never supplied as facts by a client.
local Rules = {}
function Rules.validate(context)
	if not context.ready then
		return false, "Your collection is not loaded. Retry loading first."
	end
	if not context.alive then
		return false, "Respawn before catching."
	end
	if not context.live or not context.known then
		return false, "That creature is no longer available."
	end
	if context.now < context.nextCatch then
		return false, "Wait a moment before catching again."
	end
	if
		context.distance ~= context.distance
		or context.distance > context.range
		or context.distance < 0
	then
		return false, "Move closer to the creature."
	end
	if not context.visible then
		return false, "The path to that creature is blocked."
	end
	return true, "Caught!"
end
return Rules
