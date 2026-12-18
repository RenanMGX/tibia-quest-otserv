<?php
if(!defined('INITIALIZED'))
	exit;

if(!$admin_panel->canAccessModule('server_commands') || !$admin_panel->hasPermission('manage_commands'))
{
	$main_content .= '<div class="alert alert-error">Acesso negado. Apenas Administradores (100) e Owner (9999) podem executar comandos do servidor.</div>';
	return;
}

$csrfToken = AdminPanel::getCSRFToken();
$notice = AdminPanel::consumeFlash();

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

$reloadOptions = array(
	'all' => 'Tudo (all)',
	'actions' => 'Actions',
	'talkactions' => 'TalkActions (comandos)',
	'creaturescripts' => 'CreatureScripts',
	'globalevents' => 'GlobalEvents',
	'movements' => 'Movements',
	'spells' => 'Spells (magias)',
	'monsters' => 'Monsters',
	'npcs' => 'NPCs',
	'raids' => 'Raids',
	'items' => 'Items',
	'quests' => 'Quests',
	'weapons' => 'Weapons',
	'mounts' => 'Mounts',
	'events' => 'Events',
	'global' => 'global.lua',
	'config' => 'config.lua'
);

if($_SERVER['REQUEST_METHOD'] === 'POST')
{
	$redirectUrl = '?subtopic=adminpanel&admin_module=server_commands';
	if(!AdminPanel::validateCSRFToken())
	{
		AdminPanel::redirectWithFlash($redirectUrl, '<div class="alert alert-error">Token de segurança inválido. Recarregue a página e tente novamente.</div>');
	}

	$cmdAction = isset($_POST['cmd_action']) ? (string)$_POST['cmd_action'] : '';
	$adminName = $account_logged->getName();
	$flash = '';

	if($cmdAction === 'save')
	{
		$stmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES ('save', '', ?, 'pending')");
		$stmt->execute(array($adminName));
		AdminPanel::logAction($account_logged->getId(), 'SERVER_CMD_SAVE', 'Comando /save solicitado pelo painel', null, true);
		$flash = '<div class="alert alert-success">Comando <strong>/save</strong> enfileirado! O servidor salvará tudo em até 10 segundos.</div>';
	}
	elseif($cmdAction === 'clean')
	{
		$stmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES ('clean', '', ?, 'pending')");
		$stmt->execute(array($adminName));
		AdminPanel::logAction($account_logged->getId(), 'SERVER_CMD_CLEAN', 'Comando /clean solicitado pelo painel', null, true);
		$flash = '<div class="alert alert-success">Comando <strong>/clean</strong> enfileirado! O mapa será limpo em até 10 segundos.</div>';
	}
	elseif($cmdAction === 'reload_all')
	{
		$stmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES ('reload_all', '', ?, 'pending')");
		$stmt->execute(array($adminName));
		AdminPanel::logAction($account_logged->getId(), 'SERVER_CMD_RELOAD_ALL', 'Comando /reload all solicitado pelo painel', null, true);
		$flash = '<div class="alert alert-success">Comando <strong>/reload all</strong> enfileirado! Será executado em até 10 segundos.</div>';
	}
	elseif($cmdAction === 'reload_type')
	{
		$reloadTarget = isset($_POST['reload_target']) ? strtolower(trim((string)$_POST['reload_target'])) : '';
		if(!isset($reloadOptions[$reloadTarget]))
		{
			$flash = '<div class="alert alert-error">Tipo de reload inválido.</div>';
		}
		else
		{
			$stmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES ('reload_type', ?, ?, 'pending')");
			$stmt->execute(array($reloadTarget, $adminName));
			AdminPanel::logAction($account_logged->getId(), 'SERVER_CMD_RELOAD', 'Comando /reload ' . $reloadTarget . ' solicitado pelo painel', null, true);
			$flash = '<div class="alert alert-success">Comando <strong>/reload ' . htmlspecialchars($reloadTarget) . '</strong> enfileirado! Será executado em até 10 segundos.</div>';
		}
	}
	elseif($cmdAction === 'broadcast')
	{
		$msg = trim((string)(isset($_POST['broadcast_msg']) ? $_POST['broadcast_msg'] : ''));
		if($msg === '')
		{
			$flash = '<div class="alert alert-error">Digite uma mensagem para o broadcast.</div>';
		}
		else
		{
			$stmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES ('broadcast', ?, ?, 'pending')");
			$stmt->execute(array($msg, $adminName));
			AdminPanel::logAction($account_logged->getId(), 'SERVER_CMD_BROADCAST', 'Broadcast enviado: ' . $msg, null, true);
			$flash = '<div class="alert alert-success">Broadcast enviado para a fila do servidor!</div>';
		}
	}
	elseif($cmdAction === 'raid')
	{
		$raidName = trim((string)(isset($_POST['raid_name']) ? $_POST['raid_name'] : ''));
		if($raidName === '')
		{
			$flash = '<div class="alert alert-error">Informe o nome da raid para iniciar.</div>';
		}
		else
		{
			$stmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES ('raid', ?, ?, 'pending')");
			$stmt->execute(array($raidName, $adminName));
			AdminPanel::logAction($account_logged->getId(), 'SERVER_CMD_RAID', 'Raid solicitada: ' . $raidName, null, true);
			$flash = '<div class="alert alert-success">Raid <strong>' . htmlspecialchars($raidName) . '</strong> enfileirada!</div>';
		}
	}
	elseif($cmdAction === 'restart')
	{
		$stmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES ('restart', '', ?, 'pending')");
		$stmt->execute(array($adminName));
		AdminPanel::logAction($account_logged->getId(), 'SERVER_CMD_RESTART', 'Reinício do servidor solicitado pelo painel', null, true);
		$flash = '<div class="alert alert-success">Reinício solicitado! O servidor avisará os jogadores, salvará e reiniciará em até 10 segundos.</div>';
	}

	AdminPanel::redirectWithFlash($redirectUrl, $flash);
}

