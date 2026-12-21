-- Bloqueio de uso direto da Vara de Treinamento em água/tiles (Training Monk apenas)
-- Codificação obrigatória: ISO-8859-1

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if TrainingWeapons and TrainingWeapons.isTrainingMonk(target) then
		player:sendTextMessage(MESSAGE_STATUS_SMALL,
			"Equipe a vara de treinamento na mão e ataque o Training Monk para treinar Fishing.")
		return true
	end
	player:sendCancelMessage("Esta vara de treinamento só funciona equipada contra Training Monks (não pesca peixes).")
	player:getPosition():sendMagicEffect(CONST_ME_POFF)
	return true
end
