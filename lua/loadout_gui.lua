if not CrewDeployables then
	dofile(ModPath .. "lua/core.lua")
end

CrewCommanderLoadoutGui = CrewCommanderLoadoutGui or blt_class(BLTCustomComponent)
CrewCommanderLoadoutGui.no_back_button = true

local small_font = tweak_data.menu.pd2_small_font
local small_font_size = tweak_data.menu.pd2_small_font_size or 18
local medium_font = tweak_data.menu.pd2_medium_font
local medium_font_size = tweak_data.menu.pd2_medium_font_size or 24
local large_font_size = tweak_data.menu.pd2_large_font_size or 36

local CATEGORY_TITLES = {
	deployable = "EQUIPAMENTOS",
	throwable  = "ARREMESAVEIS UTILITARIOS",
	suit       = "TRAJE & ARMADURA",
	ability    = "HABILIDADES",
	skill      = "MELHORIAS DA EQUIPE"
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

local function safe_loc(id, macros)
	if not id or not managers.localization then
		return tostring(id or "")
	end
	if macros then
		return managers.localization:text(id, macros)
	end
	return managers.localization:text(id)
end

local function build_item_list(category, bot_index)
	local items = {}
	local loadout = managers.blackmarket and managers.blackmarket:henchman_loadout(bot_index) or {}

	if category == "deployable" then
		table.insert(items, {
			id = "__default__",
			name = safe_loc("item_default_deployable"),
			desc = "Usa o equipamento padrao do personagem selecionado.",
			equipped = (not loadout.deployable and not loadout.deployable_random),
			unlocked = true,
			is_default = true
		})
		table.insert(items, {
			id = "__random__",
			name = safe_loc("item_random_deployable"),
			desc = "Escolhe um equipamento aleatorio a cada missao.",
			equipped = (loadout.deployable_random == true),
			unlocked = true,
			is_random = true
		})

		local deps = tweak_data.blackmarket and tweak_data.blackmarket.deployables or {}
		local keys = table.map_keys(deps)
		table.sort(keys)
		for _, id in ipairs(keys) do
			local td = deps[id]
			if td and not td.ignore_in_blackmarket then
				local guis_catalog = "guis/"
				if td.texture_bundle_folder then
					guis_catalog = guis_catalog .. "dlcs/" .. tostring(td.texture_bundle_folder) .. "/"
				end
				local tex = guis_catalog .. "textures/pd2/blackmarket/icons/deployables/" .. id
				local desc = td.desc_id and safe_loc(td.desc_id, {
					BTN_INTERACT = managers.localization:btn_macro("interact", true),
					BTN_USE_ITEM = managers.localization:btn_macro("use_item", true)
				}) or ""
				local extra = ""
				if CrewDeployables and CrewDeployables.UPGRADE_DEFS and CrewDeployables.UPGRADE_DEFS[id] then
					local lvl = CrewDeployables:get_upgrade_level(id)
					local st = CrewDeployables:get_deploy_stats(id)
					extra = string.format("\n\n[Crew Commander Nv.%d/3]: %s", lvl, st.desc or "")
				end
				table.insert(items, {
					id = id,
					name = td.name_id and safe_loc(td.name_id) or id,
					desc = desc .. extra,
					texture = tex,
					equipped = (not loadout.deployable_random and loadout.deployable == id),
					unlocked = true,
					can_upgrade = CrewDeployables and CrewDeployables.UPGRADE_DEFS and CrewDeployables.UPGRADE_DEFS[id] ~= nil
				})
			end
		end

	elseif category == "throwable" then
		local cur_throwable = CrewDeployables and CrewDeployables.get_bot_throwable and CrewDeployables:get_bot_throwable(bot_index) or "none"
		table.insert(items, {
			id = "__none__",
			name = "NENHUM",
			desc = "O bot nao levara arremessaveis utilitarios.",
			equipped = (cur_throwable == "none"),
			unlocked = true,
			is_none = true
		})
		for _, id in ipairs(CrewDeployables and CrewDeployables.BOT_THROWABLE_ORDER or {}) do
			local def = CrewDeployables.BOT_THROWABLES and CrewDeployables.BOT_THROWABLES[id]
			if def then
				local tex = CrewDeployables:get_throwable_icon(id)
				table.insert(items, {
					id = id,
					name = def.name,
					desc = string.format("%s\n\nCargas por missao: %d  |  Recarga tatica (IA): %ds\nArremessada automaticamente em combate (Loud) ou sob comando no atalho.", def.desc, def.charges, def.cooldown),
					texture = tex,
					equipped = (cur_throwable == id),
					unlocked = true
				})
			end
		end

	elseif category == "suit" then
		-- Trajes (Player Styles)
		table.insert(items, {
			id = "suit:__default__",
			raw_id = nil,
			subkind = "player_style",
			name = "TRAJE: " .. safe_loc("menu_default"),
			desc = "Usa o traje padrao do personagem.",
			equipped = (not loadout.player_style and not loadout.player_style_random),
			unlocked = true,
			is_default = true
		})
		table.insert(items, {
			id = "suit:__random__",
			raw_id = nil,
			subkind = "player_style",
			name = "TRAJE: " .. safe_loc("item_random"),
			desc = "Escolhe um traje aleatorio a cada missao.",
			equipped = (loadout.player_style_random == true),
			unlocked = true,
			is_random = true
		})

		local styles = tweak_data.blackmarket and tweak_data.blackmarket.player_styles or {}
		local default_style = managers.blackmarket and managers.blackmarket:get_default_player_style() or "none"
		local style_keys = table.map_keys(styles)
		table.sort(style_keys)
		for _, id in ipairs(style_keys) do
			local td = styles[id]
			if td and id ~= default_style then
				local unlocked = (managers.blackmarket and managers.blackmarket.player_style_unlocked and managers.blackmarket:player_style_unlocked(id)) or false
				local guis_catalog = "guis/"
				if td.texture_bundle_folder then
					guis_catalog = guis_catalog .. "dlcs/" .. tostring(td.texture_bundle_folder) .. "/"
				end
				local tex = guis_catalog .. "textures/pd2/blackmarket/icons/player_styles/" .. id
				table.insert(items, {
					id = "suit:" .. id,
					raw_id = id,
					subkind = "player_style",
					name = "TRAJE: " .. (td.name_id and safe_loc(td.name_id) or id),
					desc = td.desc_id and safe_loc(td.desc_id) or "Traje tatico do bot.",
					texture = tex,
					equipped = (not loadout.player_style_random and loadout.player_style == id),
					unlocked = unlocked
				})
			end
		end

		-- Armaduras (Armors)
		table.insert(items, {
			id = "armor:__default__",
			raw_id = nil,
			subkind = "armor",
			name = "ARMADURA: " .. safe_loc("menu_default"),
			desc = "Usa a armadura padrao do personagem.",
			equipped = (not loadout.armor and not loadout.armor_random),
			unlocked = true,
			is_default = true
		})
		local armors = tweak_data.blackmarket and tweak_data.blackmarket.armors or {}
		local armor_keys = table.map_keys(armors)
		table.sort(armor_keys)
		for _, id in ipairs(armor_keys) do
			local td = armors[id]
			if td then
				local tex = managers.blackmarket and managers.blackmarket.get_armor_icon and managers.blackmarket:get_armor_icon(id)
				table.insert(items, {
					id = "armor:" .. id,
					raw_id = id,
					subkind = "armor",
					name = "ARMADURA: " .. (td.name_id and safe_loc(td.name_id) or id),
					desc = td.desc_id and safe_loc(td.desc_id) or "Colete balistico para o bot.",
					texture = tex,
					equipped = (not loadout.armor_random and loadout.armor == id),
					unlocked = true
				})
			end
		end

	elseif category == "ability" then
		local defs = tweak_data.upgrades and tweak_data.upgrades.crew_ability_definitions or {}
		local used_by = {}
		for bi = 1, 3 do
			local bl = managers.blackmarket and managers.blackmarket:henchman_loadout(bi)
			if bl and bl.ability then
				used_by[bl.ability] = bi
			end
		end
		table.insert(items, {
			id = "__none__",
			name = "NENHUMA",
			desc = "Remove a habilidade equipada deste bot.",
			equipped = (loadout.ability == nil),
			unlocked = true,
			is_none = true
		})
		for _, id in ipairs(CREW_ABILITIES) do
			local td = defs[id]
			if td then
				local tex, rect = tweak_data.hud_icons:get_icon_data(td.icon)
				local unlocked = managers.blackmarket and managers.blackmarket.is_crew_item_unlocked and managers.blackmarket:is_crew_item_unlocked(id)
				if unlocked == nil then unlocked = true end
				local desc_macros = tweak_data.upgrades and tweak_data.upgrades.crew_descs and tweak_data.upgrades.crew_descs[id]
				local desc = td.name_id and safe_loc(td.name_id .. "_desc", desc_macros) or ""
				table.insert(items, {
					id = id,
					name = td.name_id and safe_loc(td.name_id) or id,
					desc = desc,
					texture = tex,
					texture_rect = rect,
					equipped = (loadout.ability == id),
					used_by_bot = (used_by[id] and used_by[id] ~= bot_index) and used_by[id] or nil,
					unlocked = unlocked
				})
			end
		end

	elseif category == "skill" then
		local defs = tweak_data.upgrades and tweak_data.upgrades.crew_skill_definitions or {}
		local used_by = {}
		for bi = 1, 3 do
			local bl = managers.blackmarket and managers.blackmarket:henchman_loadout(bi)
			if bl and bl.skill then
				used_by[bl.skill] = bi
			end
		end
		table.insert(items, {
			id = "__none__",
			name = "NENHUM",
			desc = "Remove a melhoria de equipe equipada deste bot.",
			equipped = (loadout.skill == nil),
			unlocked = true,
			is_none = true
		})
		for _, id in ipairs(CREW_SKILLS) do
			local td = defs[id]
			if td then
				local tex, rect = tweak_data.hud_icons:get_icon_data(td.icon)
				local unlocked = managers.blackmarket and managers.blackmarket.is_crew_item_unlocked and managers.blackmarket:is_crew_item_unlocked(id)
				if unlocked == nil then unlocked = true end
				local desc_macros = tweak_data.upgrades and tweak_data.upgrades.crew_descs and tweak_data.upgrades.crew_descs[id]
				local desc = td.name_id and safe_loc(td.name_id .. "_desc", desc_macros) or ""
				table.insert(items, {
					id = id,
					name = td.name_id and safe_loc(td.name_id) or id,
					desc = desc,
					texture = tex,
					texture_rect = rect,
					equipped = (loadout.skill == id),
					used_by_bot = (used_by[id] and used_by[id] ~= bot_index) and used_by[id] or nil,
					unlocked = unlocked
				})
			end
		end
	end

	return items
end

function CrewCommanderLoadoutGui:setup()
	local pending = CrewDeployables and CrewDeployables._pending_loadout_open
	self._bot_index = (pending and pending.bot_index) or 1
	self._category = (pending and pending.category) or "deployable"
	if CrewDeployables then
		CrewDeployables._pending_loadout_open = nil
	end

	local cat_title = CATEGORY_TITLES[self._category] or "LOADOUT"
	self:make_background()
	self:make_title(string.format("BOT %d  —  %s", self._bot_index, cat_title))

	self._selected_item_id = nil
	self._cards = {}
	self._hovered_card_id = nil
	self._action_hovered = false
	self._shop_shortcut_hovered = false

	local accent = tweak_data.screen_colors.resource or Color(1, 0.35, 0.8, 1)
	local body_top = large_font_size + 14
	local body_h = self._panel:h() - body_top - 48
	local left_w = math.floor(self._panel:w() * 0.56)
	local right_x = left_w + 14
	local right_w = self._panel:w() - right_x

	local list_frame = self._panel:panel({
		name = "dg_loadout_list_frame",
		x = 0,
		y = body_top,
		w = left_w,
		h = body_h,
		layer = 2
	})
	list_frame:rect({
		color = Color.black:with_alpha(0.55),
		layer = 0
	})
	BoxGuiObject:new(list_frame, { sides = { 1, 1, 1, 1 } })

	self._scroll = ScrollablePanel:new(list_frame, "dg_loadout_scroll", {
		x = 2,
		y = 2,
		w = left_w - 4,
		h = body_h - 4,
		padding = 8,
		scroll_speed = 32,
		layer = 5
	})

	self._detail_panel = self._panel:panel({
		name = "dg_loadout_detail_panel",
		x = right_x,
		y = body_top,
		w = right_w,
		h = body_h,
		layer = 2
	})
	self._detail_panel:rect({
		color = Color.black:with_alpha(0.62),
		layer = 0
	})
	self._detail_panel:rect({
		x = 0,
		y = 0,
		w = right_w,
		h = 3,
		color = accent,
		layer = 2
	})
	BoxGuiObject:new(self._detail_panel, { sides = { 1, 1, 1, 1 } })

	self._detail_content = self._detail_panel:panel({
		name = "dg_loadout_detail_content",
		x = 14,
		y = 14,
		w = right_w - 28,
		h = body_h - 28,
		layer = 5
	})

	self:_refresh_all()
end

function CrewCommanderLoadoutGui:_refresh_all()
	self._items = build_item_list(self._category, self._bot_index)

	local found_selected = false
	for _, it in ipairs(self._items) do
		if it.id == self._selected_item_id then
			found_selected = true
			break
		end
	end
	if not found_selected then
		self._selected_item_id = nil
		for _, it in ipairs(self._items) do
			if it.equipped then
				self._selected_item_id = it.id
				break
			end
		end
		if not self._selected_item_id and self._items[1] then
			self._selected_item_id = self._items[1].id
		end
	end

	self:_rebuild_cards()
	self:_rebuild_detail()
end

function CrewCommanderLoadoutGui:_rebuild_cards()
	if not self._scroll or not self._scroll:alive() then
		return
	end

	local canvas = self._scroll:canvas()
	canvas:clear()
	self._cards = {}

	local accent = tweak_data.screen_colors.resource or Color(1, 0.35, 0.8, 1)
	local text_col = tweak_data.screen_colors.text or Color.white
	local cw = self._scroll:canvas_scroll_width() - 4
	local card_h = 58
	local gap = 6
	local cur_y = 2

	for _, it in ipairs(self._items or {}) do
		local is_sel = (it.id == self._selected_item_id)
		local card = canvas:panel({
			name = "card_" .. tostring(it.id),
			x = 2,
			y = cur_y,
			w = cw,
			h = card_h,
			layer = 2
		})

		local bg = card:rect({
			color = Color.black:with_alpha(is_sel and 0.82 or 0.45),
			layer = 0
		})
		card:rect({
			x = 0,
			y = 0,
			w = 4,
			h = card_h,
			color = is_sel and accent or (it.equipped and Color(1, 0.45, 0.9, 0.45) or text_col:with_alpha(0.18)),
			layer = 2
		})
		card:polyline({
			color = (is_sel and accent or text_col):with_alpha(is_sel and 0.85 or 0.16),
			line_width = 1,
			closed = true,
			points = {
				Vector3(0, 0, 0),
				Vector3(cw, 0, 0),
				Vector3(cw, card_h, 0),
				Vector3(0, card_h, 0)
			},
			layer = 3
		})

		local text_x = 14
		if it.texture and DB:has(Idstring("texture"), it.texture) then
			local bmp_cfg = {
				texture = it.texture,
				x = 10,
				y = 7,
				w = 44,
				h = 44,
				color = it.unlocked and Color.white or Color.white:with_alpha(0.35),
				layer = 2
			}
			if it.texture_rect then
				bmp_cfg.texture_rect = it.texture_rect
			end
			local icon = card:bitmap(bmp_cfg)
			text_x = icon:right() + 12
		end

		card:text({
			text = utf8.to_upper(it.name),
			x = text_x,
			y = 8,
			w = cw - text_x - 120,
			h = 24,
			font = medium_font,
			font_size = math.max(14, math.floor(medium_font_size * 0.75)),
			color = not it.unlocked and text_col:with_alpha(0.42) or (is_sel and accent or text_col),
			layer = 3
		})

		local badge_text = ""
		local badge_col = text_col:with_alpha(0.6)
		if it.equipped then
			badge_text = "EQUIPADO"
			badge_col = Color(1, 0.45, 0.9, 0.45)
		elseif not it.unlocked then
			badge_text = "BLOQUEADO"
			badge_col = tweak_data.screen_colors.important_1 or Color(1, 0.9, 0.35, 0.35)
		elseif it.used_by_bot then
			badge_text = "BOT " .. tostring(it.used_by_bot)
			badge_col = Color(1, 0.95, 0.75, 0.3)
		end

		if badge_text ~= "" then
			card:text({
				text = badge_text,
				x = cw - 118,
				y = 8,
				w = 108,
				h = 22,
				align = "right",
				font = small_font,
				font_size = math.max(12, math.floor(small_font_size * 0.8)),
				color = badge_col,
				layer = 3
			})
		end

		self._cards[it.id] = {
			panel = card,
			bg = bg,
			item = it
		}
		cur_y = cur_y + card_h + gap
	end

	self._scroll:update_canvas_size()
end

function CrewCommanderLoadoutGui:_rebuild_detail()
	if not alive(self._detail_content) then
		return
	end

	self._detail_content:clear()
	self._action_btn_panel = nil
	self._action_btn_bg = nil
	self._shop_btn_panel = nil
	self._shop_btn_bg = nil
	self._selected_item = nil

	for _, it in ipairs(self._items or {}) do
		if it.id == self._selected_item_id then
			self._selected_item = it
			break
		end
	end

	local it = self._selected_item
	if not it then
		return
	end

	local accent = tweak_data.screen_colors.resource or Color(1, 0.35, 0.8, 1)
	local text_col = tweak_data.screen_colors.text or Color.white
	local w = self._detail_content:w()

	local title_x = 0
	if it.texture and DB:has(Idstring("texture"), it.texture) then
		local cfg = {
			texture = it.texture,
			x = 0,
			y = 0,
			w = 64,
			h = 64,
			layer = 2
		}
		if it.texture_rect then
			cfg.texture_rect = it.texture_rect
		end
		local icon = self._detail_content:bitmap(cfg)
		title_x = icon:right() + 12
	end

	self._detail_content:text({
		text = utf8.to_upper(it.name),
		x = title_x,
		y = 4,
		w = w - title_x,
		h = 30,
		font = medium_font,
		font_size = medium_font_size,
		color = accent,
		layer = 3
	})

	local status_line = string.format("BOT %d  •  %s", self._bot_index, it.equipped and "EQUIPADO ATUALMENTE" or (it.unlocked and "DISPONIVEL" or "BLOQUEADO"))
	self._detail_content:text({
		text = status_line,
		x = title_x,
		y = 36,
		w = w - title_x,
		h = 22,
		font = small_font,
		font_size = math.max(13, math.floor(small_font_size * 0.85)),
		color = it.equipped and Color(1, 0.45, 0.9, 0.45) or text_col:with_alpha(0.85),
		layer = 3
	})

	self._detail_content:rect({
		x = 0,
		y = 74,
		w = w,
		h = 1,
		color = text_col:with_alpha(0.22),
		layer = 2
	})

	self._detail_content:text({
		text = it.desc or "",
		x = 0,
		y = 86,
		w = w,
		h = self._detail_content:h() - 196,
		font = small_font,
		font_size = small_font_size,
		color = text_col,
		wrap = true,
		word_wrap = true,
		layer = 3
	})

	if it.can_upgrade then
		local shop_h = 38
		local shop_y = self._detail_content:h() - 96
		local sp = self._detail_content:panel({
			name = "dg_loadout_shop_btn",
			x = 0,
			y = shop_y,
			w = w,
			h = shop_h,
			layer = 6
		})
		local sbg = sp:rect({
			color = accent:with_alpha(0.28),
			layer = 0
		})
		sp:polyline({
			color = accent,
			line_width = 1,
			closed = true,
			points = {
				Vector3(0, 0, 0),
				Vector3(w, 0, 0),
				Vector3(w, shop_h, 0),
				Vector3(0, shop_h, 0)
			},
			layer = 2
		})
		sp:text({
			text = "EVOLUIR NA LOJA DO CREW COMMANDER",
			x = 8,
			y = 0,
			w = w - 16,
			h = shop_h,
			align = "center",
			vertical = "center",
			font = small_font,
			font_size = math.max(13, math.floor(small_font_size * 0.85)),
			color = Color.white,
			layer = 3
		})
		self._shop_btn_panel = sp
		self._shop_btn_bg = sbg
	end

	local btn_h = 46
	local btn_y = self._detail_content:h() - btn_h
	local bp = self._detail_content:panel({
		name = "dg_loadout_action_btn",
		x = 0,
		y = btn_y,
		w = w,
		h = btn_h,
		layer = 6
	})

	local can_equip = it.unlocked and not it.equipped
	local btn_label = it.equipped and ("EQUIPADO NO BOT " .. self._bot_index)
		or (not it.unlocked and "ITEM BLOQUEADO"
		or string.format("EQUIPAR NO BOT %d", self._bot_index))
	local btn_col = can_equip and Color(1, 0.22, 0.78, 0.42)
		or (it.equipped and Color(1, 0.35, 0.65, 0.9)
		or (tweak_data.screen_colors.important_1 or Color(1, 0.85, 0.28, 0.28)))

	local bbg = bp:rect({
		color = btn_col:with_alpha(can_equip and 0.75 or 0.28),
		layer = 0
	})
	bp:polyline({
		color = btn_col,
		line_width = 1.5,
		closed = true,
		points = {
			Vector3(0, 0, 0),
			Vector3(w, 0, 0),
			Vector3(w, btn_h, 0),
			Vector3(0, btn_h, 0)
		},
		layer = 2
	})
	bp:text({
		text = btn_label,
		x = 8,
		y = 0,
		w = w - 16,
		h = btn_h,
		align = "center",
		vertical = "center",
		font = medium_font,
		font_size = math.max(15, math.floor(medium_font_size * 0.78)),
		color = can_equip and Color.white or btn_col,
		layer = 3
	})

	self._action_btn_panel = bp
	self._action_btn_bg = bbg
	self._can_equip_selected = can_equip
end

function CrewCommanderLoadoutGui:_equip_selected()
	local it = self._selected_item
	if not it or not self._can_equip_selected then
		managers.menu_component:post_event("menu_error")
		return
	end

	local loadout = managers.blackmarket and managers.blackmarket:henchman_loadout(self._bot_index)
	if not loadout then
		return
	end

	if self._category == "deployable" then
		if it.is_default then
			loadout.deployable = nil
			loadout.deployable_random = nil
		elseif it.is_random then
			loadout.deployable = nil
			loadout.deployable_random = true
		else
			loadout.deployable = it.id
			loadout.deployable_random = nil
		end
		if CrewDeployables and CrewDeployables.reset_charges then
			CrewDeployables:reset_charges()
		end

	elseif self._category == "throwable" then
		if CrewDeployables and CrewDeployables.set_bot_throwable then
			CrewDeployables:set_bot_throwable(self._bot_index, (not it.is_none) and it.id or "none")
			CrewDeployables:reset_charges()
		end

	elseif self._category == "suit" then
		if it.subkind == "armor" then
			if it.is_default then
				loadout.armor = nil
				loadout.armor_random = nil
			else
				loadout.armor = it.raw_id
				loadout.armor_random = nil
			end
		else
			if it.is_default then
				loadout.player_style = nil
				loadout.player_style_random = nil
			elseif it.is_random then
				loadout.player_style = nil
				loadout.player_style_random = true
			else
				loadout.player_style = it.raw_id
				loadout.player_style_random = nil
			end
			loadout.suit_variation_random = nil
			loadout.suit_variation = nil
		end

	elseif self._category == "ability" then
		local val = (not it.is_none) and it.id or nil
		if val then
			for bi = 1, 3 do
				if bi ~= self._bot_index then
					local other = managers.blackmarket:henchman_loadout(bi)
					if other and other.ability == val then
						other.ability = nil
					end
				end
			end
		end
		loadout.ability = val

	elseif self._category == "skill" then
		local val = (not it.is_none) and it.id or nil
		if val then
			for bi = 1, 3 do
				if bi ~= self._bot_index then
					local other = managers.blackmarket:henchman_loadout(bi)
					if other and other.skill == val then
						other.skill = nil
					end
				end
			end
		end
		loadout.skill = val
	end

	managers.menu_component:post_event("item_buy")
	self:_refresh_all()
end

function CrewCommanderLoadoutGui:mouse_moved(o, x, y)
	local used, pointer = CrewCommanderLoadoutGui.super.mouse_moved(self, o, x, y)
	if used then
		return true, pointer
	end

	if self._scroll and self._scroll:alive() then
		local su, sp = self._scroll:mouse_moved(o, x, y)
		if su then
			return true, sp
		end
	end

	local hovered_id = nil
	if self._scroll and self._scroll:alive() and self._scroll:panel():inside(x, y) then
		for id, c in pairs(self._cards) do
			if alive(c.panel) and c.panel:inside(x, y) then
				hovered_id = id
				break
			end
		end
	end
	if hovered_id ~= self._hovered_card_id then
		self._hovered_card_id = hovered_id
		if hovered_id then
			managers.menu_component:post_event("highlight")
		end
		for id, c in pairs(self._cards) do
			if alive(c.bg) then
				local is_sel = (id == self._selected_item_id)
				c.bg:set_alpha(is_sel and 0.82 or (id == hovered_id and 0.68 or 0.45))
			end
		end
	end
	if hovered_id then
		return true, "link"
	end

	local shop_hover = alive(self._shop_btn_panel) and self._shop_btn_panel:inside(x, y)
	if shop_hover ~= self._shop_shortcut_hovered then
		self._shop_shortcut_hovered = shop_hover
		if alive(self._shop_btn_bg) then
			self._shop_btn_bg:set_alpha(shop_hover and 0.55 or 0.28)
		end
		if shop_hover then
			managers.menu_component:post_event("highlight")
		end
	end
	if shop_hover then
		return true, "link"
	end

	local act_hover = self._can_equip_selected and alive(self._action_btn_panel) and self._action_btn_panel:inside(x, y)
	if act_hover ~= self._action_hovered then
		self._action_hovered = act_hover
		if alive(self._action_btn_bg) and self._can_equip_selected then
			self._action_btn_bg:set_alpha(act_hover and 0.95 or 0.75)
		end
		if act_hover then
			managers.menu_component:post_event("highlight")
		end
	end
	if act_hover then
		return true, "link"
	end

	return false, "arrow"
end

function CrewCommanderLoadoutGui:mouse_pressed(button, x, y)
	if CrewCommanderLoadoutGui.super.mouse_pressed(self, button, x, y) then
		return true
	end

	if self._scroll and self._scroll:alive() then
		if self._scroll:mouse_pressed(button, x, y) then
			return true
		end
		if self._scroll:panel():inside(x, y) then
			if button == Idstring("mouse wheel down") then
				self._scroll:perform_scroll(32, -1)
				return true
			elseif button == Idstring("mouse wheel up") then
				self._scroll:perform_scroll(32, 1)
				return true
			end
		end
	end

	if button == Idstring("0") then
		if self._scroll and self._scroll:alive() and self._scroll:panel():inside(x, y) then
			for id, c in pairs(self._cards) do
				if alive(c.panel) and c.panel:inside(x, y) then
					if self._selected_item_id ~= id then
						self._selected_item_id = id
						managers.menu_component:post_event("menu_enter")
						self:_rebuild_cards()
						self:_rebuild_detail()
					end
					return true
				end
			end
		end

		if alive(self._shop_btn_panel) and self._shop_btn_panel:inside(x, y) then
			managers.menu_component:post_event("menu_enter")
			CrewDeployables:open_upgrade_shop_menu()
			return true
		end

		if alive(self._action_btn_panel) and self._action_btn_panel:inside(x, y) then
			self:_equip_selected()
			return true
		end
	end

	return false
end

function CrewCommanderLoadoutGui:mouse_released(o, button, x, y)
	if self._scroll and self._scroll:alive() then
		self._scroll:mouse_released(button, x, y)
	end
	return CrewCommanderLoadoutGui.super.mouse_released(self, o, button, x, y)
end

MenuHelper:AddComponent("crew_commander_loadout", CrewCommanderLoadoutGui)
