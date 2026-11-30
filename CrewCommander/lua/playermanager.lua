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
		return true
	end
	return orig_upgrade_value(self, category, upgrade, default, ...)
end
