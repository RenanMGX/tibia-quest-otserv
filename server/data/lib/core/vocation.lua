local SUPER_VOCATION_BASE = {
	[11] = 1, [12] = 1,
	[13] = 2, [14] = 2,
	[15] = 3, [16] = 3,
	[17] = 4, [18] = 4,
}

function Vocation.getBase(self)
	local mappedBase = SUPER_VOCATION_BASE[self:getId()]
	if mappedBase then
		return Vocation(mappedBase)
	end
	local demotion = self:getDemotion()
	while demotion do
		local tmp = demotion:getDemotion()
		if not tmp then
			return demotion
		end
		demotion = tmp
	end
	return self
end
