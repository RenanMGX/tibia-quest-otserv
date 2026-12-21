-- Uso direto dos itens de treinamento (auto-equip e bloqueio de pesca fora de Training Monk)
-- Codificação obrigatória: ISO-8859-1

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if TrainingWeapons and TrainingWeapons.onUseItem then
		return TrainingWeapons.onUseItem(player, item, target)
	end
	player:sendCancelMessage("Este item de treinamento só funciona equipado contra Training Monks.")
	player:getPosition():sendMagicEffect(CONST_ME_POFF)
	return true
end
