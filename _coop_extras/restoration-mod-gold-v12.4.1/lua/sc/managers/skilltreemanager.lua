SkillTreeManager.VERSION = 69

-- all points spent in all tiers of specified tree
function SkillTreeManager:__rpd__get_specialization_tree_points(tree)
	return self:digest_value(self._global.specializations[tree].points_spent, false)
end

-- modeled after SkillTreeManager:_increase_specialization_tier
function SkillTreeManager:__rpd__reset_specialization(tree)
	-- we don't need to do anything if the tree doesn't have points
	local points_to_refund = self:__rpd__get_specialization_tree_points(tree)
	if points_to_refund < 1 then 
		return
	end

	local specialization_tweak = tweak_data.skilltree.specializations[tree]
	if not specialization_tweak then
		return
	end

	local tree_data = self._global.specializations[tree]
	if not tree_data or not tree_data.tiers then
		return
	end

	local tier_data = tree_data.tiers
	local current_tier = self:digest_value(tier_data.current_tier, false)

	-- remove all equipped tier upgrades, last to first
	if self:digest_value(self._global.specializations.current_specialization, false, 1) == tree then
		for i = current_tier, 1, -1 do
			local spec_data = specialization_tweak[i]
			if not spec_data then
				return
			end

			for _, upgrade in ipairs(spec_data.upgrades) do
				managers.upgrades:unaquire(upgrade, UpgradesManager.AQUIRE_STRINGS[3] .. tostring(tree))
			end
		end
	end

	-- set the current tier data back to unused
	tier_data.current_tier = self:digest_value(0, true)
	tier_data.next_tier_data = {
		current_points = self:digest_value(0, true),
		points = self:digest_value(specialization_tweak[1].cost, true)
	}

	-- refund all used points
	local points = self:digest_value(self._global.specializations.points, false)
	self._global.specializations.points = self:digest_value(points + points_to_refund, true)
	tree_data.points_spent = self:digest_value(0, true)

	self:_check_achievements()
	MenuCallbackHandler:_update_outfit_information()
end

-- Bonus progressivo de pontos de habilidade por nivel de Infamy:
-- Infamy 1..5: +8 pontos/nivel (ate +40) | Infamy 6..10: +4 pontos/nivel (ate +60 no total)
local function get_infamy_bonus_points()
	local rank = math.max(0, managers.experience and managers.experience:current_rank() or 0)
	local tier1 = math.min(rank, 5) * 8
	local tier2 = math.max(0, math.min(rank, 10) - 5) * 4
	return tier1 + tier2
end

local orig_max_points_for_current_level = SkillTreeManager.max_points_for_current_level
function SkillTreeManager:max_points_for_current_level(...)
	return (orig_max_points_for_current_level(self, ...) or 0) + get_infamy_bonus_points()
end

local orig_verify_loaded_data = SkillTreeManager._verify_loaded_data
function SkillTreeManager:_verify_loaded_data(points_aquired_during_load, ...)
	local bonus = get_infamy_bonus_points()
	if points_aquired_during_load then
		points_aquired_during_load = points_aquired_during_load + bonus
	end
	return orig_verify_loaded_data(self, points_aquired_during_load, ...)
end

local orig_infamy_reset = SkillTreeManager.infamy_reset
function SkillTreeManager:infamy_reset(...)
	local res = orig_infamy_reset(self, ...)
	local bonus = get_infamy_bonus_points()
	if bonus > 0 then
		self:_set_points(self:points() + bonus)
	end
	return res
end