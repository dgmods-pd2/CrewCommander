Global._offline_lobby_active = Global._offline_lobby_active or false

_G.OfflineLobbyState = _G.OfflineLobbyState or {
	hooked_menu = false,
	hooked_menu_pd2 = false,
	hooked_enter_lobby = false,
	hooked_scene = false,
	hooked_nodegui = false,
	hooked_story_gui = false,
	hooked_waiting = false
}

local LOBBY_NODES = {
	lobby = true,
	crime_spree_lobby = true,
	skirmish_lobby = true,
	start_the_game_countdown = true
}

local function _is_offline_lobby()
	return Global and Global._offline_lobby_active == true
end

local function _get_selected_node_name()
	local active_menu = managers.menu and managers.menu:active_menu()
	local node = active_menu and active_menu.logic and active_menu.logic:selected_node()
	return node and node:parameters() and node:parameters().name or nil
end

local function _should_hide_item(item)
	local params = item.parameters and item:parameters() or {}
	local name = tostring(item.name and item:name() or ""):lower()
	local next_node = tostring(params.next_node or ""):lower()
	local text_id = tostring(params.text_id or ""):lower()

	return name:find("edit_game_settings", 1, true)
		or next_node == "edit_game_settings"
		or text_id:find("edit_game_settings", 1, true)
		or name:find("player_list", 1, true)
		or next_node == "player_list"
		or text_id:find("player_list", 1, true)
		or text_id:find("kick_player", 1, true)
end

local function _patch_lobby_node_items(node)
	if not _is_offline_lobby() or not node or not node.items then
		return
	end
	local params = node.parameters and node:parameters()
	local node_name = params and params.name
	if not (node_name and LOBBY_NODES[node_name]) then
		return
	end
	for _, item in ipairs(node:items()) do
		local params = item.parameters and item:parameters()
		if params and params.next_node == "crimenet" then
			params.next_node = "crimenet_offline"
		end
		if _should_hide_item(item) and not item._ol_patched then
			item._ol_patched = true
			local orig_visible = item.visible
			item.visible = function(self_item, ...)
				if _is_offline_lobby() then
					return false
				end
				return orig_visible and orig_visible(self_item, ...) or false
			end
		end
	end
end

local function _pick_bot_character(bot_idx, used_chars)
	local bm = managers.blackmarket
	local pref = bm and bm.preferred_henchmen and bm:preferred_henchmen(bot_idx)
	if pref and not used_chars[pref] then
		used_chars[pref] = true
		return pref
	end
	if managers.criminals and CriminalsManager and CriminalsManager.character_names then
		for _, cname in ipairs(CriminalsManager.character_names()) do
			if not used_chars[cname] then
				used_chars[cname] = true
				return cname
			end
		end
	end
	return nil
end

