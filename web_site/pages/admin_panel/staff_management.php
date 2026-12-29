<?php
if(!defined('INITIALIZED'))
	exit;

if(!$admin_panel->canAccessModule('staff_management'))
{
	$main_content .= '<div class="alert alert-error">Acesso negado. Apenas Administradores (100) e Owner (9999) podem gerenciar cargos da equipe.</div>';
	return;
}

$csrf_token = AdminPanel::getCSRFToken();
$notice = AdminPanel::consumeFlash();
$actor_account_id = (int)$account_logged->getId();
$actor_level = (int)$admin_panel->getPermissionLevel();
$actor_owner = $admin_panel->isOwner();

$action_to_group = array(
	'player' => AdminPanel::GROUP_PLAYER,
	'tutor' => AdminPanel::GROUP_TUTOR,
	'seniortutor' => AdminPanel::GROUP_SENIOR_TUTOR,
	'gm' => AdminPanel::GROUP_GAMEMASTER,
	'cm' => AdminPanel::GROUP_COMMUNITY_MANAGER,
	'god' => AdminPanel::GROUP_GOD,
	'owner' => AdminPanel::GROUP_GOD_OWNER
);

if($_SERVER['REQUEST_METHOD'] === 'POST')
{
	if(!AdminPanel::validateCSRFToken())
	{
		$notice = '<div class="alert alert-error">Token CSRF inválido.</div>';
	}
	else
	{
		$character_id = isset($_POST['character_id']) ? (int)$_POST['character_id'] : 0;
		$action = isset($_POST['staff_action']) ? (string)$_POST['staff_action'] : '';
		$reason = isset($_POST['reason']) ? trim((string)$_POST['reason']) : '';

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
			elseif($reason === '')
			{
				$notice = '<div class="alert alert-error">Informe o motivo da alteração.</div>';
			}
			elseif(!isset($action_to_group[$action]))
			{
				$notice = '<div class="alert alert-error">Cargo inválido.</div>';
			}
			else
			{
				$new_group = $action_to_group[$action];
				$cur_group = (int)$target['group_id'];
				$same_account = ((int)$target['account_id'] === $actor_account_id);
				$target_owner_acc = AdminPanel::isOwnerAccount((int)$target['account_id'], (string)$target['account_name']) || (int)$target['page_access'] >= AdminPanel::PERM_OWNER;
				$target_admin_acc = (int)$target['page_access'] >= AdminPanel::PERM_ADMIN;

				if($target_owner_acc && !$actor_owner)
				{
					$notice = '<div class="alert alert-error">Somente o Owner pode alterar personagens da conta Owner.</div>';
				}
				elseif(!$actor_owner && $target_admin_acc && !$same_account)
				{
					$notice = '<div class="alert alert-error">Somente o Owner pode alterar cargos de personagens pertencentes a outros Administradores.</div>';
				}
				elseif($new_group === AdminPanel::GROUP_GOD_OWNER && !$actor_owner)
				{
					$notice = '<div class="alert alert-error">O cargo GOD Owner é reservado exclusivamente ao Owner do servidor.</div>';
				}
				elseif($new_group === AdminPanel::GROUP_GOD_OWNER && !$target_owner_acc)
				{
					$notice = '<div class="alert alert-error">GOD Owner só pode ser atribuído a personagens da conta Owner (9999).</div>';
				}
				elseif($cur_group === AdminPanel::GROUP_GOD_OWNER && !$actor_owner)
				{
					$notice = '<div class="alert alert-error">Somente o Owner pode alterar um personagem GOD Owner.</div>';
				}
				elseif($new_group === AdminPanel::GROUP_GOD && !$actor_owner && !$same_account)
				{
					$notice = '<div class="alert alert-error">Somente o Owner pode promover personagens de outras contas ao cargo GOD.</div>';
				}
				elseif($cur_group === AdminPanel::GROUP_GOD && !$actor_owner && !$same_account)
				{
					$notice = '<div class="alert alert-error">Somente o Owner pode rebaixar o cargo GOD de outra conta.</div>';
				}
				else
				{
					$upd = $SQL->prepare('UPDATE players SET group_id = ? WHERE id = ?');
					$upd->execute(array($new_group, $character_id));
					if($new_group < AdminPanel::GROUP_GAMEMASTER)
					{
						$SQL->prepare('UPDATE players SET vocation = 1 WHERE id = ? AND vocation = 24')->execute(array($character_id));
					}

					AdminPanel::syncAccountRole((int)$target['account_id'], true);
					AdminPanel::enqueueOnlineRoleSync($target['name'], $new_group, $account_logged->getName());

					$role_name = AdminPanel::getCharacterGroupName($new_group);
					$old_role_name = AdminPanel::getCharacterGroupName($cur_group);
					AdminPanel::logAction(
						$actor_account_id,
						'CHANGE_CHARACTER_STAFF',
						'Personagem ' . $target['name'] . ' alterado de ' . $old_role_name . ' para ' . $role_name . '. Motivo: ' . $reason,
						$character_id,
						true
					);
					$notice = '<div class="alert alert-success">O cargo de <strong>' . htmlspecialchars($target['name']) . '</strong> foi atualizado para <strong>' . htmlspecialchars($role_name) . '</strong> (Jogo, Site e Banco sincronizados).</div>';
				}
			}
		}
		catch(PDOException $e)
		{
			AdminPanel::logAction($actor_account_id, 'STAFF_CHANGE_ERROR', 'Erro ao alterar personagem ' . $character_id, $character_id, false);
			$notice = '<div class="alert alert-error">Não foi possível alterar o cargo.</div>';
		}
	}

	$redirectUrl = '?subtopic=adminpanel&admin_module=staff_management';
	if(isset($_GET['search']) && trim((string)$_GET['search']) !== '')
		$redirectUrl .= '&search=' . urlencode(trim((string)$_GET['search']));
	if(isset($_GET['role_filter']) && trim((string)$_GET['role_filter']) !== '')
		$redirectUrl .= '&role_filter=' . urlencode(trim((string)$_GET['role_filter']));
	AdminPanel::redirectWithFlash($redirectUrl, $notice);
}

