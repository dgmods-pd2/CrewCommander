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

local function is_shift_down()
	local kb = Input and Input:keyboard()
	return kb and (kb:down(Idstring("left shift")) or kb:down(Idstring("right shift")))
end

local orig_check_firemode = PlayerStandard._check_action_weapon_firemode
function PlayerStandard:_check_action_weapon_firemode(t, input, ...)
	if is_shift_down() then
		return false
	end
	return orig_check_firemode(self, t, input, ...)
end

local orig_update = PlayerStandard.update
function PlayerStandard:update(t, dt, ...)
	orig_update(self, t, dt, ...)

	local kb = Input and Input:keyboard()
	if is_shift_down() and kb and kb:pressed(Idstring("v")) then
		if CrewDeployables and CrewDeployables.area_intimidate_shout then
			CrewDeployables:area_intimidate_shout()
		end
		return
	end
	if is_shift_down() and kb and kb:pressed(Idstring("f9")) then
		local reloaded = {}
		if CrewDeployables and CrewDeployables.path then
			pcall(dofile, CrewDeployables.path .. "lua/core.lua")
			pcall(dofile, CrewDeployables.path .. "lua/bot_modal.lua")
			pcall(dofile, CrewDeployables.path .. "lua/hud_status.lua")
			table.insert(reloaded, "CrewCommander")
		end
		if Keepers and Keepers.path then
			_G[Keepers.path .. "\tlib/managers/menumanager"] = nil
			pcall(dofile, Keepers.path .. "lua/menumanager.lua")
			table.insert(reloaded, "Keepers")
		end
		if managers.hud then
			managers.hud:show_hint({ text = "Hot Reload OK: " .. table.concat(reloaded, " + ") })
		end
		return
	end

	local ctrl = self._controller
	if is_alt_down() and ctrl and ctrl:get_input_pressed("interact") then
		local aimed_bot = find_aimed_bot_for_swap(self._unit)
		if CrewDeployables:send_bot_to_nearest_objective(aimed_bot) then
			self._intimidate_t = t - 0.5
			self:say_line("f40_any", managers.groupai and managers.groupai:state() and managers.groupai:state():whisper_mode())
			return
		end
	end

	if self._cc_swap_hold then
		local holding = ctrl and ctrl:get_input_bool("interact")
		if not holding or self:_interacting() or is_alt_down() then
			self._cc_swap_hold = nil
			if managers.hud and managers.hud.hide_interaction_bar then
				managers.hud:hide_interaction_bar(false)
			end
			return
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
		return
	end

	if not self:_interacting() and not is_alt_down() then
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
				if ctrl and ctrl:get_input_pressed("interact") then
					self._cc_swap_hold = {
						start_t = t,
						bot_unit = bot_unit
					}
					if managers.hud and managers.hud.show_interaction_bar then
						managers.hud:show_interaction_bar(0, SWAP_HOLD_DURATION)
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
