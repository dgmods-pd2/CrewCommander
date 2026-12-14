local orig_pre_destroy = HuskCopBrain and HuskCopBrain.pre_destroy
if type(orig_pre_destroy) == "function" then
	function HuskCopBrain:pre_destroy(...)
		if CopActionShoot and not CopActionShoot._dg_safe_w_usage_patched then
			CopActionShoot._dg_safe_w_usage_patched = true

			local orig_on_attention = CopActionShoot.on_attention
			if type(orig_on_attention) == "function" then
				function CopActionShoot:on_attention(attention, old_attention, ...)
					if not self._w_usage_tweak then
						self._w_usage_tweak = {}
					end
					return orig_on_attention(self, attention, old_attention, ...)
				end
			end

			local orig_disable_laser = CopActionShoot.disable_sniper_laser
			if type(orig_disable_laser) == "function" then
				function CopActionShoot:disable_sniper_laser(...)
					if self._is_server and self._active_laser and (not self._weapon_base or not alive(self._weapon_unit)) then
						self._active_laser = nil
						return
					end
					if not self._is_server and not self._ext_brain then
						return
					end
					return orig_disable_laser(self, ...)
				end
			end
		end

		return orig_pre_destroy(self, ...)
	end
end
