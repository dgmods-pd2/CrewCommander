if _G.CrewBotSpecials then
	return
end

_G.CrewBotSpecials = {
	slots = {},
	_bypass = false
}

local B = _G.CrewBotSpecials

function B:reset()
	self.slots = {}
end

local function _get_item_label(name)
	local eq = tweak_data and tweak_data.equipments and tweak_data.equipments.specials and tweak_data.equipments.specials[name]
	if eq and eq.text_id and managers.localization and managers.localization.exists and managers.localization:exists(eq.text_id) then
		return managers.localization:text(eq.text_id)
	end
	return tostring(name)
end

local function _get_bot_display_name(unit)
	if not alive(unit) then
		return "Bot"
	end
	local char_name = managers.criminals and managers.criminals.character_name_by_unit and managers.criminals:character_name_by_unit(unit)
	if char_name and managers.localization then
		local loc_id = "menu_" .. tostring(char_name)
		if managers.localization.exists and managers.localization:exists(loc_id) then
			return managers.localization:text(loc_id)
		end
	end
	return char_name or "Bot"
end

function B:get_alive_bots()
	local list = {}
	local gstate = managers.groupai and managers.groupai:state()
	if not gstate or not gstate.all_AI_criminals then
		return list
	end
	for key, data in pairs(gstate:all_AI_criminals()) do
		local unit = data and data.unit
		if alive(unit) and not (unit:character_damage() and unit:character_damage():dead()) then
			table.insert(list, { key = tostring(key), unit = unit })
		end
	end
	table.sort(list, function(a, b) return a.key < b.key end)
	return list
end

function B:find_free_bot()
	for _, bot in ipairs(self:get_alive_bots()) do
		if not self.slots[bot.key] then
			return bot
		end
	end
	return nil
end

function B:find_bot_with_item(name)
	for _, bot in ipairs(self:get_alive_bots()) do
		local slot = self.slots[bot.key]
		if slot and slot.name == name then
			return bot, slot
		end
	end
	return nil, nil
end

function B:has_item(name)
	local bot = self:find_bot_with_item(name)
	return bot ~= nil
end

function B:store_in_bot(name)
	local bot = self:find_free_bot()
	if not bot then
		return false
	end
	local label = _get_item_label(name)
	local bot_name = _get_bot_display_name(bot.unit)
	self.slots[bot.key] = {
		name = name,
		label = label,
		bot_name = bot_name
	}
	if managers.hud and managers.hud.show_hint then
		managers.hud:show_hint({ text = string.format("%s guardou: %s", bot_name, label) })
	end
	return true
end

function B:consume_from_bot(name)
	local bot, slot = self:find_bot_with_item(name)
	if not bot or not slot then
		return false
	end
	self.slots[bot.key] = nil
	if managers.hud and managers.hud.show_hint then
		managers.hud:show_hint({ text = string.format("%s entregou: %s", slot.bot_name or "Bot", slot.label or _get_item_label(name)) })
	end
	return true
end

if PlayerManager and not B._hooked then
	B._hooked = true

	Hooks:PostHook(PlayerManager, "init", "CrewBotSpecials_ResetOnInit", function()
		B:reset()
	end)

	if PlayerManager.clear_equipment then
		Hooks:PostHook(PlayerManager, "clear_equipment", "CrewBotSpecials_ResetOnClear", function()
			B:reset()
		end)
	end

	local orig_can_pickup = PlayerManager.can_pickup_equipment
	function PlayerManager:can_pickup_equipment(name, ...)
		local can, has_max = orig_can_pickup(self, name, ...)
		if can or B._bypass or name == "cable_tie" then
			return can, has_max
		end
		if tweak_data and tweak_data.equipments and tweak_data.equipments.specials and tweak_data.equipments.specials[name] then
			if B:find_free_bot() then
				return true, false
			end
		end
		return can, has_max
	end

	local orig_add_special = PlayerManager.add_special
	function PlayerManager:add_special(params, ...)
		local name = params and (params.equipment or params.name)
		if name and name ~= "cable_tie" and not (params.amount or params.transfer or params.dropped_out) then
			B._bypass = true
			local player_can = orig_can_pickup(self, name)
			B._bypass = false
			if not player_can and B:store_in_bot(name) then
				local unit = self:player_unit()
				if alive(unit) and unit:sound() then
					unit:sound():play("pickup_ammo")
				end
				return
			end
		end
		return orig_add_special(self, params, ...)
	end

	local orig_has_special = PlayerManager.has_special_equipment
	function PlayerManager:has_special_equipment(name, ...)
		local res = orig_has_special(self, name, ...)
		if res or not name or name == "cable_tie" then
			return res
		end
		if B:has_item(name) then
			return { amount = Application:digest_value(1, true) }
		end
		return nil
	end

	local orig_remove_special = PlayerManager.remove_special
	function PlayerManager:remove_special(name, ...)
		local own = orig_has_special(self, name)
		if own then
			return orig_remove_special(self, name, ...)
		end
		if name and name ~= "cable_tie" and B:consume_from_bot(name) then
			return
		end
		return orig_remove_special(self, name, ...)
	end
end
