core:module("CoreElementCounter")
core:import("CoreMissionScriptElement")
core:import("CoreClass")

ElementCounter = ElementCounter or class(CoreMissionScriptElement.MissionScriptElement)

if not ElementCounter._overdrill_hooked then
	ElementCounter._overdrill_hooked = true
	local orig_on_executed = ElementCounter.on_executed
	local state = {}

	local function _is_overdrill_level()
		if not _G.managers or not _G.managers.job or not _G.Global or not _G.Global.game_settings then
			return false
		end
		local lvl = _G.managers.job:current_level_id()
		local diff = _G.Global.game_settings.difficulty
		return lvl == "red2" and (diff == "overkill_290" or diff == "sm_wish")
	end

	function ElementCounter:on_executed(...)
		if _is_overdrill_level() then
			local _id = tostring(self._id)
			if _id == "132053" or _id == "132056" or _id == "132058" or _id == "132059" or _id == "132061" then
				if state.Ready2CloseVent and not state[_id] then
					state[_id] = 1
					state.Ready2CloseVent = 2
					self._values.counter_target = 1
				end
			end
			if state.Ready2CloseVent == 3 and state[_id] == 1 then
				state[_id] = 2
			end
			if _id == "106692" or _id == "106946" or _id == "106947" or _id == "101024" then
				self._values.counter_target = 1
				state.Ready2CloseVent = 1
			end
			if not state.MoreLoot and _G.Overdrill and _G.managers.loot and _G.managers.hud then
				local mandatory = _G.managers.loot:get_mandatory_bags_data()
				if mandatory and mandatory.amount and mandatory.amount < 84 then
					state.MoreLoot = true
					mandatory.amount = 84
				end
			end
		end

		orig_on_executed(self, ...)

		if _is_overdrill_level() then
			local _id = tostring(self._id)
			local gstate = _G.managers.groupai and _G.managers.groupai:state()
			if state.Ready2CloseVent == 2 and gstate and gstate:whisper_mode() and state[_id] and self._values.counter_target <= 0 then
				state.Ready2CloseVent = 3
				local _run = { "103974", "104136", "104194", "104181", "104193", "104303" }
				local _runE = {}
				for _, script in pairs(_G.managers.mission:scripts()) do
					for idx, element in pairs(script:elements()) do
						if element and _G.table.contains(_run, tostring(idx)) then
							_G.table.insert(_runE, element)
						end
					end
				end
				for _, element in pairs(_runE) do
					element:on_executed()
				end
			end
		end
	end
end
