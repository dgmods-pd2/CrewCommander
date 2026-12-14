if not _G.PerkDeckPrestige then
	_G.PerkDeckPrestige = {
		save_path = SavePath .. "perk_deck_prestige.json",
		max_level = 3,
		cost_multipliers = {
			[2] = 2,
			[3] = 3
		},
		-- Unique perk cards (1, 3, 5, 7, 9) vs universal stat cards (2, 4, 6, 8)
		bonus_multipliers = {
			[1] = 1.0,
			[2] = 1.35,
			[3] = 1.70
		},
		universal_bonus_multipliers = {
			[1] = 1.0,
			[2] = 1.15,
			[3] = 1.30
		},
		data = {
			levels = {}
		},
		_loaded = false,
		_cached_spec = nil,
		_cached_upgrades = nil
	}
end

local P = _G.PerkDeckPrestige

-- Explicit upgrade scaling rules to prevent inverted formulas, index corruption, or OP spikes
local UPGRADE_RULES = {
	-- Never scale: table indices, trade-off penalties, or non-scalable flags
	["player.sync_cocaine_upgrade_level"] = { mode = "none" },
	["player.health_decrease"] = { mode = "none" },
	["player.level_5_armor_addend_grinder"] = { mode = "none" },
	["player.bomb_cooldown_reduction"] = { mode = "none" },

	-- Timers / kill requirements where LOWER is better
	["player.damage_control_auto_shrug"] = { mode = "invert_div", min = 2.0 },
	["player.primary_reload_secondary"] = { mode = "invert_div", min = 5 },
	["player.secondary_reload_primary"] = { mode = "invert_div", min = 5 },
	["player.copr_kill_life_leech"] = { mode = "invert_div", min = 2 },

	-- Additive positive bonuses (even if named multiplier/ratio)
	["player.sicario_multiplier"] = { mode = "add", max = 0.65 },
	["melee.stacking_hit_damage_multiplier"] = { mode = "add", max = 0.28 },
	["player.resistance_damage_health_ratio_multiplier"] = { mode = "add", max = 0.34 },
	["player.dodge_regen_damage_health_ratio_multiplier"] = { mode = "add", max = 0.17 },
	["player.panic_suppression_mult"] = { mode = "add", max = 0.10 },
	["player.corpse_dispose_speed_multiplier"] = { mode = "add", max = 0.45 },
	["player.civ_move_multiplier"] = { mode = "add", max = 0.45 },
	["player.copr_static_damage_ratio"] = { mode = "invert_div", min = 0.035 },
	["player.copr_activate_bonus_health_ratio"] = { mode = "add", max = 0.085 },

	-- Multipliers >= 1.0 that lack "multiplier" in their name
	["player.temp_health_speed"] = { mode = "mult_ge_1", max = 1.35 },
	["player.chico_injector_speed"] = { mode = "mult_ge_1", max = 1.35 },
	["player.kill_change_regenerate_speed"] = { mode = "mult_ge_1", max = 1.65 },
	["player.armor_increase"] = { mode = "mult_ge_1", max = 1.75 },

	-- Capped defensive/healing/dodge upgrades so no deck becomes immortal or eclipses Armorer
	["player.passive_dodge_chance"] = { mode = "add", max = 0.22 },
	["player.heal_over_time"] = { mode = "add", max = 0.15 },
	["player.damage_to_hot"] = { mode = "add", max = 0.60 },
	["player.damage_to_hot_extra_ticks"] = { mode = "add", max = 3 },
	["player.max_deflection_add"] = { mode = "add", max = 0.28 },
	["player.armor_regen_dodge"] = { mode = "add", max = 1.5 },
	["player.loose_ammo_give_dodge"] = { mode = "add", max = 1.5 },
	["player.loose_ammo_give_armor"] = { mode = "add", max = 4.5 },
	["player.cocaine_stack_absorption_multiplier"] = { mode = "mult_ge_1", max = 2.5 },
	["player.damage_control_healing"] = { mode = "add", max = 225 },
	["player.armor_to_health_conversion"] = { mode = "add", max = 85 },
	["player.killshot_close_panic_chance"] = { mode = "add", max = 0.42 },

	-- Table upgrades (selective field scaling)
	["player.store_temp_health"] = { mode = "table_add", fields = { 1, 2 } },
	["player.killshot_close_regen_armor_bonus"] = { mode = "table_add", fields = { 1, 2 } },
	["player.armor_grinding"] = { mode = "table_nested_add", fields = { 1 } },
	["player.damage_to_armor"] = { mode = "table_nested_add", fields = { 1 } },
	["player.biker_armor_regen"] = { mode = "table_add", fields = { 1, 3 } },
	["player.tag_team_base"] = { mode = "table_keys", keys = { "kill_health_gain", "duration", "distance" } },
	["player.pocket_ecm_jammer_base"] = { mode = "table_keys", keys = { "duration", "cooldown_drain" } },
	["temporary.dmg_dampener_close_contact"] = { mode = "table_reduce_1", index = 1, min = 0.68 },
	["temporary.dmg_dampener_outnumbered_strong"] = { mode = "table_reduce_1", index = 1, min = 0.78 },
	["temporary.chico_injector"] = { mode = "table_add", fields = { 1, 2 } }
}

