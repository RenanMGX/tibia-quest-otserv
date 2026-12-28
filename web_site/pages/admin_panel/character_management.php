<?php
if(!defined('INITIALIZED'))
	exit;

if(!$admin_panel->canAccessModule('character_management'))
{
	$main_content .= '<div class="alert alert-error">Você não tem permissão para acessar o módulo de personagens.</div>';
	return;
}

$actorPermLevel = (int)$admin_panel->getPermissionLevel();
$canKick = $admin_panel->hasPermission('kick');
$canBanAccount = $admin_panel->hasPermission('ban_account');
$canTeleport = $admin_panel->hasPermission('teleport_temple');
$canClearSkull = $admin_panel->hasPermission('clear_skull');
$canManageCoins = $admin_panel->hasPermission('manage_coins');
$canSendItems = $admin_panel->hasPermission('send_items');
$canBanIp = $admin_panel->hasPermission('ban_ip');
$canEditChar = $admin_panel->hasPermission('edit_character');
$canDeleteChar = $admin_panel->hasPermission('delete_character');
$canManageEvents = $admin_panel->hasPermission('manage_events');
$isSuperAdmin = AdminDbEditor::isSuperAdmin($admin_panel);

$csrfToken = AdminPanel::getCSRFToken();
$notice = AdminPanel::consumeFlash();

