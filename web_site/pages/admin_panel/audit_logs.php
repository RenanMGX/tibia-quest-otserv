<?php
if(!defined('INITIALIZED'))
	exit;

if(!$admin_panel->canAccessModule('audit_logs') || !$admin_panel->hasPermission('view_audit'))
{
	$main_content .= '<div class="alert alert-error">Acesso negado. Apenas Administradores (100) e Owner (9999) podem visualizar os logs de auditoria.</div>';
	return;
}

// Admin Panel - Audit Logs
// View and filter admin actions

$main_content .= '<div class="admin-container">
	<div class="admin-header">
		<h1>Logs de Auditoria</h1>
		<p class="subtitle">Histórico completo de ações administrativas</p>
	</div>

	<div class="admin-content">
		<div class="filter-section">
			<h3>Filtros</h3>
			<form method="GET" class="filter-form">
				<input type="hidden" name="subtopic" value="adminpanel">
				<input type="hidden" name="admin_module" value="audit_logs">
				
				<div class="filter-group">
					<label for="filter_action">Ação:</label>
					<input type="text" id="filter_action" name="filter_action" placeholder="CREATE_ACCOUNT, DELETE_ACCOUNT..." class="form-control-small">
				</div>

				<div class="filter-group">
					<label for="filter_from_date">De:</label>
					<input type="date" id="filter_from_date" name="filter_from_date" class="form-control-small">
				</div>

				<div class="filter-group">
					<label for="filter_to_date">Até:</label>
					<input type="date" id="filter_to_date" name="filter_to_date" class="form-control-small">
				</div>

				<div class="filter-group">
					<button type="submit" class="btn btn-secondary">Filtrar</button>
									<a href="?subtopic=adminpanel&admin_module=audit_logs" class="btn btn-secondary">Limpar</a>
				</div>
			</form>
		</div>

		<div class="table-section">
			<h3>Histórico de Ações</h3>';

	// Get filter parameters
	$filters = array();
	if(isset($_GET['filter_action']) && !empty($_GET['filter_action']))
		$filters['action'] = AdminPanel::sanitizeInput($_GET['filter_action']);
	
	if(isset($_GET['filter_from_date']) && !empty($_GET['filter_from_date']))
		$filters['from_date'] = AdminPanel::sanitizeInput($_GET['filter_from_date']);
	
	if(isset($_GET['filter_to_date']) && !empty($_GET['filter_to_date']))
		$filters['to_date'] = AdminPanel::sanitizeInput($_GET['filter_to_date']);

	// Get pagination parameters
	$page = isset($_GET['page']) && is_numeric($_GET['page']) ? (int)$_GET['page'] : 1;
	$per_page = 50;
	$offset = ($page - 1) * $per_page;

	try
	{
		AdminPanel::ensureAuditTable();
		// Get total count for pagination
		$count_query = "SELECT COUNT(*) as total FROM z_admin_audit_log WHERE 1=1";
		
		if(isset($filters['action']))
			$count_query .= " AND action LIKE " . $SQL->quote('%' . $filters['action'] . '%');
		
		if(isset($filters['from_date']))
			$count_query .= " AND DATE(created_at) >= " . $SQL->quote($filters['from_date']);
		
		if(isset($filters['to_date']))
			$count_query .= " AND DATE(created_at) <= " . $SQL->quote($filters['to_date']);

		$count_result = $SQL->query($count_query)->fetch();
		$total = $count_result['total'];
		$total_pages = ceil($total / $per_page);

		// Get audit logs
		$audit_logs = AdminPanel::getAuditLog($per_page, $offset, $filters);

		$main_content .= '<table class="admin-table">
			<thead>
				<tr>
					<th>ID</th>
					<th>Data/Hora</th>
					<th>Admin</th>
					<th>Ação</th>
					<th>Detalhes</th>
					<th>IP</th>
					<th>Status</th>
				</tr>
			</thead>
			<tbody>';

		if(!empty($audit_logs))
		{
			foreach($audit_logs as $log)
			{
				$status = $log['success'] ? '<span class="status-success">✓ Sucesso</span>' : '<span class="status-error">✗ Erro</span>';
				$details = htmlspecialchars(substr($log['details'], 0, 100));
				if(strlen($log['details']) > 100)
					$details .= '...';

				$main_content .= '<tr>
					<td>' . htmlspecialchars($log['id']) . '</td>
					<td>' . htmlspecialchars(date('d/m/Y H:i:s', strtotime($log['created_at']))) . '</td>
					<td>' . htmlspecialchars($log['admin_name']) . '</td>
					<td><strong>' . htmlspecialchars($log['action']) . '</strong></td>
					<td title="' . htmlspecialchars($log['details']) . '">' . $details . '</td>
					<td><small>' . htmlspecialchars($log['ip_address']) . '</small></td>
					<td>' . $status . '</td>
				</tr>';
			}
		}
		else
		{
			$main_content .= '<tr><td colspan="7" class="text-center">Nenhum registro encontrado</td></tr>';
		}

		$main_content .= '</tbody>
		</table>';

		// Pagination
		if($total_pages > 1)
		{
			$main_content .= '<div class="pagination">
				<p>Página ' . $page . ' de ' . $total_pages . ' (Total: ' . $total . ' registros)</p>
				<div class="pagination-links">';

			if($page > 1)
			{
				$prev_page = $page - 1;
							$query_string = '?subtopic=adminpanel&admin_module=audit_logs&page=' . $prev_page;
				foreach($filters as $key => $value)
					$query_string .= '&filter_' . htmlspecialchars($key) . '=' . urlencode($value);
				$main_content .= '<a href="' . $query_string . '" class="page-link">« Anterior</a>';
			}

			// Show page numbers
			for($i = max(1, $page - 2); $i <= min($total_pages, $page + 2); $i++)
			{
				if($i == $page)
					$main_content .= '<span class="page-link active">' . $i . '</span>';
				else
				{
								$query_string = '?subtopic=adminpanel&admin_module=audit_logs&page=' . $i;
					foreach($filters as $key => $value)
						$query_string .= '&filter_' . htmlspecialchars($key) . '=' . urlencode($value);
					$main_content .= '<a href="' . $query_string . '" class="page-link">' . $i . '</a>';
				}
			}

			if($page < $total_pages)
			{
				$next_page = $page + 1;
							$query_string = '?subtopic=adminpanel&admin_module=audit_logs&page=' . $next_page;
				foreach($filters as $key => $value)
					$query_string .= '&filter_' . htmlspecialchars($key) . '=' . urlencode($value);
				$main_content .= '<a href="' . $query_string . '" class="page-link">Próximo »</a>';
			}

			$main_content .= '</div>
			</div>';
		}
	}
	catch(PDOException $e)
	{
		$main_content .= '<div class="alert alert-error">Erro ao carregar logs: ' . htmlspecialchars($e->getMessage()) . '</div>';
	}

	$main_content .= '</div>
	</div>
