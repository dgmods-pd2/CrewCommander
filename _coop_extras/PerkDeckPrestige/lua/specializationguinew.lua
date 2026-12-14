if not _G.PerkDeckPrestige then
	dofile(ModPath .. "lua/prestige_core.lua")
end

local P = _G.PerkDeckPrestige

local LEVEL_STYLES = {
	[2] = {
		label = "II",
		title = "Prestígio II (Vermelho)",
		bg_color = Color(1.0, 0.96, 0.78, 0.78),
		icon_tint = Color(1.0, 0.85, 0.15, 0.18),
		glow_strong = Color(0.50, 1.0, 0.12, 0.16),
		glow_soft = Color(0.0, 1.0, 0.12, 0.16),
		aura_color = Color(0.75, 1.0, 0.14, 0.18),
		border_color = Color(0.95, 1.0, 0.22, 0.24),
		pill_bg = Color(0.88, 0.45, 0.04, 0.06),
		text_color = Color(1.0, 1.0, 0.35, 0.35)
	},
	[3] = {
		label = "III",
		title = "Prestígio III (Roxo)",
		bg_color = Color(1.0, 0.90, 0.80, 1.0),
		icon_tint = Color(1.0, 0.62, 0.18, 0.95),
		glow_strong = Color(0.55, 0.70, 0.18, 1.0),
		glow_soft = Color(0.0, 0.70, 0.18, 1.0),
		aura_color = Color(0.80, 0.68, 0.20, 1.0),
		border_color = Color(0.95, 0.78, 0.32, 1.0),
		pill_bg = Color(0.90, 0.24, 0.06, 0.42),
		text_color = Color(1.0, 0.84, 0.48, 1.0)
	}
}

local function _add_sleek_border(panel, w, h, color)
	panel:rect({ name = "b_top", x = 0, y = 0, w = w, h = 2, color = color, blend_mode = "add", layer = 7 })
	panel:rect({ name = "b_bot", x = 0, y = h - 2, w = w, h = 2, color = color, blend_mode = "add", layer = 7 })
	panel:rect({ name = "b_left", x = 0, y = 0, w = 2, h = h, color = color, blend_mode = "add", layer = 7 })
	panel:rect({ name = "b_right", x = w - 2, y = 0, w = 2, h = h, color = color, blend_mode = "add", layer = 7 })
end

local function _scale_macro_string(str, mult)
	if type(str) ~= "string" or mult <= 1.0 then
		return str
	end
	return (str:gsub("(%d+%.?%d*)", function(num_str)
		local n = tonumber(num_str)
		if not n then
			return num_str
		end
		local scaled = n * mult
		if math.abs(scaled - math.round(scaled)) < 0.001 then
			return tostring(math.round(scaled))
		end
		return string.format("%.1f", scaled)
	end))
end

if SpecializationListItem and not P._hooked_spec_item then
	P._hooked_spec_item = true

	Hooks:PostHook(SpecializationListItem, "setup", "PerkDeckPrestige_ItemSetup", function(self)
		if not self._card_panels or not self.specialization_id then
			return
		end

		local spec_id = self.specialization_id
		for index, card_panel in pairs(self._card_panels) do
			if alive(card_panel) then
				local old_overlay = card_panel:child("prestige_overlay")
				if alive(old_overlay) then
					card_panel:remove(old_overlay)
				end
				local old_aura = self._center_side and self._center_side:child("prestige_aura_" .. tostring(index))
				if alive(old_aura) then
					self._center_side:remove(old_aura)
				end

				local lv = P:get_card_level(spec_id, index)
				local style = LEVEL_STYLES[lv]
				if style then
					if alive(self._center_side) then
						local aura = self._center_side:bitmap({
							name = "prestige_aura_" .. tostring(index),
							texture = "guis/textures/pd2/crimenet_marker_glow",
							color = style.aura_color,
							blend_mode = "add",
							layer = 1,
							w = card_panel:w() * 1.45,
							h = card_panel:h() * 1.35
						})
						aura:set_center(card_panel:center_x(), card_panel:center_y())
					end

					local overlay = card_panel:panel({
						name = "prestige_overlay",
						w = card_panel:w(),
						h = card_panel:h(),
						layer = 7
					})

					-- Soft top & bottom rim glow, keeping the center crisp
					overlay:gradient({
						name = "rim_top",
						w = overlay:w(),
						h = overlay:h() * 0.34,
						y = 0,
						orientation = "vertical",
						blend_mode = "add",
						layer = 1,
						gradient_points = {
							0, style.glow_strong,
							1, style.glow_soft
						}
					})
					overlay:gradient({
						name = "rim_bottom",
						w = overlay:w(),
						h = overlay:h() * 0.34,
						y = overlay:h() * 0.66,
						orientation = "vertical",
						blend_mode = "add",
						layer = 1,
						gradient_points = {
							0, style.glow_soft,
							1, style.glow_strong
						}
					})

					_add_sleek_border(overlay, overlay:w(), overlay:h(), style.border_color)

					local pill_w = 20
					local pill_h = 15
					local pill = overlay:panel({
						name = "prestige_pill",
						w = pill_w,
						h = pill_h,
						layer = 8
					})
					pill:set_right(overlay:w() - 3)
					pill:set_top(3)
					pill:rect({
						w = pill_w,
						h = pill_h,
						color = style.pill_bg,
						layer = 1
					})
					pill:text({
						name = "prestige_badge",
						text = style.label,
						font = tweak_data.menu.pd2_small_font,
						font_size = 13,
						color = style.text_color,
						layer = 2,
						align = "center",
						vertical = "center",
						w = pill_w,
						h = pill_h
					})
				end

				-- Keep unlocked cards clean (no red cost spam under every card)
				local points_text = card_panel:child("points")
				if lv >= 1 and alive(points_text) then
					points_text:set_visible(false)
				end
			end
		end
	end)
