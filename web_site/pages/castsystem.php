<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/cast.png" alt="Contentbox headline">
<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark  = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$order = isset($_REQUEST['order']) ? (string)$_REQUEST['order'] : 'spectators';
$orderMap = array(
	'name' => 'p.name ASC',
	'level' => 'p.level DESC',
	'vocation' => 'p.vocation ASC',
	'spectators' => 'lc.spectators DESC, p.level DESC'
);
$orderby = isset($orderMap[$order]) ? $orderMap[$order] : $orderMap['spectators'];

$casts = array();
try
{
	$stmt = $SQL->query("
		SELECT lc.player_id, lc.cast_name, lc.password, lc.description, lc.spectators,
		       p.name, p.level, p.vocation, a.flag
		FROM live_casts lc
		INNER JOIN players p ON p.id = lc.player_id
		LEFT JOIN accounts a ON a.id = p.account_id
		WHERE lc.player_id > 0
		ORDER BY {$orderby}
	");
	if($stmt)
		$casts = $stmt->fetchAll();
}
catch(PDOException $e)
{
	$casts = array();
}

$number_of_casts = count($casts);

if($number_of_casts === 0)
{
	$main_content .= '
	<table border="0" cellspacing="1" cellpadding="4" width="100%">
		<tr bgcolor="' . $vdark . '"><td class="white"><b>Status das Transmissões</b></td></tr>
		<tr bgcolor="' . $dark . '">
			<td style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;">
				<span>No momento não há nenhuma transmissão (Live Cast) ativa em ' . htmlspecialchars($config['server']['serverName']) . '.</span>
				<a href="index.php?subtopic=castsystem" style="padding:3px 8px;background:'.$vdark.';color:#fff;text-decoration:none;font-size:11px;font-weight:bold;border-radius:2px;">Atualizar</a>
			</td>
		</tr>
	</table><br>';
}
else
{
	$players_rows = '';
	foreach($casts as $idx => $cast)
	{
		$bgcolor = ($idx % 2 === 0) ? $light : $dark;
		$flag = '';
		if(!empty($config['site']['show_flag']) && !empty($cast['flag'])) {
			$flagFile = 'images/flags/' . basename((string)$cast['flag']) . '.png';
			if(is_file($flagFile))
				$flag = '<img src="' . htmlspecialchars($flagFile) . '" alt=""> ';
		}

		$vocId = (int)$cast['vocation'];
		$vocLabel = isset($vocation_name[$vocId]) ? $vocation_name[$vocId] : 'Aventureiro';
		$hasPwd = ((int)$cast['password'] === 1);
		$lockLabel = $hasPwd ? ' <span style="color:#b71c1c;">[Com Senha]</span>' : ' <span style="color:#2e7d32;">[Aberta]</span>';
		$descText = trim((string)$cast['description']);
		$castTitle = $cast['cast_name'] ?: $cast['name'];
		$searchAttr = htmlspecialchars(strtolower($cast['name'] . ' ' . $castTitle . ' ' . $descText));

		$players_rows .= '
		<tr bgcolor="' . $bgcolor . '" class="cast-row" data-lock="'.($hasPwd ? 'locked' : 'open').'" data-search="'.$searchAttr.'">
			<td width="38%">' . $flag . '<a href="index.php?subtopic=characters&amp;name=' . urlencode($cast['name']) . '"><b>' . htmlspecialchars($cast['name']) . '</b></a><br>' . (int)$cast['level'] . ' ' . htmlspecialchars($vocLabel) . '</td>
			<td width="34%">' . htmlspecialchars($castTitle) . $lockLabel . ($descText !== '' ? '<br><small>' . htmlspecialchars($descText) . '</small>' : '') . '</td>
			<td width="14%" align="center"><b>' . (int)$cast['spectators'] . '</b></td>
			<td width="14%" align="center"><font color="#008000"><b>AO VIVO</b></font></td>
		</tr>';
	}

	$main_content .= '
	<table border="0" cellspacing="1" cellpadding="4" width="100%">
		<tr bgcolor="' . $vdark . '"><td class="white"><b>Status das Transmissões</b></td></tr>
		<tr bgcolor="' . $dark . '">
			<td style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;">
				<span>Há <b>' . $number_of_casts . '</b> transmissão(ões) ativa(s) em ' . htmlspecialchars($config['server']['serverName']) . '.</span>
				<a href="index.php?subtopic=castsystem" style="padding:3px 8px;background:'.$vdark.';color:#fff;text-decoration:none;font-size:11px;font-weight:bold;border-radius:2px;">Atualizar</a>
			</td>
		</tr>
	</table><br>
	<div style="display:flex;flex-wrap:wrap;gap:8px;align-items:center;background:'.$dark.';border:1px solid #8a7352;padding:8px;margin-bottom:8px;">
		<input type="text" id="castSearchInput" placeholder="Buscar streamer ou título..." style="flex:1 1 180px;padding:4px 6px;border:1px solid #8a7352;font-size:12px;" />
		<select id="castLockFilter" style="padding:4px 6px;border:1px solid #8a7352;font-size:12px;">
			<option value="all">Todas ('.$number_of_casts.')</option>
			<option value="open">Abertas</option>
			<option value="locked">Com Senha</option>
		</select>
	</div>
	<table border="0" cellspacing="1" cellpadding="4" width="100%">
		<tr bgcolor="' . $vdark . '">
			<td><a href="index.php?subtopic=castsystem&amp;order=name" class="white"><b>Personagem</b></a></td>
			<td class="white"><b>Transmissão</b></td>
			<td align="center"><a href="index.php?subtopic=castsystem&amp;order=spectators" class="white"><b>Espectadores</b></a></td>
			<td align="center" class="white"><b>Status</b></td>
		</tr>
		' . $players_rows . '
	</table><br>
	<script type="text/javascript">
	(function() {
		var inp = document.getElementById("castSearchInput");
		var sel = document.getElementById("castLockFilter");
		function filterCast() {
			var q = (inp ? inp.value : "").toLowerCase().trim();
			var l = sel ? sel.value : "all";
			var rows = document.querySelectorAll(".cast-row");
			for (var i = 0; i < rows.length; i++) {
				var r = rows[i];
				var okL = (l === "all" || r.getAttribute("data-lock") === l);
				var okQ = (q === "" || r.getAttribute("data-search").indexOf(q) !== -1);
				r.style.display = (okL && okQ) ? "" : "none";
			}
		}
		if (inp) inp.addEventListener("input", filterCast);
		if (sel) sel.addEventListener("change", filterCast);
	})();
	</script>';
}

$main_content .= '
<table width="100%" border="0" cellspacing="1" cellpadding="4">
	<tr bgcolor="' . $vdark . '"><td class="white" colspan="2"><b>Como usar o Live Cast no Jogo</b></td></tr>
	<tr bgcolor="' . $light . '"><td width="28%"><b>!cast</b></td><td>Inicia uma transmissão pública para outros jogadores assistirem sua gameplay.</td></tr>
	<tr bgcolor="' . $dark . '"><td><b>!cast &lt;senha&gt;</b></td><td>Inicia uma transmissão protegida por senha.</td></tr>
	<tr bgcolor="' . $light . '"><td><b>!spectators</b></td><td>Mostra os nomes e a quantidade de espectadores assistindo sua transmissão.</td></tr>
	<tr bgcolor="' . $dark . '"><td><b>!stopcast</b></td><td>Encerra sua transmissão atual.</td></tr>
</table>';
