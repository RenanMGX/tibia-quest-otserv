<?php
if(!defined('INITIALIZED'))
	exit;

if(!$admin_panel->canAccessModule('permissions') || !$admin_panel->isOwner())
{
	$main_content .= '<div class="alert alert-error">Acesso negado. Apenas o Owner (9999) pode gerenciar os níveis de acesso das contas no site.</div>';
	return;
}

$notice = AdminPanel::consumeFlash();
$csrf_token = AdminPanel::getCSRFToken();
$search = isset($_GET['search']) ? trim((string)$_GET['search']) : '';

if($_SERVER['REQUEST_METHOD'] === 'POST')
{
	if(!AdminPanel::validateCSRFToken())
	{
		$notice = '<div class="alert alert-error">Token CSRF inválido. Operação cancelada.</div>';
	}
	elseif(!$admin_panel->isOwner())
	{
		$notice = '<div class="alert alert-error">Apenas o Owner (9999) pode alterar permissões de contas.</div>';
	}
	else
	{
		$id = isset($_POST['account_id']) ? (int)$_POST['account_id'] : 0;
		$access = isset($_POST['page_access']) ? (int)$_POST['page_access'] : -1;
		$stmt = $SQL->prepare('SELECT id, name, page_access FROM accounts WHERE id = ? LIMIT 1');
		$stmt->execute(array($id));
		$target = $stmt->fetch(PDO::FETCH_ASSOC);

		if(!$target)
		{
			$notice = '<div class="alert alert-error">Conta não encontrada.</div>';
		}
		elseif(!in_array($access, array(0, 50, 100), true))
		{
			$notice = '<div class="alert alert-error">Nível de acesso inválido. O nível Owner (9999) é exclusivo do dono do servidor via terminal/banco.</div>';
		}
		elseif(AdminPanel::isOwnerAccount((int)$target['id'], (string)$target['name']))
		{
			$notice = '<div class="alert alert-error">A conta Owner do servidor é protegida e não pode ser rebaixada pelo painel.</div>';
		}
		elseif($id === (int)$account_logged->getId())
		{
			$notice = '<div class="alert alert-error">Não é permitido alterar o próprio nível de acesso.</div>';
		}
		else
		{
			try
			{
				$SQL->prepare('UPDATE accounts SET page_access = ? WHERE id = ?')->execute(array($access, $id));
				AdminPanel::syncAccountRole($id, false);
				$label = AdminPanel::getAccountAccessLabel($access, false);
				AdminPanel::logAction($account_logged->getId(), 'CHANGE_PERMISSION', 'Conta ' . $target['name'] . ' (ID ' . $id . ') alterada para ' . $label . ' (' . $access . ')', $id, true);
				$notice = '<div class="alert alert-success">Acesso da conta <strong>' . htmlspecialchars($target['name']) . '</strong> atualizado para <strong>' . htmlspecialchars($label) . ' (' . $access . ')</strong>.</div>';
			}
			catch(PDOException $e)
			{
				AdminPanel::logAction($account_logged->getId(), 'CHANGE_PERMISSION', 'Erro ao alterar conta ' . $id, $id, false);
				$notice = '<div class="alert alert-error">Não foi possível atualizar a permissão.</div>';
			}
		}
	}

	$redirectUrl = '?subtopic=adminpanel&admin_module=permissions';
	if($search !== '')
		$redirectUrl .= '&search=' . urlencode($search);
	AdminPanel::redirectWithFlash($redirectUrl, $notice);
}

$main_content .= '<div class="admin-container"><div class="admin-header"><h1>Permissões de Contas no Site</h1><p class="subtitle">Exclusivo Owner (9999): Definir acesso ao Admin Panel (0 = Player Normal, 50 = Moderador, 100 = Administrador, 9999 = Owner)</p></div><div class="admin-content">' . $notice;

$main_content .= '<form method="GET" class="search-box" style="margin-bottom:18px;display:flex;gap:8px;flex-wrap:wrap;">
	<input type="hidden" name="subtopic" value="adminpanel">
	<input type="hidden" name="admin_module" value="permissions">
	<input type="text" name="search" value="' . htmlspecialchars($search) . '" placeholder="Buscar qualquer conta para promover ou alterar acesso..." class="form-control" style="max-width:340px;">
	<button type="submit" class="btn btn-primary">Buscar Conta</button>
	<a href="?subtopic=adminpanel&amp;admin_module=permissions" class="btn btn-secondary">Ver Equipe do Site</a>
</form>';

