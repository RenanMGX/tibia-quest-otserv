<?php
if(!defined('INITIALIZED'))
	exit;

if(!$admin_panel->canAccessModule('seasonal_events') || !$admin_panel->hasPermission('manage_events'))
{
	$main_content .= '<div class="alert alert-error">Acesso negado. Apenas Administradores (100) e Owner (9999) podem gerenciar eventos sazonais.</div>';
	return;
}

SeasonalEvents::ensureSchema($SQL);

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
		$postAction = isset($_POST['seasonal_action']) ? (string)$_POST['seasonal_action'] : 'set_mode';
		$adminName = $account_logged->getName();

		if($postAction === 'restart_server')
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
					AdminPanel::logAction($account_logged->getId(), 'seasonal_restart_server', 'Reinicialização solicitada pelo módulo Eventos Sazonais');
					$feedback = 'Reinicialização solicitada! O servidor avisará os jogadores (10s), salvará tudo e reiniciará o container automaticamente.';
					$feedbackType = 'success';
				}
			}
			catch(PDOException $e)
			{
				$feedback = 'Erro ao solicitar reinicialização: ' . $e->getMessage();
				$feedbackType = 'error';
			}
		}
		else
		{
			$eventKey = isset($_POST['event_key']) ? (string)$_POST['event_key'] : '';
			$newMode = isset($_POST['new_mode']) ? (string)$_POST['new_mode'] : '';
			$restartAfter = isset($_POST['restart_after']) && $_POST['restart_after'] === '1';
			$catalog = SeasonalEvents::getCatalog();

			if(isset($catalog[$eventKey]) && in_array($newMode, array('auto', 'forced_on', 'forced_off'), true))
			{
				try
				{
					SeasonalEvents::setEventMode($SQL, $eventKey, $newMode, $adminName);
					AdminPanel::logAction($account_logged->getId(), 'seasonal_event_' . $newMode, 'Evento: ' . $eventKey . ' -> ' . $newMode);

					if($newMode === 'forced_on')
						$feedback = 'Evento "' . $catalog[$eventKey]['name'] . '" INICIADO manualmente! Qualquer outro evento ativo foi encerrado automaticamente (apenas 1 evento por vez). O site já está no tema e o servidor aplicará em até 10 segundos.';
					elseif($newMode === 'forced_off')
						$feedback = 'Evento "' . $catalog[$eventKey]['name'] . '" FINALIZADO manualmente! O tema do site foi removido e o servidor encerrará em até 10 segundos.';
					else
						$feedback = 'Evento "' . $catalog[$eventKey]['name'] . '" voltou para o Modo Automático (calendário).';

					if($restartAfter)
					{
						$pendingCheck = $SQL->query("SELECT COUNT(*) AS total FROM `server_control_requests` WHERE `action` = 'restart' AND `status` = 'pending'")->fetch();
						if(!$pendingCheck || (int)$pendingCheck['total'] === 0)
						{
							$stmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `requested_by`, `status`) VALUES ('restart', ?, 'pending')");
							$stmt->execute(array($adminName));
							$feedback .= ' Reinicialização do servidor agendada (aviso de 10s + saveServer + restart do Docker).';
						}
					}

					$feedbackType = 'success';
				}
				catch(PDOException $e)
				{
					$feedback = 'Erro ao atualizar evento sazonal: ' . $e->getMessage();
					$feedbackType = 'error';
				}
			}
		}
	}

	$bg = $feedbackType === 'success' ? '#e7f6ec' : '#fdecea';
	$bd = $feedbackType === 'success' ? '#2e7d32' : '#c62828';
	$flashHtml = '<div style="padding: 12px 14px; margin-bottom: 14px; border-radius: 6px; background: ' . $bg . '; border: 1px solid ' . $bd . '; color: #1f2937;"><b>' . htmlspecialchars($feedback) . '</b></div>';
	AdminPanel::redirectWithFlash('?subtopic=adminpanel&admin_module=seasonal_events', $flashHtml);
}

