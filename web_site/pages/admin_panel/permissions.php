<?php
if(!defined('INITIALIZED'))
	exit;

// Admin Panel - Permissions Management
// Manage admin permissions and access levels

$main_content .= '<div class="admin-container">
	<div class="admin-header">
		<h1>Gerenciar Permissões</h1>
		<p class="subtitle">Configurar níveis de acesso e permissões de administradores</p>
	</div>

	<div class="admin-content">
		<div class="info-box" style="margin: 20px 0;">
			<h3>Níveis de Acesso Disponíveis</h3>
			<table class="admin-table">
				<thead>
					<tr>
						<th>Level</th>
						<th>Tipo</th>
						<th>Descrição</th>
						<th>Permissões</th>
					</tr>
				</thead>
				<tbody>
					<tr>
						<td>9999</td>
						<td><strong>Super Admin</strong></td>
						<td>Acesso total ao sistema</td>
						<td>
							<ul style="list-style: none; padding: 0; margin: 0; font-size: 12px;">
								<li>✓ Gerenciar todas as contas</li>
								<li>✓ Gerenciar personagens</li>
								<li>✓ Ver logs de auditoria</li>
								<li>✓ Gerenciar permissões</li>
								<li>✓ Gerenciar notícias</li>
								<li>✓ Resetar contas</li>
							</ul>
						</td>
					</tr>
					<tr>
						<td>100</td>
						<td><strong>Admin</strong></td>
						<td>Acesso a gerenciamento de contas</td>
						<td>
							<ul style="list-style: none; padding: 0; margin: 0; font-size: 12px;">
								<li>✓ Gerenciar contas</li>
								<li>✓ Gerenciar personagens</li>
								<li>✓ Ver logs</li>
								<li>✓ Gerenciar notícias</li>
								<li>✗ Gerenciar permissões</li>
							</ul>
						</td>
					</tr>
					<tr>
						<td>50</td>
						<td><strong>Moderador</strong></td>
						<td>Acesso limitado a moderação</td>
						<td>
							<ul style="list-style: none; padding: 0; margin: 0; font-size: 12px;">
								<li>✓ Banir/Desbanir contas</li>
								<li>✓ Gerenciar personagens</li>
								<li>✓ Ver logs</li>
								<li>✗ Deletar contas</li>
								<li>✗ Gerenciar permissões</li>
							</ul>
						</td>
					</tr>
				</tbody>
			</table>
		</div>

		<div class="info-box" style="margin: 20px 0;">
			<h3>Contas Administrativas</h3>
			<table class="admin-table">
				<thead>
					<tr>
						<th>Nome</th>
						<th>Nível de Acesso</th>
						<th>Email</th>
						<th>Criação</th>
					</tr>
				</thead>
				<tbody>';

	try
	{
		$admins = $SQL->query('SELECT id, name, page_access, email, creation FROM accounts WHERE page_access >= 50 ORDER BY page_access DESC;')->fetchAll();
		
		if(!empty($admins))
		{
			foreach($admins as $admin)
			{
				$access_type = 'Usuário';
				if($admin['page_access'] >= 9999) $access_type = 'Super Admin';
				elseif($admin['page_access'] >= 100) $access_type = 'Admin';
				elseif($admin['page_access'] >= 50) $access_type = 'Moderador';

				$main_content .= '<tr>
					<td><strong>' . htmlspecialchars($admin['name']) . '</strong></td>
					<td>' . htmlspecialchars($access_type) . ' (' . htmlspecialchars($admin['page_access']) . ')</td>
					<td>' . htmlspecialchars($admin['email'] ? $admin['email'] : '-') . '</td>
					<td>' . htmlspecialchars(date('d/m/Y', $admin['creation'])) . '</td>
				</tr>';
			}
		}
		else
		{
			$main_content .= '<tr><td colspan="4" class="text-center">Nenhuma conta administrativa encontrada</td></tr>';
		}
	}
	catch(PDOException $e)
	{
		$main_content .= '<tr><td colspan="4" class="text-center alert alert-error">Erro ao carregar contas</td></tr>';
	}

	$main_content .= '</tbody>
			</table>
		</div>

		<div class="info-box" style="margin: 20px 0;">
			<h3>Informações de Segurança</h3>
			<ul style="list-style: none; padding: 0; margin: 0;">
				<li style="padding: 8px 0; border-bottom: 1px solid #eee;">
					<strong>Autenticação:</strong> Baseada em sessão com verificação de permissões
				</li>
				<li style="padding: 8px 0; border-bottom: 1px solid #eee;">
					<strong>CSRF Protection:</strong> Tokens CSRF em todas as operações POST
				</li>
				<li style="padding: 8px 0; border-bottom: 1px solid #eee;">
					<strong>Auditoria:</strong> Todas as ações administrativas são registradas
				</li>
				<li style="padding: 8px 0; border-bottom: 1px solid #eee;">
					<strong>IP Logging:</strong> IP de origem registrado em cada ação
				</li>
				<li style="padding: 8px 0;">
					<strong>SQL Injection Protection:</strong> Uso de prepared statements
				</li>
			</ul>
		</div>
	</div>
</div>

<style>
.info-box {
	background: white;
	border: 1px solid #D4C0A1;
	border-radius: 4px;
	padding: 20px;
	text-align: left;
	color: #333;
}

.info-box h3 {
	margin-top: 0;
	color: #333;
	border-bottom: 2px solid #D4C0A1;
	padding-bottom: 10px;
	font-size: 16px;
}

.info-box ul {
	list-style: none;
	padding: 0;
	margin: 0;
}

.info-box ul li {
	padding: 8px 0;
	border-bottom: 1px solid #eee;
	font-size: 13px;
}

.info-box ul li:last-child {
	border-bottom: none;
}

.text-center {
	text-align: center;
	color: #999;
}
</style>';
?>