end

if SpecializationGuiNew and not P._hooked_spec_gui then
	P._hooked_spec_gui = true

	function SpecializationGuiNew:dialog_prestige_card(index, horizontal_index)
		local spec_id = self:_get_item_spec_id_from_index(index)
		if not spec_id then
			return
		end

		local next_lv = P:get_next_level(spec_id, horizontal_index)
		local cost = P:get_reupgrade_cost(spec_id, horizontal_index)
		if not next_lv or not cost then
			return
		end

		if not P:can_reupgrade(spec_id, horizontal_index) then
			self._scroll_list:items()[index]:on_fail_unlocked(horizontal_index)
			return
		end

		local style = LEVEL_STYLES[next_lv]
		local mult_tbl = P:is_universal_card(horizontal_index) and P.universal_bonus_multipliers or P.bonus_multipliers
		local mult = mult_tbl[next_lv] or 1.0
		local dialog_data = {
			title = "Prestígio de Perk Deck",
			text = string.format(
				"Re-upar a carta %d para %s?\n\nCusto: %s pontos de perk\nMultiplicador de bônus: %.2fx",
				horizontal_index,
				style and style.title or ("Nível " .. tostring(next_lv)),
				managers.money:add_decimal_marks_to_string(tostring(cost)),
				mult
			),
			focus_button = 2,
			button_list = {
				{
					text = managers.localization:text("dialog_yes"),
					callback_func = callback(self, self, "prestige_specialization_card", {
						index,
						horizontal_index
					})
				},
				{
					cancel_button = true,
					text = managers.localization:text("dialog_no")
				}
			}
		}

		managers.system_menu:show(dialog_data)
	end

	function SpecializationGuiNew:prestige_specialization_card(params)
		local index, horizontal_index = unpack(params)
		local spec_id = self:_get_item_spec_id_from_index(index)
		if not spec_id then
			return
		end

		if not P:reupgrade_card(spec_id, horizontal_index) then
			self._scroll_list:items()[index]:on_fail_unlocked(horizontal_index)
			return
		end

		for _, item in ipairs(self._scroll_list:items()) do
			item:refresh()
		end

		self._scroll_list:items()[index]:on_card_unlocked(horizontal_index)
		local pts = self._panel:child("points_text")
		if alive(pts) then
			pts:set_text(managers.localization:text("menu_st_available_spec_points", {
				points = managers.money:add_decimal_marks_to_string(tostring(managers.skilltree:specialization_points()))
			}))
		end
		managers.menu_component:post_event("menu_skill_investment")
		self:update_detail_panels()
	end

	local function _try_prestige_on_item(self_gui, index, horizontal_index)
		local item = self_gui._scroll_list and self_gui._scroll_list:items()[index]
		if not item or not horizontal_index or horizontal_index < 1 or horizontal_index > 9 then
			return false
		end
		if item:can_purchase_card(horizontal_index) then
			return false
		end
		local spec_id = item.specialization_id
		if P:get_next_level(spec_id, horizontal_index) then
			self_gui:dialog_prestige_card(index, horizontal_index)
			return true
		end
		return false
	end

	local orig_confirm_pressed = SpecializationGuiNew.confirm_pressed
	function SpecializationGuiNew:confirm_pressed(...)
		local selected_item = self._scroll_list and self._scroll_list:selected_item()
		local selected_index = self._scroll_list and self._scroll_list:selected_index()
		if selected_item and selected_index and self._scroll_horizontal_index and self._scroll_horizontal_index >= 1 and self._scroll_horizontal_index <= 9 then
			if not selected_item:can_purchase_card(self._scroll_horizontal_index) and not selected_item:has_multi_choice(self._scroll_horizontal_index) then
				if _try_prestige_on_item(self, selected_index, self._scroll_horizontal_index) then
					return
				end
			end
		end
		return orig_confirm_pressed(self, ...)
	end

	local orig_mouse_pressed = SpecializationGuiNew.mouse_pressed
	function SpecializationGuiNew:mouse_pressed(button, x, y, ...)
		if button == Idstring("0") or button == Idstring("1") then
			for index, item in ipairs(self._scroll_list:items()) do
				if item:inside(x, y) then
					local success, reason = item:pressed(x, y)
					if success and reason == "Purchase Perk" then
						local clicked_tier
						for tier_i, cp in ipairs(item._card_panels or {}) do
							if alive(cp) and cp:inside(x, y) then
								clicked_tier = tier_i
								break
							end
						end
						if clicked_tier and not item:can_purchase_card(clicked_tier) then
							local is_multi = item:has_multi_choice(clicked_tier)
							if (button == Idstring("0") and not is_multi) or button == Idstring("1") then
								self._scroll_horizontal_index = clicked_tier
								if _try_prestige_on_item(self, index, clicked_tier) then
									return
								end
							end
						end
					end
				end
			end
		end
		return orig_mouse_pressed(self, button, x, y, ...)
	end

	local function _ensure_detail_panels_wrapped()
		if SpecializationGuiNew.update_detail_panels == P._wrapped_update_detail_panels then
			return
		end
		local orig_update_detail_panels = SpecializationGuiNew.update_detail_panels
		P._wrapped_update_detail_panels = function(self, ...)
			local selected_item = self._scroll_list and self._scroll_list:selected_item()
			local spec_id = selected_item and selected_item.specialization_id
			local tier = self._scroll_horizontal_index

			-- Temporarily scale description macros for the selected card (or all cards in overview)
			local backups = {}
			local descs_tbl = spec_id and tweak_data and tweak_data.upgrades and tweak_data.upgrades.specialization_descs and tweak_data.upgrades.specialization_descs[spec_id]
			if descs_tbl then
				for t_idx, macros in pairs(descs_tbl) do
					if type(macros) == "table" then
						local mult = P:get_card_bonus_multiplier(spec_id, t_idx)
						if mult > 1.0 then
							backups[t_idx] = macros
							local scaled_macros = {}
							for k, v in pairs(macros) do
								scaled_macros[k] = _scale_macro_string(v, mult)
							end
							descs_tbl[t_idx] = scaled_macros
						end
					end
				end
			end

			local res = { pcall(orig_update_detail_panels, self, ...) }

			for t_idx, orig_macros in pairs(backups) do
				descs_tbl[t_idx] = orig_macros
			end

			if not res[1] then
				error(res[2])
			end

			if alive(self._details_panel) and spec_id and tier and tier >= 1 and tier <= 9 then
				local lv = P:get_card_level(spec_id, tier)
				if lv > 0 then
					local style = LEVEL_STYLES[lv]
					local mult = P:get_card_bonus_multiplier(spec_id, tier)
					local next_cost = P:get_reupgrade_cost(spec_id, tier)

					local last_bottom = 0
					for _, child in ipairs(self._details_panel:children()) do
						if alive(child) and child.bottom and child:name() ~= "" then
							last_bottom = math.max(last_bottom, child:bottom())
						end
					end

					local sep_y = last_bottom + 14
					local sep = self._details_panel:rect({
						name = "prestige_sep",
						x = 10,
						y = sep_y,
						w = self._details_panel:w() - 20,
						h = 1,
						color = (style and style.border_color or Color(0.4, 1, 1, 1)):with_alpha(0.45),
						layer = 4
					})

					local msg
					if next_cost then
						local next_style = LEVEL_STYLES[lv + 1]
						local click_hint = selected_item:has_multi_choice(tier) and "Clique direito" or "Clique na carta"
						msg = string.format(
							"%s  (%.1fx bônus)\n%s para %s — Custo: %s pts",
							style and style.title or "Nível I (Base)",
							mult,
							click_hint,
							next_style and next_style.title or ("Nível " .. tostring(lv + 1)),
							managers.money:add_decimal_marks_to_string(tostring(next_cost))
						)
					elseif lv >= P.max_level then
						msg = string.format("%s  (%.1fx bônus) — NÍVEL MÁXIMO", style and style.title or "Prestígio III", mult)
					else
						local current_tier = managers.skilltree and managers.skilltree:get_specialization_value(spec_id, "tiers", "current_tier") or 0
						if current_tier < 9 then
							msg = string.format("%s  (%.1fx bônus)\nComplete o Perk Deck (9/9) para liberar o Prestígio.", style and style.title or "Nível I (Base)", mult)
						else
							msg = string.format("%s  (%.1fx bônus)\nUpe as cartas anteriores em sequência para liberar o próximo nível.", style and style.title or "Nível I (Base)", mult)
						end
					end

					local info = self._details_panel:text({
						name = "prestige_info_text",
						text = msg,
						font = tweak_data.menu.pd2_small_font,
						font_size = tweak_data.menu.pd2_small_font_size or 18,
						color = style and style.text_color or Color(1, 0.85, 0.85, 0.85),
						layer = 5,
						align = "left",
						vertical = "top",
						wrap = true,
						word_wrap = true,
						x = 10,
						y = sep:bottom() + 8,
						w = self._details_panel:w() - 20
					})
					ExtendedPanel.make_fine_text(info)
				end
			end

			return unpack(res, 2)
		end
		SpecializationGuiNew.update_detail_panels = P._wrapped_update_detail_panels
	end

	_ensure_detail_panels_wrapped()
	Hooks:PreHook(SpecializationGuiNew, "init", "PerkDeckPrestige_EnsureDPWrap", function()
		_ensure_detail_panels_wrapped()
	end)
end
