if not CrewDeployables then
	dofile(ModPath .. "lua/core.lua")
end
if not CrewCommanderBotModal then
	dofile(ModPath .. "lua/bot_modal.lua")
end

Hooks:Add("LocalizationManagerPostInit", "LocalizationManagerPostInit_CrewDeployables", function(loc)
	local lang_file = CrewDeployables.path .. "loc/portuguese.txt"
	if file.DirectoryExists(CrewDeployables.path .. "loc/") then
		loc:load_localization_file(lang_file)
		loc:load_localization_file(CrewDeployables.path .. "loc/english.txt", false)
	end
end)

Hooks:Add("MenuManagerInitialize", "MenuManagerInitialize_CrewDeployables", function(menu_manager)
	function MenuCallbackHandler:CrewDeployablesDeploy(item)
		CrewDeployables:open_deploy_request_modal()
	end

	function MenuCallbackHandler:CrewDeployablesThrow(item)
		CrewDeployables:throw_from_bot_manual()
	end

	function MenuCallbackHandler:CrewDeployablesBagCollect(item)
		CrewDeployables:open_bag_collector_modal()
	end

	function MenuCallbackHandler:CrewDeployablesSetBot1(item)
		CrewDeployables.settings.bot_1 = item:value()
	end

	function MenuCallbackHandler:CrewDeployablesSetBot2(item)
		CrewDeployables.settings.bot_2 = item:value()
	end

	function MenuCallbackHandler:CrewDeployablesSetBot3(item)
		CrewDeployables.settings.bot_3 = item:value()
	end

	function MenuCallbackHandler:CrewDeployablesUpgDoctorBag(item)
		CrewDeployables:open_upgrade_dialog("doctor_bag")
	end

	function MenuCallbackHandler:CrewDeployablesUpgAmmoBag(item)
		CrewDeployables:open_upgrade_dialog("ammo_bag")
	end

	function MenuCallbackHandler:CrewDeployablesUpgGrenadeCrate(item)
		CrewDeployables:open_upgrade_dialog("grenade_crate")
	end

	function MenuCallbackHandler:CrewDeployablesUpgFirstAidKit(item)
		CrewDeployables:open_upgrade_dialog("first_aid_kit")
	end

	function MenuCallbackHandler:CrewDeployablesChangedFocus(focus)
		if not focus then
			CrewDeployables:save_settings()
			CrewDeployables:reset_charges()
		end
	end

	function MenuCallbackHandler:close_crew_commander_shop()
		if managers.menu_component and managers.menu_component.close_crew_commander_shop_gui then
			managers.menu_component:close_crew_commander_shop_gui()
		end
	end

	function MenuCallbackHandler:close_crew_commander_loadout()
		if managers.menu_component and managers.menu_component.close_crew_commander_loadout_gui then
			managers.menu_component:close_crew_commander_loadout_gui()
		end
	end

	MenuHelper:LoadFromJsonFile(CrewDeployables.path .. "menu/options.txt", CrewDeployables, CrewDeployables.settings)

	-- Fix RestorationMod Engineering Ace (eco_sentry) description bug: (2.0 % 1) * 100 == 0% instead of 100%
	if tweak_data and tweak_data.upgrades and tweak_data.upgrades.skill_descs and tweak_data.upgrades.skill_descs.eco_sentry then
		local mul2 = tweak_data.upgrades.values and tweak_data.upgrades.values.sentry_gun and tweak_data.upgrades.values.sentry_gun.armor_multiplier2 and tweak_data.upgrades.values.sentry_gun.armor_multiplier2[1]
		if mul2 and mul2 > 1 then
			tweak_data.upgrades.skill_descs.eco_sentry.skill_value_p1 = tostring(math.floor((mul2 - 1) * 100 + 0.5)) .. "%"
		end
	end
end)

local function register_custom_node(nodes, node_name, back_cb)
	if not nodes or nodes[node_name] then
		return
	end
	local menu_node = MenuHelper:BuildMenu(node_name, {
		back_callback = back_cb,
		area_bg = "half"
	})
	if not menu_node then
		MenuHelper:NewMenu(node_name)
		menu_node = MenuHelper:BuildMenu(node_name, {
			back_callback = back_cb,
			area_bg = "half"
		})
	end
	if menu_node then
		menu_node._parameters.menu_components = { node_name }
		menu_node._parameters.scene_state = "crew_management"
		nodes[node_name] = menu_node
	end
end

Hooks:Add("MenuManagerBuildCustomMenus", "CrewCommanderShop_BuildNode", function(menu_manager, nodes)
	register_custom_node(nodes, "crew_commander_shop", "close_crew_commander_shop")
	register_custom_node(nodes, "crew_commander_loadout", "close_crew_commander_loadout")
end)

dofile(ModPath .. "bot_weapons/mod.lua")
