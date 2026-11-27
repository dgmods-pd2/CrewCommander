if not CrewDeployables then
	dofile(ModPath .. "lua/core.lua")
end

local orig_get_intimidation_action = PlayerStandard._get_intimidation_action
function PlayerStandard:_get_intimidation_action(prime_target, char_table, amount, primary_only, detect_only, secondary)
	if not detect_only then
		local kb = Input and Input:keyboard()
		local alt_held = kb and (kb:down(Idstring("left alt")) or kb:down(Idstring("right alt")))
		if alt_held then
			local preferred_bot
			if prime_target and alive(prime_target.unit) then
				local groupai = managers.groupai and managers.groupai:state()
				local rec = groupai and groupai:all_criminals()[prime_target.unit:key()]
				if rec and rec.ai then
					preferred_bot = prime_target.unit
				end
			end

			if CrewDeployables:send_bot_to_nearest_objective(preferred_bot) then
				self._intimidate_t = TimerManager:game():time() - 0.5
				self:say_line("f40_any", managers.groupai and managers.groupai:state() and managers.groupai:state():whisper_mode())
				return "come", false, prime_target
			end
		end
	end

	return orig_get_intimidation_action(self, prime_target, char_table, amount, primary_only, detect_only, secondary)
end