$states = SeasonalEvents::getStates($SQL);
$activeEvent = SeasonalEvents::getActiveEvent($SQL);
$csrfToken = AdminPanel::getCSRFToken();

$main_content .= '<div class="admin-container">' . $flashNotice;

if($feedback !== '')
{
	$bg = $feedbackType === 'success' ? '#e7f6ec' : '#fdecea';
	$bd = $feedbackType === 'success' ? '#2e7d32' : '#c62828';
	$main_content .= '<div style="padding: 12px 14px; margin-bottom: 14px; border-radius: 6px; background: ' . $bg . '; border: 1px solid ' . $bd . '; color: #1f2937;"><b>' . htmlspecialchars($feedback) . '</b></div>';
}

$activeSummary = $activeEvent
	? '<span style="color:#1b5e20;font-weight:bold;">' . htmlspecialchars($activeEvent['info']['name']) . ' (ATIVO no site e no jogo)</span>'
	: '<span style="color:#555;">Nenhum evento sazonal ativo no momento (tema padrão).</span>';

$main_content .= '
<table border="0" cellspacing="1" cellpadding="6" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '">
		<td class="white" colspan="4"><b>Eventos Sazonais (Natal &amp; Ano Novo) — Controle Automático e Manual</b></td>
	</tr>
	<tr bgcolor="' . $config['site']['darkborder'] . '">
		<td colspan="4">
			Os eventos sazonais iniciam e terminam <b>automaticamente</b> nas datas programadas (alguns dias antes e depois da data comemorativa), alterando o <b>tema do site</b> e ativando <b>bônus de XP, decoração nas cidades, NPCs e recompensas diárias no jogo</b>.<br>
			<b>Regra de exclusividade:</b> apenas <b>1 evento sazonal</b> pode ficar ativo por vez — ao iniciar um evento manualmente, qualquer outro evento ativo é encerrado automaticamente.<br>
			Para testes, use os botões <b>Iniciar Agora (Teste)</b> ou <b>Finalizar Agora</b>. O site muda imediatamente e o servidor sincroniza em até <b>10 segundos</b>.<br>
			<div style="margin-top:6px;"><b>Estado atual:</b> ' . $activeSummary . '</div>
		</td>
	</tr>
	<tr bgcolor="' . $config['site']['vdarkborder'] . '">
		<td class="white" width="22%"><b>Evento</b></td>
		<td class="white" width="38%"><b>Período, Bônus &amp; Recompensas</b></td>
		<td class="white" width="16%" align="center"><b>Status / Modo</b></td>
		<td class="white" width="24%" align="center"><b>Controle (Testes / Auto)</b></td>
	</tr>';

