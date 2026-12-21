<?php
if(!defined('INITIALIZED'))
	exit;

class SeasonalEvents
{
	public static function getCatalog()
	{
		return array(
			'christmas' => array(
				'key' => 'christmas',
				'name' => 'Evento de Natal',
				'short_name' => 'Natal',
				'period_label' => '20/12 a 28/12 (5 dias antes e 3 depois do Natal)',
				'start_month' => 12,
				'start_day' => 20,
				'end_month' => 12,
				'end_day' => 28,
				'xp_bonus' => 25,
				'command' => '!natal',
				'banner_title' => 'Feliz Natal! Evento Sazonal Ativo',
				'banner_desc' => 'Bônus de +25% XP no jogo e Presente Diário de Natal (Santa Hat, Candy Canes, Snowballs, Golden Raid Token, Mystery Box e Crystal Coins) usando !natal.',
				'rewards_summary' => 'Santa Hat, 5x Candy Cane, 10x Snowball, 1x Golden Raid Token, 1x Mystery Box e 3x Crystal Coins (diário)'
			),
			'new_year' => array(
				'key' => 'new_year',
				'name' => 'Evento de Ano Novo',
				'short_name' => 'Ano Novo',
				'period_label' => '29/12 a 04/01 (3 dias antes e 3 depois do Ano Novo)',
				'start_month' => 12,
				'start_day' => 29,
				'end_month' => 1,
				'end_day' => 4,
				'xp_bonus' => 35,
				'command' => '!anonovo',
				'banner_title' => 'Feliz Ano Novo! Evento de Réveillon Ativo',
				'banner_desc' => 'Bônus de +35% XP no jogo e Recompensa Diária de Ano Novo (Party Hat, Fireworks Rockets, Party Trumpet, Golden Raid Tokens, Mystery Box e Crystal Coins) usando !anonovo.',
				'rewards_summary' => 'Party Hat, 5x Fireworks Rocket, Party Trumpet, 2x Golden Raid Token, 1x Mystery Box e 5x Crystal Coins (diário)'
			)
		);
	}

