local function _tune_sentry_tweaks()
	if tweak_data and tweak_data.upgrades then
		if (tweak_data.upgrades.sentry_gun_base_armor or 0) < 150 then
			tweak_data.upgrades.sentry_gun_base_armor = 150
		end
	end
	if tweak_data and tweak_data.weapon then
		for _, id in ipairs({ "sentry_gun", "sentry_gun_silent" }) do
			local sg = tweak_data.weapon[id]
			if sg then
				sg.SPREAD = 0.6
				sg.FIRE_RANGE = 3000
				sg.DETECTION_RANGE = 3000
				sg.KEEP_FIRE_ANGLE = 0.92
				sg.MAX_VEL_SPIN = 240
				sg.MIN_VEL_SPIN = 12
				sg.MAX_VEL_PITCH = 180
				sg.MIN_VEL_PITCH = 9
				sg.ACC_SPIN = 1200
				sg.ACC_PITCH = 900
				sg.DETECTION_DELAY = {
					{ 600, 0.05 },
					{ 3000, 0.15 }
				}
				if sg.recoil then
					sg.recoil.horizontal = { 0.5, 0.8, 0, 0.8 }
					sg.recoil.vertical = { 0.4, 0.6, 0, 0.8 }
				end
			end
		end
	end
end

_tune_sentry_tweaks()

local orig_setup = SentryGunBase.setup
function SentryGunBase:setup(owner, ammo_multiplier, armor_multiplier, spread_multiplier, rot_speed_multiplier, has_shield, attached_data, ...)
	_tune_sentry_tweaks()
	local res = orig_setup(self, owner, ammo_multiplier, armor_multiplier, spread_multiplier, rot_speed_multiplier, has_shield, attached_data, ...)
	if alive(self._unit) and self._unit:character_damage() and self._unit:character_damage().set_health then
		local target_hp = (tweak_data.upgrades and tweak_data.upgrades.sentry_gun_base_armor or 150) * (armor_multiplier or 1)
		if (self._unit:character_damage()._health or 0) < target_hp then
			self._unit:character_damage():set_health(target_hp, 0)
		end
	end
	return res
end

local orig_pre_destroy = SentryGunBase.pre_destroy
function SentryGunBase:pre_destroy(unit)
	if not self._sentry_uid then
		self._owner = nil
		SentryGunBase.super.pre_destroy(self, unit)
		self:unregister()
		self._removed = true
		if self._validate_clbk_id then
			managers.enemy:remove_delayed_clbk(self._validate_clbk_id)
			self._validate_clbk_id = nil
		end
		if alive(self._unit) and self._unit:event_listener() then
			self._unit:event_listener():call("on_destroy_unit")
		end
		return
	end
	return orig_pre_destroy(self, unit)
end