</div>

<style>
.filter-section {
	background: white;
	border: 1px solid #D4C0A1;
	border-radius: 4px;
	padding: 20px;
	margin-bottom: 20px;
}

.filter-section h3 {
	margin-top: 0;
	color: #333;
	border-bottom: 1px solid #D4C0A1;
	padding-bottom: 10px;
}

.filter-form {
	display: flex;
	gap: 15px;
	flex-wrap: wrap;
	align-items: flex-end;
}

.filter-group {
	display: flex;
	flex-direction: column;
	gap: 5px;
}

.filter-group label {
	font-weight: bold;
	font-size: 13px;
	color: #333;
}

.form-control-small {
	padding: 6px 10px;
	border: 1px solid #ddd;
	border-radius: 4px;
	font-size: 13px;
	min-width: 150px;
}

.form-control-small:focus {
	outline: none;
	border-color: #8b0000;
	box-shadow: 0 0 3px rgba(139, 0, 0, 0.3);
}

.table-section {
	background: white;
	border: 1px solid #D4C0A1;
	border-radius: 4px;
	padding: 20px;
	margin-bottom: 20px;
	overflow-x: auto;
}

.table-section h3 {
	margin-top: 0;
	color: #333;
	border-bottom: 1px solid #D4C0A1;
	padding-bottom: 10px;
}

.admin-table {
	width: 100%;
	border-collapse: collapse;
	font-size: 12px;
}

.admin-table thead {
	background: #D4C0A1;
	border-bottom: 2px solid #c9b896;
}

.admin-table th {
	padding: 10px;
	text-align: left;
	font-weight: bold;
	color: #333;
}

.admin-table td {
	padding: 8px 10px;
	border-bottom: 1px solid #eee;
}

.admin-table tbody tr:hover {
	background-color: #f9f7f3;
}

.text-center {
	text-align: center;
	color: #999;
}

.status-success {
	color: #28a745;
	font-weight: bold;
}

.status-error {
	color: #dc3545;
	font-weight: bold;
}

.pagination {
	margin-top: 20px;
	text-align: center;
	color: #666;
	font-size: 13px;
}

.pagination-links {
	margin-top: 10px;
	display: flex;
	gap: 5px;
	justify-content: center;
	flex-wrap: wrap;
}

.page-link {
	padding: 6px 10px;
	border: 1px solid #ddd;
	border-radius: 4px;
	text-decoration: none;
	color: #0066cc;
	background: white;
	font-size: 12px;
	transition: all 0.2s;
}

.page-link:hover {
	background-color: #f0e6d2;
	border-color: #8b0000;
}

.page-link.active {
	background-color: #8b0000;
	color: white;
	border-color: #8b0000;
	cursor: default;
}

.btn {
	display: inline-block;
	padding: 8px 15px;
	border: none;
	border-radius: 4px;
	font-size: 13px;
	font-weight: bold;
	text-decoration: none;
	cursor: pointer;
	transition: background-color 0.2s;
	margin-right: 5px;
	text-align: center;
}

.btn-secondary {
	background-color: #6c757d;
	color: white;
}

.btn-secondary:hover {
	background-color: #5a6268;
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
</style>';
?>
