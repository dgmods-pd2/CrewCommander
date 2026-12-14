if not _G.ValuableLootBoxes then
	dofile(ModPath .. "lua/smalllootbase.lua")
end

local V = _G.ValuableLootBoxes

local EXCLUDED_LOCKPICK_IDS = {
	open_door_with_keys = true,
	man_trunk_picklock = true,
	trai_hold_picklock_toolsafe = true
}

local function _is_deposit_box_interaction(ext)
	if not ext or not alive(ext._unit) then
		return false
	end
	local td = ext.tweak_data
	if td == "pick_lock_deposit_transport" then
		return true
	end
	local itweak = td and tweak_data and tweak_data.interaction and tweak_data.interaction[td]
	if itweak and itweak.is_lockpicking and not EXCLUDED_LOCKPICK_IDS[td] then
		local oobb = ext._unit:oobb()
		local size = oobb and oobb:size()
		if size and size.x < 100 and size.y < 100 and size.z < 100 then
			return true
		end
	end
	return false
end

local function _find_spawned_loot_inside_box(box_unit)
	if not alive(box_unit) or not managers.interaction or not managers.interaction._interactive_units then
		return nil, false
	end
	local oobb = box_unit:oobb()
	local box_center = oobb and oobb:center() or box_unit:position()
	for _, u in ipairs(managers.interaction._interactive_units) do
		if alive(u) and u ~= box_unit then
			local upos = u:position()
			local inside = oobb and oobb.distance_to_point and (oobb:distance_to_point(upos) < 12) or (mvector3.distance(upos, box_center) < 22)
			if inside then
				local base = u:base()
				if base and base.small_loot then
					return u, true
				end
				if u:carry_data() then
					return u, false
				end
			end
		end
	end
	return nil, false
end

local function _handle_opened_deposit_box(unit)
	if not alive(unit) then
		return
	end
	local ukey = unit:key()
	if V._handled_units[ukey] then
		return
	end
	V._handled_units[ukey] = true

	local key = "VLB_CheckBox_" .. tostring(ukey)
	if DelayedCalls then
		DelayedCalls:Add(key, 0.20, function()
			if not alive(unit) then
				return
			end

			local existing_unit, is_small_loot = _find_spawned_loot_inside_box(unit)
			if existing_unit then
				if is_small_loot then
					if V:should_spawn_bag_for_box() then
						existing_unit:set_slot(0)
						V:try_spawn_bag(unit)
					else
						local base = existing_unit:base()
						if base and base.small_loot then
							base.small_loot = V:pick_high_value_instant()
						end
					end
				end
				return
			end

			-- Empty box (or non-collectible junk paper): spawn a real collectible item inside the box (never auto-collect)
			if V:should_spawn_bag_for_box() then
				V:try_spawn_bag(unit)
			else
				if not V:try_spawn_collectible_instant(unit) then
					-- Only if the map has zero SmallLootBase units loaded, spawn a loose pile instead of auto-collecting
					V:try_spawn_bag(unit)
				end
			end
		end)
	end
end

if UseInteractionExt and not V._hooked_interaction then
	V._hooked_interaction = true

	Hooks:PostHook(UseInteractionExt, "interact", "ValuableLootBoxes_LockpickBox", function(self, player)
		if _is_deposit_box_interaction(self) then
			_handle_opened_deposit_box(self._unit)
		end
	end)

	Hooks:PostHook(BaseInteractionExt, "set_active", "ValuableLootBoxes_SawBox", function(self, active)
		if not active and _is_deposit_box_interaction(self) then
			local player = managers.player and managers.player:player_unit()
			if alive(player) and mvector3.distance(player:position(), self._unit:position()) <= 320 then
				_handle_opened_deposit_box(self._unit)
			end
		end
	end)
end
