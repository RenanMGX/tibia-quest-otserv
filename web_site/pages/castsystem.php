<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/cast.png" alt="Contentbox headline">
<?php
if(!defined('INITIALIZED'))
	exit;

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
		<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white"><b>Status das Transmissões</b></td></tr>
		<tr bgcolor="' . $config['site']['darkborder'] . '"><td>No momento não há nenhuma transmissão (Live Cast) ativa em ' . htmlspecialchars($config['server']['serverName']) . '.</td></tr>
	</table><br>';
}
else
{
	$players_rows = '';
	foreach($casts as $idx => $cast)
	{
		$bgcolor = ($idx % 2 === 0) ? $config['site']['lightborder'] : $config['site']['darkborder'];
		$flag = '';
		if(!empty($config['site']['show_flag']) && !empty($cast['flag']))
			$flag = '<img src="images/flags/' . htmlspecialchars($cast['flag']) . '.png" alt=""> ';

		$vocId = (int)$cast['vocation'];
		$vocLabel = isset($vocation_name[$vocId]) ? $vocation_name[$vocId] : 'Aventureiro';
		$lockLabel = ((int)$cast['password'] === 1) ? ' <span style="color:#b71c1c;">[Com Senha]</span>' : ' <span style="color:#2e7d32;">[Aberta]</span>';
		$descText = trim((string)$cast['description']);

		$players_rows .= '
		<tr bgcolor="' . $bgcolor . '">
			<td width="38%">' . $flag . '<a href="index.php?subtopic=characters&amp;name=' . urlencode($cast['name']) . '"><b>' . htmlspecialchars($cast['name']) . '</b></a><br>' . (int)$cast['level'] . ' ' . htmlspecialchars($vocLabel) . '</td>
			<td width="34%">' . htmlspecialchars($cast['cast_name'] ?: $cast['name']) . $lockLabel . ($descText !== '' ? '<br><small>' . htmlspecialchars($descText) . '</small>' : '') . '</td>
			<td width="14%" align="center"><b>' . (int)$cast['spectators'] . '</b></td>
			<td width="14%" align="center"><font color="#008000"><b>AO VIVO</b></font></td>
		</tr>';
	}

	$main_content .= '
	<table border="0" cellspacing="1" cellpadding="4" width="100%">
		<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white"><b>Status das Transmissões</b></td></tr>
		<tr bgcolor="' . $config['site']['darkborder'] . '"><td>Há <b>' . $number_of_casts . '</b> transmissão(ões) ativa(s) em ' . htmlspecialchars($config['server']['serverName']) . '.</td></tr>
	</table><br>
	<table border="0" cellspacing="1" cellpadding="4" width="100%">
		<tr bgcolor="' . $config['site']['vdarkborder'] . '">
			<td><a href="index.php?subtopic=castsystem&amp;order=name" class="white"><b>Personagem</b></a></td>
			<td class="white"><b>Transmissão</b></td>
			<td align="center"><a href="index.php?subtopic=castsystem&amp;order=spectators" class="white"><b>Espectadores</b></a></td>
			<td align="center" class="white"><b>Status</b></td>
		</tr>
		' . $players_rows . '
	</table><br>';
}

$main_content .= '
<table width="100%" border="0" cellspacing="1" cellpadding="4">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white" colspan="2"><b>Como usar o Live Cast no Jogo</b></td></tr>
	<tr bgcolor="' . $config['site']['lightborder'] . '"><td width="28%"><b>!cast</b></td><td>Inicia uma transmissão pública para outros jogadores assistirem sua gameplay.</td></tr>
	<tr bgcolor="' . $config['site']['darkborder'] . '"><td><b>!cast &lt;senha&gt;</b></td><td>Inicia uma transmissão protegida por senha.</td></tr>
	<tr bgcolor="' . $config['site']['lightborder'] . '"><td><b>!spectators</b></td><td>Mostra os nomes e a quantidade de espectadores assistindo sua transmissão.</td></tr>
	<tr bgcolor="' . $config['site']['darkborder'] . '"><td><b>!stopcast</b></td><td>Encerra sua transmissão atual.</td></tr>
</table>';
?>
