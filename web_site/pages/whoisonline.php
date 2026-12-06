<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/headline-whoisonline.gif" alt="Contentbox headline">
<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark  = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$orderby = 'name';
if(isset($_REQUEST['order']))
{
	if($_REQUEST['order'] == 'level')
		$orderby = 'level';
	elseif($_REQUEST['order'] == 'vocation')
		$orderby = 'vocation';
}

$players_online_data = $SQL->query('SELECT ' . $SQL->tableName('accounts') . '.' . $SQL->fieldName('flag') . ', ' . $SQL->tableName('accounts') . '.' . $SQL->fieldName('name') . ' AS account_name, ' . $SQL->tableName('players') . '.' . $SQL->fieldName('name') . ', ' . $SQL->tableName('players') . '.' . $SQL->fieldName('vocation') . ', ' . $SQL->tableName('players') . '.' . $SQL->fieldName('level') . ', ' . $SQL->tableName('players') . '.' . $SQL->fieldName('skull') . ' FROM ' . $SQL->tableName('accounts') . ', ' . $SQL->tableName('players') . ', ' . $SQL->tableName('players_online') . ' WHERE ' . $SQL->tableName('players') . '.' . $SQL->fieldName('id') . ' = ' . $SQL->tableName('players_online') . '.' . $SQL->fieldName('player_id') . ' AND ' . $SQL->tableName('accounts') . '.' . $SQL->fieldName('id') . ' = ' . $SQL->tableName('players') . '.' . $SQL->fieldName('account_id') . ' ORDER BY ' . $SQL->tableName('players') . '.' . $SQL->fieldName($orderby))->fetchAll();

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
if(!$can_view_samples)
{
	$filtered_online = array();
	foreach($players_online_data as $online_player)
	{
		if(stripos($online_player['name'], 'Sample') === false && strcasecmp((string)$online_player['account_name'], $sample_account_name) !== 0)
			$filtered_online[] = $online_player;
	}
	$players_online_data = $filtered_online;
}

$number_of_players_online = 0;
$vocations_online_count = array();
$players_rows = '';
foreach($players_online_data as $player)
{
	$vocation_id = (int)$player['vocation'];
	if(!isset($vocations_online_count[$vocation_id]))
		$vocations_online_count[$vocation_id] = 0;
	$vocations_online_count[$vocation_id] += 1;

	$bgcolor = (($number_of_players_online++ % 2 == 1) ? $dark : $light);
	$skull = '';
	if((int)$player['skull'] === 4)
		$skull = ' <img style="border:0;" src="./images/skulls/redskull.gif" alt="Red Skull" />';
	elseif((int)$player['skull'] === 5)
		$skull = ' <img style="border:0;" src="./images/skulls/blackskull.gif" alt="Black Skull" />';

	$vocation_label = isset($vocation_name[$vocation_id]) ? $vocation_name[$vocation_id] : 'Unknown';
	$players_rows .= '<tr bgcolor="'.$bgcolor.'" class="who-row" data-name="'.htmlspecialchars(strtolower($player['name'])).'" data-voc="'.$vocation_id.'" data-level="'.(int)$player['level'].'" data-vocname="'.htmlspecialchars(strtolower($vocation_label)).'">
		<td width="60%"><a href="?subtopic=characters&name='.urlencode($player['name']).'"><b>'.htmlspecialchars($player['name']).'</b></a>'.$skull.'</td>
		<td width="12%" align="center">'.(int)$player['level'].'</td>
		<td width="28%">'.htmlspecialchars($vocation_label).'</td>
	</tr>';
}

if(isset($config['status']['serverStatus_online']) && $config['status']['serverStatus_online'] == 0)
{
	$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%"><tr bgcolor="'.$vdark.'"><td class="white"><b>Server Status</b></td></tr><tr bgcolor="'.$dark.'"><td><b>'.htmlspecialchars($config['server']['serverName']).'</b> is currently OFFLINE.</td></tr></table><br>';
}
elseif($number_of_players_online == 0)
{
	$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%"><tr bgcolor="'.$vdark.'"><td class="white"><b>Server Status</b></td></tr><tr bgcolor="'.$dark.'"><td>Currently no one is playing on <b>'.htmlspecialchars($config['server']['serverName']).'</b>.</td></tr></table><br>';
}
else
{
	$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%">
		<tr bgcolor="'.$vdark.'"><td class="white"><b>Server Status</b></td></tr>
		<tr bgcolor="'.$dark.'"><td>Currently <b>'.$number_of_players_online.'</b> player(s) are online on <b>'.htmlspecialchars($config['server']['serverName']).'</b>.</td></tr>
	</table><br>
	<div style="display:flex;flex-wrap:wrap;gap:8px;align-items:center;background:'.$dark.';border:1px solid #8a7352;padding:8px;margin-bottom:8px;">
		<input type="text" id="whoSearchInput" placeholder="Filter online players..." style="flex:1 1 180px;padding:4px 6px;border:1px solid #8a7352;font-size:12px;" />
		<select id="whoVocFilter" style="padding:4px 6px;border:1px solid #8a7352;font-size:12px;">
			<option value="all">All Vocations ('.$number_of_players_online.')</option>';
			foreach($vocations_online_count as $vid => $cnt)
			{
				$vlabel = isset($vocation_name[$vid]) ? $vocation_name[$vid] : ('Vocation #'.$vid);
				$main_content .= '<option value="'.(int)$vid.'">'.htmlspecialchars($vlabel).' ('.$cnt.')</option>';
			}
	$main_content .= '</select>
	</div>
	<table border="0" cellspacing="1" cellpadding="4" width="100%" id="whoTable">
		<thead>
			<tr bgcolor="'.$vdark.'">
				<td><a href="?subtopic=whoisonline&order=name" class="white"><b>Name</b></a></td>
				<td align="center"><a href="?subtopic=whoisonline&order=level" class="white"><b>Level</b></a></td>
				<td><a href="?subtopic=whoisonline&order=vocation" class="white"><b>Vocation</b></a></td>
			</tr>
		</thead>
		<tbody>'.$players_rows.'</tbody>
	</table>
	<script type="text/javascript">
	(function() {
		var inp = document.getElementById("whoSearchInput");
		var sel = document.getElementById("whoVocFilter");
		function filterWho() {
			var q = (inp ? inp.value : "").toLowerCase().trim();
			var v = sel ? sel.value : "all";
			var rows = document.querySelectorAll(".who-row");
			for (var i = 0; i < rows.length; i++) {
				var r = rows[i];
				var okV = (v === "all" || r.getAttribute("data-voc") === v);
				var okQ = (q === "" || r.getAttribute("data-name").indexOf(q) !== -1);
				r.style.display = (okV && okQ) ? "" : "none";
			}
		}
		if (inp) inp.addEventListener("input", filterWho);
		if (sel) sel.addEventListener("change", filterWho);
	})();
	</script>';
}

$main_content .= '<br><form action="?subtopic=characters" method="post"><table width="100%" border="0" cellspacing="1" cellpadding="4"><tr bgcolor="'.$vdark.'"><td class="white"><b>Search Character</b></td></tr><tr bgcolor="'.$dark.'"><td><table border="0" cellpadding="1"><tr><td>Name:</td><td><input name="name" value="" size="29" maxlength="29" placeholder="Character name..."></td><td><input type="image" name="Submit" src="'.$layout_name.'/images/buttons/sbutton_submit.gif" border="0" width="120" height="18"></td></tr></table></td></tr></table></form>';
