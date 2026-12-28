<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$main_content .= '
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Daily Reward &amp; Streak System (Recompensa Diária)</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			O sistema de <b>Recompensa Diária (Daily Reward)</b> premia sua presença no servidor com benefícios progressivos de <b>7 dias</b> — incluindo suprimentos adaptados ao seu level e vocação, Tokens, Arma de Treino, Stamina, bônus temporários de Treino/XP e até chance de equipamento raro no Baú Semanal.<br><br>
			É totalmente gratuito e igual para contas Free e Premium, incentivando logins recorrentes sem desbalancear a economia endgame.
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
		<td><b>!daily</b></td>
		<td>Abre a interface moderna (bot-safe) do Daily Reward dentro da Central do Servidor, mostrando os 7 dias, seu streak atual e o botão de resgate imediato.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!daily claim</b></td>
		<td>Resgata imediatamente a recompensa do dia sem precisar abrir a janela (também aceita <code>!daily resgatar</code>).</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!daily status</b></td>
		<td>Mostra sua sequência atual, recorde de dias seguidos, tempo para o próximo resgate e duração restante dos seus bônus ativos.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!daily list</b></td>
		<td>Lista no chat todas as recompensas do ciclo de 7 dias.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!exp</b></td>
		<td>Consulta o tempo restante do seu XP Boost e Bônus de Treino ativos.</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="14%"><b>Dia</b></td>
		<td class="white" width="32%"><b>Recompensa</b></td>
		<td class="white"><b>Detalhes</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Dia 1</b></td>
		<td><b>Kit de Caça</b></td>
		<td>Poções calibradas para sua vocação e nível (inclusive <i>Ultimate/Ascended</i> para high levels), runas essenciais e <b>15x Brown Mushroom</b>.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Dia 2</b></td>
		<td><b>Stamina (+1h) &amp; Token</b></td>
		<td>Restaura <b>+60 minutos</b> de Stamina (até 42h) + <b>1x Silver Token</b> + <b>20x Brown Mushroom</b>.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Dia 3</b></td>
		<td><b>Treino Intensivo (+25%)</b></td>
		<td>Ativa <b>+25% de velocidade de treino</b> em Skills e ML por <b>60 minutos</b> + <b>1x Arma de Treino Básica da sua classe</b>.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Dia 4</b></td>
		<td><b>Impulso de XP (+20%)</b></td>
		<td>Ativa <b>+20% de experiência</b> em monstros por <b>60 minutos</b> + <b>20k Gold</b> + suprimentos da classe.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Dia 5</b></td>
		<td><b>Dia do Aventureiro</b></td>
		<td>Restaura <b>+90 minutos</b> de Stamina + kit completo de poções da classe + <b>1x Golden Raid Token</b>.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Dia 6</b></td>
		<td><b>Forja &amp; Maestria (+35%)</b></td>
		<td>Ativa <b>+35% de velocidade de treino</b> por <b>90 minutos</b> + <b>1x Gold Token</b> + <b>2x Silver Tokens</b>.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Dia 7</b></td>
		<td><b>Baú Semanal</b></td>
		<td><b>+30% XP por 2h</b>, <b>+2h Stamina</b>, <b>1x Mystery Box</b>, <b>1x Golden Raid Token</b>, <b>25x Brown Mushroom</b> e <b>chance calibrada (3% a 8% conforme população online) de Equipamento Raro</b>!</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Como funciona a Sequência (Streak) e Bônus de Fidelidade</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			<ul style="margin: 6px 0 6px 18px; padding: 0;">
				<li><b>Reset diário:</b> uma nova recompensa fica disponível todos os dias às <b>00:00</b> (horário do servidor).</li>
				<li><b>Ciclo contínuo:</b> após completar o Dia 7, o ciclo reinicia no Dia 1 mantendo sua contagem total de dias consecutivos (streak).</li>
				<li><b>Bônus de 14+ dias seguidos:</b> todos os boosts temporários (XP e Treino) ganham <b>+15 minutos extras</b> de duração!</li>
				<li><b>Bônus de 30+ dias seguidos:</b> todos os boosts temporários passam a ganhar <b>+30 minutos extras</b>!</li>
				<li><b>Atenção ao prazo:</b> se você ficar um dia inteiro sem resgatar, o streak atual volta para 0 (mas seu recorde pessoal fica salvo).</li>
			</ul>
		</td>
	</tr>
</table>';
?>
