_G.ValuableLootBoxes = _G.ValuableLootBoxes or {}
local V = _G.ValuableLootBoxes

V._handled_units = V._handled_units or {}
V._small_loot_unit_pool = V._small_loot_unit_pool or {}
V._bag_spawns_this_heist = V._bag_spawns_this_heist or 0

V.BOX_LOOT_TYPES = {
	money_bundle = true,
	money_bundle_value = true,
	ring_band = true,
	special_deposit_box = true,
	value_gold = true,
	vault_loot_gold = true,
	vault_loot_cash = true,
	vault_loot_coins = true,
	vault_loot_ring = true,
	vault_loot_jewels = true,
	vault_loot_banknotes = true,
	vault_loot_silver = true,
	vault_loot_diamond_collection = true,
	vault_loot_diamond_chest = true,
	vault_loot_chest = true,
	vault_loot_trophy = true,
	vault_loot_macka = true,
	money_wrap_single_bundle_vscaled = true
}

V.BAG_POOL = {
	{ id = "diamonds", label = "Diamantes", weight = 25, pile_unit = "units/payday2/pickups/gen_pku_jewelry/gen_pku_jewelry" },
	{ id = "jewelry", label = "Joias", weight = 25, pile_unit = "units/payday2/pickups/gen_pku_jewelry/gen_pku_jewelry" },
	{ id = "coke", label = "Cocaína", weight = 20, pile_unit = "units/payday2/pickups/gen_pku_cocaine/gen_pku_cocaine" },
	{ id = "gold", label = "Ouro", weight = 15, pile_unit = "units/payday2/pickups/gen_pku_gold/gen_pku_gold" },
	{ id = "money", label = "Dinheiro", weight = 15, pile_unit = "units/payday2/pickups/gen_pku_money/gen_pku_money" }
}

V.HIGH_VALUE_INSTANT = {
	"vault_loot_gold",
	"federali_medal",
	"vault_loot_jewels",
	"mus_small_artifact",
	"special_deposit_box",
	"vault_loot_diamond_collection",
	"diamondheist_big_diamond"
}

V.SMALL_LOOT_FALLBACK_UNITS = {
	"units/payday2/pickups/gen_pku_money_bundle/gen_pku_money_bundle",
	"units/payday2/pickups/gen_pku_ring_band/gen_pku_ring_band",
	"units/payday2/pickups/gen_pku_money_wrap/gen_pku_money_wrap"
}

V.LEVEL_BAG_CONFIG = {
	branchbank = { chance = 0.12, max_extra = 12 },
	bex = { chance = 0.14, max_extra = 20 },
	big = { chance = 0.25, max_extra = 18 },
	roberts = { chance = 0.30, max_extra = 16 },
	arm_cro = { chance = 0.25, max_extra = 10 },
	arm_und = { chance = 0.25, max_extra = 10 },
	arm_hcm = { chance = 0.25, max_extra = 10 },
	arm_par = { chance = 0.25, max_extra = 10 },
	arm_fac = { chance = 0.25, max_extra = 10 }
}
V.DEFAULT_BAG_CONFIG = { chance = 0.18, max_extra = 14 }

function V:reset_level_state()
	self._handled_units = {}
	self._small_loot_unit_pool = {}
	self._bag_spawns_this_heist = 0
end

function V:should_spawn_bag_for_box()
	local level_id = managers.job and managers.job:current_level_id()
	local cfg = (level_id and self.LEVEL_BAG_CONFIG[level_id]) or self.DEFAULT_BAG_CONFIG
	if self._bag_spawns_this_heist >= cfg.max_extra then
		return false
	end
	return math.random() <= cfg.chance
end

function V:pick_weighted_bag(pool)
	pool = pool or self.BAG_POOL
	local total = 0
	for _, entry in ipairs(pool) do
		total = total + entry.weight
	end
	local roll = math.random() * total
	local acc = 0
	for _, entry in ipairs(pool) do
		acc = acc + entry.weight
		if roll <= acc then
			return entry
		end
	end
	return pool[1]
end

