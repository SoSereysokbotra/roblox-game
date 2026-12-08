--!nonstrict
-- ThrowService (P1-T3, spec §6.3–6.7, SEC-01/02/03/05/06, PERF-01/02/04):
-- the server authority for throwing.
--
-- It owns: request validation and rejection (§6.6), per-player rate, sequence,
-- cooldown and in-flight caps, the launch, the single flight loop, hit
-- classification, and the ThrowStarted / ThrowResolved broadcasts.
--
-- It does not own: rewards (P3, ECO-01..05), animal reactions (P2, ANI-05),
-- player profiles (P3, PlayerStateService), or any client input. A client
-- supplies only a horizontal aim direction and a power value (CTL-01); origin,
-- speed, angle, gravity, hit, quality, and outcome are all computed here.
--
-- The arc uses TrajectoryMath's primitives (launchVelocity, gravityVector,
-- positionAt) — the same ones the client preview calls, so preview and
-- resolution cannot drift (THR-01, §6.7).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FoodDefinitions = require(Shared.FoodDefinitions)
local Remotes = require(Shared.Remotes)
local ThrowCodes = require(Shared.ThrowCodes)
local ThrowRules = require(Shared.ThrowRules)
local TrajectoryMath = require(Shared.TrajectoryMath)

local ThrowConfig = require(script.Parent.ThrowConfig)

local Outcome = ThrowCodes.Outcome
local Reason = ThrowCodes.RejectReason

local EPSILON = 1e-6

local ThrowService = {}

local started = false
local heartbeatConnection: RBXScriptConnection? = nil
local remotes: any = nil

-- Per-player session state. All of it is cleared on leave (PERF-04).
local lastSequence: { [number]: number } = {}
local lastAcceptedAt: { [number]: number } = {}
local buckets: { [number]: { tokens: number, lastRefill: number } } = {}
local rejectionCounts: { [number]: { [string]: number } } = {}
local inFlightCount: { [number]: number } = {}

-- throwId (string) -> flight record. The single in-flight table (PERF-01).
local inFlight: { [string]: any } = {}
local nextThrowNumber = 1

local zoneWarningShown = false

local function isFiniteNumber(value: any): boolean
	if typeof(value) ~= "number" then
		return false
	end
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function isInteger(value: any): boolean
	return isFiniteNumber(value) and value == math.floor(value)
end

local function serverNow(): number
	-- Synced with clients, so a client can align its visual to the launch.
	return workspace:GetServerTimeNow()
end

-- Recording -----------------------------------------------------------------

local function recordRejection(player: Player, reason: string)
	local userId = player.UserId
	local counts = rejectionCounts[userId]
	if not counts then
		counts = {}
		rejectionCounts[userId] = counts
	end
	counts[reason] = (counts[reason] or 0) + 1
	-- SEC-05: reason-coded, observable, never changes gameplay state.
	warn(string.format("[ThrowService] rejected %s (%d): %s", player.Name, userId, reason))
end

local function reject(player: Player, clientSeq: number?, reason: string)
	recordRejection(player, reason)
	if remotes then
		remotes.ThrowRejected:FireClient(player, {
			clientSeq = clientSeq or 0,
			reason = reason,
		})
	end
end

-- Request validation (§6.6) -------------------------------------------------

-- Token bucket, per player. Touched before anything expensive.
local function takeToken(player: Player): boolean
	local userId = player.UserId
	local now = os.clock()
	local bucket = buckets[userId]
	if not bucket then
		bucket = { tokens = ThrowConfig.ThrowRateCapacity, lastRefill = now }
		buckets[userId] = bucket
	end
	local refill = (now - bucket.lastRefill) * ThrowConfig.ThrowRatePerSecond
	if refill > 0 then
		bucket.tokens = math.min(ThrowConfig.ThrowRateCapacity, bucket.tokens + refill)
		bucket.lastRefill = now
	end
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

-- The living character's root part, or nil (E-04). Never trusts client data
-- about the character (SEC-06).
local function getRootPart(player: Player): BasePart?
	local character = player.Character
	if not character then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health <= 0 then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

