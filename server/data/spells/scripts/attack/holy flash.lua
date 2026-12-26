local combats = {}
for ticks = 7, 11 do
  local combat = Combat()
  combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
  combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SMALLHOLY)

  local condition = Condition(CONDITION_DAZZLED)
  condition:setParameter(CONDITION_PARAM_DELAYED, true)
  condition:addDamage(ticks, 3000, -20)
  combat:setCondition(condition)
  combats[ticks] = combat
end

function onCastSpell(creature, var)
  local combat = combats[math.random(7, 11)]
  return combat:execute(creature, var)
end
