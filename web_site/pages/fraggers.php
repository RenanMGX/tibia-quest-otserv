<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/headline-killstatistics.gif" alt="Contentbox headline">
<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark  = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$sample_account_name = getenv('SAMPLE_ACCOUNT_NAME');
if($sample_account_name === false || $sample_account_name === '')
	$sample_account_name = 'otserver_templates';

$fraggers = $SQL->query('
	SELECT COUNT(1) AS frags, p.`name`, p.`level`, p.`vocation`,
	       (SELECT COUNT(1) FROM `players_online` po WHERE po.`player_id` = p.`id`) AS is_online
	FROM `player_deaths` pd
	JOIN `players` p ON p.`name` = pd.`killed_by`
	JOIN `accounts` a ON a.`id` = p.`account_id`
	WHERE pd.`is_player` = 1
	AND p.`deleted` = 0
	AND p.`group_id` <= 1
	AND p.`account_id` != 1
	AND a.`name` != ' . $SQL->quote($sample_account_name) . '
	AND p.`name` NOT LIKE \'%Sample%\'
	GROUP BY p.`id`, p.`name`, p.`level`, p.`vocation`
	ORDER BY frags DESC, p.`name` ASC
	LIMIT 50
')->fetchAll(PDO::FETCH_ASSOC);

$main_content .= '
<div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;margin-bottom:8px;">
	<b>Top Fraggers on '.htmlspecialchars($config['server']['serverName']).'</b>
	<input type="text" id="fraggerSearchInput" placeholder="Filter by player name..." style="padding:4px 6px;border:1px solid #8a7352;font-size:12px;width:200px;" />
</div>
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="'.$vdark.'">
		<td class="white" width="40" align="center"><b>#</b></td>
		<td class="white"><b>Name</b></td>
		<td class="white" width="120" align="center"><b>Level / Vocation</b></td>
		<td class="white" width="80" align="center"><b>Frags</b></td>
	</tr>';

if(count($fraggers) === 0)
{
	$main_content .= '<tr bgcolor="'.$light.'"><td colspan="4" align="center" style="padding:12px;">No player frags recorded yet.</td></tr>';
}
else
{
	foreach($fraggers as $idx => $player)
	{
		$rank = $idx + 1;
		$bg = ($idx % 2 === 0) ? $light : $dark;
		$voc = isset($vocation_name[(int)$player['vocation']]) ? $vocation_name[(int)$player['vocation']] : 'Unknown';
		$nameColor = ((int)$player['is_online'] > 0) ? 'green' : '#5A2800';
		$main_content .= '<tr bgcolor="'.$bg.'" class="fragger-row" data-name="'.htmlspecialchars(strtolower($player['name'])).'">
			<td align="center"><b>'.$rank.'.</b></td>
			<td><a href="?subtopic=characters&name='.urlencode($player['name']).'" style="color:'.$nameColor.';"><b>'.htmlspecialchars($player['name']).'</b></a></td>
			<td align="center">'.(int)$player['level'].' '.htmlspecialchars($voc).'</td>
			<td align="center"><b>'.(int)$player['frags'].'</b></td>
		</tr>';
	}
}

$main_content .= '</table>
<script type="text/javascript">
(function() {
	var inp = document.getElementById("fraggerSearchInput");
	if (!inp) return;
	inp.addEventListener("input", function() {
		var q = this.value.toLowerCase().trim();
		var rows = document.querySelectorAll(".fragger-row");
		for (var i = 0; i < rows.length; i++) {
			rows[i].style.display = (q === "" || rows[i].getAttribute("data-name").indexOf(q) !== -1) ? "" : "none";
		}
	});
})();
</script>';
