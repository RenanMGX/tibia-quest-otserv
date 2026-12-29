<?php
if(!defined('INITIALIZED'))
	exit;

if(!$admin_panel->canAccessModule('player_inventory'))
{
	$main_content .= '<div class="alert alert-error">Você não tem permissão para acessar o gerenciador de inventário.</div>';
	return;
}

$isSuperAdmin = AdminDbEditor::isSuperAdmin($admin_panel);
$actorPermLevel = (int)$admin_panel->getPermissionLevel();
$csrfToken = AdminPanel::getCSRFToken();
$notice = AdminPanel::consumeFlash();

function adminInvEnsureControlTable($SQL)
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

function adminInvLoadItemNames($config)
{
	static $names = null;
	if($names !== null)
		return $names;

	$names = array();
	$serverPath = isset($config['site']['serverPath'])
		? (string)$config['site']['serverPath']
		: (string)Website::getWebsiteConfig()->getValue('serverPath');
	$xmlPath = rtrim($serverPath, '/\\') . DIRECTORY_SEPARATOR . 'data' . DIRECTORY_SEPARATOR . 'items' . DIRECTORY_SEPARATOR . 'items.xml';
	if(!is_file($xmlPath))
		return $names;

	$mtime = filemtime($xmlPath);
	$cachePath = rtrim(sys_get_temp_dir(), '/\\') . DIRECTORY_SEPARATOR . 'otserv_inv_names_' . sha1($xmlPath . ':' . $mtime) . '.json';
	if(is_file($cachePath))
	{
		$cached = @json_decode(@file_get_contents($cachePath), true);
		if(is_array($cached))
		{
			$names = $cached;
			return $names;
		}
	}

	libxml_use_internal_errors(true);
	$xml = @simplexml_load_file($xmlPath);
	if(!$xml)
		return $names;

	foreach($xml->item as $item)
	{
		$name = trim((string)$item['name']);
		if($name === '')
			continue;
		if(function_exists('mb_check_encoding') && !mb_check_encoding($name, 'UTF-8') && function_exists('iconv'))
		{
			$conv = iconv('ISO-8859-1', 'UTF-8//TRANSLIT', $name);
			if($conv !== false)
				$name = $conv;
		}
		$id = isset($item['id']) ? (int)$item['id'] : 0;
		$fromId = isset($item['fromid']) ? (int)$item['fromid'] : 0;
		$toId = isset($item['toid']) ? (int)$item['toid'] : 0;
		if($id > 0)
		{
			$names[(string)$id] = $name;
		}
		elseif($fromId > 0 && $toId >= $fromId)
		{
			for($i = $fromId; $i <= $toId; $i++)
				$names[(string)$i] = $name;
		}
	}
	@file_put_contents($cachePath, json_encode($names, JSON_UNESCAPED_UNICODE));
	return $names;
}

function adminInvAttrPreview($rawBlob)
{
	$len = strlen((string)$rawBlob);
	if($len === 0)
		return '<span style="color:#6b7280;">Padrão (sem atributos extras)</span>';

	$strings = array();
	if(preg_match_all('/[A-Za-z0-9_:.\-\[\] ]{4,}/', (string)$rawBlob, $m))
	{
		foreach($m[0] as $part)
		{
			$clean = trim($part);
			if($clean !== '')
				$strings[] = $clean;
		}
	}
	$preview = !empty($strings) ? implode(' | ', array_slice($strings, 0, 3)) : 'Atributos binários';
	if(strlen($preview) > 90)
		$preview = substr($preview, 0, 87) . '...';
	return '<span title="' . htmlspecialchars($preview) . '" style="color:#92400e;font-size:11px;"><strong>' . $len . 'B</strong> &bull; ' . htmlspecialchars($preview) . '</span>';
}

function adminInvCollectChildSids($SQL, $playerId, $rootSid)
{
	$allSids = array((int)$rootSid);
	$seen = array((int)$rootSid => true);
	$frontier = array((int)$rootSid);

	while(!empty($frontier))
	{
		$placeholders = implode(',', array_fill(0, count($frontier), '?'));
		$params = array_merge(array((int)$playerId), $frontier);
		$stmt = $SQL->prepare("SELECT `sid` FROM `player_items` WHERE `player_id` = ? AND `pid` IN ($placeholders)");
		$stmt->execute($params);
		$next = array();
		foreach($stmt->fetchAll(PDO::FETCH_ASSOC) as $r)
		{
			$csid = (int)$r['sid'];
			if($csid > 0 && !isset($seen[$csid]))
			{
				$seen[$csid] = true;
				$allSids[] = $csid;
				$next[] = $csid;
			}
		}
		$frontier = $next;
	}
	return $allSids;
}

