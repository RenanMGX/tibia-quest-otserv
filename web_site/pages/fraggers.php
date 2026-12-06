<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/headline-killstatistics.gif" alt="Contentbox headline">
<?php
if(!defined('INITIALIZED'))
	exit;

$main_content .= '<div style="text-align: center; font-weight: bold;">Top 30 fraggers on ' . htmlspecialchars($config['server']['serverName']) . '</div>
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '">
		<td class="white" style="text-align: center; font-weight: bold;">Name</td>
		<td class="white" style="text-align: center; font-weight: bold;">Frags</td>
	</tr>';

$sample_account_name = getenv('SAMPLE_ACCOUNT_NAME');
if($sample_account_name === false || $sample_account_name === '')
	$sample_account_name = 'otserver_templates';
$i = 0;
foreach($SQL->query('
	SELECT COUNT(1) frags, p.`name`
	FROM `player_deaths` pd
	JOIN `players` p ON p.`name` = pd.`killed_by`
	JOIN `accounts` a ON a.`id` = p.`account_id`
	WHERE pd.`is_player` = 1
	AND p.`deleted` = 0
	AND p.`group_id` <= 1
	AND p.`account_id` != 1
	AND a.`name` != ' . $SQL->quote($sample_account_name) . '
	AND p.`name` NOT LIKE \'%Sample%\'
	GROUP BY p.`id`, p.`name`
	ORDER BY frags DESC, p.`name` ASC
	LIMIT 30;
') as $player)
{
	$i++;
	$main_content .= '<tr bgcolor="' . (is_int($i / 2) ? $config['site']['lightborder'] : $config['site']['darkborder']) . '">
		<td><a href="?subtopic=characters&name=' . urlencode($player['name']) . '">' . htmlspecialchars($player['name']) . '</a></td>
		<td style="text-align: center;">' . $player['frags'] . '</td>
	</tr>';
}

$main_content .= '</table>';