_G.CrewDeployables = _G.CrewDeployables or {}
CrewDeployables.path = ModPath
CrewDeployables.save_path = SavePath .. "crew_deployables.json"

-- Choice index -> deployable type
CrewDeployables.TYPES = {
	[1] = { id = "none",          label = "Nenhum" },
	[2] = { id = "doctor_bag",    label = "Bolsa Medica" },
	[3] = { id = "ammo_bag",      label = "Bolsa de Municao" },
	[4] = { id = "grenade_crate", label = "Ordnance Bag" },
	[5] = { id = "first_aid_kit", label = "First Aid Kit" }
}

-- Upgrade definitions per deployable (Levels 1 -> 2 -> 3)
CrewDeployables.UPGRADE_DEFS = {
	doctor_bag = {
		name = "Bolsa Medica",
		levels = {
			[1] = { cost = 0,      charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 bolsa, 2 cargas de cura" },
			[2] = { cost = 250000, charges = 1, upgrade_lvl = 1, desc = "Nv.2 (Combat Doctor): 1 bolsa, 4 cargas de cura" },
			[3] = { cost = 750000, charges = 2, upgrade_lvl = 2, desc = "Nv.3 (Aced): 2 bolsas por bot, 4 cargas cada" }
		}
	},
	ammo_bag = {
		name = "Bolsa de Municao",
		levels = {
			[1] = { cost = 0,      charges = 1, upgrade_lvl = 0, bullet_storm = 0, desc = "Nv.1 (Padrao): 1 bolsa, 200% de municao" },
			[2] = { cost = 250000, charges = 1, upgrade_lvl = 1, bullet_storm = 0, desc = "Nv.2 (Extra Lead): 1 bolsa, 400% de municao" },
			[3] = { cost = 750000, charges = 2, upgrade_lvl = 2, bullet_storm = 1, desc = "Nv.3 (Aced + Bulletstorm): 2 bolsas, 600% municao" }
		}
	},
	grenade_crate = {
		name = "Ordnance Bag",
		levels = {
			[1] = { cost = 0,      charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 Ordnance Bag padrao" },
			[2] = { cost = 250000, charges = 1, upgrade_lvl = 1, desc = "Nv.2 (Reforcada): 1 Ordnance Bag com carga extra" },
			[3] = { cost = 750000, charges = 2, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 2 Ordnance Bags por bot com carga maxima" }
		}
	},
	first_aid_kit = {
		name = "First Aid Kit",
		levels = {
			[1] = { cost = 0,      charges = 4,  upgrade_lvl = 0, desc = "Nv.1 (Padrao): 4 kits por bot" },
			[2] = { cost = 250000, charges = 7,  upgrade_lvl = 1, desc = "Nv.2 (Uppers): 7 kits por bot + reducao de dano" },
			[3] = { cost = 750000, charges = 14, upgrade_lvl = 2, desc = "Nv.3 (Uppers Aced): 14 kits + auto-reanimacao" }
		}
	},
	sentry_gun = {
		name = "Sentry Gun",
		levels = {
			[1] = { cost = 0,      charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 Sentry Gun por bot" },
			[2] = { cost = 300000, charges = 1, upgrade_lvl = 1, desc = "Nv.2 (Reforcada): 1 Sentry Gun reforcada por bot" },
			[3] = { cost = 800000, charges = 2, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 2 Sentry Guns por bot" }
		}
	},
	sentry_gun_silent = {
		name = "Sentry Silenciada",
		levels = {
			[1] = { cost = 0,      charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 Sentry Silenciada por bot" },
			[2] = { cost = 300000, charges = 1, upgrade_lvl = 1, desc = "Nv.2 (Reforcada): 1 Sentry Silenciada reforcada por bot" },
			[3] = { cost = 800000, charges = 2, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 2 Sentries Silenciadas por bot" }
		}
	},
	trip_mine = {
		name = "Minas / C4",
		levels = {
			[1] = { cost = 0,      charges = 4, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 4 Minas / C4 por bot" },
			[2] = { cost = 250000, charges = 6, upgrade_lvl = 1, desc = "Nv.2 (More Firepower): 6 Minas / C4 por bot" },
			[3] = { cost = 750000, charges = 8, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 8 Minas / C4 por bot" }
		}
	},
	ecm_jammer = {
		name = "ECM Jammer",
		levels = {
			[1] = { cost = 0,      charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 ECM Jammer por bot" },
			[2] = { cost = 250000, charges = 1, upgrade_lvl = 1, desc = "Nv.2 (Specialist): 1 ECM Jammer estendido por bot" },
			[3] = { cost = 750000, charges = 2, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 2 ECM Jammers por bot" }
		}
	},
	bodybags_bag = {
		name = "Bolsa de Body Bags",
		levels = {
			[1] = { cost = 0,      charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 Bolsa de Body Bags por bot" },
			[2] = { cost = 200000, charges = 1, upgrade_lvl = 1, desc = "Nv.2 (Reforcada): 1 Bolsa de Body Bags reforcada" },
			[3] = { cost = 500000, charges = 2, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 2 Bolsas de Body Bags por bot" }
		}
	},
	armor_kit = {
		name = "Armor Bag",
		levels = {
			[1] = { cost = 0,      charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 Armor Bag por bot" },
			[2] = { cost = 200000, charges = 1, upgrade_lvl = 1, desc = "Nv.2 (Reforcada): 1 Armor Bag reforcada" },
			[3] = { cost = 500000, charges = 2, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 2 Armor Bags por bot" }
		}
	},
	spy_camera = {
		name = "Camera Espia",
		levels = {
			[1] = { cost = 0,      charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 Camera Espia por bot" },
			[2] = { cost = 200000, charges = 2, upgrade_lvl = 1, desc = "Nv.2 (Avancada): 2 Cameras Espias por bot" },
			[3] = { cost = 500000, charges = 4, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 4 Cameras Espias por bot" }
		}
	}
}

CrewDeployables.settings = {
	bot_1 = 2, -- Doctor Bag
	bot_2 = 3, -- Ammo Bag
	bot_3 = 5, -- First Aid Kit
	upgrades = {
		doctor_bag = 1,
		ammo_bag = 1,
		grenade_crate = 1,
		first_aid_kit = 1,
		sentry_gun = 1,
		sentry_gun_silent = 1,
		trip_mine = 1,
		ecm_jammer = 1,
		bodybags_bag = 1,
		armor_kit = 1,
		spy_camera = 1
	}
}

CrewDeployables.remaining = {}

function CrewDeployables:load_settings()
	local f = io.open(self.save_path, "r")
	if f then
		local ok, data = pcall(json.decode, f:read("*all"))
		f:close()
		if ok and type(data) == "table" then
			for k, v in pairs(data) do
				if k == "upgrades" and type(v) == "table" then
					for uk, uv in pairs(v) do
						self.settings.upgrades[uk] = math.clamp(tonumber(uv) or 1, 1, 3)
					end
				else
					self.settings[k] = v
				end
			end
		end
	end
end

function CrewDeployables:save_settings()
	local f = io.open(self.save_path, "w+")
	if f then
		f:write(json.encode(self.settings))
		f:close()
	end
end

function CrewDeployables:get_upgrade_level(deploy_id)
	self.settings.upgrades = self.settings.upgrades or {}
	return math.clamp(self.settings.upgrades[deploy_id] or 1, 1, 3)
end

function CrewDeployables:get_deploy_stats(deploy_id)
	local def = self.UPGRADE_DEFS[deploy_id]
	if not def then
		return { charges = 0, upgrade_lvl = 0, bullet_storm = 0, desc = "" }
	end
	local lvl = self:get_upgrade_level(deploy_id)
	return def.levels[lvl] or def.levels[1]
end

function CrewDeployables:open_upgrade_dialog(deploy_id)
	local def = self.UPGRADE_DEFS[deploy_id]
	if not def then
		return
	end
	local cur_lvl = self:get_upgrade_level(deploy_id)
	local cur_info = def.levels[cur_lvl]
	local next_lvl = cur_lvl + 1
	local next_info = def.levels[next_lvl]

	if not next_info then
		QuickMenu:new(
			def.name .. " - Nivel Maximo",
			cur_info.desc .. "\n\nEste equipamento ja esta evoluido ao maximo!",
			{ { text = "OK", is_cancel_button = true } },
			true
		)
		return
	end

	local cash = managers.money and managers.money:total() or 0
	local cost = next_info.cost
	local cost_str = managers.experience and managers.experience:cash_string(cost) or ("$" .. tostring(cost))
	local cash_str = managers.experience and managers.experience:cash_string(cash) or ("$" .. tostring(cash))

	local msg = string.format(
		"Atual: %s\n\nProximo: %s\n\nCusto: %s\nSeu dinheiro (Spending Cash): %s",
		cur_info.desc,
		next_info.desc,
		cost_str,
		cash_str
	)

	if cash < cost then
		QuickMenu:new(
			"Evoluir " .. def.name,
			msg .. "\n\nDinheiro insuficiente!",
			{ { text = "Voltar", is_cancel_button = true } },
			true
		)
		return
	end

	QuickMenu:new(
		"Evoluir " .. def.name,
		msg,
		{
			{
				text = "Comprar (" .. cost_str .. ")",
				callback = function()
					if managers.money and managers.money:total() >= cost then
						managers.money:deduct_from_spending(cost)
						self.settings.upgrades[deploy_id] = next_lvl
						self:save_settings()
						self:reset_charges()
						QuickMenu:new(
							"Evolucao Concluida!",
							def.name .. " agora esta no Nivel " .. tostring(next_lvl) .. "!\n" .. next_info.desc,
							{ { text = "OK", is_cancel_button = true } },
							true
						)
					end
				end
			},
			{ text = "Cancelar", is_cancel_button = true }
		},
		true
	)
end

local DEPLOYABLE_TO_IDX = {
	doctor_bag = 2,
	ammo_bag = 3,
	grenade_crate = 4,
	first_aid_kit = 5
}

CrewDeployables.EXTRA_DEPLOYABLES = {
	ecm_jammer = { label = "ECM Jammer", default_amount = 2 },
	trip_mine = { label = "Minas / C4", default_amount = 6 },
	sentry_gun = { label = "Sentry Gun", default_amount = 2 },
	sentry_gun_silent = { label = "Sentry Silenciada", default_amount = 2 },
	bodybags_bag = { label = "Bolsa de Body Bags", default_amount = 2 },
	armor_kit = { label = "Armor Bag", default_amount = 1 },
	spy_camera = { label = "Camera Espia", default_amount = 1 }
}

CrewDeployables.bot_equipment = CrewDeployables.bot_equipment or {}

function CrewDeployables:get_deployable_label(dep_id)
	if not dep_id or dep_id == "none" then
		return "Nenhum"
	end
	if self.UPGRADE_DEFS[dep_id] then
		return self.UPGRADE_DEFS[dep_id].name
	end
	if self.EXTRA_DEPLOYABLES[dep_id] then
		return self.EXTRA_DEPLOYABLES[dep_id].label
	end
	local td = tweak_data and tweak_data.blackmarket and tweak_data.blackmarket.deployables and tweak_data.blackmarket.deployables[dep_id]
	if td and td.name_id and managers.localization then
		return managers.localization:text(td.name_id)
	end
	return tostring(dep_id)
end

function CrewDeployables:get_default_charges_for_id(dep_id)
	if not dep_id or dep_id == "none" then
		return 0
	end
	if self.UPGRADE_DEFS[dep_id] then
		return self:get_deploy_stats(dep_id).charges
	end
	if self.EXTRA_DEPLOYABLES[dep_id] then
		return self.EXTRA_DEPLOYABLES[dep_id].default_amount
	end
	local eq_td = tweak_data and tweak_data.equipments and tweak_data.equipments[dep_id]
	if eq_td and eq_td.quantity then
		return type(eq_td.quantity) == "table" and (eq_td.quantity[1] or 1) or tonumber(eq_td.quantity) or 1
	end
	return 1
end

function CrewDeployables:sync_from_crew_loadout()
	if not managers.blackmarket or not managers.blackmarket.henchman_loadout then
		return
	end
	local changed = false
	for i = 1, 3 do
		local loadout = managers.blackmarket:henchman_loadout(i)
		if loadout then
			local dep = loadout.deployable
			local new_idx = (dep and DEPLOYABLE_TO_IDX[dep]) or 1
			local key = "bot_" .. i
			if self.settings[key] ~= new_idx then
				self.settings[key] = new_idx
				changed = true
			end
		end
	end
	if changed then
		self:save_settings()
	end
end

function CrewDeployables:open_upgrade_shop_menu()
	local ordered = {
		"doctor_bag", "ammo_bag", "grenade_crate", "first_aid_kit",
		"sentry_gun", "sentry_gun_silent", "trip_mine", "ecm_jammer",
		"bodybags_bag", "armor_kit", "spy_camera"
	}
	local options = {}
	for _, id in ipairs(ordered) do
		local def = self.UPGRADE_DEFS[id]
		if def then
			local lvl = self:get_upgrade_level(id)
			local st = self:get_deploy_stats(id)
			local label = string.format("%s (Nv.%d/3 - x%d)", def.name, lvl, st.charges or 1)
			table.insert(options, {
				text = label,
				callback = function()
					CrewDeployables:open_upgrade_dialog(id)
				end
			})
		end
	end
	table.insert(options, { text = "Fechar", is_cancel_button = true })
	local cash = managers.money and managers.money:total() or 0
	local cash_str = managers.experience and managers.experience:cash_string(cash) or ("$" .. tostring(cash))
	QuickMenu:new(
		"Crew Commander - Loja de Evolucoes",
		"Escolha qual utilitario dos bots deseja evoluir.\nSeu Spending Cash: " .. cash_str,
		options,
		true
	)
end

function CrewDeployables:reset_charges()
	self:sync_from_crew_loadout()
	local function get_charges(choice_idx)
		local t = self.TYPES[choice_idx]
		if not t or t.id == "none" then
			return 0
		end
		return self:get_deploy_stats(t.id).charges
	end
	self.remaining = {
		[1] = get_charges(self.settings.bot_1),
		[2] = get_charges(self.settings.bot_2),
		[3] = get_charges(self.settings.bot_3)
	}
	self.bot_equipment = {}
	self._bot_swapped_or_used = {}
	for i = 1, 3 do
		local loadout = managers.blackmarket and managers.blackmarket.henchman_loadout and managers.blackmarket:henchman_loadout(i)
		local dep_id = loadout and loadout.deployable
		if (not dep_id or dep_id == "") and managers.criminals and managers.blackmarket and managers.blackmarket._global and managers.blackmarket._global._preferred_henchmen then
			local char_name = managers.blackmarket._global._preferred_henchmen[i]
			local cl = char_name and managers.criminals.get_loadout_for and managers.criminals:get_loadout_for(char_name)
			dep_id = cl and cl.deployable
		end
		if not dep_id or dep_id == "" then
			local t = self.TYPES[self.settings["bot_" .. i]]
			dep_id = t and t.id or "none"
		end
		local amt = self:get_default_charges_for_id(dep_id)
		self.bot_equipment[i] = { id = dep_id, amount = amt }
	end
end

function CrewDeployables:get_bot_index(bot_unit)
	if not alive(bot_unit) then
		return nil
	end
	if managers.criminals and managers.blackmarket and managers.blackmarket._global and managers.blackmarket._global._preferred_henchmen then
		local char_name = managers.criminals:character_name_by_unit(bot_unit)
		if char_name then
			for i = 1, 3 do
				if managers.blackmarket._global._preferred_henchmen[i] == char_name then
					return i
				end
			end
		end
	end
	for idx, b in ipairs(self:get_bot_list()) do
		if b == bot_unit then
			return idx
		end
	end
	return nil
end

function CrewDeployables:get_bot_equipment_info(bot_unit)
	local idx = self:get_bot_index(bot_unit)
	if not idx then
		return nil, nil
	end
	if not self.bot_equipment[idx] then
		self:reset_charges()
	end
	local info = self.bot_equipment[idx]
	if (not info or info.id == "none" or (info.amount or 0) <= 0) and not (self._bot_swapped_or_used and self._bot_swapped_or_used[idx]) then
		local char_name = managers.criminals and managers.criminals:character_name_by_unit(bot_unit)
		local cl = char_name and managers.criminals.get_loadout_for and managers.criminals:get_loadout_for(char_name)
		local ch = char_name and managers.criminals.character_by_name and managers.criminals:character_by_name(char_name)
		local dep_id = (cl and cl.deployable) or (ch and ch.visual_state and ch.visual_state.deployable_id)
		if dep_id and dep_id ~= "" and dep_id ~= "none" then
			info = { id = dep_id, amount = self:get_default_charges_for_id(dep_id) }
			self.bot_equipment[idx] = info
		end
	end
	return info, idx
end

function CrewDeployables:apply_player_equipment(dep_id, amount)
	local pm = managers.player
	if not pm then
		return
	end
	pm._equipment = pm._equipment or { selections = {} }
	pm._equipment.selections = pm._equipment.selections or {}
	local slot = pm._equipment.selected_index or 1
	self._borrowed_shaped_charge = (dep_id == "trip_mine")
	self._swapped_equipment = (dep_id and dep_id ~= "none" and amount and amount > 0) and dep_id or nil

	if dep_id and dep_id ~= "none" and amount and amount > 0 then
		pm._equipment.selections[slot] = nil
		if pm.set_equipment_in_slot then
			pcall(pm.set_equipment_in_slot, pm, dep_id, slot)
		end
		if pm.add_equipment then
			pcall(pm.add_equipment, pm, {
				equipment = dep_id,
				amount = amount,
				slot = slot,
				silent = true
			})
		end
		local eq_td = tweak_data and tweak_data.equipments and tweak_data.equipments[dep_id]
		if not pm._equipment.selections[slot] then
			pm._equipment.selections[slot] = {
				equipment = dep_id,
				amount = { Application:digest_value(amount, true) },
				icon = eq_td and eq_td.icon,
				use_function_name = eq_td and eq_td.use_function_name
			}
		else
			pm._equipment.selections[slot].equipment = dep_id
			pm._equipment.selections[slot].amount = { Application:digest_value(amount, true) }
		end
		pm._equipment.selected_index = slot

		if eq_td and managers.hud then
			local hud_data = { icon = eq_td.icon, amount = amount }
			if slot == 1 and managers.hud.set_deployable_equipment then
				pcall(managers.hud.set_deployable_equipment, managers.hud, HUDManager.PLAYER_PANEL, hud_data)
			end
			if managers.hud.set_teammate_deployable_equipment_amount then
				pcall(managers.hud.set_teammate_deployable_equipment_amount, managers.hud, HUDManager.PLAYER_PANEL, slot, hud_data)
			end
		end
	else
		local old_sel = pm._equipment.selections[slot]
		local old_id = old_sel and old_sel.equipment
		local old_td = old_id and tweak_data and tweak_data.equipments and tweak_data.equipments[old_id]
		pm._equipment.selections[slot] = nil
		if pm.set_equipment_in_slot then
			pcall(pm.set_equipment_in_slot, pm, nil, slot)
		end
		if old_td and managers.hud and managers.hud.set_teammate_deployable_equipment_amount then
			pcall(managers.hud.set_teammate_deployable_equipment_amount, managers.hud, HUDManager.PLAYER_PANEL, slot, { icon = old_td.icon, amount = 0 })
		end
	end

	if pm.update_deployable_selection_to_peers then
		pcall(pm.update_deployable_selection_to_peers, pm)
	end
end

function CrewDeployables:swap_equipment_with_bot(bot_unit)
	if not alive(bot_unit) then
		return false
	end
	if Network and Network:is_client() then
		if LuaNetworking and LuaNetworking.SendToPeer then
			LuaNetworking:SendToPeer(1, "CrewCmd_SwapReq", tostring(bot_unit:id()))
			return true
		end
		return false
	end

	local bot_eq, idx = self:get_bot_equipment_info(bot_unit)
	if not bot_eq then
		return false
	end

	local pm = managers.player
	local slot = (pm and pm._equipment and pm._equipment.selected_index) or 1
	local sel = pm and pm._equipment and pm._equipment.selections and pm._equipment.selections[slot]
	local p_id = (sel and sel.equipment) or (pm and pm:equipment_in_slot(slot)) or "none"
	local p_amount = 0
	if p_id and p_id ~= "none" and sel and sel.amount and sel.amount[1] then
		p_amount = Application:digest_value(sel.amount[1], false) or 0
	end

	local b_id = bot_eq.id or "none"
	local b_amount = bot_eq.amount or 0
	if (b_id == "none" or b_amount <= 0) and (not p_id or p_id == "none" or p_amount <= 0) then
		self:notify("Nem voce nem o bot possuem equipamentos com carga para trocar.", Color.yellow)
		return false
	end

	self:apply_player_equipment(b_id, b_amount)
	self._bot_swapped_or_used = self._bot_swapped_or_used or {}
	self._bot_swapped_or_used[idx] = true
	self.bot_equipment[idx] = { id = p_id or "none", amount = p_amount }

	if DEPLOYABLE_TO_IDX[p_id] then
		self.settings["bot_" .. idx] = DEPLOYABLE_TO_IDX[p_id]
		self.remaining[idx] = p_amount
	else
		self.remaining[idx] = 0
	end

	if bot_unit:sound() then
		bot_unit:sound():say("r03x_sin", true)
	end
	self:notify(string.format("Equipamento trocado com Bot %d: voce pegou %s (x%d).", idx, self:get_deployable_label(b_id), b_amount), Color(0.52, 1, 0))
	return true
end

function CrewDeployables:notify(msg, color, target_peer_id)
	if target_peer_id and target_peer_id ~= 1 and Network and Network:is_server() then
		if LuaNetworking and LuaNetworking.SendToPeer then
			LuaNetworking:SendToPeer(target_peer_id, "CrewCmd_Notify", tostring(msg))
		end
		return
	end
	if managers.chat and managers.chat._receive_message then
		managers.chat:_receive_message(1, "Crew Commander", msg, color or Color(0.52, 1, 0))
	end
end

function CrewDeployables:get_bot_list()
	local bots = {}
	local groupai = managers.groupai and managers.groupai:state()
	if not groupai or not groupai._ai_criminals then
		return bots
	end
	for _, record in pairs(groupai._ai_criminals) do
		if record and alive(record.unit) then
			table.insert(bots, record.unit)
		end
	end
	table.sort(bots, function(a, b)
		return tostring(a:key()) < tostring(b:key())
	end)
	return bots
end

function CrewDeployables:spawn_deployable(deploy_id, pos, rot, peer_id)
	local stats = self:get_deploy_stats(deploy_id)
	local upg = stats.upgrade_lvl or 0
	if deploy_id == "doctor_bag" and DoctorBagBase then
		return DoctorBagBase.spawn(pos, rot, upg, peer_id)
	elseif deploy_id == "ammo_bag" and AmmoBagBase then
		return AmmoBagBase.spawn(pos, rot, upg, peer_id, stats.bullet_storm or 0)
	elseif deploy_id == "grenade_crate" and GrenadeCrateBase then
		return GrenadeCrateBase.spawn(pos, rot, upg, peer_id)
	elseif deploy_id == "first_aid_kit" and FirstAidKitBase then
		return FirstAidKitBase.spawn(pos, rot, upg, peer_id)
	elseif deploy_id == "ecm_jammer" and ECMJammerBase then
		return ECMJammerBase.spawn(pos, rot, 1, managers.player and managers.player:player_unit(), peer_id)
	elseif deploy_id == "bodybags_bag" and BodyBagsBagBase then
		return BodyBagsBagBase.spawn(pos, rot, 0, peer_id)
	elseif deploy_id == "trip_mine" and TripMineBase then
		return TripMineBase.spawn(pos, rot, true, peer_id)
	elseif (deploy_id == "sentry_gun" or deploy_id == "sentry_gun_silent") and SentryGunBase then
		return SentryGunBase.spawn(managers.player and managers.player:player_unit(), pos, rot, peer_id, false)
	end
end

function CrewDeployables:deploy_from_bot(remote_pos, remote_yaw, sender_peer_id)
	if not Network or not Network:is_server() then
		local player = managers.player and managers.player:player_unit()
		if not alive(player) then
			return
		end
		local cam = player:camera()
		local from = cam:position()
		local to = from + cam:forward() * 1500
		local ray = World:raycast("ray", from, to, "slot_mask", managers.slot:get_mask("world_geometry"))
		local target_pos = ray and ray.position or player:position()
		local yaw = cam:rotation():yaw()
		if LuaNetworking and LuaNetworking.SendToPeer then
			LuaNetworking:SendToPeer(1, "CrewCmd_Deploy", string.format("%.2f,%.2f,%.2f,%.2f", target_pos.x, target_pos.y, target_pos.z, yaw))
		end
		return
	end

	local player = managers.player and managers.player:player_unit()
	if not alive(player) and not remote_pos then
		return
	end

	if not next(self.remaining) then
		self:reset_charges()
	end

	local bots = self:get_bot_list()
	if #bots == 0 then
		self:notify("Nenhum bot disponivel na partida.", Color.yellow, sender_peer_id)
		return
	end

	local target_pos = remote_pos
	local yaw = remote_yaw
	if not target_pos then
		local cam = player:camera()
		local from = cam:position()
		local to = from + cam:forward() * 1500
		local ray = World:raycast("ray", from, to, "slot_mask", managers.slot:get_mask("world_geometry"))
		target_pos = ray and ray.position or player:position()
		yaw = yaw or cam:rotation():yaw()
	end

	local best_idx, best_unit, best_dis
	for idx = 1, math.min(#bots, 3) do
		local unit = bots[idx]
		local rem = self.remaining[idx] or 0
		local cfg = self.TYPES[self.settings["bot_" .. idx]]
		if rem > 0 and cfg and cfg.id ~= "none" and alive(unit) then
			local dmg = unit:character_damage()
			if not dmg or (not dmg:arrested() and not dmg:bleed_out() and not dmg:fatal()) then
				local dis = mvector3.distance(unit:position(), target_pos)
				if not best_dis or dis < best_dis then
					best_idx = idx
					best_unit = unit
					best_dis = dis
				end
			end
		end
	end

	if not best_idx then
		self:notify("Nenhum bot livre possui cargas restantes.", Color.yellow, sender_peer_id)
		return
	end

	local cfg = self.TYPES[self.settings["bot_" .. best_idx]]
	local lvl = self:get_upgrade_level(cfg.id)
	local peer_id = sender_peer_id or (managers.network and managers.network:session() and managers.network:session():local_peer() and managers.network:session():local_peer():id()) or 1
	local rot = Rotation(yaw or 0, 0, 0)

	local spawned = self:spawn_deployable(cfg.id, target_pos, rot, peer_id)
	if spawned then
		self.remaining[best_idx] = (self.remaining[best_idx] or 1) - 1
		if best_unit:sound() then
			best_unit:sound():say("r03x_sin", true)
		end
		self:notify(string.format("Bot %d colocou %s Nv.%d (%d restante).", best_idx, cfg.label, lvl, self.remaining[best_idx]), Color(0.52, 1, 0), sender_peer_id)
	end
end

CrewDeployables.bag_collectors = CrewDeployables.bag_collectors or {}

function CrewDeployables:is_bag_loot_unit(int_unit)
	if not alive(int_unit) or int_unit:slot() == 14 then
		return false
	end
	local inter = int_unit:interaction()
	if not inter or not inter:active() or inter:disabled() then
		return false
	end
	local td = inter.tweak_data or ""
	if td == "" or td:match("carry_drop$") or td == "revive" or td == "free" or td == "intimidate" or td == "hostage_trade" then
		return false
	end
	local td_data = tweak_data.interaction and tweak_data.interaction[td]
	if (CarryInteractionExt and getmetatable(inter) == CarryInteractionExt) or (td_data and td_data.carry_id ~= nil) then
		return true
	end
	return td:match("^hold_take_") or td:match("money_wrap") or td:match("gold_pile") or td:match("jewelry") or td:match("diamonds") or td:match("painting") or td:match("coke") or td:match("meth") or td:match("weapon_case") or td:match("artifact") or td:match("safe_loot") or td:match("samurai") or td:match("turret") or td:match("evidence") or td:match("present")
end

local function set_chain_no_interrupt(obj)
	local node = obj
	while node do
		if node.type == "act" then
			node.interrupt_health = 0
			node.interrupt_dis = 0
		end
		node = node.followup_objective
	end
end

function CrewDeployables:stop_bag_collection(bot_unit, reason)
	if not alive(bot_unit) then
		return
	end
	local bot_key = bot_unit:key()
	local state = self.bag_collectors[bot_key]
	self.bag_collectors[bot_key] = nil
	if not state then
		return
	end

	local mov = bot_unit:movement()
	if mov and mov.carrying_bag and mov:carrying_bag() and mov.throw_bag then
		mov:throw_bag(bot_unit)
	end

	local brain = bot_unit:brain()
	if brain then
		if state.saved_keeper_state then
			brain:set_objective(state.saved_keeper_state)
		elseif alive(state.player_unit) then
			brain:set_objective({
				type = "follow",
				scan = true,
				follow_unit = state.player_unit
			})
		else
			brain:set_objective(nil)
		end
	end

	if reason == "completed" then
		self:notify("Recolhimento de bags concluido! Todas as pilhas foram empacotadas.", Color(0.52, 1, 0), state.sender_peer_id)
	elseif reason == "cancelled" then
		self:notify("Modo recolhimento de bags desativado.", Color.yellow, state.sender_peer_id)
	end
end

function CrewDeployables:dispatch_next_bag_loot(bot_unit)
	if not alive(bot_unit) then
		return
	end
	local bot_key = bot_unit:key()
	local state = self.bag_collectors[bot_key]
	if not state then
		return
	end

	local dmg = bot_unit:character_damage()
	if dmg and ((dmg.arrested and dmg:arrested()) or (dmg.bleed_out and dmg:bleed_out()) or (dmg.fatal and dmg:fatal()) or (dmg.need_revive and dmg:need_revive()) or (dmg.dead and dmg:dead())) then
		self:stop_bag_collection(bot_unit, "downed")
		return
	end

	local mov = bot_unit:movement()
	if mov and mov.carrying_bag and mov:carrying_bag() and mov.throw_bag then
		mov:throw_bag(bot_unit)
	end

	local interactive_units = managers.interaction and managers.interaction._interactive_units or {}
	local bot_pos = bot_unit:position()
	local best_unit, best_dist

	for _, int_unit in ipairs(interactive_units) do
		if self:is_bag_loot_unit(int_unit) and not state.failed_units[int_unit:key()] and Keepers:is_unit_interactable(int_unit, bot_unit) then
			if not Keepers:is_interactable_unit_assigned(int_unit, bot_unit) then
				local ipos = int_unit:interaction():interact_position()
				if ipos and mvector3.distance(state.anchor_pos, ipos) <= 3000 then
					local d = mvector3.distance(bot_pos, ipos)
					if not best_dist or d < best_dist then
						best_dist = d
						best_unit = int_unit
					end
				end
			end
		end
	end

	if not best_unit then
		self:stop_bag_collection(bot_unit, "completed")
		return
	end

	local so = Keepers:get_special_objective(bot_unit, false, nil, nil, best_unit)
	if not so then
		state.failed_units[best_unit:key()] = true
		DelayedCalls:Add("CC_BagCollect_" .. tostring(bot_key), 0.2, function()
			CrewDeployables:dispatch_next_bag_loot(bot_unit)
		end)
		return
	end

	set_chain_no_interrupt(so)
	so.kpr_ordered_by_peer_id = state.sender_peer_id or 1

	local tail = so
	while tail.followup_objective do
		tail = tail.followup_objective
	end

	local orig_complete = tail.complete_clbk
	tail.complete_clbk = function(...)
		if orig_complete then
			orig_complete(...)
		end
		if alive(bot_unit) then
			local m = bot_unit:movement()
			if m and m.carrying_bag and m:carrying_bag() and m.throw_bag then
				m:throw_bag(bot_unit)
			end
		end
		DelayedCalls:Add("CC_BagCollect_" .. tostring(bot_key), 0.15, function()
			CrewDeployables:dispatch_next_bag_loot(bot_unit)
		end)
	end

	local orig_fail = tail.fail_clbk
	local failed_key = best_unit:key()
	tail.fail_clbk = function(...)
		if orig_fail then
			orig_fail(...)
		end
		if CrewDeployables.bag_collectors[bot_key] then
			CrewDeployables.bag_collectors[bot_key].failed_units[failed_key] = true
			DelayedCalls:Add("CC_BagCollect_" .. tostring(bot_key), 0.25, function()
				CrewDeployables:dispatch_next_bag_loot(bot_unit)
			end)
		end
	end

	tail.followup_objective = {
		type = "stop",
		pos = mvector3.copy(bot_pos),
		scan = true
	}

	bot_unit:brain():set_objective(so)
end

function CrewDeployables:toggle_bag_collection_mode(preferred_bot, peer_unit, sender_peer_id)
	local player = peer_unit or (managers.player and managers.player:player_unit())
	if not alive(player) then
		return false
	end

	if Network and Network:is_client() then
		local bot_id = alive(preferred_bot) and preferred_bot:id() or 0
		if LuaNetworking and LuaNetworking.SendToPeer then
			LuaNetworking:SendToPeer(1, "CrewCmd_BagCollect", tostring(bot_id))
			return true
		end
		return false
	end

	if not _G.Keepers or not Keepers.is_unit_interactable or not Keepers.get_special_objective then
		self:notify("Keepers nao encontrado.", Color.red, sender_peer_id)
		return false
	end

	if alive(preferred_bot) and self.bag_collectors[preferred_bot:key()] then
		self:stop_bag_collection(preferred_bot, "cancelled")
		return true
	end

	local function is_bot_free(b)
		if not alive(b) then return false end
		local dmg = b:character_damage()
		if dmg and ((dmg.arrested and dmg:arrested()) or (dmg.bleed_out and dmg:bleed_out()) or (dmg.fatal and dmg:fatal()) or (dmg.need_revive and dmg:need_revive())) then
			return false
		end
		local brain = b:brain()
		local obj = brain and brain:objective()
		if obj and (obj.type == "revive" or obj.type == "act") then
			return false
		end
		return true
	end

	local target_bot
	if is_bot_free(preferred_bot) then
		target_bot = preferred_bot
	else
		local best_d
		local ppos = player:position()
		for _, b in ipairs(self:get_bot_list()) do
			if alive(b) and self.bag_collectors[b:key()] then
				self:stop_bag_collection(b, "cancelled")
				return true
			end
			if is_bot_free(b) then
				local d = mvector3.distance(ppos, b:position())
				if not best_d or d < best_d then
					best_d = d
					target_bot = b
				end
			end
		end
	end

	if not alive(target_bot) then
		self:notify("Nenhum bot livre disponivel para recolher bags.", Color.yellow, sender_peer_id)
		return false
	end

	local ub = target_bot:base()
	local saved_keeper_state
	if ub and ub.kpr_is_keeper and ub.kpr_keep_position and (ub.kpr_mode or 1) ~= 1 and Keepers.make_restore_keeper_state_objective then
		saved_keeper_state = Keepers:make_restore_keeper_state_objective(target_bot)
		if saved_keeper_state and saved_keeper_state.kpr_keep_position then
			saved_keeper_state.kpr_keep_position = mvector3.copy(saved_keeper_state.kpr_keep_position)
		end
	end

	if ub and ub.kpr_is_keeper and Keepers.send_state and Keepers.get_lua_networking_text then
		Keepers:send_state(target_bot, Keepers:get_lua_networking_text(sender_peer_id or 1, target_bot, 1), false)
	end

	self.bag_collectors[target_bot:key()] = {
		anchor_pos = mvector3.copy(player:position()),
		player_unit = player,
		sender_peer_id = sender_peer_id or 1,
		saved_keeper_state = saved_keeper_state,
		failed_units = {}
	}

	if target_bot:sound() then
		target_bot:sound():say("r03x_sin", true)
	end
	self:notify("Modo recolhimento de bags ativado! Empacotando e jogando bolsas no chao.", Color(0.52, 1, 0), sender_peer_id)
	self:dispatch_next_bag_loot(target_bot)
	return true
end

function CrewDeployables:send_bot_to_nearest_objective(preferred_bot, requester_unit, sender_peer_id)
	if not Network or not Network:is_server() then
		local bot_id = alive(preferred_bot) and preferred_bot:id() or 0
		if LuaNetworking and LuaNetworking.SendToPeer then
			LuaNetworking:SendToPeer(1, "CrewCmd_Obj", tostring(bot_id))
			return true
		end
		return false
	end
	if not _G.Keepers or not Keepers.is_unit_interactable or not Keepers.get_special_objective then
		self:notify("Keepers precisa estar ativo para interagir com objetivos.", Color.yellow, sender_peer_id)
		return false
	end

	if sender_peer_id and not alive(requester_unit) then
		return false
	end
	local player = alive(requester_unit) and requester_unit or (managers.player and managers.player:player_unit())
	if not alive(player) then
		return false
	end

	local function is_bot_free_for_obj(b)
		if not alive(b) then
			return false
		end
		if Keepers.can_change_state and not Keepers:can_change_state(b) then
			return false
		end
		local dmg = b:character_damage()
		if dmg and ((dmg.arrested and dmg:arrested()) or (dmg.bleed_out and dmg:bleed_out()) or (dmg.fatal and dmg:fatal()) or (dmg.need_revive and dmg:need_revive())) then
			return false
		end
		local obj = b:brain() and b:brain():objective()
		if obj and (obj.type == "revive" or obj.type == "act") then
			return false
		end
		return true
	end

	local bots = {}
	if is_bot_free_for_obj(preferred_bot) then
		table.insert(bots, preferred_bot)
	else
		for _, b in ipairs(self:get_bot_list()) do
			if is_bot_free_for_obj(b) then
				table.insert(bots, b)
			end
		end
	end

	if #bots == 0 then
		self:notify("Nenhum bot livre disponivel.", Color.yellow, sender_peer_id)
		return false
	end

	local interactive_units = managers.interaction and managers.interaction._interactive_units or {}
	local best_unit, best_bot, best_score

	for _, int_unit in ipairs(interactive_units) do
		if alive(int_unit) and int_unit:slot() ~= 14 and Keepers:is_unit_interactable(int_unit) then
			local inter = int_unit:interaction()
			local td = inter and inter.tweak_data or ""
			if td ~= "revive" and td ~= "free" and td ~= "intimidate" and td ~= "hostage_trade" and not td:match("carry_drop$") then
				local ipos = inter:interact_position()
				if ipos then
					local is_priority = td:match("jammed") or td:match("drill") or td:match("lance") or td:match("saw") or td:match("hack") or td:match("timelock") or td:match("circuit") or td:match("resume") or td:match("restart")
					local weight = is_priority and 0.1 or 1.0
					for _, bot_unit in ipairs(bots) do
						if not Keepers:is_interactable_unit_assigned(int_unit, bot_unit) then
							local score = mvector3.distance(bot_unit:position(), ipos) * weight
							if not best_score or score < best_score then
								best_score = score
								best_unit = int_unit
								best_bot = bot_unit
							end
						end
					end
				end
			end
		end
	end

	if not best_unit or not alive(best_bot) then
		self:notify("Nenhum objetivo disponivel para interagir encontrado.", Color.yellow, sender_peer_id)
		return false
	end

	local so = Keepers:get_special_objective(best_bot, false, nil, nil, best_unit)
	if not so then
		self:notify("Nao foi possivel gerar rota ate o objetivo.", Color.yellow, sender_peer_id)
		return false
	end

	self.bag_collectors[best_bot:key()] = nil

	-- Preserve keeper position if the bot was defending a marked spot before Alt+F
	local ub = best_bot:base()
	local saved_keeper_state
	if ub and ub.kpr_is_keeper and ub.kpr_keep_position and (ub.kpr_mode or 1) ~= 1 and Keepers.make_restore_keeper_state_objective then
		saved_keeper_state = Keepers:make_restore_keeper_state_objective(best_bot)
		if saved_keeper_state and saved_keeper_state.kpr_keep_position then
			saved_keeper_state.kpr_keep_position = mvector3.copy(saved_keeper_state.kpr_keep_position)
		end
	end

	-- Release keeper stay state cleanly and preserve melee-coated followup chains
	if ub and ub.kpr_is_keeper and Keepers.send_state and Keepers.get_lua_networking_text then
		Keepers:send_state(best_bot, Keepers:get_lua_networking_text(sender_peer_id or 1, best_bot, 1), false)
	end
	local brain = best_bot:brain()
	set_chain_no_interrupt(so)
	so.kpr_ordered_by_peer_id = sender_peer_id or 1
	local tail = so
	while tail.followup_objective do
		tail = tail.followup_objective
	end
	if saved_keeper_state then
		tail.followup_objective = saved_keeper_state
	elseif tail.type ~= "follow" then
		tail.followup_objective = {
			type = "follow",
			scan = true,
			follow_unit = player
		}
	end
	brain:set_objective(so)

	if best_bot:sound() then
		best_bot:sound():say("r03x_sin", true)
	end
	if saved_keeper_state then
		self:notify("Bot enviado para o objetivo mais proximo! Voltara para a posicao marcada ao concluir.", Color(0.52, 1, 0), sender_peer_id)
	else
		self:notify("Bot enviado para o objetivo mais proximo! Voltara a seguir ao concluir.", Color(0.52, 1, 0), sender_peer_id)
	end
	return true
end

Hooks:Add("NetworkReceivedData", "CrewDeployables_NetRecv", function(sender, messageType, data)
	if messageType == "CrewCmd_Deploy" and Network and Network:is_server() then
		local x, y, z, yaw = tostring(data):match("([^,]+),([^,]+),([^,]+),([^,]+)")
		x, y, z, yaw = tonumber(x), tonumber(y), tonumber(z), tonumber(yaw)
		if x and y and z then
			CrewDeployables:deploy_from_bot(Vector3(x, y, z), yaw or 0, sender)
		end
	elseif (messageType == "CrewCmd_Obj" or messageType == "CrewCmd_BagCollect") and Network and Network:is_server() then
		local peer = managers.network and managers.network:session() and managers.network:session():peer(sender)
		local peer_unit = peer and peer:unit()
		local target_id = tonumber(data) or 0
		local preferred_bot
		if target_id > 0 then
			for _, b in ipairs(CrewDeployables:get_bot_list()) do
				if alive(b) and b:id() == target_id then
					preferred_bot = b
					break
				end
			end
		end
		if messageType == "CrewCmd_BagCollect" then
			CrewDeployables:toggle_bag_collection_mode(preferred_bot, peer_unit, sender)
		else
			CrewDeployables:send_bot_to_nearest_objective(preferred_bot, peer_unit, sender)
		end
	elseif messageType == "CrewCmd_SwapReq" and Network and Network:is_server() then
		local target_id = tonumber(data) or 0
		for _, b in ipairs(CrewDeployables:get_bot_list()) do
			if alive(b) and b:id() == target_id then
				local bot_eq, idx = CrewDeployables:get_bot_equipment_info(b)
				if bot_eq and bot_eq.id and bot_eq.id ~= "none" and (bot_eq.amount or 0) > 0 then
					local b_id = bot_eq.id
					local b_amt = bot_eq.amount
					CrewDeployables.bot_equipment[idx] = { id = "none", amount = 0 }
					CrewDeployables.remaining[idx] = 0
					if LuaNetworking and LuaNetworking.SendToPeer then
						LuaNetworking:SendToPeer(sender, "CrewCmd_SwapAck", string.format("%s,%d", b_id, b_amt))
					end
				end
				break
			end
		end
	elseif messageType == "CrewCmd_SwapAck" and sender == 1 and Network and Network:is_client() then
		local b_id, b_amt = tostring(data):match("([^,]+),([^,]+)")
		b_amt = tonumber(b_amt) or 0
		if b_id then
			CrewDeployables:apply_player_equipment(b_id, b_amt)
			CrewDeployables:notify(string.format("Equipamento recebido do bot: %s (x%d).", CrewDeployables:get_deployable_label(b_id), b_amt), Color(0.52, 1, 0))
		end
	elseif messageType == "CrewCmd_PlaceSwapped" and Network and Network:is_server() then
		local dep_id, x, y, z, yaw, pitch, roll = tostring(data):match("^([^;]+);([%-%d%.]+);([%-%d%.]+);([%-%d%.]+);([%-%d%.]+);([%-%d%.]+);([%-%d%.]+)$")
		if dep_id and x and y and z then
			local pos = Vector3(tonumber(x), tonumber(y), tonumber(z))
			local rot = Rotation(tonumber(yaw) or 0, tonumber(pitch) or 0, tonumber(roll) or 0)
			if dep_id == "trip_mine" and TripMineBase then
				TripMineBase.spawn(pos, rot, false, sender)
			else
				CrewDeployables:spawn_deployable(dep_id, pos, rot, sender)
			end
		end
	elseif messageType == "CrewCmd_Notify" and sender == 1 and Network and Network:is_client() then
		CrewDeployables:notify(tostring(data))
	end
end)

CrewDeployables:load_settings()
CrewDeployables:reset_charges()