function P:is_universal_card(tier)
	return tier == 2 or tier == 4 or tier == 6 or tier == 8
end

function P:get_card_bonus_multiplier(spec_id, tier)
	local lv = self:get_card_level(spec_id, tier)
	if lv <= 1 then
		return 1.0
	end
	if self:is_universal_card(tier) then
		return self.universal_bonus_multipliers[lv] or 1.0
	end
	return self.bonus_multipliers[lv] or 1.0
end

function P:load()
	if self._loaded then
		return
	end
	self._loaded = true
	local f = io.open(self.save_path, "r")
	if f then
		local ok, parsed = pcall(json.decode, f:read("*all"))
		f:close()
		if ok and type(parsed) == "table" and type(parsed.levels) == "table" then
			self.data.levels = parsed.levels
		end
	end
end

function P:save()
	local f = io.open(self.save_path, "w+")
	if f then
		f:write(json.encode(self.data))
		f:close()
	end
end

function P:invalidate_cache()
	self._cached_spec = nil
	self._cached_upgrades = nil
end

function P:get_card_level(spec_id, tier)
	self:load()
	if not spec_id or not tier then
		return 0
	end
	local current_tier = managers.skilltree and managers.skilltree:get_specialization_value(spec_id, "tiers", "current_tier") or 0
	if tier > current_tier then
		return 0
	end
	if current_tier < 9 then
		local s_key = tostring(spec_id)
		if self.data.levels[s_key] then
			self.data.levels[s_key] = nil
			self:save()
			self:invalidate_cache()
		end
		return 1
	end
	local spec_tbl = self.data.levels[tostring(spec_id)]
	local lv = spec_tbl and tonumber(spec_tbl[tostring(tier)]) or 1
	return math.clamp(lv, 1, self.max_level)
end

function P:get_next_level(spec_id, tier)
	local current_tier = managers.skilltree and managers.skilltree:get_specialization_value(spec_id, "tiers", "current_tier") or 0
	if current_tier < 9 then
		return nil
	end
	local lv = self:get_card_level(spec_id, tier)
	if lv <= 0 or lv >= self.max_level then
		return nil
	end
	if lv == 1 then
		if tier > 1 and self:get_card_level(spec_id, tier - 1) < 2 then
			return nil
		end
	elseif lv == 2 then
		if self:get_card_level(spec_id, 9) < 2 then
			return nil
		end
		if tier > 1 and self:get_card_level(spec_id, tier - 1) < 3 then
			return nil
		end
	end
	return lv + 1
end

function P:get_reupgrade_cost(spec_id, tier)
	local next_lv = self:get_next_level(spec_id, tier)
	if not next_lv then
		return nil
	end
	local spec_tweak = tweak_data and tweak_data.skilltree and tweak_data.skilltree.specializations and tweak_data.skilltree.specializations[spec_id]
	local card_tweak = spec_tweak and spec_tweak[tier]
	if not card_tweak then
		return nil
	end
	local base_cost = tonumber(card_tweak.cost) or 0
	if base_cost <= 0 then
		-- Fallback cost for decks with cost=0 cards (e.g., Blank, Wildcard, modded decks)
		base_cost = tier * 400
	end
	return math.round(base_cost * (self.cost_multipliers[next_lv] or next_lv))
end

function P:can_reupgrade(spec_id, tier)
	if not spec_id or not tier then
		return false
	end
	local spec_tweak = tweak_data and tweak_data.skilltree and tweak_data.skilltree.specializations and tweak_data.skilltree.specializations[spec_id]
	if not spec_tweak then
		return false
	end
	if spec_tweak.dlc and managers.dlc and not managers.dlc:is_dlc_unlocked(spec_tweak.dlc) then
		return false
	end
	local cost = self:get_reupgrade_cost(spec_id, tier)
	if not cost then
		return false
	end
	local points = managers.skilltree and managers.skilltree:get_specialization_value("points") or 0
	return points >= cost
end

