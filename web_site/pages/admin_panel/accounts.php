<?php
if(!defined('INITIALIZED'))
	exit;

// Admin Panel - Account Management
// Manage user accounts: create, edit, delete, ban/unban

$main_content .= '<div class="admin-container">
	<div class="admin-header">
		<h1>Gerenciar Contas</h1>
		<p class="subtitle">Visualizar, criar, editar e gerenciar contas de usuários</p>
	</div>

	<div class="admin-content">';

// Handle account actions
$account_action = isset($_REQUEST['account_action']) ? (string)$_REQUEST['account_action'] : '';

// Validate CSRF token for POST actions
if($_SERVER['REQUEST_METHOD'] === 'POST' && !AdminPanel::validateCSRFToken())
{
	$main_content .= '<div class="alert alert-error">Token CSRF inválido. Operação cancelada.</div>';
	$account_action = '';
}

// CREATE ACCOUNT
if($account_action === 'create' && isset($_REQUEST['action_confirm']))
{
	$account_name = isset($_REQUEST['account_name']) ? AdminPanel::sanitizeInput($_REQUEST['account_name']) : '';
	$account_email = isset($_REQUEST['account_email']) ? AdminPanel::sanitizeInput($_REQUEST['account_email']) : '';
	$account_password = isset($_REQUEST['account_password']) ? $_REQUEST['account_password'] : '';

	// Validation
	$errors = array();
	
	if(empty($account_name) || strlen($account_name) < 3 || strlen($account_name) > 32)
		$errors[] = 'Nome deve ter entre 3 e 32 caracteres.';
	
	if(!preg_match('/^[a-zA-Z0-9_]+$/', $account_name))
		$errors[] = 'Nome contém caracteres inválidos.';
	
	if(!empty($account_email) && !filter_var($account_email, FILTER_VALIDATE_EMAIL))
		$errors[] = 'Email inválido.';
	
	if(empty($account_password) || strlen($account_password) < 6)
		$errors[] = 'Senha deve ter no mínimo 6 caracteres.';

	if(!empty($errors))
	{
		$main_content .= '<div class="alert alert-error"><ul>';
		foreach($errors as $error)
			$main_content .= '<li>' . htmlspecialchars($error) . '</li>';
		$main_content .= '</ul></div>';
	}
	else
	{
		try
		{
			// Check if account already exists
			$existing = $SQL->query('SELECT id FROM accounts WHERE name = ' . $SQL->quote($account_name) . ';')->fetch();
			
			if($existing)
			{
				$main_content .= '<div class="alert alert-error">Esta conta já existe.</div>';
			}
			else
			{
				// Create account
				$password_hash = sha1($account_password);
				$SQL->query('INSERT INTO accounts (name, password, email, creation) VALUES (
					' . $SQL->quote($account_name) . ',
					' . $SQL->quote($password_hash) . ',
					' . $SQL->quote($account_email) . ',
					' . time() . '
				);');

				AdminPanel::logAction($account_logged->getId(), 'CREATE_ACCOUNT', 'Conta criada: ' . $account_name, null, true);
				$main_content .= '<div class="alert alert-success">Conta criada com sucesso!</div>';
				$account_action = '';
			}
		}
		catch(PDOException $e)
		{
			AdminPanel::logAction($account_logged->getId(), 'CREATE_ACCOUNT', 'Erro ao criar conta: ' . $e->getMessage(), null, false);
			$main_content .= '<div class="alert alert-error">Erro ao criar conta: ' . htmlspecialchars($e->getMessage()) . '</div>';
		}
	}
}

