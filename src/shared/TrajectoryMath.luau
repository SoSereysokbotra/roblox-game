--!nonstrict
-- TrajectoryMath (THR-01, THR-05, §6.7): the single implementation of the
-- throw arc. The client preview, the client visual, and the server resolution
-- all call these functions with the same food profile, so they cannot drift.
--
-- Pure by design: no instances, no services, no state. The world gravity
-- magnitude is passed in by the caller so this module stays testable.

local FoodDefinitions = require(script.Parent.FoodDefinitions)

export type FoodDefinition = FoodDefinitions.FoodDefinition

export type TrajectoryOptions = {
	gravity: number?, -- world gravity magnitude; defaults to DEFAULT_GRAVITY
	groundY: number?, -- Y of the landing surface used for the preview
	maxFlightTime: number?, -- seconds; flights longer than this are cut off
	step: number?, -- seconds between sampled points
}

export type Trajectory = {
	origin: Vector3,
	velocity: Vector3,
	gravity: Vector3,
	points: { Vector3 }, -- first point is the origin, last is the end of the flight
	landingPoint: Vector3?, -- nil when the flight never reaches groundY in time
	flightTime: number, -- seconds from launch to the last point
	step: number,
}

local TrajectoryMath = {}

TrajectoryMath.DEFAULT_GRAVITY = 196.2
TrajectoryMath.DEFAULT_GROUND_Y = 0
TrajectoryMath.DEFAULT_MAX_FLIGHT_TIME = 4 -- spec §5 MaxFlightTime
TrajectoryMath.DEFAULT_STEP = 0.01 -- seconds; keeps sub-steps near 1 stud
TrajectoryMath.MAX_STEPS = 2000 -- bounds the work for any request; when hit, the step is widened

local EPSILON = 1e-6

local function isFiniteNumber(value: any): boolean
	if typeof(value) ~= "number" then
		return false
	end
	return value == value and value ~= math.huge and value ~= -math.huge
end

function TrajectoryMath.isValidVector(value: any): boolean
	if typeof(value) ~= "Vector3" then
		return false
	end
	return isFiniteNumber(value.X) and isFiniteNumber(value.Y) and isFiniteNumber(value.Z)
end

-- Drops the vertical part and normalizes. Returns nil for a non-finite or
-- (near) zero horizontal direction, which the server reports as MALFORMED.
function TrajectoryMath.horizontalDirection(direction: Vector3): Vector3?
	if not TrajectoryMath.isValidVector(direction) then
		return nil
	end
	local horizontal = Vector3.new(direction.X, 0, direction.Z)
	local magnitude = horizontal.Magnitude
	if magnitude < EPSILON then
		return nil
	end
	return horizontal / magnitude
end

function TrajectoryMath.clampPower(power: number?): number?
	if not isFiniteNumber(power) then
		return nil
	end
	return math.clamp(power :: number, 0, 1)
end

function TrajectoryMath.speedForPower(food: FoodDefinition, power: number): number
	local clamped = math.clamp(power, 0, 1)
	return food.MinSpeed + (food.MaxSpeed - food.MinSpeed) * clamped
end

function TrajectoryMath.gravityVector(food: FoodDefinition, gravityMagnitude: number?): Vector3
	local magnitude = gravityMagnitude
	if not isFiniteNumber(magnitude) then
		magnitude = TrajectoryMath.DEFAULT_GRAVITY
	end
	return Vector3.new(0, -(magnitude :: number) * food.GravityScale, 0)
end

-- Launch velocity from a horizontal aim direction and a 0..1 power value.
-- The server always calls this with its own origin and its validated power.
function TrajectoryMath.launchVelocity(food: FoodDefinition, direction: Vector3, power: number): Vector3?
	local horizontal = TrajectoryMath.horizontalDirection(direction)
	local clamped = TrajectoryMath.clampPower(power)
	if not horizontal or not clamped then
		return nil
	end
	local angle = math.rad(food.LaunchAngle)
	local speed = TrajectoryMath.speedForPower(food, clamped)
	local horizontalSpeed = speed * math.cos(angle)
	return Vector3.new(
		horizontal.X * horizontalSpeed,
		speed * math.sin(angle),
		horizontal.Z * horizontalSpeed
	)
