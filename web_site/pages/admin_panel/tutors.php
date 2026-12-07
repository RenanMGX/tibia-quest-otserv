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
$notice = AdminPanel::consumeFlash();
$actor_account_id = (int)$account_logged->getId();
$actor_level = $admin_panel->getPermissionLevel();
$actor_owner = AdminPanel::isOwnerAccount($actor_account_id, $account_logged->getName());

function syncTutorAccountRole($account_id)
{
	global $SQL;

	$account_id = (int)$account_id;
	$account = $SQL->query('SELECT id, name, type, page_access FROM accounts WHERE id = ' . $account_id . ' LIMIT 1')->fetch();
	if(!$account || AdminPanel::isOwnerAccount($account_id, (string)$account['name']))
		return;

	if((int)$account['type'] >= 3 || (int)$account['page_access'] >= AdminPanel::PERM_ADMIN)
		return;

	$tutors = $SQL->query('SELECT COUNT(*) AS total FROM players WHERE account_id = ' . $account_id . ' AND group_id = 4')->fetch();
	if($tutors && (int)$tutors['total'] > 0)
		$SQL->query('UPDATE accounts SET type = 2, page_access = 0 WHERE id = ' . $account_id);
	else
		$SQL->query('UPDATE accounts SET type = 1, page_access = 0 WHERE id = ' . $account_id);
}

