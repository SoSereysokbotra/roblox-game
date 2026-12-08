--!nonstrict
-- ThrowRules: the one launch input that both sides must agree on.
--
-- The server always computes the launch origin from its own character data
-- (THR-05); the client never sends an origin. The preview and the visual need
-- the same origin rule, though, or the predicted arc and the real flight
-- differ by the offset. Keeping the offset here means P1-T4/T6 read it instead
-- of inventing one.
--
-- Everything else about the launch — speed, angle, gravity — comes from
-- FoodDefinitions and TrajectoryMath. Never add a client-supplied value here.

local ThrowRules = {}

-- Fixed hand offset added to the character's HumanoidRootPart position.
-- World-space (not rotated), because the throw starts upright in both the
-- preview and the server.
ThrowRules.OriginOffset = Vector3.new(0, 1.5, 0)

return ThrowRules
