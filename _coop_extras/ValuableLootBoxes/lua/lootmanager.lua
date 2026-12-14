local HIGH_VALUE_SMALL_LOOT_FLOOR = {
	vault_loot_gold = 22000,
	federali_medal = 23000,
	vault_loot_jewels = 24000,
	mus_small_artifact = 25000,
	special_deposit_box = 26000,
	vault_loot_diamond_collection = 27500,
	diamondheist_big_diamond = 30000
}

local orig_get_real_value = LootManager.get_real_value
function LootManager:get_real_value(carry_id, multiplier, ...)
	local val = orig_get_real_value(self, carry_id, multiplier, ...)
	if not (tweak_data and tweak_data.carry and tweak_data.carry.small_loot and tweak_data.carry.small_loot[carry_id]) then
		return val
	end

	local floor_val = HIGH_VALUE_SMALL_LOOT_FLOOR[carry_id]
	if floor_val and type(val) == "number" then
		local mult = tonumber(multiplier) or 1
		return math.max(val, math.round(floor_val * mult))
	end
	return val
end

Hooks:PostHook(LootManager, "init", "ValuableLootBoxes_ResetOnLootInit", function()
	if _G.ValuableLootBoxes and _G.ValuableLootBoxes.reset_level_state then
		_G.ValuableLootBoxes:reset_level_state()
	end
end)