$main_content .= '<div class="table-section"><h2>' . ($search !== '' ? 'Resultado da Busca de Contas' : 'Contas com Acesso ao Painel Administrativo') . '</h2><table class="admin-table"><thead><tr><th>Conta</th><th>Nível de Acesso (page_access)</th><th>Email</th><th>Alterar Acesso</th></tr></thead><tbody>';

try
{
	if($search !== '')
	{
		$s = $SQL->quote('%' . $search . '%');
		$accountsList = $SQL->query('SELECT id, name, page_access, email FROM accounts WHERE name LIKE ' . $s . ' OR email LIKE ' . $s . ' ORDER BY page_access DESC, name ASC LIMIT 100')->fetchAll();
	}
	else
	{
		$accountsList = $SQL->query('SELECT id, name, page_access, email FROM accounts WHERE page_access >= 50 OR id = ' . (int)$account_logged->getId() . ' ORDER BY page_access DESC, name ASC')->fetchAll();
	}

	if(!empty($accountsList))
	{
		foreach($accountsList as $acc)
		{
			$is_owner = AdminPanel::isOwnerAccount((int)$acc['id'], (string)$acc['name']);
			$access_text = AdminPanel::getAccountAccessLabel((int)$acc['page_access'], $is_owner);

			$control = '<span class="status-error">' . ($is_owner ? 'Owner Protegido' : 'Conta atual') . '</span>';
			if(!$is_owner && (int)$acc['id'] !== (int)$account_logged->getId())
			{
				$control = '<form method="POST" class="permission-form" style="display:flex;gap:6px;align-items:center;">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '">
					<input type="hidden" name="account_id" value="' . (int)$acc['id'] . '">
					<select name="page_access" class="form-control-small">';
				foreach(array(0 => '0 - Player Normal', 50 => '50 - Moderador', 100 => '100 - Administrador') as $level => $label)
					$control .= '<option value="' . $level . '"' . ((int)$acc['page_access'] === $level ? ' selected' : '') . '>' . htmlspecialchars($label) . '</option>';
				$control .= '</select><button type="submit" class="btn btn-secondary">Salvar</button></form>';
			}

			$main_content .= '<tr>
				<td><strong>' . htmlspecialchars($acc['name']) . '</strong></td>
				<td><strong>' . htmlspecialchars($access_text) . '</strong> <small style="color:#6b543b;">(' . (int)$acc['page_access'] . ')</small></td>
				<td>' . htmlspecialchars($acc['email'] ?: '-') . '</td>
				<td>' . $control . '</td>
			</tr>';
		}
	}
	else
	{
		$main_content .= '<tr><td colspan="4" class="text-center">Nenhuma conta encontrada.</td></tr>';
	}
}
catch(PDOException $e)
{
	$main_content .= '<tr><td colspan="4" class="alert alert-error">Erro ao carregar contas.</td></tr>';
}

$main_content .= '</tbody></table></div>';
$main_content .= '<div class="table-section"><h2>Separação Oficial de Acessos no Site &amp; Painel Admin</h2><table class="admin-table"><thead><tr><th>page_access</th><th>Perfil</th><th>Acesso ao Admin Panel</th><th>O que pode fazer</th></tr></thead><tbody>
<tr><td><strong>0</strong></td><td>Player Normal</td><td>Não</td><td>Apenas conta comum do site e jogo.</td></tr>
<tr><td><strong>50</strong></td><td>Moderador</td><td>Sim (Moderação)</td><td>Dashboard, consultar contas/personagens, Kick, Templo, Remover Skull, Banir/Desbanir jogadores normais (0), gerenciar cargo Tutor (2), publicar Notícias e Pesquisar Itens.</td></tr>
<tr><td><strong>100</strong></td><td>Administrador</td><td>Sim (Operacional)</td><td>Tudo do Moderador + criar/editar/excluir contas (&lt;100), editar atributos/VIP, gerenciar Coins, enviar itens, disparar boosts/eventos, Banir IP, gerenciar Senior Tutor (3), GM (4) e CM (5), Sistemas, Comandos do Servidor, Eventos Sazonais, Shop Admin e Logs de Auditoria.</td></tr>
<tr><td><strong>9999</strong></td><td>Owner</td><td>Sim (Total / Dono)</td><td>Tudo do Administrador + módulo Permissões, criar/gerenciar Administradores (100), Editor Completo de todas as colunas do Banco (accounts/players), promover GOD (6) em outras contas e cargo exclusivo <strong>GOD Owner (7)</strong>.</td></tr>
</tbody></table></div></div></div>';
?>
