<?php
if(!defined('INITIALIZED'))
	exit;

AdminPanel::ensureTutorHistoryTable();
$SQL->query("CREATE TABLE IF NOT EXISTS z_tutor_weekly_salary (
	account_id INT NOT NULL,
	account_name VARCHAR(32) NOT NULL,
	week_key VARCHAR(10) NOT NULL,
	seconds_online INT UNSIGNED NOT NULL DEFAULT 0,
	paid TINYINT(1) NOT NULL DEFAULT 0,
	coins_paid INT UNSIGNED NOT NULL DEFAULT 0,
	updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
	PRIMARY KEY (account_id, week_key)
) ENGINE=InnoDB");
$SQL->query("CREATE TABLE IF NOT EXISTS z_tutor_salary_history (
	id INT AUTO_INCREMENT PRIMARY KEY,
	account_id INT NOT NULL,
	account_name VARCHAR(32) NOT NULL,
	week_key VARCHAR(10) NOT NULL,
	seconds_online INT UNSIGNED NOT NULL,
	coins_paid INT UNSIGNED NOT NULL,
	paid_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
	INDEX idx_tutor_salary_account(account_id),
	INDEX idx_tutor_salary_week(week_key)
) ENGINE=InnoDB");
$csrf_token = AdminPanel::getCSRFToken();
$notice = '';
$actor_level = $admin_panel->getPermissionLevel();

if($_SERVER['REQUEST_METHOD'] === 'POST')
{
	if(!AdminPanel::validateCSRFToken())
	{
		$notice = '<div class="alert alert-error">Token CSRF inválido.</div>';
	}
	elseif($actor_level < AdminPanel::PERM_ADMIN)
	{
		$notice = '<div class="alert alert-error">Apenas GM, Admin ou Dono podem gerenciar Tutores.</div>';
	}
	else
	{
		$account_id = (int)$_POST['account_id'];
		$tutor_action = isset($_POST['tutor_action']) ? (string)$_POST['tutor_action'] : '';
		$reason = trim((string)$_POST['reason']);

		if($reason === '')
		{
			$notice = '<div class="alert alert-error">Informe o motivo da alteração.</div>';
		}
		elseif(!in_array($tutor_action, array('promote', 'demote'), true))
		{
			$notice = '<div class="alert alert-error">Ação inválida.</div>';
		}
		else
		{
			try
			{
				$target = $SQL->query('SELECT id, name, type, page_access FROM accounts WHERE id = ' . $account_id . ' LIMIT 1')->fetch();
				if(!$target)
				{
					$notice = '<div class="alert alert-error">Conta não encontrada.</div>';
				}
				elseif(AdminPanel::isOwnerAccount((int)$target['id'], (string)$target['name']))
				{
					$notice = '<div class="alert alert-error">O Administrador Dono não pode ser convertido em Tutor.</div>';
				}
				elseif((int)$target['page_access'] >= AdminPanel::PERM_ADMIN)
				{
					$notice = '<div class="alert alert-error">Contas Staff não podem ser convertidas em Tutor.</div>';
				}
				else
				{
					if($tutor_action === 'promote')
					{
						if((int)$target['type'] !== 1)
						{
							$notice = '<div class="alert alert-error">Somente jogador comum pode ser promovido a Tutor.</div>';
						}
						else
						{
							$SQL->query('UPDATE accounts SET type = 2 WHERE id = ' . $account_id);
							$SQL->query('UPDATE players SET group_id = 4 WHERE account_id = ' . $account_id);
							$SQL->query("INSERT INTO z_admin_tutor_history (account_id, account_name, action, reason, staff_account_id, staff_name) VALUES (" .
								$account_id . ", " . $SQL->quote($target['name']) . ", 'promote', " . $SQL->quote($reason) . ", " .
								(int)$account_logged->getId() . ", " . $SQL->quote($account_logged->getName()) . ");");
							AdminPanel::logAction($account_logged->getId(), 'PROMOTE_TUTOR', 'Tutor promovido: ' . $target['name'] . '. Motivo: ' . $reason, $account_id, true);
							$notice = '<div class="alert alert-success">' . htmlspecialchars($target['name']) . ' foi promovido a Tutor.</div>';
						}
					}
					else
					{
						if((int)$target['type'] !== 2)
						{
							$notice = '<div class="alert alert-error">Somente Tutor ativo pode ser demovido.</div>';
						}
						else
						{
							$SQL->query('UPDATE accounts SET type = 1 WHERE id = ' . $account_id);
							$SQL->query('UPDATE players SET group_id = 1 WHERE account_id = ' . $account_id);
							$SQL->query("INSERT INTO z_admin_tutor_history (account_id, account_name, action, reason, staff_account_id, staff_name) VALUES (" .
								$account_id . ", " . $SQL->quote($target['name']) . ", 'demote', " . $SQL->quote($reason) . ", " .
								(int)$account_logged->getId() . ", " . $SQL->quote($account_logged->getName()) . ");");
							AdminPanel::logAction($account_logged->getId(), 'DEMOTE_TUTOR', 'Tutor removido: ' . $target['name'] . '. Motivo: ' . $reason, $account_id, true);
							$notice = '<div class="alert alert-success">' . htmlspecialchars($target['name']) . ' deixou de ser Tutor.</div>';
						}
					}
				}
			}
			catch(PDOException $e)
			{
				AdminPanel::logAction($account_logged->getId(), 'TUTOR_CHANGE_ERROR', 'Erro ao alterar Tutor: ' . $account_id, $account_id, false);
				$notice = '<div class="alert alert-error">Não foi possível alterar o cargo Tutor.</div>';
			}
		}
	}
}

