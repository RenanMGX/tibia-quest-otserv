<?php
if(!defined('INITIALIZED'))
	exit;

if(!$admin_panel->canAccessModule('server_systems') || !$admin_panel->hasPermission('manage_systems'))
{
	$main_content .= '<div class="alert alert-error">Acesso negado. Apenas Administradores (100) e Owner (9999) podem gerenciar sistemas do servidor.</div>';
	return;
}

$featureCatalog = array(
	'autoloot' => array(
		'name' => 'AutoLoot System',
		'cmd' => '!autoloot',
		'desc' => 'Coleta automática de itens configurados e moedas direto para a backpack.'
	),
	'coin_converter' => array(
		'name' => 'Conversor de Moedas (1 clique)',
		'cmd' => 'Usar moeda',
		'desc' => 'Converte 100 Gold <-> 1 Platinum <-> 1 Crystal ao usar a pilha de moedas.'
	),
	'reward_chest' => array(
		'name' => 'Reward Chest (Bosses)',
		'cmd' => 'Depot / Corpo',
		'desc' => 'Loot individual proporcional por dano, tank e cura em bosses especiais.'
	),
	'daily_reward' => array(
		'name' => 'Daily Reward / Streak',
		'cmd' => '!daily',
		'desc' => 'Recompensa diária progressiva (Dias 1 a 7) com stamina, treino e XP boost.'
	),
	'task_system' => array(
		'name' => 'Task System com Contador',
		'cmd' => '!task',
		'desc' => '34 missões de caça até Lv 400+ com XP dinâmico pelo stage, bônus de 1ª conclusão, Ranks e Bosses.'
	),
	'progression_contracts' => array(
		'name' => 'Contratos Dinâmicos & Expedição Semanal',
		'cmd' => '!contratos',
		'desc' => '3 contratos diários com 1 reroll/dia e Expedição Semanal de 4 biomas (XP dinâmico + 1 Golden Token semanal).'
	),
	'party_finder' => array(
		'name' => 'Party Finder / LFG',
		'cmd' => '!lfg / !party',
		'desc' => 'Painel in-game para anunciar e procurar grupos por vocação, nível e Shared XP.'
	),
	'online_lottery' => array(
		'name' => 'Loteria Online (2h em 2h)',
		'cmd' => 'Automático',
		'desc' => 'Sorteia 1 jogador online (Lv 20+) a cada 2h com Token + Mystery Box.'
	),
	'happy_hour' => array(
		'name' => 'Happy Hour (+30% XP)',
		'cmd' => '21:00 diário',
		'desc' => 'Ativa +30% de Experiência global por 1 hora todos os dias às 21:00.'
	)
);