-- true inside the throw zone, false outside, nil when no zone is authored yet.
-- The nil case is a temporary P1 window: P1-T2 tags the greybox ThrowZone and
-- this fallback is removed with it. It never widens the check once a zone
-- exists, so it cannot mask an OUT_OF_ZONE exploit in a built habitat.
local function isInsideThrowZone(position: Vector3): boolean?
	local zones = CollectionService:GetTagged(ThrowConfig.Tags.ThrowZone)
	local foundZone = false
	for _, zone in ipairs(zones) do
		if zone:IsA("BasePart") then
			foundZone = true
			local localPoint = zone.CFrame:PointToObjectSpace(position)
			local half = zone.Size / 2
			if
				math.abs(localPoint.X) <= half.X + EPSILON
				and math.abs(localPoint.Y) <= half.Y + EPSILON
				and math.abs(localPoint.Z) <= half.Z + EPSILON
			then
				return true
			end
		end
	end
	if not foundZone then
		return nil
	end
	return false
end

-- P1 has one food and no profile yet (P3 adds PlayerStateService and the
-- equipped-food record). Every player holds the default food, so a request
-- naming any other food is a mismatch (FOOD_MISMATCH).
local function getEquippedFoodId(_player: Player): string
	return FoodDefinitions.DefaultFoodId
end

-- Flight resolution (§6.7) --------------------------------------------------

local function gatherExclusions(): { Instance }
	-- MP-02: food ignores every player character. There is no server-side food
	-- part in P1; when one exists, add it here too.
	local list: { Instance } = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then
			table.insert(list, player.Character)
		end
	end
	return list
end

local function animalIdOf(instance: Instance): string?
	local animalId = instance:GetAttribute(ThrowConfig.AnimalIdAttribute)
	if typeof(animalId) == "string" and #animalId > 0 then
		return animalId
	end
	return nil
end

-- Environment contact near an animal reads as NEAR_MISS (THR-07).
local function isNearBody(position: Vector3, overlapParams: OverlapParams): boolean
	local parts = workspace:GetPartBoundsInRadius(position, ThrowConfig.NearMissRadius, overlapParams)
	for _, part in ipairs(parts) do
		if
			CollectionService:HasTag(part, ThrowConfig.Tags.TargetBody)
			or CollectionService:HasTag(part, ThrowConfig.Tags.TargetFeed)
		then
			return true
		end
	end
	return false
end

-- Casts one sub-step and classifies the first contact, or nil for no contact.
local function castSegment(
	record: any,
	fromPosition: Vector3,
	toPosition: Vector3,
	raycastParams: RaycastParams,
	overlapParams: OverlapParams
): { outcome: string, position: Vector3, animalId: string? }?
	local delta = toPosition - fromPosition
	if delta.Magnitude < EPSILON then
		return nil
	end
	local result = workspace:Spherecast(fromPosition, record.radius, delta, raycastParams)
	if not result then
		return nil
	end
	local instance = result.Instance
	if CollectionService:HasTag(instance, ThrowConfig.Tags.TargetFeed) then
		return { outcome = Outcome.GREAT, position = result.Position, animalId = animalIdOf(instance) }
	end
	if CollectionService:HasTag(instance, ThrowConfig.Tags.TargetBody) then
		return { outcome = Outcome.HIT, position = result.Position, animalId = animalIdOf(instance) }
	end
	local outcome = if isNearBody(result.Position, overlapParams) then Outcome.NEAR_MISS else Outcome.MISS
	return { outcome = outcome, position = result.Position, animalId = nil }
end

local function broadcastResolved(record: any, outcome: string, contactPoint: Vector3, animalId: string?)
	if not remotes then
		return
	end
	-- P1 sends no reward (P3) and no reaction state (P2); both are added to
	-- this payload by their own tasks, so P1 clients must tolerate nil fields.
	remotes.ThrowResolved:FireAllClients({
		throwId = record.id,
		throwerUserId = record.userId,
		outcome = outcome,
		quality = outcome,
		animalId = animalId,
		contactPoint = contactPoint,
	})
end

-- ECO-03 shape for later: the throw leaves the table before anything is paid,
-- so a second resolution of the same id cannot happen.
local function resolveThrow(record: any, outcome: string, contactPoint: Vector3, animalId: string?)
	if record.finished then
		return
	end
	record.finished = true
	if inFlight[record.id] == nil then
		return
	end
	inFlight[record.id] = nil

	local remaining = (inFlightCount[record.userId] or 1) - 1
	inFlightCount[record.userId] = if remaining > 0 then remaining else 0

	broadcastResolved(record, outcome, contactPoint, animalId)
end

