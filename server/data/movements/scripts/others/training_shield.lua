-- Hooks de Equip/DeEquip dos Escudos de Treinamento (Shielding ativo apenas em Training Monk)
-- Codificação obrigatória: ISO-8859-1

function onEquip(player, item, slot, isCheck)
	if isCheck then
		return true
	end
	if TrainingWeapons and TrainingWeapons.onEquipShield then
		TrainingWeapons.onEquipShield(player, item, slot)
	end
	return true
end

function onDeEquip(player, item, slot, isCheck)
	if isCheck then
		return true
	end
	if TrainingWeapons and TrainingWeapons.stopShieldTicker then
		TrainingWeapons.stopShieldTicker(player:getId())
	end
	return true
end
