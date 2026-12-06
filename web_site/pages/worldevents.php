<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$main_content .= '
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Eventos Especiais (Loteria Online, Mystery Box &amp; Happy Hour)</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			Além dos eventos de arena (BattleField, Capture The Flag, Zombie Event e Last Man Standing), o servidor conta com <b>3 eventos automáticos contínuos</b> que recompensam quem está online e caçando!
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="2"><b>1. Loteria Online (A cada 2 horas)</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td width="28%"><b>Como participar</b></td>
		<td>Basta estar <b>online no jogo</b> com um personagem nível <b>20+</b>.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Funcionamento</b></td>
		<td>A cada 2 horas, o sistema sorteia automaticamente 1 jogador conectado e anuncia o vencedor para todo o servidor.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Prêmio</b></td>
		<td><b>1x Golden Raid Token</b> + <b>1x Mystery Box</b> entregues direto na backpack.</td>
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
		<td>Ganhando a <b>Loteria Online</b> ou trocando por <b>2 Tokens</b> no <a href="?subtopic=eventshop"><b>Event Shop (!eventshop)</b></a>.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Possíveis Prêmios</b></td>
		<td>
			<ul style="margin: 4px 0 4px 18px; padding: 0;">
				<li><b>Comuns:</b> 2x Crystal Coins, 3x Blood Herbs, 1x Golden Raid Token</li>
				<li><b>Incomuns:</b> 5x Crystal Coins, Stamina Refill (42h), Experience Card (12h)</li>
				<li><b>Raros / Épicos (anúncio global!):</b> Backpack of Holding, Pair of Soft Boots, Rift Runner Mount Doll ou Vibrant Egg (Mount)</li>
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