function P:reupgrade_card(spec_id, tier)
	local next_lv = self:get_next_level(spec_id, tier)
	local cost = self:get_reupgrade_cost(spec_id, tier)
	if not next_lv or not cost or not managers.skilltree then
		return false
	end

	local specs = managers.skilltree._global and managers.skilltree._global.specializations
	if not specs then
		return false
	end

	local points = managers.skilltree:digest_value(specs.points, false)
	if points < cost then
		return false
	end

	local total_points = managers.skilltree:digest_value(specs.total_points, false)
	specs.points = managers.skilltree:digest_value(points - cost, true)
	specs.total_points = managers.skilltree:digest_value(math.max(0, total_points - cost), true)

	local s_key = tostring(spec_id)
	self.data.levels[s_key] = self.data.levels[s_key] or {}
	self.data.levels[s_key][tostring(tier)] = next_lv
	self:save()
	self:invalidate_cache()
	if managers.savefile and managers.savefile.save_progress then
		pcall(managers.savefile.save_progress, managers.savefile)
	end
	return true
end

function P:get_active_upgrade_multipliers()
	if not managers.skilltree or not tweak_data or not tweak_data.skilltree or not tweak_data.upgrades then
		return nil
	end

	local current_spec = managers.skilltree:get_specialization_value("current_specialization")
	if not current_spec then
		return nil
	end

	local current_tier = managers.skilltree:get_specialization_value(current_spec, "tiers", "current_tier") or 0
	local cache_key = tostring(current_spec) .. ":" .. tostring(current_tier)
	if self._cached_spec == cache_key and self._cached_upgrades then
		return self._cached_upgrades
	end

	-- Average multiplier across all unlocked cards that grant each (category, upgrade) to prevent cross-card leakage
	local sums = {}
	local counts = {}
	local spec_tweak = tweak_data.skilltree.specializations[current_spec]
	if spec_tweak then
		for tier = 1, math.min(current_tier, 9) do
			local mult = self:get_card_bonus_multiplier(current_spec, tier)
			local card = spec_tweak[tier]
			if card and card.upgrades then
				local seen_in_card = {}
				for _, upg_id in ipairs(card.upgrades) do
					local def = tweak_data.upgrades.definitions[upg_id]
					local upg = def and def.upgrade
					if upg and upg.category and upg.upgrade then
						local key = upg.category .. "." .. upg.upgrade
						if not seen_in_card[key] then
							seen_in_card[key] = true
							sums[upg.category] = sums[upg.category] or {}
							counts[upg.category] = counts[upg.category] or {}
							sums[upg.category][upg.upgrade] = (sums[upg.category][upg.upgrade] or 0) + mult
							counts[upg.category][upg.upgrade] = (counts[upg.category][upg.upgrade] or 0) + 1
						end
					end
				end
			end
		end
	end

	local map = {}
	for cat, tbl in pairs(sums) do
		map[cat] = {}
		for upg_name, sum_val in pairs(tbl) do
			local avg = sum_val / (counts[cat][upg_name] or 1)
			if avg > 1.0001 then
				map[cat][upg_name] = avg
			end
		end
	end

	self._cached_spec = cache_key
	self._cached_upgrades = map
	return map
end

local function _scale_table_copy(tbl, fn)
	local copy = {}
	for k, v in pairs(tbl) do
		copy[k] = v
	end
	fn(copy)
	return copy
end

local function _scale_upgrade_value(category, upgrade_name, val, mult)
	if mult <= 1.0 then
		return val
	end

	local rule = UPGRADE_RULES[tostring(category) .. "." .. tostring(upgrade_name)]
	if rule then
		local mode = rule.mode
		if mode == "none" then
			return val
		elseif mode == "add" and type(val) == "number" then
			local res = val * mult
			return rule.max and math.min(rule.max, res) or res
		elseif mode == "invert_div" and type(val) == "number" and val > 0 then
			local res = val / mult
			return rule.min and math.max(rule.min, res) or res
		elseif mode == "mult_ge_1" and type(val) == "number" then
			local res = val >= 1.0 and (1.0 + (val - 1.0) * mult) or (val * mult)
			return rule.max and math.min(rule.max, res) or res
		elseif mode == "table_add" and type(val) == "table" then
			return _scale_table_copy(val, function(c)
				for _, idx in ipairs(rule.fields) do
					if type(c[idx]) == "number" then
						c[idx] = c[idx] * mult
					end
				end
			end)
		elseif mode == "table_nested_add" and type(val) == "table" then
			return _scale_table_copy(val, function(c)
				for k, sub in pairs(c) do
					if type(sub) == "table" then
						local sc = {}
						for sk, sv in pairs(sub) do sc[sk] = sv end
						for _, idx in ipairs(rule.fields) do
							if type(sc[idx]) == "number" then
								sc[idx] = sc[idx] * mult
							end
						end
						c[k] = sc
					end
				end
			end)
		elseif mode == "table_keys" and type(val) == "table" then
			return _scale_table_copy(val, function(c)
				for _, k in ipairs(rule.keys) do
					if type(c[k]) == "number" then
						c[k] = c[k] * mult
					end
				end
			end)
		elseif mode == "table_reduce_1" and type(val) == "table" then
			return _scale_table_copy(val, function(c)
				local v = c[rule.index]
				if type(v) == "number" and v > 0 and v < 1.0 then
					c[rule.index] = math.max(rule.min or 0.25, 1.0 - (1.0 - v) * mult)
				end
			end)
		end
		return val
	end

	if type(val) ~= "number" or val < 0 then
		return val
	end

	local name = tostring(upgrade_name):lower()
	local is_multiplier = name:find("multiplier", 1, true)
		or name:find("_mul", 1, true)
		or name:find("cooldown", 1, true)
		or name:find("reduction", 1, true)
		or name:find("interval", 1, true)

	if is_multiplier then
		if val >= 1.0 then
			return 1.0 + (val - 1.0) * mult
		elseif val > 0.0 and val < 1.0 then
			return math.max(0.25, 1.0 - (1.0 - val) * mult)
		end
	end
	return val * mult