	public static function ensureSchema($SQL)
	{
		static $ensured = false;
		if($ensured || !$SQL)
			return;

		try
		{
			$SQL->exec("
				CREATE TABLE IF NOT EXISTS `seasonal_events` (
					`event_key` VARCHAR(32) NOT NULL,
					`mode` VARCHAR(16) NOT NULL DEFAULT 'auto',
					`updated_by` VARCHAR(64) NOT NULL DEFAULT '',
					`updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
					PRIMARY KEY (`event_key`)
				) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
			");

			$stmt = $SQL->prepare("INSERT IGNORE INTO `seasonal_events` (`event_key`, `mode`, `updated_by`) VALUES (?, 'auto', 'system')");
			foreach(self::getCatalog() as $key => $info)
				$stmt->execute(array($key));

			$ensured = true;
		}
		catch(PDOException $e)
		{
			// Ignore schema errors during early boot
		}
	}

	public static function getStates($SQL)
	{
		self::ensureSchema($SQL);
		$catalog = self::getCatalog();
		$rowsByKey = array();

		try
		{
			$rows = $SQL->query("SELECT `event_key`, `mode`, `updated_by`, `updated_at`, UNIX_TIMESTAMP(`updated_at`) AS `updated_ts` FROM `seasonal_events`")->fetchAll();
			foreach($rows as $row)
				$rowsByKey[$row['event_key']] = $row;
		}
		catch(PDOException $e)
		{
			// Fallback to auto
		}

		$states = array();
		$eligible = array();
		foreach($catalog as $key => $info)
		{
			$row = isset($rowsByKey[$key]) ? $rowsByKey[$key] : array(
				'mode' => 'auto',
				'updated_by' => 'system',
				'updated_at' => '-',
				'updated_ts' => 0
			);
			$mode = isset($row['mode']) ? (string)$row['mode'] : 'auto';
			$inWindow = self::isDateInWindow($info);

			if($mode === 'forced_on')
				$isEligible = true;
			elseif($mode === 'forced_off')
				$isEligible = false;
			else
				$isEligible = $inWindow;

			if($isEligible)
				$eligible[$key] = array(
					'priority' => ($mode === 'forced_on') ? 2 : 1,
					'ts' => (int)$row['updated_ts']
				);

			$states[$key] = array(
				'info' => $info,
				'mode' => $mode,
				'in_window' => $inWindow,
				'active' => false,
				'updated_by' => (string)$row['updated_by'],
				'updated_at' => (string)$row['updated_at'],
				'updated_ts' => (int)$row['updated_ts']
			);
		}

		// Regra de exclusividade: apenas 1 evento sazonal ativo por vez (forced_on > auto; desempate por updated_at)
		if(!empty($eligible))
		{
			$winnerKey = null;
			$winnerPriority = -1;
			$winnerTs = -1;
			foreach($eligible as $k => $meta)
			{
				$prio = $meta['priority'];
				$ts = $meta['ts'];
				if($winnerKey === null || $prio > $winnerPriority || ($prio === $winnerPriority && $ts > $winnerTs))
				{
					$winnerKey = $k;
					$winnerPriority = $prio;
					$winnerTs = $ts;
				}
			}
			if($winnerKey !== null && isset($states[$winnerKey]))
				$states[$winnerKey]['active'] = true;
		}

		return $states;
	}

	public static function isDateInWindow($info, $timestamp = null)
	{
		if($timestamp === null)
			$timestamp = time();

		$m = (int)date('n', $timestamp);
		$d = (int)date('j', $timestamp);
		$md = $m * 100 + $d;
		$startMd = $info['start_month'] * 100 + $info['start_day'];
		$endMd = $info['end_month'] * 100 + $info['end_day'];

		if($startMd <= $endMd)
			return ($md >= $startMd && $md <= $endMd);

		return ($md >= $startMd || $md <= $endMd);
	}

	public static function getActiveEvent($SQL)
	{
		$states = self::getStates($SQL);
		$activeList = array();

		foreach($states as $key => $state)
		{
			if($state['active'])
				$activeList[$key] = $state;
		}

		if(empty($activeList))
			return null;

		if(count($activeList) === 1)
			return reset($activeList);

		// Pick most recently updated if multiple are active
		$best = null;
		foreach($activeList as $state)
		{
			if($best === null || $state['updated_ts'] > $best['updated_ts'])
				$best = $state;
		}
		return $best;
	}

	public static function setEventMode($SQL, $eventKey, $mode, $adminName)
	{
		$catalog = self::getCatalog();
		if(!isset($catalog[$eventKey]))
			return false;

		$allowed = array('auto', 'forced_on', 'forced_off');
		if(!in_array($mode, $allowed, true))
			return false;

		self::ensureSchema($SQL);

		// Se estiver iniciando este evento manualmente, garante que nenhum outro fique ativo ao mesmo tempo
		if($mode === 'forced_on')
		{
			$currentStates = self::getStates($SQL);
			$offStmt = $SQL->prepare("
				INSERT INTO `seasonal_events` (`event_key`, `mode`, `updated_by`)
				VALUES (?, ?, ?)
				ON DUPLICATE KEY UPDATE `mode` = VALUES(`mode`), `updated_by` = VALUES(`updated_by`), `updated_at` = NOW()
			");
			foreach($currentStates as $otherKey => $otherState)
			{
				if($otherKey === $eventKey)
					continue;
				if($otherState['active'] || $otherState['mode'] === 'forced_on')
				{
					$fallbackMode = $otherState['in_window'] ? 'forced_off' : 'auto';
					$offStmt->execute(array($otherKey, $fallbackMode, (string)$adminName));
				}
			}
		}

		$stmt = $SQL->prepare("
			INSERT INTO `seasonal_events` (`event_key`, `mode`, `updated_by`)
			VALUES (?, ?, ?)
			ON DUPLICATE KEY UPDATE `mode` = VALUES(`mode`), `updated_by` = VALUES(`updated_by`), `updated_at` = NOW()
		");
		return $stmt->execute(array($eventKey, $mode, (string)$adminName));
	}
}
?>
