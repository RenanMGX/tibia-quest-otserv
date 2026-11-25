<?php
if(!defined('INITIALIZED'))
	exit;

// Admin Panel - News Management
// Manage server news and announcements

$main_content .= '<div class="admin-container">
	<div class="admin-header">
		<h1>Gerenciar Notícias</h1>
		<p class="subtitle">Criar, editar e gerenciar notícias do servidor</p>
	</div>

	<div class="admin-content">';

// Handle news actions
$news_action = isset($_REQUEST['news_action']) ? (string)$_REQUEST['news_action'] : '';

// Validate CSRF token for POST actions
if($_SERVER['REQUEST_METHOD'] === 'POST' && !AdminPanel::validateCSRFToken())
{
	$main_content .= '<div class="alert alert-error">Token CSRF inválido. Operação cancelada.</div>';
	$news_action = '';
}

// CREATE NEWS
if($news_action === 'create' && isset($_REQUEST['action_confirm']))
{
	$news_title = isset($_REQUEST['news_title']) ? AdminPanel::sanitizeInput($_REQUEST['news_title']) : '';
	$news_content = isset($_REQUEST['news_content']) ? $_REQUEST['news_content'] : '';
	$news_author = $account_logged->getName();
	$news_published = isset($_REQUEST['news_published']) ? (int)$_REQUEST['news_published'] : 0;

	// Validation
	$errors = array();
	
	if(empty($news_title) || strlen($news_title) < 3)
		$errors[] = 'Título deve ter no mínimo 3 caracteres.';
	
	if(empty($news_content) || strlen($news_content) < 10)
		$errors[] = 'Conteúdo deve ter no mínimo 10 caracteres.';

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
			// Create news item
			$SQL->query('INSERT INTO z_news (title, content, author, created_at, published) VALUES (
				' . $SQL->quote($news_title) . ',
				' . $SQL->quote($news_content) . ',
				' . $SQL->quote($news_author) . ',
				' . time() . ',
				' . $news_published . '
			);');

			AdminPanel::logAction($account_logged->getId(), 'CREATE_NEWS', 'Notícia criada: ' . $news_title, null, true);
			$main_content .= '<div class="alert alert-success">Notícia criada com sucesso!</div>';
			$news_action = '';
		}
		catch(PDOException $e)
		{
			AdminPanel::logAction($account_logged->getId(), 'CREATE_NEWS', 'Erro ao criar notícia: ' . $e->getMessage(), null, false);
			$main_content .= '<div class="alert alert-error">Erro ao criar notícia: ' . htmlspecialchars($e->getMessage()) . '</div>';
		}
	}
}