$search = isset($_GET['search']) ? trim((string)$_GET['search']) : '';
$role_filter = isset($_GET['role_filter']) ? trim((string)$_GET['role_filter']) : 'all';
$all_groups = AdminPanel::getCharacterGroups();

$main_content .= '<div class="admin-container"><div class="admin-header"><h1>Cargos da Equipe (In-Game)</h1><p class="subtitle">Gerenciar a hierarquia oficial de cargos dos personagens sincronizada entre Jogo, Site e Banco</p></div><div class="admin-content">' . $notice;
$main_content .= '<div class="alert alert-info"><strong>Hierarquia oficial:</strong> 1. Player &rarr; 2. Tutor &rarr; 3. Senior Tutor &rarr; 4. Game Master &rarr; 5. Community Manager &rarr; 6. GOD &rarr; 7. GOD Owner (exclusivo da conta Owner 9999).</div>';
$main_content .= '<form method="GET" class="search-box" style="margin-bottom:20px;display:flex;gap:8px;flex-wrap:wrap;align-items:center;">
	<input type="hidden" name="subtopic" value="adminpanel">
	<input type="hidden" name="admin_module" value="staff_management">
	<input name="search" value="' . htmlspecialchars($search) . '" placeholder="Buscar personagem ou conta..." class="form-control" style="max-width:280px;">
	<select name="role_filter" class="form-control-small">
		<option value="all"' . ($role_filter === 'all' ? ' selected' : '') . '>Todos os personagens</option>
		<option value="staff"' . ($role_filter === 'staff' ? ' selected' : '') . '>Somente Equipe (Tutor a GOD Owner)</option>';
foreach($all_groups as $gid => $gname)
{
	$sel = ($role_filter === (string)$gid) ? ' selected' : '';
	$main_content .= '<option value="' . (int)$gid . '"' . $sel . '>' . (int)$gid . ' - ' . htmlspecialchars($gname) . '</option>';
}
$main_content .= '</select>
	<button class="btn btn-primary">Filtrar</button>
	<a href="?subtopic=adminpanel&amp;admin_module=staff_management" class="btn btn-secondary">Limpar</a>
</form>';

$main_content .= '<div class="table-section"><table class="admin-table"><thead><tr><th>Personagem</th><th>Conta &amp; Acesso Site</th><th>Cargo Atual (group_id)</th><th>Alterar Cargo</th></tr></thead><tbody>';