$recentRequests = array();
try
{
	$stmt = $SQL->query("SELECT `id`, `action`, COALESCE(`payload`, '') AS `payload`, `requested_by`, `status`, `requested_at`, `processed_at` FROM `server_control_requests` ORDER BY `id` DESC LIMIT 15");
	if($stmt)
		$recentRequests = $stmt->fetchAll();
}
catch(PDOException $e) {}

$main_content .= '<div class="admin-container">
	<div class="admin-header">
		<h1>Comandos do Servidor</h1>
		<p class="subtitle">Execute comandos administrativos diretamente no servidor (processamento automático a cada 10 segundos via SystemControlPoll)</p>
	</div>
	<div class="admin-content">' . $notice;

$main_content .= '<div class="table-section" style="margin-bottom:18px;">
	<h2>Ações Rápidas (1 Clique)</h2>
	<div style="display:flex;flex-wrap:wrap;gap:10px;margin-top:10px;">
		<form method="POST" style="display:inline-block;">
			<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
			<input type="hidden" name="cmd_action" value="save">
			<button type="submit" class="btn btn-primary">Salvar Servidor (/save)</button>
		</form>
		<form method="POST" style="display:inline-block;" onsubmit="return confirm(\'Limpar todos os itens soltos do mapa (/clean)?\');">
			<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
			<input type="hidden" name="cmd_action" value="clean">
			<button type="submit" class="btn btn-secondary">Limpar Mapa (/clean)</button>
		</form>
		<form method="POST" style="display:inline-block;" onsubmit="return confirm(\'Recarregar todos os scripts e configurações (/reload all)?\');">
			<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
			<input type="hidden" name="cmd_action" value="reload_all">
			<button type="submit" class="btn btn-secondary">Recarregar Tudo (/reload all)</button>
		</form>
		<form method="POST" style="display:inline-block;" onsubmit="return confirm(\'Tem certeza que deseja SALVAR e REINICIAR o servidor agora?\');">
			<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
			<input type="hidden" name="cmd_action" value="restart">
			<button type="submit" class="btn btn-danger">Salvar e Reiniciar Servidor</button>
		</form>
	</div>
</div>';

$main_content .= '<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(280px,1fr));gap:16px;margin-bottom:18px;">';

$main_content .= '<div class="form-section">
	<h2>Recarregar Módulo (/reload)</h2>
	<form method="POST" class="admin-form">
		<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
		<input type="hidden" name="cmd_action" value="reload_type">
		<div class="form-group">
			<label>Selecione o módulo</label>
			<select name="reload_target" class="form-control">';
foreach($reloadOptions as $rk => $rlabel)
	$main_content .= '<option value="' . htmlspecialchars($rk) . '">' . htmlspecialchars($rlabel) . '</option>';
$main_content .= '</select>
		</div>
		<button type="submit" class="btn btn-primary">Executar /reload</button>
	</form>
</div>';

$main_content .= '<div class="form-section">
	<h2>Enviar Broadcast (/bc)</h2>
	<form method="POST" class="admin-form">
		<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
		<input type="hidden" name="cmd_action" value="broadcast">
		<div class="form-group">
			<label>Mensagem global para todos os jogadores</label>
			<input type="text" name="broadcast_msg" class="form-control" maxlength="250" placeholder="Ex: Manutenção programada em 10 minutos!" required>
		</div>
		<button type="submit" class="btn btn-primary">Enviar Broadcast</button>
	</form>
</div>';

$main_content .= '<div class="form-section">
	<h2>Iniciar Raid (/raid)</h2>
	<form method="POST" class="admin-form">
		<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
		<input type="hidden" name="cmd_action" value="raid">
		<div class="form-group">
			<label>Nome exato da raid (data/raids/raids.xml)</label>
			<input type="text" name="raid_name" class="form-control" maxlength="80" placeholder="Ex: Ferumbras" required>
		</div>
		<button type="submit" class="btn btn-secondary">Executar /raid</button>
	</form>
</div>';

$main_content .= '</div>';

$main_content .= '<div class="table-section">
	<h2>Histórico Recente de Comandos</h2>
	<div style="overflow-x:auto;">
	<table class="data-table">
		<thead>
			<tr>
				<th>ID</th>
				<th>Comando</th>
				<th>Parâmetro</th>
				<th>Solicitado por</th>
				<th>Status</th>
				<th>Solicitado em</th>
				<th>Processado em</th>
			</tr>
		</thead>
		<tbody>';

if(empty($recentRequests))
{
	$main_content .= '<tr><td colspan="7" class="text-center">Nenhum comando executado ainda.</td></tr>';
}
else
{
	foreach($recentRequests as $req)
	{
		$stBadge = ($req['status'] === 'done')
			? '<span class="badge badge-success">Executado</span>'
			: '<span class="badge badge-warning">Pendente</span>';
		$main_content .= '<tr>
			<td>#' . (int)$req['id'] . '</td>
			<td><strong>' . htmlspecialchars($req['action']) . '</strong></td>
			<td>' . ($req['payload'] !== '' ? htmlspecialchars($req['payload']) : '-') . '</td>
			<td>' . htmlspecialchars($req['requested_by']) . '</td>
			<td>' . $stBadge . '</td>
			<td>' . htmlspecialchars($req['requested_at']) . '</td>
			<td>' . ($req['processed_at'] ? htmlspecialchars($req['processed_at']) : '-') . '</td>
		</tr>';
	}
}

$main_content .= '</tbody></table></div></div></div></div>';
