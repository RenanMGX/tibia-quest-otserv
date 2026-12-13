<?php
if(!defined('INITIALIZED'))
	exit;

if(!$admin_panel->canAccessModule('accounts'))
{
	$main_content .= '<div class="alert alert-error">Você não tem permissão para acessar o módulo de contas.</div>';
	return;
}

$account_action = isset($_REQUEST['account_action']) ? (string)$_REQUEST['account_action'] : '';
$search = isset($_GET['search']) ? trim((string)$_GET['search']) : '';
$csrf_token = AdminPanel::getCSRFToken();
$actorPerm = (int)$admin_panel->getPermissionLevel();
$canCreateAccount = $admin_panel->hasPermission('create_account');
$canEditAccount = $admin_panel->hasPermission('edit_account');
$canDeleteAccount = $admin_panel->hasPermission('delete_account');
$canBanAccount = $admin_panel->hasPermission('ban_account');
$isSuperAdmin = AdminDbEditor::isSuperAdmin($admin_panel);
$notice = AdminPanel::consumeFlash();

if($_SERVER['REQUEST_METHOD'] === 'POST')
{
	if(!AdminPanel::validateCSRFToken())
	{
		$notice = '<div class="alert alert-error">Token CSRF inválido. Operação cancelada.</div>';
		$account_action = '';
	}
}

if($account_action === 'create' && $_SERVER['REQUEST_METHOD'] === 'POST')
{
	if(!$canCreateAccount)
	{
		AdminPanel::redirectWithFlash('?subtopic=adminpanel&admin_module=accounts', '<div class="alert alert-error">Acesso negado: Moderadores não podem criar contas pelo painel.</div>');
	}

	$name = trim((string)$_POST['account_name']);
	$email = trim((string)$_POST['account_email']);
	$password = (string)$_POST['account_password'];
	$premdays = max(0, (int)$_POST['account_premdays']);
	$access = max(0, (int)$_POST['account_access_level']);

	$errors = array();
	if(strlen($name) < 3 || strlen($name) > 32)
		$errors[] = 'O nome deve ter entre 3 e 32 caracteres.';
	if(!preg_match('/^[a-zA-Z0-9_]+$/', $name))
		$errors[] = 'Use apenas letras, números e underscore.';
	if($email !== '' && !filter_var($email, FILTER_VALIDATE_EMAIL))
		$errors[] = 'O email informado é inválido.';
	if(strlen($password) < 6)
		$errors[] = 'A senha deve ter no mínimo 6 caracteres.';
	if(!in_array($access, array(0, 50, 100), true))
		$errors[] = 'Nível de acesso inválido.';
	if($access >= AdminPanel::PERM_ADMIN && !$isSuperAdmin)
		$errors[] = 'Apenas o Owner (9999) pode criar contas com nível Administrador (100).';

	if(empty($errors))
	{
		try
		{
			$existing = $SQL->query('SELECT id FROM accounts WHERE name = ' . $SQL->quote($name) . ' LIMIT 1')->fetch();
			if($existing)
				$errors[] = 'Já existe uma conta com esse nome.';
			else
			{
				$SQL->query('INSERT INTO accounts (name, password, type, email, creation, premdays, page_access) VALUES (' .
					$SQL->quote($name) . ', ' . $SQL->quote(sha1($password)) . ', 1, ' . $SQL->quote($email) . ', ' . time() . ', ' . $premdays . ', ' . $access . ');');
				$new_id = $SQL->lastInsertId();
				AdminPanel::logAction($account_logged->getId(), 'CREATE_ACCOUNT', 'Conta criada: ' . $name . ' (page_access=' . $access . ')', $new_id, true);
				AdminPanel::redirectWithFlash('?subtopic=adminpanel&admin_module=accounts', '<div class="alert alert-success">Conta <strong>' . htmlspecialchars($name) . '</strong> criada com sucesso.</div>');
			}
		}
		catch(PDOException $e)
		{
			AdminPanel::logAction($account_logged->getId(), 'CREATE_ACCOUNT', 'Erro ao criar conta: ' . $name, null, false);
			$errors[] = 'Não foi possível criar a conta.';
		}
	}

	if(!empty($errors))
		$notice .= '<div class="alert alert-error"><ul><li>' . implode('</li><li>', array_map('htmlspecialchars', $errors)) . '</li></ul></div>';
}

