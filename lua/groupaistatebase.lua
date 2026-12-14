if not CrewDeployables then
	dofile(ModPath .. "lua/core.lua")
end
if not CrewCommanderHudStatus then
	dofile(ModPath .. "lua/hud_status.lua")
end

Hooks:PostHook(GroupAIStateBase, "on_simulation_started", "CrewDeployables_ResetOnStart", function(self)
	CrewDeployables:reset_charges()
	if CrewCommanderHudStatus then
		CrewCommanderHudStatus:destroy()
	end
end)

Hooks:PostHook(GroupAIStateBase, "destroy", "CrewCommanderHudStatus_Destroy", function(self)
	if CrewCommanderHudStatus then
		CrewCommanderHudStatus:destroy()
	end
end)

if CrewDeployables then
	function CrewDeployables:on_groupai_update(t, dt)
		if self.try_bot_throwables then
			self:try_bot_throwables(t)
		end
		if self.update_pending_deploys then
			self:update_pending_deploys(t)
		end
		if CrewCommanderHudStatus and CrewCommanderHudStatus.update then
			CrewCommanderHudStatus:update(t)
		end
	end
end

Hooks:PostHook(GroupAIStateBase, "update", "CrewDeployables_BotThrowablesUpdate", function(self, t, dt)
	if CrewDeployables and CrewDeployables.on_groupai_update then
		CrewDeployables:on_groupai_update(t, dt)
	end
end)
