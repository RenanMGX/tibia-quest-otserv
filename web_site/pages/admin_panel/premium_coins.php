<?php
if(!defined('INITIALIZED'))
	exit;

if($admin_panel->getPermissionLevel() < AdminPanel::PERM_SUPER_ADMIN)
{
	$main_content .= '<div class="admin-container"><div class="alert alert-error">Acesso exclusivo do Super Admin 9999.</div></div>';
	exit;
}

$csrf_token = AdminPanel::getCSRFToken();
$notice = '';

if($_SERVER['REQUEST_METHOD'] === 'POST')
{
	if(!AdminPanel::validateCSRFToken())
	{
		$notice = '<div class="alert alert-error">Token CSRF inválido.</div>';
	}
	else
	{
		$account_id = (int)$_POST['account_id'];
		$balance_field = isset($_POST['balance_field']) && $_POST['balance_field'] === 'premium_points' ? 'premium_points' : 'coins';
		$operation = isset($_POST['operation']) && $_POST['operation'] === 'remove' ? 'remove' : 'add';
		$amount = isset($_POST['amount']) ? (int)$_POST['amount'] : 0;
		$reason = trim((string)$_POST['reason']);

		if($account_id <= 0)
			$notice = '<div class="alert alert-error">Conta inválida.</div>';
		elseif($amount <= 0)
			$notice = '<div class="alert alert-error">A quantidade deve ser maior que zero.</div>';
		elseif($reason === '')
			$notice = '<div class="alert alert-error">Informe o motivo da alteração.</div>';
		else
		{
			try
			{
				$account = $SQL->query('SELECT id, name, coins, premium_points FROM accounts WHERE id = ' . $account_id . ' LIMIT 1')->fetch();
				if(!$account)
				{
					$notice = '<div class="alert alert-error">Conta não encontrada.</div>';
				}
				else
				{
					$current = (int)$account[$balance_field];
					if($operation === 'remove' && $amount > $current)
					{
						$notice = '<div class="alert alert-error">Não é possível remover mais do que o saldo atual.</div>';
					}
					else
					{
						$change = $operation === 'add' ? $amount : -$amount;
						$SQL->query('UPDATE accounts SET ' . $balance_field . ' = GREATEST(0, ' . $balance_field . ' + ' . $change . ') WHERE id = ' . $account_id);
						$field_label = $balance_field === 'coins' ? 'Premium Coins' : 'TP$';
						AdminPanel::logAction($account_logged->getId(), 'CHANGE_' . strtoupper($balance_field), 'Conta ' . $account['name'] . ': ' . ($operation === 'add' ? '+' : '-') . $amount . ' ' . $field_label . '. Motivo: ' . $reason, $account_id, true);
						$notice = '<div class="alert alert-success">Saldo atualizado para ' . htmlspecialchars($account['name']) . '.</div>';
					}
				}
			}
			catch(PDOException $e)
			{
				AdminPanel::logAction($account_logged->getId(), 'CHANGE_BALANCE', 'Erro ao alterar saldo da conta ' . $account_id, $account_id, false);
				$notice = '<div class="alert alert-error">Não foi possível alterar o saldo.</div>';
			}
		}
	}
}

$search = isset($_GET['search']) ? trim((string)$_GET['search']) : '';
$main_content .= '<div class="admin-container"><div class="admin-header"><h1>Premium Coins</h1><p class="subtitle">Adicionar ou remover moedas premium das contas</p></div><div class="admin-content">' . $notice;
$main_content .= '<form method="GET" class="search-box" style="margin-bottom:20px"><input type="hidden" name="subtopic" value="adminpanel"><input type="hidden" name="admin_module" value="premium_coins"><input name="search" value="' . htmlspecialchars($search) . '" placeholder="Buscar conta..." class="form-control"><button class="btn btn-secondary">Buscar</button></form>';
$main_content .= '<div class="table-section"><table class="admin-table"><thead><tr><th>Conta</th><th>Email</th><th>Premium Coins</th><th>TP$</th><th>Alterar saldo</th></tr></thead><tbody>';

try
{
	$where = '';
	if($search !== '')
	{
		$s = $SQL->quote('%' . $search . '%');
		$where = ' WHERE name LIKE ' . $s . ' OR email LIKE ' . $s;
	}
	$accounts = $SQL->query('SELECT id, name, email, coins, premium_points FROM accounts' . $where . ' ORDER BY name ASC LIMIT 200')->fetchAll();
	if(!empty($accounts))
	{
		foreach($accounts as $account)
		{
			$main_content .= '<tr><td><strong>' . htmlspecialchars($account['name']) . '</strong></td><td>' . htmlspecialchars($account['email'] ?: '-') . '</td><td><strong>' . (int)$account['coins'] . '</strong></td><td>' . (int)$account['premium_points'] . '</td>
				<td><form method="POST" class="premium-coins-form">
					<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '">
					<input type="hidden" name="account_id" value="' . (int)$account['id'] . '">
					<select name="balance_field" class="form-control-small"><option value="coins">Premium Coins</option><option value="premium_points">TP$</option></select>
					<select name="operation" class="form-control-small"><option value="add">Adicionar</option><option value="remove">Remover</option></select>
					<input name="amount" type="number" min="1" max="1000000" value="1" class="form-control-small" required>
					<input name="reason" type="text" maxlength="255" placeholder="Motivo" class="form-control-small" required>
					<button type="submit" class="btn btn-secondary">Aplicar</button>
				</form></td></tr>';
		}
	}
	else
	{
		$main_content .= '<tr><td colspan="5" class="text-center">Nenhuma conta encontrada.</td></tr>';
	}
}
catch(PDOException $e)
{
	$main_content .= '<tr><td colspan="5" class="alert alert-error">Erro ao carregar saldos.</td></tr>';
}

$main_content .= '</tbody></table></div></div></div>';
?>