if($account_action === 'edit' && $_SERVER['REQUEST_METHOD'] === 'POST')
{
	if(!$canEditAccount)
	{
		AdminPanel::redirectWithFlash('?subtopic=adminpanel&admin_module=accounts', '<div class="alert alert-error">Acesso negado: Moderadores não podem editar credenciais ou VIP de contas.</div>');
	}

	$id = (int)$_POST['account_id'];
	$email = trim((string)$_POST['account_email']);
	$premdays = max(0, (int)$_POST['account_premdays']);
	$access = isset($_POST['account_access_level']) ? max(0, (int)$_POST['account_access_level']) : 0;
	$password = (string)$_POST['account_password'];

	$errors = array();
	$target_account = $SQL->query('SELECT id, name, page_access FROM accounts WHERE id = ' . $id . ' LIMIT 1')->fetch();
	if(!$target_account)
	{
		$errors[] = 'Conta não encontrada.';
	}
	else
	{
		$isTargetOwner = AdminPanel::isOwnerAccount((int)$target_account['id'], (string)$target_account['name']) || (int)$target_account['page_access'] >= AdminPanel::PERM_OWNER;
		$isSameAcc = ($id === (int)$account_logged->getId());

		if($isTargetOwner && !$isSuperAdmin)
			$errors[] = 'A conta Owner é protegida e não pode ser editada.';
		if(!$isSuperAdmin && !$isSameAcc && (int)$target_account['page_access'] >= AdminPanel::PERM_ADMIN)
			$errors[] = 'Apenas o Owner (9999) pode editar contas de outros Administradores (100).';
		if($isSuperAdmin && $access >= AdminPanel::PERM_OWNER && !$isTargetOwner)
			$errors[] = 'O nível Owner (9999) só pode ser atribuído diretamente no banco ou terminal.';
		if($email !== '' && !filter_var($email, FILTER_VALIDATE_EMAIL))
			$errors[] = 'O email informado é inválido.';
		if($password !== '' && strlen($password) < 6)
			$errors[] = 'A nova senha deve ter no mínimo 6 caracteres.';
		if($isSameAcc && $isSuperAdmin && $access < AdminPanel::PERM_OWNER)
			$errors[] = 'Não é permitido reduzir o próprio nível Owner.';
	}

	if(empty($errors))
	{
		try
		{
			$updates = array(
				'email = ' . $SQL->quote($email),
				'premdays = ' . $premdays
			);
			if($password !== '')
				$updates[] = 'password = ' . $SQL->quote(sha1($password));
			if($isSuperAdmin && in_array($access, array(0, 50, 100), true) && !AdminPanel::isOwnerAccount((int)$target_account['id'], (string)$target_account['name']))
				$updates[] = 'page_access = ' . $access;

			$SQL->query('UPDATE accounts SET ' . implode(', ', $updates) . ' WHERE id = ' . $id);
			AdminPanel::syncAccountRole($id, false);
			AdminPanel::logAction($account_logged->getId(), 'EDIT_ACCOUNT', 'Conta atualizada: ' . $target_account['name'] . ' (ID ' . $id . ')', $id, true);
			AdminPanel::redirectWithFlash('?subtopic=adminpanel&admin_module=accounts', '<div class="alert alert-success">Conta atualizada com sucesso.</div>');
		}
		catch(PDOException $e)
		{
			AdminPanel::logAction($account_logged->getId(), 'EDIT_ACCOUNT', 'Erro ao atualizar conta: ' . $id, $id, false);
			$errors[] = 'Não foi possível atualizar a conta.';
		}
	}

	if(!empty($errors))
		$notice .= '<div class="alert alert-error"><ul><li>' . implode('</li><li>', array_map('htmlspecialchars', $errors)) . '</li></ul></div>';
}

