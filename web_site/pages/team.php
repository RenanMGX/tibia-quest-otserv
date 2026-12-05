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

$main_content .= '
<style>
.staff-page-intro { position:relative; background:linear-gradient(135deg,' . $config['site']['lightborder'] . ' 0%,#fff8df 55%,' . $config['site']['lightborder'] . ' 100%); border:2px solid #75614f; border-radius:7px; box-shadow:0 3px 8px rgba(74,55,38,.18),inset 0 0 0 2px #f8eccb; margin-bottom:18px; padding:15px 18px; }
.staff-page-intro h2 { margin:0 0 6px; color:#503c2e; text-shadow:0 1px 0 #fff; }
.staff-page-intro p { margin:0; line-height:1.5; }
.staff-role-section { margin-bottom:18px; }
.staff-role-heading { display:flex; align-items:center; gap:9px; margin:0 0 10px; min-height:28px; padding:9px 12px; color:#fff; border:1px solid rgba(50,35,20,.55); border-radius:5px; box-shadow:inset 0 1px rgba(255,255,255,.18),0 2px 4px rgba(70,50,30,.12); text-shadow:0 1px 1px rgba(0,0,0,.45); }
.staff-role-heading small { opacity:.92; font-weight:normal; text-shadow:0 1px 1px rgba(0,0,0,.4); }
.staff-role-tutor .staff-role-heading { background:linear-gradient(180deg,#6f8d69,#4f694b); }
.staff-role-gm .staff-role-heading { background:linear-gradient(180deg,#71858d,#4d626a); }
.staff-role-admin .staff-role-heading { background:linear-gradient(180deg,#9a6655,#75503f); }
.staff-role-owner .staff-role-heading { background:linear-gradient(180deg,#a99055,#786239); }
.staff-grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(210px,1fr)); gap:10px; }
.staff-card { position:relative; min-width:0; display:flex; align-items:center; gap:12px; min-height:128px; padding:12px; background:linear-gradient(135deg,#f7edcf 0%,#ead1a5 100%); border:2px solid #806d58; border-radius:7px; box-shadow:0 3px 7px rgba(75,57,39,.16),inset 0 0 0 2px rgba(255,248,220,.82); box-sizing:border-box; overflow:hidden; }
.staff-card-tutor { border-color:#71836a; }
.staff-card-gm { border-color:#667982; }
.staff-card-admin { border-color:#80604f; }
.staff-card-owner { border-color:#98824f; box-shadow:0 4px 9px rgba(75,57,39,.22),inset 0 0 0 2px #fff0b8; }
.staff-outfit { position:relative; width:82px; height:104px; flex:0 0 82px; display:flex; align-items:flex-end; justify-content:center; overflow:hidden; border:2px solid #8a7458; border-radius:8px 8px 5px 5px; background:radial-gradient(circle at 50% 72%,#fffbea 0,#ead3a5 58%,#c7a66d 100%); box-shadow:inset 0 0 0 3px #f8ecc9,0 2px 5px rgba(72,51,31,.22); }
.staff-outfit:before { content:""; position:absolute; left:9px; right:9px; bottom:-8px; height:18px; border:1px solid rgba(91,69,45,.25); border-radius:50%; background:rgba(103,79,48,.12); }
.staff-card-tutor .staff-outfit { border-color:#65795f; }
.staff-card-gm .staff-outfit { border-color:#647985; }
.staff-card-admin .staff-outfit { border-color:#7b5a4c; }
.staff-card-owner .staff-outfit { border:3px double #a88943; background:radial-gradient(circle at 50% 72%,#fffbe8 0,#efdba7 58%,#c3a45d 100%); box-shadow:inset 0 0 0 3px #fff3c5,0 3px 7px rgba(91,68,34,.28); }
.staff-outfit img { position:absolute; z-index:1; left:50%; bottom:10px; width:64px; height:64px; object-fit:contain; object-position:center bottom; image-rendering:auto; transform:translateX(-50%); transform-origin:center bottom; }
.staff-card-body { min-width:0; flex:1; }
.staff-name { display:block; margin-bottom:5px; overflow:hidden; text-overflow:ellipsis; }
.staff-status { display:inline-block; padding:3px 7px; border-radius:10px; font-size:12px; font-weight:bold; }
.staff-status.online { color:#145a32; background:#d9ead3; }
.staff-status.offline { color:#666; background:#eee; }
.staff-card-details { display:grid; grid-template-columns:1fr 1fr; gap:5px 8px; margin:8px 0 6px; padding:6px 0; border-top:1px solid rgba(104,82,57,.18); border-bottom:1px solid rgba(104,82,57,.18); }
.staff-detail { min-width:0; }
.staff-detail-label { display:block; color:#75624d; font-size:10px; line-height:1.2; text-transform:uppercase; letter-spacing:.35px; }
.staff-detail-value { display:block; margin-top:2px; font-size:12px; line-height:1.25; overflow-wrap:anywhere; }
.staff-profile-link { display:inline-block; font-size:12px; font-weight:bold; }
.staff-empty { padding:12px; background:' . $config['site']['lightborder'] . '; border:1px solid ' . $config['site']['darkborder'] . '; border-radius:5px; }
@media(max-width:520px) {
	.staff-grid { grid-template-columns:1fr; }
	.staff-card { min-height:118px; }
	.staff-role-heading { align-items:flex-start; flex-direction:column; gap:2px; }
	.staff-card-details { grid-template-columns:1fr; }
}
</style>
<div class="staff-page-intro">
	<h2>Equipe oficial do servidor</h2>
	<p>Conheca os responsáveis pelos canais oficiais, pela moderação e pelo suporte. Use o perfil do personagem ou o canal de ajuda do servidor para entrar em contato.</p>
</div>';

try
{
	$query = $SQL->query("
		SELECT p.id, p.name, p.group_id, p.looktype, p.lookaddons, p.lookhead, p.lookbody, p.looklegs, p.lookfeet,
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
			WHEN p.group_id=5 THEN 1
			WHEN p.group_id=3 THEN 2
			WHEN p.group_id=2 THEN 3
			WHEN p.group_id=4 THEN 4
			ELSE 5
		END, p.name ASC
	");
	if(!$query)
		throw new RuntimeException('Could not load staff members');
	$members = $query->fetchAll();

	$roles = array();
	foreach($members as $member)
	{
		if((int)$member['group_id'] === 5)
			$role = 'Administrador Dono';
		elseif((int)$member['group_id'] === 3)
			$role = 'Administrador';
		elseif((int)$member['group_id'] === 2)
			$role = 'Game Master';
		elseif((int)$member['group_id'] === 4)
			$role = 'Tutores';
		$roles[$role][] = $member;
	}

	$roleDescriptions = array(
		'Tutores' => 'Recebem e orientam novos jogadores, explicam mecânicas básicas, ajudam a compreender o funcionamento do servidor e encaminham dúvidas mais complexas para a equipe adequada.',
		'Game Master' => 'Monitoram o comportamento dos jogadores, moderam a comunidade, organizam e acompanham eventos, investigam ocorrências e aplicam as regras do jogo de forma justa e imparcial.',
		'Administrador' => 'Coordenam o suporte avançado, auxiliam a equipe operacional, analisam problemas técnicos e administrativos e tomam medidas necessárias para manter o servidor seguro e organizado.',
		'Administrador Dono' => 'Direciona a administração geral do servidor, define políticas, aprova mudanças estratégicas, supervisiona a equipe e é responsável pelas decisões e configurações finais.'
	);

	$roleClasses = array(
		'Tutores' => 'tutor',
		'Game Master' => 'gm',
		'Administrador' => 'admin',
		'Administrador Dono' => 'owner'
	);
	$roleAreas = array(
		'Tutores' => 'Boas-vindas, orientação e suporte inicial',
		'Game Master' => 'Moderação, eventos e aplicação das regras',
		'Administrador' => 'Suporte avançado, operações e gestão',
		'Administrador Dono' => 'Direção geral e configurações finais'
	);

	foreach(array('Administrador Dono', 'Administrador', 'Game Master', 'Tutores') as $role)
	{
		if(empty($roles[$role]))
			continue;

		$roleClass = $roleClasses[$role];
		$main_content .= '<section class="staff-role-section staff-role-' . $roleClass . '">
			<h3 class="staff-role-heading">' . htmlspecialchars($role) .
			' <small>' . htmlspecialchars($roleDescriptions[$role]) . '</small></h3>
			<div class="staff-grid">';

		foreach($roles[$role] as $index => $member)
		{
			$status = $member['is_online']
				? '<span class="staff-status online">Online</span>'
				: '<span class="staff-status offline">Offline</span>';
			$display_name = $member['name'];
			$outfitCacheKey = substr(hash('sha256',
				(int)$member['looktype'] . '-' .
				(int)$member['lookaddons'] . '-' .
				(int)$member['lookhead'] . '-' .
				(int)$member['lookbody'] . '-' .
				(int)$member['looklegs'] . '-' .
				(int)$member['lookfeet']), 0, 12);
			$outfitUrl = str_replace('http://', 'https://', $config['site']['outfit_images_url']);
			$outfit = '<img src="' . htmlspecialchars($outfitUrl) .
				'?id=' . (int)$member['looktype'] .
				'&addons=' . (int)$member['lookaddons'] .
				'&head=' . (int)$member['lookhead'] .
				'&body=' . (int)$member['lookbody'] .
				'&legs=' . (int)$member['looklegs'] .
				'&feet=' . (int)$member['lookfeet'] .
				'&mount=0&direction=2' .
				'&cache=' . $outfitCacheKey . '" height="92" alt="Outfit de ' . htmlspecialchars($display_name) . '">';
			$availability = $member['is_online'] ? 'Disponivel agora' : 'Atendimento offline';

			$main_content .= '<article class="staff-card staff-card-' . $roleClass . '">
				<div class="staff-outfit">' . $outfit . '</div>
				<div class="staff-card-body">
					<a class="staff-name" href="?subtopic=characters&amp;name=' . urlencode($display_name) . '"><b>' . htmlspecialchars($display_name) . '</b></a>
					' . $status . '
					<div class="staff-card-details">
						<div class="staff-detail">
							<span class="staff-detail-label">Area de atuacao</span>
							<span class="staff-detail-value">' . htmlspecialchars($roleAreas[$role]) . '</span>
						</div>
						<div class="staff-detail">
							<span class="staff-detail-label">Disponibilidade</span>
							<span class="staff-detail-value">' . htmlspecialchars($availability) . '</span>
						</div>
					</div>
					<a class="staff-profile-link" href="?subtopic=characters&amp;name=' . urlencode($display_name) . '">Ver personagem &raquo;</a>
				</div>
			</article>';
		}
		$main_content .= '</div></section>';
	}

	if(empty($members))
		$main_content .= '<div class="staff-empty">Nenhum membro público da equipe foi encontrado.</div>';
}
catch(Throwable $e)
{
	$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%"><tr bgcolor="' . $config['site']['lightborder'] . '"><td>Erro ao carregar a equipe.</td></tr></table>';
}
?>