local function _spawn_bot_lobby_characters()
	if not _is_offline_lobby() then
		return
	end
	if Global and Global.game_settings and Global.game_settings.team_ai == false then
		return
	end
	local scene = managers.menu_scene
	local bm = managers.blackmarket
	local session = managers.network and managers.network:session()
	if not scene or not bm or not session or not scene._lobby_characters then
		return
	end

	local local_peer = session:local_peer()
	local local_id = local_peer and local_peer:id() or 1
	local used_chars = {}
	if local_peer and local_peer.character then
		used_chars[local_peer:character()] = true
	end

	for bot_idx = 1, 3 do
		local slot_i = (bot_idx >= local_id) and (bot_idx + 1) or bot_idx
		if slot_i <= 4 and not session:peer(slot_i) then
			local char_name = _pick_bot_character(bot_idx, used_chars)
			if char_name then
				local ok, err = pcall(function()
					local bm_char_id = bm.get_character_id_by_character_name and bm:get_character_id_by_character_name(char_name) or char_name
					if not (tweak_data.blackmarket and tweak_data.blackmarket.characters and tweak_data.blackmarket.characters[bm_char_id]) then
						if CriminalsManager and CriminalsManager.convert_new_to_old_character_workname then
							local old_name = CriminalsManager.convert_new_to_old_character_workname(char_name)
							if old_name and tweak_data.blackmarket and tweak_data.blackmarket.characters and tweak_data.blackmarket.characters[old_name] then
								bm_char_id = old_name
							end
						end
					end
					if not (tweak_data.blackmarket and tweak_data.blackmarket.characters and tweak_data.blackmarket.characters[bm_char_id]) then
						bm_char_id = "russian"
					end
					scene:change_lobby_character(slot_i, bm_char_id, char_name)
					local unit = scene._lobby_characters[slot_i]
					if not alive(unit) then
						return
					end

					local loadout = bm.henchman_loadout and bm:henchman_loadout(bot_idx) or {}
					local mask_id = loadout.mask or "character_locked"
					local mask_bp = loadout.mask_blueprint
					local crafted_mask = loadout.mask_slot and bm.get_crafted_category_slot and bm:get_crafted_category_slot("masks", loadout.mask_slot)
					if crafted_mask then
						mask_id = crafted_mask.mask_id
						mask_bp = crafted_mask.blueprint
					end
					scene:set_character_mask_by_id(mask_id, mask_bp, unit, nil, char_name)
					local mask_data = scene._mask_units and scene._mask_units[unit:key()]
					if mask_data and scene.update_mask_offset then
						scene:update_mask_offset(mask_data)
					end

					if loadout.armor and scene.set_character_armor then
						scene:set_character_armor(loadout.armor, unit)
					end
					if loadout.armor_skin and scene.set_character_armor_skin then
						scene:set_character_armor_skin(loadout.armor_skin, unit)
					end
					if loadout.player_style and scene.set_character_player_style then
						scene:set_character_player_style(loadout.player_style, loadout.suit_variation, unit)
					end
					if loadout.glove_id and scene.set_character_gloves then
						scene:set_character_gloves(loadout.glove_id, unit)
					end

					scene:_delete_character_weapon(unit, "all")
					local factory_id, blueprint, cosmetics
					local crafted_primary = loadout.primary_slot and bm.get_crafted_category_slot and bm:get_crafted_category_slot("primaries", loadout.primary_slot)
					if crafted_primary then
						factory_id = crafted_primary.factory_id
						blueprint = crafted_primary.blueprint
						cosmetics = crafted_primary.cosmetics
					else
						local char_tweak = tweak_data.character and tweak_data.character[char_name]
						local default_primary = char_tweak and char_tweak.weapon and char_tweak.weapon.weapons_of_choice and char_tweak.weapon.weapons_of_choice.primary
						if default_primary then
							factory_id = string.gsub(default_primary, "_npc", "")
							blueprint = managers.weapon_factory and managers.weapon_factory:get_default_blueprint_by_factory_id(factory_id)
						end
					end

					if factory_id then
						scene:_select_lobby_character_pose(slot_i, unit, { factory_id = factory_id })
						scene:set_character_equipped_weapon(unit, factory_id, blueprint, "primary", cosmetics)
					end

					local mvec = Vector3()
					local pos = Vector3()
					local rot = Rotation()
					mrotation.set_yaw_pitch_roll(rot, scene._characters_rotation[slot_i], 0, 0)
					mvector3.set(pos, scene._characters_offset)
					mvector3.rotate_with(pos, rot)
					mvector3.set(mvec, pos)
					mvector3.negate(mvec)
					mvector3.set_z(mvec, 0)
					mrotation.set_look_at(rot, mvec, math.UP)
					unit:set_position(pos)
					unit:set_rotation(rot)
					scene:set_lobby_character_visible(slot_i, true)
				end)
				if not ok and log then
					log("[OfflineLobby] bot spawn error (slot " .. tostring(slot_i) .. "): " .. tostring(err))
				end
			end
		end
	end
end

local function _hide_bot_lobby_characters()
	local scene = managers.menu_scene
	local session = managers.network and managers.network:session()
	local local_id = session and session:local_peer() and session:local_peer():id() or 1
	if scene and scene.set_lobby_character_visible then
		for i = 1, 4 do
			if i ~= local_id and (not session or not session:peer(i)) then
				pcall(scene.set_lobby_character_visible, scene, i, false)
			end
		end
	end
end