end

function TrajectoryMath.positionAt(origin: Vector3, velocity: Vector3, gravity: Vector3, t: number): Vector3
	return origin + velocity * t + gravity * (0.5 * t * t)
end

-- Earliest non-negative time at which the arc reaches groundY, or nil.
function TrajectoryMath.timeToGround(
	origin: Vector3,
	velocity: Vector3,
	gravity: Vector3,
	groundY: number
): number?
	local a = 0.5 * gravity.Y
	local b = velocity.Y
	local c = origin.Y - groundY

	if math.abs(a) < EPSILON then
		if math.abs(b) < EPSILON then
			return nil
		end
		local t = -c / b
		return if t >= 0 then t else nil
	end

	local discriminant = b * b - 4 * a * c
	if discriminant < 0 then
		return nil
	end

	local root = math.sqrt(discriminant)
	local t1 = (-b - root) / (2 * a)
	local t2 = (-b + root) / (2 * a)
	local earliest: number? = nil
	for _, t in ipairs({ t1, t2 }) do
		if t >= 0 and (earliest == nil or t < earliest) then
			earliest = t
		end
	end
	return earliest
end

-- Builds the arc as sampled points, shared by preview, visual, and server.
-- Returns nil when the aim input is unusable (the server maps this to MALFORMED).
function TrajectoryMath.solve(
	food: FoodDefinition,
	origin: Vector3,
	direction: Vector3,
	power: number,
	options: TrajectoryOptions?
): Trajectory?
	if not TrajectoryMath.isValidVector(origin) or not food then
		return nil
	end

	local clamped = TrajectoryMath.clampPower(power)
	if not clamped then
		return nil
	end

	local velocity = TrajectoryMath.launchVelocity(food, direction, clamped)
	if not velocity then
		return nil
	end

	local opts = options or {}
	local gravityMagnitude = opts.gravity
	if not isFiniteNumber(gravityMagnitude) then
		gravityMagnitude = TrajectoryMath.DEFAULT_GRAVITY
	end
	local groundY = opts.groundY
	if not isFiniteNumber(groundY) then
		groundY = TrajectoryMath.DEFAULT_GROUND_Y
	end
	local maxFlightTime = opts.maxFlightTime
	if not isFiniteNumber(maxFlightTime) or (maxFlightTime :: number) <= 0 then
		maxFlightTime = TrajectoryMath.DEFAULT_MAX_FLIGHT_TIME
	end
	local step = opts.step
	if not isFiniteNumber(step) or (step :: number) <= 0 then
		step = TrajectoryMath.DEFAULT_STEP
	end

	local gravity = TrajectoryMath.gravityVector(food, gravityMagnitude)

	local groundTime = TrajectoryMath.timeToGround(origin, velocity, gravity, groundY :: number)
	local landsInTime = groundTime ~= nil and groundTime <= maxFlightTime
	local flightTime = if landsInTime then (groundTime :: number) else (maxFlightTime :: number)

	-- Keep the whole flight represented. If the requested step would need more
	-- than MAX_STEPS samples, widen the step instead of dropping the end of the
	-- arc (a truncated arc would report a landing point short of the real one).
	local stepSize = step :: number
	local steps = math.ceil(flightTime / stepSize)
	if steps > TrajectoryMath.MAX_STEPS then
		steps = TrajectoryMath.MAX_STEPS
		stepSize = flightTime / steps
	end

	local points: { Vector3 } = {}
	for i = 0, steps do
		local t = math.min(i * stepSize, flightTime)
		table.insert(points, TrajectoryMath.positionAt(origin, velocity, gravity, t))
		if t >= flightTime then
			break
		end
	end

	local landingPoint: Vector3? = nil
	if landsInTime then
		landingPoint = TrajectoryMath.positionAt(origin, velocity, gravity, flightTime)
	end

	return {
		origin = origin,
		velocity = velocity,
		gravity = gravity,
		points = points,
		landingPoint = landingPoint,
		flightTime = flightTime,
		step = stepSize,
	}
end

return TrajectoryMath