$search = isset($_GET['search']) ? trim((string)$_GET['search']) : '';
$status_filter = isset($_GET['status_filter']) ? (string)$_GET['status_filter'] : 'all';

$main_content .= '<div class="admin-container"><div class="admin-header"><h1>Tutores</h1><p class="subtitle">Comunidade que ajuda jogadores sem receber poderes de staff</p></div><div class="admin-content">' . $notice;
$main_content .= '<div class="alert alert-info">Benefícios: canal Tutor, destaque no Help, mute/unmute limitado a jogadores comuns e acesso ao canal de ajuda. Sem teleportes, bans, criação de itens, ghost ou comandos staff.</div>';
$main_content .= '<form method="GET" class="search-box" style="margin-bottom:20px"><input type="hidden" name="subtopic" value="adminpanel"><input type="hidden" name="admin_module" value="tutors"><input name="search" value="' . htmlspecialchars($search) . '" placeholder="Buscar conta ou personagem..." class="form-control"><select name="status_filter" class="form-control-small"><option value="all"' . ($status_filter === 'all' ? ' selected' : '') . '>Todos</option><option value="active"' . ($status_filter === 'active' ? ' selected' : '') . '>Ativos</option><option value="former"' . ($status_filter === 'former' ? ' selected' : '') . '>Ex-Tutores</option></select><button class="btn btn-secondary">Filtrar</button></form>';

$main_content .= '<div class="table-section"><h2>Contas e status</h2><table class="admin-table"><thead><tr><th>Conta</th><th>Personagens</th><th>Status Tutor</th><th>Benefícios atuais</th><th>Ação</th></tr></thead><tbody>';