// Show create account form
if($account_action === 'create' && !isset($_REQUEST['action_confirm']))
{
	$csrf_token = AdminPanel::getCSRFToken();
	$main_content .= '<div class="form-section">
		<h2>Criar Nova Conta</h2>
		<form method="POST" class="admin-form">
			<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '">
			<input type="hidden" name="account_action" value="create">
			
			<div class="form-group">
				<label for="account_name">Nome da Conta:</label>
				<input type="text" id="account_name" name="account_name" placeholder="Username" required minlength="3" maxlength="32" class="form-control">
				<small>Apenas letras, números e underscore</small>
			</div>

			<div class="form-group">
				<label for="account_email">Email:</label>
				<input type="email" id="account_email" name="account_email" placeholder="email@example.com" class="form-control">
				<small>Email é opcional</small>
			</div>

			<div class="form-group">
				<label for="account_password">Senha:</label>
				<input type="password" id="account_password" name="account_password" placeholder="••••••" required minlength="6" class="form-control">
				<small>Mínimo 6 caracteres</small>
			</div>

			<div class="form-actions">
				<button type="submit" name="action_confirm" value="1" class="btn btn-success">Criar Conta</button>
							<a href="?subtopic=adminpanel&admin_module=accounts" class="btn btn-secondary">Cancelar</a>
			</div>
		</form>
	</div>';
}
else if($account_action === '')
{
	// List all accounts
	$main_content .= '<div class="actions-bar">
			<a href="?subtopic=adminpanel&admin_module=accounts&account_action=create" class="btn btn-primary">+ Criar Conta</a>
	</div>

	<div class="table-section">
		<h2>Contas Registradas</h2>
		<table class="admin-table">
			<thead>
				<tr>
					<th>ID</th>
					<th>Nome</th>
					<th>Email</th>
					<th>Criação</th>
					<th>Acesso</th>
					<th>Ações</th>
				</tr>
			</thead>
			<tbody>';

	try
	{
		$accounts = $SQL->query('SELECT id, name, email, creation, page_access FROM accounts ORDER BY creation DESC LIMIT 100;')->fetchAll();
		
		if(!empty($accounts))
		{
			foreach($accounts as $acc)
			{
				$creation_date = date('d/m/Y H:i', $acc['creation']);
				$access_level = !empty($acc['page_access']) ? htmlspecialchars($acc['page_access']) : '0';
				
				$main_content .= '<tr>
					<td>' . htmlspecialchars($acc['id']) . '</td>
					<td><strong>' . htmlspecialchars($acc['name']) . '</strong></td>
					<td>' . htmlspecialchars($acc['email'] ? $acc['email'] : '-') . '</td>
					<td>' . htmlspecialchars($creation_date) . '</td>
					<td>' . htmlspecialchars($access_level) . '</td>
					<td>
											<a href="?subtopic=adminpanel&admin_module=accounts&account_action=edit&account_id=' . (int)$acc['id'] . '" class="action-link">Editar</a> |
											<a href="?subtopic=adminpanel&admin_module=accounts&account_action=delete&account_id=' . (int)$acc['id'] . '" class="action-link" onclick="return confirm(\'Tem certeza?\');">Deletar</a>
					</td>
				</tr>';
			}
		}
		else
		{
			$main_content .= '<tr><td colspan="6" class="text-center">Nenhuma conta encontrada</td></tr>';
		}
	}
	catch(PDOException $e)
	{
		$main_content .= '<tr><td colspan="6" class="text-center alert alert-error">Erro ao carregar contas</td></tr>';
	}

	$main_content .= '</tbody>
		</table>
	</div>';
}

$main_content .= '</div>
</div>

<style>
.form-section {
	background: white;
	border: 1px solid #D4C0A1;
	border-radius: 4px;
	padding: 20px;
	margin: 20px 0;
}

.form-section h2 {
	margin-top: 0;
	color: #333;
	border-bottom: 2px solid #D4C0A1;
	padding-bottom: 10px;
}

.admin-form {
	max-width: 600px;
}

.form-group {
	margin-bottom: 20px;
}

.form-group label {
	display: block;
	font-weight: bold;
	margin-bottom: 5px;
	color: #333;
}

.form-control {
	width: 100%;
	padding: 8px 12px;
	border: 1px solid #ddd;
	border-radius: 4px;
	font-size: 14px;
	box-sizing: border-box;
}

.form-control:focus {
	outline: none;
	border-color: #8b0000;
	box-shadow: 0 0 5px rgba(139, 0, 0, 0.3);
}

.form-group small {
	display: block;
	margin-top: 4px;
	color: #666;
	font-size: 12px;
}

.form-actions {
	margin-top: 20px;
	padding-top: 20px;
	border-top: 1px solid #eee;
}

.btn {
	display: inline-block;
	padding: 10px 20px;
	border: none;
	border-radius: 4px;
	font-size: 14px;
	font-weight: bold;
	text-decoration: none;
	cursor: pointer;
	transition: background-color 0.2s;
	margin-right: 10px;
	text-align: center;
}

.btn-primary {
	background-color: #8b0000;
	color: white;
}

.btn-primary:hover {
	background-color: #6b0000;
}

.btn-success {
	background-color: #28a745;
	color: white;
}

.btn-success:hover {
	background-color: #218838;
}

.btn-secondary {
	background-color: #6c757d;
	color: white;
}

.btn-secondary:hover {
	background-color: #5a6268;
}

.actions-bar {
	margin-bottom: 20px;
}

.table-section {
	background: white;
	border: 1px solid #D4C0A1;
	border-radius: 4px;
	padding: 20px;
	margin: 20px 0;
}

.table-section h2 {
	margin-top: 0;
	color: #333;
	border-bottom: 2px solid #D4C0A1;
	padding-bottom: 10px;
}

.action-link {
	color: #0066cc;
	text-decoration: none;
	font-size: 12px;
}

.action-link:hover {
	text-decoration: underline;
}

.alert {
	padding: 12px 15px;
	border-radius: 4px;
	margin-bottom: 15px;
	border-left: 4px solid;
}

.alert-error {
	background-color: #f8d7da;
	border-left-color: #dc3545;
	color: #721c24;
}

.alert-error ul {
	margin: 0;
	padding-left: 20px;
}

.alert-success {
	background-color: #d4edda;
	border-left-color: #28a745;
	color: #155724;
}
</style>';
?>