local function _enter_offline_lobby(job_data)
	if not job_data or not managers.job or not managers.job:activate_job(job_data.job_id) then
		return false
	end

	Global._offline_lobby_active = true
	Global.game_settings.level_id = managers.job:current_level_id()
	Global.game_settings.mission = managers.job:current_mission()
	Global.game_settings.world_setting = managers.job:current_world_setting()
	Global.game_settings.difficulty = job_data.difficulty
	Global.game_settings.one_down = job_data.one_down
	Global.game_settings.weekly_skirmish = job_data.weekly_skirmish
	Global.game_settings.permission = "private"
	Global.game_settings.single_player = false

	if managers.platform then
		managers.platform:update_discord_heist()
	end

	if managers.network and managers.network.host_game then
		managers.network:host_game()
	end
	if Network then
		if Network.set_multiplayer then
			Network:set_multiplayer(true)
		end
		if Network.set_server then
			Network:set_server()
		end
	end

	local node_name = _get_selected_node_name()
	if node_name and LOBBY_NODES[node_name] then
		if managers.menu_component and managers.menu_component.on_job_updated then
			managers.menu_component:on_job_updated()
		end
		if managers.menu and managers.menu.open_node then
			managers.menu:open_node("lobby")
			managers.menu:active_menu().logic:refresh_node("lobby", true)
		end
		_spawn_bot_lobby_characters()
	elseif managers.menu and managers.menu.on_enter_lobby then
		managers.menu:on_enter_lobby()
	end

	return true
end

if MenuCallbackHandler and not _G.OfflineLobbyState.hooked_menu then
	_G.OfflineLobbyState.hooked_menu = true

	local orig_play_single_player = MenuCallbackHandler.play_single_player
	function MenuCallbackHandler:play_single_player(...)
		return orig_play_single_player(self, ...)
	end

	local function _force_offline_heist_session(handler)
		if Global and Global.game_settings and not Global.game_settings.single_player then
			orig_play_single_player(handler)
		end
		if Global and Global.game_settings then
			Global.game_settings.single_player = true
		end
		if Network and Network.set_multiplayer then
			Network:set_multiplayer(false)
		end
		if log then
			log("[OfflineLobby] Starting offline heist: single_player=" .. tostring(Global and Global.game_settings and Global.game_settings.single_player) .. ", node=" .. tostring(_get_selected_node_name()))
		end
	end

	local orig_lobby_start_the_game = MenuCallbackHandler.lobby_start_the_game
	if orig_lobby_start_the_game then
		function MenuCallbackHandler:lobby_start_the_game(...)
			if log then
				log("[OfflineLobby] lobby_start_the_game called: active=" .. tostring(_is_offline_lobby()) .. ", sp=" .. tostring(Global and Global.game_settings and Global.game_settings.single_player))
			end
			if _is_offline_lobby() then
				_force_offline_heist_session(self)
			end
			return orig_lobby_start_the_game(self, ...)
		end
	end

	local orig_start_the_game = MenuCallbackHandler.start_the_game
	function MenuCallbackHandler:start_the_game(...)
		local node_name = _get_selected_node_name()
		if log then
			log("[OfflineLobby] start_the_game called: active=" .. tostring(_is_offline_lobby()) .. ", sp=" .. tostring(Global and Global.game_settings and Global.game_settings.single_player) .. ", node=" .. tostring(node_name))
		end
		if _is_offline_lobby() then
			_force_offline_heist_session(self)
			return orig_start_the_game(self, ...)
		elseif Global and Global.game_settings and Global.game_settings.single_player and not Global.exe_argument_level then
			if node_name and not LOBBY_NODES[node_name] and not (Utils and Utils:IsInHeist()) then
				Global._offline_lobby_active = true
				Global.game_settings.single_player = false
				Global.game_settings.permission = "private"
				if managers.network and managers.network.host_game then
					managers.network:host_game()
				end
				if Network then
					if Network.set_multiplayer then
						Network:set_multiplayer(true)
					end
					if Network.set_server then
						Network:set_server()
					end
				end
				if managers.menu and managers.menu.on_enter_lobby then
					managers.menu:on_enter_lobby()
					return
				end
			end
		end

		return orig_start_the_game(self, ...)
	end

	local orig_play_online_game = MenuCallbackHandler.play_online_game
	function MenuCallbackHandler:play_online_game(...)
		Global._offline_lobby_active = false
		_hide_bot_lobby_characters()
		return orig_play_online_game(self, ...)
	end

	local orig_leave_lobby_yes = MenuCallbackHandler._dialog_leave_lobby_yes
	if orig_leave_lobby_yes then
		function MenuCallbackHandler:_dialog_leave_lobby_yes(...)
			Global._offline_lobby_active = false
			_hide_bot_lobby_characters()
			if Global and Global.game_settings then
				Global.game_settings.single_player = true
			end
			if Network and Network.set_multiplayer then
				Network:set_multiplayer(false)
			end
			return orig_leave_lobby_yes(self, ...)
		end
	end

	local orig_end_game_yes = MenuCallbackHandler._dialog_end_game_yes
	if orig_end_game_yes then
		function MenuCallbackHandler:_dialog_end_game_yes(...)
			Global._offline_lobby_active = false
			return orig_end_game_yes(self, ...)
		end
	end
