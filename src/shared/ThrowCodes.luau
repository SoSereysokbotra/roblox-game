--!nonstrict
-- ThrowCodes: the shared vocabulary for throw outcomes (THR-07) and server
-- rejection reasons (§6.6). Codes are stable identifiers; player-facing text
-- belongs to the client presenter (FBK-04), not here.
--
-- Rejection reasons are also what the server counts per player for debugging
-- (SEC-05). Adding a code is a contract change: record it in STATUS.md.

local ThrowCodes = {}

ThrowCodes.Outcome = {
	GREAT = "GREAT", -- first contact was the feed zone
	HIT = "HIT", -- first contact was the body volume
	NEAR_MISS = "NEAR_MISS", -- environment contact near an animal
	MISS = "MISS", -- any other ending, including a flight timeout
}

ThrowCodes.RejectReason = {
	MALFORMED = "MALFORMED", -- wrong types, non-finite numbers, unusable aim
	RATE_LIMITED = "RATE_LIMITED", -- token bucket empty
	DUPLICATE = "DUPLICATE", -- clientSeq already seen
	NO_CHARACTER = "NO_CHARACTER", -- no living character with a root part
	OUT_OF_ZONE = "OUT_OF_ZONE", -- origin outside the throw zone
	FOOD_MISMATCH = "FOOD_MISMATCH", -- foodId is not the equipped food
	NOT_OWNED = "NOT_OWNED", -- reserved for P3 ownership checks
	COOLDOWN = "COOLDOWN", -- server-enforced throw cooldown
	TOO_MANY = "TOO_MANY", -- MaxInFlightPerPlayer reached
}

function ThrowCodes.isOutcome(value: any): boolean
	return typeof(value) == "string" and ThrowCodes.Outcome[value] ~= nil
end

function ThrowCodes.isRejectReason(value: any): boolean
	return typeof(value) == "string" and ThrowCodes.RejectReason[value] ~= nil
end

return ThrowCodes
