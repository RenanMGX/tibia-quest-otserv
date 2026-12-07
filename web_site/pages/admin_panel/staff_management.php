<?php
if(!defined('INITIALIZED'))
	exit;

$csrf_token = AdminPanel::getCSRFToken();
$notice = AdminPanel::consumeFlash();
$actor_account_id = (int)$account_logged->getId();
$actor_level = $admin_panel->getPermissionLevel();
$actor_owner = AdminPanel::isOwnerAccount($actor_account_id, $account_logged->getName());
$actor_account = $SQL->query('SELECT type, page_access FROM accounts WHERE id = ' . $actor_account_id . ' LIMIT 1')->fetch();
$actor_type = $actor_account ? (int)$actor_account['type'] : 0;
$actor_highest = $SQL->query('SELECT MAX(group_id) AS role FROM players WHERE account_id = ' . $actor_account_id)->fetch();
$actor_character_role = $actor_highest ? (int)$actor_highest['role'] : 1;
$actor_admin = $actor_owner || ($actor_level >= AdminPanel::PERM_ADMIN && ($actor_type >= 5 || $actor_character_role === 3));
$actor_gm = $actor_level >= AdminPanel::PERM_ADMIN && !$actor_owner && !$actor_admin;

function syncPromotedAccountRole($account_id)
{
	global $SQL;

	$account_id = (int)$account_id;
	if($account_id <= 0)
		return;

	$account = $SQL->query('SELECT id, name, type, page_access FROM accounts WHERE id = ' . $account_id . ' LIMIT 1')->fetch();
	if(!$account)
		return;
	if(AdminPanel::isOwnerAccount($account_id, (string)$account['name']))
		return;

	if((int)$account['page_access'] >= AdminPanel::PERM_SUPER_ADMIN)
		return;
	if((int)$account['type'] >= 5)
		return;

	$has_god = $SQL->query('SELECT COUNT(*) AS total FROM players WHERE account_id = ' . $account_id . ' AND group_id = 3')->fetch();
	$has_gm = $SQL->query('SELECT COUNT(*) AS total FROM players WHERE account_id = ' . $account_id . ' AND group_id = 2')->fetch();
	$has_tutor = $SQL->query('SELECT COUNT(*) AS total FROM players WHERE account_id = ' . $account_id . ' AND group_id = 4')->fetch();

	if($has_god && (int)$has_god['total'] > 0)
		$SQL->query('UPDATE accounts SET type = 5, page_access = 100 WHERE id = ' . $account_id);
	elseif($has_gm && (int)$has_gm['total'] > 0)
		$SQL->query('UPDATE accounts SET type = 4, page_access = 100 WHERE id = ' . $account_id);
	elseif($has_tutor && (int)$has_tutor['total'] > 0)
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
	else
	{
		$character_id = (int)$_POST['character_id'];
		$action = isset($_POST['staff_action']) ? (string)$_POST['staff_action'] : '';
		$reason = trim((string)$_POST['reason']);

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
			elseif($reason === '')
			{
				$notice = '<div class="alert alert-error">Informe o motivo da alteracao.</div>';
			}
			elseif(!in_array($action, array('player', 'tutor', 'gm', 'god', 'owner'), true))
			{
				$notice = '<div class="alert alert-error">Acao invalida.</div>';
			}
			else
			{
				$same_account = (int)$target['account_id'] === $actor_account_id;
				$target_owner = AdminPanel::isOwnerAccount((int)$target['account_id'], (string)$target['account_name']);

				if($target_owner && !$actor_owner)
					$notice = '<div class="alert alert-error">Somente o Administrador Dono pode alterar personagens da conta Dono.</div>';
				elseif($action === 'owner' && !$actor_owner)
					$notice = '<div class="alert alert-error">Somente o Administrador Dono pode atribuir o cargo GOD Owner.</div>';
				elseif($action === 'owner' && (int)$target['account_id'] !== $actor_account_id)
					$notice = '<div class="alert alert-error">GOD Owner pertence exclusivamente a conta Administrador Dono.</div>';
				elseif($action === 'tutor' && !$actor_owner && !$actor_admin && !$actor_gm)
					$notice = '<div class="alert alert-error">Este ator nao pode promover personagem a Tutor.</div>';
				elseif($action === 'god' && !$actor_owner && !($actor_admin && $same_account))
					$notice = '<div class="alert alert-error">Somente o Administrador Dono ou o Administrador da propria conta pode promover um personagem a GOD.</div>';
				elseif($action === 'gm' && !$actor_owner && !$actor_admin && !($actor_gm && $same_account))
					$notice = '<div class="alert alert-error">Este ator nao pode promover este personagem a Gamemaster.</div>';
				elseif($action === 'player' && (int)$target['group_id'] === 5 && !$actor_owner)
					$notice = '<div class="alert alert-error">Somente o Administrador Dono pode rebaixar um personagem GOD Owner.</div>';
				elseif($action === 'player' && (int)$target['group_id'] === 3 && !$actor_owner && !($actor_admin && $same_account))
					$notice = '<div class="alert alert-error">Somente o Administrador Dono ou o Administrador da propria conta pode rebaixar este personagem GOD.</div>';
				elseif($action === 'player' && (int)$target['group_id'] === 2 && !$actor_owner && !$actor_admin && !($actor_gm && $same_account))
					$notice = '<div class="alert alert-error">Este ator nao pode rebaixar este personagem Gamemaster.</div>';
				else
				{
					$new_group = $action === 'owner' ? 5 : ($action === 'god' ? 3 : ($action === 'gm' ? 2 : ($action === 'tutor' ? 4 : 1)));

					$SQL->query('UPDATE players SET group_id = ' . $new_group . ' WHERE id = ' . $character_id);
					syncPromotedAccountRole((int)$target['account_id']);

					$role_name = $action === 'owner' ? 'GOD Owner' : ($action === 'god' ? 'GOD' : ($action === 'gm' ? 'Gamemaster' : ($action === 'tutor' ? 'Tutor' : 'Player')));
					AdminPanel::logAction($actor_account_id, 'CHANGE_CHARACTER_STAFF', 'Personagem ' . $target['name'] . ' alterado para ' . $role_name . '. Motivo: ' . $reason, $character_id, true);
					$notice = '<div class="alert alert-success">' . htmlspecialchars($target['name']) . ' agora esta como ' . $role_name . '.</div>';
				}
			}
		}
		catch(PDOException $e)
		{
			AdminPanel::logAction($actor_account_id, 'STAFF_CHANGE_ERROR', 'Erro ao alterar personagem ' . $character_id, $character_id, false);
			$notice = '<div class="alert alert-error">Nao foi possivel alterar o cargo.</div>';
		}
	}

	$redirectUrl = '?subtopic=adminpanel&admin_module=staff_management';
	if(isset($_GET['search']) && trim((string)$_GET['search']) !== '')
		$redirectUrl .= '&search=' . urlencode(trim((string)$_GET['search']));
	AdminPanel::redirectWithFlash($redirectUrl, $notice);
}