try
{
	$where = ' WHERE 1=1';
	if($search !== '')
	{
		$s = $SQL->quote('%' . $search . '%');
		$where .= ' AND (a.name LIKE ' . $s . ' OR EXISTS (SELECT 1 FROM players p0 WHERE p0.account_id = a.id AND p0.name LIKE ' . $s . '))';
	}
	if($status_filter === 'active')
		$where .= ' AND a.type = 2';
	elseif($status_filter === 'former')
		$where .= ' AND EXISTS (SELECT 1 FROM z_admin_tutor_history h WHERE h.account_id = a.id) AND a.type <> 2';

	$accounts = $SQL->query('SELECT a.id, a.name, a.type, a.page_access,
		GROUP_CONCAT(CONCAT(p.name, " [", CASE p.group_id WHEN 4 THEN "Tutor" WHEN 3 THEN "GOD" WHEN 2 THEN "gamemaster" ELSE "player" END, "]") SEPARATOR ", ") AS characters
		FROM accounts a LEFT JOIN players p ON p.account_id = a.id' . $where . '
		GROUP BY a.id, a.name, a.type, a.page_access ORDER BY (a.type=2) DESC, a.name ASC LIMIT 300')->fetchAll();

	if(!empty($accounts))
	{
		foreach($accounts as $account)
		{
			$is_owner = AdminPanel::isOwnerAccount((int)$account['id'], (string)$account['name']);
			$is_tutor = (int)$account['type'] === 2;
			$status = $is_tutor ? '<span class="tutor-status active">Tutor ativo</span>' : '<span class="tutor-status former">Não é Tutor</span>';
			$benefits = $is_tutor ? 'Canal Tutor, Help destacado, mute/unmute no Help' : '-';
			$control = '<span class="status-error">Protegido</span>';

			if(!$is_owner && (int)$account['page_access'] < AdminPanel::PERM_ADMIN)
			{
				$action = $is_tutor ? 'demote' : 'promote';
				$button = $is_tutor ? 'Remover Tutor' : 'Promover a Tutor';
				$control = '<form method="POST" class="staff-form">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '">
					<input type="hidden" name="account_id" value="' . (int)$account['id'] . '">
					<input type="hidden" name="tutor_action" value="' . $action . '">
					<input name="reason" type="text" maxlength="255" placeholder="Motivo obrigatório" class="form-control-small" required>
					<button type="submit" class="btn btn-secondary" onclick="return confirm(\'Confirmar alteração do cargo Tutor?\')">' . $button . '</button>
				</form>';
			}

			$main_content .= '<tr><td><strong>' . htmlspecialchars($account['name']) . '</strong></td><td>' . htmlspecialchars($account['characters'] ?: '-') . '</td><td>' . $status . '</td><td>' . htmlspecialchars($benefits) . '</td><td>' . $control . '</td></tr>';
		}
	}
	else
	{
		$main_content .= '<tr><td colspan="5" class="text-center">Nenhuma conta encontrada.</td></tr>';
	}
}
catch(PDOException $e)
{
	$main_content .= '<tr><td colspan="5" class="alert alert-error">Erro ao carregar Tutores.</td></tr>';
}
$main_content .= '</tbody></table></div>';

$main_content .= '<div class="table-section"><h2>Salário semanal dos Tutores</h2><p>Meta: 30 horas acumuladas na semana. Pagamento: 25 Premium Coins no domingo às 23:50.</p><table class="admin-table"><thead><tr><th>Conta</th><th>Tempo acumulado</th><th>Meta</th><th>Pagamento</th></tr></thead><tbody>';
try
{
	$week_key = date('Y-W');
	$salary_rows = $SQL->query("SELECT w.account_name, w.seconds_online, w.paid, w.coins_paid FROM z_tutor_weekly_salary w WHERE w.week_key = " . $SQL->quote($week_key) . " ORDER BY w.seconds_online DESC")->fetchAll();
	if(!empty($salary_rows))
	{
		foreach($salary_rows as $row)
		{
			$hours = floor((int)$row['seconds_online'] / 3600);
			$minutes = floor(((int)$row['seconds_online'] % 3600) / 60);
			$progress = $row['seconds_online'] >= 108000 ? '<span class="status-success">Meta atingida</span>' : '<span class="status-error">Em progresso</span>';
			$payment = $row['paid'] ? 'Pago: ' . (int)$row['coins_paid'] . ' coins' : 'Pendente';
			$main_content .= '<tr><td><strong>' . htmlspecialchars($row['account_name']) . '</strong></td><td>' . $hours . 'h ' . $minutes . 'm</td><td>' . $progress . '</td><td>' . $payment . '</td></tr>';
		}
	}
	else
	{
		$main_content .= '<tr><td colspan="4" class="text-center">Nenhum tempo registrado nesta semana.</td></tr>';
	}
}
catch(PDOException $e)
{
	$main_content .= '<tr><td colspan="4" class="alert alert-error">Erro ao carregar salário semanal.</td></tr>';
}
$main_content .= '</tbody></table></div>';

$main_content .= '<div class="table-section"><h2>Pagamentos semanais realizados</h2><table class="admin-table"><thead><tr><th>Conta</th><th>Semana</th><th>Tempo online</th><th>Coins pagas</th><th>Data</th></tr></thead><tbody>';
try
{
	$salary_history = $SQL->query('SELECT account_name, week_key, seconds_online, coins_paid, paid_at FROM z_tutor_salary_history ORDER BY paid_at DESC LIMIT 300')->fetchAll();
	if(!empty($salary_history))
	{
		foreach($salary_history as $row)
		{
			$hours = floor((int)$row['seconds_online'] / 3600);
			$minutes = floor(((int)$row['seconds_online'] % 3600) / 60);
			$main_content .= '<tr><td><strong>' . htmlspecialchars($row['account_name']) . '</strong></td><td>' . htmlspecialchars($row['week_key']) . '</td><td>' . $hours . 'h ' . $minutes . 'm</td><td>' . (int)$row['coins_paid'] . '</td><td>' . htmlspecialchars(date('d/m/Y H:i', strtotime($row['paid_at']))) . '</td></tr>';
		}
	}
	else
	{
		$main_content .= '<tr><td colspan="5" class="text-center">Nenhum pagamento registrado.</td></tr>';
	}
}
catch(PDOException $e)
{
	$main_content .= '<tr><td colspan="5" class="alert alert-error">Erro ao carregar pagamentos.</td></tr>';
}
$main_content .= '</tbody></table></div>';

$main_content .= '<div class="table-section"><h2>Histórico completo</h2><table class="admin-table"><thead><tr><th>Conta</th><th>Ação</th><th>Motivo</th><th>Staff responsável</th><th>Data</th></tr></thead><tbody>';
try
{
	$history = $SQL->query('SELECT account_name, action, reason, staff_name, created_at FROM z_admin_tutor_history ORDER BY created_at DESC LIMIT 300')->fetchAll();
	if(!empty($history))
	{
		foreach($history as $row)
		{
			$action_label = $row['action'] === 'promote' ? '<span class="status-success">Promovido</span>' : '<span class="status-error">Demovido</span>';
			$main_content .= '<tr><td><strong>' . htmlspecialchars($row['account_name']) . '</strong></td><td>' . $action_label . '</td><td>' . htmlspecialchars($row['reason']) . '</td><td>' . htmlspecialchars($row['staff_name']) . '</td><td>' . htmlspecialchars(date('d/m/Y H:i', strtotime($row['created_at']))) . '</td></tr>';
		}
	}
	else
	{
		$main_content .= '<tr><td colspan="5" class="text-center">Nenhuma alteração registrada.</td></tr>';
	}
}
catch(PDOException $e)
{
	$main_content .= '<tr><td colspan="5" class="alert alert-error">Erro ao carregar histórico.</td></tr>';
}
$main_content .= '</tbody></table></div></div></div>';
?>
