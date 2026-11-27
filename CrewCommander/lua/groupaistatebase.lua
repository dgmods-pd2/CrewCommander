if not CrewDeployables then
	dofile(ModPath .. "lua/core.lua")
end

Hooks:PostHook(GroupAIStateBase, "on_simulation_started", "CrewDeployables_ResetOnStart", function(self)
	CrewDeployables:reset_charges()
end)
