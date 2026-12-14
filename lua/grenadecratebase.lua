if not CrewDeployables then
	dofile(ModPath .. "lua/core.lua")
end

local function _on_grenade_crate_used()
	if CrewDeployables and CrewDeployables.refill_bot_throwables then
		CrewDeployables:refill_bot_throwables(2)
	end
end

if GrenadeCrateBase then
	Hooks:PostHook(GrenadeCrateBase, "take_grenade", "CrewDeployables_RefillBotThrowables_Base", function(self, unit)
		if Hooks:GetReturn() then
			_on_grenade_crate_used()
		end
	end)
end

if GrenadeCrateDeployableBase then
	Hooks:PostHook(GrenadeCrateDeployableBase, "take_grenade", "CrewDeployables_RefillBotThrowables_Dep", function(self, unit)
		if Hooks:GetReturn() then
			_on_grenade_crate_used()
		end
	end)
end
