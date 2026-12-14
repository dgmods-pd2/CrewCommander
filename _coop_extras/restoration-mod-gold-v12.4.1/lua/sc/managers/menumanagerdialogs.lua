if _G.Restoration_ChallengeRewardNilFix then
	return
end
_G.Restoration_ChallengeRewardNilFix = true

local orig_show_challenge_reward = MenuManager.show_challenge_reward

function MenuManager:show_challenge_reward(reward)
	if not reward then
		return orig_show_challenge_reward(self, reward)
	end

	local category = reward.type_items
	local id = reward.item_entry
	local td = category and id and tweak_data and tweak_data:get_raw_value("blackmarket", category, id)
	local added_name_id = false

	if td and not td.name_id then
		td.name_id = tostring(id)
		added_name_id = true
	end

	local wf = managers and managers.weapon_factory
	local orig_get_weapon_name = wf and wf.get_weapon_name_by_factory_id
	if wf and orig_get_weapon_name then
		wf.get_weapon_name_by_factory_id = function(wf_self, factory_id)
			local name = orig_get_weapon_name(wf_self, factory_id)
			if not name then
				return tostring(factory_id or "weapon")
			end
			return name
		end
	end

	local ok, err = pcall(orig_show_challenge_reward, self, reward)

	if wf and orig_get_weapon_name then
		wf.get_weapon_name_by_factory_id = orig_get_weapon_name
	end
	if added_name_id and td then
		td.name_id = nil
	end

	if not ok then
		error(err)
	end
end
