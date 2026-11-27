if not CrewDeployables then
	dofile(ModPath .. "lua/core.lua")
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
		CrewDeployables:deploy_from_bot()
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

	MenuHelper:LoadFromJsonFile(CrewDeployables.path .. "menu/options.txt", CrewDeployables, CrewDeployables.settings)
end)