if($account_action === 'edit_full_db' && $_SERVER['REQUEST_METHOD'] === 'POST')
{
	$id = isset($_POST['account_id']) ? (int)$_POST['account_id'] : 0;
	if(!$isSuperAdmin)
	{
		$notice = '<div class="alert alert-error">Acesso negado: apenas o perfil Owner (9999) pode editar todas as colunas da tabela accounts.</div>';
	}
	else
	{
		$stmt = $SQL->prepare('SELECT * FROM accounts WHERE id = ? LIMIT 1');
		$stmt->execute(array($id));
		$target_account = $stmt->fetch(PDO::FETCH_ASSOC);
		if(!$target_account)
		{
			$notice = '<div class="alert alert-error">Conta não encontrada.</div>';
		}
		else
		{
			$res = AdminDbEditor::processUpdate($SQL, 'accounts', $id, $target_account, $_POST, array(
				'logged_account_id' => (int)$account_logged->getId()
			));
			if($res['ok'])
			{
				if(!empty($res['changed']))
				{
					// Se page_access mudou e type não foi forçado manualmente, garante consistência
					if(!AdminPanel::isOwnerAccount($id, (string)$target_account['name']))
					{
						$chkAcc = $SQL->query('SELECT page_access FROM accounts WHERE id = ' . (int)$id . ' LIMIT 1')->fetch();
						if($chkAcc && (int)$chkAcc['page_access'] < AdminPanel::PERM_OWNER)
							$SQL->prepare('UPDATE players SET group_id = 6 WHERE account_id = ? AND group_id = 7')->execute(array($id));
					}
					AdminPanel::logAction($account_logged->getId(), 'EDIT_ACCOUNT_FULL_DB', 'Conta ' . $target_account['name'] . ' (ID ' . $id . '): ' . $res['log_summary'], $id, true);
					$notice = '<div class="alert alert-success">Tabela <code>accounts</code> atualizada com sucesso (' . count($res['changed']) . ' coluna(s) alterada(s)).<br><small>' . htmlspecialchars($res['log_summary']) . '</small></div>';
				}
				else
				{
					$notice = '<div class="alert alert-success">Nenhuma coluna foi alterada.</div>';
				}
			}
			else
			{
				AdminPanel::logAction($account_logged->getId(), 'EDIT_ACCOUNT_FULL_DB', 'Erro ao atualizar conta ID ' . $id . ': ' . implode('; ', $res['errors']), $id, false);
				$notice = '<div class="alert alert-error"><ul><li>' . implode('</li><li>', array_map('htmlspecialchars', $res['errors'])) . '</li></ul></div>';
			}
		}
	}
	AdminPanel::redirectWithFlash('?subtopic=adminpanel&admin_module=accounts&account_action=edit&account_id=' . $id, $notice);
}

