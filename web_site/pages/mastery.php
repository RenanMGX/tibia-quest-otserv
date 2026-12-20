<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$main_content .= '
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Character Mastery (!points) &amp; Recompensas de Nível</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			Sempre que você sobe de nível até o <b>Nível 400</b>, ganha automaticamente <b>+3 Pontos de Maestria</b> por nível para distribuir em atributos permanentes do seu personagem usando o comando <b>!points</b> (aplicado a todas as vocações, incluindo promoções e Super Promoções).<br><br>
			A interface moderna do <b>!points</b> abre em modo <b>bot-safe</b> (não interfere nos cliques nem rouba foco do jogo) e permite clicar em <b>+ Evoluir</b> várias vezes seguidas em tempo real sem fechar a janela.<br><br>
			A partir do <b>nível 401</b> não são concedidos novos pontos. Além disso, os custos são <b>progressivos</b> e cada atributo possui um <b>limite máximo de melhorias</b> por vocação para manter o combate equilibrado.<br><br>
			Ao atingir marcos importantes de nível, você também recebe <b>bônus automáticos em dinheiro ou itens úteis</b> para impulsionar sua jornada!
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="4"><b>Character Mastery — Custos, Ganhos e Limites (!points)</b></td>
	</tr>
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="22%"><b>Atributo</b></td>
		<td class="white" width="22%" align="center"><b>Custo Progressivo</b></td>
		<td class="white" width="22%" align="center"><b>Limite de Melhorias</b></td>
		<td class="white"><b>Ganho por Aplicação</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Health (Vida Máxima)</b></td>
		<td align="center">10 pts (+1 por compra)</td>
		<td align="center">25x (20x em Rook)</td>
		<td>+25 HP (Mage), +35 HP (Paladin), +50 HP (Knight), +15 HP (Rook)</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Mana (Mana Máxima)</b></td>
		<td align="center">10 pts (+1 por compra)</td>
		<td align="center">25x (20x em Rook)</td>
		<td>+60 Mana (Mage), +40 Mana (Paladin), +25 Mana (Knight), +15 Mana (Rook)</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Capacity (Capacidade)</b></td>
		<td align="center">6 pts (+1 por compra)</td>
		<td align="center">20x</td>
		<td>+30 Cap (Mage), +40 Cap (Paladin), +50 Cap (Knight), +20 Cap (Rook)</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Magic Level</b></td>
		<td align="center">Mage: 20 (+4/compra)<br>Paladin: 25 (+5/compra)<br>Knight: 30 (+6/compra)</td>
		<td align="center">Mage: 15x<br>Paladin: 10x<br>Knight: 8x</td>
		<td>+1 Magic Level permanente (disponível para Sorcerer, Druid, Paladin e Knight, respeitando o teto de cada classe)</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Distance / Melee (Fist, Club, Sword, Axe)</b></td>
		<td align="center">20 pts (+4 por compra)</td>
		<td align="center">15x por skill</td>
		<td>+1 nível na skill escolhida (Distance para Paladin; Fist/Club/Sword/Axe para Knight)</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Shielding</b></td>
		<td align="center">15 pts (+3 por compra)</td>
		<td align="center">15x (Knight/Paladin)<br>10x (Mage/Rook)</td>
		<td>+1 Shielding permanente</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Fishing</b></td>
		<td align="center">5 pts (fixo)</td>
		<td align="center">30x</td>
		<td>+1 Fishing permanente</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="2"><b>Recompensas Automáticas por Nível</b></td>
	</tr>
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="24%"><b>Nível Alcançado</b></td>
		<td class="white"><b>Recompensa Entregue Automaticamente</b></td>
	</tr>
	<tr bgcolor="' . $light . '"><td><b>Nível 8</b></td><td>2.000 gold coins direto no banco</td></tr>
	<tr bgcolor="' . $dark . '"><td><b>Nível 40</b></td><td>10.000 gold coins direto no banco</td></tr>
	<tr bgcolor="' . $light . '"><td><b>Nível 50</b></td><td>10.000 gold coins direto no banco</td></tr>
	<tr bgcolor="' . $dark . '"><td><b>Nível 75</b></td><td>10.000 gold coins direto no banco</td></tr>
	<tr bgcolor="' . $light . '"><td><b>Nível 100</b></td><td>40.000 gold coins direto no banco</td></tr>
	<tr bgcolor="' . $dark . '"><td><b>Nível 150</b></td><td>1x Blessed Wooden Stake na backpack</td></tr>
	<tr bgcolor="' . $light . '"><td><b>Nível 200</b></td><td>1x Boots of Haste na backpack</td></tr>
</table>
';
?>
