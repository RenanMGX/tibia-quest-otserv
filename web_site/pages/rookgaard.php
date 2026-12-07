<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark  = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$sample_account_name = getenv('SAMPLE_ACCOUNT_NAME');
if($sample_account_name === false || $sample_account_name === '')
	$sample_account_name = 'otserver_templates';

$can_view_samples = false;
if($logged)
{
	$viewer = $SQL->query('SELECT type, page_access FROM accounts WHERE id=' . (int)$account_logged->getId() . ' LIMIT 1')->fetch();
	if($viewer && ((int)$viewer['type'] >= 4 || (int)$viewer['page_access'] >= 100))
		$can_view_samples = true;
}

$filter_sql = '';
if(!$can_view_samples)
{
	$filter_sql = ' AND ' . $SQL->tableName('players') . '.' . $SQL->fieldName('name') . ' NOT LIKE ' . $SQL->quote('%Sample%')
		. ' AND LOWER(' . $SQL->tableName('accounts') . '.' . $SQL->fieldName('name') . ') != ' . $SQL->quote(strtolower($sample_account_name));
}

$fetchRookVocation = function($vocId) use ($SQL, $filter_sql)
{
	$sql = 'SELECT '
		. $SQL->tableName('players') . '.' . $SQL->fieldName('name') . ', '
		. $SQL->tableName('players') . '.' . $SQL->fieldName('level') . ', '
		. $SQL->tableName('players') . '.' . $SQL->fieldName('experience') . ', '
		. $SQL->tableName('players') . '.' . $SQL->fieldName('vocation') . ', '
		. 'CASE WHEN ' . $SQL->tableName('players_online') . '.' . $SQL->fieldName('player_id') . ' IS NOT NULL THEN 1 ELSE 0 END AS is_online '
		. 'FROM ' . $SQL->tableName('players') . ' '
		. 'INNER JOIN ' . $SQL->tableName('accounts') . ' ON ' . $SQL->tableName('accounts') . '.' . $SQL->fieldName('id') . ' = ' . $SQL->tableName('players') . '.' . $SQL->fieldName('account_id') . ' '
		. 'LEFT JOIN ' . $SQL->tableName('players_online') . ' ON ' . $SQL->tableName('players_online') . '.' . $SQL->fieldName('player_id') . ' = ' . $SQL->tableName('players') . '.' . $SQL->fieldName('id') . ' '
		. 'WHERE ' . $SQL->tableName('players') . '.' . $SQL->fieldName('vocation') . ' = ' . (int)$vocId
		. $filter_sql
		. ' ORDER BY ' . $SQL->tableName('players') . '.' . $SQL->fieldName('level') . ' DESC, '
		. $SQL->tableName('players') . '.' . $SQL->fieldName('experience') . ' DESC, '
		. $SQL->tableName('players') . '.' . $SQL->fieldName('name') . ' ASC';

	return $SQL->query($sql)->fetchAll();
};

$rookGuards = $fetchRookVocation(9);
$rookRecruiters = $fetchRookVocation(10);

$renderTable = function($title, $subtitle, $rows, $emptyText) use ($vdark, $dark, $light)
{
	echo '<div class="TableContainer" style="margin-bottom:18px;">';
	echo '<div class="CaptionContainer">';
	echo '<div class="CaptionInnerContainer">';
	echo '<span class="CaptionEdgeLeftTop" style="background-image:url(./layouts/tibiacom/images/content/box-frame-edge.gif);"></span>';
	echo '<span class="CaptionEdgeRightTop" style="background-image:url(./layouts/tibiacom/images/content/box-frame-edge.gif);"></span>';
	echo '<span class="CaptionBorderTop" style="background-image:url(./layouts/tibiacom/images/content/table-headline-border.gif);"></span>';
	echo '<span class="CaptionVerticalLeft" style="background-image:url(./layouts/tibiacom/images/content/box-frame-vertical.gif);"></span>';
	echo '<div class="Text">' . htmlspecialchars($title) . ' (' . count($rows) . ')</div>';
	echo '<span class="CaptionVerticalRight" style="background-image:url(./layouts/tibiacom/images/content/box-frame-vertical.gif);"></span>';
	echo '<span class="CaptionBorderBottom" style="background-image:url(./layouts/tibiacom/images/content/table-headline-border.gif);"></span>';
	echo '<span class="CaptionEdgeLeftBottom" style="background-image:url(./layouts/tibiacom/images/content/box-frame-edge.gif);"></span>';
	echo '<span class="CaptionEdgeRightBottom" style="background-image:url(./layouts/tibiacom/images/content/box-frame-edge.gif);"></span>';
	echo '</div></div>';

	echo '<table class="Table3" cellpadding="0" cellspacing="0"><tr><td>';
	echo '<div class="InnerTableContainer">';
	echo '<p style="margin:6px 4px 10px 4px; font-size:12px;">' . htmlspecialchars($subtitle) . '</p>';
	echo '<table class="TableContent" width="100%" style="border:1px solid #faf0d7;">';
	echo '<tr bgcolor="' . $vdark . '" style="color:#fff; font-weight:bold;">';
	echo '<td width="10%">#</td>';
	echo '<td width="45%">Personagem</td>';
	echo '<td width="20%">Level</td>';
	echo '<td width="25%">Status</td>';
	echo '</tr>';

	if(empty($rows))
	{
		echo '<tr bgcolor="' . $light . '"><td colspan="4" style="text-align:center; padding:10px;">' . htmlspecialchars($emptyText) . '</td></tr>';
	}
	else
	{
		$rank = 1;
		foreach($rows as $idx => $row)
		{
			$bg = ($idx % 2 === 0) ? $light : $dark;
			$isOnline = ((int)$row['is_online'] === 1);
			$statusHtml = $isOnline
				? '<span style="color:#008000; font-weight:bold;">Online</span>'
				: '<span style="color:#666;">Offline</span>';

			echo '<tr bgcolor="' . $bg . '">';
			echo '<td>' . $rank++ . '</td>';
			echo '<td><a href="?subtopic=characters&name=' . urlencode($row['name']) . '">' . htmlspecialchars($row['name']) . '</a></td>';
			echo '<td>' . (int)$row['level'] . '</td>';
			echo '<td>' . $statusHtml . '</td>';
			echo '</tr>';
		}
	}

	echo '</table></div></td></tr></table></div>';
};

$renderTable(
	'Rook Guards (Nível 32+)',
	'Guardiões lendários de Rookgaard que alcançaram o Nível 32 na ilha e receberam o outfit de Guarda completo.',
	$rookGuards,
	'Nenhum jogador alcançou o posto de Rook Guard ainda.'
);

$renderTable(
	'Rook Recruiters (Nível 9 - 31)',
	'Aventureiros que permaneceram em Rookgaard após o Nível 8 e foram promovidos a Rook Recruiter.',
	$rookRecruiters,
	'Nenhum Rook Recruiter registrado no momento.'
);
?>