if(($account_action === 'ban' || $account_action === 'unban') && $_SERVER['REQUEST_METHOD'] === 'POST')
{
	$id = (int)$_POST['account_id'];
	$target_account = $SQL->query('SELECT id, name, page_access FROM accounts WHERE id = ' . $id . ' LIMIT 1')->fetch();
	$isTargetOwner = $target_account && (AdminPanel::isOwnerAccount((int)$target_account['id'], (string)$target_account['name']) || (int)$target_account['page_access'] >= AdminPanel::PERM_OWNER);

	if(!$canBanAccount)
	{
		$notice = '<div class="alert alert-error">Você não possui permissão para banir/desbanir contas.</div>';
	}
	elseif(!$target_account)
	{
		$notice = '<div class="alert alert-error">Conta não encontrada.</div>';
	}
	elseif($id === (int)$account_logged->getId())
	{
		$notice = '<div class="alert alert-error">Não é permitido banir a própria conta.</div>';
	}
	elseif($isTargetOwner)
	{
		$notice = '<div class="alert alert-error">A conta Owner é protegida e não pode ser banida.</div>';
	}
	elseif(!$isSuperAdmin && (int)$target_account['page_access'] >= $actorPerm)
	{
		$notice = '<div class="alert alert-error">Você não pode banir ou desbanir uma conta com nível igual ou superior ao seu (' . htmlspecialchars(AdminPanel::getAccountAccessLabel((int)$target_account['page_access'])) . ').</div>';
	}
	else
	{
		try
		{
			if($account_action === 'ban')
			{
				$reason = trim((string)$_POST['ban_reason']);
				if($reason === '')
					$reason = 'Banimento administrativo';
				$days = max(0, (int)$_POST['ban_days']);
				$expires = $days > 0 ? time() + ($days * 86400) : 0;
				$moderator = $SQL->query('SELECT id FROM players WHERE account_id = ' . (int)$account_logged->getId() . ' ORDER BY id ASC LIMIT 1')->fetch();
				$banned_by = $moderator ? (int)$moderator['id'] : 1;
				$SQL->query('INSERT INTO account_bans (account_id, reason, banned_at, expires_at, banned_by) VALUES (' .
					$id . ', ' . $SQL->quote($reason) . ', ' . time() . ', ' . $expires . ', ' . $banned_by . ')
					ON DUPLICATE KEY UPDATE reason = VALUES(reason), banned_at = VALUES(banned_at), expires_at = VALUES(expires_at), banned_by = VALUES(banned_by);');
				AdminPanel::logAction($account_logged->getId(), 'BAN_ACCOUNT', 'Conta banida: ' . $target_account['name'] . ' (ID ' . $id . ') - ' . $reason, $id, true);
				$notice = '<div class="alert alert-success">Conta <strong>' . htmlspecialchars($target_account['name']) . '</strong> banida com sucesso.</div>';
			}
			else
			{
				$SQL->query('DELETE FROM account_bans WHERE account_id = ' . $id);
				AdminPanel::logAction($account_logged->getId(), 'UNBAN_ACCOUNT', 'Conta desbanida: ' . $target_account['name'] . ' (ID ' . $id . ')', $id, true);
				$notice = '<div class="alert alert-success">Conta <strong>' . htmlspecialchars($target_account['name']) . '</strong> desbanida com sucesso.</div>';
			}
		}
		catch(PDOException $e)
		{
			AdminPanel::logAction($account_logged->getId(), strtoupper($account_action) . '_ACCOUNT', 'Erro na conta: ' . $id, $id, false);
			$notice = '<div class="alert alert-error">Não foi possível executar a operação.</div>';
		}
	}
	$redirectUrl = '?subtopic=adminpanel&admin_module=accounts';
	if($search !== '')
		$redirectUrl .= '&search=' . urlencode($search);
	AdminPanel::redirectWithFlash($redirectUrl, $notice);
}

if($account_action === 'delete' && $_SERVER['REQUEST_METHOD'] === 'POST')
{
	$id = isset($_POST['account_id']) ? (int)$_POST['account_id'] : 0;
	$stmt = $SQL->prepare('SELECT id, name, page_access FROM accounts WHERE id = ? LIMIT 1');
	$stmt->execute(array($id));
	$target_account = $stmt->fetch();
	$isTargetOwner = $target_account && (AdminPanel::isOwnerAccount((int)$target_account['id'], (string)$target_account['name']) || (int)$target_account['page_access'] >= AdminPanel::PERM_OWNER);

	if(!$canDeleteAccount)
	{
		$notice = '<div class="alert alert-error">Você não tem permissão para apagar contas (requer Administrador 100 ou Owner 9999).</div>';
	}
	elseif(!$target_account)
	{
		$notice = '<div class="alert alert-error">Conta não encontrada.</div>';
	}
	elseif($id === (int)$account_logged->getId())
	{
		$notice = '<div class="alert alert-error">Não é permitido apagar a própria conta administrativa.</div>';
	}
	elseif($isTargetOwner)
	{
		$notice = '<div class="alert alert-error">A conta Owner é protegida e não pode ser apagada.</div>';
	}
	elseif(!$isSuperAdmin && (int)$target_account['page_access'] >= AdminPanel::PERM_ADMIN)
	{
		$notice = '<div class="alert alert-error">Apenas o Owner (9999) pode apagar contas de Administradores (100).</div>';
	}
	else
	{
		try
		{
			$onlineStmt = $SQL->prepare('SELECT COUNT(*) FROM players p INNER JOIN players_online po ON po.player_id = p.id WHERE p.account_id = ?');
			$onlineStmt->execute(array($id));
			$onlineCount = (int)$onlineStmt->fetchColumn();

			if($onlineCount > 0)
			{
				$notice = '<div class="alert alert-error">Esta conta possui personagem(ns) online no momento. Dê kick no(s) personagem(ns) antes de apagar a conta.</div>';
			}
			else
			{
				$charStmt = $SQL->prepare('SELECT id FROM players WHERE account_id = ?');
				$charStmt->execute(array($id));
				$charIds = $charStmt->fetchAll(PDO::FETCH_COLUMN);

				$SQL->beginTransaction();
				if(!empty($charIds))
				{
					$inPlaceholders = implode(',', array_fill(0, count($charIds), '?'));
					$updHouses = $SQL->prepare('UPDATE houses SET owner = 0 WHERE owner IN (' . $inPlaceholders . ')');
					$updHouses->execute($charIds);
					$updMarriage = $SQL->prepare('UPDATE players SET marriage_status = 0, marriage_spouse = 0 WHERE marriage_spouse IN (' . $inPlaceholders . ')');
					$updMarriage->execute($charIds);
					$delPlayers = $SQL->prepare('DELETE FROM players WHERE account_id = ?');
					$delPlayers->execute(array($id));
				}
				$delBans = $SQL->prepare('DELETE FROM account_bans WHERE account_id = ?');
				$delBans->execute(array($id));
				$delAcc = $SQL->prepare('DELETE FROM accounts WHERE id = ?');
				$delAcc->execute(array($id));
				$SQL->commit();

				AdminPanel::logAction(
					$account_logged->getId(),
					'DELETE_ACCOUNT',
					'Conta apagada: ' . $target_account['name'] . ' (ID ' . $id . ', ' . count($charIds) . ' personagem(ns))',
					$id,
					true
				);
				$notice = '<div class="alert alert-success">Conta <strong>' . htmlspecialchars($target_account['name']) . '</strong> e seus ' . count($charIds) . ' personagem(ns) foram apagados com sucesso.</div>';
			}
		}
		catch(PDOException $e)
		{
			if($SQL->inTransaction())
				$SQL->rollBack();
			AdminPanel::logAction($account_logged->getId(), 'DELETE_ACCOUNT', 'Erro ao apagar conta ID ' . $id . ': ' . $e->getMessage(), $id, false);
			$notice = '<div class="alert alert-error">Não foi possível apagar a conta.</div>';
		}
	}
	$redirectUrl = '?subtopic=adminpanel&admin_module=accounts';
	if($search !== '')
		$redirectUrl .= '&search=' . urlencode($search);
	AdminPanel::redirectWithFlash($redirectUrl, $notice);
}

$subtitleByRole = $isSuperAdmin
	? 'Modo Owner (9999): Criar, editar (inclusive Editor DB Completo), banir e excluir contas'
	: ($canEditAccount ? 'Modo Administrador (100): Criar, editar email/senha/VIP, banir e excluir contas de Players e Moderadores' : 'Modo Moderador (50): Consultar contas e banir/desbanir contas de Player Normal');

$main_content .= '<div class="admin-container"><div class="admin-header"><h1>Gerenciar Contas</h1><p class="subtitle">' . htmlspecialchars($subtitleByRole) . '</p></div><div class="admin-content">' . $notice;

if($account_action === 'create' && $canCreateAccount)
{
	$main_content .= '<div class="form-section"><h2>Criar Nova Conta</h2><form method="POST" class="admin-form">
		<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '">
		<input type="hidden" name="account_action" value="create">
		<div class="form-group"><label>Nome da conta</label><input name="account_name" class="form-control" minlength="3" maxlength="32" required></div>
		<div class="form-group"><label>Email</label><input name="account_email" type="email" class="form-control"></div>
		<div class="form-group"><label>Senha</label><input name="account_password" type="password" class="form-control" minlength="6" required></div>
		<div class="form-group"><label>Dias premium</label><input name="account_premdays" type="number" min="0" value="0" class="form-control"></div>
		<div class="form-group"><label>Nível de acesso no site (page_access)</label><select name="account_access_level" class="form-control"><option value="0">0 - Player Normal</option><option value="50">50 - Moderador</option>';
	if($isSuperAdmin)
		$main_content .= '<option value="100">100 - Administrador</option>';
	$main_content .= '</select></div>
		<div class="form-actions"><button type="submit" class="btn btn-success">Criar conta</button><a href="?subtopic=adminpanel&amp;admin_module=accounts" class="btn btn-secondary">Cancelar</a></div>
	</form></div>';
}
elseif($account_action === 'edit')
{
	$id = isset($_GET['account_id']) ? (int)$_GET['account_id'] : 0;
	$stmt = $SQL->prepare('SELECT * FROM accounts WHERE id = ? LIMIT 1');
	$stmt->execute(array($id));
	$account = $stmt->fetch(PDO::FETCH_ASSOC);
	if($account)
	{
		$isTargetOwner = AdminPanel::isOwnerAccount((int)$account['id'], (string)$account['name']) || (int)$account['page_access'] >= AdminPanel::PERM_OWNER;
		$isSameAcc = ((int)$account['id'] === (int)$account_logged->getId());
		$targetAccessLabel = AdminPanel::getAccountAccessLabel((int)$account['page_access'], $isTargetOwner);

		$banStmt = $SQL->prepare('SELECT reason, expires_at FROM account_bans WHERE account_id = ? AND (expires_at = 0 OR expires_at > UNIX_TIMESTAMP()) LIMIT 1');
		$banStmt->execute(array($id));
		$activeBan = $banStmt->fetch(PDO::FETCH_ASSOC);

		$charsStmt = $SQL->prepare('SELECT id, name, level, vocation, group_id FROM players WHERE account_id = ? ORDER BY group_id DESC, level DESC, name ASC');
		$charsStmt->execute(array($id));
		$accChars = $charsStmt->fetchAll(PDO::FETCH_ASSOC);

		$main_content .= '<div style="margin-bottom:12px;"><a href="?subtopic=adminpanel&amp;admin_module=accounts" class="btn btn-secondary">&laquo; Voltar para lista de contas</a></div>';

		$main_content .= '<div class="table-section" style="padding:12px;background:#fdf9f1;border:1px solid #d4c0a1;border-radius:6px;">
			<h2 style="margin:0 0 6px;">Conta: ' . htmlspecialchars($account['name']) . ' <small style="font-weight:normal;color:#6b543b;">(ID #' . (int)$account['id'] . ')</small></h2>
			<div class="admin-summary-grid">
				<div class="admin-summary-card"><span class="label">Status</span><span class="value">' . ($activeBan ? '<span class="status-error">Banida</span>' : '<span class="status-success">Ativa</span>') . '</span></div>
				<div class="admin-summary-card"><span class="label">Acesso Site (page_access)</span><span class="value">' . htmlspecialchars($targetAccessLabel) . ' (' . (int)$account['page_access'] . ')</span></div>
				<div class="admin-summary-card"><span class="label">Dias Premium</span><span class="value">' . (int)$account['premdays'] . ' dias</span></div>
				<div class="admin-summary-card"><span class="label">Premium Points / Coins</span><span class="value">' . (int)(isset($account['premium_points']) ? $account['premium_points'] : 0) . ' pts &bull; ' . (int)(isset($account['coins']) ? $account['coins'] : 0) . ' coins</span></div>
			</div>';

		if(!empty($accChars))
		{
			$charLinks = array();
			foreach($accChars as $c)
			{
				$cRole = AdminPanel::getCharacterGroupName((int)$c['group_id']);
				$roleTag = (int)$c['group_id'] > 1 ? (' [' . $cRole . ']') : '';
				$charLinks[] = '<a href="?subtopic=adminpanel&amp;admin_module=character_management&amp;manage_char=' . (int)$c['id'] . '" class="btn btn-secondary" style="padding:3px 8px;font-size:11px;text-decoration:none;">' . htmlspecialchars($c['name'] . $roleTag) . ' (Lvl ' . (int)$c['level'] . ')</a>';
			}
			$main_content .= '<div style="margin-top:10px;display:flex;flex-wrap:wrap;gap:6px;align-items:center;"><strong style="font-size:12px;color:#5a2d0c;">Personagens (' . count($accChars) . '):</strong> ' . implode(' ', $charLinks) . '</div>';
		}
		$main_content .= '</div>';

		if($isSuperAdmin)
		{
			$accountCols = AdminDbEditor::getTableColumns($SQL, 'accounts');
			$main_content .= AdminDbEditor::renderEditorHtml(
				'accounts',
				$account,
				$accountCols,
				AdminDbEditor::getAccountGroups(),
				$csrf_token,
				array('account_action' => 'edit_full_db', 'account_id' => (int)$account['id']),
				array(
					'title' => 'Editor Completo da Conta: ' . $account['name'],
					'subtitle' => 'Todas as colunas da tabela accounts disponíveis para edição direta pelo Owner (9999).',
					'select_options' => array(
						'type' => AdminPanel::getEngineAccountTypes(),
						'page_access' => AdminPanel::getAccountAccessLevels()
					)
				)
			);
		}
		elseif($canEditAccount && !$isTargetOwner && ((int)$account['page_access'] < AdminPanel::PERM_ADMIN || $isSameAcc))
		{
			$main_content .= '<div class="form-section" style="margin-top:12px;"><h2>Editar Conta</h2><form method="POST" class="admin-form">
				<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '">
				<input type="hidden" name="account_action" value="edit">
				<input type="hidden" name="account_id" value="' . (int)$account['id'] . '">
				<input type="hidden" name="account_access_level" value="' . (int)$account['page_access'] . '">
				<div class="form-group"><label>Email</label><input name="account_email" type="email" value="' . htmlspecialchars($account['email']) . '" class="form-control"></div>
				<div class="form-group"><label>Dias premium</label><input name="account_premdays" type="number" min="0" value="' . (int)$account['premdays'] . '" class="form-control"></div>
				<div class="form-group"><label>Nova senha</label><input name="account_password" type="password" minlength="6" class="form-control"><small>Deixe em branco para manter a senha atual.</small></div>
				<div class="form-actions"><button type="submit" class="btn btn-success">Salvar alterações</button><a href="?subtopic=adminpanel&amp;admin_module=accounts" class="btn btn-secondary">Cancelar</a></div></form></div>';
			$main_content .= '<div class="dbe-info-banner"><strong>Nota:</strong> A alteração de <code>page_access</code> e o Editor Completo do Banco são exclusivos do <strong>Owner (9999)</strong>.</div>';
		}
		elseif(!$canEditAccount)
		{
			$main_content .= '<div class="dbe-info-banner" style="margin-top:12px;"><strong>Modo Moderador (50):</strong> Visualização somente leitura. Moderadores podem banir/desbanir contas de Player Normal (0), mas não podem alterar senhas, e-mails ou dias VIP.</div>';
		}
		else
		{
			$main_content .= '<div class="alert alert-error" style="margin-top:12px;">Esta conta possui nível administrativo protegido e só pode ser editada pelo Owner (9999).</div>';
		}
	}
	else
	{
		$main_content .= '<div class="alert alert-error">Conta não encontrada.</div>';
	}
}
elseif($account_action === 'ban')
{
	$id = isset($_GET['account_id']) ? (int)$_GET['account_id'] : 0;
	$target_account = $SQL->query('SELECT id, name, page_access FROM accounts WHERE id = ' . $id . ' LIMIT 1')->fetch();
	$isTargetOwner = $target_account && (AdminPanel::isOwnerAccount((int)$target_account['id'], (string)$target_account['name']) || (int)$target_account['page_access'] >= AdminPanel::PERM_OWNER);

	if(!$target_account)
	{
		$main_content .= '<div class="alert alert-error">Conta não encontrada.</div>';
	}
	elseif($isTargetOwner || (!$isSuperAdmin && (int)$target_account['page_access'] >= $actorPerm))
	{
		$main_content .= '<div class="alert alert-error">Você não possui permissão para banir esta conta (' . htmlspecialchars(AdminPanel::getAccountAccessLabel((int)$target_account['page_access'], $isTargetOwner)) . ').</div>';
	}
	else
	{
		$main_content .= '<div class="form-section"><h2>Banir Conta: ' . htmlspecialchars($target_account['name']) . '</h2><form method="POST" class="admin-form">
			<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '">
			<input type="hidden" name="account_action" value="ban"><input type="hidden" name="account_id" value="' . $id . '">
			<div class="form-group"><label>Motivo</label><input name="ban_reason" class="form-control" maxlength="255" required></div>
			<div class="form-group"><label>Duração em dias</label><input name="ban_days" type="number" min="0" value="7" class="form-control"><small>Use 0 para banimento permanente.</small></div>
			<div class="form-actions"><button type="submit" class="btn btn-primary">Aplicar banimento</button><a href="?subtopic=adminpanel&amp;admin_module=accounts" class="btn btn-secondary">Cancelar</a></div>
		</form></div>';
	}
}
else
{
	$main_content .= '<div class="actions-bar">';
	if($canCreateAccount)
		$main_content .= '<a href="?subtopic=adminpanel&amp;admin_module=accounts&amp;account_action=create" class="btn btn-primary">+ Criar Conta</a>';
	$main_content .= '<form method="GET" class="search-box"><input type="hidden" name="subtopic" value="adminpanel"><input type="hidden" name="admin_module" value="accounts"><input type="text" name="search" value="' . htmlspecialchars($search) . '" placeholder="Buscar por nome ou email..." class="form-control"><button type="submit" class="btn btn-secondary">Buscar</button></form></div>
		<div class="table-section"><h2>Contas Registradas</h2><table class="admin-table"><thead><tr><th>ID</th><th>Nome</th><th>Email</th><th>Premium</th><th>Acesso Site</th><th>Status</th><th>Ações</th></tr></thead><tbody>';

	try
	{
		$where = '';
		if($search !== '')
		{
			$s = $SQL->quote('%' . $search . '%');
			$where = ' WHERE a.name LIKE ' . $s . ' OR a.email LIKE ' . $s;
		}
		$accounts = $SQL->query('SELECT a.id, a.name, a.email, a.premdays, a.page_access,
			EXISTS(SELECT 1 FROM account_bans b WHERE b.account_id = a.id AND (b.expires_at = 0 OR b.expires_at > UNIX_TIMESTAMP())) AS banned
			FROM accounts a' . $where . ' ORDER BY a.page_access DESC, a.creation DESC LIMIT 200')->fetchAll();

		if(!empty($accounts))
		{
			foreach($accounts as $acc)
			{
				$accId = (int)$acc['id'];
				$accPageAccess = (int)$acc['page_access'];
				$is_owner = AdminPanel::isOwnerAccount($accId, (string)$acc['name']) || $accPageAccess >= AdminPanel::PERM_OWNER;
				$is_same = ($accId === (int)$account_logged->getId());
				$access_text = AdminPanel::getAccountAccessLabel($accPageAccess, $is_owner);

				$status = $acc['banned'] ? '<span class="status-error">Banida</span>' : '<span class="status-success">Ativa</span>';

				if($isSuperAdmin)
					$viewLabel = 'Editar (DB)';
				elseif($canEditAccount && !$is_owner && ($accPageAccess < AdminPanel::PERM_ADMIN || $is_same))
					$viewLabel = 'Editar';
				else
					$viewLabel = 'Ver';

				$actions = '<a href="?subtopic=adminpanel&amp;admin_module=accounts&amp;account_action=edit&amp;account_id=' . $accId . '" class="action-link">' . $viewLabel . '</a>';

				$canBanRow = $canBanAccount && !$is_same && !$is_owner && ($isSuperAdmin || $accPageAccess < $actorPerm);
				if($canBanRow)
				{
					if($acc['banned'])
					{
						$actions .= ' | <form method="POST" style="display:inline"><input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '"><input type="hidden" name="account_action" value="unban"><input type="hidden" name="account_id" value="' . $accId . '"><button type="submit" class="action-link action-button" onclick="return confirm(\'Desbanir esta conta?\')">Desbanir</button></form>';
					}
					else
					{
						$actions .= ' | <a href="?subtopic=adminpanel&amp;admin_module=accounts&amp;account_action=ban&amp;account_id=' . $accId . '" class="action-link">Banir</a>';
					}
				}

				$canDeleteRow = $canDeleteAccount && !$is_same && !$is_owner && ($isSuperAdmin || $accPageAccess < AdminPanel::PERM_ADMIN);
				if($canDeleteRow)
				{
					$actions .= ' | <form method="POST" style="display:inline"><input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '"><input type="hidden" name="account_action" value="delete"><input type="hidden" name="account_id" value="' . $accId . '"><button type="submit" class="action-link action-button" style="color:#c0392b;" onclick="return confirm(\'ATENÇÃO: Isso apagará permanentemente a conta ' . htmlspecialchars(addslashes($acc['name'])) . ' e TODOS os seus personagens. Deseja continuar?\')">Excluir</button></form>';
				}

				$main_content .= '<tr><td>' . $accId . '</td><td><strong>' . htmlspecialchars($acc['name']) . '</strong></td><td>' . htmlspecialchars($acc['email'] ?: '-') . '</td><td>' . (int)$acc['premdays'] . ' dias</td><td><strong>' . htmlspecialchars($access_text) . '</strong> <small style="color:#6b543b;">(' . $accPageAccess . ')</small></td><td>' . $status . '</td><td>' . $actions . '</td></tr>';
			}
		}
		else
		{
			$main_content .= '<tr><td colspan="7" class="text-center">Nenhuma conta encontrada.</td></tr>';
		}
	}
	catch(PDOException $e)
	{
		$main_content .= '<tr><td colspan="7" class="alert alert-error">Erro ao carregar contas.</td></tr>';
	}
	$main_content .= '</tbody></table></div>';
}

$main_content .= '</div></div>';
?>