// Garante que as tabelas de controle existem no banco
try
{
	$SQL->exec("
		CREATE TABLE IF NOT EXISTS `server_features` (
			`feature_key` VARCHAR(64) NOT NULL,
			`enabled` TINYINT(1) NOT NULL DEFAULT 1,
			`updated_by` VARCHAR(64) NOT NULL DEFAULT '',
			`updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
			PRIMARY KEY (`feature_key`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
	");

	$SQL->exec("
		CREATE TABLE IF NOT EXISTS `server_control_requests` (
			`id` INT NOT NULL AUTO_INCREMENT,
			`action` VARCHAR(32) NOT NULL,
			`requested_by` VARCHAR(64) NOT NULL DEFAULT '',
			`status` VARCHAR(16) NOT NULL DEFAULT 'pending',
			`requested_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
			`processed_at` TIMESTAMP NULL DEFAULT NULL,
			PRIMARY KEY (`id`),
			KEY `idx_status` (`status`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
	");

	$seedStmt = $SQL->prepare("INSERT IGNORE INTO `server_features` (`feature_key`, `enabled`, `updated_by`) VALUES (?, 1, 'system')");
	foreach($featureCatalog as $fKey => $fInfo)
		$seedStmt->execute(array($fKey));
}
catch(PDOException $e)
{
	$main_content .= '<div class="admin-alert error">Erro ao inicializar tabelas de controle: ' . htmlspecialchars($e->getMessage()) . '</div>';
}

$feedback = '';
$feedbackType = 'success';
$flashNotice = AdminPanel::consumeFlash();

if($_SERVER['REQUEST_METHOD'] === 'POST')
{
	if(!AdminPanel::validateCSRFToken())
	{
		$feedback = 'Token de segurança inválido. Recarregue a página e tente novamente.';
		$feedbackType = 'error';
	}
	else
	{
		$postAction = isset($_POST['sys_action']) ? (string)$_POST['sys_action'] : '';
		$adminName = $account_logged->getName();

		if($postAction === 'toggle_feature')
		{
			$featureKey = isset($_POST['feature_key']) ? (string)$_POST['feature_key'] : '';
			$newState = (isset($_POST['new_state']) && (int)$_POST['new_state'] === 1) ? 1 : 0;

			if(isset($featureCatalog[$featureKey]))
			{
				try
				{
					$stmt = $SQL->prepare("
						INSERT INTO `server_features` (`feature_key`, `enabled`, `updated_by`)
						VALUES (?, ?, ?)
						ON DUPLICATE KEY UPDATE `enabled` = VALUES(`enabled`), `updated_by` = VALUES(`updated_by`), `updated_at` = NOW()
					");
					$stmt->execute(array($featureKey, $newState, $adminName));

					$stateLabel = $newState === 1 ? 'ATIVADO' : 'DESATIVADO';
					$feedback = 'Sistema "' . $featureCatalog[$featureKey]['name'] . '" marcado como ' . $stateLabel . '. O servidor aplica automaticamente em até 10 segundos (ou imediatamente ao reiniciar).';
					$feedbackType = 'success';
				}
				catch(PDOException $e)
				{
					$feedback = 'Erro ao atualizar sistema: ' . $e->getMessage();
					$feedbackType = 'error';
				}
			}
		}
		elseif($postAction === 'broadcast_message')
		{
			$msg = trim((string)(isset($_POST['broadcast_text']) ? $_POST['broadcast_text'] : ''));
			if($msg === '')
			{
				$feedback = 'Digite a mensagem que deseja enviar aos jogadores.';
				$feedbackType = 'error';
			}
			else
			{
				try
				{
					$col = $SQL->query("SHOW COLUMNS FROM `server_control_requests` LIKE 'payload'")->fetch();
					if(!$col)
						$SQL->query("ALTER TABLE `server_control_requests` ADD COLUMN `payload` TEXT NULL AFTER `action`");

					$stmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES ('broadcast', ?, ?, 'pending')");
					$stmt->execute(array('[Admin] ' . $msg, $adminName));
					AdminPanel::logAction($account_logged->getId(), 'SERVER_BROADCAST', 'Broadcast enviado: ' . $msg);
					$feedback = 'Comunicado global agendado! Será exibido para todos os jogadores online em até 10 segundos.';
					$feedbackType = 'success';
				}
				catch(PDOException $e)
				{
					$feedback = 'Erro ao enviar comunicado: ' . $e->getMessage();
					$feedbackType = 'error';
				}
			}
		}
		elseif($postAction === 'restart_server')
		{
			try
			{
				$pendingCheck = $SQL->query("SELECT COUNT(*) AS total FROM `server_control_requests` WHERE `action` = 'restart' AND `status` = 'pending'")->fetch();
				if($pendingCheck && (int)$pendingCheck['total'] > 0)
				{
					$feedback = 'Já existe uma solicitação de reinicialização pendente aguardando o servidor processar.';
					$feedbackType = 'error';
				}
				else
				{
					$stmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `requested_by`, `status`) VALUES ('restart', ?, 'pending')");
					$stmt->execute(array($adminName));
					$feedback = 'Reinicialização solicitada! O servidor salvará tudo, avisará os jogadores (10s) e reiniciará carregando as configurações atualizadas dos sistemas e do .env.';
					$feedbackType = 'success';
				}
			}
			catch(PDOException $e)
			{
				$feedback = 'Erro ao solicitar reinicialização: ' . $e->getMessage();
				$feedbackType = 'error';
			}
		}
	}

	$bg = $feedbackType === 'success' ? '#e7f6ec' : '#fdecea';
	$bd = $feedbackType === 'success' ? '#2e7d32' : '#c62828';
	$flashHtml = '<div style="padding: 12px 14px; margin-bottom: 14px; border-radius: 6px; background: ' . $bg . '; border: 1px solid ' . $bd . '; color: #1f2937;"><b>' . htmlspecialchars($feedback) . '</b></div>';
	AdminPanel::redirectWithFlash('?subtopic=adminpanel&admin_module=server_systems', $flashHtml);
}

// Carrega estado atual dos sistemas
$featureStates = array();
try
{
	$rows = $SQL->query("SELECT `feature_key`, `enabled`, `updated_by`, `updated_at` FROM `server_features`")->fetchAll();
	foreach($rows as $row)
		$featureStates[$row['feature_key']] = $row;
}
catch(PDOException $e) {}

// Carrega ultimas solicitacoes de restart
$recentControls = array();
try
{
	$recentControls = $SQL->query("SELECT `id`, `action`, `requested_by`, `status`, `requested_at`, `processed_at` FROM `server_control_requests` ORDER BY `id` DESC LIMIT 6")->fetchAll();
}
catch(PDOException $e) {}

$csrfToken = AdminPanel::getCSRFToken();

$main_content .= '<div class="admin-container">' . $flashNotice;

if($feedback !== '')
{
	$bg = $feedbackType === 'success' ? '#e7f6ec' : '#fdecea';
	$bd = $feedbackType === 'success' ? '#2e7d32' : '#c62828';
	$main_content .= '<div style="padding: 12px 14px; margin-bottom: 14px; border-radius: 6px; background: ' . $bg . '; border: 1px solid ' . $bd . '; color: #1f2937;"><b>' . htmlspecialchars($feedback) . '</b></div>';
}

$main_content .= '
<table border="0" cellspacing="1" cellpadding="6" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '">
		<td class="white" colspan="4"><b>Sistemas do Jogo — Ativar / Desativar com 1 Clique</b></td>
	</tr>
	<tr bgcolor="' . $config['site']['darkborder'] . '">
		<td colspan="4">Alterações são sincronizadas com o servidor a cada <b>10 segundos</b> automaticamente, ou de imediato ao clicar em <b>Reiniciar Servidor</b> abaixo.</td>
	</tr>
	<tr bgcolor="' . $config['site']['vdarkborder'] . '">
		<td class="white" width="24%"><b>Sistema</b></td>
		<td class="white" width="42%"><b>Descrição</b></td>
		<td class="white" width="16%" align="center"><b>Status</b></td>
		<td class="white" width="18%" align="center"><b>Ação</b></td>
	</tr>';

$idx = 0;
foreach($featureCatalog as $fKey => $fInfo)
{
	$idx++;
	$row = isset($featureStates[$fKey]) ? $featureStates[$fKey] : array('enabled' => 1, 'updated_by' => 'system', 'updated_at' => '-');
	$isEnabled = ((int)$row['enabled'] === 1);
	$bgcolor = ($idx % 2 === 0) ? $config['site']['darkborder'] : $config['site']['lightborder'];

	$badge = $isEnabled
		? '<span style="display:inline-block;padding:3px 9px;border-radius:12px;background:#2e7d32;color:#fff;font-weight:bold;font-size:11px;">ATIVADO</span>'
		: '<span style="display:inline-block;padding:3px 9px;border-radius:12px;background:#c62828;color:#fff;font-weight:bold;font-size:11px;">DESATIVADO</span>';

	$btnLabel = $isEnabled ? 'Desativar' : 'Ativar';
	$btnBg = $isEnabled ? '#b71c1c' : '#1b5e20';
	$nextState = $isEnabled ? 0 : 1;

	$main_content .= '
	<tr bgcolor="' . $bgcolor . '">
		<td><b>' . htmlspecialchars($fInfo['name']) . '</b><br><small>Comando: <code>' . htmlspecialchars($fInfo['cmd']) . '</code></small></td>
		<td>' . htmlspecialchars($fInfo['desc']) . '<br><small style="color:#555;">Última atualização: ' . htmlspecialchars((string)$row['updated_at']) . ' (' . htmlspecialchars((string)$row['updated_by']) . ')</small></td>
		<td align="center">' . $badge . '</td>
		<td align="center">
			<form method="post" action="?subtopic=adminpanel&amp;admin_module=server_systems" style="margin:0;">
				<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
				<input type="hidden" name="sys_action" value="toggle_feature">
				<input type="hidden" name="feature_key" value="' . htmlspecialchars($fKey) . '">
				<input type="hidden" name="new_state" value="' . $nextState . '">
				<button type="submit" style="cursor:pointer;padding:6px 14px;border:none;border-radius:4px;background:' . $btnBg . ';color:#fff;font-weight:bold;">' . $btnLabel . '</button>
			</form>
		</td>
	</tr>';
}

$main_content .= '
</table>
<br>

<table border="0" cellspacing="1" cellpadding="6" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '">
		<td class="white"><b>Comunicado Global In-Game (Broadcast)</b></td>
	</tr>
	<tr bgcolor="' . $config['site']['lightborder'] . '">
		<td>
			Envie um aviso global para todos os jogadores online no servidor (exibido em vermelho/aviso em até 10 segundos).<br><br>
			<form method="post" action="?subtopic=adminpanel&amp;admin_module=server_systems" style="display:flex;gap:8px;flex-wrap:wrap;align-items:center;margin:0;">
				<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
				<input type="hidden" name="sys_action" value="broadcast_message">
				<input type="text" name="broadcast_text" maxlength="220" placeholder="Digite a mensagem global para os jogadores..." class="form-control" style="flex:1;min-width:260px;" required>
				<button type="submit" class="btn btn-primary">Enviar Broadcast</button>
			</form>
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="6" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '">
		<td class="white"><b>Controle do Servidor &amp; Recarga do .env</b></td>
	</tr>
	<tr bgcolor="' . $config['site']['lightborder'] . '">
		<td>
			Ao clicar em <b>Reiniciar Servidor</b>, o servidor de jogo envia um aviso global de <b>10 segundos</b>, salva todos os jogadores/casas com segurança e reinicia automaticamente via Docker — recarregando todos os scripts, os toggles acima e as alterações feitas no arquivo <code>.env</code>.<br><br>
			<form method="post" action="?subtopic=adminpanel&amp;admin_module=server_systems" onsubmit="return confirm(\'Tem certeza que deseja salvar e reiniciar o servidor de jogo agora? Todos os jogadores receberão um aviso de 10 segundos.\');" style="margin:0;">
				<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
				<input type="hidden" name="sys_action" value="restart_server">
				<button type="submit" style="cursor:pointer;padding:9px 18px;border:none;border-radius:5px;background:#d84315;color:#fff;font-weight:bold;font-size:13px;">&#x21bb; Reiniciar Servidor Agora</button>
			</form>
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="5" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '">
		<td class="white" colspan="5"><b>Histórico Recente de Reinicializações</b></td>
	</tr>
	<tr bgcolor="' . $config['site']['vdarkborder'] . '">
		<td class="white" width="8%"><b>#</b></td>
		<td class="white" width="16%"><b>Ação</b></td>
		<td class="white" width="22%"><b>Solicitado por</b></td>
		<td class="white" width="18%"><b>Status</b></td>
		<td class="white"><b>Horário</b></td>
	</tr>';

if(empty($recentControls))
{
	$main_content .= '<tr bgcolor="' . $config['site']['lightborder'] . '"><td colspan="5">Nenhuma reinicialização solicitada ainda pelo painel.</td></tr>';
}
else
{
	foreach($recentControls as $cIdx => $ctrl)
	{
		$cBg = ($cIdx % 2 === 0) ? $config['site']['lightborder'] : $config['site']['darkborder'];
		$statusBadge = $ctrl['status'] === 'done'
			? '<b style="color:#2e7d32;">Executado</b>'
			: '<b style="color:#e65100;">Pendente...</b>';
		$main_content .= '
		<tr bgcolor="' . $cBg . '">
			<td>' . (int)$ctrl['id'] . '</td>
			<td>' . htmlspecialchars((string)$ctrl['action']) . '</td>
			<td>' . htmlspecialchars((string)$ctrl['requested_by']) . '</td>
			<td>' . $statusBadge . '</td>
			<td>' . htmlspecialchars((string)$ctrl['requested_at']) . ($ctrl['processed_at'] ? ' &rarr; ' . htmlspecialchars((string)$ctrl['processed_at']) : '') . '</td>
		</tr>';
	}
}

$main_content .= '</table></div>';
?>
