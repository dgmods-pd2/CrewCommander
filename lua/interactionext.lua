if not _G.CrewBotSpecials then
	dofile(ModPath .. "lua/bot_special_equipment.lua")
end

local function _call_ignoring_blockers(self, orig_fn, ...)
	local B = _G.CrewBotSpecials
	local td = self and self._tweak_data
	local block = td and td.special_equipment_block
	if not B or not block then
		return orig_fn(self, ...)
	end

	local req = td.special_equipment
	local ignored = {}
	local has_any = false

	if type(block) == "string" then
		if block ~= req and B:can_bypass_blocker(block) then
			ignored[block] = true
			has_any = true
		end
	elseif type(block) == "table" then
		for _, blocker in pairs(block) do
			if type(blocker) == "string" and blocker ~= req and B:can_bypass_blocker(blocker) then
				ignored[blocker] = true
				has_any = true
			end
		end
	end

	if not has_any then
		return orig_fn(self, ...)
	end

	local prev = B._ignoring_blockers
	B._ignoring_blockers = ignored
	local ok, r1, r2, r3 = pcall(orig_fn, self, ...)
	B._ignoring_blockers = prev
	if not ok then
		error(r1)
	end
	return r1, r2, r3
end

if BaseInteractionExt and not _G.CrewBotSpecials._hooked_interaction_ext then
	_G.CrewBotSpecials._hooked_interaction_ext = true

	local orig_can_select = BaseInteractionExt.can_select
	function BaseInteractionExt:can_select(...)
		return _call_ignoring_blockers(self, orig_can_select, ...)
	end

	local orig_can_interact = BaseInteractionExt.can_interact
	function BaseInteractionExt:can_interact(...)
		return _call_ignoring_blockers(self, orig_can_interact, ...)
	end

	if MultipleChoiceInteractionExt and MultipleChoiceInteractionExt.can_interact then
		local orig_mc_can_interact = MultipleChoiceInteractionExt.can_interact
		function MultipleChoiceInteractionExt:can_interact(...)
			return _call_ignoring_blockers(self, orig_mc_can_interact, ...)
		end
	end

	local orig_base_interact_blocked = BaseInteractionExt._interact_blocked
	function BaseInteractionExt:_interact_blocked(player, ...)
		if CrewDeployables and CrewDeployables.is_bag_collector and CrewDeployables:is_bag_collector(player) then
			if self._tweak_data and (self._tweak_data.blocked_hint == "carry_block" or self._tweak_data.carry_id ~= nil) then
				return false
			end
		end
		return orig_base_interact_blocked(self, player, ...)
	end

	if UseInteractionExt and UseInteractionExt.interact then
		local orig_use_interact = UseInteractionExt.interact
		function UseInteractionExt:interact(player, ...)
			if CrewDeployables and CrewDeployables.is_bag_collector and CrewDeployables:is_bag_collector(player) then
				local prev = CrewDeployables._active_collector_bot
				CrewDeployables._active_collector_bot = player
				local ok, r1, r2, r3 = pcall(orig_use_interact, self, player, ...)
				CrewDeployables._active_collector_bot = prev
				if not ok then
					error(r1)
				end
				return r1, r2, r3
			end
			return orig_use_interact(self, player, ...)
		end
	end
end