end

if SkillTreeManager and not P._hooked_skilltree then
	P._hooked_skilltree = true

	Hooks:PostHook(SkillTreeManager, "set_current_specialization", "PerkDeckPrestige_SwitchDeck", function()
		P:invalidate_cache()
	end)

	Hooks:PostHook(SkillTreeManager, "spend_specialization_points", "PerkDeckPrestige_SpendPoints", function()
		P:invalidate_cache()
	end)
end

local function _apply_scaling(category, upgrade, val)
	local mults = P:get_active_upgrade_multipliers()
	local mult = mults and mults[category] and mults[category][upgrade]
	if mult and mult > 1.0 then
		return _scale_upgrade_value(category, upgrade, val, mult)
	end
	return val
end

local function _ensure_player_wrapped()
	if not PlayerManager then
		return
	end

	if PlayerManager.upgrade_value ~= P._wrapped_upgrade_value then
		local orig_uv = PlayerManager.upgrade_value
		P._wrapped_upgrade_value = function(self, category, upgrade, default, ...)
			return _apply_scaling(category, upgrade, orig_uv(self, category, upgrade, default, ...))
		end
		PlayerManager.upgrade_value = P._wrapped_upgrade_value
	end

	if PlayerManager.upgrade_value_by_level and PlayerManager.upgrade_value_by_level ~= P._wrapped_uv_level then
		local orig_uvl = PlayerManager.upgrade_value_by_level
		P._wrapped_uv_level = function(self, category, upgrade, level, default, ...)
			return _apply_scaling(category, upgrade, orig_uvl(self, category, upgrade, level, default, ...))
		end
		PlayerManager.upgrade_value_by_level = P._wrapped_uv_level
	end

	if PlayerManager.upgrade_value_nil and PlayerManager.upgrade_value_nil ~= P._wrapped_uv_nil then
		local orig_uvn = PlayerManager.upgrade_value_nil
		P._wrapped_uv_nil = function(self, category, upgrade, ...)
			return _apply_scaling(category, upgrade, orig_uvn(self, category, upgrade, ...))
		end
		PlayerManager.upgrade_value_nil = P._wrapped_uv_nil
	end

	if PlayerManager.temporary_upgrade_value and PlayerManager.temporary_upgrade_value ~= P._wrapped_temp_uv then
		local orig_tuv = PlayerManager.temporary_upgrade_value
		P._wrapped_temp_uv = function(self, category, upgrade, default, ...)
			return _apply_scaling("temporary", upgrade, orig_tuv(self, category, upgrade, default, ...))
		end
		PlayerManager.temporary_upgrade_value = P._wrapped_temp_uv
	end

	if PlayerManager.team_upgrade_value and PlayerManager.team_upgrade_value ~= P._wrapped_team_uv then
		local orig_team = PlayerManager.team_upgrade_value
		P._wrapped_team_uv = function(self, category, upgrade, default, ...)
			return _apply_scaling("team." .. tostring(category), upgrade, orig_team(self, category, upgrade, default, ...))
		end
		PlayerManager.team_upgrade_value = P._wrapped_team_uv
	end
end

_ensure_player_wrapped()

if Hooks and not P._hooked_init_wraps then
	P._hooked_init_wraps = true
	Hooks:Add("MenuManagerInitialize", "PerkDeckPrestige_MenuWrap", function()
		_ensure_player_wrapped()
	end)
	Hooks:Add("GameSetupInitialize", "PerkDeckPrestige_GameWrap", function()
		_ensure_player_wrapped()
	end)
end
