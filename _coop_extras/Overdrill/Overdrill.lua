if not managers or not managers.job or not managers.mission or not Global or not Global.game_settings then
	return
end

if managers.job:current_level_id() == "red2" and (Global.game_settings.difficulty == "overkill_290" or Global.game_settings.difficulty == "sm_wish") then
	_G.Overdrill = true
	if managers.chat then
		managers.chat:_receive_message(1, "Overdrill", "Ativado!", Color.green)
	end
	for _, script in pairs(managers.mission:scripts()) do
		for _, element in pairs(script:elements()) do
			for _, trigger in pairs(element:values().trigger_list or {}) do
				if trigger.notify_unit_sequence == "light_on" then
					element:on_executed()
				end
			end
		end
	end
elseif managers.chat then
	managers.chat:_receive_message(1, "Overdrill", "Requer First World Bank (Death Wish ou Death Sentence).", Color.yellow)
end
