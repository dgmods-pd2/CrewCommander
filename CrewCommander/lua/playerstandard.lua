if not CrewDeployables then
	dofile(ModPath .. "lua/core.lua")
end

local SWAP_HOLD_DURATION = 0.5

local function find_aimed_bot_for_swap(player_unit)
	if not alive(player_unit) or not managers.slot then
		return nil
	end
	local cam = player_unit:camera()
	if not cam then
		return nil
	end
	local from = cam:position()
	local to = from + cam:forward() * 350
	local ray = World:raycast("ray", from, to, "slot_mask", managers.slot:get_mask("criminals"))
	if ray and alive(ray.unit) then
		local groupai = managers.groupai and managers.groupai:state()
		local rec = groupai and groupai:all_criminals()[ray.unit:key()]
		if rec and rec.ai then
			local dmg = ray.unit:character_damage()
			if dmg and ((dmg.arrested and dmg:arrested()) or (dmg.bleed_out and dmg:bleed_out()) or (dmg.fatal and dmg:fatal()) or (dmg.need_revive and dmg:need_revive()) or (dmg.dead and dmg:dead())) then
				return nil
			end
			return ray.unit
		end
	end
	return nil
end

local function is_alt_down()
	local kb = Input and Input:keyboard()
	return kb and (kb:down(Idstring("left alt")) or kb:down(Idstring("right alt")))
end

local orig_update = PlayerStandard.update
function PlayerStandard:update(t, dt, ...)
	orig_update(self, t, dt, ...)

	if is_alt_down() and self._controller and self._controller:get_input_pressed("interact") then
		local aimed_bot = find_aimed_bot_for_swap(self._unit)
		if CrewDeployables:send_bot_to_nearest_objective(aimed_bot) then
			self._intimidate_t = t - 0.5
			self:say_line("f40_any", managers.groupai and managers.groupai:state() and managers.groupai:state():whisper_mode())
			return
		end
	end

	if not self:_interacting() and not is_alt_down() and not self._cc_swap_hold then
		local bot_unit = find_aimed_bot_for_swap(self._unit)
		local has_world_interact = managers.interaction and managers.interaction:active_unit() ~= nil
		if alive(bot_unit) and not has_world_interact then
			local bot_eq = CrewDeployables:get_bot_equipment_info(bot_unit)
			if bot_eq and bot_eq.id and bot_eq.id ~= "none" and (bot_eq.amount or 0) > 0 then
				local btn = managers.localization and managers.localization:btn_macro("interact") or "[F]"
				local label = CrewDeployables:get_deployable_label(bot_eq.id)
				local msg = string.format("Segure %s trocar equipamentos (%s x%d)", btn, label, bot_eq.amount)
				if self._cc_swap_hint_text ~= msg then
					self._cc_swap_hint_text = msg
					if managers.hud and managers.hud.show_interact then
						managers.hud:show_interact({ text = msg })
					end
				end
			elseif self._cc_swap_hint_text then
				self._cc_swap_hint_text = nil
				if managers.hud and managers.hud.remove_interact then
					managers.hud:remove_interact()
				end
			end
		elseif self._cc_swap_hint_text then
			self._cc_swap_hint_text = nil
			if managers.hud and managers.hud.remove_interact then
				managers.hud:remove_interact()
			end
		end
	end
end

local orig_check_action_interact = PlayerStandard._check_action_interact
local function cc_check_action_interact(self, t, input, ...)
	if self._cc_in_interact_hook then
		return orig_check_action_interact(self, t, input, ...)
	end
	self._cc_in_interact_hook = true
	local args = { ... }
	local ok, r1, r2, r3 = pcall(function()
		if self._cc_swap_hold then
			if input.btn_interact_release or not input.btn_interact_state then
				local hold = self._cc_swap_hold
				self._cc_swap_hold = nil
				if managers.hud and managers.hud.hide_interaction_bar then
					managers.hud:hide_interaction_bar(false)
				end
				if t - hold.start_t < SWAP_HOLD_DURATION then
					return orig_check_action_interact(self, t, { btn_interact_press = true }, unpack(args))
				end
				return false
			end

			local elapsed = t - self._cc_swap_hold.start_t
			if managers.hud and managers.hud.set_interaction_bar_width then
				managers.hud:set_interaction_bar_width(math.min(elapsed, SWAP_HOLD_DURATION), SWAP_HOLD_DURATION)
			end

			if elapsed >= SWAP_HOLD_DURATION then
				local hold = self._cc_swap_hold
				self._cc_swap_hold = nil
				if managers.hud and managers.hud.hide_interaction_bar then
					managers.hud:hide_interaction_bar(true)
				end
				if managers.hud and managers.hud.remove_interact then
					managers.hud:remove_interact()
				end
				self._cc_swap_hint_text = nil
				CrewDeployables:swap_equipment_with_bot(hold.bot_unit)
			end
			return false
		end

		if input.btn_interact_press and not self:_interacting() and not is_alt_down() then
			local has_world_interact = managers.interaction and managers.interaction:active_unit() ~= nil
			if not has_world_interact then
				local bot_unit = find_aimed_bot_for_swap(self._unit)
				local bot_eq = alive(bot_unit) and CrewDeployables:get_bot_equipment_info(bot_unit)
				if bot_eq and bot_eq.id and bot_eq.id ~= "none" and (bot_eq.amount or 0) > 0 then
					self._cc_swap_hold = {
						start_t = t,
						bot_unit = bot_unit
					}
					if managers.hud and managers.hud.show_interaction_bar then
						managers.hud:show_interaction_bar(0, SWAP_HOLD_DURATION)
					end
					return false
				end
			end
		end

		return orig_check_action_interact(self, t, input, unpack(args))
	end)
	self._cc_in_interact_hook = nil
	if ok then
		return r1, r2, r3
	end
end

PlayerStandard._check_action_interact = cc_check_action_interact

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
