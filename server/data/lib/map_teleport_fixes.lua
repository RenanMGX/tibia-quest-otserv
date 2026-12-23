MapTeleportFixes = {
	-- Teleports (itemid 1387) in realmap.otbm whose map-defined destination points
	-- to a missing/corrupted coordinate (e.g. (195, 61836, 7), (100, 102, 7), (48814, 49422, 0)).
	-- Only unscripted teleports (uid == 0 and aid == 0) are removed on startup.
	BROKEN_PORTAL_POSITIONS = {
		Position(33082, 31045, 6),  -- Emperor's Castle / Razachai -> (195, 61836, 7)
		Position(33123, 31692, 11), -- Inquisition Zugurosh duplicate -> (100, 102, 7), keeps uid 2157
		Position(33339, 31632, 13), -- Inquisition -> (48814, 49422, 0)
		Position(33321, 31671, 11), -- Grimvale -> (48814, 49422, 0)
		Position(33322, 31671, 11), -- Grimvale -> (48814, 49422, 0)
		Position(33318, 31674, 11), -- Grimvale -> (48814, 49422, 0)
		Position(33318, 31675, 11), -- Grimvale -> (48814, 49422, 0)
		Position(33321, 31678, 11), -- Grimvale -> (48814, 49422, 0)
		Position(33322, 31678, 11), -- Grimvale -> (48814, 49422, 0)
		Position(33554, 31518, 10), -- Zarganash unmapped z=14
		Position(33570, 31444, 10), -- Zarganash unmapped z=14
		Position(33607, 31492, 10), -- Zarganash unmapped z=14
		Position(33609, 31521, 10), -- Zarganash unmapped z=14
	},
}

local function removeUnscriptedPortalAt(pos)
	local tile = Tile(pos)
	if not tile then
		return
	end

	local items = tile:getItems()
	if not items then
		return
	end

	for i = #items, 1, -1 do
		local item = items[i]
		if item and item:getId() == 1387 and item:getUniqueId() == 0 and item:getActionId() == 0 then
			item:remove()
		end
	end
end

function MapTeleportFixes.apply()
	for i = 1, #MapTeleportFixes.BROKEN_PORTAL_POSITIONS do
		removeUnscriptedPortalAt(MapTeleportFixes.BROKEN_PORTAL_POSITIONS[i])
	end
end