$slotLabels = array(
	1 => 'Capacete (Head)',
	2 => 'Colar / Amuleto (Necklace)',
	3 => 'Mochila Principal (Backpack)',
	4 => 'Armadura (Armor)',
	5 => 'Mão Direita (Right)',
	6 => 'Mão Esquerda (Left)',
	7 => 'Calças (Legs)',
	8 => 'Botas (Feet)',
	9 => 'Anel (Ring)',
	10 => 'Munição / Extra (Ammo)',
	11 => 'Store Inbox'
);

$itemNames = adminInvLoadItemNames($config);
$itemImgBase = isset($config['site']['item_images_url']) ? rtrim((string)$config['site']['item_images_url'], '/') . '/' : '/images/items/';
$itemImgExt = isset($config['site']['item_images_extension']) ? (string)$config['site']['item_images_extension'] : '.gif';
$serverIsOnline = isset($config['status']['serverStatus_online']) && (int)$config['status']['serverStatus_online'] === 1;

$selectedPlayerId = isset($_REQUEST['player_id']) ? (int)$_REQUEST['player_id'] : 0;
$playerQuery = isset($_REQUEST['player_q']) ? trim((string)$_REQUEST['player_q']) : '';
$statusFilter = isset($_GET['status']) ? (string)$_GET['status'] : 'all';
if(!in_array($statusFilter, array('all', 'online', 'offline'), true))
	$statusFilter = 'all';

if($selectedPlayerId <= 0 && $playerQuery !== '')
{
	if(ctype_digit($playerQuery))
	{
		$st = $SQL->prepare('SELECT id FROM players WHERE id = ? LIMIT 1');
		$st->execute(array((int)$playerQuery));
		$found = $st->fetch(PDO::FETCH_ASSOC);
		if($found)
			$selectedPlayerId = (int)$found['id'];
	}
	else
	{
		$st = $SQL->prepare('SELECT id FROM players WHERE name = ? LIMIT 1');
		$st->execute(array($playerQuery));
		$found = $st->fetch(PDO::FETCH_ASSOC);
		if($found)
			$selectedPlayerId = (int)$found['id'];
	}
}

