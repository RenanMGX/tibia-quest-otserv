-- Script unificado das Armas de Treinamento Consumíveis
-- Codificação obrigatória: ISO-8859-1

local meleeCombat = Combat()
meleeCombat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
meleeCombat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HITAREA)
meleeCombat:setParameter(COMBAT_PARAM_BLOCKARMOR, false)
meleeCombat:setFormula(COMBAT_FORMULA_DAMAGE, 0, -1, 0, -1)

local distanceCombat = Combat()
distanceCombat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
distanceCombat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HITAREA)
distanceCombat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_ARROW)
distanceCombat:setParameter(COMBAT_PARAM_BLOCKARMOR, false)
distanceCombat:setFormula(COMBAT_FORMULA_DAMAGE, 0, -1, 0, -1)

local wandCombat = Combat()
wandCombat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
wandCombat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_ENERGYHIT)
wandCombat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_ENERGY)
wandCombat:setFormula(COMBAT_FORMULA_DAMAGE, 0, -1, 0, -1)

local fishingCombat = Combat()
fishingCombat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
fishingCombat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_WATERSPLASH)
fishingCombat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SMALLICE)
fishingCombat:setFormula(COMBAT_FORMULA_DAMAGE, 0, -1, 0, -1)

local COMBAT_BY_KIND = {
	melee = meleeCombat,
	distance = distanceCombat,
	wand = wandCombat,
	fishing = fishingCombat
}

function onUseWeapon(player, variant)
	if not TrainingWeapons then
		return false
	end

	local weaponItem, cfg, slot = TrainingWeapons.getEquippedWeapon(player)
	if not weaponItem or not cfg then
		return false
	end

	local targetId = variant:getNumber()
	local target = targetId ~= 0 and Creature(targetId) or nil
	if not TrainingWeapons.isTrainingMonk(target) then
		TrainingWeapons.warnOnlyMonk(player)
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	local combat = COMBAT_BY_KIND[cfg.combatKind] or meleeCombat
	if not combat:execute(player, variant) then
		return false
	end

	TrainingWeapons.ensureShieldTicker(player)
	TrainingWeapons.grantSkill(player, cfg)
	TrainingWeapons.consumeCharge(player, weaponItem, cfg, nil, slot)
	return true
end