$idx = 0;
foreach($states as $key => $st)
{
	$idx++;
	$info = $st['info'];
	$bgcolor = ($idx % 2 === 0) ? $config['site']['darkborder'] : $config['site']['lightborder'];

	$statusBadge = $st['active']
		? '<span style="display:inline-block;padding:3px 9px;border-radius:12px;background:#2e7d32;color:#fff;font-weight:bold;font-size:11px;">ATIVO</span>'
		: '<span style="display:inline-block;padding:3px 9px;border-radius:12px;background:#6b7280;color:#fff;font-weight:bold;font-size:11px;">INATIVO</span>';

	if($st['mode'] === 'forced_on')
		$modeLabel = '<span style="color:#b45309;font-weight:bold;font-size:11px;">Manual (Forçado ON)</span>';
	elseif($st['mode'] === 'forced_off')
		$modeLabel = '<span style="color:#b91c1c;font-weight:bold;font-size:11px;">Manual (Forçado OFF)</span>';
	else
		$modeLabel = '<span style="color:#1d4ed8;font-weight:bold;font-size:11px;">Automático (Calendário)</span>';

	$main_content .= '
	<tr bgcolor="' . $bgcolor . '">
		<td>
			<b>' . htmlspecialchars($info['name']) . '</b><br>
			<small>Comando in-game: <code>' . htmlspecialchars($info['command']) . '</code></small>
		</td>
		<td>
			<b>Período automático:</b> ' . htmlspecialchars($info['period_label']) . '<br>
			<b>Bônus no jogo:</b> +' . (int)$info['xp_bonus'] . '% XP global<br>
			<b>Recompensas:</b> <small>' . htmlspecialchars($info['rewards_summary']) . '</small><br>
			<small style="color:#555;">Última alteração: ' . htmlspecialchars($st['updated_at']) . ' (' . htmlspecialchars($st['updated_by']) . ')</small>
		</td>
		<td align="center">
			' . $statusBadge . '<br><br>
			' . $modeLabel . '
		</td>
		<td align="center">
			<div style="display:flex;flex-direction:column;gap:5px;align-items:center;">
				<form method="post" action="?subtopic=adminpanel&amp;admin_module=seasonal_events" style="margin:0;width:100%;">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
					<input type="hidden" name="event_key" value="' . htmlspecialchars($key) . '">
					<input type="hidden" name="new_mode" value="forced_on">
					<button type="submit" style="width:100%;cursor:pointer;padding:5px 10px;border:none;border-radius:4px;background:#1b5e20;color:#fff;font-weight:bold;font-size:12px;">&#9654; Iniciar Agora (Teste)</button>
				</form>
				<form method="post" action="?subtopic=adminpanel&amp;admin_module=seasonal_events" style="margin:0;width:100%;">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
					<input type="hidden" name="event_key" value="' . htmlspecialchars($key) . '">
					<input type="hidden" name="new_mode" value="forced_off">
					<button type="submit" style="width:100%;cursor:pointer;padding:5px 10px;border:none;border-radius:4px;background:#b71c1c;color:#fff;font-weight:bold;font-size:12px;">&#9632; Finalizar Agora</button>
				</form>
				<form method="post" action="?subtopic=adminpanel&amp;admin_module=seasonal_events" style="margin:0;width:100%;">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
					<input type="hidden" name="event_key" value="' . htmlspecialchars($key) . '">
					<input type="hidden" name="new_mode" value="auto">
					<button type="submit" style="width:100%;cursor:pointer;padding:5px 10px;border:none;border-radius:4px;background:#1e40af;color:#fff;font-weight:bold;font-size:12px;">&#x21bb; Modo Automático</button>
				</form>
			</div>
		</td>
	</tr>';
}

$main_content .= '</table>
<br>
<table border="0" cellspacing="1" cellpadding="6" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '">
		<td class="white"><b>Reinicialização Segura do Servidor (Docker)</b></td>
	</tr>
	<tr bgcolor="' . $config['site']['lightborder'] . '">
		<td>
			Após criar ou atualizar scripts Lua/NPCs no servidor (como na primeira instalação dos Eventos Sazonais), é necessário reiniciar o container <code>otserver-game</code> uma vez para carregar os novos scripts.<br>
			Ao clicar abaixo, o servidor envia um <b>aviso global de 10 segundos</b> para os jogadores, executa <b>saveServer()</b> e reinicia automaticamente pelo Docker.<br><br>
			<form method="post" action="?subtopic=adminpanel&amp;admin_module=seasonal_events" onsubmit="return confirm(\'Deseja avisar os jogadores (10s), salvar o servidor e reiniciar o Docker do jogo agora?\');" style="margin:0;">
				<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">
				<input type="hidden" name="seasonal_action" value="restart_server">
				<button type="submit" style="cursor:pointer;padding:9px 18px;border:none;border-radius:5px;background:#d84315;color:#fff;font-weight:bold;font-size:13px;">&#x21bb; Salvar, Avisar Players e Reiniciar Servidor</button>
			</form>
		</td>
	</tr>
</table>
</div>';
?>
