<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$main_content .= '
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Eventos Especiais (Loteria Online Dinâmica, Mystery Box &amp; Happy Hour)</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			Além dos eventos de arena (BattleField, Capture The Flag, Zombie Event e Last Man Standing), o servidor conta com <b>3 eventos automáticos contínuos</b> com balanceamento dinâmico para recompensar quem está online e caçando sem inflacionar a economia!
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="2"><b>1. Loteria Online Dinâmica (A cada 2 horas)</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td width="28%"><b>Como participar</b></td>
		<td>Basta estar <b>online no jogo</b> com personagem nível <b>20+</b> (1 participação por conta para evitar abuso de multiclients).</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Escala por População</b></td>
		<td>
			&bull; <b>1 a 15 contas online:</b> 1 vencedor (Mystery Box + Golden Raid Token + 50k Gold) e <b>8%</b> de bônus raro.<br>
			&bull; <b>16 a 50 contas online:</b> 2 vencedores (#1 Mystery Box + Token; #2 Mystery Box + 2 Silver Tokens) e <b>5%</b> de bônus raro.<br>
			&bull; <b>51+ contas online:</b> 3 vencedores (#1 Box + Token; #2 Box; #3 Token + 30k) e <b>3%</b> de bônus raro no #1.
		</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Resgate Anti-AFK</b></td>
		<td>O vencedor tem 3 minutos para confirmar o prêmio na tela (ou com <b>!confirmar</b>).</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="2"><b>2. Happy Hour (+30% XP Global)</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td width="28%"><b>Horário Diário</b></td>
		<td>Todos os dias às <b>21:00</b> (duração de <b>1 hora</b>, até 22:00).</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Bônus</b></td>
		<td>Todos os jogadores do servidor recebem <b>+30% de Experiência</b> acumulável com Stamina Verde, Experience Card e Daily Reward!</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="2"><b>3. Mystery Box (Caixa da Sorte)</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td width="28%"><b>Onde conseguir</b></td>
		<td>Ganhando a <b>Loteria Online</b>, completando 7 dias no <b>!daily</b> ou trocando por <b>2 Tokens</b> no <a href="?subtopic=eventshop"><b>Event Shop (!eventshop)</b></a>.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Chances Calibradas (100%)</b></td>
		<td>
			<ul style="margin: 4px 0 4px 18px; padding: 0;">
				<li><b>Comuns (62%):</b> 1x Golden Raid Token + 30k, 50k Gold, 4x Silver Tokens ou Stamina Refill (42h)</li>
				<li><b>Incomuns (28%):</b> Experience Card (12h), 2x Gold Tokens ou Arma de Treino Durável (adaptada à sua vocação)</li>
				<li><b>Raros (8,5%):</b> Backpacks especiais, Equipamentos Raros (BoH, Zaoan Helmet, Yalahari Mask, Zaoan Monk Robe, Royal/Master Armors), Soft Boots ou Épicos mid-high (Ornate, Depth, Prismatic, Gill, Eldritch)</li>
				<li><b>Míticos (1,5% — anúncio global!):</b> Rift Runner Mount Doll ou Vibrant Egg (Mount)</li>
			</ul>
		</td>
	</tr>
</table>';

if(class_exists('SeasonalEvents'))
{
	$seasonalStates = SeasonalEvents::getStates($SQL);
	$main_content .= '<br>
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="2"><b>4. Eventos Sazonais Automáticos (Natal &amp; Ano Novo)</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td colspan="2">Durante alguns dias antes e depois das datas comemorativas, o site e o servidor entram automaticamente no clima festivo com bônus de XP e presentes diários!</td>
	</tr>';

	$sIdx = 0;
	foreach($seasonalStates as $st)
	{
		$sIdx++;
		$info = $st['info'];
		$bg = ($sIdx % 2 === 1) ? $light : $dark;
		$statusText = $st['active']
			? '<span style="color:#1b5e20;font-weight:bold;">ATIVO AGORA</span>'
			: '<span style="color:#666;">Agendado</span>';

		$main_content .= '
	<tr bgcolor="' . $bg . '">
		<td width="28%"><b>' . htmlspecialchars($info['name']) . '</b><br><small>' . $statusText . '</small></td>
		<td>
			<b>Período:</b> ' . htmlspecialchars($info['period_label']) . '<br>
			<b>Bônus:</b> +' . (int)$info['xp_bonus'] . '% XP global &bull; <b>Comando:</b> <code>' . htmlspecialchars($info['command']) . '</code><br>
			<b>Recompensas:</b> ' . htmlspecialchars($info['rewards_summary']) . '
		</td>
	</tr>';
	}

	$main_content .= '</table>';
}
?>
