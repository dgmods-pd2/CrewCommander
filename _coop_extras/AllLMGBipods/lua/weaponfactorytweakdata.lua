local function _has_bipod(factory_data, parts)
	if type(factory_data.uses_parts) ~= "table" then
		return true
	end
	for _, part_id in ipairs(factory_data.uses_parts) do
		local p = parts[part_id]
		if p and p.type == "bipod" then
			return true
		end
	end
	return false
end

Hooks:PostHook(WeaponFactoryTweakData, "init", "AllLMGBipods_FactoryTweak", function(self)
	if not self.parts or not self.parts.wpn_fps_upg_bp_lmg_lionbipod then
		return
	end

	self.parts.wpn_fps_upg_bp_lmg_lionbipod.supported = true

	local lmg_factories = {}
	if tweak_data and tweak_data.weapon then
		for w_id, w_data in pairs(tweak_data.weapon) do
			if type(w_data) == "table" and type(w_data.categories) == "table" and table.contains(w_data.categories, "lmg") then
				if w_data.factory_id then
					lmg_factories[w_data.factory_id] = true
				end
				lmg_factories["wpn_fps_lmg_" .. tostring(w_id)] = true
			end
		end
	end

	for factory_id, factory_data in pairs(self) do
		if type(factory_data) == "table" and type(factory_data.uses_parts) == "table" then
			local is_lmg = lmg_factories[factory_id] or tostring(factory_id):find("^wpn_fps_lmg_") ~= nil
			if is_lmg and not _has_bipod(factory_data, self.parts) then
				table.insert(factory_data.uses_parts, "wpn_fps_upg_bp_lmg_lionbipod")
			end
		end
	end
end)
