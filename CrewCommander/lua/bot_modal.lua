CrewCommanderBotModal = CrewCommanderBotModal or {}

function CrewCommanderBotModal:is_open()
	return alive(self._ws)
end

function CrewCommanderBotModal:close()
	if self._mouse_id and managers.mouse_pointer then
		pcall(managers.mouse_pointer.remove_mouse, managers.mouse_pointer, self._mouse_id)
		self._mouse_id = nil
	end
	if alive(self._ws) then
		pcall(function()
			self._ws:disconnect_keyboard()
		end)
		if managers.gui_data then
			pcall(managers.gui_data.destroy_workspace, managers.gui_data, self._ws)
		end
	end
	self._ws = nil
	self._panel = nil
	self._buttons = {}

	local player = managers.player and managers.player:player_unit()
	if alive(player) and player:base() and player:base().controller then
		local ctrl = player:base():controller()
		if ctrl and ctrl.set_enabled then
			ctrl:set_enabled(true)
		end
	end
end

function CrewCommanderBotModal:show(params)
	if self:is_open() then
		self:close()
		return
	end
	if not managers.gui_data or not managers.mouse_pointer then
		return
	end
	if managers.system_menu and managers.system_menu:is_active() then
		return
	end

	params = params or {}
	local cards = params.cards or {}
	local actions = params.actions or {}

	local ws = managers.gui_data:create_fullscreen_workspace()
	if not alive(ws) then
		return
	end
	self._ws = ws
	self._buttons = {}

	local root = ws:panel()
	local panel = root:panel({
		name = "cc_bot_modal_root",
		layer = 2000
	})
	self._panel = panel

	-- Dim background
	panel:rect({
		name = "backdrop",
		color = Color(0.58, 0, 0, 0),
		w = root:w(),
		h = root:h(),
		layer = 0
	})

	local has_footer = false
	for _, c in ipairs(cards) do
		if c.footer_text or c.footer_icon then
			has_footer = true
			break
		end
	end

	local card_count = math.max(1, math.min(#cards, 3))
	local card_w = 232
	local card_h = has_footer and 258 or 236
	local card_gap = 14
	local pad = 22
	local header_h = 56
	local footer_h = (#actions > 0) and 52 or 16
	local box_w = math.max(540, pad * 2 + card_count * card_w + (card_count - 1) * card_gap)
	local box_h = pad + header_h + card_h + footer_h + pad

	local box = panel:panel({
		name = "modal_box",
		w = box_w,
		h = box_h,
		layer = 1
	})
	box:set_center(root:w() * 0.5, root:h() * 0.5)

	box:rect({
		color = Color(0.95, 0.07, 0.09, 0.12),
		w = box_w,
		h = box_h,
		layer = 0
	})
	-- Outer border
	local border_col = Color(0.9, 0.24, 0.66, 0.96)
	box:rect({ color = border_col, x = 0, y = 0, w = box_w, h = 2, layer = 2 })
	box:rect({ color = border_col, x = 0, y = box_h - 2, w = box_w, h = 2, layer = 2 })
	box:rect({ color = border_col, x = 0, y = 0, w = 2, h = box_h, layer = 2 })
	box:rect({ color = border_col, x = box_w - 2, y = 0, w = 2, h = box_h, layer = 2 })

	-- Header
	box:text({
		text = tostring(params.title or "CREW COMMANDER"),
		font = tweak_data.menu.pd2_large_font,
		font_size = 24,
		color = Color(1, 0.95, 0.97, 1),
		x = pad,
		y = 14,
		w = box_w - pad * 2 - 90,
		h = 28,
		layer = 3
	})
	box:text({
		text = "[ESC] Fechar",
		font = tweak_data.menu.pd2_small_font,
		font_size = 14,
		color = Color(0.75, 0.7, 0.78, 0.85),
		align = "right",
		x = box_w - pad - 95,
		y = 18,
		w = 95,
		h = 20,
		layer = 3
	})
	if params.subtitle and params.subtitle ~= "" then
		box:text({
			text = tostring(params.subtitle),
			font = tweak_data.menu.pd2_small_font,
			font_size = 15,
			color = Color(0.9, 0.68, 0.82, 0.95),
			x = pad,
			y = 42,
			w = box_w - pad * 2,
			h = 20,
			layer = 3
		})
	end

	-- Cards row
	local row_w = card_count * card_w + (card_count - 1) * card_gap
	local start_x = (box_w - row_w) * 0.5
	local cards_y = pad + header_h

	for i = 1, card_count do
		local c = cards[i]
		local cx = start_x + (i - 1) * (card_w + card_gap)
		local card = box:panel({
			name = "card_" .. i,
			x = cx,
			y = cards_y,
			w = card_w,
			h = card_h,
			layer = 3
		})

		local enabled = (c.enabled ~= false)
		local is_active = (c.active == true)
		local base_bg = is_active and Color(0.9, 0.09, 0.2, 0.14) or Color(0.9, 0.11, 0.14, 0.19)
		local hover_bg = is_active and Color(0.95, 0.13, 0.3, 0.2) or Color(0.95, 0.17, 0.23, 0.32)
		local base_border = is_active and Color(0.95, 0.35, 0.9, 0.45) or (enabled and Color(0.7, 0.3, 0.48, 0.68) or Color(0.45, 0.35, 0.35, 0.4))

		local bg = card:rect({
			color = base_bg,
			w = card_w,
			h = card_h,
			layer = 0
		})
		local b_top = card:rect({ color = base_border, x = 0, y = 0, w = card_w, h = 2, layer = 4 })
		local b_bot = card:rect({ color = base_border, x = 0, y = card_h - 2, w = card_w, h = 2, layer = 4 })
		local b_left = card:rect({ color = base_border, x = 0, y = 0, w = 2, h = card_h, layer = 4 })
		local b_right = card:rect({ color = base_border, x = card_w - 2, y = 0, w = 2, h = card_h, layer = 4 })

		-- Hotkey badge [1]..[3]
		card:text({
			text = "[" .. tostring(c.hotkey or i) .. "]",
			font = tweak_data.menu.pd2_small_font,
			font_size = 15,
			color = Color(0.9, 0.95, 0.85, 0.35),
			x = 8,
			y = 6,
			w = 32,
			h = 20,
			layer = 5
		})

		-- Character face portrait
		if c.portrait and DB and DB:has(Idstring("texture"), Idstring(c.portrait)) then
			card:bitmap({
				texture = c.portrait,
				w = 108,
				h = 108,
				x = (card_w - 108) * 0.5,
				y = 14,
				alpha = enabled and 1 or 0.45,
				layer = 2
			})
		end

		-- Optional deployable / status icon in top-right
		if c.icon and DB and DB:has(Idstring("texture"), Idstring(c.icon)) then
			card:bitmap({
				texture = c.icon,
				w = 34,
				h = 34,
				x = card_w - 42,
				y = 8,
				alpha = enabled and 0.95 or 0.4,
				layer = 3
			})
		end

		-- Bot name
		card:text({
			text = tostring(c.display_name or ("Bot " .. i)),
			font = tweak_data.menu.pd2_medium_font,
			font_size = 18,
			color = enabled and Color.white or Color(0.6, 0.7, 0.7, 0.7),
			align = "center",
			x = 8,
			y = 128,
			w = card_w - 16,
			h = 24,
			layer = 5
		})

		-- Line 1 (equipment or active status)
		card:text({
			text = tostring(c.line1 or ""),
			font = tweak_data.menu.pd2_small_font,
			font_size = 16,
			color = is_active and Color(1, 0.45, 1, 0.55) or (enabled and Color(1, 0.55, 0.85, 1) or Color(0.8, 0.9, 0.45, 0.45)),
			align = "center",
			wrap = true,
			word_wrap = true,
			x = 8,
			y = 156,
			w = card_w - 16,
			h = 38,
			layer = 5
		})

		-- Line 2 (charges/stock or hint)
		local card_has_footer = (c.footer_text and c.footer_text ~= "") or (c.footer_icon ~= nil)
		card:text({
			text = tostring(c.line2 or ""),
			font = tweak_data.menu.pd2_small_font,
			font_size = 14,
			color = Color(0.85, 0.78, 0.82, 0.88),
			align = "center",
			wrap = true,
			word_wrap = true,
			x = 8,
			y = 196,
			w = card_w - 16,
			h = card_has_footer and 28 or 34,
			layer = 5
		})

		-- Optional footer (e.g. bot utility throwable)
		if card_has_footer then
			card:rect({
				color = Color(0.22, 1, 1, 1),
				x = 10,
				y = 226,
				w = card_w - 20,
				h = 1,
				layer = 4
			})
			local has_ficon = c.footer_icon and DB and DB:has(Idstring("texture"), Idstring(c.footer_icon))
			if has_ficon then
				card:bitmap({
					texture = c.footer_icon,
					w = 22,
					h = 22,
					x = 10,
					y = 231,
					alpha = enabled and 0.95 or 0.45,
					layer = 5
				})
			end
			if c.footer_text and c.footer_text ~= "" then
				card:text({
					text = tostring(c.footer_text),
					font = tweak_data.menu.pd2_small_font,
					font_size = 12,
					color = enabled and Color(0.92, 0.72, 0.9, 1) or Color(0.6, 0.65, 0.65, 0.65),
					align = has_ficon and "left" or "center",
					vertical = "center",
					x = has_ficon and 36 or 8,
					y = 231,
					w = has_ficon and (card_w - 44) or (card_w - 16),
					h = 22,
					layer = 5
				})
			end
		end

		if enabled and c.on_click then
			table.insert(self._buttons, {
				panel = card,
				bg = bg,
				borders = { b_top, b_bot, b_left, b_right },
				base_bg = base_bg,
				hover_bg = hover_bg,
				base_border = base_border,
				hover_border = Color(1, 1, 0.85, 0.35),
				hotkey = tostring(c.hotkey or i),
				callback = c.on_click
			})
		end
	end

	-- Bottom action buttons
	if #actions > 0 then
		local btn_w = 168
		local btn_h = 34
		local btn_gap = 12
		local total_w = #actions * btn_w + (#actions - 1) * btn_gap
		local bx = (box_w - total_w) * 0.5
		local by = box_h - pad - btn_h

		for _, act in ipairs(actions) do
			local bpanel = box:panel({
				x = bx,
				y = by,
				w = btn_w,
				h = btn_h,
				layer = 3
			})
			local is_danger = act.style == "danger"
			local is_primary = act.style == "primary"
			local base_bg = is_danger and Color(0.9, 0.32, 0.1, 0.1) or (is_primary and Color(0.9, 0.1, 0.28, 0.2) or Color(0.9, 0.14, 0.17, 0.22))
			local hover_bg = is_danger and Color(0.95, 0.48, 0.14, 0.14) or (is_primary and Color(0.95, 0.15, 0.42, 0.3) or Color(0.95, 0.22, 0.28, 0.36))
			local base_border = is_danger and Color(0.9, 0.9, 0.35, 0.35) or (is_primary and Color(0.9, 0.35, 0.9, 0.5) or Color(0.75, 0.45, 0.55, 0.7))

			local bg = bpanel:rect({ color = base_bg, w = btn_w, h = btn_h, layer = 0 })
			local b_top = bpanel:rect({ color = base_border, x = 0, y = 0, w = btn_w, h = 1, layer = 4 })
			local b_bot = bpanel:rect({ color = base_border, x = 0, y = btn_h - 1, w = btn_w, h = 1, layer = 4 })
			local b_left = bpanel:rect({ color = base_border, x = 0, y = 0, w = 1, h = btn_h, layer = 4 })
			local b_right = bpanel:rect({ color = base_border, x = btn_w - 1, y = 0, w = 1, h = btn_h, layer = 4 })

			bpanel:text({
				text = tostring(act.text or ""),
				font = tweak_data.menu.pd2_small_font,
				font_size = 15,
				color = Color.white,
				align = "center",
				vertical = "center",
				w = btn_w,
				h = btn_h,
				layer = 5
			})

			table.insert(self._buttons, {
				panel = bpanel,
				bg = bg,
				borders = { b_top, b_bot, b_left, b_right },
				base_bg = base_bg,
				hover_bg = hover_bg,
				base_border = base_border,
				hover_border = Color.white,
				hotkey = act.hotkey,
				callback = act.callback
			})
			bx = bx + btn_w + btn_gap
		end
	end

	-- Disable player controller while modal is open
	local player = managers.player and managers.player:player_unit()
	if alive(player) and player:base() and player:base().controller then
		local ctrl = player:base():controller()
		if ctrl and ctrl.set_enabled then
			ctrl:set_enabled(false)
		end
	end

	-- Mouse pointer
	self._mouse_id = managers.mouse_pointer:get_id()
	managers.mouse_pointer:use_mouse({
		id = self._mouse_id,
		mouse_move = callback(self, self, "_on_mouse_move"),
		mouse_press = callback(self, self, "_on_mouse_press"),
		mouse_release = function() end
	})

	-- Keyboard (ESC + hotkeys)
	ws:connect_keyboard(Input:keyboard())
	panel:key_press(callback(self, self, "_on_key_press"))
end

function CrewCommanderBotModal:_on_mouse_move(o, x, y)
	if not alive(self._panel) then
		return
	end
	for _, btn in ipairs(self._buttons or {}) do
		if alive(btn.panel) then
			local inside = btn.panel:inside(x, y)
			btn.bg:set_color(inside and btn.hover_bg or btn.base_bg)
			local bcol = inside and btn.hover_border or btn.base_border
			for _, b in ipairs(btn.borders) do
				b:set_color(bcol)
			end
		end
	end
end

function CrewCommanderBotModal:_on_mouse_press(o, button, x, y)
	if not alive(self._panel) then
		return
	end
	if button == Idstring("1") then
		self:close()
		return
	end
	if button ~= Idstring("0") then
		return
	end
	for _, btn in ipairs(self._buttons or {}) do
		if alive(btn.panel) and btn.panel:inside(x, y) then
			local cb = btn.callback
			self:close()
			if cb then
				cb()
			end
			return
		end
	end
end

function CrewCommanderBotModal:_on_key_press(o, key)
	if not alive(self._panel) then
		return
	end
	if key == Idstring("esc") then
		self:close()
		return
	end
	for _, btn in ipairs(self._buttons or {}) do
		if btn.hotkey and key == Idstring(btn.hotkey) then
			local cb = btn.callback
			self:close()
			if cb then
				cb()
			end
			return
		end
	end
end