-- Advances one throw as far as the server clock allows. Bounded by
-- MaxFlightTime, which ends the flight as MISS (THR-06).
local function advanceThrow(record: any, elapsed: number, raycastParams: RaycastParams, overlapParams: OverlapParams)
	while not record.finished do
		local fromTime = record.index * ThrowConfig.Step
		local toTime = math.min(fromTime + ThrowConfig.Step, ThrowConfig.MaxFlightTime)

		if toTime <= fromTime then
			local endPoint = TrajectoryMath.positionAt(record.origin, record.velocity, record.gravity, fromTime)
			resolveThrow(record, Outcome.MISS, endPoint, nil)
			return
		end
		if toTime > elapsed then
			return -- this sub-step has not happened yet
		end

		local fromPosition = TrajectoryMath.positionAt(record.origin, record.velocity, record.gravity, fromTime)
		local toPosition = TrajectoryMath.positionAt(record.origin, record.velocity, record.gravity, toTime)
		local contact = castSegment(record, fromPosition, toPosition, raycastParams, overlapParams)
		if contact then
			resolveThrow(record, contact.outcome, contact.position, contact.animalId)
			return
		end

		record.index += 1
		if toTime >= ThrowConfig.MaxFlightTime then
			resolveThrow(record, Outcome.MISS, toPosition, nil)
			return
		end
	end
end

-- PERF-02: one loop steps every in-flight throw.
local function stepAllThrows()
	if next(inFlight) == nil then
		return
	end
	local now = serverNow()

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = gatherExclusions()
	raycastParams.IgnoreWater = true

	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	overlapParams.FilterDescendantsInstances = raycastParams.FilterDescendantsInstances

	for _, record in inFlight do
		advanceThrow(record, now - record.startTime, raycastParams, overlapParams)
	end
end

-- Accepted throw ------------------------------------------------------------

local function launchThrow(
	player: Player,
	clientSeq: number,
	food: any,
	direction: Vector3,
	power: number,
	origin: Vector3
)
	local velocity = TrajectoryMath.launchVelocity(food, direction, power)
	if not velocity then
		return -- unreachable: the request handler normalized the same inputs
	end

	local throwNumber = nextThrowNumber
	nextThrowNumber += 1

	local record = {
		id = string.format("t%d", throwNumber),
		userId = player.UserId,
		clientSeq = clientSeq,
		foodId = food.id,
		origin = origin,
		velocity = velocity,
		gravity = TrajectoryMath.gravityVector(food, workspace.Gravity),
		radius = food.ProjectileRadius,
		startTime = serverNow(),
		index = 0, -- the last sub-step position already checked
		finished = false,
	}

	inFlight[record.id] = record
	inFlightCount[record.userId] = (inFlightCount[record.userId] or 0) + 1

	if remotes then
		remotes.ThrowStarted:FireAllClients({
			throwId = record.id,
			throwerUserId = record.userId,
			clientSeq = clientSeq,
			foodId = record.foodId,
			origin = record.origin,
			launchVelocity = record.velocity,
			gravity = record.gravity,
			serverStartTime = record.startTime,
		})
	end
end

-- Request handler (§6.3 step 2, §6.6) ---------------------------------------

