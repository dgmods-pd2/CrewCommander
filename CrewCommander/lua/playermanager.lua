if not CrewDeployables then
	dofile(ModPath .. "lua/core.lua")
end

local orig_has_category_upgrade = PlayerManager.has_category_upgrade
function PlayerManager:has_category_upgrade(category, upgrade, ...)
	if CrewDeployables and CrewDeployables._borrowed_shaped_charge and category == "player" and upgrade == "trip_mine_shaped_charge" then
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
	if (not res or res == 0) and CrewDeployables and CrewDeployables._swapped_equipment == equipment then
		local sel = self:selected_equipment()
		if sel and sel.equipment == equipment and sel.amount and sel.amount[1] then
			local amt = Application:digest_value(sel.amount[1], false) or 0
			if amt > 0 then
				return amt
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
