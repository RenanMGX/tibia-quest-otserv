<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/headline-killstatistics.gif" alt="Contentbox headline">
<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark  = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$players_deaths = new DatabaseList('PlayerDeath');
$players_deaths->setFilter(new SQL_Filter(new SQL_Field('id', 'players'), SQL_Filter::EQUAL, new SQL_Field('player_id', 'player_deaths')));
$players_deaths->addOrder(new SQL_Order(new SQL_Field('time'), SQL_Order::DESC));
$players_deaths->setLimit(100);

$players_deaths_count = 0;
$players_rows = '';

foreach($players_deaths as $death)
{
	$bgcolor = (($players_deaths_count++ % 2 == 1) ? $dark : $light);
	$victimName = isset($death->data['name']) ? (string)$death->data['name'] : '';
	$killerStr = $death->getKillerString();
	$mostDmgStr = $death->getMostDamageString();
	$details = '<a href="index.php?subtopic=characters&name='.urlencode($victimName).'"><b>'.htmlspecialchars($victimName).'</b></a> died at level <b>'.(int)$death->getLevel().'</b> by '.$killerStr;
	if($mostDmgStr != '' && $killerStr != $mostDmgStr)
		$details .= ' and '.$mostDmgStr;

	$isPlayerKill = ((int)$death->data['is_player'] === 1) ? 'pvp' : 'pve';
	$searchAttr = htmlspecialchars(strtolower($victimName . ' ' . strip_tags($killerStr . ' ' . $mostDmgStr)));

	$players_rows .= '<tr bgcolor="'.$bgcolor.'" class="ks-row" data-type="'.$isPlayerKill.'" data-search="'.$searchAttr.'">
		<td width="36" align="center">'.$players_deaths_count.'.</td>
		<td width="135"><small>'.date("j.m.Y, H:i:s", (int)$death->getTime()).'</small></td>
		<td>'.$details.'</td>
	</tr>';
}

if($players_deaths_count == 0)
{
	$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%">
		<tr bgcolor="'.$vdark.'"><td class="white"><b>Last Deaths</b></td></tr>
		<tr bgcolor="'.$dark.'"><td>No one died on '.htmlspecialchars($config['server']['serverName']).'.</td></tr>
	</table><br>';
}
else
{
	$main_content .= '
	<div style="display:flex;flex-wrap:wrap;gap:8px;align-items:center;background:'.$dark.';border:1px solid #8a7352;padding:8px;margin-bottom:8px;">
		<input type="text" id="ksSearchInput" placeholder="Search victim or killer..." style="flex:1 1 200px;padding:4px 6px;border:1px solid #8a7352;font-size:12px;" />
		<select id="ksTypeFilter" style="padding:4px 6px;border:1px solid #8a7352;font-size:12px;">
			<option value="all">All Deaths ('.$players_deaths_count.')</option>
			<option value="pvp">Player Kills (PvP)</option>
			<option value="pve">Monsters / Other</option>
		</select>
	</div>
	<table border="0" cellspacing="1" cellpadding="4" width="100%">
		<tr bgcolor="'.$vdark.'">
			<td class="white" align="center"><b>#</b></td>
			<td class="white"><b>Time</b></td>
			<td class="white"><b>Last Deaths on '.htmlspecialchars($config['server']['serverName']).'</b></td>
		</tr>
		'.$players_rows.'
	</table>
	<script type="text/javascript">
	(function() {
		var inp = document.getElementById("ksSearchInput");
		var sel = document.getElementById("ksTypeFilter");
		function filterRows() {
			var q = (inp ? inp.value : "").toLowerCase().trim();
			var t = sel ? sel.value : "all";
			var rows = document.querySelectorAll(".ks-row");
			for (var i = 0; i < rows.length; i++) {
				var r = rows[i];
				var okT = (t === "all" || r.getAttribute("data-type") === t);
				var okQ = (q === "" || r.getAttribute("data-search").indexOf(q) !== -1);
				r.style.display = (okT && okQ) ? "" : "none";
			}
		}
		if (inp) inp.addEventListener("input", filterRows);
		if (sel) sel.addEventListener("change", filterRows);
	})();
	</script>';
}