try
{
	$conds = array("p.name NOT LIKE '%Sample%'", 'p.deletion = 0');
	if($search !== '')
	{
		$s = $SQL->quote('%' . $search . '%');
		$conds[] = '(p.name LIKE ' . $s . ' OR a.name LIKE ' . $s . ')';
	}
	if($role_filter === 'staff')
		$conds[] = 'p.group_id >= 2';
	elseif(ctype_digit($role_filter) && isset($all_groups[(int)$role_filter]))
		$conds[] = 'p.group_id = ' . (int)$role_filter;

	$where = ' WHERE ' . implode(' AND ', $conds);

	$characters = $SQL->query(
		'SELECT p.id, p.name, p.group_id, p.account_id, a.name AS account_name, a.type AS account_type, a.page_access
		 FROM players p JOIN accounts a ON a.id = p.account_id' . $where . '
		 ORDER BY p.group_id DESC, p.name ASC LIMIT 300'
	)->fetchAll();

	if(!empty($characters))
	{
		foreach($characters as $character)
		{
			$charGroupId = (int)$character['group_id'];
			$is_target_owner = AdminPanel::isOwnerAccount((int)$character['account_id'], (string)$character['account_name']) || (int)$character['page_access'] >= AdminPanel::PERM_OWNER;
			$is_target_admin = (int)$character['page_access'] >= AdminPanel::PERM_ADMIN;
			$same_account = ((int)$character['account_id'] === $actor_account_id);

			$roleLabel = AdminPanel::getCharacterGroupName($charGroupId);
			$accAccessLabel = AdminPanel::getAccountAccessLabel((int)$character['page_access'], $is_target_owner);

			$canModifyRow = $actor_owner || (!$is_target_owner && (!$is_target_admin || $same_account) && ($charGroupId < AdminPanel::GROUP_GOD || $same_account));

			$control = '<span class="status-error">Protegido</span>';
			if($canModifyRow)
			{
				$allowedOptions = array(
					'player' => array(AdminPanel::GROUP_PLAYER, '1 - Player'),
					'tutor' => array(AdminPanel::GROUP_TUTOR, '2 - Tutor'),
					'seniortutor' => array(AdminPanel::GROUP_SENIOR_TUTOR, '3 - Senior Tutor'),
					'gm' => array(AdminPanel::GROUP_GAMEMASTER, '4 - Game Master'),
					'cm' => array(AdminPanel::GROUP_COMMUNITY_MANAGER, '5 - Community Manager')
				);
				if($actor_owner || $same_account)
					$allowedOptions['god'] = array(AdminPanel::GROUP_GOD, '6 - GOD');
				if($actor_owner && $is_target_owner)
					$allowedOptions['owner'] = array(AdminPanel::GROUP_GOD_OWNER, '7 - GOD Owner');

				$control = '<form method="POST" class="staff-form">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '">
					<input type="hidden" name="character_id" value="' . (int)$character['id'] . '">
					<select name="staff_action" class="form-control-small" required>';
				foreach($allowedOptions as $actKey => $info)
				{
					$sel = ($charGroupId === (int)$info[0]) ? ' selected' : '';
					$control .= '<option value="' . htmlspecialchars($actKey) . '"' . $sel . '>' . htmlspecialchars($info[1]) . '</option>';
				}
				$control .= '</select>
					<input name="reason" type="text" maxlength="255" placeholder="Motivo obrigatório" class="form-control-small" required>
					<button type="submit" class="btn btn-secondary" onclick="return confirm(\'Confirmar alteração do cargo deste personagem?\')">Aplicar</button>
				</form>';
			}

			$main_content .= '<tr>
				<td><strong>' . htmlspecialchars($character['name']) . '</strong></td>
				<td>' . htmlspecialchars($character['account_name']) . ' <br><small style="color:#6b543b;">Site: ' . htmlspecialchars($accAccessLabel) . ' (' . (int)$character['page_access'] . ') &bull; Engine Type: ' . (int)$character['account_type'] . '</small></td>
				<td><strong>' . htmlspecialchars($roleLabel) . '</strong> <small style="color:#6b543b;">(#' . $charGroupId . ')</small></td>
				<td>' . $control . '</td>
			</tr>';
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
