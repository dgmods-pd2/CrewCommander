if not CrewDeployables then
	dofile(ModPath .. "lua/core.lua")
end

local HOLD_BAG_COLLECT_DURATION = 0.5

local function is_alt_down()
	local kb = Input and Input:keyboard()
	return kb and (kb:down(Idstring("left alt")) or kb:down(Idstring("right alt")))
end

local function find_aimed_bot(player_unit)
	if not alive(player_unit) then
		return nil
	end
	local cam = player_unit:camera()
	if not cam then
		return nil
	end
	local from = cam:position()
	local to = from + cam:forward() * 1500
	local ray = World:raycast("ray", from, to, "slot_mask", managers.slot:get_mask("criminals"))
	if ray and alive(ray.unit) then
		local groupai = managers.groupai and managers.groupai:state()
		local rec = groupai and groupai:all_criminals()[ray.unit:key()]
		if rec and rec.ai then
			return ray.unit
		end
	end
	return nil
end

local orig_check_action_interact = PlayerStandard._check_action_interact
function PlayerStandard:_check_action_interact(t, input)
	if self._cc_alt_f_ignore_release then
		if input.btn_interact_release then
			self._cc_alt_f_ignore_release = nil
		end
		if input.btn_interact_state or input.btn_interact_release then
			return false
		end
	end

	if self._cc_alt_f_hold then
		if input.btn_interact_release or not input.btn_interact_state then
			local hold = self._cc_alt_f_hold
			self._cc_alt_f_hold = nil
			if CrewDeployables:send_bot_to_nearest_objective(hold.preferred_bot) then
				self._intimidate_t = t - 0.5
				self:say_line("f40_any", managers.groupai and managers.groupai:state() and managers.groupai:state():whisper_mode())
			end
			return false
		end
		if t - self._cc_alt_f_hold.start_t >= HOLD_BAG_COLLECT_DURATION then
			local hold = self._cc_alt_f_hold
			self._cc_alt_f_hold = nil
			self._cc_alt_f_ignore_release = true
			if CrewDeployables:toggle_bag_collection_mode(hold.preferred_bot) then
				self._intimidate_t = t - 0.5
				self:say_line("f40_any", managers.groupai and managers.groupai:state() and managers.groupai:state():whisper_mode())
			end
			return false
		end
		return false
	end

	if input.btn_interact_press and not self:_interacting() and is_alt_down() then
		self._cc_alt_f_hold = {
			start_t = t,
			preferred_bot = find_aimed_bot(self._unit)
		}
		return false
	end

	return orig_check_action_interact(self, t, input)
end

local orig_get_intimidation_action = PlayerStandard._get_intimidation_action
function PlayerStandard:_get_intimidation_action(prime_target, char_table, amount, primary_only, detect_only, secondary)
	if not detect_only and is_alt_down() then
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

	return orig_get_intimidation_action(self, prime_target, char_table, amount, primary_only, detect_only, secondary)
end
