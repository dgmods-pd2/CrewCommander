if not CrewDeployables then
	dofile(ModPath .. "lua/core.lua")
end

CrewCommanderShopGui = CrewCommanderShopGui or blt_class(BLTCustomComponent)
CrewCommanderShopGui.no_back_button = true

local PADDING = 10
local small_font = tweak_data.menu.pd2_small_font
local small_font_size = tweak_data.menu.pd2_small_font_size or 18
local medium_font = tweak_data.menu.pd2_medium_font
local medium_font_size = tweak_data.menu.pd2_medium_font_size or 24
local large_font_size = tweak_data.menu.pd2_large_font_size or 36

local ORDERED_ITEMS = {
	"doctor_bag",
	"ammo_bag",
	"grenade_crate",
	"first_aid_kit",
	"sentry_gun",
	"sentry_gun_silent",
	"trip_mine",
	"ecm_jammer",
	"bodybags_bag",
	"armor_kit",
	"spy_camera"
}

local ICON_MAP = {
	doctor_bag = "guis/textures/pd2/blackmarket/icons/deployables/doctor_bag",
	ammo_bag = "guis/textures/pd2/blackmarket/icons/deployables/ammo_bag",
	grenade_crate = "guis/dlcs/dlc1/textures/pd2/blackmarket/icons/deployables/grenade_crate",
	first_aid_kit = "guis/textures/pd2/blackmarket/icons/deployables/first_aid_kit",
	sentry_gun = "guis/textures/pd2/blackmarket/icons/deployables/sentry_gun",
	sentry_gun_silent = "guis/textures/pd2/blackmarket/icons/deployables/sentry_gun_silent",
	trip_mine = "guis/textures/pd2/blackmarket/icons/deployables/trip_mine",
	ecm_jammer = "guis/textures/pd2/blackmarket/icons/deployables/ecm_jammer",
	bodybags_bag = "guis/textures/pd2/blackmarket/icons/deployables/bodybags_bag",
	armor_kit = "guis/textures/pd2/blackmarket/icons/deployables/armor_kit",
	spy_camera = "guis/dlcs/esp/textures/pd2/blackmarket/icons/deployables/spy_camera"
}

local function format_cash(amount)
	amount = math.floor(tonumber(amount) or 0)
	if managers.experience and managers.experience.cash_string then
		return managers.experience:cash_string(amount)
	end
	return "$" .. tostring(amount)
end

