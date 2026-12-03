function onThink(interval, lastExecution)
	db.query([[
		CREATE TABLE IF NOT EXISTS z_tutor_weekly_salary (
			account_id INT NOT NULL,
			account_name VARCHAR(32) NOT NULL,
			week_key VARCHAR(10) NOT NULL,
			seconds_online INT UNSIGNED NOT NULL DEFAULT 0,
			paid TINYINT(1) NOT NULL DEFAULT 0,
			coins_paid INT UNSIGNED NOT NULL DEFAULT 0,
			updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
			PRIMARY KEY (account_id, week_key)
		) ENGINE=InnoDB
	]])

	db.query([[
		CREATE TABLE IF NOT EXISTS z_tutor_salary_history (
			id INT AUTO_INCREMENT PRIMARY KEY,
			account_id INT NOT NULL,
			account_name VARCHAR(32) NOT NULL,
			week_key VARCHAR(10) NOT NULL,
			seconds_online INT UNSIGNED NOT NULL,
			coins_paid INT UNSIGNED NOT NULL,
			paid_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
			INDEX idx_tutor_salary_account(account_id),
			INDEX idx_tutor_salary_week(week_key)
		) ENGINE=InnoDB
	]])

	local weekKey = os.date("%Y-%W")
	db.query("INSERT INTO z_tutor_weekly_salary (account_id, account_name, week_key, seconds_online) " ..
		"SELECT a.id, a.name, " .. db.escapeString(weekKey) .. ", 60 " ..
		"FROM accounts a " ..
		"JOIN players p ON p.account_id=a.id " ..
		"JOIN players_online po ON po.player_id=p.id " ..
		"WHERE a.type=2 " ..
		"GROUP BY a.id, a.name " ..
		"ON DUPLICATE KEY UPDATE seconds_online=seconds_online+60, account_name=VALUES(account_name)")

	if os.date("%w") == "0" and tonumber(os.date("%H")) >= 23 and tonumber(os.date("%M")) >= 50 then
		local resultId = db.storeQuery("SELECT w.account_id, w.account_name, w.seconds_online " ..
			"FROM z_tutor_weekly_salary w JOIN accounts a ON a.id=w.account_id " ..
			"WHERE w.week_key=" .. db.escapeString(weekKey) .. " AND w.paid=0 AND w.seconds_online>=108000 AND a.type=2")
		if resultId ~= false then
			repeat
				local accountId = result.getNumber(resultId, "account_id")
				local accountName = result.getString(resultId, "account_name")
				local secondsOnline = result.getNumber(resultId, "seconds_online")

				db.asyncQuery("UPDATE accounts SET coins=coins+25 WHERE id=" .. accountId .. " AND type=2")
				db.asyncQuery("UPDATE z_tutor_weekly_salary SET paid=1, coins_paid=25 " ..
					"WHERE account_id=" .. accountId .. " AND week_key=" .. db.escapeString(weekKey) .. " AND paid=0")
				db.asyncQuery("INSERT INTO z_tutor_salary_history " ..
					"(account_id, account_name, week_key, seconds_online, coins_paid) VALUES (" ..
					accountId .. ", " .. db.escapeString(accountName) .. ", " .. db.escapeString(weekKey) ..
					", " .. secondsOnline .. ", 25)")
			until not result.next(resultId)
			result.free(resultId)
		end
	end

	return true
end