if($_SERVER['REQUEST_METHOD'] === 'POST')
{
	if(!AdminPanel::validateCSRFToken())
	{
		$notice = '<div class="alert alert-error">Token CSRF invalido.</div>';
	}
	elseif($actor_level < AdminPanel::PERM_ADMIN)
	{
		$notice = '<div class="alert alert-error">Apenas GM, Administrador ou Administrador Dono podem gerenciar Tutores.</div>';
	}
	else
	{
		$character_id = (int)$_POST['character_id'];
		$tutor_action = isset($_POST['tutor_action']) ? (string)$_POST['tutor_action'] : '';
		$reason = trim((string)$_POST['reason']);

		if($reason === '')
		{
			$notice = '<div class="alert alert-error">Informe o motivo da alteracao.</div>';
		}
		elseif(!in_array($tutor_action, array('promote', 'demote'), true))
		{
			$notice = '<div class="alert alert-error">Acao invalida.</div>';
		}
		else
		{
			try
			{
				$target = $SQL->query('SELECT p.id, p.name, p.account_id, p.group_id,
					a.name AS account_name, a.type AS account_type, a.page_access
					FROM players p JOIN accounts a ON a.id = p.account_id
					WHERE p.id = ' . $character_id . ' LIMIT 1')->fetch();

				if(!$target)
				{
					$notice = '<div class="alert alert-error">Personagem nao encontrado.</div>';
				}
				elseif(AdminPanel::isOwnerAccount((int)$target['account_id'], (string)$target['account_name']) && !$actor_owner)
				{
					$notice = '<div class="alert alert-error">Somente o Administrador Dono pode alterar personagens da conta Dono.</div>';
				}
				elseif((int)$target['group_id'] === 2 || (int)$target['group_id'] === 3 || (int)$target['account_type'] >= 3)
				{
					$notice = '<div class="alert alert-error">Personagens Staff nao podem ser convertidos em Tutor.</div>';
				}
				else
				{
					if($tutor_action === 'promote')
					{
						$SQL->query('UPDATE players SET group_id = 4 WHERE id = ' . $character_id);
						syncTutorAccountRole((int)$target['account_id']);
						$SQL->query("INSERT INTO z_admin_tutor_history (account_id, account_name, action, reason, staff_account_id, staff_name) VALUES (" .
							(int)$target['account_id'] . ", " . $SQL->quote((string)$target['account_name']) . ", 'promote', " . $SQL->quote($reason) . ", " .
							$actor_account_id . ", " . $SQL->quote($account_logged->getName()) . ");");
						AdminPanel::logAction($actor_account_id, 'PROMOTE_TUTOR', 'Tutor promovido: ' . $target['name'] . '. Motivo: ' . $reason, $character_id, true);
						$notice = '<div class="alert alert-success">' . htmlspecialchars($target['name']) . ' foi promovido a Tutor.</div>';
					}
					else
					{
						if((int)$target['group_id'] !== 4)
						{
							$notice = '<div class="alert alert-error">Somente Tutor ativo pode ser rebaixado.</div>';
						}
						else
						{
							$SQL->query('UPDATE players SET group_id = 1 WHERE id = ' . $character_id);
							syncTutorAccountRole((int)$target['account_id']);
							$SQL->query("INSERT INTO z_admin_tutor_history (account_id, account_name, action, reason, staff_account_id, staff_name) VALUES (" .
								(int)$target['account_id'] . ", " . $SQL->quote((string)$target['account_name']) . ", 'demote', " . $SQL->quote($reason) . ", " .
								$actor_account_id . ", " . $SQL->quote($account_logged->getName()) . ");");
							AdminPanel::logAction($actor_account_id, 'DEMOTE_TUTOR', 'Tutor removido: ' . $target['name'] . '. Motivo: ' . $reason, $character_id, true);
							$notice = '<div class="alert alert-success">' . htmlspecialchars($target['name']) . ' deixou de ser Tutor.</div>';
						}
					}
				}
			}
			catch(PDOException $e)
			{
				AdminPanel::logAction($actor_account_id, 'TUTOR_CHANGE_ERROR', 'Erro ao alterar personagem Tutor: ' . $character_id, $character_id, false);
				$notice = '<div class="alert alert-error">Nao foi possivel alterar o cargo Tutor.</div>';
			}
		}
	}

	$redirectUrl = '?subtopic=adminpanel&admin_module=tutors';
	if(isset($_GET['search']) && trim((string)$_GET['search']) !== '')
		$redirectUrl .= '&search=' . urlencode(trim((string)$_GET['search']));
	if(isset($_GET['status_filter']) && (string)$_GET['status_filter'] !== '')
		$redirectUrl .= '&status_filter=' . urlencode((string)$_GET['status_filter']);
	AdminPanel::redirectWithFlash($redirectUrl, $notice);
}

$search = isset($_GET['search']) ? trim((string)$_GET['search']) : '';
$status_filter = isset($_GET['status_filter']) ? (string)$_GET['status_filter'] : 'all';

$main_content .= '<div class="admin-container"><div class="admin-header"><h1>Tutores</h1><p class="subtitle">Promover ou remover o cargo Tutor por personagem</p></div><div class="admin-content">' . $notice;
$main_content .= '<div class="alert alert-info">O cargo Tutor pertence ao personagem selecionado e nao invade automaticamente os outros personagens da mesma conta.</div>';
$main_content .= '<form method="GET" class="search-box" style="margin-bottom:20px"><input type="hidden" name="subtopic" value="adminpanel"><input type="hidden" name="admin_module" value="tutors"><input name="search" value="' . htmlspecialchars($search) . '" placeholder="Buscar personagem ou conta..." class="form-control"><select name="status_filter" class="form-control-small"><option value="all"' . ($status_filter === 'all' ? ' selected' : '') . '>Todos</option><option value="active"' . ($status_filter === 'active' ? ' selected' : '') . '>Tutores</option></select><button class="btn btn-secondary">Filtrar</button></form>';
$main_content .= '<div class="table-section"><table class="admin-table"><thead><tr><th>Personagem</th><th>Conta</th><th>Cargo atual</th><th>Acao</th></tr></thead><tbody>';

try
{
	$where = '';
	if($search !== '')
	{
		$s = $SQL->quote('%' . $search . '%');
		$where = ' WHERE p.name LIKE ' . $s . ' OR a.name LIKE ' . $s;
	}
	if($status_filter === 'active')
		$where .= ($where === '' ? ' WHERE ' : ' AND ') . 'p.group_id = 4';

	$characters = $SQL->query(
		'SELECT p.id, p.name, p.group_id, p.account_id, a.name AS account_name, a.type AS account_type, a.page_access
		 FROM players p JOIN accounts a ON a.id = p.account_id' . $where . '
		 ORDER BY CASE p.group_id WHEN 1 THEN 1 WHEN 4 THEN 2 WHEN 2 THEN 3 WHEN 3 THEN 4 WHEN 5 THEN 5 ELSE 6 END, p.name ASC LIMIT 300'
	)->fetchAll();

	if(!empty($characters))
	{
		foreach($characters as $character)
		{
			$is_owner = AdminPanel::isOwnerAccount((int)$character['account_id'], (string)$character['account_name']);
			$is_tutor = (int)$character['group_id'] === 4;
			$is_staff = !$is_owner && ((int)$character['group_id'] === 2 || (int)$character['group_id'] === 3 || (int)$character['account_type'] >= 3);
			$role = (int)$character['group_id'] === 5 ? 'GOD Owner' : ($is_tutor ? 'Tutor' : (((int)$character['group_id'] === 3) ? 'GOD' : (((int)$character['group_id'] === 2) ? 'Gamemaster' : 'Player')));

			$control = '<span class="status-error">Protegido</span>';
			if((!$is_owner || $actor_owner) && !$is_staff)
			{
				$action = $is_tutor ? 'demote' : 'promote';
				$button = $is_tutor ? 'Remover Tutor' : 'Promover a Tutor';
				$control = '<form method="POST" class="staff-form">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '">
					<input type="hidden" name="character_id" value="' . (int)$character['id'] . '">
					<input type="hidden" name="tutor_action" value="' . $action . '">
					<input name="reason" type="text" maxlength="255" placeholder="Motivo obrigatorio" class="form-control-small" required>
					<button type="submit" class="btn btn-secondary" onclick="return confirm(\'Confirmar alteracao do cargo Tutor?\')">' . $button . '</button>
				</form>';
			}

			$main_content .= '<tr><td><strong>' . htmlspecialchars($character['name']) . '</strong></td>
				<td>' . htmlspecialchars($character['account_name']) . '</td>
				<td>' . htmlspecialchars($role) . '</td><td>' . $control . '</td></tr>';
		}
	}
	else
	{
		$main_content .= '<tr><td colspan="4" class="text-center">Nenhum personagem encontrado.</td></tr>';
	}
}
catch(PDOException $e)
{
	$main_content .= '<tr><td colspan="4" class="alert alert-error">Erro ao carregar personagens.</td></tr>';
}

$main_content .= '</tbody></table></div></div></div>';
?>