// Show create news form
if($news_action === 'create' && !isset($_REQUEST['action_confirm']))
{
	$csrf_token = AdminPanel::getCSRFToken();
	$main_content .= '<div class="form-section">
		<h2>Criar Nova Notícia</h2>
		<form method="POST" class="admin-form">
			<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '">
			<input type="hidden" name="news_action" value="create">
			
			<div class="form-group">
				<label for="news_title">Título:</label>
				<input type="text" id="news_title" name="news_title" placeholder="Título da notícia" required minlength="3" class="form-control">
				<small>Mínimo 3 caracteres</small>
			</div>

			<div class="form-group">
				<label for="news_content">Conteúdo:</label>
				<textarea id="news_content" name="news_content" placeholder="Conteúdo da notícia" required minlength="10" class="form-control" rows="10"></textarea>
				<small>Mínimo 10 caracteres</small>
			</div>

			<div class="form-group">
				<label for="news_published">Publicar:</label>
				<select id="news_published" name="news_published" class="form-control">
					<option value="1">Sim, publicar agora</option>
					<option value="0">Não, manter como rascunho</option>
				</select>
				<small>Escolha se a notícia deve ser publicada imediatamente ou mantida como rascunho</small>
			</div>

			<div class="form-actions">
				<button type="submit" name="action_confirm" value="1" class="btn btn-success">Criar Notícia</button>
							<a href="?subtopic=adminpanel&admin_module=news" class="btn btn-secondary">Cancelar</a>
			</div>
		</form>
	</div>';
}
else if($news_action === '')
{
	// List all news items
	$main_content .= '<div class="actions-bar">
			<a href="?subtopic=adminpanel&admin_module=news&news_action=create" class="btn btn-primary">+ Nova Notícia</a>
			
			<div class="search-box">
				<input type="text" id="news_search" placeholder="Buscar notícias..." class="form-control" onkeyup="filterNews()">
				<button class="btn btn-secondary" onclick="clearNewsSearch()">Limpar</button>
			</div>
	</div>

	<div class="table-section">
		<h2>Notícias Publicadas</h2>
		<table class="admin-table" id="news_table">
			<thead>
				<tr>
					<th>ID</th>
					<th>Título</th>
					<th>Autor</th>
					<th>Criada</th>
					<th>Publicada</th>
					<th>Ações</th>
				</tr>
			</thead>
			<tbody>';

	try
	{
		$news_items = $SQL->query('SELECT id, title, author, created_at, published FROM z_news ORDER BY created_at DESC LIMIT 50;')->fetchAll();
		
		if(!empty($news_items))
		{
			foreach($news_items as $item)
			{
				$creation_date = date('d/m/Y H:i', $item['created_at']);
				$published_status = $item['published'] ? '<span class="status-success">✓ Publicada</span>' : '<span class="status-error">✗ Rascunho</span>';
				
				$main_content .= '<tr>
					<td>' . htmlspecialchars($item['id']) . '</td>
					<td><strong>' . htmlspecialchars(substr($item['title'], 0, 50)) . '...</strong></td>
					<td>' . htmlspecialchars($item['author']) . '</td>
					<td>' . htmlspecialchars($creation_date) . '</td>
					<td>' . $published_status . '</td>
					<td>
											<a href="?subtopic=adminpanel&admin_module=news&news_action=edit&news_id=' . (int)$item['id'] . '" class="action-link">Editar</a> |
											<a href="?subtopic=adminpanel&admin_module=news&news_action=delete&news_id=' . (int)$item['id'] . '" class="action-link" onclick="return confirm(\'Tem certeza?\');">Deletar</a>
					</td>
				</tr>';
			}
		}
		else
		{
			$main_content .= '<tr><td colspan="6" class="text-center">Nenhuma notícia encontrada</td></tr>';
		}
	}
	catch(PDOException $e)
	{
		$main_content .= '<tr><td colspan="6" class="text-center alert alert-error">Erro ao carregar notícias</td></tr>';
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
	max-width: 800px;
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
	display: flex;
	justify-content: space-between;
	align-items: center;
	flex-wrap: wrap;
	gap: 15px;
}

.search-box {
	display: flex;
	gap: 10px;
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

.status-success {
	color: #28a745;
	font-weight: bold;
}

.status-error {
	color: #dc3545;
	font-weight: bold;
}

@media (max-width: 768px) {
	.actions-bar {
		flex-direction: column;
		align-items: stretch;
	}
	
	.search-box {
		width: 100%;
	}
	
	#news_table {
		font-size: 12px;
	}
	
	#news_table th, #news_table td {
		padding: 6px 8px;
	}
}

</style>';

// Add JavaScript for news search functionality
$main_content .= '<script>
function filterNews() {
	var input, filter, table, tr, td, i, txtValue;
	input = document.getElementById("news_search");
	filter = input.value.toUpperCase();
	table = document.getElementById("news_table");
	tr = table.getElementsByTagName("tr");

	for (i = 1; i < tr.length; i++) {
		td = tr[i].getElementsByTagName("td")[1]; // Title column
		if (td) {
			txtValue = td.textContent || td.innerText;
			if (txtValue.toUpperCase().indexOf(filter) > -1) {
				tr[i].style.display = "";
			} else {
				tr[i].style.display = "none";
			}
		}
	}
}

function clearNewsSearch() {
	document.getElementById("news_search").value = "";
	var table = document.getElementById("news_table");
	var tr = table.getElementsByTagName("tr");

	for (i = 1; i < tr.length; i++) {
		tr[i].style.display = "";
	}
}
</script>';
?>
