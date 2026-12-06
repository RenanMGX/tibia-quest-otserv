<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/headline-wars.png" alt="Contentbox headline">
<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark  = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$warFrags = array();
foreach($SQL->query('SELECT * FROM `guildwar_kills` ORDER BY `time` DESC')->fetchAll(PDO::FETCH_ASSOC) as $frag)
{
	$warFrags[$frag['warid']][] = $frag;
}

$wars = $SQL->query('
	SELECT `guild_wars`.`id`, `guild_wars`.`guild1`, `guild_wars`.`guild2`,
	       `guild_wars`.`name1`, `guild_wars`.`name2`, `guild_wars`.`status`,
	       `guild_wars`.`started`, `guild_wars`.`ended`,
	       (SELECT COUNT(1) FROM `guildwar_kills` WHERE `guildwar_kills`.`warid` = `guild_wars`.`id` AND `guildwar_kills`.`killerguild` = `guild_wars`.`guild1`) AS guild1_kills,
	       (SELECT COUNT(1) FROM `guildwar_kills` WHERE `guildwar_kills`.`warid` = `guild_wars`.`id` AND `guildwar_kills`.`killerguild` = `guild_wars`.`guild2`) AS guild2_kills
	FROM `guild_wars`
	ORDER BY `started` DESC
')->fetchAll(PDO::FETCH_ASSOC);

$main_content .= '
<table border="0" cellpadding="4" cellspacing="1" width="100%">
	<tr bgcolor="'.$vdark.'"><td class="white" align="center"><b>Guild Wars</b></td></tr>
	<tr bgcolor="'.$dark.'">
		<td align="center">
			To invite a guild to war, visit your <a href="?subtopic=guilds"><b>Guild Page</b></a>.
			&nbsp;|&nbsp; <a href="?subtopic=warantientrosa"><b>Anti-Entrosa System</b></a>
		</td>
	</tr>
</table>
<br />

<div style="display:flex;flex-wrap:wrap;gap:8px;align-items:center;background:'.$dark.';border:1px solid #8a7352;padding:8px;margin-bottom:8px;">
	<input type="text" id="warSearchInput" placeholder="Filter by guild name..." style="flex:1 1 180px;padding:4px 6px;border:1px solid #8a7352;font-size:12px;" />
	<select id="warStatusFilter" style="padding:4px 6px;border:1px solid #8a7352;font-size:12px;">
		<option value="all">All Statuses ('.count($wars).')</option>
		<option value="1">Active Wars</option>
		<option value="0">Pending Invitations</option>
		<option value="4">Ended Wars</option>
		<option value="2">Rejected</option>
		<option value="3">Canceled</option>
	</select>
</div>

<table width="100%" border="0" cellspacing="1" cellpadding="4" id="guildWarsTable">
	<tr bgcolor="'.$vdark.'">
		<td class="white" width="150" align="center"><b>Aggressor</b></td>
		<td class="white" align="center"><b>Information</b></td>
		<td class="white" width="150" align="center"><b>Enemy</b></td>
	</tr>';

if(count($wars) === 0)
{
	$main_content .= '<tr bgcolor="'.$light.'"><td colspan="3" align="center" style="padding:14px;">Currently there are no wars recorded.</td></tr>';
}
else
{
	foreach($wars as $idx => $war)
	{
		$bg = ($idx % 2 === 0) ? $light : $dark;
		$status = (int)$war['status'];
		$warId = (int)$war['id'];
		$g1Kills = (int)$war['guild1_kills'];
		$g2Kills = (int)$war['guild2_kills'];

		$infoHtml = '';
		$hasDetails = false;
		switch($status)
		{
			case 0:
				$hours = ($war['ended'] > $war['started']) ? round(($war['ended'] - $war['started']) / 3600) : 0;
				$infoHtml = '<b>Pending Acceptation</b><br />Invited on '.date("M d Y, H:i:s", (int)$war['started']).($hours > 0 ? ' for '.$hours.' hours.' : '.');
				break;
			case 1:
				$hasDetails = true;
				$infoHtml = '<div style="font-size:20px;font-weight:bold;margin:4px 0;"><span style="color:#b30000;">'.$g1Kills.'</span> : <span style="color:#006600;">'.$g2Kills.'</span></div>'
					. '<span style="color:#8b0000;font-weight:bold;">Active War</span><br />'
					. '<small>Began on '.date("M d Y, H:i:s", (int)$war['started']).'</small><br /><br />'
					. '<a href="#" class="war-toggle-btn" data-target="war-details-'.$warId.'">&raquo; Frag Details ('.(isset($warFrags[$warId]) ? count($warFrags[$warId]) : 0).') &laquo;</a>';
				break;
			case 2:
				$infoHtml = '<b>Rejected Invitation</b><br /><small>Invited on '.date("M d Y, H:i:s", (int)$war['started']).', rejected on '.date("M d Y, H:i:s", (int)$war['ended']).'.</small>';
				break;
			case 3:
				$infoHtml = '<b>Canceled Invitation</b><br /><small>Sent on '.date("M d Y, H:i:s", (int)$war['started']).', canceled on '.date("M d Y, H:i:s", (int)$war['ended']).'.</small>';
				break;
			case 4:
				$hasDetails = true;
				$infoHtml = '<b><i>Ended War</i></b><br />'
					. '<div style="font-size:15px;font-weight:bold;margin:2px 0;"><span style="color:#b30000;">'.$g1Kills.'</span> : <span style="color:#006600;">'.$g2Kills.'</span></div>'
					. '<small>'.date("M d Y, H:i", (int)$war['started']).' &ndash; '.date("M d Y, H:i", (int)$war['ended']).'</small><br /><br />'
					. '<a href="#" class="war-toggle-btn" data-target="war-details-'.$warId.'">&raquo; Frag Details ('.(isset($warFrags[$warId]) ? count($warFrags[$warId]) : 0).') &laquo;</a>';
				break;
			default:
				$infoHtml = 'Unknown status.';
				break;
		}

		$searchAttr = htmlspecialchars(strtolower($war['name1'] . ' ' . $war['name2']));
		$main_content .= '
		<tr bgcolor="'.$bg.'" class="war-row" data-status="'.$status.'" data-search="'.$searchAttr.'" data-war-id="'.$warId.'">
			<td align="center"><a href="?subtopic=guilds&action=show&guild='.(int)$war['guild1'].'"><img src="guild_image.php?id='.(int)$war['guild1'].'" width="64" height="64" border="0" /><br /><b>'.htmlspecialchars($war['name1']).'</b></a></td>
			<td align="center">'.$infoHtml.'</td>
			<td align="center"><a href="?subtopic=guilds&action=show&guild='.(int)$war['guild2'].'"><img src="guild_image.php?id='.(int)$war['guild2'].'" width="64" height="64" border="0" /><br /><b>'.htmlspecialchars($war['name2']).'</b></a></td>
		</tr>';

		if($hasDetails)
		{
			$main_content .= '<tr id="war-details-'.$warId.'" class="war-details-row" data-parent-war="'.$warId.'" style="display:none;background:'.$bg.';"><td colspan="3" style="padding:8px 12px;">';
			if(isset($warFrags[$warId]) && count($warFrags[$warId]) > 0)
			{
				foreach($warFrags[$warId] as $frag)
				{
					$plusColor = ((int)$frag['killerguild'] === (int)$war['guild1']) ? '#b30000' : '#006600';
					$main_content .= date("j M Y, H:i", (int)$frag['time']).' <span style="font-weight:bold;color:'.$plusColor.';">+</span> <a href="?subtopic=characters&name='.urlencode($frag['killer']).'"><b>'.htmlspecialchars($frag['killer']).'</b></a> killed <a href="?subtopic=characters&name='.urlencode($frag['target']).'">'.htmlspecialchars($frag['target']).'</a><br />';
				}
			}
			else
			{
				$main_content .= '<center>There were no frags on this war so far.</center>';
			}
			$main_content .= '</td></tr>';
		}
	}
}

$main_content .= '</table>

<script type="text/javascript">
(function() {
	var toggleBtns = document.querySelectorAll(".war-toggle-btn");
	for (var i = 0; i < toggleBtns.length; i++) {
		toggleBtns[i].addEventListener("click", function(e) {
			e.preventDefault();
			var row = document.getElementById(this.getAttribute("data-target"));
			if (row) row.style.display = (row.style.display === "none") ? "" : "none";
		});
	}
	var inp = document.getElementById("warSearchInput");
	var sel = document.getElementById("warStatusFilter");
	function filterWars() {
		var q = (inp ? inp.value : "").toLowerCase().trim();
		var st = sel ? sel.value : "all";
		var rows = document.querySelectorAll(".war-row");
		for (var i = 0; i < rows.length; i++) {
			var r = rows[i];
			var okSt = (st === "all" || r.getAttribute("data-status") === st);
			var okQ = (q === "" || r.getAttribute("data-search").indexOf(q) !== -1);
			var show = okSt && okQ;
			r.style.display = show ? "" : "none";
			var det = document.getElementById("war-details-" + r.getAttribute("data-war-id"));
			if (det && !show) det.style.display = "none";
		}
	}
	if (inp) inp.addEventListener("input", filterWars);
	if (sel) sel.addEventListener("change", filterWars);
})();
</script>';
