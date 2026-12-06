<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/headline-experiencetable.gif" alt="Contentbox headline">
<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

if(!function_exists('expTableEnvFloat'))
{
	function expTableEnvFloat($name, $default)
	{
		$val = getenv($name);
		return ($val !== false && $val !== '' && is_numeric($val)) ? (float)$val : (float)$default;
	}
}

if(!function_exists('expForLevel'))
{
	function expForLevel($level)
	{
		if($level <= 1)
			return 0;
		$n = $level - 1;
		return (int)(($n * (50 * $n * $n - 150 * $n + 400)) / 3);
	}
}

$rateExpBase = isset($config['server']['rateExp']) ? (float)$config['server']['rateExp'] : expTableEnvFloat('GAME_RATE_EXP', 100);
$rateRook = isset($config['server']['rateRookExp']) ? (float)$config['server']['rateRookExp'] : expTableEnvFloat('GAME_RATE_ROOK_EXP', 50);

$stages = array(
	array('min' => 1,   'max' => 8,    'label' => '1 - 8 (Rookgaard)', 'rate' => $rateRook),
	array('min' => 9,   'max' => 20,   'label' => '9 - 20',            'rate' => expTableEnvFloat('GAME_EXP_STAGE_9_20', 100)),
	array('min' => 21,  'max' => 50,   'label' => '21 - 50',           'rate' => expTableEnvFloat('GAME_EXP_STAGE_21_50', 80)),
	array('min' => 51,  'max' => 100,  'label' => '51 - 100',          'rate' => expTableEnvFloat('GAME_EXP_STAGE_51_100', 60)),
	array('min' => 101, 'max' => 180,  'label' => '101 - 180',         'rate' => expTableEnvFloat('GAME_EXP_STAGE_101_180', 40)),
	array('min' => 181, 'max' => 250,  'label' => '181 - 250',         'rate' => expTableEnvFloat('GAME_EXP_STAGE_181_250', 20)),
	array('min' => 251, 'max' => 350,  'label' => '251 - 350',         'rate' => expTableEnvFloat('GAME_EXP_STAGE_251_350', 10)),
	array('min' => 351, 'max' => 9999, 'label' => '351+',              'rate' => expTableEnvFloat('GAME_EXP_STAGE_351_PLUS', 5))
);

$getStageForLevel = function($lvl) use ($stages) {
	foreach($stages as $s)
	{
		if($lvl >= $s['min'] && $lvl <= $s['max'])
			return $s['rate'];
	}
	return $stages[count($stages) - 1]['rate'];
};

$ranges = array(
	'1-100'   => array(1, 100),
	'101-200' => array(101, 200),
	'201-300' => array(201, 300),
	'301-400' => array(301, 400),
	'401-500' => array(401, 500)
);
$selectedRange = isset($_GET['range']) && isset($ranges[$_GET['range']]) ? (string)$_GET['range'] : '1-100';
list($startLvl, $endLvl) = $ranges[$selectedRange];

$main_content .= '
<table border="0" cellpadding="4" cellspacing="1" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="3"><b>Stages de Experiência Atuais do Servidor</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td colspan="3">
			Os valores abaixo são carregados automaticamente das configurações ativas do servidor (<code>config.lua</code> / <code>.env</code>).<br>
			<b>Bônus de Stamina:</b> acima de 40h (Premium) = <b>1.5x</b> | abaixo de 14h = <b>0.5x</b> | <b>Rate Base:</b> ' . htmlspecialchars((string)$rateExpBase) . 'x.
		</td>
	</tr>
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="35%"><b>Faixa de Nível</b></td>
		<td class="white" width="30%" align="center"><b>Multiplicador</b></td>
		<td class="white" align="center"><b>Com Stamina Verde (1.5x)</b></td>
	</tr>';

foreach($stages as $idx => $s)
{
	$bg = ($idx % 2 === 0) ? $light : $dark;
	$greenRate = $s['rate'] * 1.5;
	$main_content .= '
	<tr bgcolor="' . $bg . '">
		<td><b>Nível ' . htmlspecialchars($s['label']) . '</b></td>
		<td align="center"><b>' . htmlspecialchars((string)$s['rate']) . 'x</b></td>
		<td align="center"><font color="#2e7d32"><b>' . htmlspecialchars((string)$greenRate) . 'x</b></font></td>
	</tr>';
}

$main_content .= '
</table>
<br>

<table border="0" cellpadding="4" cellspacing="1" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="4"><b>Tabela de Experiência por Nível (Níveis ' . $startLvl . ' a ' . $endLvl . ')</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td colspan="4" align="center">
			<b>Ver faixa de níveis:</b> ';

$links = array();
foreach($ranges as $rKey => $rBounds)
{
	if($rKey === $selectedRange)
		$links[] = '<b>[' . htmlspecialchars($rKey) . ']</b>';
	else
		$links[] = '<a href="?subtopic=experiencetable&amp;range=' . urlencode($rKey) . '">' . htmlspecialchars($rKey) . '</a>';
}
$main_content .= implode(' &nbsp;|&nbsp; ', $links);

$main_content .= '
		</td>
	</tr>
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="16%" align="center"><b>Nível</b></td>
		<td class="white" width="34%" align="right"><b>Experiência Total</b></td>
		<td class="white" width="30%" align="right"><b>EXP para Próximo Nível</b></td>
		<td class="white" width="20%" align="center"><b>Stage Ativo</b></td>
	</tr>';

for($lvl = $startLvl; $lvl <= $endLvl; $lvl++)
{
	$bg = ($lvl % 2 === 1) ? $light : $dark;
	$expTotal = expForLevel($lvl);
	$expNext = expForLevel($lvl + 1) - $expTotal;
	$stageRate = $getStageForLevel($lvl);

	$main_content .= '
	<tr bgcolor="' . $bg . '">
		<td align="center"><b>' . $lvl . '</b></td>
		<td align="right">' . number_format($expTotal, 0, ',', '.') . '</td>
		<td align="right">' . number_format($expNext, 0, ',', '.') . '</td>
		<td align="center">' . htmlspecialchars((string)$stageRate) . 'x</td>
	</tr>';
}

$main_content .= '</table>';
?>