$search = isset($_GET['search']) ? trim((string)$_GET['search']) : '';
$main_content .= '<div class="admin-container"><div class="admin-header"><h1>Administradores do Jogo</h1><p class="subtitle">Promover ou rebaixar personagens por cargo</p></div><div class="admin-content">' . $notice;
$main_content .= '<div class="alert alert-info">Ordem dos cargos: Player -> Tutor -> Gamemaster -> GOD -> GOD Owner. O GOD Owner possui um grupo separado e as permissoes exclusivas do cargo Owner.</div>';
$main_content .= '<form method="GET" class="search-box" style="margin-bottom:20px"><input type="hidden" name="subtopic" value="adminpanel"><input type="hidden" name="admin_module" value="staff_management"><input name="search" value="' . htmlspecialchars($search) . '" placeholder="Buscar personagem ou conta..." class="form-control"><button class="btn btn-secondary">Buscar</button></form>';
$main_content .= '<div class="table-section"><table class="admin-table"><thead><tr><th>Personagem</th><th>Conta</th><th>Cargo atual</th><th>Acao</th></tr></thead><tbody>';

try
{
	$where = '';
	if($search !== '')
	{
		$s = $SQL->quote('%' . $search . '%');
		$where = ' WHERE p.name LIKE ' . $s . ' OR a.name LIKE ' . $s;
	}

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
		$role = 'Player';
		if((int)$character['group_id'] === 5) $role = 'GOD Owner';
		elseif((int)$character['group_id'] === 4) $role = 'Tutor';
		elseif((int)$character['group_id'] === 2) $role = 'Gamemaster';
		elseif((int)$character['group_id'] === 3) $role = 'GOD';

		$control = '<span class="status-error">Protegido</span>';
		if(!$is_owner || $actor_owner)
		{
			$same_account = (int)$character['account_id'] === $actor_account_id;
			$can_god = $actor_owner || ($actor_admin && $same_account);
			$can_gm = $actor_owner || $actor_admin || ($actor_gm && $same_account);
			$can_tutor = $actor_owner || $actor_admin || $actor_gm;

			$control = '<form method="POST" class="staff-form">
				<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '">
				<input type="hidden" name="character_id" value="' . (int)$character['id'] . '">
				<select name="staff_action" class="form-control-small" required>
					<option value="player">Player</option>';
			if($can_tutor)
				$control .= '<option value="tutor">Tutor</option>';
			if($can_gm)
				$control .= '<option value="gm">Gamemaster</option>';
			if($can_god)
				$control .= '<option value="god">GOD</option>';
			if($actor_owner && $same_account)
				$control .= '<option value="owner">GOD Owner</option>';
			$control .= '</select>
				<input name="reason" type="text" maxlength="255" placeholder="Motivo" class="form-control-small" required>
				<button type="submit" class="btn btn-secondary" onclick="return confirm(\'Confirmar alteracao deste personagem?\')">Aplicar</button>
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
