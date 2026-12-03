<?php
if(!defined('INITIALIZED'))
	exit;

$csrf_token = AdminPanel::getCSRFToken();
$notice = '';
$actor_level = $admin_panel->getPermissionLevel();

if($_SERVER['REQUEST_METHOD'] === 'POST')
{
	if(!AdminPanel::validateCSRFToken())
	{
		$notice = '<div class="alert alert-error">Token CSRF inválido.</div>';
	}
	else
	{
		$account_id = (int)$_POST['account_id'];
		$action = isset($_POST['staff_action']) ? (string)$_POST['staff_action'] : '';
		$reason = trim((string)$_POST['reason']);

		try
		{
			$target = $SQL->query('SELECT id, name, page_access FROM accounts WHERE id = ' . $account_id . ' LIMIT 1')->fetch();
			if(!$target)
			{
				$notice = '<div class="alert alert-error">Conta não encontrada.</div>';
			}
			elseif(AdminPanel::isOwnerAccount((int)$target['id'], (string)$target['name']))
			{
				$notice = '<div class="alert alert-error">A conta do Administrador Dono é protegida e não pode ser alterada.</div>';
			}
			elseif($target['page_access'] >= AdminPanel::PERM_SUPER_ADMIN)
			{
				$notice = '<div class="alert alert-error">Contas Super Admin não podem ser gerenciadas por este módulo.</div>';
			}
			elseif($reason === '')
			{
				$notice = '<div class="alert alert-error">Informe o motivo da alteração.</div>';
			}
			elseif($actor_level < AdminPanel::PERM_SUPER_ADMIN && $target['page_access'] >= AdminPanel::PERM_ADMIN)
			{
				$notice = '<div class="alert alert-error">Administradores promovidos só podem ser alterados pelo Super Admin.</div>';
			}
			elseif(!in_array($action, array('promote', 'demote'), true))
			{
				$notice = '<div class="alert alert-error">Ação inválida.</div>';
			}
			else
			{
				if($action === 'promote')
				{
					$SQL->query('UPDATE accounts SET page_access = 100 WHERE id = ' . $account_id);
					$SQL->query('UPDATE players SET group_id = 2 WHERE account_id = ' . $account_id);
					AdminPanel::logAction($account_logged->getId(), 'PROMOTE_STAFF', 'Conta promovida a Administrador do Jogo: ' . $target['name'] . '. Motivo: ' . $reason, $account_id, true);
					$notice = '<div class="alert alert-success">' . htmlspecialchars($target['name']) . ' foi promovido a Administrador do Jogo.</div>';
				}
				else
				{
					$SQL->query('UPDATE accounts SET page_access = 0 WHERE id = ' . $account_id);
					$SQL->query('UPDATE players SET group_id = 1 WHERE account_id = ' . $account_id);
					AdminPanel::logAction($account_logged->getId(), 'DEMOTE_STAFF', 'Conta removida da administração: ' . $target['name'] . '. Motivo: ' . $reason, $account_id, true);
					$notice = '<div class="alert alert-success">' . htmlspecialchars($target['name']) . ' foi rebaixado para jogador.</div>';
				}
			}
		}
		catch(PDOException $e)
		{
			AdminPanel::logAction($account_logged->getId(), 'STAFF_CHANGE_ERROR', 'Erro ao alterar conta administrativa ' . $account_id, $account_id, false);
			$notice = '<div class="alert alert-error">Não foi possível alterar o cargo.</div>';
		}
	}
}

$search = isset($_GET['search']) ? trim((string)$_GET['search']) : '';
$main_content .= '<div class="admin-container"><div class="admin-header"><h1>Administradores do Jogo</h1><p class="subtitle">Promover ou remover administradores do tipo gamemaster</p></div><div class="admin-content">' . $notice;
$main_content .= '<div class="alert alert-info">O painel usa apenas os cargos existentes: player (1), gamemaster (2) e GOD (3). GOD permanece exclusivo do administrador principal criado fora do painel.</div>';
$main_content .= '<form method="GET" class="search-box" style="margin-bottom:20px"><input type="hidden" name="subtopic" value="adminpanel"><input type="hidden" name="admin_module" value="staff_management"><input name="search" value="' . htmlspecialchars($search) . '" placeholder="Buscar conta ou personagem..." class="form-control"><button class="btn btn-secondary">Buscar</button></form>';
$main_content .= '<div class="table-section"><table class="admin-table"><thead><tr><th>Conta</th><th>Personagens</th><th>Acesso no site</th><th>Administrador</th><th>Ação</th></tr></thead><tbody>';

try
{
	$where = '';
	if($search !== '')
	{
		$s = $SQL->quote('%' . $search . '%');
		$where = ' WHERE a.name LIKE ' . $s . ' OR EXISTS (SELECT 1 FROM players p WHERE p.account_id = a.id AND p.name LIKE ' . $s . ')';
	}
	$accounts = $SQL->query('SELECT a.id, a.name, a.page_access,
		GROUP_CONCAT(CONCAT(p.name, " [", CASE p.group_id WHEN 3 THEN "GOD" WHEN 2 THEN "gamemaster" ELSE "player" END, "]") SEPARATOR ", ") AS characters
		FROM accounts a LEFT JOIN players p ON p.account_id = a.id' . $where . '
		GROUP BY a.id, a.name, a.page_access ORDER BY a.page_access DESC, a.name ASC LIMIT 200')->fetchAll();

	if(!empty($accounts))
	{
		foreach($accounts as $account)
		{
			$is_owner = AdminPanel::isOwnerAccount((int)$account['id'], (string)$account['name']);
			$is_staff = (int)$account['page_access'] >= AdminPanel::PERM_ADMIN && !$is_owner;
			$access_label = 'Usuário';
			if($is_owner) $access_label = 'Administrador Dono';
			elseif((int)$account['page_access'] >= AdminPanel::PERM_ADMIN) $access_label = 'Administrador';
			elseif((int)$account['page_access'] >= AdminPanel::PERM_MODERATOR) $access_label = 'Moderador';

			$control = '<span class="status-error">Protegido</span>';
			if(!$is_owner)
			{
				$action = $is_staff ? 'demote' : 'promote';
				$button = $is_staff ? 'Remover administração' : 'Promover a Administrador';
				$control = '<form method="POST" class="staff-form">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '">
					<input type="hidden" name="account_id" value="' . (int)$account['id'] . '">
					<input type="hidden" name="staff_action" value="' . $action . '">
					<input name="reason" type="text" maxlength="255" placeholder="Motivo" class="form-control-small" required>
					<button type="submit" class="btn btn-secondary" onclick="return confirm(\'Confirmar esta alteração de cargo?\')">' . $button . '</button>
				</form>';
			}

			$main_content .= '<tr><td><strong>' . htmlspecialchars($account['name']) . '</strong></td><td>' . htmlspecialchars($account['characters'] ?: '-') . '</td><td>' . htmlspecialchars($access_label) . '</td><td>' . ($is_staff || $is_owner ? '<span class="status-success">Sim</span>' : '<span class="status-error">Não</span>') . '</td><td>' . $control . '</td></tr>';
		}
	}
	else
	{
		$main_content .= '<tr><td colspan="5" class="text-center">Nenhuma conta encontrada.</td></tr>';
	}
}
catch(PDOException $e)
{
	$main_content .= '<tr><td colspan="5" class="alert alert-error">Erro ao carregar contas.</td></tr>';
}

$main_content .= '</tbody></table></div></div></div>';
?>
