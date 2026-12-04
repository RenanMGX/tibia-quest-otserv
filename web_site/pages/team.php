<?php
if(!defined('INITIALIZED'))
	exit;

try
{
	$SQL->query("CREATE TABLE IF NOT EXISTS z_staff_web_visibility (
		account_id INT PRIMARY KEY,
		hidden TINYINT(1) NOT NULL DEFAULT 0,
		updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
	) ENGINE=InnoDB");
}
catch(Throwable $e)
{
	// The page can still render if the optional visibility table is unavailable.
}

$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white"><b>Equipe oficial do servidor</b></td></tr>
	<tr bgcolor="' . $config['site']['darkborder'] . '"><td>Somente contas verificadas aparecem nesta página. Nenhuma localização ou coordenada é exibida.</td></tr>
</table><br>';

try
{
	$query = $SQL->query("
		SELECT p.id, p.name, p.level, p.group_id, p.looktype, p.lookaddons, p.lookhead, p.lookbody, p.looklegs, p.lookfeet,
			a.id AS account_id, a.type AS account_type, a.page_access,
			EXISTS(SELECT 1 FROM players_online po WHERE po.player_id=p.id) AS is_online
		FROM players p
		JOIN accounts a ON a.id=p.account_id
		WHERE p.name NOT LIKE '%Sample%'
			AND p.deletion=0
			AND (
				p.group_id=5 OR p.group_id=3 OR p.group_id=2 OR p.group_id=4
			)
			AND NOT EXISTS(SELECT 1 FROM z_staff_web_visibility v WHERE v.account_id=a.id AND v.hidden=1)
		ORDER BY CASE
			WHEN a.page_access>=9999 OR p.group_id=5 THEN 1
			WHEN p.group_id=3 THEN 2
			WHEN p.group_id=2 THEN 3
			WHEN p.group_id=4 THEN 4
			ELSE 4
		END, p.name ASC
	");
	if(!$query)
		throw new RuntimeException('Could not load staff members');
	$members = $query->fetchAll();

	$roles = array();
	foreach($members as $member)
	{
		if((int)$member['page_access'] >= 9999 || (int)$member['group_id'] === 5)
			$role = 'Administrador Dono';
		elseif((int)$member['group_id'] === 3)
			$role = 'GOD';
		elseif((int)$member['group_id'] === 2)
			$role = 'Staff / Gamemaster';
		elseif((int)$member['group_id'] === 4)
			$role = 'Tutor';
		$roles[$role][] = $member;
	}

	foreach(array('Administrador Dono', 'GOD', 'Staff / Gamemaster', 'Tutor') as $role)
	{
		if(empty($roles[$role]))
			continue;

		$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%">
			<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white" colspan="5"><b>' . htmlspecialchars($role) . '</b></td></tr>
			<tr bgcolor="' . $config['site']['darkborder'] . '"><td><b>Nome</b></td><td><b>Status</b></td><td><b>Nivel</b></td><td><b>Aparencia</b></td><td><b>Equipamentos</b></td></tr>';

		foreach($roles[$role] as $index => $member)
		{
			$bgcolor = ($index % 2 == 0) ? $config['site']['lightborder'] : $config['site']['darkborder'];
			$status = $member['is_online'] ? '<span style="color:#287a3d;font-weight:bold;">Online</span>' : '<span style="color:#777;">Offline</span>';
			$display_name = $member['name'];
			$outfit = '<img src="' . htmlspecialchars($config['site']['outfit_images_url']) .
				'?id=' . (int)$member['looktype'] .
				'&addons=' . (int)$member['lookaddons'] .
				'&head=' . (int)$member['lookhead'] .
				'&body=' . (int)$member['lookbody'] .
				'&legs=' . (int)$member['looklegs'] .
				'&feet=' . (int)$member['lookfeet'] . '" height="64" alt="">';

			$equipment = '';
			try
			{
				$items = $SQL->query('SELECT itemtype FROM player_items WHERE player_id=' . (int)$member['id'] . ' AND pid BETWEEN 1 AND 10 ORDER BY pid LIMIT 10')->fetchAll();
				foreach($items as $item)
					$equipment .= '<img src="' . htmlspecialchars($config['site']['item_images_url'] . $item['itemtype'] . $config['site']['item_images_extension']) . '" width="32" height="32" style="margin:1px;" alt="">';
			}
			catch(Throwable $e)
			{
				$equipment = '-';
			}
			if($equipment === '')
				$equipment = '-';

			$main_content .= '<tr bgcolor="' . $bgcolor . '">
				<td><a href="?subtopic=characters&amp;name=' . urlencode($display_name) . '"><b>' . htmlspecialchars($display_name) . '</b></a></td>
				<td>' . $status . '</td>
				<td>' . (int)$member['level'] . '</td>
				<td>' . $outfit . '</td>
				<td>' . $equipment . '</td>
			</tr>';
		}
		$main_content .= '</table><br>';
	}

	if(empty($members))
		$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%"><tr bgcolor="' . $config['site']['lightborder'] . '"><td>Nenhum membro público da equipe foi encontrado.</td></tr></table>';
}
catch(PDOException $e)
{
	$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%"><tr bgcolor="' . $config['site']['lightborder'] . '"><td>Erro ao carregar a equipe.</td></tr></table>';
}
?>
