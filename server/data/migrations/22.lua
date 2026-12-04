function onUpdateDatabase()
	print("> Updating database to version 22 (adding reward and marriage support)")

	local marriageStatus = db.storeQuery("SELECT 1 FROM `information_schema`.`COLUMNS` WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = 'players' AND `COLUMN_NAME` = 'marriage_status'")
	if marriageStatus then
		result.free(marriageStatus)
	else
		db.query("ALTER TABLE `players` ADD `marriage_status` tinyint(1) NOT NULL DEFAULT 0")
	end

	local marriageSpouse = db.storeQuery("SELECT 1 FROM `information_schema`.`COLUMNS` WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = 'players' AND `COLUMN_NAME` = 'marriage_spouse'")
	if marriageSpouse then
		result.free(marriageSpouse)
	else
		db.query("ALTER TABLE `players` ADD `marriage_spouse` int(11) NOT NULL DEFAULT 0")
	end

	db.query([[CREATE TABLE IF NOT EXISTS `player_rewards` (
		`player_id` int(11) NOT NULL,
		`sid` int(11) NOT NULL,
		`pid` int(11) NOT NULL DEFAULT '0',
		`itemtype` smallint(6) NOT NULL,
		`count` smallint(5) NOT NULL DEFAULT '0',
		`attributes` blob NOT NULL,
		UNIQUE KEY `player_id_2` (`player_id`, `sid`),
		FOREIGN KEY (`player_id`) REFERENCES `players`(`id`) ON DELETE CASCADE
	) ENGINE=InnoDB]])
	return true
end
