<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/headline-highscores.gif" alt="Contentbox headline">
<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark  = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$list = isset($_REQUEST['list']) ? (string)$_REQUEST['list'] : 'experience';
$page = isset($_REQUEST['page']) ? max(0, min(50, (int)$_REQUEST['page'])) : 0;
$vocation = (isset($_REQUEST['vocation']) && $_REQUEST['vocation'] !== '') ? (string)((int)$_REQUEST['vocation']) : '';

$skillMap = array(
	'experience' => array(Highscores::SKILL__LEVEL, 'Experience'),
	'magic'      => array(Highscores::SKILL__MAGLEVEL, 'Magic Level'),
	'shield'     => array(Highscores::SKILL_SHIELD, 'Shielding'),
	'distance'   => array(Highscores::SKILL_DISTANCE, 'Distance Fighting'),
	'club'       => array(Highscores::SKILL_CLUB, 'Club Fighting'),
	'sword'      => array(Highscores::SKILL_SWORD, 'Sword Fighting'),
	'axe'        => array(Highscores::SKILL_AXE, 'Axe Fighting'),
	'fist'       => array(Highscores::SKILL_FIST, 'Fist Fighting'),
	'fishing'    => array(Highscores::SKILL_FISHING, 'Fishing'),
);

if(!isset($skillMap[$list]))
	$list = 'experience';

$id = $skillMap[$list][0];
$list_name = $skillMap[$list][1];
$world_name = $config['server']['serverName'];
$offset = $page * 100;
$skills = new Highscores($id, 100, $page, $vocation);

$main_content .= '<table border="0" cellpadding="0" cellspacing="0" width="100%"><tr>
<td valign="top" width="80%">
	<center><h2 style="margin-top:0;">Ranking for '.htmlspecialchars($list_name).' on '.htmlspecialchars($world_name).'</h2></center>
	<div style="display:flex;flex-wrap:wrap;gap:8px;align-items:center;background:'.$dark.';border:1px solid #8a7352;padding:8px;margin-bottom:8px;">
		<form action="index.php" method="get" style="display:flex;gap:6px;align-items:center;margin:0;">
			<input type="hidden" name="subtopic" value="highscores" />
			<input type="hidden" name="list" value="'.htmlspecialchars($list).'" />
			<label for="hsVocSelect" style="font-size:12px;font-weight:bold;">Vocation:</label>
			<select name="vocation" id="hsVocSelect" onchange="this.form.submit()" style="padding:3px 6px;border:1px solid #8a7352;font-size:12px;">
				<option value="">All Vocations</option>';
				if(isset($vocation_name) && is_array($vocation_name))
				{
					foreach($vocation_name as $vid => $vname)
					{
						if((int)$vid === 24) continue;
						$sel = ($vocation !== '' && (int)$vocation === (int)$vid) ? ' selected="selected"' : '';
						$main_content .= '<option value="'.(int)$vid.'"'.$sel.'>'.htmlspecialchars($vname).'</option>';
					}
				}
$main_content .= '
			</select>
		</form>
		<input type="text" id="hsQuickSearch" placeholder="Filter this page by name..." style="flex:1 1 160px;padding:4px 6px;border:1px solid #8a7352;font-size:12px;" />
	</div>

	<table border="0" cellpadding="4" cellspacing="1" width="100%">
		<tr bgcolor="'.$vdark.'">
			<td class="whites" width="45" align="right"><b>Rank</b></td>
			<td class="whites"><b>Name</b></td>
			<td class="whites" width="90" align="center"><b>'.($list === 'experience' ? 'Level' : 'Skill').'</b></td>';
if($list == "experience")
	$main_content .= '<td class="whites" width="120" align="center"><b>Experience</b></td>';
$main_content .= '</tr>';

$number_of_rows = 0;
foreach($skills as $skill)
{
	if($list == "magic")
		$value = $skill->getMagLevel();
	elseif($list == "experience")
		$value = $skill->getLevel();
	else
		$value = $skill->getScore();
	$bgcolor = (($number_of_rows++ % 2 == 1) ? $dark : $light);
	$nameColor = ($skill->getOnline() > 0) ? 'green' : '#b30000';
	$main_content .= '<tr bgcolor="'.$bgcolor.'" class="hs-row" data-name="'.htmlspecialchars(strtolower($skill->getName())).'">
		<td style="text-align:right">'.($offset + $number_of_rows).'.</td>
		<td><a href="?subtopic=characters&name='.urlencode($skill->getName()).'" style="color:'.$nameColor.';"><b>'.htmlspecialchars($skill->getName()).'</b></a><br><small>'.(int)$skill->getLevel().' '.htmlspecialchars(Website::getVocationName($skill->getVocation())).'</small></td>
		<td align="center"><b>'.number_format((int)$value).'</b></td>';
	if($list == "experience")
		$main_content .= '<td align="center">'.number_format((float)$skill->getExperience()).'</td>';
	$main_content .= '</tr>';
}

if($number_of_rows === 0)
{
	$colspan = ($list === 'experience') ? 4 : 3;
	$main_content .= '<tr bgcolor="'.$light.'"><td colspan="'.$colspan.'" align="center" style="padding:12px;">No players found on this page.</td></tr>';
}

$main_content .= '</table>
	<div style="display:flex;justify-content:space-between;align-items:center;margin-top:8px;">
		<div>';
if($page > 0)
	$main_content .= '<a href="?subtopic=highscores&list='.urlencode($list).'&page='.($page - 1).'&vocation='.urlencode($vocation).'">&laquo; Previous Page</a>';
$main_content .= '</div><div><small>Page '.($page + 1).'</small></div><div>';
if($page < 50 && $number_of_rows >= 100)
	$main_content .= '<a href="?subtopic=highscores&list='.urlencode($list).'&page='.($page + 1).'&vocation='.urlencode($vocation).'">Next Page &raquo;</a>';
$main_content .= '</div></div>
</td>
<td width="12">&nbsp;</td>
<td width="18%" valign="top">
	<table border="0" cellpadding="4" cellspacing="1" width="100%">
		<tr bgcolor="'.$vdark.'"><td class="whites"><b>Choose a skill</b></td></tr>
		<tr bgcolor="'.$light.'"><td style="line-height:1.7;">';
foreach($skillMap as $sKey => $sInfo)
{
	$activeStyle = ($sKey === $list) ? 'font-weight:bold;text-decoration:underline;' : '';
	$main_content .= '<a href="?subtopic=highscores&list='.urlencode($sKey).'&vocation='.urlencode($vocation).'" class="size_xs" style="'.$activeStyle.'">'.htmlspecialchars($sInfo[1]).'</a><br>';
}
$main_content .= '</td></tr></table>
</td></tr></table>

<script type="text/javascript">
(function() {
	var inp = document.getElementById("hsQuickSearch");
	if (!inp) return;
	inp.addEventListener("input", function() {
		var q = this.value.toLowerCase().trim();
		var rows = document.querySelectorAll(".hs-row");
		for (var i = 0; i < rows.length; i++) {
			rows[i].style.display = (q === "" || rows[i].getAttribute("data-name").indexOf(q) !== -1) ? "" : "none";
		}
	});
})();
</script>';
