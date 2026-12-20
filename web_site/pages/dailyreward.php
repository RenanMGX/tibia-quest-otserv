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
			O sistema de <b>Recompensa Diária (Daily Reward)</b> premia sua presença no servidor com benefícios progressivos de <b>7 dias</b> — incluindo suprimentos para sua vocação, recarga de Stamina, bônus temporário de treino (Skills/ML) e XP Boost temporário.<br><br>
			É totalmente gratuito e igual para contas Free e Premium, incentivando logins recorrentes sem desbalancear o jogo.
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
		<td><b>Kit de Suprimentos</b></td>
		<td>Poções adaptadas à sua vocação e nível (Health/Mana/Strong Potions ou SDs para mages).</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Dia 2</b></td>
		<td><b>Recarga de Stamina (+1h)</b></td>
		<td>Restaura <b>+60 minutos</b> de Stamina (até o limite de 42h) + <b>15x Brown Mushroom</b>.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Dia 3</b></td>
		<td><b>Bônus de Treino (+25%)</b></td>
		<td>Ativa <b>+25% de velocidade de treino</b> em Skills e Magic Level por <b>60 minutos</b>.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Dia 4</b></td>
		<td><b>XP Boost (+20%)</b></td>
		<td>Ativa <b>+20% de experiência</b> em monstros por <b>60 minutos</b>.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Dia 5</b></td>
		<td><b>Stamina (+2h) + Suprimentos</b></td>
		<td>Restaura <b>+120 minutos</b> de Stamina + kit de poções da sua vocação.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Dia 6</b></td>
		<td><b>Treino Avançado (+35%)</b></td>
		<td>Ativa <b>+35% de velocidade de treino</b> em Skills e Magic Level por <b>120 minutos</b>.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Dia 7</b></td>
		<td><b>Grande Prêmio Semanal</b></td>
		<td>Ativa <b>+30% de XP</b> por <b>120 minutos</b>, restaura <b>+120 minutos</b> de Stamina e entrega <b>50x Brown Mushroom</b>.</td>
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
				<li><b>Bônus de 30+ dias seguidos:</b> todos os boosts temporários ganham <b>+30 minutos extras</b> de duração!</li>
				<li><b>Perda da sequência:</b> se passar um dia inteiro sem resgatar, sua sequência volta para o Dia 1 no próximo resgate (mas seu recorde continua salvo).</li>
			</ul>
		</td>
	</tr>
</table>
';
?>
