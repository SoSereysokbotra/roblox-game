--!nonstrict
-- FoodDefinitions (FOOD-01): shared, public food content.
-- This folder replicates to every client. Never put preferences, rewards,
-- ownership, or other authoritative values here (spec §6.1, SEC-04).
--
-- P1 uses ONE food (the "Standard" profile, spec §5 / FOOD-02). P2 adds the
-- Light and Heavy entries; adding a food must not add a new script.

export type FoodDefinition = {
	id: string,
	displayName: string,
	icon: string, -- placeholder: empty until art exists (D-12)
	-- Throw profile, consumed by TrajectoryMath and by server validation.
	MinSpeed: number,
	MaxSpeed: number,
	LaunchAngle: number, -- degrees above horizontal
	GravityScale: number, -- multiplier on the world gravity
	ProjectileRadius: number, -- studs, used for the flight shape-cast
	Cooldown: number, -- seconds, enforced by the server (SEC-03)
	ChargePeriod: number, -- seconds for a full power cycle (THR-02)
}

local Foods: { [string]: FoodDefinition } = {
	Standard = {
		id = "Standard",
		displayName = "Standard Food",
		icon = "",
		MinSpeed = 55,
		MaxSpeed = 100,
		LaunchAngle = 40,
		GravityScale = 1,
		ProjectileRadius = 0.6,
		Cooldown = 0.8,
		ChargePeriod = 1.6,
	},
}

local FoodDefinitions = {}

FoodDefinitions.DefaultFoodId = "Standard"

-- Read-only: each definition and the map holding it are frozen, so no script
-- can tune a shared profile at runtime. Tuning is a source change or a server
-- override, never a mutation of these tables.
for _, food in Foods do
	table.freeze(food)
end
FoodDefinitions.Foods = table.freeze(Foods)

function FoodDefinitions.get(foodId: string?): FoodDefinition?
	if typeof(foodId) ~= "string" then
		return nil
	end
	return Foods[foodId]
end

function FoodDefinitions.getDefault(): FoodDefinition
	local food = Foods[FoodDefinitions.DefaultFoodId]
	assert(food, "FoodDefinitions.DefaultFoodId does not name a defined food")
	return food
end

function FoodDefinitions.isKnownFood(foodId: string?): boolean
	return FoodDefinitions.get(foodId) ~= nil
end

return FoodDefinitions
