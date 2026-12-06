<img id="ContentBoxHeadline" class="Title" src="pages/headline.php?txt=Zombie%20Event" alt="Contentbox headline">
<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$main_content .= '
<center>
	<h2><b><font color="red">ZOMBIE EVENT</font></b></h2>
	<img src="images/zombie.jpg" alt="Zombie Event">
</center><br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="2"><b>Informações do Zombie Event</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td width="28%"><b>Horário Automático</b></td>
		<td>Todos os dias às <b>17:00</b> (horário do servidor).</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Onde Entrar</b></td>
		<td>O portal abre na <b>Event Room</b> (acesso pelo <b>Templo de Thais</b>) e fica disponível por <b>10 minutos</b>.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Requisito</b></td>
		<td>Nível mínimo <b>100+</b>.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Como Funciona</b></td>
		<td>Ao entrar no portal, você é levado para a arena. Quando o tempo de inscrição termina, zumbis começam a surgir a cada minuto — seu objetivo é <b>desviar e sobreviver</b>! Quem for eliminado sai da arena e o último sobrevivente vence.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Sem Perda ao Morrer</b></td>
		<td>Ser eliminado dentro do evento <b>não</b> faz perder level, skills ou itens — você é curado e devolvido em segurança ao templo.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Recompensa do Vencedor</b></td>
		<td><b>1x Golden Raid Token</b> (item ID 21399).</td>
	</tr>
</table>';
?>
