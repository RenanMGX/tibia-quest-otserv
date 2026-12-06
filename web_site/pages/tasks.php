<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$tasks = array(
	array('Crocodiles', '8+', '150', '15.000 XP', '5.000 gp', '2 pts', 'The Snapper'),
	array('Tarantulas', '8+', '150', '20.000 XP', '7.500 gp', '2 pts', 'Hide'),
	array('Minotaurs (todos)', '8+', '200', '25.000 XP', '10.000 gp', '3 pts', 'The Horned Fox'),
	array('Carniphilas', '20+', '150', '30.000 XP', '12.000 gp', '3 pts', 'Deathbine'),
	array('Mammoths', '20+', '150', '30.000 XP', '12.000 gp', '3 pts', 'The Bloodtusk'),
	array('Ancient Scarabs', '50+', '200', '70.000 XP', '25.000 gp', '4 pts', 'Fleshcrawler'),
	array('Bonebeasts', '50+', '200', '65.000 XP', '22.000 gp', '4 pts', 'Ribstride'),
	array('Mutated Rats', '50+', '200', '75.000 XP', '25.000 gp', '4 pts', 'Esmeralda'),
	array('Ice Golems', '50+', '200', '65.000 XP', '22.000 gp', '4 pts', 'Shardhead'),
	array('Necromancers & Priestesses', '60+', '250', '110.000 XP', '35.000 gp', '5 pts', 'Necropharus'),
	array('Giant Spiders', '80+', '300', '160.000 XP', '50.000 gp', '6 pts', 'The Old Widow'),
	array('Dragons & Dragon Lords', '80+', '300', '200.000 XP', '60.000 gp', '6 pts', 'Demodras'),
	array('Sea Serpents', '120+', '350', '300.000 XP', '85.000 gp', '8 pts', 'Leviathan'),
	array('Hellhounds', '130+', '250', '380.000 XP', '100.000 gp', '9 pts', 'Kerberos'),
	array('Ghastly Dragons', '130+', '300', '450.000 XP', '120.000 gp', '10 pts', 'Ethershreck')
);

$main_content .= '
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Task System (Missões de Caça com Contador na Tela)</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			O <b>Task System</b> permite aceitar até <b>3 missões de caça simultâneas</b> diretamente pelo comando <b>!task</b>. A cada criatura abatida, um <b>contador em tempo real aparece na tela</b> mostrando seu progresso.<br><br>
			Ao concluir cada missão, você recebe <b>Experiência</b>, <b>Dinheiro (Gold)</b>, <b>Task Points</b> (para subir de Rank) e <b>+1 Boss Point</b>, desbloqueando o boss exclusivo daquela task!
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="28%"><b>Comando</b></td>
		<td class="white"><b>O que faz</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!task</b></td>
		<td>Abre a janela interativa do Task System para iniciar missões, resgatar recompensas, cancelar tasks ou invocar o boss de uma task concluída.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!task status</b></td>
		<td>Exibe no chat seu Rank, Task Points, Boss Points e o andamento de todas as suas tasks ativas.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!task claim</b></td>
		<td>Resgata imediatamente a recompensa de todas as tasks concluídas.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!task boss &lt;nome&gt;</b></td>
		<td>Gasta <b>1 Boss Point</b> para invocar o boss de uma task já concluída (precisa estar fora de Protection Zone).</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!task cancel &lt;nome&gt;</b></td>
		<td>Cancela uma task ativa para liberar espaço para outra.</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Task</b></td>
		<td class="white" align="center"><b>Nível</b></td>
		<td class="white" align="center"><b>Kills</b></td>
		<td class="white" align="center"><b>EXP</b></td>
		<td class="white" align="center"><b>Gold</b></td>
		<td class="white" align="center"><b>Task Pts</b></td>
		<td class="white"><b>Boss (+1 Boss Pt)</b></td>
	</tr>';

foreach($tasks as $idx => $t)
{
	$bg = ($idx % 2 === 0) ? $light : $dark;
	$main_content .= '
	<tr bgcolor="' . $bg . '">
		<td><b>' . htmlspecialchars($t[0]) . '</b></td>
		<td align="center">' . htmlspecialchars($t[1]) . '</td>
		<td align="center">' . htmlspecialchars($t[2]) . '</td>
		<td align="center">' . htmlspecialchars($t[3]) . '</td>
		<td align="center">' . htmlspecialchars($t[4]) . '</td>
		<td align="center">' . htmlspecialchars($t[5]) . '</td>
		<td><b>' . htmlspecialchars($t[6]) . '</b></td>
	</tr>';
}

$main_content .= '
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Ranks e Dicas para Enfrentar os Bosses</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			<ul style="margin: 6px 0 6px 18px; padding: 0;">
				<li><b>Ranks de Caçador:</b> Iniciante (0 pts) &rarr; Batedor (10 pts) &rarr; Caçador (25 pts) &rarr; Veterano (50 pts) &rarr; Mestre Caçador (90 pts) &rarr; Lenda da Caça (150 pts).</li>
				<li><b>Tasks repetíveis:</b> você pode repetir qualquer task quantas vezes quiser para acumular XP, gold, Task Points e Boss Points.</li>
				<li><b>Como enfrentar o boss:</b> após concluir a task pelo menos uma vez, saia de uma Protection Zone (em um local aberto e seguro), abra <b>!task</b>, selecione a missão e clique em <b>Enfrentar Boss</b> (ou digite <code>!task boss &lt;nome&gt;</code>). Cada invocação consome <b>1 Boss Point</b> e possui cooldown de 60 segundos.</li>
			</ul>
		</td>
	</tr>
</table>
';
?>