end

if MenuCallbackHandler and MenuCallbackHandler.start_single_player_job and not _G.OfflineLobbyState.hooked_menu_pd2 then
	_G.OfflineLobbyState.hooked_menu_pd2 = true

	local orig_start_single_player_job = MenuCallbackHandler.start_single_player_job
	function MenuCallbackHandler:start_single_player_job(job_data, ...)
		if not Global.exe_argument_level and job_data and job_data.job_id then
			_enter_offline_lobby(job_data)
			return
		end
		return orig_start_single_player_job(self, job_data, ...)
	end

	local orig_start_job = MenuCallbackHandler.start_job
	if orig_start_job then
		function MenuCallbackHandler:start_job(job_data, ...)
			if _is_offline_lobby() and not Global.exe_argument_level and job_data and job_data.job_id then
				_enter_offline_lobby(job_data)
				return
			end
			return orig_start_job(self, job_data, ...)
		end
	end
end

if Hooks and MenuManager and MenuManager.on_enter_lobby and not _G.OfflineLobbyState.hooked_enter_lobby then
	_G.OfflineLobbyState.hooked_enter_lobby = true
	Hooks:PostHook(MenuManager, "on_enter_lobby", "OfflineLobby_OnEnterLobby", function(self)
		if _is_offline_lobby() then
			_spawn_bot_lobby_characters()
			if DelayedCalls then
				DelayedCalls:Add("OfflineLobby_SpawnBots", 0.2, function()
					_spawn_bot_lobby_characters()
				end)
			end
		end
	end)
end

if MenuSceneManager and not _G.OfflineLobbyState.hooked_scene then
	_G.OfflineLobbyState.hooked_scene = true
	Hooks:PostHook(MenuSceneManager, "set_scene_template", "OfflineLobby_SceneTemplate", function(self, template)
		if _is_offline_lobby() and (template == "lobby" or template == "crime_spree_lobby" or template == "skirmish_lobby") then
			_spawn_bot_lobby_characters()
		end
	end)
end

if MenuNodeGui and not _G.OfflineLobbyState.hooked_nodegui then
	_G.OfflineLobbyState.hooked_nodegui = true
	local orig_setup_item_rows = MenuNodeGui._setup_item_rows
	function MenuNodeGui:_setup_item_rows(node, ...)
		_patch_lobby_node_items(node)
		return orig_setup_item_rows(self, node, ...)
	end
end

if StoryMissionsGui and not _G.OfflineLobbyState.hooked_story_gui then
	_G.OfflineLobbyState.hooked_story_gui = true
	local orig_story_update = StoryMissionsGui._update
	function StoryMissionsGui:_update(...)
		if _is_offline_lobby() and Global and Global.game_settings then
			local prev = Global.game_settings.single_player
			Global.game_settings.single_player = true
			local res = { pcall(orig_story_update, self, ...) }
			Global.game_settings.single_player = prev
			if not res[1] then
				error(res[2])
			end
			return unpack(res, 2)
		end
		return orig_story_update(self, ...)
	end
end

if Hooks and IngameWaitingForPlayersState and not _G.OfflineLobbyState.hooked_waiting then
	_G.OfflineLobbyState.hooked_waiting = true
	Hooks:PreHook(IngameWaitingForPlayersState, "at_enter", "OfflineLobby_ForceSinglePlayerInHeist", function(self)
		if _is_offline_lobby() then
			if Global and Global.game_settings then
				Global.game_settings.single_player = true
			end
			if Network and Network.set_multiplayer then
				Network:set_multiplayer(false)
			end
			if managers.network and managers.network.matchmake and managers.network.matchmake.destroy_game then
				pcall(managers.network.matchmake.destroy_game, managers.network.matchmake)
			end
			if log then
				log("[OfflineLobby] IngameWaitingForPlayersState forced single_player=true")
			end
		end
	end)
end
