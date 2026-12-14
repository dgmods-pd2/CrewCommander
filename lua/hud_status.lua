CrewCommanderHudStatus = CrewCommanderHudStatus or {}

function CrewCommanderHudStatus:destroy()
	if alive(self._ws) and managers.gui_data then
		pcall(managers.gui_data.destroy_workspace, managers.gui_data, self._ws)
	end
	self._ws = nil
	self._panel = nil
	self._last_key = nil
	self._next_t = 0
end

function CrewCommanderHudStatus:_collect_parts()
	local parts = {}

	if _G.Keepers and Keepers.settings and Keepers.settings.hostage_control_mode then
		local is_aggr = (Keepers.settings.hostage_control_style or 1) == 2
		table.insert(parts, {
			text = is_aggr and "Refens: Agressivo" or "Refens: Stealth Seguro",
			color = is_aggr and Color(1, 1, 0.58, 0.35) or Color(1, 0.45, 0.92, 1)
		})
	end

	if CrewDeployables and CrewDeployables.bag_collectors and next(CrewDeployables.bag_collectors) ~= nil then
		local bots = CrewDeployables:get_bot_list()
		local active_labels = {}
		local bot_count = math.min(#bots, 3)
		for idx = 1, bot_count do
			local bot = bots[idx]
			if alive(bot) and CrewDeployables.bag_collectors[bot:key()] ~= nil then
				table.insert(active_labels, "Bot " .. idx)
			end
		end
		if #active_labels > 0 then
			local bags_text = (bot_count > 0 and #active_labels == bot_count) and "Bags: Todos" or ("Bags: " .. table.concat(active_labels, ", "))
			table.insert(parts, {
				text = bags_text,
				color = Color(1, 0.45, 1, 0.55)
			})
		end
	end

	return parts
end

function CrewCommanderHudStatus:update(t)
	t = t or (TimerManager and TimerManager:game():time()) or 0
	if t < (self._next_t or 0) then
		return
	end
	self._next_t = t + 0.5

	if not managers.gui_data then
		return
	end

	local parts = self:_collect_parts()
	if #parts == 0 then
		if alive(self._panel) then
			self._panel:set_visible(false)
		end
		self._last_key = ""
		return
	end

	local key_buf = {}
	for _, p in ipairs(parts) do
		table.insert(key_buf, p.text)
	end
	local key = table.concat(key_buf, "|")

	if key == self._last_key and alive(self._panel) then
		self._panel:set_visible(true)
		return
	end
	self._last_key = key

	if not alive(self._ws) then
		self._ws = managers.gui_data:create_fullscreen_workspace()
		if not alive(self._ws) then
			return
		end
	end

	local root = self._ws:panel()
	if alive(self._panel) then
		root:remove(self._panel)
		self._panel = nil
	end

	local pill_h = 24
	local pad_x = 10
	local pill = root:panel({
		name = "cc_hud_status_pill",
		x = 16,
		y = root:h() - pill_h - 14,
		w = 400,
		h = pill_h,
		layer = 50
	})
	self._panel = pill

	local font = tweak_data.menu.pd2_small_font
	local font_size = 13
	local cursor_x = pad_x

	for i, p in ipairs(parts) do
		if i > 1 then
			local sep = pill:text({
				text = " | ",
				font = font,
				font_size = font_size,
				color = Color(0.55, 0.7, 0.75, 0.85),
				x = cursor_x,
				y = 0,
				h = pill_h,
				vertical = "center",
				layer = 2
			})
			local _, _, sw = sep:text_rect()
			sep:set_w(sw)
			cursor_x = cursor_x + sw
		end

		local lbl = pill:text({
			text = p.text,
			font = font,
			font_size = font_size,
			color = p.color,
			x = cursor_x,
			y = 0,
			h = pill_h,
			vertical = "center",
			layer = 2
		})
		local _, _, lw = lbl:text_rect()
		lbl:set_w(lw)
		cursor_x = cursor_x + lw
	end

	local pill_w = cursor_x + pad_x
	pill:set_w(pill_w)

	pill:rect({
		color = Color(0.72, 0.06, 0.08, 0.12),
		w = pill_w,
		h = pill_h,
		layer = 0
	})
	local border_col = Color(0.55, 0.24, 0.66, 0.96)
	pill:rect({ color = border_col, x = 0, y = 0, w = pill_w, h = 1, layer = 1 })
	pill:rect({ color = border_col, x = 0, y = pill_h - 1, w = pill_w, h = 1, layer = 1 })
	pill:rect({ color = border_col, x = 0, y = 0, w = 1, h = pill_h, layer = 1 })
	pill:rect({ color = border_col, x = pill_w - 1, y = 0, w = 1, h = pill_h, layer = 1 })
end