function V:pick_high_value_instant()
	local small_loot_tweak = tweak_data and tweak_data.carry and tweak_data.carry.small_loot
	if not small_loot_tweak then
		return "special_deposit_box"
	end
	local candidate = self.HIGH_VALUE_INSTANT[math.random(#self.HIGH_VALUE_INSTANT)]
	if small_loot_tweak[candidate] then
		return candidate
	end
	return "special_deposit_box"
end

function V:get_box_interior_pose(box_unit)
	local oobb = box_unit:oobb()
	if oobb then
		local center = oobb:center()
		local size = oobb:size()
		local pos = Vector3(center.x, center.y, center.z - size.z * 0.28)
		return pos, box_unit:rotation()
	end
	return box_unit:position(), box_unit:rotation()
end

function V:try_spawn_bag(box_unit)
	if not Network:is_server() or not managers.player or not alive(box_unit) then
		return false
	end

	local loaded_pool = {}
	if PackageManager and PackageManager.has then
		local ids_unit = Idstring("unit")
		for _, entry in ipairs(self.BAG_POOL) do
			if entry.pile_unit and PackageManager:has(ids_unit, Idstring(entry.pile_unit)) then
				table.insert(loaded_pool, entry)
			end
		end
	end

	local picked = self:pick_weighted_bag(#loaded_pool > 0 and loaded_pool or self.BAG_POOL)
	if not picked or not (tweak_data and tweak_data.carry and tweak_data.carry[picked.id]) then
		return false
	end

	local pos, rot = self:get_box_interior_pose(box_unit)
	local spawned

	if #loaded_pool > 0 and picked.pile_unit then
		local ok, pile = pcall(World.spawn_unit, World, Idstring(picked.pile_unit), pos, rot)
		if ok and alive(pile) then
			local ext = pile:interaction()
			if ext then
				ext._infamy_loot_cloned = true
				if not ext:active() then
					pcall(ext.set_active, ext, true, true)
				end
				if ext:active() then
					spawned = pile
				else
					World:delete_unit(pile)
				end
			else
				World:delete_unit(pile)
			end
		end
	end

	if not spawned and managers.player.server_drop_carry then
		local p_unit = managers.player:player_unit()
		local drop_pos = alive(p_unit) and (p_unit:position() + Vector3(0, 0, 20)) or pos
		local dir = Vector3(0, 0, 0.5)
		spawned = managers.player:server_drop_carry(picked.id, 1, false, false, 1, drop_pos, rot, dir, 0, nil, nil)
	end

	if spawned then
		self._bag_spawns_this_heist = (self._bag_spawns_this_heist or 0) + 1
		if managers.hud and managers.hud.show_hint then
			managers.hud:show_hint({ text = "Cofre valioso: " .. picked.label .. "!" })
		end
	end
	return spawned ~= nil
end

function V:try_spawn_collectible_instant(box_unit)
	if not alive(box_unit) then
		return false
	end

	local candidates = {}
	for _, unit_ids in pairs(self._small_loot_unit_pool) do
		table.insert(candidates, unit_ids)
	end
	if #candidates == 0 and PackageManager and PackageManager.has then
		local ids_unit = Idstring("unit")
		for _, path in ipairs(self.SMALL_LOOT_FALLBACK_UNITS) do
			local uid = Idstring(path)
			if PackageManager:has(ids_unit, uid) then
				table.insert(candidates, uid)
			end
		end
	end
	if #candidates == 0 then
		return false
	end

	local unit_ids = candidates[math.random(#candidates)]
	local pos, rot = self:get_box_interior_pose(box_unit)
	local ok, loot_unit = pcall(World.spawn_unit, World, unit_ids, pos, rot)
	if not ok or not alive(loot_unit) then
		return false
	end

	local base = loot_unit:base()
	if base then
		base.small_loot = self:pick_high_value_instant()
	end
	local ext = loot_unit:interaction()
	if ext and not ext:active() then
		pcall(ext.set_active, ext, true, true)
	end
	return true
end

if SmallLootBase and not V._hooked_small_loot then
	V._hooked_small_loot = true

	Hooks:PostHook(SmallLootBase, "init", "ValuableLootBoxes_RecordUnit", function(self)
		if alive(self._unit) and self.small_loot then
			local uid = self._unit:name()
			V._small_loot_unit_pool[tostring(uid)] = uid
		end
	end)

	local orig_take = SmallLootBase.take
	function SmallLootBase:take(unit, ...)
		if self._empty or not alive(self._unit) then
			return orig_take(self, unit, ...)
		end

		local loot_id = self.small_loot
		if loot_id and V.BOX_LOOT_TYPES[loot_id] then
			self.small_loot = V:pick_high_value_instant()
			if managers.interaction and managers.interaction._interactive_units then
				local pos = self._unit:position()
				for _, u in ipairs(managers.interaction._interactive_units) do
					if alive(u) and mvector3.distance(u:position(), pos) < 40 then
						V._handled_units[u:key()] = true
					end
				end
			end
		end

		return orig_take(self, unit, ...)
	end
end
