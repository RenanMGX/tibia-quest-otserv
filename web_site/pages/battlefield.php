<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$main_content .= '
<center>
	<h2><b><font color="red">BATTLEFIELD EVENT</font></b></h2>
	<img src="/images/bf2.png" alt="BattleField Event">
</center><br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="2"><b>Informações do BattleField Event</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td width="28%"><b>Horários Automáticos</b></td>
		<td><b>Sexta-feira, Sábado e Domingo</b> às <b>20:00</b> (horário do servidor).</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Onde Entrar</b></td>
		<td>Um teleport é aberto na <b>Event Room</b> (acesso pelo <b>Templo de Thais</b>) e permanece aberto por <b>10 minutos</b>.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Requisito</b></td>
		<td>Nível mínimo <b>150+</b>.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Times</b></td>
		<td>Dois times balanceados automaticamente pelo sistema: <b>Time Purple</b> vs <b>Time Green</b> (sem dano entre aliados).</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Como Funciona</b></td>
		<td>Após os 10 minutos de inscrição, as barreiras são removidas e a batalha começa. Vence o time que eliminar todos os adversários ou somar mais eliminações ao fim do tempo.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Sem Perda ao Morrer</b></td>
		<td>Morrer dentro do evento <b>não</b> faz perder level, skills ou equipamentos — você é curado, recupera sua outfit original e volta em segurança ao templo.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Recompensa</b></td>
		<td>Os jogadores do time vencedor recebem <b>1x Golden Raid Token</b> (item ID 21399).</td>
	</tr>
</table>';
?>
