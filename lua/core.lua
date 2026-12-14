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
CrewDeployables.MAX_STOCK = 20
CrewDeployables.DEFAULT_STOCK = 10
CrewDeployables.RESTOCK_UNIT_COST_BASIC = {
	[1] = 12000,
	[2] = 25000,
	[3] = 50000
}
CrewDeployables.RESTOCK_UNIT_COST_TACTICAL = {
	[1] = 30000,
	[2] = 60000,
	[3] = 100000
}
CrewDeployables.TACTICAL_STOCK_IDS = {
	trip_mine = true,
	ecm_jammer = true,
	sentry_gun = true,
	sentry_gun_silent = true
}

CrewDeployables.UPGRADE_DEFS = {
	doctor_bag = {
		name = "Bolsa Medica",
		levels = {
			[1] = { cost = 0,        charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 bolsa, 2 cargas de cura" },
			[2] = { cost = 2500000,  charges = 1, upgrade_lvl = 1, desc = "Nv.2 (Combat Doctor): 1 bolsa, 4 cargas de cura" },
			[3] = { cost = 9000000,  charges = 2, upgrade_lvl = 2, desc = "Nv.3 (Aced): 2 bolsas por bot, 4 cargas cada" }
		}
	},
	ammo_bag = {
		name = "Bolsa de Municao",
		levels = {
			[1] = { cost = 0,        charges = 1, upgrade_lvl = 0, bullet_storm = 0, desc = "Nv.1 (Padrao): 1 bolsa, 200% de municao" },
			[2] = { cost = 2500000,  charges = 1, upgrade_lvl = 1, bullet_storm = 0, desc = "Nv.2 (Extra Lead): 1 bolsa, 400% de municao" },
			[3] = { cost = 9000000,  charges = 2, upgrade_lvl = 2, bullet_storm = 1, desc = "Nv.3 (Aced + Bulletstorm): 2 bolsas, 600% municao" }
		}
	},
	grenade_crate = {
		name = "Ordnance Bag",
		levels = {
			[1] = { cost = 0,        charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 Ordnance Bag padrao" },
			[2] = { cost = 2500000,  charges = 1, upgrade_lvl = 1, desc = "Nv.2 (Reforcada): 1 Ordnance Bag com carga extra" },
			[3] = { cost = 8500000,  charges = 2, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 2 Ordnance Bags por bot com carga maxima" }
		}
	},
	first_aid_kit = {
		name = "First Aid Kit",
		levels = {
			[1] = { cost = 0,        charges = 4,  upgrade_lvl = 0, desc = "Nv.1 (Padrao): 4 kits por bot" },
			[2] = { cost = 1800000,  charges = 7,  upgrade_lvl = 1, desc = "Nv.2 (Uppers): 7 kits por bot + reducao de dano" },
			[3] = { cost = 6500000,  charges = 14, upgrade_lvl = 2, desc = "Nv.3 (Uppers Aced): 14 kits + auto-reanimacao" }
		}
	},
	sentry_gun = {
		name = "Sentry Gun",
		levels = {
			[1] = { cost = 0,        charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 Sentry Gun por bot" },
			[2] = { cost = 3500000,  charges = 1, upgrade_lvl = 1, desc = "Nv.2 (Reforcada): 1 Sentry Gun reforcada por bot" },
			[3] = { cost = 12000000, charges = 2, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 2 Sentry Guns por bot" }
		}
	},
	sentry_gun_silent = {
		name = "Sentry Silenciada",
		levels = {
			[1] = { cost = 0,        charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 Sentry Silenciada por bot" },
			[2] = { cost = 3500000,  charges = 1, upgrade_lvl = 1, desc = "Nv.2 (Reforcada): 1 Sentry Silenciada reforcada por bot" },
			[3] = { cost = 12000000, charges = 2, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 2 Sentries Silenciadas por bot" }
		}
	},
	trip_mine = {
		name = "Minas / C4",
		levels = {
			[1] = { cost = 0,        charges = 4, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 4 Minas / C4 por bot" },
			[2] = { cost = 3000000,  charges = 6, upgrade_lvl = 1, desc = "Nv.2 (More Firepower): 6 Minas / C4 por bot" },
			[3] = { cost = 10000000, charges = 8, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 8 Minas / C4 por bot" }
		}
	},
	ecm_jammer = {
		name = "ECM Jammer",
		levels = {
			[1] = { cost = 0,        charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 ECM Jammer por bot" },
			[2] = { cost = 2000000,  charges = 1, upgrade_lvl = 1, desc = "Nv.2 (Specialist): 1 ECM Jammer estendido por bot" },
			[3] = { cost = 7500000,  charges = 2, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 2 ECM Jammers por bot" }
		}
	},
	bodybags_bag = {
		name = "Bolsa de Body Bags",
		levels = {
			[1] = { cost = 0,        charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 Bolsa de Body Bags por bot" },
			[2] = { cost = 1500000,  charges = 1, upgrade_lvl = 1, desc = "Nv.2 (Reforcada): 1 Bolsa de Body Bags reforcada" },
			[3] = { cost = 5000000,  charges = 2, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 2 Bolsas de Body Bags por bot" }
		}
	},
	armor_kit = {
		name = "Armor Bag",
		levels = {
			[1] = { cost = 0,        charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 Armor Bag por bot" },
			[2] = { cost = 1500000,  charges = 1, upgrade_lvl = 1, desc = "Nv.2 (Reforcada): 1 Armor Bag reforcada" },
			[3] = { cost = 5000000,  charges = 2, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 2 Armor Bags por bot" }
		}
	},
	spy_camera = {
		name = "Camera Espia",
		levels = {
			[1] = { cost = 0,        charges = 1, upgrade_lvl = 0, desc = "Nv.1 (Padrao): 1 Camera Espia por bot" },
			[2] = { cost = 1500000,  charges = 2, upgrade_lvl = 1, desc = "Nv.2 (Avancada): 2 Cameras Espias por bot" },
			[3] = { cost = 5500000,  charges = 4, upgrade_lvl = 2, desc = "Nv.3 (Maximo): 4 Cameras Espias por bot" }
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
	},
	stock = {
		doctor_bag = 10,
		ammo_bag = 10,
		grenade_crate = 10,
		first_aid_kit = 10,
		sentry_gun = 10,
		sentry_gun_silent = 10,
		trip_mine = 10,
		ecm_jammer = 10,
		bodybags_bag = 10,
		armor_kit = 10,
		spy_camera = 10
	},
	bot_throwables = {
		[1] = "none",
		[2] = "none",
		[3] = "none"
	}
}

CrewDeployables.BOT_THROWABLE_ORDER = {
	"poison_gas_grenade",
	"wpn_gre_electric",
	"smoke_screen_grenade",
	"concussion"
}

CrewDeployables.BOT_THROWABLES = {
	poison_gas_grenade = {
		id = "poison_gas_grenade",
		name = "Granada Manticore-6",
		desc = "Granada nao letal de gas atordoante/venenoso que incapacita e enfraquece grupos de inimigos.",
		cooldown = 28,
		charges = 3
	},
	wpn_gre_electric = {
		id = "wpn_gre_electric",
		name = "Granada X1-ZAPer",
		desc = "Granada eletrica nao letal que eletrocuta e imobiliza inimigos em area.",
		cooldown = 24,
		charges = 4
	},
	smoke_screen_grenade = {
		id = "smoke_screen_grenade",
		name = "Granada de Fumaca",
		desc = "Cria uma cortina de fumaca tatica que reduz a precisao inimiga e protege aliados.",
		cooldown = 35,
		charges = 3
	},
	concussion = {
		id = "concussion",
		name = "Granada de Atordoamento",
		desc = "Explosao de concussao nao letal que atordoa e desorienta inimigos proximos.",
		cooldown = 20,
		charges = 4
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
				elseif k == "stock" and type(v) == "table" then
					self.settings.stock = self.settings.stock or {}
					for sk, sv in pairs(v) do
						self.settings.stock[sk] = math.clamp(tonumber(sv) or self.MAX_STOCK, 0, self.MAX_STOCK)
					end
				elseif k == "bot_throwables" and type(v) == "table" then
					self.settings.bot_throwables = self.settings.bot_throwables or {}
					for idx = 1, 3 do
						local tv = v[idx] or v[tostring(idx)]
						if tv and (tv == "none" or self.BOT_THROWABLES[tv]) then
							self.settings.bot_throwables[idx] = tv
						end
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

function CrewDeployables:get_stock(deploy_id)
	self.settings.stock = self.settings.stock or {}
	if self.settings.stock[deploy_id] == nil then
		self.settings.stock[deploy_id] = self.DEFAULT_STOCK or 10
	end
	return math.clamp(tonumber(self.settings.stock[deploy_id]) or (self.DEFAULT_STOCK or 10), 0, self.MAX_STOCK)
end

function CrewDeployables:consume_stock(deploy_id, amount)
	if not deploy_id or not self.UPGRADE_DEFS[deploy_id] then
		return true
	end
	local cur = self:get_stock(deploy_id)
	if cur <= 0 then
		return false
	end
	self.settings.stock[deploy_id] = math.max(0, cur - (amount or 1))
	self:save_settings()
	return true
end

function CrewDeployables:get_restock_unit_cost(deploy_id)
	local lvl = self:get_upgrade_level(deploy_id)
	local tbl = (self.TACTICAL_STOCK_IDS and self.TACTICAL_STOCK_IDS[deploy_id])
		and self.RESTOCK_UNIT_COST_TACTICAL
		or self.RESTOCK_UNIT_COST_BASIC
	return (tbl and tbl[lvl]) or 10000
end

function CrewDeployables:get_restock_full_cost(deploy_id)
	local missing = math.max(0, self.MAX_STOCK - self:get_stock(deploy_id))
	return missing * self:get_restock_unit_cost(deploy_id), missing
end

function CrewDeployables:restock_item(deploy_id)
	local cost, missing = self:get_restock_full_cost(deploy_id)
	if missing <= 0 then
		return false, 0
	end
	local cash = managers.money and managers.money:total() or 0
	if cash < cost then
		return false, cost
	end
	managers.money:deduct_from_spending(cost)
	self.settings.stock[deploy_id] = self.MAX_STOCK
	self:save_settings()
	return true, cost
end

function CrewDeployables:get_total_restock_cost()
	local total = 0
	local missing_items = 0
	for id, _ in pairs(self.UPGRADE_DEFS) do
		local cost, missing = self:get_restock_full_cost(id)
		if missing > 0 then
			total = total + cost
			missing_items = missing_items + 1
		end
	end
	return total, missing_items
end

function CrewDeployables:restock_all()
	local total, missing_items = self:get_total_restock_cost()
	if missing_items <= 0 then
		return false, 0
	end
	local cash = managers.money and managers.money:total() or 0
	if cash < total then
		return false, total
	end
	managers.money:deduct_from_spending(total)
	for id, _ in pairs(self.UPGRADE_DEFS) do
		self.settings.stock[id] = self.MAX_STOCK
	end
	self:save_settings()
	return true, total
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
	if managers.menu and managers.menu.open_node then
		local active_menu = managers.menu:active_menu()
		local has_node = active_menu and active_menu.logic and active_menu.logic._data and active_menu.logic._data._nodes and active_menu.logic._data._nodes["crew_commander_shop"]
		if has_node then
			managers.menu:open_node("crew_commander_shop")
			return
		end
	end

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
	self._charges_initialized = true
	self._dropped_bag_keys = {}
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
	self._throwable_charges = {}
	self._throwable_cd = {}
	self._throwable_tick_t = 0
	for i = 1, 3 do
		local tid = self:get_bot_throwable(i)
		local def = self.BOT_THROWABLES[tid]
		self._throwable_charges[i] = def and def.charges or 0
		self._throwable_cd[i] = -100
		if def and self._ensure_projectile_loaded then
			self:_ensure_projectile_loaded(tid)
		end
	end
	self.bot_equipment = {}
	self._bot_swapped_or_used = {}
	self._pending_deploys = {}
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
	local used_indices = {}
	if managers.criminals and managers.blackmarket and managers.blackmarket._global and managers.blackmarket._global._preferred_henchmen then
		local char_name = managers.criminals:character_name_by_unit(bot_unit)
		if char_name then
			for i = 1, 3 do
				if managers.blackmarket._global._preferred_henchmen[i] == char_name then
					return i
				end
			end
		end
		for _, b in ipairs(self:get_bot_list()) do
			local cn = alive(b) and managers.criminals:character_name_by_unit(b)
			if cn then
				for i = 1, 3 do
					if managers.blackmarket._global._preferred_henchmen[i] == cn then
						used_indices[i] = true
					end
				end
			end
		end
	end
	for idx, b in ipairs(self:get_bot_list()) do
		if b == bot_unit then
			if not used_indices[idx] then
				return idx
			end
			for free_i = 1, 3 do
				if not used_indices[free_i] then
					return free_i
				end
			end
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

function CrewDeployables:apply_player_equipment(dep_id, amount, target_slot)
	local pm = managers.player
	if not pm then
		return
	end
	pm._equipment = pm._equipment or { selections = {} }
	pm._equipment.selections = pm._equipment.selections or {}
	local slot = target_slot or pm._equipment.selected_index or 1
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
		local amt_tbl = { Application:digest_value(amount, true) }
		if dep_id == "trip_mine" then
			-- Slot 2 guarda a quantidade de Shaped Charges (C4 para portas/cofres)
			amt_tbl[2] = Application:digest_value(amount, true)
		end
		if not pm._equipment.selections[slot] then
			pm._equipment.selections[slot] = {
				equipment = dep_id,
				amount = amt_tbl,
				icon = eq_td and eq_td.icon,
				use_function_name = eq_td and eq_td.use_function_name
			}
		else
			pm._equipment.selections[slot].equipment = dep_id
			pm._equipment.selections[slot].amount = amt_tbl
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
	if b_id ~= "none" and b_amount > 0 and self.UPGRADE_DEFS[b_id] and self:get_stock(b_id) <= 0 then
		self:notify("Estoque de " .. self:get_deployable_label(b_id) .. " esgotado! Reabasteca na Loja.", Color.red)
		return false
	end
	if (b_id == "none" or b_amount <= 0) and (not p_id or p_id == "none" or p_amount <= 0) then
		self:notify("Nem voce nem o bot possuem equipamentos com carga para trocar.", Color.yellow)
		return false
	end

	self:apply_player_equipment(b_id, b_amount)
	if b_id ~= "none" and b_amount > 0 then
		self:consume_stock(b_id, 1)
	end
	self._bot_swapped_or_used = self._bot_swapped_or_used or {}
	self._bot_swapped_or_used[idx] = true
	self.bot_equipment[idx] = { id = p_id or "none", amount = p_amount }

	if DEPLOYABLE_TO_IDX[p_id] then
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
	elseif deploy_id == "grenade_crate" then
		local unit
		if GrenadeCrateDeployableBase then
			unit = GrenadeCrateDeployableBase.spawn(pos, rot, upg, peer_id)
		elseif GrenadeCrateBase then
			unit = GrenadeCrateBase.spawn(pos, rot, upg, peer_id)
		end
		if unit then
			self:refill_bot_throwables(2)
		end
		return unit
	elseif deploy_id == "first_aid_kit" and FirstAidKitBase then
		return FirstAidKitBase.spawn(pos, rot, upg, peer_id)
	elseif deploy_id == "ecm_jammer" and ECMJammerBase then
		return ECMJammerBase.spawn(pos, rot, 1, managers.player and managers.player:player_unit(), peer_id)
	elseif deploy_id == "bodybags_bag" and BodyBagsBagBase then
		return BodyBagsBagBase.spawn(pos, rot, 0, peer_id)
	elseif deploy_id == "trip_mine" and TripMineBase then
		return TripMineBase.spawn(pos, rot, true, peer_id)
	elseif (deploy_id == "sentry_gun" or deploy_id == "sentry_gun_silent") and SentryGunBase then
		local unit_idx = (deploy_id == "sentry_gun_silent") and 2 or 1
		local unit = SentryGunBase.spawn(managers.player and managers.player:player_unit(), pos, rot, peer_id, false, unit_idx)
		if alive(unit) and unit:base() then
			if upg >= 1 and unit:base().enable_shield and not unit:base():has_shield() then
				unit:base():enable_shield()
			end
			if upg >= 2 and unit:weapon() and unit:weapon()._ammo_total then
				unit:weapon():set_ammo(math.floor(unit:weapon()._ammo_total * 1.5))
			end
		end
		return unit
	elseif deploy_id == "spy_camera" and SpyCameraBase then
		local player = managers.player and managers.player:player_unit()
		local unit = SpyCameraBase.spawn(pos, rot, player, peer_id)
		if alive(unit) and unit:base() and unit:base().link_attachment then
			unit:base():link_attachment()
		end
		return unit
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

	if not self._charges_initialized or not next(self.bot_equipment) then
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

	local best_idx, best_unit, best_dis, best_dep_id
	local depleted_name = nil
	for _, unit in ipairs(bots) do
		if alive(unit) then
			local info, idx = self:get_bot_equipment_info(unit)
			local dep_id = (info and info.id) or "none"
			local rem = (idx and DEPLOYABLE_TO_IDX[dep_id]) and (self.remaining[idx] or (info and info.amount) or 0) or 0
			if idx and rem > 0 and dep_id ~= "none" then
				if self:get_stock(dep_id) <= 0 then
					depleted_name = self:get_deployable_label(dep_id)
				else
					local dmg = unit:character_damage()
					if not dmg or (not dmg:arrested() and not dmg:bleed_out() and not dmg:fatal()) then
						local dis = mvector3.distance(unit:position(), target_pos)
						if not best_dis or dis < best_dis then
							best_idx = idx
							best_unit = unit
							best_dis = dis
							best_dep_id = dep_id
						end
					end
				end
			end
		end
	end

	if not best_idx or not best_dep_id then
		if depleted_name then
			self:notify("Estoque de " .. depleted_name .. " esgotado! Reabasteca na Loja.", Color.red, sender_peer_id)
		else
			self:notify("Nenhum bot livre possui cargas restantes.", Color.yellow, sender_peer_id)
		end
		return
	end

	local lvl = self:get_upgrade_level(best_dep_id)
	local peer_id = sender_peer_id or (managers.network and managers.network:session() and managers.network:session():local_peer() and managers.network:session():local_peer():id()) or 1
	local rot = Rotation(yaw or 0, 0, 0)

	local spawned = self:spawn_deployable(best_dep_id, target_pos, rot, peer_id)
	if spawned then
		self.remaining[best_idx] = (self.remaining[best_idx] or 1) - 1
		if self.bot_equipment[best_idx] then
			self.bot_equipment[best_idx].amount = self.remaining[best_idx]
		end
		self:consume_stock(best_dep_id, 1)
		if best_unit:sound() then
			best_unit:sound():say("r03x_sin", true)
		end
		local left_stock = self:get_stock(best_dep_id)
		self:notify(string.format("Bot %d colocou %s Nv.%d (%d restante | Estoque: %d/%d).", best_idx, self:get_deployable_label(best_dep_id), lvl, self.remaining[best_idx], left_stock, self.MAX_STOCK), Color(0.52, 1, 0), sender_peer_id)
	end
end

CrewDeployables._pending_deploys = CrewDeployables._pending_deploys or {}

function CrewDeployables:get_bot_unit_by_index(bot_idx)
	local bots = self:get_bot_list()
	for _, b in ipairs(bots) do
		if alive(b) and self:get_bot_index(b) == bot_idx then
			return b
		end
	end
	return bots[bot_idx]
end

function CrewDeployables:_get_bot_display_name(bot_unit, idx)
	local label = string.format("Bot %d", idx)
	if alive(bot_unit) and managers.criminals and managers.criminals.character_name_by_unit then
		local char_name = managers.criminals:character_name_by_unit(bot_unit)
		if char_name and char_name ~= "" then
			local display_name = char_name
			if managers.localization and managers.localization:exists("menu_" .. char_name) then
				display_name = managers.localization:text("menu_" .. char_name)
			end
			label = string.format("Bot %d (%s)", idx, display_name)
		end
	end
	return label
end

function CrewDeployables:_get_bot_portrait(bot_unit)
	local char_name = alive(bot_unit) and managers.criminals and managers.criminals.character_name_by_unit and managers.criminals:character_name_by_unit(bot_unit)
	if char_name and char_name ~= "" and tweak_data.blackmarket and tweak_data.blackmarket.get_character_icon then
		return tweak_data.blackmarket:get_character_icon(char_name)
	end
	return nil
end

function CrewDeployables:get_deployable_icon(dep_id)
	local td = dep_id and dep_id ~= "none" and tweak_data.blackmarket and tweak_data.blackmarket.deployables and tweak_data.blackmarket.deployables[dep_id]
	if not td then
		return nil
	end
	local guis_catalog = "guis/"
	if td.texture_bundle_folder then
		guis_catalog = guis_catalog .. "dlcs/" .. tostring(td.texture_bundle_folder) .. "/"
	end
	return guis_catalog .. "textures/pd2/blackmarket/icons/deployables/" .. dep_id
end

function CrewDeployables:open_deploy_request_modal()
	if managers.system_menu and managers.system_menu:is_active() then
		return
	end
	if not next(self.bot_equipment) then
		self:reset_charges()
	end

	if CrewCommanderBotModal then
		local cards = {}
		for idx = 1, 3 do
			local bot = self:get_bot_unit_by_index(idx)
			local char_label = self:_get_bot_display_name(bot, idx)
			local dep_id = "none"
			local rem = 0

			if alive(bot) then
				local info = self:get_bot_equipment_info(bot)
				dep_id = (info and info.id) or "none"
				rem = DEPLOYABLE_TO_IDX[dep_id] and (self.remaining[idx] or (info and info.amount) or 0) or ((info and info.amount) or 0)
			elseif self.bot_equipment[idx] then
				dep_id = self.bot_equipment[idx].id or "none"
				rem = DEPLOYABLE_TO_IDX[dep_id] and (self.remaining[idx] or self.bot_equipment[idx].amount or 0) or (self.bot_equipment[idx].amount or 0)
			end

			local dep_label = self:get_deployable_label(dep_id)
			local stock_str = (dep_id ~= "none" and self.UPGRADE_DEFS[dep_id]) and string.format(" | Est: %d/%d", self:get_stock(dep_id), self.MAX_STOCK) or ""
			local is_ready = alive(bot) and dep_id ~= "none" and rem > 0
			local action_lbl = self.EXTRA_DEPLOYABLES[dep_id] and "Clique para TROCAR" or "Clique para COLOCAR"
			local bot_idx = idx

			local proj_id = self:get_bot_throwable(idx)
			local t_def = proj_id and self.BOT_THROWABLES and self.BOT_THROWABLES[proj_id]
			local t_charges = (self._throwable_charges and self._throwable_charges[idx]) or 0
			local f_icon = t_def and self:get_throwable_icon(proj_id) or nil
			local f_text = t_def and string.format("%s (x%d)", t_def.name, t_charges) or nil

			table.insert(cards, {
				bot_idx = idx,
				hotkey = tostring(idx),
				portrait = self:_get_bot_portrait(bot),
				icon = self:get_deployable_icon(dep_id),
				display_name = char_label,
				line1 = not alive(bot) and "Indisponivel" or dep_label,
				line2 = not alive(bot) and "" or (rem <= 0 and ("Sem cargas" .. stock_str) or string.format("Cargas: x%d%s\n%s", rem, stock_str, action_lbl)),
				footer_icon = f_icon,
				footer_text = f_text,
				active = is_ready,
				enabled = is_ready,
				on_click = function()
					self:request_bot_deploy_at_player(bot_idx)
				end
			})
		end

		CrewCommanderBotModal:show({
			title = "SOLICITAR EQUIPAMENTO DO BOT (F2)",
			subtitle = "Escolha o bot para colocar a bolsa na sua posicao ou trocar equipamento:",
			cards = cards,
			actions = {
				{ text = "Cancelar", hotkey = "esc", callback = function() end }
			}
		})
		return
	end

	local lines = { "Selecione qual bot deve entregar ou colocar o equipamento:" }
	local options = {}

	for idx = 1, 3 do
		local bot = self:get_bot_unit_by_index(idx)
		local char_label = self:_get_bot_display_name(bot, idx)
		local dep_id = "none"
		local rem = 0

		if alive(bot) then
			local info = self:get_bot_equipment_info(bot)
			dep_id = (info and info.id) or "none"
			if DEPLOYABLE_TO_IDX[dep_id] then
				rem = self.remaining[idx] or (info and info.amount) or 0
			else
				rem = (info and info.amount) or 0
			end
		elseif self.bot_equipment[idx] then
			dep_id = self.bot_equipment[idx].id or "none"
			rem = DEPLOYABLE_TO_IDX[dep_id] and (self.remaining[idx] or self.bot_equipment[idx].amount or 0) or (self.bot_equipment[idx].amount or 0)
		end

		local dep_label = self:get_deployable_label(dep_id)
		local stock_str = ""
		if dep_id ~= "none" and self.UPGRADE_DEFS[dep_id] then
			stock_str = string.format(" | Estoque: %d/%d", self:get_stock(dep_id), self.MAX_STOCK)
		end

		local action_tag = ""
		if dep_id ~= "none" and rem > 0 then
			action_tag = self.EXTRA_DEPLOYABLES[dep_id] and " [Trocar]" or " [Colocar]"
		end

		if not alive(bot) then
			table.insert(lines, string.format("%s: [Indisponivel]", char_label))
		elseif dep_id == "none" or rem <= 0 then
			table.insert(lines, string.format("%s: %s (x0)%s", char_label, dep_label, stock_str))
		else
			table.insert(lines, string.format("%s: %s (x%d%s)%s", char_label, dep_label, rem, stock_str, action_tag))
		end

		local bot_idx = idx
		local btn_text
		if not alive(bot) then
			btn_text = string.format("%s - Indisponivel", char_label)
		elseif dep_id == "none" or rem <= 0 then
			btn_text = string.format("%s - Sem cargas", char_label)
		else
			local short_stock = (dep_id ~= "none" and self.UPGRADE_DEFS[dep_id]) and string.format(" | Est: %d", self:get_stock(dep_id)) or ""
			btn_text = string.format("%s - %s (x%d%s)", char_label, dep_label, rem, short_stock)
		end

		table.insert(options, {
			text = btn_text,
			callback = function()
				self:request_bot_deploy_at_player(bot_idx)
			end
		})
	end

	table.insert(options, {
		text = "Cancelar",
		is_cancel_button = true
	})

	QuickMenu:new(
		"Solicitar Equipamento do Bot",
		table.concat(lines, "\n"),
		options,
		true
	)
end

function CrewDeployables:_restore_bot_after_deploy(bot_unit, requester_unit, saved_keeper_state)
	if not alive(bot_unit) then
		return
	end
	local brain = bot_unit:brain()
	if not brain then
		return
	end
	if saved_keeper_state then
		brain:set_objective(saved_keeper_state)
	elseif alive(requester_unit) then
		brain:set_objective({
			type = "follow",
			scan = true,
			follow_unit = requester_unit
		})
	end
end

function CrewDeployables:_execute_bot_deploy(bot_unit, bot_idx, deploy_id, target_pos, yaw, peer_id, requester_unit, saved_keeper_state)
	local rem = self.remaining[bot_idx] or 0
	if rem <= 0 then
		self:notify(string.format("Bot %d nao possui cargas restantes.", bot_idx), Color.yellow, peer_id)
		self:_restore_bot_after_deploy(bot_unit, requester_unit, saved_keeper_state)
		return false
	end
	if self:get_stock(deploy_id) <= 0 then
		self:notify("Estoque de " .. self:get_deployable_label(deploy_id) .. " esgotado! Reabasteca na Loja.", Color.red, peer_id)
		self:_restore_bot_after_deploy(bot_unit, requester_unit, saved_keeper_state)
		return false
	end

	local rot = Rotation(yaw or 0, 0, 0)
	local spawned = self:spawn_deployable(deploy_id, target_pos, rot, peer_id)
	if spawned then
		self.remaining[bot_idx] = rem - 1
		if self.bot_equipment[bot_idx] then
			self.bot_equipment[bot_idx].amount = self.remaining[bot_idx]
		end
		self:consume_stock(deploy_id, 1)
		if alive(bot_unit) and bot_unit:sound() then
			bot_unit:sound():say("r03x_sin", true)
		end
		local lvl = self:get_upgrade_level(deploy_id)
		local left_stock = self:get_stock(deploy_id)
		self:notify(string.format("Bot %d colocou %s Nv.%d (%d restante | Estoque: %d/%d).", bot_idx, self:get_deployable_label(deploy_id), lvl, self.remaining[bot_idx], left_stock, self.MAX_STOCK), Color(0.52, 1, 0), peer_id)
	end
	self:_restore_bot_after_deploy(bot_unit, requester_unit, saved_keeper_state)
	return spawned ~= nil
end

function CrewDeployables:request_bot_deploy_at_player(bot_idx, remote_pos, remote_yaw, sender_peer_id, requester_unit)
	local bot_unit = self:get_bot_unit_by_index(bot_idx)
	if not alive(bot_unit) then
		self:notify(string.format("Bot %d nao esta disponivel na partida.", bot_idx), Color.yellow, sender_peer_id)
		return false
	end

	local bot_eq = self:get_bot_equipment_info(bot_unit)
	local dep_id = (bot_eq and bot_eq.id) or "none"
	if dep_id == "none" then
		self:notify(string.format("Bot %d nao possui equipamento configurado.", bot_idx), Color.yellow, sender_peer_id)
		return false
	end

	-- Equipamentos extras (ECM, C4, Sentry, etc.) fazem troca direta com o jogador (mesmo fluxo do segurar F)
	if self.EXTRA_DEPLOYABLES[dep_id] then
		return self:swap_equipment_with_bot(bot_unit)
	end

	-- Ground deployables (doctor_bag, ammo_bag, grenade_crate, first_aid_kit)
	if Network and Network:is_client() then
		local player = managers.player and managers.player:player_unit()
		if not alive(player) then
			return false
		end
		local target_pos = player:position()
		local yaw = player:camera() and player:camera():rotation():yaw() or player:rotation():yaw()
		if LuaNetworking and LuaNetworking.SendToPeer then
			LuaNetworking:SendToPeer(1, "CrewCmd_DeployBot", string.format("%d,%.2f,%.2f,%.2f,%.2f", bot_idx, target_pos.x, target_pos.y, target_pos.z, yaw))
			return true
		end
		return false
	end

	local player = alive(requester_unit) and requester_unit or (managers.player and managers.player:player_unit())
	if not alive(player) and not remote_pos then
		return false
	end

	if not self._charges_initialized or not next(self.bot_equipment) then
		self:reset_charges()
	end

	local rem = self.remaining[bot_idx] or 0
	if rem <= 0 then
		self:notify(string.format("Bot %d nao possui cargas restantes.", bot_idx), Color.yellow, sender_peer_id)
		return false
	end
	if self:get_stock(dep_id) <= 0 then
		self:notify("Estoque de " .. self:get_deployable_label(dep_id) .. " esgotado! Reabasteca na Loja.", Color.red, sender_peer_id)
		return false
	end

	local dmg = bot_unit:character_damage()
	if dmg and ((dmg.arrested and dmg:arrested()) or (dmg.bleed_out and dmg:bleed_out()) or (dmg.fatal and dmg:fatal()) or (dmg.need_revive and dmg:need_revive())) then
		self:notify(string.format("Bot %d esta incapacitado no momento.", bot_idx), Color.yellow, sender_peer_id)
		return false
	end

	local target_pos = remote_pos and mvector3.copy(remote_pos) or mvector3.copy(player:position())
	local yaw = remote_yaw or (player:camera() and player:camera():rotation():yaw()) or player:rotation():yaw()
	local peer_id = sender_peer_id or (managers.network and managers.network:session() and managers.network:session():local_peer() and managers.network:session():local_peer():id()) or 1

	local bot_key = bot_unit:key()
	local existing = self._pending_deploys[bot_key]
	local saved_keeper_state = existing and existing.saved_keeper_state or nil

	if not saved_keeper_state then
		local ub = bot_unit:base()
		if ub and ub.kpr_is_keeper and ub.kpr_keep_position and (ub.kpr_mode or 1) ~= 1 and _G.Keepers and Keepers.make_restore_keeper_state_objective then
			saved_keeper_state = Keepers:make_restore_keeper_state_objective(bot_unit)
			if saved_keeper_state and saved_keeper_state.kpr_keep_position then
				saved_keeper_state.kpr_keep_position = mvector3.copy(saved_keeper_state.kpr_keep_position)
			end
		end
	end

	-- Se o bot ja estiver proximo ao jogador, coloca imediatamente
	if mvector3.distance(bot_unit:position(), target_pos) <= 220 then
		self._pending_deploys[bot_key] = nil
		return self:_execute_bot_deploy(bot_unit, bot_idx, dep_id, target_pos, yaw, peer_id, player, saved_keeper_state)
	end

	-- Libera estado de Keepers e ordena o bot ir ate a posicao do jogador
	local ub = bot_unit:base()
	if ub and ub.kpr_is_keeper and _G.Keepers and Keepers.send_state and Keepers.get_lua_networking_text then
		Keepers:send_state(bot_unit, Keepers:get_lua_networking_text(peer_id, bot_unit, 1), false)
	end

	local brain = bot_unit:brain()
	if brain then
		if alive(player) then
			brain:set_objective({
				type = "follow",
				scan = true,
				follow_unit = player,
				interrupt_dis = 0,
				interrupt_health = 0
			})
		elseif managers.navigation then
			local nav_seg = managers.navigation:get_nav_seg_from_pos(target_pos)
			brain:set_objective({
				type = "defend_area",
				nav_seg = nav_seg,
				pos = target_pos,
				scan = true,
				interrupt_dis = 0,
				interrupt_health = 0
			})
		end
	end

	local now = (TimerManager and TimerManager:game():time()) or 0
	self._pending_deploys[bot_key] = {
		bot_unit = bot_unit,
		bot_idx = bot_idx,
		deploy_id = dep_id,
		target_pos = target_pos,
		yaw = yaw,
		peer_id = peer_id,
		requester_unit = player,
		saved_keeper_state = saved_keeper_state,
		start_t = now,
		timeout_t = now + 8.0
	}

	if bot_unit:sound() then
		bot_unit:sound():say("r03x_sin", true)
	end
	self:notify(string.format("Bot %d esta indo ate voce para colocar %s.", bot_idx, self:get_deployable_label(dep_id)), Color(0.52, 1, 0), sender_peer_id)
	return true
end

function CrewDeployables:update_pending_deploys(t)
	if not Network or not Network:is_server() then
		return
	end
	if not self._pending_deploys or not next(self._pending_deploys) then
		return
	end

	local now = t or (TimerManager and TimerManager:game():time()) or 0
	for bot_key, task in pairs(self._pending_deploys) do
		local bot = task.bot_unit
		if not alive(bot) then
			self._pending_deploys[bot_key] = nil
		else
			local dmg = bot:character_damage()
			if dmg and ((dmg.arrested and dmg:arrested()) or (dmg.bleed_out and dmg:bleed_out()) or (dmg.fatal and dmg:fatal()) or (dmg.need_revive and dmg:need_revive()) or (dmg.dead and dmg:dead())) then
				self._pending_deploys[bot_key] = nil
				self:notify(string.format("Bot %d foi incapacitado antes de colocar o equipamento.", task.bot_idx), Color.yellow, task.peer_id)
				self:_restore_bot_after_deploy(bot, task.requester_unit, task.saved_keeper_state)
			else
				local dist = mvector3.distance(bot:position(), task.target_pos)
				if dist <= 220 or now >= task.timeout_t then
					self._pending_deploys[bot_key] = nil
					self:_execute_bot_deploy(bot, task.bot_idx, task.deploy_id, task.target_pos, task.yaw, task.peer_id, task.requester_unit, task.saved_keeper_state)
				end
			end
		end
	end
end

CrewDeployables.bag_collectors = CrewDeployables.bag_collectors or {}
CrewDeployables._active_collector_bot = nil

function CrewDeployables:is_bag_collector(unit)
	return alive(unit) and self.bag_collectors and self.bag_collectors[unit:key()] ~= nil
end

function CrewDeployables:is_bag_loot_unit(int_unit)
	if not alive(int_unit) or int_unit:slot() == 14 then
		return false
	end
	if self._dropped_bag_keys and self._dropped_bag_keys[int_unit:key()] then
		return false
	end
	local inter = int_unit:interaction()
	if not inter or not inter:active() or inter:disabled() then
		return false
	end
	local td = inter.tweak_data or ""
	if td == "" or td == "carry_drop" or td:match("carry_drop$") or td == "revive" or td == "free" or td == "intimidate" or td == "hostage_trade" then
		return false
	end
	-- Ignora bolsas ja empacotadas no chao (gen_pku_lootbag / CarryInteractionExt ja dropado)
	if CarryInteractionExt and getmetatable(inter) == CarryInteractionExt then
		local cd = int_unit:carry_data()
		if cd and cd.latest_peer_id and (cd:latest_peer_id() or 0) > 0 then
			return false
		end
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

function CrewDeployables:stop_bag_collection(bot_unit, reason, silent)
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

	if not silent then
		if reason == "completed" then
			self:notify("Recolhimento de bags concluido! Todas as pilhas foram empacotadas.", Color(0.52, 1, 0), state.sender_peer_id)
		elseif reason == "cancelled" then
			self:notify("Modo recolhimento de bags desativado.", Color.yellow, state.sender_peer_id)
		end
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
		if self:is_bag_loot_unit(int_unit) and not state.failed_units[int_unit:key()] then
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

function CrewDeployables:_is_bot_free(b)
	if not alive(b) then
		return false
	end
	local dmg = b:character_damage()
	if dmg and ((dmg.arrested and dmg:arrested()) or (dmg.bleed_out and dmg:bleed_out()) or (dmg.fatal and dmg:fatal()) or (dmg.need_revive and dmg:need_revive()) or (dmg.dead and dmg:dead())) then
		return false
	end
	local brain = b:brain()
	local obj = brain and brain:objective()
	if obj and (obj.type == "revive" or obj.type == "act") then
		return false
	end
	return true
end

function CrewDeployables:_start_bag_collection(target_bot, player, sender_peer_id, silent)
	if not alive(target_bot) or not alive(player) then
		return false
	end
	if not _G.Keepers or not Keepers.is_unit_interactable or not Keepers.get_special_objective then
		if not silent then
			self:notify("Keepers nao encontrado.", Color.red, sender_peer_id)
		end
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
	if not silent then
		self:notify("Modo recolhimento de bags ativado! Empacotando e jogando bolsas no chao.", Color(0.52, 1, 0), sender_peer_id)
	end
	self:dispatch_next_bag_loot(target_bot)
	return true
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

	if alive(preferred_bot) then
		if self.bag_collectors[preferred_bot:key()] then
			self:stop_bag_collection(preferred_bot, "cancelled")
			return true
		end
		if self:_is_bot_free(preferred_bot) then
			return self:_start_bag_collection(preferred_bot, player, sender_peer_id, false)
		end
		self:notify("Bot selecionado ocupado ou incapacitado.", Color.yellow, sender_peer_id)
		return false
	end

	local target_bot
	local best_d
	local ppos = player:position()
	for _, b in ipairs(self:get_bot_list()) do
		if alive(b) and self.bag_collectors[b:key()] then
			self:stop_bag_collection(b, "cancelled")
			return true
		end
		if self:_is_bot_free(b) then
			local d = mvector3.distance(ppos, b:position())
			if not best_d or d < best_d then
				best_d = d
				target_bot = b
			end
		end
	end

	if not alive(target_bot) then
		self:notify("Nenhum bot livre disponivel para recolher bags.", Color.yellow, sender_peer_id)
		return false
	end

	return self:_start_bag_collection(target_bot, player, sender_peer_id, false)
end

function CrewDeployables:toggle_bag_collector_for_bot(bot_idx)
	local player = managers.player and managers.player:player_unit()
	if not alive(player) then
		self:notify("Voce precisa estar em uma heist para comandar os bots.", Color.yellow)
		return false
	end

	local bots = self:get_bot_list()
	local bot_unit = bots[bot_idx]
	if not alive(bot_unit) then
		self:notify(string.format("Bot %d nao disponivel nesta heist.", bot_idx), Color.yellow)
		return false
	end

	local ok = self:toggle_bag_collection_mode(bot_unit)
	if ok then
		local std = player:movement() and player:movement():current_state()
		if std and std.say_line then
			std:say_line("f40_any", managers.groupai and managers.groupai:state() and managers.groupai:state():whisper_mode())
		end
	end
	return ok
end

function CrewDeployables:activate_all_bag_collectors(peer_unit, sender_peer_id)
	local player = peer_unit or (managers.player and managers.player:player_unit())
	if not alive(player) then
		self:notify("Voce precisa estar em uma heist para comandar os bots.", Color.yellow, sender_peer_id)
		return false
	end

	if Network and Network:is_client() then
		if LuaNetworking and LuaNetworking.SendToPeer then
			LuaNetworking:SendToPeer(1, "CrewCmd_BagCollect", "all")
			return true
		end
		return false
	end

	if not _G.Keepers or not Keepers.is_unit_interactable or not Keepers.get_special_objective then
		self:notify("Keepers nao encontrado.", Color.red, sender_peer_id)
		return false
	end

	local started = 0
	local already_active = 0
	for _, b in ipairs(self:get_bot_list()) do
		if alive(b) then
			if self.bag_collectors[b:key()] then
				already_active = already_active + 1
			elseif self:_is_bot_free(b) then
				if self:_start_bag_collection(b, player, sender_peer_id, true) then
					started = started + 1
				end
			end
		end
	end

	if started > 0 then
		self:notify(string.format("Modo recolhimento de bags ativado para %d bot(s)!", started), Color(0.52, 1, 0), sender_peer_id)
		local std = player:movement() and player:movement():current_state()
		if std and std.say_line then
			std:say_line("f40_any", managers.groupai and managers.groupai:state() and managers.groupai:state():whisper_mode())
		end
		return true
	elseif already_active > 0 then
		self:notify("Todos os bots disponiveis ja estao recolhendo bags.", Color.yellow, sender_peer_id)
		return false
	else
		self:notify("Nenhum bot livre disponivel para recolher bags.", Color.yellow, sender_peer_id)
		return false
	end
end

function CrewDeployables:stop_all_bag_collections(reason, sender_peer_id)
	if Network and Network:is_client() then
		if LuaNetworking and LuaNetworking.SendToPeer then
			LuaNetworking:SendToPeer(1, "CrewCmd_BagCollect", "stop_all")
			return true
		end
		return false
	end

	local stopped = 0
	for _, b in ipairs(self:get_bot_list()) do
		if alive(b) and self.bag_collectors[b:key()] then
			self:stop_bag_collection(b, reason or "cancelled", true)
			stopped = stopped + 1
		end
	end
	for k, _ in pairs(self.bag_collectors) do
		self.bag_collectors[k] = nil
	end

	if stopped > 0 then
		self:notify("Modo recolhimento de bags desativado para todos os bots.", Color.yellow, sender_peer_id)
		return true
	end
	return false
end

function CrewDeployables:open_bag_collector_modal()
	if managers.system_menu and managers.system_menu:is_active() then
		return
	end

	local bots = self:get_bot_list()
	local any_active = next(self.bag_collectors) ~= nil

	if CrewCommanderBotModal then
		local cards = {}
		for idx = 1, 3 do
			local bot = bots[idx]
			local label = self:_get_bot_display_name(bot, idx)
			local is_active = alive(bot) and self.bag_collectors[bot:key()] ~= nil
			if is_active then
				any_active = true
			end
			local bot_idx = idx
			table.insert(cards, {
				bot_idx = idx,
				hotkey = tostring(idx),
				portrait = self:_get_bot_portrait(bot),
				display_name = label,
				line1 = not alive(bot) and "Indisponivel" or (is_active and "RECOLHENDO BAGS" or "INATIVO"),
				line2 = not alive(bot) and "" or (is_active and "Clique para desativar" or "Clique para ativar"),
				active = is_active,
				enabled = alive(bot),
				on_click = function()
					self:toggle_bag_collector_for_bot(bot_idx)
				end
			})
		end

		local actions = {
			{
				text = "Todos os Bots",
				style = "primary",
				callback = function()
					self:activate_all_bag_collectors()
				end
			}
		}
		if any_active then
			table.insert(actions, {
				text = "Desativar Todos",
				style = "danger",
				callback = function()
					self:stop_all_bag_collections("cancelled")
				end
			})
		end
		table.insert(actions, {
			text = "Cancelar",
			hotkey = "esc",
			callback = function() end
		})

		CrewCommanderBotModal:show({
			title = "MODO RECOLHIMENTO DE BAGS (F3)",
			subtitle = "Selecione qual bot deve recolher e empacotar bolsas:",
			cards = cards,
			actions = actions
		})
		return
	end

	local lines = { "Selecione qual bot deve recolher e empacotar bolsas:" }
	local options = {}

	for idx = 1, 3 do
		local bot = bots[idx]
		local label = string.format("Bot %d", idx)
		if alive(bot) and managers.criminals and managers.criminals.character_name_by_unit then
			local char_name = managers.criminals:character_name_by_unit(bot)
			if char_name and char_name ~= "" then
				local display_name = char_name
				if managers.localization and managers.localization:exists("menu_" .. char_name) then
					display_name = managers.localization:text("menu_" .. char_name)
				end
				label = string.format("Bot %d (%s)", idx, display_name)
			end
		end

		local is_active = alive(bot) and self.bag_collectors[bot:key()] ~= nil
		if is_active then
			any_active = true
		end
		local status = is_active and "[ATIVO]" or "[INATIVO]"
		table.insert(lines, string.format("%s: %s", label, status))

		local bot_idx = idx
		table.insert(options, {
			text = string.format("%s %s", label, status),
			callback = function()
				self:toggle_bag_collector_for_bot(bot_idx)
			end
		})
	end

	table.insert(options, {
		text = "Todos os Bots",
		callback = function()
			self:activate_all_bag_collectors()
		end
	})

	if any_active then
		table.insert(options, {
			text = "Desativar Todos",
			callback = function()
				self:stop_all_bag_collections("cancelled")
			end
		})
	end

	table.insert(options, {
		text = "Cancelar",
		is_cancel_button = true
	})

	QuickMenu:new(
		"Modo Recolhimento de Bags",
		table.concat(lines, "\n"),
		options,
		true
	)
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

	local gstate = managers.groupai and managers.groupai:state()
	local is_stealth = gstate and gstate:whisper_mode()
	local cam = player:camera()
	local cam_pos = cam and cam:position()
	local cam_fwd = cam and cam:forward()

	local function is_c4_defuse_interaction(td, int_unit)
		if not td or td == "" then
			return false
		end
		if td:match("defuse") or td:match("disarm") or td:match("c4_diffus") then
			return true
		end
		if td:match("c4") and not td:match("bag") and not td:match("place") and not td:match("plant") and not td:match("shape") then
			local inter = int_unit:interaction()
			local tdata = inter and inter._tweak_data
			if tdata and not tdata.required_deployable and not tdata.special_equipment_block and not tdata.special_equipment then
				return true
			end
		end
		return false
	end

	local interactive_units = managers.interaction and managers.interaction._interactive_units or {}
	local best_unit, best_bot, best_score

	for _, int_unit in ipairs(interactive_units) do
		if alive(int_unit) and int_unit:slot() ~= 14 then
			local inter = int_unit:interaction()
			local td = inter and inter.tweak_data or ""
			local allowed = false
			if inter and inter:active() and not inter:disabled() and td ~= "revive" and td ~= "free" and td ~= "intimidate" and td ~= "hostage_trade" and not td:match("carry_drop$") then
				if Keepers:is_unit_interactable(int_unit) then
					allowed = true
				elseif is_c4_defuse_interaction(td, int_unit) then
					allowed = true
				end
			end

			if allowed then
				local ipos = inter:interact_position()
				if ipos then
					local aim_bonus = 1.0
					if cam_pos and cam_fwd then
						local to_obj = ipos - cam_pos
						local p_dist = to_obj:length()
						if p_dist > 10 and p_dist <= 1500 then
							local dot = mvector3.dot(to_obj / p_dist, cam_fwd)
							if dot >= 0.96 then
								aim_bonus = 0.25
							end
						end
					end

					local weight = 1.0
					if not is_stealth then
						local is_emergency = td:match("jammed") or td:match("resume") or td:match("restart") or td:match("defuse") or td:match("disarm") or td:match("c4_diffus")
						if is_emergency then
							weight = 0.65
						end
					end

					for _, bot_unit in ipairs(bots) do
						if not Keepers:is_interactable_unit_assigned(int_unit, bot_unit) then
							local dist = mvector3.distance(bot_unit:position(), ipos)
							local score = dist * weight * aim_bonus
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
	elseif messageType == "CrewCmd_DeployBot" and Network and Network:is_server() then
		local bot_idx, x, y, z, yaw = tostring(data):match("([^,]+),([^,]+),([^,]+),([^,]+),([^,]+)")
		bot_idx, x, y, z, yaw = tonumber(bot_idx), tonumber(x), tonumber(y), tonumber(z), tonumber(yaw)
		if bot_idx and x and y and z then
			local peer = managers.network and managers.network:session() and managers.network:session():peer(sender)
			local peer_unit = peer and peer:unit()
			CrewDeployables:request_bot_deploy_at_player(bot_idx, Vector3(x, y, z), yaw or 0, sender, peer_unit)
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
			if data == "all" then
				CrewDeployables:activate_all_bag_collectors(peer_unit, sender)
			elseif data == "stop_all" then
				CrewDeployables:stop_all_bag_collections("cancelled", sender)
			else
				CrewDeployables:toggle_bag_collection_mode(preferred_bot, peer_unit, sender)
			end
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
	elseif messageType == "CrewCmd_AreaShout" and Network and Network:is_server() then
		CrewDeployables:area_intimidate_shout(sender)
	end
end)

function CrewDeployables:get_bot_throwable(bot_index)
	self.settings.bot_throwables = self.settings.bot_throwables or {}
	local id = self.settings.bot_throwables[bot_index]
	if id and self.BOT_THROWABLES[id] then
		return id
	end
	return "none"
end

function CrewDeployables:set_bot_throwable(bot_index, proj_id)
	self.settings.bot_throwables = self.settings.bot_throwables or {}
	if proj_id and self.BOT_THROWABLES[proj_id] then
		self.settings.bot_throwables[bot_index] = proj_id
	else
		self.settings.bot_throwables[bot_index] = "none"
	end
	self._throwable_charges = self._throwable_charges or {}
	local def = self.BOT_THROWABLES[self.settings.bot_throwables[bot_index]]
	self._throwable_charges[bot_index] = def and def.charges or 0
	if def and Utils and Utils:IsInHeist() and self._ensure_projectile_loaded then
		self:_ensure_projectile_loaded(def.id)
	end
	self:save_settings()
end

function CrewDeployables:get_throwable_icon(proj_id)
	local td = tweak_data and tweak_data.blackmarket and tweak_data.blackmarket.projectiles and tweak_data.blackmarket.projectiles[proj_id]
	if not td then
		return nil
	end
	local guis_catalog = "guis/"
	if td.texture_bundle_folder then
		guis_catalog = guis_catalog .. "dlcs/" .. tostring(td.texture_bundle_folder) .. "/"
	end
	local by_id = guis_catalog .. "textures/pd2/blackmarket/icons/grenades/" .. tostring(proj_id)
	if DB and DB.has and DB:has(Idstring("texture"), Idstring(by_id)) then
		return by_id
	end
	local by_icon = td.icon and (guis_catalog .. "textures/pd2/blackmarket/icons/grenades/" .. tostring(td.icon))
	if by_icon and DB and DB.has and DB:has(Idstring("texture"), Idstring(by_icon)) then
		return by_icon
	end
	local base_by_id = "guis/textures/pd2/blackmarket/icons/grenades/" .. tostring(proj_id)
	if DB and DB.has and DB:has(Idstring("texture"), Idstring(base_by_id)) then
		return base_by_id
	end
	return by_id
end

function CrewDeployables:refill_bot_throwables(amount)
	amount = tonumber(amount) or 2
	if amount <= 0 then
		return 0
	end
	self._throwable_charges = self._throwable_charges or {}
	local refilled_bots = 0
	for idx = 1, 3 do
		local proj_id = self:get_bot_throwable(idx)
		local def = self.BOT_THROWABLES and self.BOT_THROWABLES[proj_id]
		if def then
			local max_c = def.charges or 0
			local cur_c = self._throwable_charges[idx] or 0
			if cur_c < max_c then
				local new_c = math.min(max_c, cur_c + amount)
				if new_c > cur_c then
					self._throwable_charges[idx] = new_c
					refilled_bots = refilled_bots + 1
				end
			end
		end
	end
	if refilled_bots > 0 then
		self:notify(string.format("Arremessaveis dos bots recarregados (+%d cargas para %d bot(s)).", amount, refilled_bots), Color(0.52, 1, 0))
	end
	return refilled_bots
end

function CrewDeployables:_ensure_projectile_loaded(proj_id)
	local td = tweak_data and tweak_data.blackmarket and tweak_data.blackmarket.projectiles and tweak_data.blackmarket.projectiles[proj_id]
	if not td or not td.unit then
		return false
	end
	local ids_unit = Idstring("unit")
	local dyn_res = managers.dyn_resource
	local pkg = dyn_res and dyn_res.DYN_RESOURCES_PACKAGE
	local paths = { td.unit }
	if td.sprint_unit then
		table.insert(paths, td.sprint_unit)
	end
	if td.local_unit then
		table.insert(paths, td.local_unit)
	end

	local all_ready = true
	for _, upath in ipairs(paths) do
		local u_ids = Idstring(upath)
		local ready = PackageManager:has(ids_unit, u_ids) or (dyn_res and pkg and dyn_res:is_resource_ready(ids_unit, u_ids, pkg))
		if not ready then
			if dyn_res and pkg and dyn_res.load then
				pcall(dyn_res.load, dyn_res, ids_unit, u_ids, pkg, false)
				ready = PackageManager:has(ids_unit, u_ids) or dyn_res:is_resource_ready(ids_unit, u_ids, pkg)
			end
		end
		if not ready then
			all_ready = false
		end
	end
	return all_ready
end

function CrewDeployables:throw_projectile_from_bot(bot_unit, bot_idx, proj_id, target_pos)
	if not Network or not Network:is_server() or not alive(bot_unit) or not ProjectileBase then
		return false
	end
	if not self:_ensure_projectile_loaded(proj_id) then
		return false
	end

	local mov = bot_unit:movement()
	local start_pos = (mov and mov.m_head_pos and mov:m_head_pos() or (bot_unit:position() + Vector3(0, 0, 145))) + Vector3(0, 0, 12)
	local delta = target_pos - start_pos
	local dist = delta:length()
	if dist < 30 then
		return false
	end

	local dir = delta:normalized()
	local arc = math.clamp(dist / 2800, 0.06, 0.34)
	dir = (dir + Vector3(0, 0, arc)):normalized()

	local ok, err = pcall(ProjectileBase.throw_projectile_npc, proj_id, start_pos + dir * 35, dir, bot_unit)
	if not ok then
		log("[CrewCommander] throw_projectile_npc failed for " .. tostring(proj_id) .. ": " .. tostring(err))
		return false
	end

	self._throwable_charges = self._throwable_charges or {}
	self._throwable_cd = self._throwable_cd or {}
	self._recent_throw_zones = self._recent_throw_zones or {}
	self._throwable_charges[bot_idx] = math.max(0, (self._throwable_charges[bot_idx] or 1) - 1)
	local now = TimerManager and TimerManager:game():time() or 0
	self._throwable_cd[bot_idx] = now
	table.insert(self._recent_throw_zones, { pos = mvector3.copy(target_pos), t = now })

	if bot_unit:sound() then
		bot_unit:sound():say("g90", true)
	end
	return true
end

function CrewDeployables:throw_from_bot_manual()
	local player = managers.player and managers.player:player_unit()
	if not alive(player) then
		return false
	end
	if not Network or not Network:is_server() then
		self:notify("Apenas o host pode ordenar arremesso manual dos bots.", Color.yellow)
		return false
	end

	local cam = player:camera()
	local from = cam:position()
	local to = from + cam:forward() * 2500
	local ray = World:raycast("ray", from, to, "slot_mask", managers.slot:get_mask("bullet_impact_targets"))
	local target_pos = ray and ray.position or (from + cam:forward() * 900)

	local bots = self:get_bot_list()
	local now = TimerManager and TimerManager:game():time() or 0
	local best_idx, best_unit, best_dis, best_proj

	for idx = 1, math.min(#bots, 3) do
		local unit = bots[idx]
		local proj_id = self:get_bot_throwable(idx)
		local def = self.BOT_THROWABLES[proj_id]
		local charges = self._throwable_charges and self._throwable_charges[idx] or 0
		local last_t = self._throwable_cd and self._throwable_cd[idx] or 0
		if alive(unit) and def and charges > 0 and (now - last_t) >= 4 then
			local dmg = unit:character_damage()
			if not dmg or (not dmg:arrested() and not dmg:bleed_out() and not dmg:fatal()) then
				local dis = mvector3.distance(unit:position(), target_pos)
				if not best_dis or dis < best_dis then
					best_idx = idx
					best_unit = unit
					best_dis = dis
					best_proj = proj_id
				end
			end
		end
	end

	if not best_unit then
		self:notify("Nenhum bot com arremessavel utilitario pronto.", Color.yellow)
		return false
	end

	if self:throw_projectile_from_bot(best_unit, best_idx, best_proj, target_pos) then
		local def = self.BOT_THROWABLES[best_proj]
		self:notify(string.format("Bot %d lancou %s (%d restantes).", best_idx, def.name, self._throwable_charges[best_idx] or 0), Color(0.52, 1, 0))
		return true
	end
	return false
end

local THROW_RECENT_WINDOW = 6
local THROW_RECENT_RADIUS = 450
local THROW_CLUSTER_RADIUS = 450
local THROW_MIN_SCORE = 2.0
local THROW_PLAYER_SAFE_RADIUS = 450

local function _classify_enemy(eu)
	local base = eu:base()
	local tt = base and base._tweak_table
	local is_shield = base and ((base.has_tag and base:has_tag("shield")) or tt == "shield" or tt == "phalanx_minion" or tt == "phalanx_vip")
	if is_shield then
		return 3.0, true, false
	end
	local is_special = base and ((base.has_any_tag and base:has_any_tag({"taser", "spooc", "medic", "tank"})) or tt == "taser" or tt == "spooc" or tt == "medic" or tt == "tank")
	if is_special then
		return 2.0, false, true
	end
	return 1.0, false, false
end

local function _has_throw_los(bot_unit, target_pos)
	local mov = bot_unit:movement()
	local from = (mov and mov.m_head_pos and mov:m_head_pos() or (bot_unit:position() + Vector3(0, 0, 145))) + Vector3(0, 0, 35)
	local to = target_pos + Vector3(0, 0, 80)
	local dist = mvector3.distance(from, to)
	if dist < 30 then
		return false
	end
	local mask = managers.slot and managers.slot:get_mask("world_geometry")
	if not mask then
		return true
	end
	local ray = World:raycast("ray", from, to, "slot_mask", mask)
	return not ray or ray.distance >= dist * 0.65
end

local function _prune_and_check_recent(zones, pos, now)
	for i = #zones, 1, -1 do
		local z = zones[i]
		if now < z.t or (now - z.t) >= THROW_RECENT_WINDOW then
			table.remove(zones, i)
		elseif pos and mvector3.distance(z.pos, pos) <= THROW_RECENT_RADIUS then
			return true
		end
	end
	return false
end

local function _adjust_throw_away_from_players(from_pos, target_pos, safe_radius)
	local gstate = managers.groupai and managers.groupai:state()
	local player_criminals = gstate and gstate:all_player_criminals()
	if not player_criminals then
		return target_pos
	end

	safe_radius = safe_radius or THROW_PLAYER_SAFE_RADIUS
	local safe_radius_sq = safe_radius * safe_radius
	local adjusted_pos = Vector3()
	mvector3.set(adjusted_pos, target_pos)

	local max_adjustments = 3
	for _ = 1, max_adjustments do
		local needs_adjustment = false
		local push_dir = Vector3()
		local closest_player_dist_sq = math.huge

		for _, u_data in pairs(player_criminals) do
			if alive(u_data.unit) and u_data.unit:movement() then
				local player_pos = u_data.unit:movement():m_head_pos()
				if player_pos then
					local dist_sq = mvector3.distance_sq(adjusted_pos, player_pos)
					if dist_sq < safe_radius_sq then
						needs_adjustment = true
						if dist_sq < closest_player_dist_sq then
							closest_player_dist_sq = dist_sq
							mvector3.set(push_dir, adjusted_pos)
							mvector3.subtract(push_dir, player_pos)
						end
					end
				end
			end
		end

		if not needs_adjustment then
			break
		end

		local push_length = mvector3.length(push_dir)
		if push_length < 1 then
			mvector3.set(push_dir, from_pos)
			mvector3.subtract(push_dir, adjusted_pos)
			mvector3.negate(push_dir)
			push_length = mvector3.length(push_dir)
			if push_length < 1 then
				return nil
			end
		end

		mvector3.normalize(push_dir)
		local current_dist = math.sqrt(closest_player_dist_sq)
		local offset_needed = safe_radius - current_dist + 100
		mvector3.multiply(push_dir, offset_needed)
		mvector3.add(adjusted_pos, push_dir)
	end

	for _, u_data in pairs(player_criminals) do
		if alive(u_data.unit) and u_data.unit:movement() then
			local player_pos = u_data.unit:movement():m_head_pos()
			if player_pos and mvector3.distance_sq(adjusted_pos, player_pos) < safe_radius_sq then
				return nil
			end
		end
	end

	return adjusted_pos
end

local function _find_best_throw_target(bot, enemy_list, recent_zones, now)
	local bot_pos = bot:position()
	local best_score = 0
	local best_target = nil

	for _, e in ipairs(enemy_list) do
		local dis = mvector3.distance(bot_pos, e.pos)
		if dis >= 280 and dis <= 1800 then
			local score = 0
			local sum_x, sum_y, sum_z, total_w = 0, 0, 0, 0
			for _, other in ipairs(enemy_list) do
				if mvector3.distance(e.pos, other.pos) <= THROW_CLUSTER_RADIUS then
					local w = other.weight
					score = score + w
					sum_x = sum_x + other.pos.x * w
					sum_y = sum_y + other.pos.y * w
					sum_z = sum_z + other.pos.z * w
					total_w = total_w + w
				end
			end
			if score >= THROW_MIN_SCORE and score > best_score and total_w > 0 then
				local centroid = Vector3(sum_x / total_w, sum_y / total_w, sum_z / total_w)
				local safe_target = _adjust_throw_away_from_players(bot_pos, centroid, THROW_PLAYER_SAFE_RADIUS)
				if safe_target and not _prune_and_check_recent(recent_zones, safe_target, now) and _has_throw_los(bot, safe_target) then
					best_score = score
					best_target = safe_target
				end
			end
		end
	end

	return best_target
end

local function _find_smoke_target(bot, player, bots, enemy_list, recent_zones, now)
	local bot_pos = bot:position()

	for _, ally in ipairs(bots) do
		if alive(ally) and ally ~= bot then
			local admg = ally:character_damage()
			if admg and (admg:bleed_out() or admg:fatal()) and mvector3.distance(bot_pos, ally:position()) <= 1800 then
				local pos = ally:position()
				if not _prune_and_check_recent(recent_zones, pos, now) and _has_throw_los(bot, pos) then
					return pos
				end
			end
		end
	end

	if alive(player) and mvector3.distance(bot_pos, player:position()) <= 2000 then
		local pdmg = player:character_damage()
		local ppos = player:position()
		local low_armor = pdmg and pdmg.armor_ratio and pdmg:armor_ratio() < 0.25
		local low_hp = pdmg and pdmg.health_ratio and pdmg:health_ratio() < 0.65
		local need_smoke = low_armor or low_hp

		if not need_smoke then
			local near_count = 0
			for _, e in ipairs(enemy_list) do
				if mvector3.distance(ppos, e.pos) <= 1400 then
					if e.is_shield or e.is_special then
						need_smoke = true
						break
					end
					near_count = near_count + 1
					if near_count >= 2 then
						need_smoke = true
						break
					end
				end
			end
		end

		if need_smoke and not _prune_and_check_recent(recent_zones, ppos, now) and _has_throw_los(bot, ppos) then
			return ppos
		end
	end

	return nil
end

function CrewDeployables:try_bot_throwables(t)
	if not Network or not Network:is_server() then
		return
	end
	local gstate = managers.groupai and managers.groupai:state()
	if not gstate or gstate:whisper_mode() then
		return
	end
	local now = t or (TimerManager and TimerManager:game():time()) or 0
	if now < (self._throwable_tick_t or 0) then
		self._throwable_tick_t = 0
	end
	if now - (self._throwable_tick_t or 0) < 1.5 then
		return
	end
	self._throwable_tick_t = now

	local bots = self:get_bot_list()
	if #bots == 0 then
		return
	end

	self._recent_throw_zones = self._recent_throw_zones or {}
	_prune_and_check_recent(self._recent_throw_zones, nil, now)

	local enemies = managers.enemy and managers.enemy:all_enemies() or {}
	local enemy_list = {}
	for _, edata in pairs(enemies) do
		local eu = edata and edata.unit
		if alive(eu) and eu:character_damage() and not eu:character_damage():dead() then
			local brain = eu:brain()
			local converted = brain and brain.is_hostage and brain:is_hostage()
			if not converted then
				local w, is_shield, is_special = _classify_enemy(eu)
				table.insert(enemy_list, {
					pos = eu:position(),
					weight = w,
					is_shield = is_shield,
					is_special = is_special
				})
			end
		end
	end
	if #enemy_list == 0 then
		return
	end

	local player = managers.player and managers.player:player_unit()

	for idx = 1, math.min(#bots, 3) do
		local bot = bots[idx]
		local proj_id = self:get_bot_throwable(idx)
		local def = self.BOT_THROWABLES[proj_id]
		local charges = self._throwable_charges and self._throwable_charges[idx] or 0
		local last_t = self._throwable_cd and self._throwable_cd[idx] or 0

		if alive(bot) and def and charges > 0 and (now - last_t) >= def.cooldown then
			local dmg = bot:character_damage()
			if not dmg or (not dmg:arrested() and not dmg:bleed_out() and not dmg:fatal()) then
				if proj_id == "smoke_screen_grenade" then
					local smoke_pos = _find_smoke_target(bot, player, bots, enemy_list, self._recent_throw_zones, now)
					if smoke_pos then
						self:throw_projectile_from_bot(bot, idx, proj_id, smoke_pos + Vector3(0, 0, 20))
					end
				else
					local target_pos = _find_best_throw_target(bot, enemy_list, self._recent_throw_zones, now)
					if target_pos then
						self:throw_projectile_from_bot(bot, idx, proj_id, target_pos + Vector3(0, 0, 25))
					end
				end
			end
		end
	end
end

function CrewDeployables:area_intimidate_shout(sender_peer_id)
	if not Utils or not Utils:IsInHeist() then
		return false
	end

	local actor_unit = managers.player and managers.player:player_unit()
	if sender_peer_id and Network and Network:is_server() then
		local peer = managers.network and managers.network:session() and managers.network:session():peer(sender_peer_id)
		if peer and alive(peer:unit()) then
			actor_unit = peer:unit()
		end
	end
	if not alive(actor_unit) then
		return false
	end

	local mov = actor_unit:movement()
	if mov and mov.cool and mov:cool() then
		if not sender_peer_id then
			self:notify("Coloque a mascara antes de usar o grito intimidador!", Color.yellow)
		end
		return false
	end

	local now = TimerManager and TimerManager:game():time() or 0
	if now < (self._area_shout_t or 0) then
		self._area_shout_t = 0
	end
	if now - (self._area_shout_t or 0) < 0.85 then
		return false
	end
	self._area_shout_t = now

	if not sender_peer_id and actor_unit:sound() then
		pcall(actor_unit:sound().say, actor_unit:sound(), "f02x_sin", true)
	end

	if not Network or not Network:is_server() then
		if LuaNetworking and LuaNetworking.SendToPeer then
			LuaNetworking:SendToPeer(1, "CrewCmd_AreaShout", "1")
		end
		return true
	end

	local origin = (mov and mov.m_head_pos and mov:m_head_pos()) or (actor_unit:position() + Vector3(0, 0, 145))
	local mask = managers.slot and managers.slot:get_mask("world_geometry")
	local civilians = managers.enemy and managers.enemy:all_civilians() or {}
	local hit_count = 0

	for _, cdata in pairs(civilians) do
		local civ = cdata and cdata.unit
		if alive(civ) and civ:character_damage() and not civ:character_damage():dead() then
			local brain = civ:brain()
			local char_tweak = civ:base() and civ:base().char_tweak and civ:base():char_tweak()
			local anim = civ:anim_data()
			local intimidateable = char_tweak and char_tweak.intimidateable and not char_tweak.is_escort and not civ:base().unintimidateable and not (anim and anim.unintimidateable)
			if brain and intimidateable and not (brain.is_tied and brain:is_tied()) then
				local cpos = civ:position() + Vector3(0, 0, 110)
				local dist = mvector3.distance(origin, cpos)
				if dist <= 1800 then
					local clear = true
					if mask and dist > 60 then
						local ray = World:raycast("ray", origin, cpos, "slot_mask", mask)
						if ray and ray.distance < dist * 0.85 then
							clear = false
						end
					end
					if clear and brain.on_intimidated then
						brain:on_intimidated(1, actor_unit, true)
						hit_count = hit_count + 1
					end
				end
			end
		end
	end

	if hit_count > 0 then
		self:notify(string.format("Grito de comando atingiu %d civil(is) em 18m!", hit_count), Color(0.52, 1, 0), sender_peer_id)
	else
		self:notify("Nenhum civil alcancavel em 18m.", Color.yellow, sender_peer_id)
	end
	return true
end

CrewDeployables:load_settings()
CrewDeployables:reset_charges()