function adminEnsureControlPayloadColumn($SQL)
{
	try
	{
		$SQL->query("CREATE TABLE IF NOT EXISTS `server_control_requests` (
			`id` INT NOT NULL AUTO_INCREMENT,
			`action` VARCHAR(64) NOT NULL,
			`payload` TEXT NULL,
			`requested_by` VARCHAR(64) NOT NULL DEFAULT '',
			`status` VARCHAR(20) NOT NULL DEFAULT 'pending',
			`requested_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
			`processed_at` TIMESTAMP NULL DEFAULT NULL,
			PRIMARY KEY (`id`),
			KEY `idx_status` (`status`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;");
		$col = $SQL->query("SHOW COLUMNS FROM `server_control_requests` LIKE 'payload'")->fetch();
		if(!$col)
			$SQL->query("ALTER TABLE `server_control_requests` ADD COLUMN `payload` TEXT NULL AFTER `action`");
	}
	catch(PDOException $e) {}
}

$vocations = array(
	0 => 'Sem vocação',
	1 => 'Sorcerer',
	2 => 'Druid',
	3 => 'Paladin',
	4 => 'Knight',
	5 => 'Master Sorcerer',
	6 => 'Elder Druid',
	7 => 'Royal Paladin',
	8 => 'Elite Knight',
	11 => 'Inferno Sorcerer',
	12 => 'Void Sorcerer',
	13 => 'Terra Druid',
	14 => 'Frost Druid',
	15 => 'Holy Paladin',
	16 => 'Iron Paladin',
	17 => 'Blood Knight',
	18 => 'Templar Knight',
	19 => 'Tempest Sorcerer',
	20 => 'Monk',
	21 => 'Exalted Monk',
	22 => 'Storm Monk',
	23 => 'Jade Monk',
	24 => 'The Others'
);

$superBaseVocMap = array(
	11 => 5, 12 => 5,
	13 => 6, 14 => 6,
	15 => 7, 16 => 7,
	17 => 8, 18 => 8,
	19 => 5,
	22 => 21, 23 => 21
);

$manageCharId = isset($_REQUEST['manage_char']) ? (int)$_REQUEST['manage_char'] : 0;

if($_SERVER['REQUEST_METHOD'] === 'POST')
{
	if(!AdminPanel::validateCSRFToken())
	{
		$notice = '<div class="alert alert-error">Token de segurança inválido. Recarregue a página e tente novamente.</div>';
	}
	else
	{
		$charAction = isset($_POST['char_action']) ? (string)$_POST['char_action'] : '';
		$targetCharId = isset($_POST['target_char_id']) ? (int)$_POST['target_char_id'] : 0;
		$manageCharId = $targetCharId > 0 ? $targetCharId : $manageCharId;

		$targetChar = null;
		if($targetCharId > 0)
		{
			$stmt = $SQL->prepare('SELECT p.*, a.name AS account_name, a.page_access AS account_access, a.premium_points, a.premdays FROM players p JOIN accounts a ON a.id = p.account_id WHERE p.id = ? LIMIT 1');
			$stmt->execute(array($targetCharId));
			$targetChar = $stmt->fetch();
		}

		$isTargetOwner = $targetChar && (
			AdminPanel::isOwnerAccount((int)$targetChar['account_id'], (string)$targetChar['account_name']) ||
			(int)$targetChar['account_access'] >= AdminPanel::PERM_OWNER ||
			(int)$targetChar['group_id'] === AdminPanel::GROUP_GOD_OWNER
		);
		$isSameAccount = $targetChar && ((int)$targetChar['account_id'] === (int)$account_logged->getId());
		$isHigherOrEqualStaff = $targetChar && !$isSuperAdmin && !$isSameAccount && (
			(int)$targetChar['account_access'] >= $actorPermLevel ||
			($actorPermLevel < AdminPanel::PERM_ADMIN && (int)$targetChar['group_id'] >= AdminPanel::GROUP_GAMEMASTER) ||
			((int)$targetChar['group_id'] >= AdminPanel::GROUP_GOD)
		);
		$isProtectedTarget = $isTargetOwner || $isHigherOrEqualStaff;

		if($charAction === 'kick_player' && $targetChar)
		{
			if(!$canKick || ($isProtectedTarget && !$isSuperAdmin))
			{
				$notice = '<div class="alert alert-error">Você não tem permissão para kickar este personagem (cargo ou conta protegida).</div>';
			}
			else
			{
				adminEnsureControlPayloadColumn($SQL);
				$stmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES ('kick', ?, ?, 'pending')");
				$stmt->execute(array($targetChar['name'], $account_logged->getName()));
				AdminPanel::logAction($account_logged->getId(), 'KICK_CHARACTER', 'Kick solicitado para ' . $targetChar['name'], $targetCharId, true);
				$notice = '<div class="alert alert-success">Kick enviado para <strong>' . htmlspecialchars($targetChar['name']) . '</strong>! O servidor desconectará o personagem em até 10 segundos.</div>';
			}
		}
		elseif(($charAction === 'ban_account' || $charAction === 'unban_account') && $targetChar)
		{
			if(!$canBanAccount)
			{
				$notice = '<div class="alert alert-error">Você não tem permissão para banir/desbanir contas.</div>';
			}
			elseif((int)$targetChar['account_id'] === (int)$account_logged->getId() || $isProtectedTarget)
			{
				$notice = '<div class="alert alert-error">Esta conta é protegida e não pode ser banida pelo painel.</div>';
			}
			else
			{
				if($charAction === 'ban_account')
				{
					$reason = trim((string)(isset($_POST['ban_reason']) ? $_POST['ban_reason'] : ''));
					if($reason === '')
						$reason = 'Banimento administrativo';
					$days = max(0, (int)(isset($_POST['ban_days']) ? $_POST['ban_days'] : 0));
					$expires = $days > 0 ? time() + ($days * 86400) : 0;
					$mod = $SQL->query('SELECT id FROM players WHERE account_id = ' . (int)$account_logged->getId() . ' ORDER BY id ASC LIMIT 1')->fetch();
					$bannedBy = $mod ? (int)$mod['id'] : 1;

					$stmt = $SQL->prepare('INSERT INTO account_bans (account_id, reason, banned_at, expires_at, banned_by) VALUES (?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE reason = VALUES(reason), banned_at = VALUES(banned_at), expires_at = VALUES(expires_at), banned_by = VALUES(banned_by)');
					$stmt->execute(array((int)$targetChar['account_id'], $reason, time(), $expires, $bannedBy));

					adminEnsureControlPayloadColumn($SQL);
					$kStmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES ('kick', ?, ?, 'pending')");
					$kStmt->execute(array($targetChar['name'], $account_logged->getName()));

					AdminPanel::logAction($account_logged->getId(), 'BAN_ACCOUNT', 'Conta ' . $targetChar['account_name'] . ' banida via char ' . $targetChar['name'] . ' (' . $reason . ')', (int)$targetChar['account_id'], true);
					$notice = '<div class="alert alert-success">Conta <strong>' . htmlspecialchars($targetChar['account_name']) . '</strong> banida e kick solicitado!</div>';
				}
				else
				{
					$stmt = $SQL->prepare('DELETE FROM account_bans WHERE account_id = ?');
					$stmt->execute(array((int)$targetChar['account_id']));
					AdminPanel::logAction($account_logged->getId(), 'UNBAN_ACCOUNT', 'Conta ' . $targetChar['account_name'] . ' desbanida via char ' . $targetChar['name'], (int)$targetChar['account_id'], true);
					$notice = '<div class="alert alert-success">Conta <strong>' . htmlspecialchars($targetChar['account_name']) . '</strong> desbanida com sucesso!</div>';
				}
			}
		}
		elseif($charAction === 'teleport_temple' && $targetChar)
		{
			if(!$canTeleport || ($isProtectedTarget && !$isSuperAdmin))
			{
				$notice = '<div class="alert alert-error">Sem permissão para teleportar este personagem.</div>';
			}
			else
			{
				$stmt = $SQL->prepare('UPDATE players SET posx = 0, posy = 0, posz = 0 WHERE id = ?');
				$stmt->execute(array($targetCharId));
				AdminPanel::logAction($account_logged->getId(), 'TELEPORT_TEMPLE', 'Templo resetado para ' . $targetChar['name'], $targetCharId, true);
				$notice = '<div class="alert alert-success">Posição de <strong>' . htmlspecialchars($targetChar['name']) . '</strong> resetada para o templo (efetivo no próximo login/se offline).</div>';
			}
		}
		elseif($charAction === 'clear_skull' && $targetChar)
		{
			if(!$canClearSkull || ($isProtectedTarget && !$isSuperAdmin))
			{
				$notice = '<div class="alert alert-error">Sem permissão para limpar skull deste personagem.</div>';
			}
			else
			{
				$stmt = $SQL->prepare('UPDATE players SET skull = 0, skulltime = 0 WHERE id = ?');
				$stmt->execute(array($targetCharId));
				AdminPanel::logAction($account_logged->getId(), 'CLEAR_SKULL', 'Skull removida de ' . $targetChar['name'], $targetCharId, true);
				$notice = '<div class="alert alert-success">Skull de <strong>' . htmlspecialchars($targetChar['name']) . '</strong> removida com sucesso.</div>';
			}
		}
		elseif($charAction === 'trigger_player_event' && $targetChar)
		{
			if(!$canManageEvents || ($isProtectedTarget && !$isSuperAdmin))
			{
				$notice = '<div class="alert alert-error">Você não possui permissão para disparar eventos para este personagem.</div>';
			}
			else
			{
				$eventType = isset($_POST['player_event_type']) ? trim((string)$_POST['player_event_type']) : '';
				$safeCharName = str_replace('|', '', (string)$targetChar['name']);
				$payload = '';
				$summaryLabel = '';

				if($eventType === 'lottery')
				{
					$prizeMode = isset($_POST['lottery_prize']) ? (string)$_POST['lottery_prize'] : 'random';
					if(!in_array($prizeMode, array('random', 'mystery_box', 'token'), true))
						$prizeMode = 'random';
					$broadcast = (isset($_POST['lottery_broadcast']) && $_POST['lottery_broadcast'] === '1') ? '1' : '0';
					$payload = 'lottery|' . $safeCharName . '|' . $prizeMode . '|' . $broadcast;
					$summaryLabel = 'Loteria Online (' . $prizeMode . ($broadcast === '1' ? ', com broadcast' : ', privado') . ')';
				}
				elseif($eventType === 'level_milestone')
				{
					$lvl = isset($_POST['milestone_level']) ? (int)$_POST['milestone_level'] : 0;
					$validLevels = array(8, 40, 50, 75, 100, 150, 200);
					if(!in_array($lvl, $validLevels, true))
					{
						$notice = '<div class="alert alert-error">Marco de nível inválido.</div>';
					}
					else
					{
						$force = (isset($_POST['milestone_force']) && $_POST['milestone_force'] === '1') ? '1' : '0';
						$payload = 'level_milestone|' . $safeCharName . '|' . $lvl . '|' . $force;
						$summaryLabel = 'Bônus de Nível ' . $lvl . ($force === '1' ? ' (forçado)' : '');
					}
				}
				elseif($eventType === 'custom_reward_afk')
				{
					$gold = max(0, (int)(isset($_POST['custom_gold']) ? $_POST['custom_gold'] : 0));
					$itemId = max(0, (int)(isset($_POST['custom_item_id']) ? $_POST['custom_item_id'] : 0));
					$itemCount = max(1, (int)(isset($_POST['custom_item_count']) ? $_POST['custom_item_count'] : 1));
					$title = trim(str_replace(array('|', "\r", "\n"), ' ', (string)(isset($_POST['custom_title']) ? $_POST['custom_title'] : '')));
					if($title === '')
						$title = 'Premio Administrativo';
					$title = function_exists('mb_substr') ? mb_substr($title, 0, 60, 'UTF-8') : substr($title, 0, 60);
					if($gold <= 0 && $itemId <= 0)
					{
						$notice = '<div class="alert alert-error">Informe um valor de gold ou um ID de item válido para o prêmio personalizado.</div>';
					}
					else
					{
						$payload = 'custom_reward_afk|' . $safeCharName . '|' . $gold . '|' . $itemId . '|' . $itemCount . '|' . $title;
						$summaryLabel = 'Prêmio Anti-AFK "' . $title . '" (gold: ' . $gold . ', item: ' . $itemId . ' x' . $itemCount . ')';
					}
				}
				elseif($eventType === 'daily_open')
				{
					$resetToday = (isset($_POST['daily_reset']) && $_POST['daily_reset'] === '1') ? '1' : '0';
					$payload = 'daily_open|' . $safeCharName . '|' . $resetToday;
					$summaryLabel = $resetToday === '1' ? 'Liberar Daily Reward de hoje e abrir janela' : 'Abrir janela Daily Reward';
				}
				elseif($eventType === 'xp_boost' || $eventType === 'skill_boost')
				{
					$pct = max(5, min(500, (int)(isset($_POST['boost_percent']) ? $_POST['boost_percent'] : 30)));
					$mins = max(1, min(1440, (int)(isset($_POST['boost_minutes']) ? $_POST['boost_minutes'] : 60)));
					$payload = $eventType . '|' . $safeCharName . '|' . $pct . '|' . $mins;
					$summaryLabel = ($eventType === 'xp_boost' ? 'XP Boost' : 'Skill/ML Boost') . ' (+' . $pct . '% por ' . $mins . ' min)';
				}
				else
				{
					$notice = '<div class="alert alert-error">Tipo de evento inválido.</div>';
				}

				if($payload !== '')
				{
					adminEnsureControlPayloadColumn($SQL);
					$stmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES ('trigger_player_event', ?, ?, 'pending')");
					$stmt->execute(array($payload, $account_logged->getName()));
					AdminPanel::logAction($account_logged->getId(), 'TRIGGER_PLAYER_EVENT', $summaryLabel . ' -> ' . $targetChar['name'], $targetCharId, true);
					$notice = '<div class="alert alert-success">Evento <strong>' . htmlspecialchars($summaryLabel) . '</strong> enfileirado para <strong>' . htmlspecialchars($targetChar['name']) . '</strong>! O servidor executará em até 10 segundos (o personagem precisa estar online).</div>';
				}
			}
		}
		elseif($charAction === 'manage_coins' && $targetChar)
		{
			if(!$canManageCoins || ($isProtectedTarget && !$isSuperAdmin))
			{
				$notice = '<div class="alert alert-error">Você não possui permissão para alterar Premium Coins desta conta.</div>';
			}
			else
			{
				$coinOp = isset($_POST['coin_op']) ? (string)$_POST['coin_op'] : 'add';
				$coinAmount = max(0, (int)(isset($_POST['coin_amount']) ? $_POST['coin_amount'] : 0));
				$currentCoins = (int)$targetChar['premium_points'];

				if($coinOp === 'add')
					$newCoins = $currentCoins + $coinAmount;
				elseif($coinOp === 'remove')
					$newCoins = max(0, $currentCoins - $coinAmount);
				else
					$newCoins = $coinAmount;

				$stmt = $SQL->prepare('UPDATE accounts SET premium_points = ? WHERE id = ?');
				$stmt->execute(array($newCoins, (int)$targetChar['account_id']));
				AdminPanel::logAction($account_logged->getId(), 'MANAGE_PREMIUM_COINS', 'Conta ' . $targetChar['account_name'] . ': ' . $currentCoins . ' -> ' . $newCoins . ' (' . $coinOp . ' ' . $coinAmount . ')', (int)$targetChar['account_id'], true);
				$notice = '<div class="alert alert-success">Premium Coins da conta <strong>' . htmlspecialchars($targetChar['account_name']) . '</strong> atualizados: <strong>' . $currentCoins . ' &rarr; ' . $newCoins . '</strong>.</div>';
			}
		}
		elseif($charAction === 'send_items' && $targetChar)
		{
			if(!$canSendItems || ($isProtectedTarget && !$isSuperAdmin))
			{
				$notice = '<div class="alert alert-error">Você não possui permissão para enviar itens para este personagem.</div>';
			}
			else
			{
				$itemIds = isset($_POST['item_id']) && is_array($_POST['item_id']) ? $_POST['item_id'] : array();
				$itemCounts = isset($_POST['item_count']) && is_array($_POST['item_count']) ? $_POST['item_count'] : array();
				$itemNames = isset($_POST['item_name']) && is_array($_POST['item_name']) ? $_POST['item_name'] : array();

				$sentItems = array();
				foreach($itemIds as $idx => $rawId)
				{
					$itemId = (int)$rawId;
					$qty = isset($itemCounts[$idx]) ? max(1, (int)$itemCounts[$idx]) : 1;
					$customName = isset($itemNames[$idx]) ? trim((string)$itemNames[$idx]) : '';
					if($itemId <= 0)
						continue;

					$label = $customName !== '' ? $customName : ('Item #' . $itemId . ' (x' . $qty . ')');

					$sqlCom = $SQL->prepare('INSERT INTO z_ots_comunication (name, type, action, param1, param2, param3, param4, param5, param6, param7, delete_it) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)');
					$sqlCom->execute(array($targetChar['name'], 'login', 'give_item', $itemId, $qty, 0, 0, 'item', $label, ''));
					$comId = (int)$SQL->lastInsertId();

					try
					{
						$sqlHist = $SQL->prepare('INSERT INTO z_shop_history_item (id, to_name, to_account, from_nick, from_account, price, offer_id, trans_state, trans_start, trans_real) VALUES (?, ?, ?, ?, ?, 0, ?, ?, ?, 0)');
						$sqlHist->execute(array($comId, $targetChar['name'], (int)$targetChar['account_id'], 'Admin: ' . $account_logged->getName(), (int)$account_logged->getId(), $label, 'wait', time()));
					}
					catch(PDOException $e) {}

					$sentItems[] = $label . ' [ID ' . $itemId . ' x' . $qty . ']';
				}

				if(!empty($sentItems))
				{
					AdminPanel::logAction($account_logged->getId(), 'SEND_ITEMS_ADMIN', 'Itens enviados para ' . $targetChar['name'] . ': ' . implode(', ', $sentItems), $targetCharId, true);
					$notice = '<div class="alert alert-success">' . count($sentItems) . ' item(ns) enviado(s) para o Inbox/Depot de <strong>' . htmlspecialchars($targetChar['name']) . '</strong> (entrega em até 30s se online ou no próximo login):<br><small>' . htmlspecialchars(implode(' | ', $sentItems)) . '</small></div>';
				}
				else
				{
					$notice = '<div class="alert alert-error">Informe pelo menos um ID de item válido maior que 0.</div>';
				}
			}
		}
		elseif(($charAction === 'ban_ip' || $charAction === 'unban_ip') && $targetChar)
		{
			if(!$canBanIp)
			{
				$notice = '<div class="alert alert-error">Apenas Administradores podem banir/desbanir por IP.</div>';
			}
			elseif($isProtectedTarget)
			{
				$notice = '<div class="alert alert-error">Conta protegida: não é permitido banir o IP.</div>';
			}
			else
			{
				$rawIp = trim((string)(isset($_POST['ip_address']) ? $_POST['ip_address'] : ''));
				$ipLong = $rawIp !== '' ? ip2long($rawIp) : (int)$targetChar['lastip'];
				if($ipLong === false || (int)$ipLong === 0)
				{
					$notice = '<div class="alert alert-error">Endereço IP inválido ou personagem ainda não possui IP registrado.</div>';
				}
				else
				{
					$ipUnsigned = sprintf('%u', $ipLong);
					$ipReadable = long2ip((int)$ipLong);
					if($charAction === 'ban_ip')
					{
						$reason = trim((string)(isset($_POST['ip_ban_reason']) ? $_POST['ip_ban_reason'] : ''));
						if($reason === '')
							$reason = 'IP banido administrativamente';
						$days = max(0, (int)(isset($_POST['ip_ban_days']) ? $_POST['ip_ban_days'] : 0));
						$expires = $days > 0 ? time() + ($days * 86400) : 0;
						$mod = $SQL->query('SELECT id FROM players WHERE account_id = ' . (int)$account_logged->getId() . ' ORDER BY id ASC LIMIT 1')->fetch();
						$bannedBy = $mod ? (int)$mod['id'] : 1;

						$stmt = $SQL->prepare('INSERT INTO ip_bans (ip, reason, banned_at, expires_at, banned_by) VALUES (?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE reason = VALUES(reason), banned_at = VALUES(banned_at), expires_at = VALUES(expires_at), banned_by = VALUES(banned_by)');
						$stmt->execute(array($ipUnsigned, $reason, time(), $expires, $bannedBy));
						AdminPanel::logAction($account_logged->getId(), 'BAN_IP', 'IP ' . $ipReadable . ' banido (' . $reason . ')', $targetCharId, true);
						$notice = '<div class="alert alert-success">IP <strong>' . htmlspecialchars($ipReadable) . '</strong> banido com sucesso!</div>';
					}
					else
					{
						$stmt = $SQL->prepare('DELETE FROM ip_bans WHERE ip = ?');
						$stmt->execute(array($ipUnsigned));
						AdminPanel::logAction($account_logged->getId(), 'UNBAN_IP', 'IP ' . $ipReadable . ' desbanido', $targetCharId, true);
						$notice = '<div class="alert alert-success">IP <strong>' . htmlspecialchars($ipReadable) . '</strong> desbanido com sucesso!</div>';
					}
				}
			}
		}
		elseif($charAction === 'edit_character' && $targetChar)
		{
			$newVoc = max(0, (int)(isset($_POST['char_vocation']) ? $_POST['char_vocation'] : $targetChar['vocation']));
			if(!$canEditChar || ($isProtectedTarget && !$isSuperAdmin))
			{
				$notice = '<div class="alert alert-error">Você não possui permissão para editar atributos deste personagem.</div>';
			}
			elseif($newVoc === 24 && (int)$targetChar['group_id'] < AdminPanel::GROUP_GAMEMASTER)
			{
				$notice = '<div class="alert alert-error">A classe exclusiva <strong>The Others</strong> é restrita a personagens da Staff (GM, CM, GOD ou GOD Owner). Promova o personagem na Gestão de Staff antes de aplicá-la.</div>';
			}
			else
			{
				$newLevel = max(1, (int)(isset($_POST['char_level']) ? $_POST['char_level'] : $targetChar['level']));
				$newTown = max(1, (int)(isset($_POST['char_town']) ? $_POST['char_town'] : $targetChar['town_id']));
				$newPremdays = max(0, (int)(isset($_POST['char_premdays']) ? $_POST['char_premdays'] : $targetChar['premdays']));

				$stmt = $SQL->prepare('UPDATE players SET level = ?, vocation = ?, town_id = ? WHERE id = ?');
				$stmt->execute(array($newLevel, $newVoc, $newTown, $targetCharId));
				if($newVoc !== (int)$targetChar['vocation'])
				{
					AdminPanel::enqueueOnlineVocationSync($targetChar['name'], $newVoc, $account_logged->getName());
				}
				$stmtAcc = $SQL->prepare('UPDATE accounts SET premdays = ? WHERE id = ?');
				$stmtAcc->execute(array($newPremdays, (int)$targetChar['account_id']));

				AdminPanel::logAction($account_logged->getId(), 'EDIT_CHARACTER', 'Char ' . $targetChar['name'] . ' editado (Lvl ' . $newLevel . ', Voc ' . $newVoc . ', Town ' . $newTown . ', VIP ' . $newPremdays . 'd)', $targetCharId, true);
				$notice = '<div class="alert alert-success">Dados de <strong>' . htmlspecialchars($targetChar['name']) . '</strong> atualizados!</div>';
			}
		}
		elseif($charAction === 'edit_character_full_db' && $targetChar)
		{
			if(!$isSuperAdmin)
			{
				$notice = '<div class="alert alert-error">Acesso negado: apenas o perfil Super Admin (9999) pode editar todas as colunas da tabela players.</div>';
			}
			else
			{
				$rawStmt = $SQL->prepare('SELECT * FROM players WHERE id = ? LIMIT 1');
				$rawStmt->execute(array($targetCharId));
				$rawPlayer = $rawStmt->fetch(PDO::FETCH_ASSOC);
				if(!$rawPlayer)
				{
					$notice = '<div class="alert alert-error">Personagem não encontrado.</div>';
				}
				else
				{
					$res = AdminDbEditor::processUpdate($SQL, 'players', $targetCharId, $rawPlayer, $_POST, array(
						'logged_account_id' => (int)$account_logged->getId()
					));
					if($res['ok'])
					{
						if(!empty($res['changed']))
						{
							$updatedStmt = $SQL->prepare('SELECT id, name, account_id, group_id, vocation FROM players WHERE id = ? LIMIT 1');
							$updatedStmt->execute(array($targetCharId));
							$updatedPlayer = $updatedStmt->fetch(PDO::FETCH_ASSOC);
							if($updatedPlayer)
							{
								AdminPanel::syncAccountRole((int)$updatedPlayer['account_id'], false);
								if((int)$updatedPlayer['account_id'] !== (int)$rawPlayer['account_id'])
									AdminPanel::syncAccountRole((int)$rawPlayer['account_id'], false);
								if((int)$updatedPlayer['group_id'] !== (int)$rawPlayer['group_id'])
									AdminPanel::enqueueOnlineRoleSync($updatedPlayer['name'], (int)$updatedPlayer['group_id'], $account_logged->getName());
								if((int)$updatedPlayer['vocation'] !== (int)$rawPlayer['vocation'])
									AdminPanel::enqueueOnlineVocationSync($updatedPlayer['name'], (int)$updatedPlayer['vocation'], $account_logged->getName());
							}
							AdminPanel::logAction($account_logged->getId(), 'EDIT_CHARACTER_FULL_DB', 'Char ' . $rawPlayer['name'] . ' (ID ' . $targetCharId . '): ' . $res['log_summary'], $targetCharId, true);
							$notice = '<div class="alert alert-success">Tabela <code>players</code> atualizada para <strong>' . htmlspecialchars($rawPlayer['name']) . '</strong> (' . count($res['changed']) . ' coluna(s) alterada(s)).<br><small>' . htmlspecialchars($res['log_summary']) . '</small></div>';
						}
						else
						{
							$notice = '<div class="alert alert-success">Nenhuma coluna foi alterada.</div>';
						}
					}
					else
					{
						AdminPanel::logAction($account_logged->getId(), 'EDIT_CHARACTER_FULL_DB', 'Erro ao atualizar char ID ' . $targetCharId . ': ' . implode('; ', $res['errors']), $targetCharId, false);
						$notice = '<div class="alert alert-error"><ul><li>' . implode('</li><li>', array_map('htmlspecialchars', $res['errors'])) . '</li></ul></div>';
					}
				}
			}
		}
		elseif($charAction === 'delete_character' && $targetChar)
		{
			if(!$canDeleteChar)
			{
				$notice = '<div class="alert alert-error">Você não tem permissão para apagar personagens.</div>';
			}
			elseif($isProtectedTarget)
			{
				$notice = '<div class="alert alert-error">Personagens desta conta são protegidos e não podem ser apagados pelo painel.</div>';
			}
			else
			{
				try
				{
					$onStmt = $SQL->prepare('SELECT COUNT(*) FROM players_online WHERE player_id = ?');
					$onStmt->execute(array($targetCharId));
					if((int)$onStmt->fetchColumn() > 0)
					{
						$notice = '<div class="alert alert-error">O personagem <strong>' . htmlspecialchars($targetChar['name']) . '</strong> está online no momento. Dê kick antes de apagá-lo.</div>';
					}
					else
					{
						$SQL->beginTransaction();
						$SQL->prepare('UPDATE houses SET owner = 0 WHERE owner = ?')->execute(array($targetCharId));
						$SQL->prepare('UPDATE players SET marriage_status = 0, marriage_spouse = 0 WHERE marriage_spouse = ?')->execute(array($targetCharId));
						$SQL->prepare('DELETE FROM players_online WHERE player_id = ?')->execute(array($targetCharId));
						$SQL->prepare('DELETE FROM players WHERE id = ?')->execute(array($targetCharId));
						$SQL->commit();

						AdminPanel::logAction(
							$account_logged->getId(),
							'DELETE_CHARACTER',
							'Personagem apagado: ' . $targetChar['name'] . ' (ID ' . $targetCharId . ', Conta: ' . $targetChar['account_name'] . ')',
							$targetCharId,
							true
						);
						$notice = '<div class="alert alert-success">Personagem <strong>' . htmlspecialchars($targetChar['name']) . '</strong> foi apagado permanentemente.</div>';
						$manageCharId = 0;
					}
				}
				catch(PDOException $e)
				{
					if($SQL->inTransaction())
						$SQL->rollBack();
					AdminPanel::logAction($account_logged->getId(), 'DELETE_CHARACTER', 'Erro ao apagar char ID ' . $targetCharId . ': ' . $e->getMessage(), $targetCharId, false);
					$notice = '<div class="alert alert-error">Não foi possível apagar o personagem.</div>';
				}
			}
		}
		elseif($charAction === 'reset_super_promotion' && $targetChar)
		{
			if(!$canEditChar || ($isProtectedTarget && !$isSuperAdmin))
			{
				$notice = '<div class="alert alert-error">Você não possui permissão para resetar a Super Promoção deste personagem.</div>';
			}
			else
			{
				$curVocId = (int)$targetChar['vocation'];
				$baseVocId = isset($superBaseVocMap[$curVocId]) ? (int)$superBaseVocMap[$curVocId] : $curVocId;
				$curVocLabel = isset($vocations[$curVocId]) ? $vocations[$curVocId] : ('#' . $curVocId);
				$baseVocLabel = isset($vocations[$baseVocId]) ? $vocations[$baseVocId] : ('#' . $baseVocId);

				$onlineStmt = $SQL->prepare('SELECT 1 FROM players_online WHERE player_id = ? LIMIT 1');
				$onlineStmt->execute(array($targetCharId));
				$isCharOnline = (bool)$onlineStmt->fetch();

				if($isCharOnline)
				{
					adminEnsureControlPayloadColumn($SQL);
					$ctrlStmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES ('reset_super_promotion', ?, ?, 'pending')");
					$ctrlStmt->execute(array($targetChar['name'], $account_logged->getName()));

					AdminPanel::logAction(
						$account_logged->getId(),
						'RESET_SUPER_PROMOTION',
						'Reset ao vivo enfileirado para ' . $targetChar['name'] . ' (' . $curVocLabel . ' -> ' . $baseVocLabel . ')',
						$targetCharId,
						true
					);
					$notice = '<div class="alert alert-success">Reset da Super Promoção enfileirado para <strong>' . htmlspecialchars($targetChar['name']) . '</strong> (Online). Em até <strong>10 segundos</strong> a classe voltará para <strong>' . htmlspecialchars($baseVocLabel) . '</strong> e toda a jornada, abates, arena e itens da prova serão removidos ao vivo!</div>';
				}
				else
				{
					try
					{
						if(!$SQL->inTransaction())
							$SQL->beginTransaction();

						if($baseVocId !== $curVocId)
						{
							$updVoc = $SQL->prepare('UPDATE players SET vocation = ? WHERE id = ?');
							$updVoc->execute(array($baseVocId, $targetCharId));
						}

						$updArenaPos = $SQL->prepare('UPDATE players SET posx = 0, posy = 0, posz = 0 WHERE id = ? AND posx >= 28050 AND posy >= 28050 AND posz = 7');
						$updArenaPos->execute(array($targetCharId));

						$delStor = $SQL->prepare('DELETE FROM `player_storage` WHERE `player_id` = ? AND `key` BETWEEN 650000 AND 650019');
						$delStor->execute(array($targetCharId));

						if($SQL->inTransaction())
							$SQL->commit();

						AdminPanel::logAction(
							$account_logged->getId(),
							'RESET_SUPER_PROMOTION',
							'Reset via DB para ' . $targetChar['name'] . ' (' . $curVocLabel . ' -> ' . $baseVocLabel . ')',
							$targetCharId,
							true
						);
						$notice = '<div class="alert alert-success">Super Promoção e jornada de <strong>' . htmlspecialchars($targetChar['name']) . '</strong> resetadas com sucesso! Vocação: <strong>' . htmlspecialchars($curVocLabel) . ' &rarr; ' . htmlspecialchars($baseVocLabel) . '</strong>, storages limpos e eventuais Cristais/Selos serão removidos ao entrar no jogo.</div>';
					}
					catch(PDOException $e)
					{
						if($SQL->inTransaction())
							$SQL->rollBack();
						AdminPanel::logAction($account_logged->getId(), 'RESET_SUPER_PROMOTION', 'Erro ao resetar char ID ' . $targetCharId . ': ' . $e->getMessage(), $targetCharId, false);
						$notice = '<div class="alert alert-error">Erro ao resetar Super Promoção no banco de dados.</div>';
					}
				}
			}
		}
	}

	$redirectUrl = '?subtopic=adminpanel&admin_module=character_management';
	if($manageCharId > 0)
		$redirectUrl .= '&manage_char=' . (int)$manageCharId;
	elseif(isset($_GET['search']) && trim((string)$_GET['search']) !== '')
		$redirectUrl .= '&search=' . urlencode(trim((string)$_GET['search']));
	AdminPanel::redirectWithFlash($redirectUrl, $notice);
}

$main_content .= '<div class="admin-container">
	<div class="admin-header">
		<h1>Gerenciar Personagens</h1>
		<p class="subtitle">' . ($isSuperAdmin ? 'Modo Owner (9999): Acesso completo a todas as colunas do banco de dados, cargos (1..7), moderação, Coins e envio de itens' : ($canManageCoins ? 'Modo Administrador (100): Moderação completa, edição de atributos/VIP, Premium Coins, envio de itens e banimento por IP' : 'Modo Moderador (50): Consulta, Kick, Banimento de Conta, Templo e Remover Skull em jogadores normais')) . '</p>
	</div>
	<div class="admin-content">' . $notice;

// Se um personagem específico foi selecionado para gerenciamento
if($manageCharId > 0)
{
	$stmt = $SQL->prepare('SELECT p.*, a.name AS account_name, a.page_access AS account_access, a.premium_points, a.premdays,
		EXISTS(SELECT 1 FROM players_online po WHERE po.player_id = p.id) AS online_status,
		EXISTS(SELECT 1 FROM account_bans b WHERE b.account_id = p.account_id AND (b.expires_at = 0 OR b.expires_at > UNIX_TIMESTAMP())) AS is_banned
		FROM players p JOIN accounts a ON a.id = p.account_id WHERE p.id = ? LIMIT 1');
	$stmt->execute(array($manageCharId));
	$char = $stmt->fetch();

	if($char)
	{
		$charIpReadable = ((int)$char['lastip'] !== 0) ? long2ip((int)$char['lastip']) : 'Não registrado';
		$ipBanned = false;
		if((int)$char['lastip'] !== 0)
		{
			$ipCheck = $SQL->prepare('SELECT 1 FROM ip_bans WHERE ip = ? AND (expires_at = 0 OR expires_at > UNIX_TIMESTAMP()) LIMIT 1');
			$ipCheck->execute(array(sprintf('%u', (int)$char['lastip'])));
			$ipBanned = (bool)$ipCheck->fetch();
		}
		$vocName = isset($vocations[(int)$char['vocation']]) ? $vocations[(int)$char['vocation']] : 'Vocação #' . (int)$char['vocation'];

		$main_content .= '<div style="margin-bottom:12px;display:flex;flex-wrap:wrap;gap:8px;align-items:center;justify-content:space-between;">
			<a href="?subtopic=adminpanel&amp;admin_module=character_management" class="btn btn-secondary">&laquo; Voltar para lista de personagens</a>
			<a href="?subtopic=adminpanel&amp;admin_module=accounts&amp;account_action=edit&amp;account_id=' . (int)$char['account_id'] . '" class="btn btn-secondary">Abrir Conta: ' . htmlspecialchars($char['account_name']) . '</a>
		</div>';

		$charRoleLabel = AdminPanel::getCharacterGroupName((int)$char['group_id']);
		$main_content .= '<div class="table-section" style="padding:12px;background:#fdf9f1;border:1px solid #d4c0a1;border-radius:6px;">
			<h2 style="margin:0 0 6px;">' . htmlspecialchars($char['name']) . ' <small style="font-weight:normal;color:#6b543b;">(' . htmlspecialchars($charRoleLabel) . ' &bull; ' . htmlspecialchars($vocName) . ' &bull; Level ' . (int)$char['level'] . ' &bull; ID #' . (int)$char['id'] . ')</small></h2>
			<div class="admin-summary-grid">
				<div class="admin-summary-card"><span class="label">Conta &amp; Cargo</span><span class="value">' . htmlspecialchars($char['account_name']) . ' &bull; ' . htmlspecialchars($charRoleLabel) . ' (#' . (int)$char['group_id'] . ')</span></div>
				<div class="admin-summary-card"><span class="label">Status</span><span class="value">' . ($char['online_status'] ? '<span class="status-success">Online</span>' : '<span class="status-error">Offline</span>') . ($char['is_banned'] ? ' <span class="status-error">(Banida)</span>' : '') . '</span></div>
				<div class="admin-summary-card"><span class="label">Saldo no Banco</span><span class="value">' . number_format((float)$char['balance'], 0, ',', '.') . ' gp</span></div>
				<div class="admin-summary-card"><span class="label">Coins &amp; VIP</span><span class="value">' . (int)$char['premium_points'] . ' pts &bull; ' . (int)$char['premdays'] . 'd VIP</span></div>
				<div class="admin-summary-card"><span class="label">Último IP</span><span class="value"><code>' . htmlspecialchars($charIpReadable) . '</code>' . ($ipBanned ? ' <span class="status-error">(Banido)</span>' : '') . '</span></div>
			</div>
		</div>';

		$charIsOwner = AdminPanel::isOwnerAccount((int)$char['account_id'], (string)$char['account_name']) || (int)$char['account_access'] >= AdminPanel::PERM_OWNER || (int)$char['group_id'] === AdminPanel::GROUP_GOD_OWNER;
		$charSameAcc = ((int)$char['account_id'] === (int)$account_logged->getId());
		$charProtected = !$isSuperAdmin && (
			$charIsOwner ||
			(!$charSameAcc && (int)$char['account_access'] >= $actorPermLevel) ||
			($actorPermLevel < AdminPanel::PERM_ADMIN && (int)$char['group_id'] >= AdminPanel::GROUP_GAMEMASTER) ||
			(!$charSameAcc && (int)$char['group_id'] >= AdminPanel::GROUP_GOD)
		);

		$canShowEditTab = ($isSuperAdmin || ($canEditChar && !$charProtected));
		$defaultTab = $canShowEditTab ? 'edit' : 'moderation';
		$allowedTabs = array('moderation');
		if($canShowEditTab) $allowedTabs[] = 'edit';
		if($canManageCoins || $canManageEvents || $canSendItems) $allowedTabs[] = 'rewards';
		$activeTab = (isset($_GET['tab']) && in_array($_GET['tab'], $allowedTabs, true)) ? $_GET['tab'] : $defaultTab;

		$main_content .= '<div class="admin-subtabs" id="charManageTabs">';
		if($canShowEditTab)
			$main_content .= '<button type="button" class="admin-subtab-btn' . ($activeTab === 'edit' ? ' is-active' : '') . '" data-tab="edit">' . ($isSuperAdmin ? 'Editar Personagem (Todas as Colunas)' : 'Editar Personagem') . '</button>';
		if($canManageCoins || $canManageEvents || $canSendItems)
			$main_content .= '<button type="button" class="admin-subtab-btn' . ($activeTab === 'rewards' ? ' is-active' : '') . '" data-tab="rewards">Eventos, Coins &amp; Itens</button>';
		$main_content .= '<button type="button" class="admin-subtab-btn' . ($activeTab === 'moderation' ? ' is-active' : '') . '" data-tab="moderation">Moderação &amp; Segurança</button>';
		if($admin_panel->canAccessModule('player_inventory'))
			$main_content .= '<a class="admin-subtab-btn" style="text-decoration:none;" href="?subtopic=adminpanel&amp;admin_module=player_inventory&amp;player_id=' . (int)$char['id'] . '">Inventário &amp; Bag (Editar/Apagar)</a>';
		$main_content .= '</div>';

		// ==================== ABA 1: EDITAR PERSONAGEM ====================
		$main_content .= '<div class="admin-subtab-panel' . ($activeTab === 'edit' ? ' is-active' : '') . '" data-tab-panel="edit">';
		if($isSuperAdmin)
		{
			$rawCharStmt = $SQL->prepare('SELECT * FROM players WHERE id = ? LIMIT 1');
			$rawCharStmt->execute(array((int)$char['id']));
			$rawPlayer = $rawCharStmt->fetch(PDO::FETCH_ASSOC);
			if($rawPlayer)
			{
				$playerCols = AdminDbEditor::getTableColumns($SQL, 'players');
				$onlineWarning = $char['online_status']
					? '<div class="alert alert-error" style="margin:8px 0;"><strong>Atenção:</strong> Este personagem está <strong>ONLINE</strong> agora. Alterações diretas no banco podem ser sobrescritas quando o servidor salvar/deslogar. Use <strong>Kickar Jogador</strong> na aba Moderação antes de editar atributos críticos.</div>'
					: '';
				$main_content .= AdminDbEditor::renderEditorHtml(
					'players',
					$rawPlayer,
					$playerCols,
					AdminDbEditor::getPlayerGroups(),
					$csrfToken,
					array('char_action' => 'edit_character_full_db', 'target_char_id' => (int)$char['id']),
					array(
						'title' => 'Editor Completo do Personagem: ' . $char['name'],
						'subtitle' => 'Todas as colunas da tabela players disponíveis para edição direta.',
						'warning_html' => $onlineWarning,
						'select_options' => array(
							'vocation' => $vocations,
							'sex' => array(0 => 'Feminino', 1 => 'Masculino'),
							'group_id' => AdminPanel::getCharacterGroups()
						)
					)
				);
			}
		}
		elseif($canEditChar)
		{
			$main_content .= '<div class="table-section">
				<h3>Editar Personagem &amp; VIP</h3>
				<form method="post" class="staff-form">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
					<input type="hidden" name="char_action" value="edit_character">
					<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
					<label>Level: <input type="number" name="char_level" class="form-control-small" min="1" value="' . (int)$char['level'] . '" style="width:80px;"></label>
					<label>Vocação: <select name="char_vocation" class="form-control-small">';
			foreach($vocations as $vId => $vLabel)
			{
				$sel = ((int)$char['vocation'] === $vId) ? ' selected' : '';
				$main_content .= '<option value="' . $vId . '"' . $sel . '>' . htmlspecialchars($vLabel) . '</option>';
			}
			$main_content .= '</select></label>
					<label>Town ID: <input type="number" name="char_town" class="form-control-small" min="1" value="' . (int)$char['town_id'] . '" style="width:70px;"></label>
					<label>Dias VIP: <input type="number" name="char_premdays" class="form-control-small" min="0" value="' . (int)$char['premdays'] . '" style="width:80px;"></label>
					<button type="submit" class="btn btn-primary">Salvar Alterações</button>
				</form>
			</div>';
			$main_content .= '<div class="dbe-info-banner"><strong>Nota:</strong> O Editor Completo de todas as colunas do banco de dados é exclusivo para o perfil <strong>Owner (9999)</strong>. Seu nível atual de acesso é <strong>' . (int)$admin_panel->getPermissionLevel() . '</strong>.</div>';
		}
		else
		{
			$main_content .= '<div class="dbe-info-banner">Seu nível de acesso não permite editar atributos deste personagem.</div>';
		}

		if($canShowEditTab)
		{
			$spStorages = array(650000 => -1, 650001 => 0, 650002 => -1, 650014 => -1, 650016 => -1);
			try
			{
				$spStmt = $SQL->prepare('SELECT `key`, `value` FROM `player_storage` WHERE `player_id` = ? AND `key` IN (650000, 650001, 650002, 650014, 650016)');
				$spStmt->execute(array((int)$char['id']));
				foreach($spStmt->fetchAll(PDO::FETCH_ASSOC) as $stRow)
				{
					$spStorages[(int)$stRow['key']] = (int)$stRow['value'];
				}
			}
			catch(PDOException $e) {}

			$spCurVoc = (int)$char['vocation'];
			$spTargetBase = isset($superBaseVocMap[$spCurVoc]) ? (int)$superBaseVocMap[$spCurVoc] : $spCurVoc;
			$spTargetBaseName = isset($vocations[$spTargetBase]) ? $vocations[$spTargetBase] : ('Vocação #' . $spTargetBase);
			$spStage = $spStorages[650000];
			$spKills = max(0, $spStorages[650001]);
			$spSentinel = ($spStorages[650002] === 1);
			$spInArena = ($spStorages[650014] === 1);
			$spFailed = ($spStorages[650016] === 1);

			if(isset($superBaseVocMap[$spCurVoc]) || $spStage === 3)
				$spStageLabel = 'Super Promovido (' . htmlspecialchars($vocName) . ')';
			elseif($spSentinel || $spStage === 2)
				$spStageLabel = 'Guardião derrotado (Selo da Ascensão obtido)';
			elseif($spStage === 1)
				$spStageLabel = 'Prova dos Ecos em andamento (' . $spKills . '/20 abates' . ($spInArena ? ' &bull; Em arena' : ($spFailed ? ' &bull; Derrota registrada' : '')) . ')';
			else
				$spStageLabel = 'Jornada não iniciada';

			$main_content .= '<div class="table-section" style="margin-top:14px;border:1px solid #d4a46a;background:#fdf7ea;padding:12px;border-radius:6px;">
				<h3 style="margin-top:0;color:#6e3a0e;">Super Promoção &mdash; Resetar para Classe Base</h3>
				<p style="font-size:12px;margin:4px 0 8px;">Remove todo o progresso da <b>Provação da Ascensão</b> (storages <code>650000..650019</code>, abates, selo, cristal, buffs/afinidades e eventual arena ativa) e retorna o personagem para sua classe promovida base (<b>' . htmlspecialchars($spTargetBaseName) . '</b>), permitindo refazer a missão do zero.</p>
				<div style="display:flex;flex-wrap:wrap;gap:12px;font-size:12px;margin-bottom:10px;background:#fff;border:1px solid #e2d3ba;padding:8px 10px;border-radius:4px;">
					<span><strong>Vocação atual:</strong> ' . htmlspecialchars($vocName) . ' (#' . $spCurVoc . ')</span>
					<span><strong>Destino do reset:</strong> ' . htmlspecialchars($spTargetBaseName) . ' (#' . $spTargetBase . ')</span>
					<span><strong>Status da jornada:</strong> ' . $spStageLabel . '</span>
				</div>
				<form method="post" style="margin:0;">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
					<input type="hidden" name="char_action" value="reset_super_promotion">
					<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
					<button type="submit" class="btn btn-danger" onclick="return confirm(\'Resetar a Super Promoção e todo o progresso da missão de ' . htmlspecialchars(addslashes($char['name'])) . ' para ' . htmlspecialchars(addslashes($spTargetBaseName)) . '?\')">Resetar Super Promoção para Classe Base</button>
					<small style="margin-left:8px;color:#5f4d41;">' . ($char['online_status'] ? 'Personagem online: será aplicado ao vivo em até 10s.' : 'Personagem offline: aplicado imediatamente no banco (itens da quest limpos no próximo login).') . '</small>
				</form>
			</div>';
		}

		$main_content .= '</div>';

		// ==================== ABA 2: EVENTOS, COINS & ITENS ====================
		$main_content .= '<div class="admin-subtab-panel' . ($activeTab === 'rewards' ? ' is-active' : '') . '" data-tab-panel="rewards">';
		if($canManageCoins)
		{
			$main_content .= '<div class="table-section">
				<h3>Premium Coins (Saldo atual: ' . (int)$char['premium_points'] . ')</h3>
				<form method="post" class="staff-form">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
					<input type="hidden" name="char_action" value="manage_coins">
					<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
					<select name="coin_op" class="form-control-small">
						<option value="add">Adicionar (+)</option>
						<option value="remove">Remover (-)</option>
						<option value="set">Definir saldo exato (=)</option>
					</select>
					<input type="number" name="coin_amount" class="form-control-small" min="1" value="10" required style="width:110px;">
					<button type="submit" class="btn btn-primary">Aplicar Coins</button>
				</form>
			</div>';
		}

		if($canManageEvents)
		{
			$onlineHint = $char['online_status']
				? '<span class="status-success">Personagem ONLINE &mdash; o evento será entregue em até 10 segundos.</span>'
				: '<span class="status-error">Personagem OFFLINE &mdash; eventos em tempo real exigem que o jogador esteja online no momento do processamento (polling de 10s).</span>';

			$main_content .= '<div class="table-section" style="border:1px solid #c9b28d;background:#fdf9f1;padding:12px;border-radius:6px;">
				<h3 style="margin-top:0;">Disparar Eventos para ' . htmlspecialchars($char['name']) . '</h3>
				<p style="font-size:11px;margin:0 0 10px;">' . $onlineHint . '</p>
				<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(280px,1fr));gap:10px;">

					<div style="background:#fff;border:1px solid #e2d3ba;border-radius:4px;padding:10px;">
						<strong style="display:block;margin-bottom:6px;color:#5a2d0c;">Loteria Online (Anti-AFK)</strong>
						<form method="post" style="display:flex;flex-direction:column;gap:6px;margin:0;">
							<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
							<input type="hidden" name="char_action" value="trigger_player_event">
							<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
							<input type="hidden" name="player_event_type" value="lottery">
							<select name="lottery_prize" class="form-control-small">
								<option value="random">Prêmio Aleatório (Mystery Box ou Token)</option>
								<option value="mystery_box">1x Mystery Box (9074)</option>
								<option value="token">1x Golden Raid Token (21399)</option>
							</select>
							<label style="font-size:11px;display:inline-flex;align-items:center;gap:4px;"><input type="checkbox" name="lottery_broadcast" value="1"> Anunciar no broadcast global</label>
							<button type="submit" class="btn btn-primary" style="align-self:flex-start;">Disparar Loteria</button>
						</form>
					</div>

					<div style="background:#fff;border:1px solid #e2d3ba;border-radius:4px;padding:10px;">
						<strong style="display:block;margin-bottom:6px;color:#5a2d0c;">Bônus de Subir de Nível (Anti-AFK)</strong>
						<form method="post" style="display:flex;flex-direction:column;gap:6px;margin:0;">
							<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
							<input type="hidden" name="char_action" value="trigger_player_event">
							<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
							<input type="hidden" name="player_event_type" value="level_milestone">
							<select name="milestone_level" class="form-control-small">
								<option value="8">Nível 8 &mdash; 1.000 gold no banco</option>
								<option value="40">Nível 40 &mdash; 5.000 gold no banco</option>
								<option value="50">Nível 50 &mdash; 5.000 gold no banco</option>
								<option value="75">Nível 75 &mdash; 7.500 gold no banco</option>
								<option value="100">Nível 100 &mdash; 20.000 gold no banco</option>
								<option value="150">Nível 150 &mdash; 1x Blessed Wooden Stake</option>
								<option value="200">Nível 200 &mdash; 1x Boots of Haste</option>
							</select>
							<label style="font-size:11px;display:inline-flex;align-items:center;gap:4px;"><input type="checkbox" name="milestone_force" value="1" checked> Forçar mesmo se já resgatou antes</label>
							<button type="submit" class="btn btn-primary" style="align-self:flex-start;">Disparar Bônus de Nível</button>
						</form>
					</div>

					<div style="background:#fff;border:1px solid #e2d3ba;border-radius:4px;padding:10px;">
						<strong style="display:block;margin-bottom:6px;color:#5a2d0c;">Prêmio Personalizado (Anti-AFK)</strong>
						<form method="post" style="display:flex;flex-direction:column;gap:6px;margin:0;">
							<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
							<input type="hidden" name="char_action" value="trigger_player_event">
							<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
							<input type="hidden" name="player_event_type" value="custom_reward_afk">
							<input type="text" name="custom_title" class="form-control-small" maxlength="60" placeholder="Título (ex: Premio Evento)" value="Premio Especial">
							<div style="display:flex;gap:6px;flex-wrap:wrap;">
								<input type="number" name="custom_gold" class="form-control-small" min="0" value="0" placeholder="Gold banco" style="width:100px;" title="Gold no banco">
								<input type="number" name="custom_item_id" class="form-control-small" min="0" value="0" placeholder="ID Item" style="width:85px;" title="ID do Item (0 = nenhum)">
								<input type="number" name="custom_item_count" class="form-control-small" min="1" value="1" placeholder="Qtd" style="width:60px;" title="Quantidade">
							</div>
							<button type="submit" class="btn btn-success" style="align-self:flex-start;">Enviar Prêmio com Anti-AFK</button>
						</form>
					</div>

					<div style="background:#fff;border:1px solid #e2d3ba;border-radius:4px;padding:10px;">
						<strong style="display:block;margin-bottom:6px;color:#5a2d0c;">Daily Reward</strong>
						<div style="display:flex;flex-direction:column;gap:6px;">
							<form method="post" style="margin:0;">
								<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
								<input type="hidden" name="char_action" value="trigger_player_event">
								<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
								<input type="hidden" name="player_event_type" value="daily_open">
								<input type="hidden" name="daily_reset" value="0">
								<button type="submit" class="btn btn-secondary">Abrir Janela Daily Reward</button>
							</form>
							<form method="post" style="margin:0;">
								<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
								<input type="hidden" name="char_action" value="trigger_player_event">
								<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
								<input type="hidden" name="player_event_type" value="daily_open">
								<input type="hidden" name="daily_reset" value="1">
								<button type="submit" class="btn btn-primary">Liberar Daily de Hoje + Abrir</button>
							</form>
						</div>
					</div>

					<div style="background:#fff;border:1px solid #e2d3ba;border-radius:4px;padding:10px;">
						<strong style="display:block;margin-bottom:6px;color:#5a2d0c;">Conceder Boost Temporário</strong>
						<form method="post" style="display:flex;flex-direction:column;gap:6px;margin:0;">
							<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
							<input type="hidden" name="char_action" value="trigger_player_event">
							<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
							<select name="player_event_type" class="form-control-small">
								<option value="xp_boost">XP Boost Temporário</option>
								<option value="skill_boost">Skill / ML Boost Temporário</option>
							</select>
							<div style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;">
								<label style="font-size:11px;">+ %: <input type="number" name="boost_percent" class="form-control-small" min="5" max="500" value="30" style="width:65px;"></label>
								<label style="font-size:11px;">Min: <input type="number" name="boost_minutes" class="form-control-small" min="1" max="1440" value="60" style="width:70px;"></label>
							</div>
							<button type="submit" class="btn btn-primary" style="align-self:flex-start;">Aplicar Boost</button>
						</form>
					</div>

				</div>
			</div>';
		}

		if($canSendItems)
		{
			$main_content .= '<div class="table-section">
				<h3>Enviar Itens para o Inbox / Depot (Igual à Loja)</h3>
				<p style="font-size:11px;color:#5f4d41;margin-bottom:8px;">Selecione um ou mais itens pelo ID e quantidade. O jogador receberá no Inbox/Depot em até 30 segundos (ou ao logar).</p>
				<form method="post" id="adminSendItemsForm">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
					<input type="hidden" name="char_action" value="send_items">
					<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
					<div id="adminItemRows" style="display:flex;flex-direction:column;gap:6px;margin-bottom:10px;">
						<div class="admin-item-row" style="display:flex;flex-wrap:wrap;gap:6px;align-items:center;">
							<input type="number" name="item_id[]" class="form-control-small" min="100" placeholder="ID do Item (ex: 2160)" required style="width:160px;">
							<input type="number" name="item_count[]" class="form-control-small" min="1" value="1" placeholder="Qtd" required style="width:90px;">
							<input type="text" name="item_name[]" class="form-control-small" placeholder="Nome/descrição opcional" style="width:220px;">
							<button type="button" class="btn btn-danger admin-remove-item-row" style="display:none;">Remover</button>
						</div>
					</div>
					<div style="display:flex;gap:8px;flex-wrap:wrap;">
						<button type="button" id="adminAddItemRow" class="btn btn-secondary">+ Adicionar outro item</button>
						<button type="submit" class="btn btn-success">Enviar Item(ns) ao Personagem</button>
						<a href="?subtopic=adminpanel&amp;admin_module=item_search" target="_blank" class="btn btn-secondary">Consultar IDs de Itens</a>
					</div>
				</form>
			</div>';
		}

		$main_content .= '</div>';

		// ==================== ABA 3: MODERAÇÃO & SEGURANÇA ====================
		$main_content .= '<div class="admin-subtab-panel' . ($activeTab === 'moderation' ? ' is-active' : '') . '" data-tab-panel="moderation">';
		if($charProtected)
		{
			$main_content .= '<div class="alert alert-info">Este personagem pertence a uma conta/cargo de nível igual ou superior ao seu e está protegido contra ações de moderação.</div>';
		}
		$main_content .= '<div class="table-section">
			<h3>Ações de Moderação</h3>
			<div style="display:flex;flex-wrap:wrap;gap:8px;margin-bottom:12px;">';

		if($canKick && !$charProtected)
		{
			$main_content .= '<form method="post" style="margin:0;">
				<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
				<input type="hidden" name="char_action" value="kick_player">
				<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
				<button type="submit" class="btn btn-danger">Kickar Jogador (Online)</button>
			</form>';
		}
		if($canTeleport && !$charProtected)
		{
			$main_content .= '<form method="post" style="margin:0;">
				<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
				<input type="hidden" name="char_action" value="teleport_temple">
				<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
				<button type="submit" class="btn btn-secondary">Teleportar ao Templo</button>
			</form>';
		}
		if($canClearSkull && !$charProtected)
		{
			$main_content .= '<form method="post" style="margin:0;">
				<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
				<input type="hidden" name="char_action" value="clear_skull">
				<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
				<button type="submit" class="btn btn-secondary">Remover Skull</button>
			</form>';
		}
		$main_content .= '</div>';

		if($canBanAccount && !$charProtected && !$charSameAcc && !$charIsOwner)
		{
			if($char['is_banned'])
			{
				$main_content .= '<form method="post" style="margin:0;">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
					<input type="hidden" name="char_action" value="unban_account">
					<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
					<button type="submit" class="btn btn-success">Desbanir Conta (' . htmlspecialchars($char['account_name']) . ')</button>
				</form>';
			}
			else
			{
				$main_content .= '<form method="post" class="staff-form" style="margin-top:6px;">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
					<input type="hidden" name="char_action" value="ban_account">
					<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
					<input type="text" name="ban_reason" class="form-control-small" placeholder="Motivo do banimento..." required>
					<input type="number" name="ban_days" class="form-control-small" min="0" value="7" title="0 = permanente" style="width:95px;">
					<small>(dias, 0 = perm.)</small>
					<button type="submit" class="btn btn-danger">Banir Conta</button>
				</form>';
			}
		}
		$main_content .= '</div>';

		if($canBanIp && !$charProtected && !$charIsOwner)
		{
			$main_content .= '<div class="table-section">
				<h3>Banimento por IP (Último IP: ' . htmlspecialchars($charIpReadable) . ')</h3>
				<div style="display:flex;flex-wrap:wrap;gap:10px;align-items:center;">
					<form method="post" class="staff-form" style="margin:0;">
						<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
						<input type="hidden" name="char_action" value="ban_ip">
						<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
						<input type="text" name="ip_address" class="form-control-small" value="' . htmlspecialchars($charIpReadable !== 'Não registrado' ? $charIpReadable : '') . '" placeholder="IPv4 (ex: 127.0.0.1)" required style="width:140px;">
						<input type="text" name="ip_ban_reason" class="form-control-small" placeholder="Motivo do IP ban..." required>
						<input type="number" name="ip_ban_days" class="form-control-small" min="0" value="30" style="width:85px;">
						<button type="submit" class="btn btn-danger">Banir IP</button>
					</form>';
			if($ipBanned && $charIpReadable !== 'Não registrado')
			{
				$main_content .= '<form method="post" style="margin:0;">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
					<input type="hidden" name="char_action" value="unban_ip">
					<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
					<input type="hidden" name="ip_address" value="' . htmlspecialchars($charIpReadable) . '">
					<button type="submit" class="btn btn-success">Desbanir IP ' . htmlspecialchars($charIpReadable) . '</button>
				</form>';
			}
			$main_content .= '</div></div>';
		}

		if($canDeleteChar && !$charProtected && !$charIsOwner)
		{
			$main_content .= '<div class="table-section" style="border:1px solid #e57373;background:#fff6f5;padding:12px;border-radius:6px;margin-top:14px;">
				<h3 style="color:#c0392b;margin-top:0;">Zona de Perigo &mdash; Apagar Personagem</h3>
				<p style="font-size:12px;margin:6px 0 10px;">Esta ação remove permanentemente o personagem <strong>' . htmlspecialchars($char['name']) . '</strong>, seus itens, depósito, skills e posses (casas serão liberadas).</p>
				<form method="post" style="margin:0;">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
					<input type="hidden" name="char_action" value="delete_character">
					<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
					<button type="submit" class="btn btn-danger" onclick="return confirm(\'ATENÇÃO: Isso apagará permanentemente o personagem ' . htmlspecialchars(addslashes($char['name'])) . '. Deseja continuar?\')">Apagar Personagem Permanentemente</button>
				</form>
			</div>';
		}
		$main_content .= '</div>';

		$main_content .= '<script>
		(function(){
			var bar = document.getElementById("charManageTabs");
			if(!bar) return;
			bar.addEventListener("click", function(e){
				var btn = e.target.closest(".admin-subtab-btn");
				if(!btn) return;
				var tab = btn.getAttribute("data-tab");
				bar.querySelectorAll(".admin-subtab-btn").forEach(function(b){ b.classList.toggle("is-active", b === btn); });
				document.querySelectorAll(".admin-subtab-panel").forEach(function(p){
					p.classList.toggle("is-active", p.getAttribute("data-tab-panel") === tab);
				});
			});
		})();
		</script>';
	}
	else
	{
		$main_content .= '<div class="alert alert-error">Personagem não encontrado.</div>';
	}
}
else
{
	// Lista de personagens
	$search = isset($_GET['filter_character_name']) ? trim((string)$_GET['filter_character_name']) : '';
	$filterOnline = isset($_GET['only_online']) && $_GET['only_online'] === '1';
	$page = isset($_GET['page']) && is_numeric($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
	$per_page = 20;
	$offset = ($page - 1) * $per_page;
	$search_safe = $SQL->quote('%' . $search . '%');

	try
	{
		$conditions = array();
		if($search !== '')
			$conditions[] = 'p.name LIKE ' . $search_safe;
		if($filterOnline)
			$conditions[] = 'EXISTS(SELECT 1 FROM players_online po WHERE po.player_id = p.id)';
		$where = !empty($conditions) ? (' WHERE ' . implode(' AND ', $conditions)) : '';

		$total_row = $SQL->query('SELECT COUNT(*) AS total FROM players p' . $where)->fetch();
		$total = $total_row ? (int)$total_row['total'] : 0;
		$total_pages = max(1, (int)ceil($total / $per_page));

		$characters = $SQL->query(
			'SELECT p.id, p.name, p.group_id, p.level, p.vocation, p.town_id, p.lastlogin, p.lastip, p.account_id, a.name AS account_name, a.type AS account_type, a.page_access AS account_access, a.premium_points,
			 EXISTS(SELECT 1 FROM players_online po WHERE po.player_id = p.id) AS online_status,
			 EXISTS(SELECT 1 FROM account_bans b WHERE b.account_id = a.id AND (b.expires_at = 0 OR b.expires_at > UNIX_TIMESTAMP())) AS is_banned
			 FROM players p
			 JOIN accounts a ON a.id = p.account_id' . $where . '
			 ORDER BY online_status DESC, p.level DESC, p.name ASC
			 LIMIT ' . (int)$offset . ', ' . (int)$per_page
		)->fetchAll();

		$total_accounts = $SQL->query('SELECT COUNT(*) AS total FROM accounts')->fetch();
		$online_count = $SQL->query('SELECT COUNT(*) AS total FROM players_online')->fetch();
	}
	catch(PDOException $e)
	{
		$characters = array();
		$total = 0;
		$total_pages = 1;
		$total_accounts = array('total' => 0);
		$online_count = array('total' => 0);
		$error = 'Erro ao carregar personagens: ' . $e->getMessage();
	}

	$main_content .= '<div class="table-section">
		<form method="GET" class="filter-form">
			<input type="hidden" name="subtopic" value="adminpanel">
			<input type="hidden" name="admin_module" value="character_management">
			<div class="search-box" style="display:flex;flex-wrap:wrap;gap:8px;align-items:center;">
				<input type="text" name="filter_character_name" value="' . htmlspecialchars($search) . '" placeholder="Buscar personagem..." class="form-control" style="max-width:260px;">
				<label style="display:inline-flex;align-items:center;gap:4px;font-size:12px;"><input type="checkbox" name="only_online" value="1"' . ($filterOnline ? ' checked' : '') . '> Somente Online (' . (int)$online_count['total'] . ')</label>
				<button type="submit" class="btn btn-primary">Buscar</button>
				<a href="?subtopic=adminpanel&amp;admin_module=character_management" class="btn btn-secondary">Limpar</a>
			</div>
		</form>
		<div class="admin-table-wrap" style="margin-top:12px;">
			<table class="admin-table">
				<thead><tr><th>Personagem</th><th>Conta / Coins</th><th>Nível &amp; Vocação</th><th>Último IP</th><th>Status</th><th>Ações</th></tr></thead>
				<tbody>';

	if(isset($error))
		$main_content .= '<tr><td colspan="6" class="alert alert-error">' . htmlspecialchars($error) . '</td></tr>';
	elseif(!empty($characters))
	{
		foreach($characters as $character)
		{
			$status = $character['online_status'] ? '<span class="status-success">Online</span>' : '<span class="status-error">Offline</span>';
			if($character['is_banned'])
				$status .= ' <span class="status-error">(Banido)</span>';
			$vocation = isset($vocations[(int)$character['vocation']]) ? $vocations[(int)$character['vocation']] : (string)$character['vocation'];
			$ipStr = ((int)$character['lastip'] !== 0) ? long2ip((int)$character['lastip']) : '-';

			$charGroup = (int)$character['group_id'];
			$charGroupBadge = $charGroup > 1 ? (' <span class="status-success" style="font-size:11px;">[' . htmlspecialchars(AdminPanel::getCharacterGroupName($charGroup)) . ']</span>') : '';
			$main_content .= '<tr>
				<td><strong>' . htmlspecialchars($character['name']) . '</strong>' . $charGroupBadge . '</td>
				<td>' . htmlspecialchars($character['account_name']) . '<br><small>Coins: <strong>' . (int)$character['premium_points'] . '</strong></small></td>
				<td>Lvl ' . (int)$character['level'] . '<br><small>' . htmlspecialchars($vocation) . '</small></td>
				<td><code>' . htmlspecialchars($ipStr) . '</code></td>
				<td>' . $status . '</td>
				<td style="white-space:nowrap;">
					<a class="btn btn-primary" style="padding:4px 9px;font-size:11px;text-decoration:none;" href="?subtopic=adminpanel&amp;admin_module=character_management&amp;manage_char=' . (int)$character['id'] . '">Gerenciar</a>';

			$rowIsOwner = AdminPanel::isOwnerAccount((int)$character['account_id'], (string)$character['account_name']) || (int)$character['account_access'] >= AdminPanel::PERM_OWNER || $charGroup === AdminPanel::GROUP_GOD_OWNER;
			$rowSameAcc = ((int)$character['account_id'] === (int)$account_logged->getId());
			$rowProtected = !$isSuperAdmin && (
				$rowIsOwner ||
				(!$rowSameAcc && (int)$character['account_access'] >= $actorPermLevel) ||
				($actorPermLevel < AdminPanel::PERM_ADMIN && $charGroup >= AdminPanel::GROUP_GAMEMASTER) ||
				(!$rowSameAcc && $charGroup >= AdminPanel::GROUP_GOD)
			);

			if($character['online_status'] && $canKick && !$rowProtected)
			{
				$main_content .= ' <form method="post" style="display:inline;margin:0;">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
					<input type="hidden" name="char_action" value="kick_player">
					<input type="hidden" name="target_char_id" value="' . (int)$character['id'] . '">
					<button type="submit" class="btn btn-danger" style="padding:4px 8px;font-size:11px;">Kick</button>
				</form>';
			}
			if($canDeleteChar && !$rowProtected && !$rowIsOwner)
			{
				$main_content .= ' <form method="post" style="display:inline;margin:0;">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
					<input type="hidden" name="char_action" value="delete_character">
					<input type="hidden" name="target_char_id" value="' . (int)$character['id'] . '">
					<button type="submit" class="btn btn-danger" style="padding:4px 8px;font-size:11px;" onclick="return confirm(\'ATENÇÃO: Isso apagará permanentemente o personagem ' . htmlspecialchars(addslashes($character['name'])) . '. Deseja continuar?\')">Excluir</button>
				</form>';
			}
			$main_content .= '</td></tr>';
		}
	}
	else
	{
		$main_content .= '<tr><td colspan="6" class="text-center">Nenhum personagem encontrado.</td></tr>';
	}

	$main_content .= '</tbody></table></div>';

	if($total_pages > 1)
	{
		$main_content .= '<div class="pagination"><div class="pagination-links">';
		for($i = max(1, $page - 2); $i <= min($total_pages, $page + 2); $i++)
		{
			$url = '?subtopic=adminpanel&amp;admin_module=character_management&amp;page=' . $i;
			if($search !== '')
				$url .= '&amp;filter_character_name=' . urlencode($search);
			if($filterOnline)
				$url .= '&amp;only_online=1';
			$main_content .= $i === $page
				? '<span class="page-link active">' . $i . '</span>'
				: '<a class="page-link" href="' . $url . '">' . $i . '</a>';
		}
		$main_content .= '</div></div>';
	}
	$main_content .= '</div>';
}

$main_content .= '</div></div>';
?>