function CrewCommanderShopGui:setup()
	self:make_background()
	self:make_title("CREW COMMANDER — LOJA DE EVOLUCOES")

	self._selected_id = self._data.selected_id or ORDERED_ITEMS[1]
	self._cards = {}
	self._hovered_card_id = nil
	self._buy_hovered = false
	self._restock_hovered = false
	self._restock_all_hovered = false

	local accent = tweak_data.screen_colors.resource or Color(1, 0.35, 0.8, 1)
	local text_col = tweak_data.screen_colors.text or Color.white

	self._wallet_text = self._panel:text({
		name = "dg_shop_wallet",
		text = "",
		font = medium_font,
		font_size = math.max(16, math.floor(medium_font_size * 0.85)),
		color = Color(1, 0.45, 0.9, 0.45),
		align = "right",
		layer = 10
	})

	-- Restock All button in header
	local ra_panel = self._panel:panel({
		name = "dg_shop_restock_all_btn",
		w = 280,
		h = 28,
		y = 10,
		layer = 10
	})
	self._restock_all_bg = ra_panel:rect({
		color = accent:with_alpha(0.28),
		layer = 0
	})
	self._restock_all_border = ra_panel:polyline({
		color = accent,
		line_width = 1,
		closed = true,
		points = {
			Vector3(0, 0, 0),
			Vector3(280, 0, 0),
			Vector3(280, 28, 0),
			Vector3(0, 28, 0)
		},
		layer = 2
	})
	self._restock_all_text = ra_panel:text({
		text = "REABASTECER TUDO",
		w = 280,
		h = 28,
		align = "center",
		vertical = "center",
		font = small_font,
		font_size = math.max(12, math.floor(small_font_size * 0.8)),
		color = Color.white,
		layer = 3
	})
	self._restock_all_panel = ra_panel

	self:_refresh_wallet()

	local body_top = large_font_size + 14
	local body_h = self._panel:h() - body_top - 48
	local left_w = math.floor(self._panel:w() * 0.56)
	local right_x = left_w + 14
	local right_w = self._panel:w() - right_x

	-- Left: Scrollable catalog
	local list_frame = self._panel:panel({
		name = "dg_shop_list_frame",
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

	self._scroll = ScrollablePanel:new(list_frame, "dg_shop_scroll", {
		x = 2,
		y = 2,
		w = left_w - 4,
		h = body_h - 4,
		padding = 8,
		scroll_speed = 32,
		layer = 5
	})

	-- Right: Detail & Purchase panel
	self._detail_panel = self._panel:panel({
		name = "dg_shop_detail_panel",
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
		name = "dg_shop_detail_content",
		x = 14,
		y = 14,
		w = right_w - 28,
		h = body_h - 28,
		layer = 5
	})

	self:_rebuild_cards()
	self:_rebuild_detail()
end

function CrewCommanderShopGui:_refresh_wallet()
	if not alive(self._wallet_text) then
		return
	end
	local cash = managers.money and managers.money:total() or 0
	self._wallet_text:set_text("SPENDING CASH: " .. format_cash(cash))
	self:make_fine_text(self._wallet_text)
	self._wallet_text:set_right(self._panel:w())
	self._wallet_text:set_top(12)

	if alive(self._restock_all_panel) and CrewDeployables and CrewDeployables.get_total_restock_cost then
		local total_cost, missing_items = CrewDeployables:get_total_restock_cost()
		self._can_restock_all = (missing_items > 0 and cash >= total_cost)
		if missing_items > 0 then
			self._restock_all_panel:set_visible(true)
			self._restock_all_panel:set_right(self._wallet_text:left() - 16)
			self._restock_all_text:set_text("REABASTECER TUDO (" .. format_cash(total_cost) .. ")")
			self._restock_all_text:set_color(self._can_restock_all and Color.white or (tweak_data.screen_colors.important_1 or Color(1, 0.9, 0.35, 0.35)))
			self._restock_all_bg:set_alpha(self._can_restock_all and 0.35 or 0.15)
		else
			self._restock_all_panel:set_visible(false)
		end
	end
end

function CrewCommanderShopGui:_rebuild_cards()
	if not self._scroll or not self._scroll:alive() then
		return
	end

	local canvas = self._scroll:canvas()
	canvas:clear()
	self._cards = {}

	local accent = tweak_data.screen_colors.resource or Color(1, 0.35, 0.8, 1)
	local text_col = tweak_data.screen_colors.text or Color.white
	local cw = self._scroll:canvas_scroll_width() - 4
	local card_h = 64
	local gap = 6
	local cur_y = 2

	for _, id in ipairs(ORDERED_ITEMS) do
		local def = CrewDeployables and CrewDeployables.UPGRADE_DEFS and CrewDeployables.UPGRADE_DEFS[id]
		if def then
			local lvl = CrewDeployables:get_upgrade_level(id)
			local st = CrewDeployables:get_deploy_stats(id)
			local next_info = def.levels[lvl + 1]
			local is_sel = (id == self._selected_id)

			local card = canvas:panel({
				name = "card_" .. id,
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
			local bar = card:rect({
				x = 0,
				y = 0,
				w = 4,
				h = card_h,
				color = is_sel and accent or text_col:with_alpha(0.18),
				layer = 2
			})
			local border = card:polyline({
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

			-- Icon
			local tex = ICON_MAP[id]
			local text_x = 14
			if tex and DB:has(Idstring("texture"), tex) then
				local icon = card:bitmap({
					texture = tex,
					x = 12,
					y = 8,
					w = 48,
					h = 48,
					layer = 2
				})
				text_x = icon:right() + 12
			end

			local title = card:text({
				text = utf8.to_upper(def.name),
				x = text_x,
				y = 8,
				w = cw - text_x - 130,
				h = 24,
				font = medium_font,
				font_size = math.max(15, math.floor(medium_font_size * 0.78)),
				color = is_sel and accent or text_col,
				layer = 3
			})

			local stock = CrewDeployables.get_stock and CrewDeployables:get_stock(id) or 20
			local max_stock = CrewDeployables.MAX_STOCK or 20
			local stock_col = stock >= math.floor(max_stock * 0.6) and Color(1, 0.45, 0.9, 0.45)
				or (stock >= math.floor(max_stock * 0.2) and Color(1, 0.95, 0.75, 0.28)
				or (tweak_data.screen_colors.important_1 or Color(1, 0.95, 0.35, 0.35)))

			local sub = card:text({
				text = string.format("NV.%d/3  •  CARGAS: x%d  •  ESTOQUE: %d/%d", lvl, st.charges or 1, stock, max_stock),
				x = text_x,
				y = 34,
				w = cw - text_x - 130,
				h = 20,
				font = small_font,
				font_size = math.max(12, math.floor(small_font_size * 0.80)),
				color = stock == 0 and stock_col or text_col:with_alpha(0.78),
				layer = 3
			})

			-- Level pips + price on right
			local price_str = next_info and format_cash(next_info.cost) or "MAXIMO"
			local price_col = next_info and Color(1, 0.45, 0.9, 0.45) or Color(1, 1, 0.82, 0.25)
			if next_info and managers.money and managers.money:total() < next_info.cost then
				price_col = tweak_data.screen_colors.important_1 or Color(1, 0.95, 0.35, 0.35)
			end

			card:text({
				text = price_str,
				x = cw - 126,
				y = 10,
				w = 116,
				h = 22,
				align = "right",
				font = small_font,
				font_size = math.max(13, math.floor(small_font_size * 0.85)),
				color = price_col,
				layer = 3
			})

			-- 3 visual level pips
			local pip_w = 16
			local pip_gap = 4
			local pip_start_x = cw - 10 - (pip_w * 3 + pip_gap * 2)
			for p = 1, 3 do
				card:rect({
					x = pip_start_x + (p - 1) * (pip_w + pip_gap),
					y = 40,
					w = pip_w,
					h = 6,
					color = (p <= lvl) and accent or text_col:with_alpha(0.2),
					layer = 3
				})
			end

			self._cards[id] = {
				panel = card,
				bg = bg,
				bar = bar,
				border = border,
				title = title
			}

			cur_y = cur_y + card_h + gap
		end
	end

	self._scroll:update_canvas_size()
end

function CrewCommanderShopGui:_rebuild_detail()
	if not alive(self._detail_content) then
		return
	end

	self._detail_content:clear()
	self._buy_btn_panel = nil
	self._buy_btn_bg = nil
	self._buy_btn_text = nil
	self._can_buy_selected = false
	self._restock_btn_panel = nil
	self._restock_btn_bg = nil
	self._can_restock_selected = false

	local id = self._selected_id
	local def = CrewDeployables and CrewDeployables.UPGRADE_DEFS and CrewDeployables.UPGRADE_DEFS[id]
	if not def then
		return
	end

	local accent = tweak_data.screen_colors.resource or Color(1, 0.35, 0.8, 1)
	local text_col = tweak_data.screen_colors.text or Color.white
	local w = self._detail_content:w()
	local lvl = CrewDeployables:get_upgrade_level(id)
	local st = CrewDeployables:get_deploy_stats(id)
	local next_lvl = lvl + 1
	local next_info = def.levels[next_lvl]
	local cash = managers.money and managers.money:total() or 0

	local cur_y = 0

	-- Header icon + title
	local tex = ICON_MAP[id]
	local title_x = 0
	if tex and DB:has(Idstring("texture"), tex) then
		local icon = self._detail_content:bitmap({
			texture = tex,
			x = 0,
			y = 0,
			w = 64,
			h = 64,
			layer = 2
		})
		title_x = icon:right() + 12
	end

	local title = self._detail_content:text({
		text = utf8.to_upper(def.name),
		x = title_x,
		y = 4,
		w = w - title_x,
		h = 30,
		font = medium_font,
		font_size = medium_font_size,
		color = accent,
		layer = 3
	})

	local stock = CrewDeployables.get_stock and CrewDeployables:get_stock(id) or 10
	local max_stock = CrewDeployables.MAX_STOCK or 20
	local restock_cost, missing_stock = CrewDeployables:get_restock_full_cost(id)
	local unit_cost = CrewDeployables:get_restock_unit_cost(id)

	self._detail_content:text({
		text = string.format("NIVEL: %d/3  |  CARGAS/BOT: x%d  |  ESTOQUE: %d/%d", lvl, st.charges or 1, stock, max_stock),
		x = title_x,
		y = 36,
		w = w - title_x,
		h = 22,
		font = small_font,
		font_size = math.max(12, math.floor(small_font_size * 0.80)),
		color = text_col,
		layer = 3
	})

	cur_y = 74
	self._detail_content:rect({
		x = 0,
		y = cur_y,
		w = w,
		h = 1,
		color = text_col:with_alpha(0.22),
		layer = 2
	})
	cur_y = cur_y + 12

	self._detail_content:text({
		text = "NIVEIS DE EVOLUCAO:",
		x = 0,
		y = cur_y,
		w = w,
		h = 20,
		font = small_font,
		font_size = math.max(13, math.floor(small_font_size * 0.82)),
		color = accent,
		layer = 3
	})
	cur_y = cur_y + 24

	for tier = 1, 3 do
		local info = def.levels[tier]
		if info then
			local is_current = (tier == lvl)
			local is_unlocked = (tier <= lvl)
			local is_next = (tier == next_lvl)

			local status_str, status_col
			if is_current then
				status_str = "[ATIVO]"
				status_col = Color(1, 0.45, 0.9, 0.45)
			elseif is_unlocked then
				status_str = "[DESBLOQUEADO]"
				status_col = text_col:with_alpha(0.65)
			elseif is_next then
				status_str = "[PROXIMO: " .. format_cash(info.cost) .. "]"
				status_col = accent
			else
				status_str = "[BLOQUEADO: " .. format_cash(info.cost) .. "]"
				status_col = text_col:with_alpha(0.42)
			end

			local box = self._detail_content:panel({
				x = 0,
				y = cur_y,
				w = w,
				h = 58,
				layer = 2
			})
			box:rect({
				color = Color.black:with_alpha(is_current and 0.65 or is_next and 0.55 or 0.35),
				layer = 0
			})
			box:rect({
				x = 0,
				y = 0,
				w = 3,
				h = 58,
				color = status_col,
				layer = 1
			})

			box:text({
				text = string.format("NIVEL %d  %s", tier, status_str),
				x = 10,
				y = 6,
				w = w - 20,
				h = 18,
				font = small_font,
				font_size = math.max(12, math.floor(small_font_size * 0.78)),
				color = status_col,
				layer = 2
			})
			box:text({
				text = info.desc or "",
				x = 10,
				y = 26,
				w = w - 20,
				h = 28,
				font = small_font,
				font_size = math.max(12, math.floor(small_font_size * 0.78)),
				color = is_unlocked and text_col or text_col:with_alpha(0.82),
				wrap = true,
				word_wrap = true,
				layer = 2
			})

			cur_y = cur_y + 62
		end
	end

	-- Stock & Restock button above Upgrade button
	local restock_h = 40
	local restock_y = self._detail_content:h() - 98
	local r_panel = self._detail_content:panel({
		name = "dg_shop_restock_btn",
		x = 0,
		y = restock_y,
		w = w,
		h = restock_h,
		layer = 6
	})

	local r_label, r_col
	if missing_stock <= 0 then
		self._can_restock_selected = false
		r_label = string.format("ESTOQUE COMPLETO  (%s/UN)", format_cash(unit_cost))
		r_col = Color(1, 0.45, 0.9, 0.45)
	elseif cash < restock_cost then
		self._can_restock_selected = false
		r_label = string.format("REPOR +%d UNIDADES — %s (SEM CASH)", missing_stock, format_cash(restock_cost))
		r_col = tweak_data.screen_colors.important_1 or Color(1, 0.9, 0.35, 0.35)
	else
		self._can_restock_selected = true
		r_label = string.format("COMPRAR +%d UNIDADES DE ESTOQUE — %s", missing_stock, format_cash(restock_cost))
		r_col = accent
	end

	local r_bg = r_panel:rect({
		color = r_col:with_alpha(self._can_restock_selected and 0.42 or 0.16),
		layer = 0
	})
	r_panel:polyline({
		color = r_col,
		line_width = 1,
		closed = true,
		points = {
			Vector3(0, 0, 0),
			Vector3(w, 0, 0),
			Vector3(w, restock_h, 0),
			Vector3(0, restock_h, 0)
		},
		layer = 2
	})
	r_panel:text({
		text = r_label,
		x = 8,
		y = 0,
		w = w - 16,
		h = restock_h,
		align = "center",
		vertical = "center",
		font = small_font,
		font_size = math.max(12, math.floor(small_font_size * 0.80)),
		color = self._can_restock_selected and Color.white or r_col,
		layer = 3
	})
	self._restock_btn_panel = r_panel
	self._restock_btn_bg = r_bg

	-- Buy button pinned to bottom of detail content
	local btn_h = 46
	local btn_y = self._detail_content:h() - btn_h
	local btn_panel = self._detail_content:panel({
		name = "dg_shop_buy_btn",
		x = 0,
		y = btn_y,
		w = w,
		h = btn_h,
		layer = 6
	})

	local btn_label, btn_color
	if not next_info then
		self._can_buy_selected = false
		btn_label = "NIVEL MAXIMO ATINGIDO"
		btn_color = Color(1, 0.75, 0.65, 0.25)
	elseif cash < next_info.cost then
		self._can_buy_selected = false
		btn_label = "DINHEIRO INSUFICIENTE (" .. format_cash(next_info.cost) .. ")"
		btn_color = tweak_data.screen_colors.important_1 or Color(1, 0.85, 0.28, 0.28)
	else
		self._can_buy_selected = true
		btn_label = string.format("EVOLUIR PARA NIVEL %d  —  %s", next_lvl, format_cash(next_info.cost))
		btn_color = Color(1, 0.22, 0.78, 0.42)
	end

	local btn_bg = btn_panel:rect({
		color = btn_color:with_alpha(self._can_buy_selected and 0.72 or 0.28),
		layer = 0
	})
	btn_panel:polyline({
		color = btn_color,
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
	local btn_text = btn_panel:text({
		text = btn_label,
		x = 8,
		y = 0,
		w = w - 16,
		h = btn_h,
		align = "center",
		vertical = "center",
		font = medium_font,
		font_size = math.max(15, math.floor(medium_font_size * 0.76)),
		color = self._can_buy_selected and Color.white or btn_color,
		layer = 3
	})

	self._buy_btn_panel = btn_panel
	self._buy_btn_bg = btn_bg
	self._buy_btn_text = btn_text
end

function CrewCommanderShopGui:_purchase_selected()
	if not self._can_buy_selected then
		managers.menu_component:post_event("menu_error")
		return
	end

	local id = self._selected_id
	local def = CrewDeployables and CrewDeployables.UPGRADE_DEFS and CrewDeployables.UPGRADE_DEFS[id]
	if not def then
		return
	end

	local cur_lvl = CrewDeployables:get_upgrade_level(id)
	local next_lvl = cur_lvl + 1
	local next_info = def.levels[next_lvl]
	if not next_info then
		return
	end

	local cash = managers.money and managers.money:total() or 0
	if cash < next_info.cost then
		managers.menu_component:post_event("menu_error")
		return
	end

	managers.money:deduct_from_spending(next_info.cost)
	CrewDeployables.settings.upgrades[id] = next_lvl
	CrewDeployables:save_settings()
	CrewDeployables:reset_charges()

	managers.menu_component:post_event("item_buy")
	self:_refresh_wallet()
	self:_rebuild_cards()
	self:_rebuild_detail()
end

function CrewCommanderShopGui:_restock_selected()
	if not self._can_restock_selected then
		managers.menu_component:post_event("menu_error")
		return
	end
	local ok = CrewDeployables:restock_item(self._selected_id)
	if ok then
		managers.menu_component:post_event("item_buy")
		self:_refresh_wallet()
		self:_rebuild_cards()
		self:_rebuild_detail()
	else
		managers.menu_component:post_event("menu_error")
	end
end

function CrewCommanderShopGui:_restock_all()
	if not self._can_restock_all then
		managers.menu_component:post_event("menu_error")
		return
	end
	local ok = CrewDeployables:restock_all()
	if ok then
		managers.menu_component:post_event("item_buy")
		self:_refresh_wallet()
		self:_rebuild_cards()
		self:_rebuild_detail()
	else
		managers.menu_component:post_event("menu_error")
	end
end

function CrewCommanderShopGui:mouse_moved(o, x, y)
	local used, pointer = CrewCommanderShopGui.super.mouse_moved(self, o, x, y)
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
				local is_sel = (id == self._selected_id)
				c.bg:set_alpha(is_sel and 0.82 or (id == hovered_id and 0.68 or 0.45))
			end
		end
	end

	if hovered_id then
		return true, "link"
	end

	local ra_hover = self._can_restock_all and alive(self._restock_all_panel) and self._restock_all_panel:visible() and self._restock_all_panel:inside(x, y)
	if ra_hover ~= self._restock_all_hovered then
		self._restock_all_hovered = ra_hover
		if alive(self._restock_all_bg) and self._can_restock_all then
			self._restock_all_bg:set_alpha(ra_hover and 0.65 or 0.35)
		end
		if ra_hover then
			managers.menu_component:post_event("highlight")
		end
	end
	if ra_hover then
		return true, "link"
	end

	local r_hover = self._can_restock_selected and alive(self._restock_btn_panel) and self._restock_btn_panel:inside(x, y)
	if r_hover ~= self._restock_hovered then
		self._restock_hovered = r_hover
		if alive(self._restock_btn_bg) and self._can_restock_selected then
			self._restock_btn_bg:set_alpha(r_hover and 0.72 or 0.42)
		end
		if r_hover then
			managers.menu_component:post_event("highlight")
		end
	end
	if r_hover then
		return true, "link"
	end

	local buy_hover = self._can_buy_selected and alive(self._buy_btn_panel) and self._buy_btn_panel:inside(x, y)
	if buy_hover ~= self._buy_hovered then
		self._buy_hovered = buy_hover
		if alive(self._buy_btn_bg) and self._can_buy_selected then
			self._buy_btn_bg:set_alpha(buy_hover and 0.95 or 0.72)
		end
		if buy_hover then
			managers.menu_component:post_event("highlight")
		end
	end

	if buy_hover then
		return true, "link"
	end

	return false, "arrow"
end

function CrewCommanderShopGui:mouse_pressed(button, x, y)
	if CrewCommanderShopGui.super.mouse_pressed(self, button, x, y) then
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
					if self._selected_id ~= id then
						self._selected_id = id
						managers.menu_component:post_event("menu_enter")
						self:_rebuild_cards()
						self:_rebuild_detail()
					end
					return true
				end
			end
		end

		if alive(self._restock_all_panel) and self._restock_all_panel:visible() and self._restock_all_panel:inside(x, y) then
			self:_restock_all()
			return true
		end

		if alive(self._restock_btn_panel) and self._restock_btn_panel:inside(x, y) then
			self:_restock_selected()
			return true
		end

		if alive(self._buy_btn_panel) and self._buy_btn_panel:inside(x, y) then
			self:_purchase_selected()
			return true
		end
	end

	return false
end

function CrewCommanderShopGui:mouse_released(o, button, x, y)
	if self._scroll and self._scroll:alive() then
		self._scroll:mouse_released(button, x, y)
	end
	return CrewCommanderShopGui.super.mouse_released(self, o, button, x, y)
end

MenuHelper:AddComponent("crew_commander_shop", CrewCommanderShopGui)
