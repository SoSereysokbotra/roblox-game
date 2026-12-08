--!nonstrict
-- ThrowConfig (server only, spec §5): the authoritative throw values and the
-- Workspace contract that ThrowService needs. This folder is never replicated,
-- so validation and tuning values here cannot be read or changed by a client.
--
-- Numbers live here, not in the service logic, so tuning is a one-file change.
-- Values are the `PROPOSED` starting values from spec §5.

local ThrowConfig = {}

-- Flight and resolution (§5, §6.7) ------------------------------------------
ThrowConfig.MaxFlightTime = 4 -- seconds; a flight this long ends as MISS
ThrowConfig.Step = 0.01 -- seconds per sub-step; about 1 stud at max speed
ThrowConfig.NearMissRadius = 4 -- studs from a body volume, feedback only

-- Request validation (§5, §6.6) --------------------------------------------
ThrowConfig.ServerTimingGrace = 0.05 -- seconds of cooldown tolerance
ThrowConfig.MaxInFlightPerPlayer = 3
ThrowConfig.ThrowRateCapacity = 3 -- token bucket size
ThrowConfig.ThrowRatePerSecond = 2 -- token refill
ThrowConfig.MaxFoodIdLength = 32
ThrowConfig.MaxClientSeq = 2 ^ 53 -- above this a sequence number is absurd

-- Launch origin (THR-05) comes from `Shared.ThrowRules.OriginOffset`, because
-- the client preview needs the same value. The client never supplies an
-- origin, speed, or velocity.

-- Workspace contract (D-27 approved 2026-12-08, spec §6.7). P1-T2 must tag the
-- greybox geometry with these CollectionService tags:
--   ThrowZone  - part(s) a throw may start inside (HAB-02). Hidden, non-colliding.
--   TargetBody - invisible body hit volume -> HIT
--   TargetFeed - invisible feed-zone volume -> GREAT
-- Tag the BasePart itself, not a parent model: the flight cast reads the tag on
-- the instance it hit. Hit volumes must not collide with player characters.
-- A feed zone must be reachable from the throw side, because contact
-- classification uses the FIRST volume the cast touches.
ThrowConfig.Tags = {
	ThrowZone = "ThrowZone",
	TargetBody = "TargetBody",
	TargetFeed = "TargetFeed",
}

-- Optional string attribute on a hit volume. P1 sends it through when present;
-- P2 uses it to attribute the animal.
ThrowConfig.AnimalIdAttribute = "AnimalId"

return ThrowConfig
