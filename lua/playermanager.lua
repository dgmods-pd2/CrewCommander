if not CrewDeployables then
	dofile(ModPath .. "lua/core.lua")
end

local orig_has_category_upgrade = PlayerManager.has_category_upgrade
function PlayerManager:has_category_upgrade(category, upgrade, ...)
	if CrewDeployables and CrewDeployables._borrowed_shaped_charge and category == "player" and upgrade == "trip_mine_shaped_charge" then
		return true
	end
	if category == "player" and upgrade == "second_deployable" and alive(self:player_unit()) and self._equipment and self._equipment.selections and self._equipment.selections[2] ~= nil then
		return true
	end
	return orig_has_category_upgrade(self, category, upgrade, ...)
end

local orig_upgrade_value = PlayerManager.upgrade_value
function PlayerManager:upgrade_value(category, upgrade, default, ...)
	if CrewDeployables and CrewDeployables._borrowed_shaped_charge and category == "player" and upgrade == "trip_mine_shaped_charge" then
		return 1
	end
	return orig_upgrade_value(self, category, upgrade, default, ...)
end

local orig_has_deployable_left = PlayerManager.has_deployable_left
function PlayerManager:has_deployable_left(equipment, slot, ...)
	local res = orig_has_deployable_left(self, equipment, slot, ...)
	if (not res or res == false or res == 0) and CrewDeployables and CrewDeployables._swapped_equipment == equipment then
		local idx = slot or 1
		local sel = self:selected_equipment()
		if sel and sel.equipment == equipment and sel.amount and sel.amount[idx] then
			local amt = Application:digest_value(sel.amount[idx], false) or 0
			if amt > 0 then
				return true
			end
		end
	end
	return res
end

local orig_use_selected_equipment = PlayerManager.use_selected_equipment
function PlayerManager:use_selected_equipment(unit, ...)
	local sel = self:selected_equipment()
	log("[CrewCmd] use_selected_equipment: sel=" .. tostring(sel and sel.equipment) .. " swapped=" .. tostring(CrewDeployables and CrewDeployables._swapped_equipment))
	return orig_use_selected_equipment(self, unit, ...)
end

local orig_add_sentry_gun = PlayerManager.add_sentry_gun
function PlayerManager:add_sentry_gun(num, sentry_type, ...)
	local stype = sentry_type or "sentry_gun"
	if not self:equipment_data_by_name(stype) then
		if CrewDeployables and CrewDeployables.apply_player_equipment then
			local sels = self._equipment and self._equipment.selections or {}
			local add_amt = math.max(1, math.floor(num or 1))
			local target_slot = 1
			local cur_amt = 0
			for s_idx = 1, 2 do
				if sels[s_idx] and sels[s_idx].equipment == stype then
					target_slot = s_idx
					cur_amt = (sels[s_idx].amount and sels[s_idx].amount[1] and Application:digest_value(sels[s_idx].amount[1], false)) or 0
					break
				end
			end
			if cur_amt == 0 and sels[1] and sels[1].equipment ~= stype then
				local s1_amt = (sels[1].amount and sels[1].amount[1] and Application:digest_value(sels[1].amount[1], false)) or 0
				if s1_amt > 0 then
					target_slot = 2
					if sels[2] and sels[2].equipment == stype and sels[2].amount and sels[2].amount[1] then
						cur_amt = Application:digest_value(sels[2].amount[1], false) or 0
					end
				end
			end
			CrewDeployables:apply_player_equipment(stype, cur_amt + add_amt, target_slot)
		end
		return
	end
	return orig_add_sentry_gun(self, num, sentry_type, ...)
end

local orig_set_carry = PlayerManager.set_carry
function PlayerManager:set_carry(carry_id, carry_multiplier, dye_initiated, has_dye_pack, dye_value_multiplier, position, ...)
	local bot = CrewDeployables and CrewDeployables._active_collector_bot
	if alive(bot) and Network and Network:is_server() and carry_id then
		local drop_pos = bot:position() + Vector3(0, 0, 55)
		local drop_rot = bot:rotation() or Rotation()
		local dropped = self:server_drop_carry(
			carry_id,
			carry_multiplier or 1,
			dye_initiated,
			has_dye_pack,
			dye_value_multiplier,
			drop_pos,
			drop_rot,
			Vector3(0, 0, 0.2),
			0,
			nil,
			nil
		)
		if alive(dropped) and CrewDeployables then
			CrewDeployables._dropped_bag_keys = CrewDeployables._dropped_bag_keys or {}
			CrewDeployables._dropped_bag_keys[dropped:key()] = true
		end
		return
	end
	return orig_set_carry(self, carry_id, carry_multiplier, dye_initiated, has_dye_pack, dye_value_multiplier, position, ...)
end

dofile(ModPath .. "lua/bot_special_equipment.lua")