local function onRequestThrow(player: Player, payload: any)
	-- 1. Shape. Treat the payload as hostile (SEC-02). Extra fields are ignored
	-- (THR-05, TST-SEC-3).
	if typeof(payload) ~= "table" then
		reject(player, nil, Reason.MALFORMED)
		return
	end

	local clientSeq = payload.clientSeq
	if not isInteger(clientSeq) or clientSeq < 1 or clientSeq > ThrowConfig.MaxClientSeq then
		reject(player, if isFiniteNumber(clientSeq) then clientSeq else nil, Reason.MALFORMED)
		return
	end

	local foodId = payload.foodId
	if typeof(foodId) ~= "string" or #foodId == 0 or #foodId > ThrowConfig.MaxFoodIdLength then
		reject(player, clientSeq, Reason.MALFORMED)
		return
	end

	local aimDirection = payload.aimDirection
	if not TrajectoryMath.isValidVector(aimDirection) then
		reject(player, clientSeq, Reason.MALFORMED)
		return
	end

	local power = payload.power
	if not isFiniteNumber(power) then
		reject(player, clientSeq, Reason.MALFORMED)
		return
	end

	-- 2. Rate.
	if not takeToken(player) then
		reject(player, clientSeq, Reason.RATE_LIMITED)
		return
	end

	-- 3. Sequence. Recording it here means a replayed request cannot pass this
	-- check later, even if this one fails a downstream check (E-02).
	local lastSeq = lastSequence[player.UserId]
	if lastSeq and clientSeq <= lastSeq then
		reject(player, clientSeq, Reason.DUPLICATE)
		return
	end
	lastSequence[player.UserId] = clientSeq

	-- 4. Player state. The server reads the character itself (SEC-06).
	local root = getRootPart(player)
	if not root then
		reject(player, clientSeq, Reason.NO_CHARACTER)
		return
	end

	-- 5. Zone (HAB-02, E-05).
	local inside = isInsideThrowZone(root.Position)
	if inside == false then
		reject(player, clientSeq, Reason.OUT_OF_ZONE)
		return
	end
	if inside == nil and not zoneWarningShown then
		zoneWarningShown = true
		warn("[ThrowService] no part tagged ThrowZone; the zone check is skipped until P1-T2 authors one")
	end

	-- 6. Food: it must be the server's recorded equipped food.
	local equippedId = getEquippedFoodId(player)
	if foodId ~= equippedId then
		reject(player, clientSeq, Reason.FOOD_MISMATCH)
		return
	end
	local food = FoodDefinitions.get(equippedId)
	if not food then
		warn(string.format("[ThrowService] equipped food %q is not defined", equippedId))
		reject(player, clientSeq, Reason.MALFORMED)
		return
	end

	-- 7. Cooldown, on the server clock (SEC-03. E-03, E-25).
	local now = os.clock()
	local lastAccepted = lastAcceptedAt[player.UserId]
	if lastAccepted and now - lastAccepted < food.Cooldown - ThrowConfig.ServerTimingGrace then
		reject(player, clientSeq, Reason.COOLDOWN)
		return
	end

	-- 8. Concurrency (PERF-01).
	if (inFlightCount[player.UserId] or 0) >= ThrowConfig.MaxInFlightPerPlayer then
		reject(player, clientSeq, Reason.TOO_MANY)
		return
	end

	-- 9. Normalize. A vertical-only direction is unusable (MALFORMED).
	local direction = TrajectoryMath.horizontalDirection(aimDirection)
	local clampedPower = TrajectoryMath.clampPower(power)
	if not direction or not clampedPower then
		reject(player, clientSeq, Reason.MALFORMED)
		return
	end

	-- Accepted: the throw launches at once, from the server's own origin.
	lastAcceptedAt[player.UserId] = os.clock()
	launchThrow(player, clientSeq, food, direction, clampedPower, root.Position + ThrowRules.OriginOffset)
end

-- Cleanup (PERF-04) ---------------------------------------------------------

local function onPlayerRemoving(player: Player)
	local userId = player.UserId
	for throwId, record in inFlight do
		if record.userId == userId then
			-- Discarded without reward; other players never see a result.
			inFlight[throwId] = nil
		end
	end
	inFlightCount[userId] = nil
	lastSequence[userId] = nil
	lastAcceptedAt[userId] = nil
	buckets[userId] = nil
	rejectionCounts[userId] = nil
end

-- Lifecycle -----------------------------------------------------------------

function ThrowService.start()
	assert(RunService:IsServer(), "ThrowService is server-only")
	if started then
		return
	end
	started = true

	Remotes.createServerRemotes()
	remotes = {
		RequestThrow = Remotes.getServerRemote(Remotes.Names.RequestThrow),
		ThrowRejected = Remotes.getServerRemote(Remotes.Names.ThrowRejected),
		ThrowStarted = Remotes.getServerRemote(Remotes.Names.ThrowStarted),
		ThrowResolved = Remotes.getServerRemote(Remotes.Names.ThrowResolved),
	}

	remotes.RequestThrow.OnServerEvent:Connect(onRequestThrow)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	heartbeatConnection = RunService.Heartbeat:Connect(stepAllThrows)
end

-- Test and debug helpers (TST-SEC-*, SEC-05) --------------------------------

function ThrowService.getRejectionCount(userId: number, reason: string): number
	local counts = rejectionCounts[userId]
	if not counts then
		return 0
	end
	return counts[reason] or 0
end

function ThrowService.getActiveThrowCount(): number
	local count = 0
	for _ in inFlight do
		count += 1
	end
	return count
end

return ThrowService
