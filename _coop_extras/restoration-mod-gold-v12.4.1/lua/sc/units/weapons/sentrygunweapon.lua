SentryGunWeapon._AP_ROUNDS_FIRE_RATE = 3 --Multiplies the delay between shots while in AP mode.
SentryGunWeapon._AP_ROUNDS_DAMAGE_MULTIPLIER = 1 --AP Rounds deal no bonus damage.

local orig_sentry_fire = SentryGunWeapon.fire
function SentryGunWeapon:fire(...)
	if not self._muzzle_effect_table or not self._effect_align then
		return
	end
	return orig_sentry_fire(self, ...)
end