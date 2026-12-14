if _G.CrewCommander_CloakerFocus then
	return
end
_G.CrewCommander_CloakerFocus = true

local mvec3_dis = mvector3.distance

local function _is_cloaker(unit)
	if not alive(unit) then
		return false
	end
	local dmg = unit:character_damage()
	if not dmg or (dmg.dead and dmg:dead()) then
		return false
	end
	local base = unit:base()
	if not base then
		return false
	end
	if base.has_tag and base:has_tag("spooc") then
		return true
	end
	local tt = base._tweak_table
	return type(tt) == "string" and tt:find("spooc") ~= nil
end

local function _is_cloaker_charging(unit)
	local mov = unit:movement()
	if mov and mov.current_action_name and mov:current_action_name() == "spooc" then
		return true
	end
	local anim = unit:anim_data()
	return anim and (anim.spooc or anim.sprint) or false
end

local orig_get_priority_attention = TeamAILogicIdle._get_priority_attention
function TeamAILogicIdle._get_priority_attention(data, attention_objects, reaction_func)
	local best_target, best_prio_slot, best_reaction = orig_get_priority_attention(data, attention_objects, reaction_func)

	if not data or data.cool or not attention_objects then
		return best_target, best_prio_slot, best_reaction
	end

	local gstate = managers.groupai and managers.groupai:state()
	if gstate and gstate:whisper_mode() then
		return best_target, best_prio_slot, best_reaction
	end

	local revive_pos
	if data.objective and data.objective.type == "revive" and alive(data.objective.follow_unit) then
		revive_pos = data.objective.follow_unit:position()
	end

	local best_cloaker
	local best_cloaker_score
	local best_cloaker_reaction

	for _, att_data in pairs(attention_objects) do
		local att_unit = att_data and att_data.unit
		if att_data and att_data.identified and (att_data.verified or att_data.nearly_visible) and _is_cloaker(att_unit) then
			local dis = mvec3_dis(data.m_pos, att_data.m_pos)
			if dis <= 2800 then
				local reaction = reaction_func and reaction_func(data, att_data, not CopLogicAttack._can_move(data))
					or TeamAILogicBase._chk_reaction_to_attention_object(data, att_data, not CopLogicAttack._can_move(data))
				if reaction and reaction >= AIAttentionObject.REACT_AIM then
					local score = dis
					if _is_cloaker_charging(att_unit) then
						score = score * 0.25
					elseif dis <= 1200 then
						score = score * 0.5
					end
					if revive_pos and mvec3_dis(revive_pos, att_data.m_pos) <= 1000 then
						score = score * 0.35
					end
					if not best_cloaker_score or score < best_cloaker_score then
						best_cloaker = att_data
						best_cloaker_score = score
						best_cloaker_reaction = math.max(reaction, AIAttentionObject.REACT_SHOOT)
					end
				end
			end
		end
	end

	if best_cloaker then
		best_cloaker.reaction = best_cloaker_reaction
		return best_cloaker, 1, best_cloaker_reaction
	end

	return best_target, best_prio_slot, best_reaction
end
