<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$main_content .= '
<center>
	<h2><b><font color="red">CAPTURE THE FLAG</font></b></h2>
	<img src="/images/ctf/Screenshot_6.png" width="280" height="250" alt="Capture the Flag 1">
	<img src="/images/ctf/Screenshot_7.png" width="250" height="250" alt="Capture the Flag 2">
</center><br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="2"><b>Informações do Capture The Flag</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td width="28%"><b>Horários Automáticos</b></td>
		<td><b>Quartas-feiras</b> às <b>20:00</b> | <b>Sábados e Domingos</b> às <b>16:00</b> (horário do servidor).</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Onde Entrar</b></td>
		<td>Um teleport abre na <b>Event Room</b> (acesso pelo <b>Templo de Thais</b>) e fica disponível por <b>10 minutos</b>.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Requisitos &amp; Restrições</b></td>
		<td>
			<ul style="margin: 4px 0 4px 18px; padding: 0;">
				<li><b>Nível mínimo:</b> 100+</li>
				<li><b>Proibido:</b> entrar com <i>Utana Vid</i> (invisibilidade) ou carregando <i>Stealth Ring</i>.</li>
			</ul>
		</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Times</b></td>
		<td>Os jogadores são divididos automaticamente em dois times equilibrados: <b>Time A (Vermelho)</b> vs <b>Time B (Azul)</b>, sem fogo amigo.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Objetivo</b></td>
		<td>Invadir a base adversária, clicar na <b>bandeira inimiga</b> e trazê-la até a sua própria base. Quem marcar <b>10 pontos (10 bandeiras)</b> primeiro vence!</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Indicador da Bandeira</b></td>
		<td>O jogador que está carregando a bandeira muda de cor e recebe um efeito visual contínuo. Ao morrer, a bandeira retorna para a base de origem.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Sem Perda ao Morrer</b></td>
		<td>Morrer durante o evento <b>não</b> faz perder level, skills ou itens — você é curado e enviado para a sala de espera/morte do evento.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Recompensa</b></td>
		<td>Todos os jogadores do time vencedor recebem <b>1x Golden Raid Token</b> (item ID 21399).</td>
	</tr>
</table>';
?>
