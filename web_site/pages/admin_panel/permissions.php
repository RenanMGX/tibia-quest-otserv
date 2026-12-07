<?php
if(!defined('INITIALIZED'))
	exit;

$notice = AdminPanel::consumeFlash();
$csrf_token = AdminPanel::getCSRFToken();

if($_SERVER['REQUEST_METHOD'] === 'POST')
{
	if(!AdminPanel::validateCSRFToken())
	{
		$notice = '<div class="alert alert-error">Token CSRF inválido. Operação cancelada.</div>';
	}
	elseif($admin_panel->getPermissionLevel() < AdminPanel::PERM_SUPER_ADMIN)
	{
		$notice = '<div class="alert alert-error">Apenas Super Admin pode alterar permissões.</div>';
	}
	else
	{
		$id = (int)$_POST['account_id'];
		$access = (int)$_POST['page_access'];
		$target = $SQL->query('SELECT id, name, page_access FROM accounts WHERE id = ' . $id . ' LIMIT 1')->fetch();
		if(!in_array($access, array(0, 50, 100, 9999), true))
		{
			$notice = '<div class="alert alert-error">Nível de acesso inválido.</div>';
		}
		elseif($target && AdminPanel::isOwnerAccount((int)$target['id'], (string)$target['name']))
		{
			$notice = '<div class="alert alert-error">A conta do Administrador Dono é protegida.</div>';
		}
		elseif($access >= AdminPanel::PERM_SUPER_ADMIN)
		{
			$notice = '<div class="alert alert-error">O cargo Super Admin 9999 só pode ser criado diretamente no banco ou por terminal.</div>';
		}
		elseif($id === (int)$account_logged->getId())
		{
			$notice = '<div class="alert alert-error">Não é permitido alterar o próprio nível de acesso.</div>';
		}
		else
		{
			try
			{
				$SQL->query('UPDATE accounts SET page_access = ' . $access . ' WHERE id = ' . $id);
				AdminPanel::logAction($account_logged->getId(), 'CHANGE_PERMISSION', 'Conta ' . $id . ' alterada para nível ' . $access, $id, true);
				$notice = '<div class="alert alert-success">Permissão atualizada.</div>';
			}
			catch(PDOException $e)
			{
				AdminPanel::logAction($account_logged->getId(), 'CHANGE_PERMISSION', 'Erro ao alterar conta ' . $id, $id, false);
				$notice = '<div class="alert alert-error">Não foi possível atualizar a permissão.</div>';
			}
		}
	}
	AdminPanel::redirectWithFlash('?subtopic=adminpanel&admin_module=permissions', $notice);
}

$main_content .= '<div class="admin-container"><div class="admin-header"><h1>Gerenciar Permissões</h1><p class="subtitle">Definir níveis administrativos das contas</p></div><div class="admin-content">' . $notice;
$main_content .= '<div class="table-section"><h2>Contas Administrativas</h2><table class="admin-table"><thead><tr><th>Conta</th><th>Nível atual</th><th>Email</th><th>Alterar nível</th></tr></thead><tbody>';

try
{
	$admins = $SQL->query('SELECT id, name, page_access, email FROM accounts WHERE page_access >= 50 OR id = ' . (int)$account_logged->getId() . ' ORDER BY page_access DESC, name ASC')->fetchAll();
	if(!empty($admins))
	{
		foreach($admins as $admin)
		{
			$is_owner = AdminPanel::isOwnerAccount((int)$admin['id'], (string)$admin['name']);
			$access_text = 'Moderador';
			if($is_owner) $access_text = 'Administrador Dono';
			elseif((int)$admin['page_access'] >= 9999) $access_text = 'Super Admin';
			elseif((int)$admin['page_access'] >= 100) $access_text = 'Admin';

			$control = '<span class="status-error">Conta atual</span>';
			if((int)$admin['id'] !== (int)$account_logged->getId())
			{
				$control = '<form method="POST" class="permission-form">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '">
					<input type="hidden" name="account_id" value="' . (int)$admin['id'] . '">
					<select name="page_access" class="form-control-small">';
				foreach(array(0 => 'Usuário', 50 => 'Moderador', 100 => 'Admin do Jogo') as $level => $label)
					$control .= '<option value="' . $level . '"' . ((int)$admin['page_access'] === $level ? ' selected' : '') . '>' . $label . '</option>';
				$control .= '</select><button type="submit" class="btn btn-secondary">Salvar</button></form>';
			}

			$main_content .= '<tr><td><strong>' . htmlspecialchars($admin['name']) . '</strong></td><td>' . $access_text . ' (' . (int)$admin['page_access'] . ')</td><td>' . htmlspecialchars($admin['email'] ?: '-') . '</td><td>' . $control . '</td></tr>';
		}
	}
	else
	{
		$main_content .= '<tr><td colspan="4" class="text-center">Nenhuma conta administrativa encontrada.</td></tr>';
	}
}
catch(PDOException $e)
{
	$main_content .= '<tr><td colspan="4" class="alert alert-error">Erro ao carregar contas.</td></tr>';
}

$main_content .= '</tbody></table></div>';
$main_content .= '<div class="table-section"><h2>Níveis de referência</h2><table class="admin-table"><thead><tr><th>Nível</th><th>Função</th></tr></thead><tbody>
<tr><td>50</td><td>Moderador — contas e personagens</td></tr>
<tr><td>100</td><td>Admin — gestão operacional e logs</td></tr>
<tr><td>9999</td><td>Super Admin — inclui permissões e todos os módulos</td></tr>
</tbody></table></div></div></div>';
?>
