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
			Sempre que você sobe de nível no servidor, ganha automaticamente <b>+3 Pontos de Maestria</b> para distribuir em atributos permanentes do seu personagem usando o comando <b>!points</b>.<br><br>
			Além disso, ao atingir marcos importantes de nível, você também recebe <b>bônus automáticos em dinheiro ou itens úteis</b> para impulsionar sua jornada!
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="3"><b>Character Mastery — Como usar !points</b></td>
	</tr>
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="24%"><b>Atributo</b></td>
		<td class="white" width="22%" align="center"><b>Custo</b></td>
		<td class="white"><b>Ganho por Aplicação</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Health (Vida Máxima)</b></td>
		<td align="center">10 pontos</td>
		<td>+10 de Vida Máxima permanente</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Mana (Mana Máxima)</b></td>
		<td align="center">10 pontos</td>
		<td>+10 de Mana Máxima permanente</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Capacity (Capacidade)</b></td>
		<td align="center">10 pontos</td>
		<td>+10 de Cap permanente</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Magic Level</b></td>
		<td align="center">10 pontos</td>
		<td>+1 Magic Level (Sorcerer, Druid e Paladin)</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Skills de Combate / Shield / Fishing</b></td>
		<td align="center">10 pontos</td>
		<td>+1 nível na skill escolhida conforme sua vocação (Distance para Paladin; Fist/Club/Sword/Axe para Knight; Shielding e Fishing para todos).</td>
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
