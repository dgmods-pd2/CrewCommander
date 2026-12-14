if not CrewDeployables then
	dofile(ModPath .. "lua/core.lua")
end

local Net = _G.LuaNetworking

local function _spawn_or_request_swapped(self, dep_id, pos, rot)
	if Network and Network:is_client() then
		if Net and Net.SendToPeer then
			local payload = string.format("%s;%.2f;%.2f;%.2f;%.2f;%.2f;%.2f", dep_id, pos.x, pos.y, pos.z, rot:yaw(), rot:pitch(), rot:roll())
			Net:SendToPeer(1, "CrewCmd_PlaceSwapped", payload)
		end
		log("[CrewCmd] Client sent CrewCmd_PlaceSwapped for " .. tostring(dep_id))
		return true
	end
	local peer_id = managers.network and managers.network:session() and managers.network:session():local_peer():id() or 1
	local unit
	if dep_id == "trip_mine" and TripMineBase then
		unit = TripMineBase.spawn(pos, rot, false, peer_id)
	else
		unit = CrewDeployables:spawn_deployable(dep_id, pos, rot, peer_id)
	end
	log("[CrewCmd] Host spawned swapped " .. tostring(dep_id) .. " -> alive=" .. tostring(alive(unit)))
	return true
end

local function _wrap_shape_use(method_name, dep_ids, rot_offset)
	local orig = PlayerEquipment[method_name]
	local match_map = type(dep_ids) == "table" and dep_ids or { [dep_ids] = true }
	PlayerEquipment[method_name] = function(self, ...)
		local cur_swapped = CrewDeployables and CrewDeployables._swapped_equipment
		if cur_swapped and match_map[cur_swapped] then
			local eq_data = tweak_data and tweak_data.equipments and tweak_data.equipments[cur_swapped]
			local ray = eq_data and self:valid_shape_placement(cur_swapped, eq_data)
			if not ray and alive(self._unit) and self._unit:movement() then
				local from = self._unit:movement():m_head_pos()
				local to = from + self._unit:movement():m_head_rot():y() * 220
				ray = self._unit:raycast("ray", from, to, "slot_mask", managers.slot:get_mask("trip_mine_placeables"), "ignore_unit", {})
			end
			if ray then
				local pos = ray.position
				local yaw = self._unit:movement():m_head_rot():yaw() + (rot_offset or 0)
				local rot = Rotation(yaw, 0, 0)
				return _spawn_or_request_swapped(self, cur_swapped, pos, rot)
			end
			log("[CrewCmd] valid_shape_placement returned nil for " .. tostring(cur_swapped))
			return false
		end
		return orig(self, ...)
	end
end

_wrap_shape_use("use_ammo_bag", "ammo_bag", 0)
_wrap_shape_use("use_doctor_bag", "doctor_bag", 0)
_wrap_shape_use("use_grenade_crate", "grenade_crate", 0)
_wrap_shape_use("use_first_aid_kit", "first_aid_kit", 0)
_wrap_shape_use("use_bodybags_bag", "bodybags_bag", -90)
_wrap_shape_use("use_sentry_gun", { sentry_gun = true, sentry_gun_silent = true }, 0)

local orig_use_trip_mine = PlayerEquipment.use_trip_mine
function PlayerEquipment:use_trip_mine(...)
	if CrewDeployables and CrewDeployables._swapped_equipment == "trip_mine" then
		local from = self._unit:movement():m_head_pos()
		local to = from + self._unit:movement():m_head_rot():y() * 220
		local ray = self._unit:raycast("ray", from, to, "slot_mask", managers.slot:get_mask("trip_mine_placeables"), "ignore_unit", {})
		if ray then
			local rot = Rotation(ray.normal, math.UP)
			return _spawn_or_request_swapped(self, "trip_mine", ray.position, rot)
		end
		return false
	end
	return orig_use_trip_mine(self, ...)
end

local orig_use_ecm_jammer = PlayerEquipment.use_ecm_jammer
function PlayerEquipment:use_ecm_jammer(...)
	if CrewDeployables and CrewDeployables._swapped_equipment == "ecm_jammer" then
		local from = self._unit:movement():m_head_pos()
		local to = from + self._unit:movement():m_head_rot():y() * 220
		local ray = self._unit:raycast("ray", from, to, "slot_mask", managers.slot:get_mask("trip_mine_placeables"), "ignore_unit", {})
		if ray then
			local rot = Rotation(ray.normal, math.UP)
			return _spawn_or_request_swapped(self, "ecm_jammer", ray.position, rot)
		end
		return false
	end
	return orig_use_ecm_jammer(self, ...)
end

local orig_use_spy_camera = PlayerEquipment.use_spy_camera
function PlayerEquipment:use_spy_camera(...)
	if CrewDeployables and CrewDeployables._swapped_equipment == "spy_camera" then
		local equipment_data = tweak_data.equipments.spy_camera
		local ray = self.valid_look_at_placement and self:valid_look_at_placement(equipment_data)
		if not ray and alive(self._unit) and self._unit:movement() then
			local from = self._unit:movement():m_head_pos()
			local to = from + self._unit:movement():m_head_rot():y() * 220
			ray = self._unit:raycast("ray", from, to, "slot_mask", managers.slot:get_mask("trip_mine_placeables"), "ignore_unit", {})
		end
		if ray then
			local rot = Rotation(ray.normal, math.UP)
			return _spawn_or_request_swapped(self, "spy_camera", ray.position, rot)
		end
		return false
	end
	return orig_use_spy_camera(self, ...)
end
