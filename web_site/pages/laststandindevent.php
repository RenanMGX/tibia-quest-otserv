<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$main_content .= '
<center>
	<h2><b><font color="red">LAST MAN STANDING EVENT</font></b></h2>
	<img src="images/last.png" alt="Last Man Standing">
</center><br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="2"><b>Informações do Last Man Standing</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td width="28%"><b>Horário Automático</b></td>
		<td><b>Finais de Semana (Sábado e Domingo)</b> às <b>18:00</b> (horário do servidor).</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Onde Entrar</b></td>
		<td>O portal abre na <b>Event Room</b> (acesso pelo <b>Templo de Thais</b>) e fica disponível por <b>5 minutos</b>.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Requisito &amp; Restrições</b></td>
		<td>
			<ul style="margin: 4px 0 4px 18px; padding: 0;">
				<li><b>Nível mínimo:</b> 150+</li>
				<li><b>Limite:</b> até 100 jogadores (mínimo de 2 para iniciar)</li>
				<li><b>Anti-MC ativo:</b> não é permitido entrar com mais de 1 personagem do mesmo IP</li>
			</ul>
		</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Como Funciona</b></td>
		<td>Ao entrar no portal, você aguarda na sala de espera até o fechamento das inscrições. Todos são teleportados para a arena e batalham entre si até restar apenas <b>1 sobrevivente</b>!</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Sem Perda ao Morrer</b></td>
		<td>Morrer dentro do evento <b>não</b> faz perder level, skills ou itens — você é eliminado com segurança, curado e devolvido ao templo.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Recompensa do Vencedor</b></td>
		<td><b>2 Premium Points</b> na conta + <b>1x Golden Raid Token</b> (item ID 21399).</td>
	</tr>
</table>';
?>