if($_SERVER['REQUEST_METHOD'] === 'POST')
{
	if(!AdminPanel::validateCSRFToken())
	{
		$notice = '<div class="alert alert-error">Token CSRF inválido. Recarregue a página e tente novamente.</div>';
	}
	else
	{
		$invAction = isset($_POST['inv_op']) ? trim((string)$_POST['inv_op']) : '';
		$targetCharId = isset($_POST['target_char_id']) ? (int)$_POST['target_char_id'] : 0;
		$selectedPlayerId = $targetCharId > 0 ? $targetCharId : $selectedPlayerId;

		$targetChar = null;
		if($targetCharId > 0)
		{
			$stmt = $SQL->prepare('SELECT p.*, a.name AS account_name, a.page_access AS account_access,
				EXISTS(SELECT 1 FROM players_online po WHERE po.player_id = p.id) AS online_status
				FROM players p JOIN accounts a ON a.id = p.account_id WHERE p.id = ? LIMIT 1');
			$stmt->execute(array($targetCharId));
			$targetChar = $stmt->fetch(PDO::FETCH_ASSOC);
		}

		if(!$targetChar)
		{
			$notice = '<div class="alert alert-error">Personagem não encontrado.</div>';
		}
		else
		{
			$isTargetOwner = AdminPanel::isOwnerAccount((int)$targetChar['account_id'], (string)$targetChar['account_name'])
				|| (int)$targetChar['account_access'] >= AdminPanel::PERM_OWNER
				|| (int)$targetChar['group_id'] === AdminPanel::GROUP_GOD_OWNER;
			$isSameAccount = ((int)$targetChar['account_id'] === (int)$account_logged->getId());
			$isProtected = !$isSuperAdmin && (
				$isTargetOwner ||
				(!$isSameAccount && (int)$targetChar['account_access'] >= $actorPermLevel) ||
				(!$isSameAccount && (int)$targetChar['group_id'] >= AdminPanel::GROUP_GOD)
			);

			if($isProtected)
			{
				$notice = '<div class="alert alert-error">Você não tem permissão para alterar o inventário deste personagem protegido.</div>';
			}
			elseif($invAction === 'save_player')
			{
				adminInvEnsureControlTable($SQL);
				$ins = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES ('save_player', ?, ?, 'pending')");
				$ins->execute(array($targetChar['name'], $account_logged->getName()));
				AdminPanel::logAction($account_logged->getId(), 'INVENTORY_SYNC', 'Sincronização de inventário solicitada para ' . $targetChar['name'], $targetCharId, true);
				$notice = '<div class="alert alert-success">Sincronização enviada para <strong>' . htmlspecialchars($targetChar['name']) . '</strong>! Aguarde alguns segundos e clique em <strong>Recarregar Página</strong> para ver os itens atuais salvos.</div>';
			}
			elseif($invAction === 'delete' || $invAction === 'edit')
			{
				$pid = isset($_POST['item_pid']) ? (int)$_POST['item_pid'] : 0;
				$sid = isset($_POST['item_sid']) ? (int)$_POST['item_sid'] : 0;
				$oldType = isset($_POST['old_itemtype']) ? (int)$_POST['old_itemtype'] : 0;
				$newType = isset($_POST['new_itemtype']) ? (int)$_POST['new_itemtype'] : $oldType;
				$newCount = isset($_POST['new_count']) ? max(1, min(65535, (int)$_POST['new_count'])) : 1;
				$clearAttrs = !empty($_POST['clear_attrs']) ? 1 : 0;

				// Recheca online_status no exato momento do POST para evitar race condition
				$onlineChk = $SQL->prepare('SELECT 1 FROM players_online WHERE player_id = ? LIMIT 1');
				$onlineChk->execute(array($targetCharId));
				$isCurrentlyOnline = (bool)$onlineChk->fetch();

				if($sid <= 0 || $oldType <= 0)
				{
					$notice = '<div class="alert alert-error">Parâmetros do item inválidos.</div>';
				}
				elseif($invAction === 'edit' && $newType < 100)
				{
					$notice = '<div class="alert alert-error">ID de item inválido para substituição (informe um Item ID &ge; 100).</div>';
				}
				elseif(!$isCurrentlyOnline)
				{
					// Jogador OFFLINE: aplica a correção imediatamente direto em player_items
					try
					{
						if(!$SQL->inTransaction())
							$SQL->beginTransaction();

						if($invAction === 'delete')
						{
							$sids = adminInvCollectChildSids($SQL, $targetCharId, $sid);
							$ph = implode(',', array_fill(0, count($sids), '?'));
							$del = $SQL->prepare("DELETE FROM `player_items` WHERE `player_id` = ? AND `sid` IN ($ph)");
							$del->execute(array_merge(array($targetCharId), $sids));
							$SQL->commit();
							AdminPanel::logAction($account_logged->getId(), 'INVENTORY_ITEM_DELETE', 'Item apagado offline (sid=' . $sid . ', itemtype=' . $oldType . ', rows=' . count($sids) . ') de ' . $targetChar['name'], $targetCharId, true);
							$notice = '<div class="alert alert-success">Item <strong>#' . $oldType . '</strong> (sid ' . $sid . ', ' . count($sids) . ' registro(s)) apagado imediatamente de <strong>' . htmlspecialchars($targetChar['name']) . '</strong> (Offline)!</div>';
						}
						else
						{
							if($clearAttrs === 1 || $newType !== $oldType)
							{
								$upd = $SQL->prepare("UPDATE `player_items` SET `itemtype` = ?, `count` = ?, `attributes` = '' WHERE `player_id` = ? AND `sid` = ?");
								$upd->execute(array($newType, $newCount, $targetCharId, $sid));
							}
							else
							{
								$upd = $SQL->prepare("UPDATE `player_items` SET `count` = ? WHERE `player_id` = ? AND `sid` = ?");
								$upd->execute(array($newCount, $targetCharId, $sid));
							}
							$SQL->commit();
							AdminPanel::logAction($account_logged->getId(), 'INVENTORY_ITEM_EDIT', 'Item editado offline (sid=' . $sid . ': ' . $oldType . ' -> ' . $newType . ' x' . $newCount . ', clearAttrs=' . $clearAttrs . ') de ' . $targetChar['name'], $targetCharId, true);
							$notice = '<div class="alert alert-success">Item <strong>sid ' . $sid . '</strong> de <strong>' . htmlspecialchars($targetChar['name']) . '</strong> (Offline) alterado imediatamente para <strong>#' . $newType . ' x' . $newCount . '</strong>!</div>';
						}
					}
					catch(PDOException $e)
					{
						if($SQL->inTransaction())
							$SQL->rollBack();
						$notice = '<div class="alert alert-error">Erro ao alterar banco de dados: ' . htmlspecialchars($e->getMessage()) . '</div>';
					}
				}
				else
				{
					// Jogador ONLINE: enfileira inventory_op para o servidor KICKAR primeiro e aplicar em seguida
					adminInvEnsureControlTable($SQL);
					$safeName = str_replace('|', '', (string)$targetChar['name']);
					if($invAction === 'delete')
					{
						$payload = implode('|', array('delete', $targetCharId, $safeName, $pid, $sid, $oldType));
						$auditMsg = 'Kick + remoção enfileirados para ' . $targetChar['name'] . ' (pid=' . $pid . ', sid=' . $sid . ', itemtype=' . $oldType . ')';
						$auditKey = 'INVENTORY_ITEM_DELETE';
						$actionLabel = 'Remoção de item #' . $oldType;
					}
					else
					{
						$payload = implode('|', array('edit', $targetCharId, $safeName, $pid, $sid, $oldType, $newType, $newCount, $clearAttrs));
						$auditMsg = 'Kick + edição enfileirados para ' . $targetChar['name'] . ' (sid=' . $sid . ': ' . $oldType . ' -> ' . $newType . ' x' . $newCount . ', clearAttrs=' . $clearAttrs . ')';
						$auditKey = 'INVENTORY_ITEM_EDIT';
						$actionLabel = 'Alteração do item #' . $oldType . ' para #' . $newType . ' x' . $newCount;
					}

					$ins = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES ('inventory_op', ?, ?, 'pending')");
					$ins->execute(array($payload, $account_logged->getName()));
					AdminPanel::logAction($account_logged->getId(), $auditKey, $auditMsg, $targetCharId, true);

					$notice = '<div class="alert alert-success"><strong>' . htmlspecialchars($actionLabel) . '</strong> enfileirada para <strong>' . htmlspecialchars($targetChar['name']) . '</strong> (Online)! O servidor kickará o jogador automaticamente e aplicará a correção em seguida (em até <strong>10 segundos</strong>).</div>';
				}
			}
		}
	}

	$redir = '?subtopic=adminpanel&admin_module=player_inventory';
	if($selectedPlayerId > 0)
		$redir .= '&player_id=' . (int)$selectedPlayerId;
	elseif($playerQuery !== '')
		$redir .= '&player_q=' . urlencode($playerQuery);
	AdminPanel::redirectWithFlash($redir, $notice);
}

$onlinePlayers = array();
try
{
	$onlinePlayers = $SQL->query("SELECT p.id, p.name, p.level FROM players_online po JOIN players p ON p.id = po.player_id ORDER BY p.name ASC LIMIT 30")->fetchAll(PDO::FETCH_ASSOC);
}
catch(PDOException $e) {}

$browsePlayers = array();
if($selectedPlayerId <= 0)
{
	try
	{
		$conds = array();
		$params = array();
		if($playerQuery !== '' && !ctype_digit($playerQuery))
		{
			$conds[] = "p.name LIKE ?";
			$params[] = '%' . $playerQuery . '%';
		}
		if($statusFilter === 'online')
			$conds[] = "EXISTS(SELECT 1 FROM players_online po WHERE po.player_id = p.id)";
		elseif($statusFilter === 'offline')
			$conds[] = "NOT EXISTS(SELECT 1 FROM players_online po WHERE po.player_id = p.id)";

		$whereSql = !empty($conds) ? (' WHERE ' . implode(' AND ', $conds)) : '';
		$bStmt = $SQL->prepare(
			"SELECT p.id, p.name, p.level, p.lastlogin, a.name AS account_name,
			 EXISTS(SELECT 1 FROM players_online po WHERE po.player_id = p.id) AS online_status,
			 (SELECT COUNT(*) FROM player_items pi WHERE pi.player_id = p.id) AS item_count
			 FROM players p JOIN accounts a ON a.id = p.account_id" . $whereSql .
			" ORDER BY online_status DESC, p.level DESC, p.name ASC LIMIT 30"
		);
		$bStmt->execute($params);
		$browsePlayers = $bStmt->fetchAll(PDO::FETCH_ASSOC);
	}
	catch(PDOException $e) {}
}

$recentInvRequests = array();
try
{
	adminInvEnsureControlTable($SQL);
	$recentInvRequests = $SQL->query("SELECT `id`, `action`, COALESCE(`payload`, '') AS `payload`, `requested_by`, `status`, `requested_at`, `processed_at` FROM `server_control_requests` WHERE `action` IN ('inventory_op', 'save_player') ORDER BY `id` DESC LIMIT 10")->fetchAll(PDO::FETCH_ASSOC);
}
catch(PDOException $e) {}

$main_content .= '<div class="admin-container">
	<div class="admin-header">
		<h1>Inventário de Jogadores (Equipamentos &amp; Bag)</h1>
		<p class="subtitle">Inspecione, altere ou apague itens equipados e da bag de jogadores <strong>online</strong> (kick automático antes de aplicar) e <strong>offline</strong> (edição direta imediata).</p>
	</div>
	<div class="admin-content">' . $notice;

$main_content .= '<div class="table-section" style="margin-bottom:16px;">
	<form method="GET" style="display:flex;flex-wrap:wrap;gap:8px;align-items:center;">
		<input type="hidden" name="subtopic" value="adminpanel">
		<input type="hidden" name="admin_module" value="player_inventory">
		<label for="player_q" style="font-weight:700;">Buscar Jogador (Online ou Offline):</label>
		<input type="text" id="player_q" name="player_q" value="' . htmlspecialchars($playerQuery) . '" placeholder="Nome ou ID do personagem..." class="form-control" style="max-width:240px;">
		<select name="status" class="form-control" style="max-width:160px;">
			<option value="all"' . ($statusFilter === 'all' ? ' selected' : '') . '>Todos (Online + Offline)</option>
			<option value="online"' . ($statusFilter === 'online' ? ' selected' : '') . '>Somente Online</option>
			<option value="offline"' . ($statusFilter === 'offline' ? ' selected' : '') . '>Somente Offline</option>
		</select>
		<button type="submit" class="btn btn-primary">Buscar / Carregar</button>
		<a href="?subtopic=adminpanel&amp;admin_module=player_inventory" class="btn btn-secondary">Limpar</a>
	</form>';

if(!empty($onlinePlayers))
{
	$main_content .= '<div style="margin-top:10px;font-size:12px;display:flex;flex-wrap:wrap;gap:6px;align-items:center;">
		<strong>Online agora (' . count($onlinePlayers) . '):</strong> ';
	foreach($onlinePlayers as $op)
	{
		$isSel = ((int)$op['id'] === $selectedPlayerId);
		$main_content .= '<a href="?subtopic=adminpanel&amp;admin_module=player_inventory&amp;player_id=' . (int)$op['id'] . '" class="btn ' . ($isSel ? 'btn-primary' : 'btn-secondary') . '" style="padding:3px 8px;font-size:11px;">' . htmlspecialchars($op['name']) . ' (Nv.' . (int)$op['level'] . ')</a>';
	}
	$main_content .= '</div>';
}
$main_content .= '</div>';

if($selectedPlayerId <= 0)
{
	$main_content .= '<div class="table-section" style="margin-bottom:16px;">
		<h2>Selecionar Jogador (' . ($statusFilter === 'offline' ? 'Offline' : ($statusFilter === 'online' ? 'Online' : 'Todos')) . ')</h2>
		<table class="admin-table">
			<thead>
				<tr>
					<th>Personagem</th>
					<th>Conta</th>
					<th>Nível</th>
					<th>Status</th>
					<th>Itens no Banco</th>
					<th>Ação</th>
				</tr>
			</thead>
			<tbody>';
	if(empty($browsePlayers))
	{
		$main_content .= '<tr><td colspan="6" style="text-align:center;color:#6b7280;">Nenhum personagem encontrado para o filtro informado.</td></tr>';
	}
	else
	{
		foreach($browsePlayers as $bp)
		{
			$bpOn = (int)$bp['online_status'] === 1;
			$main_content .= '<tr>
				<td><strong>' . htmlspecialchars($bp['name']) . '</strong> <small style="color:#6b7280;">#' . (int)$bp['id'] . '</small></td>
				<td>' . htmlspecialchars($bp['account_name']) . '</td>
				<td>' . (int)$bp['level'] . '</td>
				<td>' . ($bpOn ? '<span class="status-online">ONLINE</span>' : '<span style="color:#6b7280;font-weight:700;">OFFLINE</span>') . '</td>
				<td>' . (int)$bp['item_count'] . ' item(ns)</td>
				<td><a class="btn btn-primary" style="padding:4px 10px;font-size:12px;" href="?subtopic=adminpanel&amp;admin_module=player_inventory&amp;player_id=' . (int)$bp['id'] . '">Abrir Inventário &amp; Bag</a></td>
			</tr>';
		}
	}
	$main_content .= '</tbody></table></div>';
}

if($selectedPlayerId > 0)
{
	$stmt = $SQL->prepare('SELECT p.id, p.name, p.level, p.vocation, p.account_id, a.name AS account_name,
		EXISTS(SELECT 1 FROM players_online po WHERE po.player_id = p.id) AS online_status
		FROM players p JOIN accounts a ON a.id = p.account_id WHERE p.id = ? LIMIT 1');
	$stmt->execute(array($selectedPlayerId));
	$char = $stmt->fetch(PDO::FETCH_ASSOC);

	if(!$char)
	{
		$main_content .= '<div class="alert alert-error">Personagem ID #' . (int)$selectedPlayerId . ' não encontrado.</div>';
	}
	else
	{
		$isOnline = (int)$char['online_status'] === 1;
		$main_content .= '<div class="table-section" style="margin-bottom:16px;">
			<div style="display:flex;flex-wrap:wrap;justify-content:space-between;align-items:center;gap:10px;">
				<div>
					<h2 style="margin:0;">' . htmlspecialchars($char['name']) . ' <small style="font-weight:400;color:#6b7280;">(ID #' . (int)$char['id'] . ' &bull; Nível ' . (int)$char['level'] . ' &bull; Conta: ' . htmlspecialchars($char['account_name']) . ')</small></h2>
					<div style="margin-top:4px;font-size:12px;">
						Status: ' . ($isOnline ? '<span class="status-online" style="font-weight:700;">ONLINE</span> &mdash; <em>Qualquer edição ou remoção kickará este personagem automaticamente antes de gravar no banco.</em>' : '<span style="color:#6b7280;font-weight:700;">OFFLINE</span>') . '
					</div>
				</div>
				<div style="display:flex;gap:8px;flex-wrap:wrap;">';
		if($isOnline)
		{
			$main_content .= '<form method="POST" style="display:inline;">
				<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
				<input type="hidden" name="inv_op" value="save_player">
				<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
				<button type="submit" class="btn btn-secondary">Sincronizar Itens ao Vivo (Salvar)</button>
			</form>';
		}
		$main_content .= '<a class="btn btn-secondary" href="?subtopic=adminpanel&amp;admin_module=player_inventory&amp;player_id=' . (int)$char['id'] . '">Recarregar Lista</a>
					<a class="btn btn-secondary" href="?subtopic=adminpanel&amp;admin_module=character_management&amp;manage_char=' . (int)$char['id'] . '">Ficha do Char</a>
				</div>
			</div>
		</div>';

		$itemStmt = $SQL->prepare('SELECT `pid`, `sid`, `itemtype`, `count`, `attributes` FROM `player_items` WHERE `player_id` = ? ORDER BY `pid` ASC, `sid` ASC');
		$itemStmt->execute(array((int)$char['id']));
		$rows = $itemStmt->fetchAll(PDO::FETCH_ASSOC);

		$equippedByPid = array();
		$childrenByPid = array();
		$allBySid = array();
		foreach($rows as $r)
		{
			$pid = (int)$r['pid'];
			$sid = (int)$r['sid'];
			$allBySid[$sid] = $r;
			if($pid >= 1 && $pid <= 11)
			{
				$equippedByPid[$pid] = $r;
			}
			else
			{
				if(!isset($childrenByPid[$pid]))
					$childrenByPid[$pid] = array();
				$childrenByPid[$pid][] = $r;
			}
		}

		$renderItemRow = function($row, $locationHtml, $isContainerHint = false) use ($char, $slotLabels, $itemNames, $itemImgBase, $itemImgExt, $csrfToken, $serverIsOnline, $isOnline)
		{
			$pid = (int)$row['pid'];
			$sid = (int)$row['sid'];
			$itemId = (int)$row['itemtype'];
			$count = max(1, (int)$row['count']);
			$itemName = isset($itemNames[(string)$itemId]) ? $itemNames[(string)$itemId] : ('Item #' . $itemId);
			$imgRawUrl = function_exists('ot_item_img_url') ? ot_item_img_url($itemId, $itemImgBase, $itemImgExt) : ($itemImgBase . $itemId . $itemImgExt);
			$imgSrc = htmlspecialchars($imgRawUrl);
			$attrHtml = adminInvAttrPreview($row['attributes']);
			$actionVerbSuffix = $isOnline ? 'O jogador será kickado automaticamente antes da correção.' : 'Aplicação imediata direta no banco (jogador offline).';
			$confirmDelText = $isContainerHint
				? 'Apagar este container TAMBÉM apagará todos os itens dentro dele! ' . $actionVerbSuffix . ' Continuar?'
				: 'Apagar o item ' . $itemName . ' (#' . $itemId . ')? ' . $actionVerbSuffix;
			$confirmDelJs = htmlspecialchars(json_encode($confirmDelText, JSON_UNESCAPED_UNICODE), ENT_QUOTES, 'UTF-8');
			$confirmEditJs = htmlspecialchars(json_encode('Alterar item #' . $itemId . ' (' . $itemName . ')? ' . $actionVerbSuffix, JSON_UNESCAPED_UNICODE), ENT_QUOTES, 'UTF-8');
			$btnEditLabel = $isOnline ? 'Kickar &amp; Alterar' : 'Alterar (Offline)';
			$btnDeleteLabel = $isOnline ? 'Kickar &amp; Apagar' : 'Apagar (Offline)';

			$html = '<tr>
				<td>' . $locationHtml . '<br><small style="color:#6b7280;">pid=' . $pid . ' &bull; sid=' . $sid . '</small></td>
				<td>
					<div style="display:flex;align-items:center;gap:8px;">
						<img src="' . $imgSrc . '" alt="" width="32" height="32" onerror="this.style.visibility=\'hidden\'" style="background:#f3f4f6;border:1px solid #d1d5db;border-radius:4px;padding:2px;">
						<div>
							<strong>' . htmlspecialchars($itemName) . '</strong><br>
							<small style="color:#4b5563;">ID: <code>' . $itemId . '</code> &bull; Qtd: <strong>' . $count . '</strong></small>
						</div>
					</div>
				</td>
				<td>' . $attrHtml . '</td>
				<td>
					<form method="POST" style="display:flex;flex-wrap:wrap;gap:4px;align-items:center;margin-bottom:4px;">
						<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
						<input type="hidden" name="inv_op" value="edit">
						<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
						<input type="hidden" name="item_pid" value="' . $pid . '">
						<input type="hidden" name="item_sid" value="' . $sid . '">
						<input type="hidden" name="old_itemtype" value="' . $itemId . '">
						<input type="number" name="new_itemtype" value="' . $itemId . '" min="100" class="form-control-small" style="width:76px;" title="Novo Item ID">
						<input type="number" name="new_count" value="' . $count . '" min="1" max="65535" class="form-control-small" style="width:68px;" title="Quantidade ou Cargas">
						<label style="font-size:11px;display:inline-flex;align-items:center;gap:3px;" title="Remove travas, actionID, vínculo soulbound e descrição customizada"><input type="checkbox" name="clear_attrs" value="1"> Limpar travas</label>
						<button type="submit" class="btn btn-primary" style="padding:3px 8px;font-size:11px;" onclick="return confirm(' . $confirmEditJs . ');">' . $btnEditLabel . '</button>
					</form>
					<form method="POST" style="display:inline;">
						<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
						<input type="hidden" name="inv_op" value="delete">
						<input type="hidden" name="target_char_id" value="' . (int)$char['id'] . '">
						<input type="hidden" name="item_pid" value="' . $pid . '">
						<input type="hidden" name="item_sid" value="' . $sid . '">
						<input type="hidden" name="old_itemtype" value="' . $itemId . '">
						<button type="submit" class="btn btn-danger" style="padding:3px 8px;font-size:11px;" onclick="return confirm(' . $confirmDelJs . ');">' . $btnDeleteLabel . '</button>
					</form>
				</td>
			</tr>';
			return $html;
		};

		// 1) Equipamentos (slots 1..11)
		$main_content .= '<div class="table-section" style="margin-bottom:16px;">
			<h2>Equipamentos (Slots 1 a 11)</h2>
			<table class="admin-table">
				<thead>
					<tr>
						<th style="width:20%;">Slot</th>
						<th style="width:26%;">Item Equipado</th>
						<th style="width:22%;">Atributos / Vínculo</th>
						<th style="width:32%;">Alterar ou Apagar (Kick + Correção)</th>
					</tr>
				</thead>
				<tbody>';

		for($slotId = 1; $slotId <= 11; $slotId++)
		{
			$slotName = $slotLabels[$slotId];
			if(isset($equippedByPid[$slotId]))
			{
				$r = $equippedByPid[$slotId];
				$hasChildren = isset($childrenByPid[(int)$r['sid']]);
				$main_content .= $renderItemRow($r, '<strong>' . htmlspecialchars($slotName) . '</strong>', $hasChildren);
			}
			else
			{
				$main_content .= '<tr>
					<td><strong>' . htmlspecialchars($slotName) . '</strong></td>
					<td colspan="3" style="color:#9ca3af;"><em>Vazio</em></td>
				</tr>';
			}
		}
		$main_content .= '</tbody></table></div>';

		// 2) Itens dentro da Bag e Containers aninhados
		$visitedSids = array();
		$bagRowsHtml = '';

		$walkContainer = function($containerSid, $pathPrefix, $depth) use (&$walkContainer, &$visitedSids, &$bagRowsHtml, $childrenByPid, $itemNames, $renderItemRow)
		{
			if(!isset($childrenByPid[$containerSid]))
				return;
			foreach($childrenByPid[$containerSid] as $child)
			{
				$csid = (int)$child['sid'];
				if(isset($visitedSids[$csid]))
					continue;
				$visitedSids[$csid] = true;

				$cItemId = (int)$child['itemtype'];
				$cName = isset($itemNames[(string)$cItemId]) ? $itemNames[(string)$cItemId] : ('Item #' . $cItemId);
				$hasSub = isset($childrenByPid[$csid]);
				$indentPad = min(4, $depth) * 14;
				$loc = '<div style="padding-left:' . $indentPad . 'px;"><span style="color:#7c2d12;font-weight:700;">' . htmlspecialchars($pathPrefix) . '</span>' . ($hasSub ? ' <span style="background:#fef3c7;color:#92400e;padding:1px 5px;border-radius:3px;font-size:10px;">Container</span>' : '') . '</div>';
				$bagRowsHtml .= $renderItemRow($child, $loc, $hasSub);

				if($hasSub)
					$walkContainer($csid, $pathPrefix . ' -> ' . $cName, $depth + 1);
			}
		};

		foreach($equippedByPid as $slotId => $eqRow)
		{
			$rootSid = (int)$eqRow['sid'];
			if(isset($childrenByPid[$rootSid]))
			{
				$eqItemId = (int)$eqRow['itemtype'];
				$eqName = isset($itemNames[(string)$eqItemId]) ? $itemNames[(string)$eqItemId] : ('Slot #' . $slotId);
				$rootLabel = ($slotId === 3 ? 'Backpack' : ($slotId === 11 ? 'Store Inbox' : $eqName));
				$walkContainer($rootSid, $rootLabel, 0);
			}
		}

		// Captura eventuais itens orfaos (container pai ausente)
		foreach($childrenByPid as $orphanPid => $list)
		{
			foreach($list as $child)
			{
				$csid = (int)$child['sid'];
				if(!isset($visitedSids[$csid]))
				{
					$visitedSids[$csid] = true;
					$hasSub = isset($childrenByPid[$csid]);
					$bagRowsHtml .= $renderItemRow($child, '<span class="status-error">Órfão / Sem Container (pid=' . (int)$orphanPid . ')</span>', $hasSub);
				}
			}
		}

		$main_content .= '<div class="table-section" style="margin-bottom:16px;">
			<h2>Itens Dentro da Bag / Store Inbox (' . count($visitedSids) . ' item(ns))</h2>';
		if($bagRowsHtml === '')
		{
			$main_content .= '<p style="color:#6b7280;">Nenhum item encontrado dentro de backpacks, bags ou store inbox em <code>player_items</code>.</p>';
		}
		else
		{
			$main_content .= '<table class="admin-table">
				<thead>
					<tr>
						<th style="width:24%;">Localização na Bag</th>
						<th style="width:26%;">Item</th>
						<th style="width:20%;">Atributos / Vínculo</th>
						<th style="width:30%;">Alterar ou Apagar (Kick + Correção)</th>
					</tr>
				</thead>
				<tbody>' . $bagRowsHtml . '</tbody>
			</table>';
		}
		$main_content .= '</div>';
	}
}

$main_content .= '<div class="table-section">
	<h2>Últimos Comandos de Inventário na Fila do Servidor</h2>
	<table class="admin-table">
		<thead>
			<tr>
				<th>ID</th>
				<th>Ação</th>
				<th>Detalhes (Payload)</th>
				<th>Solicitado por</th>
				<th>Status</th>
				<th>Solicitado em</th>
				<th>Processado em</th>
			</tr>
		</thead>
		<tbody>';

if(empty($recentInvRequests))
{
	$main_content .= '<tr><td colspan="7" style="text-align:center;color:#6b7280;">Nenhum comando de inventário registrado recentemente.</td></tr>';
}
else
{
	foreach($recentInvRequests as $req)
	{
		$statusBadge = ($req['status'] === 'done')
			? '<span class="status-online">CONCLUÍDO</span>'
			: '<span style="color:#b45309;font-weight:700;">PENDENTE</span>';
		$main_content .= '<tr>
			<td>#' . (int)$req['id'] . '</td>
			<td><code>' . htmlspecialchars($req['action']) . '</code></td>
			<td><small><code>' . htmlspecialchars($req['payload']) . '</code></small></td>
			<td>' . htmlspecialchars($req['requested_by']) . '</td>
			<td>' . $statusBadge . '</td>
			<td>' . htmlspecialchars((string)$req['requested_at']) . '</td>
			<td>' . ($req['processed_at'] ? htmlspecialchars((string)$req['processed_at']) : '-') . '</td>
		</tr>';
	}
}
$main_content .= '</tbody></table></div>';

$main_content .= '</div></div>';
?>
