local CREW_SKILLS = {
	"crew_healthy",
	"crew_sturdy",
	"crew_evasive",
	"crew_motivated",
	"crew_regen",
	"crew_quiet",
	"crew_generous",
	"crew_eager"
}

local CREW_ABILITIES = {
	"crew_interact",
	"crew_inspire",
	"crew_scavenge",
	"crew_ai_ap_ammo",
	"crew_ai_cable_ties",
	"crew_ai_flashbang",
	"crew_ai_counter_strike",
	"crew_ai_counter_tase"
}

local function _cycle_list(list, current, dir, check_unlocked)
	if not list or #list == 0 then
		return current
	end
	local candidates = {}
	for _, id in ipairs(list) do
		if not check_unlocked or not managers.blackmarket or not managers.blackmarket.is_crew_item_unlocked or managers.blackmarket:is_crew_item_unlocked(id) then
			table.insert(candidates, id)
		end
	end
	if #candidates == 0 then
		candidates = list
	end
	local idx = table.get_vector_index(candidates, current)
	if not idx then
		return candidates[1]
	end
	local next_idx = ((idx - 1 + dir) % #candidates) + 1
	return candidates[next_idx]
end

local function _get_crew_item_name(id, default_label)
	if not id or id == "none" then
		return default_label or "Nenhum"
	end
	local td = tweak_data.upgrades and tweak_data.upgrades.crew_descs and tweak_data.upgrades.crew_descs[id]
	local name_id = td and td.name_id or ("menu_" .. tostring(id))
	if managers.localization and managers.localization:exists(name_id) then
		return managers.localization:text(name_id)
	end
	return tostring(id)
end

local function _resolve_bot_characters()
	local result = {}
	local taken = {}

	if managers.network and managers.network:session() then
		for _, peer in pairs(managers.network:session():all_peers() or {}) do
			local pchar = peer and peer:character()
			if pchar and pchar ~= "" then
				taken[pchar] = true
			end
		end
	end

	local ai_list = {}
	if managers.criminals then
		local chars = managers.criminals:characters() or {}
		for _, data in ipairs(chars) do
			if data.taken then
				if data.data and data.data.ai then
					table.insert(ai_list, data.name)
				else
					taken[data.name] = true
				end
			end
		end

		local slots = managers.criminals._loadout_slots
		if slots then
			for idx = 1, 3 do
				local slot = slots[idx]
				local char_data = slot and slot.char_index and chars[slot.char_index]
				if char_data and char_data.taken and char_data.data and char_data.data.ai then
					result[idx] = char_data.name
					taken[char_data.name] = true
				end
			end
		end
	end

	for idx = 1, 3 do
		if not result[idx] and ai_list[idx] and not taken[ai_list[idx]] then
			result[idx] = ai_list[idx]
			taken[ai_list[idx]] = true
		end
	end

	local is_multi_day = managers.job and (not managers.job:on_first_stage() or managers.job:interupt_stage())
	for idx = 1, 3 do
		if not result[idx] then
			local loadout = managers.blackmarket and managers.blackmarket:henchman_loadout(idx) or {}
			local cand = loadout.character
			if cand and cand ~= "" and cand ~= "random" and not taken[cand] then
				result[idx] = cand
				taken[cand] = true
			elseif is_multi_day and Global.team_ai and Global.team_ai[idx] and not taken[Global.team_ai[idx]] then
				result[idx] = Global.team_ai[idx]
				taken[Global.team_ai[idx]] = true
			elseif managers.blackmarket and managers.blackmarket.preferred_henchmen then
				local pref = managers.blackmarket:preferred_henchmen(idx)
				if pref and pref ~= "" and pref ~= "random" and not taken[pref] then
					result[idx] = pref
					taken[pref] = true
				end
			end
		end
	end

	if managers.blackmarket and managers.blackmarket.preferred_henchmen then
		local all_prefs = managers.blackmarket:preferred_henchmen()
		if type(all_prefs) == "table" then
			for idx = 1, 3 do
				if not result[idx] then
					for _, pref in ipairs(all_prefs) do
						if pref and pref ~= "" and pref ~= "random" and not taken[pref] then
							result[idx] = pref
							taken[pref] = true
							break
						end
					end
				end
			end
		end
	end

	local fallback_names = managers.criminals and managers.criminals.character_names and managers.criminals:character_names() or {}
	for idx = 1, 3 do
		if not result[idx] then
			for _, cname in ipairs(fallback_names) do
				local blocked = managers.criminals and managers.criminals.is_character_as_AI_level_blocked and managers.criminals:is_character_as_AI_level_blocked(cname)
				if not taken[cname] and not blocked then
					result[idx] = cname
					taken[cname] = true
					break
				end
			end
		end
	end

	return result
end

if MissionBriefingTabItem then
CrewBriefingTab = CrewBriefingTab or class(MissionBriefingTabItem)

function CrewBriefingTab:init(panel, text, i)
	CrewBriefingTab.super.init(self, panel, text, i)
	self._buttons = {}
	self:_build_ui()
end

function CrewBriefingTab:_build_ui()
	if not alive(self._panel) then
		return
	end
	self._panel:clear()
	self._buttons = {}

	local pw, ph = self._panel:size()
	local pad = 10
	local gap = 10
	local col_w = math.floor((pw - pad * 2 - gap * 2) / 3)
	local col_h = ph - pad * 2

	local deploy_keys = table.map_keys(tweak_data.blackmarket and tweak_data.blackmarket.deployables or {})
	local throw_keys = { "none" }
	for _, tid in ipairs(CrewDeployables and CrewDeployables.BOT_THROWABLE_ORDER or {}) do
		table.insert(throw_keys, tid)
	end

	local bot_chars = _resolve_bot_characters()

	for idx = 1, 3 do
		local bx = pad + (idx - 1) * (col_w + gap)
		local card = self._panel:panel({
			x = bx,
			y = pad,
			w = col_w,
			h = col_h,
			layer = 1
		})

		card:rect({
			color = Color(0.55, 0.05, 0.07, 0.1),
			w = col_w,
			h = col_h,
			layer = 0
		})
		local bcol = Color(0.65, 0.25, 0.55, 0.85)
		card:rect({ color = bcol, x = 0, y = 0, w = col_w, h = 1, layer = 2 })
		card:rect({ color = bcol, x = 0, y = col_h - 1, w = col_w, h = 1, layer = 2 })
		card:rect({ color = bcol, x = 0, y = 0, w = 1, h = col_h, layer = 2 })
		card:rect({ color = bcol, x = col_w - 1, y = 0, w = 1, h = col_h, layer = 2 })

		local loadout = managers.blackmarket and managers.blackmarket:henchman_loadout(idx) or {}
		local char_name = bot_chars[idx]

		local display_char = "Bot " .. idx
		if char_name and char_name ~= "" then
			local loc_id = "menu_" .. char_name
			local loc_name = (managers.localization and managers.localization:exists(loc_id)) and managers.localization:text(loc_id) or char_name
			display_char = string.format("%s (Bot %d)", loc_name, idx)
		end

		-- Portrait + Header
		local portrait = char_name and tweak_data.blackmarket and tweak_data.blackmarket.get_character_icon and tweak_data.blackmarket:get_character_icon(char_name)
		if portrait and DB and DB:has(Idstring("texture"), Idstring(portrait)) then
			card:bitmap({
				texture = portrait,
				x = 10,
				y = 8,
				w = 54,
				h = 54,
				layer = 2
			})
		end

		card:text({
			text = display_char,
			font = tweak_data.menu.pd2_medium_font,
			font_size = 18,
			color = Color.white,
			x = 72,
			y = 14,
			w = col_w - 80,
			h = 24,
			layer = 3
		})

		local bot_idx = idx
		local dep_id = loadout.deployable or "doctor_bag"
		local dep_label = CrewDeployables and CrewDeployables:get_deployable_label(dep_id) or dep_id
		local dep_icon = CrewDeployables and CrewDeployables:get_deployable_icon(dep_id)
		local dep_lvl = CrewDeployables and CrewDeployables.get_upgrade_level and CrewDeployables:get_upgrade_level(dep_id) or 1
		local dep_stock = (CrewDeployables and CrewDeployables.UPGRADE_DEFS and CrewDeployables.UPGRADE_DEFS[dep_id]) and string.format("Nv.%d | Est:%d", dep_lvl, CrewDeployables:get_stock(dep_id)) or ""

		local throw_id = CrewDeployables and CrewDeployables:get_bot_throwable(idx) or "none"
		local throw_def = CrewDeployables and CrewDeployables.BOT_THROWABLES and CrewDeployables.BOT_THROWABLES[throw_id]
		local throw_label = throw_def and throw_def.name or "Nenhum"
		local throw_icon = CrewDeployables and CrewDeployables:get_throwable_icon(throw_id)

		local ability_label = _get_crew_item_name(loadout.ability, "Nenhuma")
		local skill_label = _get_crew_item_name(loadout.skill, "Nenhum")

		local rows = {
			{
				title = "EQUIPAMENTO",
				value = dep_label .. (dep_stock ~= "" and (" (" .. dep_stock .. ")") or ""),
				icon = dep_icon,
				on_prev = function()
					loadout.deployable = _cycle_list(deploy_keys, dep_id, -1, false)
					if CrewDeployables then
						CrewDeployables:reset_charges()
						CrewDeployables:save_settings()
					end
				end,
				on_next = function()
					loadout.deployable = _cycle_list(deploy_keys, dep_id, 1, false)
					if CrewDeployables then
						CrewDeployables:reset_charges()
						CrewDeployables:save_settings()
					end
				end
			},
			{
				title = "ARREMESSAVEL",
				value = throw_label,
				icon = throw_icon,
				on_prev = function()
					if CrewDeployables and CrewDeployables.set_bot_throwable then
						CrewDeployables:set_bot_throwable(bot_idx, _cycle_list(throw_keys, throw_id, -1, false))
						CrewDeployables:reset_charges()
					end
				end,
				on_next = function()
					if CrewDeployables and CrewDeployables.set_bot_throwable then
						CrewDeployables:set_bot_throwable(bot_idx, _cycle_list(throw_keys, throw_id, 1, false))
						CrewDeployables:reset_charges()
					end
				end
			},
			{
				title = "HABILIDADE",
				value = ability_label,
				on_prev = function()
					loadout.ability = _cycle_list(CREW_ABILITIES, loadout.ability, -1, true)
				end,
				on_next = function()
					loadout.ability = _cycle_list(CREW_ABILITIES, loadout.ability, 1, true)
				end
			},
			{
				title = "IMPULSO",
				value = skill_label,
				on_prev = function()
					loadout.skill = _cycle_list(CREW_SKILLS, loadout.skill, -1, true)
				end,
				on_next = function()
					loadout.skill = _cycle_list(CREW_SKILLS, loadout.skill, 1, true)
				end
			}
		}

		local ry = 70
		local row_h = math.max(36, math.floor((col_h - ry - 8) / #rows) - 4)
		for _, r in ipairs(rows) do
			local rpanel = card:panel({
				x = 8,
				y = ry,
				w = col_w - 16,
				h = row_h,
				layer = 2
			})
			rpanel:rect({
				color = Color(0.55, 0.1, 0.13, 0.18),
				w = rpanel:w(),
				h = row_h,
				layer = 0
			})

			local text_x = 6
			if r.icon and DB and DB:has(Idstring("texture"), Idstring(r.icon)) then
				rpanel:bitmap({
					texture = r.icon,
					x = 4,
					y = (row_h - 24) * 0.5,
					w = 24,
					h = 24,
					layer = 2
				})
				text_x = 32
			end

			rpanel:text({
				text = r.title,
				font = tweak_data.menu.pd2_small_font,
				font_size = 11,
				color = Color(0.85, 0.55, 0.8, 1),
				x = text_x,
				y = 2,
				w = rpanel:w() - text_x - 52,
				h = 13,
				layer = 3
			})
			rpanel:text({
				text = r.value,
				font = tweak_data.menu.pd2_small_font,
				font_size = 13,
				color = Color.white,
				x = text_x,
				y = 15,
				w = rpanel:w() - text_x - 52,
				h = row_h - 16,
				layer = 3
			})

			local btn_size = 22
			local prev_btn = rpanel:panel({
				x = rpanel:w() - 48,
				y = (row_h - btn_size) * 0.5,
				w = btn_size,
				h = btn_size,
				layer = 4
			})
			local prev_bg = prev_btn:rect({ color = Color(0.7, 0.16, 0.22, 0.32), w = btn_size, h = btn_size, layer = 0 })
			prev_btn:text({ text = "<", font = tweak_data.menu.pd2_small_font, font_size = 14, color = Color.white, align = "center", vertical = "center", w = btn_size, h = btn_size, layer = 1 })

			local next_btn = rpanel:panel({
				x = rpanel:w() - 24,
				y = (row_h - btn_size) * 0.5,
				w = btn_size,
				h = btn_size,
				layer = 4
			})
			local next_bg = next_btn:rect({ color = Color(0.7, 0.16, 0.22, 0.32), w = btn_size, h = btn_size, layer = 0 })
			next_btn:text({ text = ">", font = tweak_data.menu.pd2_small_font, font_size = 14, color = Color.white, align = "center", vertical = "center", w = btn_size, h = btn_size, layer = 1 })

			table.insert(self._buttons, { panel = prev_btn, bg = prev_bg, callback = r.on_prev })
			table.insert(self._buttons, { panel = next_btn, bg = next_bg, callback = r.on_next })

			ry = ry + row_h + 4
		end
	end
end

function CrewBriefingTab:mouse_moved(x, y)
	local selected, highlighted = CrewBriefingTab.super.mouse_moved(self, x, y)
	if not selected then
		return selected, highlighted
	end
	local hovered = false
	for _, btn in ipairs(self._buttons or {}) do
		if alive(btn.panel) then
			local inside = btn.panel:inside(x, y)
			btn.bg:set_color(inside and Color(0.95, 0.28, 0.45, 0.65) or Color(0.7, 0.16, 0.22, 0.32))
			if inside then
				hovered = true
			end
		end
	end
	if hovered then
		return true, "link"
	end
	return selected, highlighted
end

function CrewBriefingTab:mouse_pressed(button, x, y)
	local inside = CrewBriefingTab.super.mouse_pressed(self, button, x, y)
	if inside == false then
		return false
	end
	if button ~= Idstring("0") then
		return inside
	end
	for _, btn in ipairs(self._buttons or {}) do
		if alive(btn.panel) and btn.panel:inside(x, y) then
			if btn.callback then
				btn.callback()
			end
			if managers.menu_component then
				managers.menu_component:post_event("menu_enter")
			end
			self:_build_ui()
			return true
		end
	end
	return inside
end
end

local function _attach_crew_briefing_tab(gui)
	if not gui or gui._crew_briefing_item or not alive(gui._panel) or not gui._items then
		return
	end
	if not CrewBriefingTab then
		return
	end
	local idx = #gui._items + 1
	gui._crew_briefing_item = CrewBriefingTab:new(gui._panel, "GANGUE", idx)
	table.insert(gui._items, gui._crew_briefing_item)
	if alive(gui._next_page) then
		gui._next_page:set_name("tab_text_" .. tostring(#gui._items + 1))
	end
	if gui.chk_reduce_to_small_font then
		gui:chk_reduce_to_small_font()
	end
end

if MissionBriefingGui then
	Hooks:PostHook(MissionBriefingGui, "init", "CrewCommander_AddBriefingTab", function(self, saferect_ws, fullrect_ws, node)
		_attach_crew_briefing_tab(self)
	end)
end

if MenuComponentManager then
	Hooks:PostHook(MenuComponentManager, "create_mission_briefing_gui", "CrewCommander_MCM_AddBriefingTab", function(self, node)
		if self._mission_briefing_gui then
			_attach_crew_briefing_tab(self._mission_briefing_gui)
		end
	end)
end
