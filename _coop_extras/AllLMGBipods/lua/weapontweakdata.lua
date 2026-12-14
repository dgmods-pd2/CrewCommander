Hooks:PostHook(WeaponTweakData, "init", "AllLMGBipods_WeaponTweak", function(self)
	for _, w_data in pairs(self) do
		if type(w_data) == "table" and type(w_data.categories) == "table" and table.contains(w_data.categories, "lmg") then
			w_data.bipod_camera_spin_limit = w_data.bipod_camera_spin_limit or 40
			w_data.bipod_camera_pitch_limit = w_data.bipod_camera_pitch_limit or 15
			w_data.bipod_weapon_translation = w_data.bipod_weapon_translation or Vector3(-8.5, 12, -4)
		end
	end
end)
