local function _is_infamy_loot_enabled()
	if _G.InfamyVaultLoot and _G.InfamyVaultLoot.settings and _G.InfamyVaultLoot.settings.mode == 3 then
		return false
	end
	return true
end

local function _has_other_enabled_secure_zone(script, exclude_id)
	if not script or not script.elements then
		return false
	end
	for _, el in pairs(script:elements()) do
		local vals = el and el._values
		if el ~= nil and el._id ~= exclude_id and vals and vals.enabled then
			if (vals.operation == "secure" or vals.operation == "secure_silent") and (not vals.type_filter or vals.type_filter == "none") then
				return true
			end
		end
	end
	return false
end

local function _patch_linked_loot_areas(carry_element, keep_mode)
	local script = carry_element._mission_script
	if not script or not script.elements then
		return
	end
	for _, el in pairs(script:elements()) do
		local vals = el and el._values
		if vals and vals.on_executed and (vals.instigator == "loot" or vals.instigator == "carry") then
			for _, exec in ipairs(vals.on_executed) do
				if exec.id == carry_element._id then
					vals.trigger_times = 0
					el._ivl_keep_mode = keep_mode
					el._ivl_carry_id = carry_element._id
				end
			end
		end
	end
end

Hooks:PostHook(ElementCarry, "on_script_activated", "InfamyVaultLoot_GlobalCarryFix", function(self)
	if not _is_infamy_loot_enabled() then
		return
	end
	local vals = self._values
	if not vals then
		return
	end

	if vals.operation == "add_to_respawn" then
		vals.trigger_times = 0
		self._ivl_keep_mode = "always"
		_patch_linked_loot_areas(self, "always")
	elseif (vals.operation == "secure" or vals.operation == "secure_silent") and vals.type_filter and vals.type_filter ~= "none" then
		vals.trigger_times = 0
		self._ivl_keep_mode = "while_secure_open"
		_patch_linked_loot_areas(self, "while_secure_open")
	end
end)

if CoreMissionScriptElement and CoreMissionScriptElement.MissionScriptElement then
	local MSE = CoreMissionScriptElement.MissionScriptElement
	if not MSE._ivl_wrapped_set_enabled then
		MSE._ivl_wrapped_set_enabled = true
		local orig_set_enabled = MSE.set_enabled
		function MSE:set_enabled(enabled, ...)
			if not enabled and _is_infamy_loot_enabled() then
				if self._ivl_keep_mode == "always" then
					return
				elseif self._ivl_keep_mode == "while_secure_open" then
					if _has_other_enabled_secure_zone(self._mission_script, self._ivl_carry_id or self._id) then
						return
					end
				end
			end
			return orig_set_enabled(self, enabled, ...)
		end
	end
end
