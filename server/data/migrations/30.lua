function onUpdateDatabase()
	print("> Updating database to version 31 (players.manaspent BIGINT UNSIGNED)")
	db.query("ALTER TABLE `players` MODIFY COLUMN `manaspent` BIGINT(20) UNSIGNED NOT NULL DEFAULT '0';")
	return true
end
