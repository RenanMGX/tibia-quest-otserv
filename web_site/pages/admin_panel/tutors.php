<?php
if(!defined('INITIALIZED'))
	exit;

if(!$admin_panel->canAccessModule('tutors'))
{
	$main_content .= '<div class="alert alert-error">Acesso negado ao módulo de Tutores.</div>';
	return;
}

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
$actor_level = (int)$admin_panel->getPermissionLevel();
$actor_owner = $admin_panel->isOwner();
$canManageSenior = $admin_panel->hasPermission('manage_senior_tutors'); // Administrador (100) e Owner (9999)

if($_SERVER['REQUEST_METHOD'] === 'POST')
{
	if(!AdminPanel::validateCSRFToken())
	{
		$notice = '<div class="alert alert-error">Token CSRF inválido.</div>';
	}
	elseif(!$admin_panel->hasPermission('manage_tutors'))
	{
		$notice = '<div class="alert alert-error">Você não possui permissão para gerenciar Tutores.</div>';
	}
	else
	{
		$character_id = isset($_POST['character_id']) ? (int)$_POST['character_id'] : 0;
		$target_role = isset($_POST['tutor_role']) ? (string)$_POST['tutor_role'] : '';
		$reason = isset($_POST['reason']) ? trim((string)$_POST['reason']) : '';

		if($reason === '')
		{
			$notice = '<div class="alert alert-error">Informe o motivo da alteração.</div>';
		}
		elseif(!in_array($target_role, array('player', 'tutor', 'seniortutor'), true))
		{
			$notice = '<div class="alert alert-error">Ação inválida.</div>';
		}
		elseif($target_role === 'seniortutor' && !$canManageSenior)
		{
			$notice = '<div class="alert alert-error">Apenas Administradores (100) e Owner (9999) podem promover a Senior Tutor.</div>';
		}
		else
		{
			try
			{
				$stmt = $SQL->prepare('SELECT p.id, p.name, p.account_id, p.group_id,
					a.name AS account_name, a.type AS account_type, a.page_access
					FROM players p JOIN accounts a ON a.id = p.account_id
					WHERE p.id = ? LIMIT 1');
				$stmt->execute(array($character_id));
				$target = $stmt->fetch(PDO::FETCH_ASSOC);

				if(!$target)
				{
					$notice = '<div class="alert alert-error">Personagem não encontrado.</div>';
				}
				else
				{
					$cur_group = (int)$target['group_id'];
					$target_owner = AdminPanel::isOwnerAccount((int)$target['account_id'], (string)$target['account_name']) || (int)$target['page_access'] >= AdminPanel::PERM_OWNER;

					if($target_owner && !$actor_owner)
					{
						$notice = '<div class="alert alert-error">Somente o Owner pode alterar personagens da conta Owner.</div>';
					}
					elseif($cur_group >= AdminPanel::GROUP_GAMEMASTER)
					{
						$notice = '<div class="alert alert-error">Personagens da Staff (Game Master, Community Manager, GOD ou GOD Owner) não podem ser alterados pelo módulo de Tutores.</div>';
					}
					elseif(!$canManageSenior && ($cur_group === AdminPanel::GROUP_SENIOR_TUTOR || (int)$target['page_access'] >= AdminPanel::PERM_MODERATOR))
					{
						$notice = '<div class="alert alert-error">Moderadores só podem gerenciar o cargo Tutor (2) em contas de Player Normal (0).</div>';
					}
					else
					{
						$new_group = $target_role === 'seniortutor'
							? AdminPanel::GROUP_SENIOR_TUTOR
							: ($target_role === 'tutor' ? AdminPanel::GROUP_TUTOR : AdminPanel::GROUP_PLAYER);

						if($new_group === $cur_group)
						{
							$notice = '<div class="alert alert-info">O personagem já está com o cargo selecionado.</div>';
						}
						else
						{
							$SQL->prepare('UPDATE players SET group_id = ? WHERE id = ?')->execute(array($new_group, $character_id));
							AdminPanel::syncAccountRole((int)$target['account_id'], false);
							AdminPanel::enqueueOnlineRoleSync($target['name'], $new_group, $account_logged->getName());

							$histAction = $new_group === AdminPanel::GROUP_PLAYER ? 'demote' : ('promote_' . $target_role);
							$histStmt = $SQL->prepare('INSERT INTO z_admin_tutor_history (account_id, account_name, action, reason, staff_account_id, staff_name) VALUES (?, ?, ?, ?, ?, ?)');
							$histStmt->execute(array(
								(int)$target['account_id'],
								(string)$target['account_name'],
								$histAction,
								$reason,
								$actor_account_id,
								$account_logged->getName()
							));

							$newRoleLabel = AdminPanel::getCharacterGroupName($new_group);
							AdminPanel::logAction($actor_account_id, 'TUTOR_ROLE_CHANGE', 'Personagem ' . $target['name'] . ' definido como ' . $newRoleLabel . '. Motivo: ' . $reason, $character_id, true);
							$notice = '<div class="alert alert-success"><strong>' . htmlspecialchars($target['name']) . '</strong> agora está como <strong>' . htmlspecialchars($newRoleLabel) . '</strong>.</div>';
						}
					}
				}
			}
			catch(PDOException $e)
			{
				AdminPanel::logAction($actor_account_id, 'TUTOR_CHANGE_ERROR', 'Erro ao alterar personagem Tutor: ' . $character_id, $character_id, false);
				$notice = '<div class="alert alert-error">Não foi possível alterar o cargo de Tutor.</div>';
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

$main_content .= '<div class="admin-container"><div class="admin-header"><h1>Tutores &amp; Senior Tutors</h1><p class="subtitle">' . ($canManageSenior ? 'Modo Administrador/Owner: Promover ou remover Tutor (2) e Senior Tutor (3)' : 'Modo Moderador: Promover ou remover o cargo Tutor (2) em jogadores normais') . '</p></div><div class="admin-content">' . $notice;
$main_content .= '<div class="alert alert-info">Os cargos <strong>Tutor (group_id 2)</strong> e <strong>Senior Tutor (group_id 3)</strong> pertencem individualmente ao personagem selecionado e sincronizam automaticamente o tipo da conta no jogo.</div>';
$main_content .= '<form method="GET" class="search-box" style="margin-bottom:20px;display:flex;gap:8px;flex-wrap:wrap;">
	<input type="hidden" name="subtopic" value="adminpanel">
	<input type="hidden" name="admin_module" value="tutors">
	<input name="search" value="' . htmlspecialchars($search) . '" placeholder="Buscar personagem ou conta..." class="form-control" style="max-width:280px;">
	<select name="status_filter" class="form-control-small">
		<option value="all"' . ($status_filter === 'all' ? ' selected' : '') . '>Todos</option>
		<option value="active"' . ($status_filter === 'active' ? ' selected' : '') . '>Tutores &amp; Senior Tutors</option>
		<option value="tutor"' . ($status_filter === 'tutor' ? ' selected' : '') . '>Somente Tutor (2)</option>
		<option value="seniortutor"' . ($status_filter === 'seniortutor' ? ' selected' : '') . '>Somente Senior Tutor (3)</option>
	</select>
	<button class="btn btn-primary">Filtrar</button>
</form>';
$main_content .= '<div class="table-section"><table class="admin-table"><thead><tr><th>Personagem</th><th>Conta</th><th>Cargo atual</th><th>Ação</th></tr></thead><tbody>';

try
{
	$conds = array("p.name NOT LIKE '%Sample%'", 'p.deletion = 0');
	if($search !== '')
	{
		$s = $SQL->quote('%' . $search . '%');
		$conds[] = '(p.name LIKE ' . $s . ' OR a.name LIKE ' . $s . ')';
	}
	if($status_filter === 'active')
		$conds[] = 'p.group_id IN (2, 3)';
	elseif($status_filter === 'tutor')
		$conds[] = 'p.group_id = 2';
	elseif($status_filter === 'seniortutor')
		$conds[] = 'p.group_id = 3';

	$where = ' WHERE ' . implode(' AND ', $conds);

	$characters = $SQL->query(
		'SELECT p.id, p.name, p.group_id, p.account_id, a.name AS account_name, a.type AS account_type, a.page_access
		 FROM players p JOIN accounts a ON a.id = p.account_id' . $where . '
		 ORDER BY CASE p.group_id WHEN 3 THEN 1 WHEN 2 THEN 2 WHEN 1 THEN 3 ELSE 4 END, p.name ASC LIMIT 300'
	)->fetchAll();

	if(!empty($characters))
	{
		foreach($characters as $character)
		{
			$gid = (int)$character['group_id'];
			$is_owner = AdminPanel::isOwnerAccount((int)$character['account_id'], (string)$character['account_name']) || (int)$character['page_access'] >= AdminPanel::PERM_OWNER;
			$is_staff = $gid >= AdminPanel::GROUP_GAMEMASTER;
			$role = AdminPanel::getCharacterGroupName($gid);

			$canEditRow = (!$is_owner || $actor_owner)
				&& !$is_staff
				&& ($canManageSenior || ($gid <= AdminPanel::GROUP_TUTOR && (int)$character['page_access'] < AdminPanel::PERM_MODERATOR));

			$control = '<span class="status-error">Protegido</span>';
			if($canEditRow)
			{
				$control = '<form method="POST" class="staff-form">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '">
					<input type="hidden" name="character_id" value="' . (int)$character['id'] . '">
					<select name="tutor_role" class="form-control-small" required>
						<option value="player"' . ($gid === AdminPanel::GROUP_PLAYER ? ' selected' : '') . '>1 - Player</option>
						<option value="tutor"' . ($gid === AdminPanel::GROUP_TUTOR ? ' selected' : '') . '>2 - Tutor</option>';
				if($canManageSenior)
					$control .= '<option value="seniortutor"' . ($gid === AdminPanel::GROUP_SENIOR_TUTOR ? ' selected' : '') . '>3 - Senior Tutor</option>';
				$control .= '</select>
					<input name="reason" type="text" maxlength="255" placeholder="Motivo obrigatório" class="form-control-small" required>
					<button type="submit" class="btn btn-secondary" onclick="return confirm(\'Confirmar alteração do cargo Tutor?\')">Aplicar</button>
				</form>';
			}

			$main_content .= '<tr><td><strong>' . htmlspecialchars($character['name']) . '</strong></td>
				<td>' . htmlspecialchars($character['account_name']) . '</td>
				<td><strong>' . htmlspecialchars($role) . '</strong> <small style="color:#6b543b;">(#' . $gid . ')</small></td>
				<td>' . $control . '</td></tr>';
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
