<?php
if(!defined('INITIALIZED'))
	exit;

if(!$admin_panel->canAccessModule('news') || !$admin_panel->hasPermission('manage_news'))
{
	$main_content .= '<div class="alert alert-error">Você não tem permissão para gerenciar notícias.</div>';
	return;
}

$news_action = isset($_REQUEST['news_action']) ? (string)$_REQUEST['news_action'] : '';
$csrf_token = AdminPanel::getCSRFToken();
$notice = AdminPanel::consumeFlash();

if($_SERVER['REQUEST_METHOD'] === 'POST' && !AdminPanel::validateCSRFToken())
{
	AdminPanel::redirectWithFlash('?subtopic=adminpanel&admin_module=news', '<div class="alert alert-error">Token CSRF inválido. Operação cancelada.</div>');
}

if($news_action === 'create' && $_SERVER['REQUEST_METHOD'] === 'POST')
{
	$title = trim((string)$_POST['news_title']);
	$content = trim((string)$_POST['news_content']);
	$errors = array();
	if(strlen($title) < 3 || strlen($title) > 80)
		$errors[] = 'O título deve ter entre 3 e 80 caracteres.';
	if(strlen($content) < 10)
		$errors[] = 'O conteúdo deve ter no mínimo 10 caracteres.';

	if(empty($errors))
	{
		try
		{
			$character = $SQL->query('SELECT id FROM players WHERE account_id = ' . (int)$account_logged->getId() . ' ORDER BY id ASC LIMIT 1')->fetch();
			$author_guid = $character ? (int)$character['id'] : 0;
			$now = time();
			$SQL->query('INSERT INTO z_forum (first_post, last_post, section, replies, views, author_aid, author_guid, post_text, post_topic, post_smile, post_date, last_edit_aid, edit_date, post_ip, icon_id)
				VALUES (0, ' . $now . ', 1, 0, 0, ' . (int)$account_logged->getId() . ', ' . $author_guid . ', ' . $SQL->quote($content) . ', ' . $SQL->quote($title) . ', 0, ' . $now . ', 0, 0, ' . $SQL->quote($_SERVER['REMOTE_ADDR']) . ', 0);');
			$id = $SQL->lastInsertId();
			$SQL->query('UPDATE z_forum SET first_post = ' . (int)$id . ' WHERE id = ' . (int)$id);
			AdminPanel::logAction($account_logged->getId(), 'CREATE_NEWS', 'Notícia criada: ' . $title, $id, true);
			$notice = '<div class="alert alert-success">Notícia criada com sucesso.</div>';
			$news_action = '';
		}
		catch(PDOException $e)
		{
			AdminPanel::logAction($account_logged->getId(), 'CREATE_NEWS', 'Erro ao criar notícia', null, false);
			$errors[] = 'Não foi possível criar a notícia.';
		}
	}

	if(!empty($errors))
		$notice .= '<div class="alert alert-error"><ul><li>' . implode('</li><li>', array_map('htmlspecialchars', $errors)) . '</li></ul></div>';
}

if($news_action === 'edit' && $_SERVER['REQUEST_METHOD'] === 'POST')
{
	$id = (int)$_POST['news_id'];
	$title = trim((string)$_POST['news_title']);
	$content = trim((string)$_POST['news_content']);
	$errors = array();
	if(strlen($title) < 3 || strlen($title) > 80)
		$errors[] = 'O título deve ter entre 3 e 80 caracteres.';
	if(strlen($content) < 10)
		$errors[] = 'O conteúdo deve ter no mínimo 10 caracteres.';

	if(empty($errors))
	{
		try
		{
			$SQL->query('UPDATE z_forum SET post_topic = ' . $SQL->quote($title) . ', post_text = ' . $SQL->quote($content) . ', last_edit_aid = ' . (int)$account_logged->getId() . ', edit_date = ' . time() . ', last_post = ' . time() . ' WHERE id = ' . $id . ' AND section = 1');
			AdminPanel::logAction($account_logged->getId(), 'EDIT_NEWS', 'Notícia editada: ' . $title, $id, true);
			$notice = '<div class="alert alert-success">Notícia atualizada.</div>';
			$news_action = '';
		}
		catch(PDOException $e)
		{
			AdminPanel::logAction($account_logged->getId(), 'EDIT_NEWS', 'Erro ao editar notícia: ' . $id, $id, false);
			$errors[] = 'Não foi possível atualizar a notícia.';
		}
	}
	if(!empty($errors))
		$notice .= '<div class="alert alert-error"><ul><li>' . implode('</li><li>', array_map('htmlspecialchars', $errors)) . '</li></ul></div>';
}

if($news_action === 'delete' && $_SERVER['REQUEST_METHOD'] === 'POST')
{
	$id = (int)$_POST['news_id'];
	try
	{
		$SQL->query('DELETE FROM z_forum WHERE section = 1 AND (id = ' . $id . ' OR first_post = ' . $id . ')');
		AdminPanel::logAction($account_logged->getId(), 'DELETE_NEWS', 'Notícia removida: ' . $id, $id, true);
		$notice = '<div class="alert alert-success">Notícia removida.</div>';
	}
	catch(PDOException $e)
	{
		AdminPanel::logAction($account_logged->getId(), 'DELETE_NEWS', 'Erro ao remover notícia: ' . $id, $id, false);
		$notice = '<div class="alert alert-error">Não foi possível remover a notícia.</div>';
	}
	$news_action = '';
}

if($_SERVER['REQUEST_METHOD'] === 'POST')
{
	AdminPanel::redirectWithFlash('?subtopic=adminpanel&admin_module=news', $notice);
}

$main_content .= '<div class="admin-container"><div class="admin-header"><h1>Gerenciar Notícias</h1><p class="subtitle">Criar e manter notícias exibidas na página inicial</p></div><div class="admin-content">' . $notice;

if($news_action === 'create')
{
	$main_content .= '<div class="form-section"><h2>Criar Nova Notícia</h2><form method="POST" class="admin-form">
		<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '"><input type="hidden" name="news_action" value="create">
		<div class="form-group"><label>Título</label><input name="news_title" class="form-control" minlength="3" maxlength="80" required></div>
		<div class="form-group"><label>Conteúdo</label><textarea name="news_content" class="form-control" rows="10" minlength="10" required></textarea></div>
		<div class="form-actions"><button type="submit" class="btn btn-success">Publicar notícia</button><a href="?subtopic=adminpanel&amp;admin_module=news" class="btn btn-secondary">Cancelar</a></div>
	</form></div>';
}
elseif($news_action === 'edit')
{
	$id = (int)$_GET['news_id'];
	$news = $SQL->query('SELECT id, post_topic, post_text FROM z_forum WHERE id = ' . $id . ' AND section = 1 LIMIT 1')->fetch();
	if($news)
	{
		$main_content .= '<div class="form-section"><h2>Editar Notícia</h2><form method="POST" class="admin-form">
			<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '"><input type="hidden" name="news_action" value="edit"><input type="hidden" name="news_id" value="' . $id . '">
			<div class="form-group"><label>Título</label><input name="news_title" value="' . htmlspecialchars($news['post_topic']) . '" class="form-control" minlength="3" maxlength="80" required></div>
			<div class="form-group"><label>Conteúdo</label><textarea name="news_content" class="form-control" rows="10" minlength="10" required>' . htmlspecialchars($news['post_text']) . '</textarea></div>
			<div class="form-actions"><button type="submit" class="btn btn-success">Salvar alterações</button><a href="?subtopic=adminpanel&amp;admin_module=news" class="btn btn-secondary">Cancelar</a></div>
		</form></div>';
	}
	else
		$main_content .= '<div class="alert alert-error">Notícia não encontrada.</div>';
}
else
{
	$search = isset($_GET['search']) ? trim((string)$_GET['search']) : '';
	$main_content .= '<div class="actions-bar"><a href="?subtopic=adminpanel&amp;admin_module=news&amp;news_action=create" class="btn btn-primary">+ Nova Notícia</a>
		<form method="GET" class="search-box"><input type="hidden" name="subtopic" value="adminpanel"><input type="hidden" name="admin_module" value="news"><input name="search" value="' . htmlspecialchars($search) . '" placeholder="Buscar notícias..." class="form-control"><button class="btn btn-secondary">Buscar</button></form></div>
		<div class="table-section"><h2>Notícias do Servidor</h2><table class="admin-table"><thead><tr><th>ID</th><th>Título</th><th>Criada em</th><th>Ações</th></tr></thead><tbody>';
	try
	{
		$where = ' WHERE section = 1';
		if($search !== '')
			$where .= ' AND (post_topic LIKE ' . $SQL->quote('%' . $search . '%') . ' OR post_text LIKE ' . $SQL->quote('%' . $search . '%') . ')';
		$items = $SQL->query('SELECT id, post_topic, post_text, post_date FROM z_forum' . $where . ' AND first_post = id ORDER BY post_date DESC LIMIT 100')->fetchAll();
		if(!empty($items))
		{
			foreach($items as $item)
			{
				$main_content .= '<tr><td>' . (int)$item['id'] . '</td><td><strong>' . htmlspecialchars($item['post_topic']) . '</strong></td><td>' . date('d/m/Y H:i', $item['post_date']) . '</td>
					<td><a href="?subtopic=adminpanel&amp;admin_module=news&amp;news_action=edit&amp;news_id=' . (int)$item['id'] . '" class="action-link">Editar</a> |
					<form method="POST" style="display:inline"><input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrf_token) . '"><input type="hidden" name="news_action" value="delete"><input type="hidden" name="news_id" value="' . (int)$item['id'] . '"><button type="submit" class="action-link action-button" onclick="return confirm(\'Remover esta notícia e seus comentários?\')">Excluir</button></form></td></tr>';
			}
		}
		else
			$main_content .= '<tr><td colspan="4" class="text-center">Nenhuma notícia encontrada.</td></tr>';
	}
	catch(PDOException $e)
	{
		$main_content .= '<tr><td colspan="4" class="alert alert-error">Erro ao carregar notícias.</td></tr>';
	}
	$main_content .= '</tbody></table></div>';
}

$main_content .= '</div></div>';
?>
