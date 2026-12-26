-- Classic PvE debuffs for traditional spells (Expose Weakness / Sap Strength)
ClassicDebuffs = ClassicDebuffs or {
	expose = {},
	sap = {}
}

local function purgeExpired(map, nowMs)
	local count = 0
	for _ in pairs(map) do
		count = count + 1
		if count > 200 then
			for k, exp in pairs(map) do
				if exp <= nowMs then
					map[k] = nil
				end
			end
			break
		end
	end
end

function ClassicDebuffs.setExposeWeakness(cid, durationMs)
	local nowMs = os.mtime()
	purgeExpired(ClassicDebuffs.expose, nowMs)
	ClassicDebuffs.expose[cid] = nowMs + (durationMs or 8000)
end

function ClassicDebuffs.setSapStrength(cid, durationMs)
	local nowMs = os.mtime()
	purgeExpired(ClassicDebuffs.sap, nowMs)
	ClassicDebuffs.sap[cid] = nowMs + (durationMs or 8000)
end

function ClassicDebuffs.hasExposeWeakness(cid)
	local exp = ClassicDebuffs.expose[cid]
	if not exp then return false end
	if exp <= os.mtime() then
		ClassicDebuffs.expose[cid] = nil
		return false
	end
	return true
end

function ClassicDebuffs.hasSapStrength(cid)
	local exp = ClassicDebuffs.sap[cid]
	if not exp then return false end
	if exp <= os.mtime() then
		ClassicDebuffs.sap[cid] = nil
		return false
	end
	return true
end
