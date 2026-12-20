<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$brackets = array(
	array('Nível 8 - 49',   'Rotworms & Carrion, Larvas & Scarabs, Cyclops de Thais/Mist, Mutated Humans, Amazons & Valkyries', '75 - 90 kills',  '2.500 - 4.200 gp'),
	array('Nível 50 - 99',  'Bog Raiders, Mutated Tigers, Killer Caimans, Edron Heroes & Squires, Worker Golems, Feyrist Dark Fauns', '65 - 75 kills', '8.000 - 10.500 gp'),
	array('Nível 100 - 179','Vengoth/Vile Knights, Feyrist Enfraquecidos, Quaras Submersos, Nightmares, Insectoids & Hive, Licantropos (Were)', '75 - 95 kills', '14.000 - 17.000 gp'),
	array('Nível 180 - 259','Oramond Minotaurs, War Golems, Deeplings Profundos, Colmeia Elite (Hive), Lizards & Drakens', '85 - 100 kills', '20.500 - 23.000 gp'),
	array('Nível 260 - 339','Otherworld Rupturas, Destroyers & Torturers, Glooth Fábrica, Cemitério Perdido, Furies & Defilers', '85 - 110 kills', '27.000 - 29.000 gp'),
	array('Nível 340 - 400+','Palácio das Asuras, Ponte de Roshamuul, Vales de Roshamuul, Abismo Ferumbras, Dragões & Juggernauts', '85 - 110 kills', '34.000 - 38.000 gp')
);

$main_content .= '
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Contratos Dinâmicos &amp; Expedição Semanal (!contratos) — Progressão até o Nível 400+</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			Os <b>Contratos Dinâmicos (!contratos)</b> oferecem uma alternativa mais leve, ativa e variada para evoluir até o <b>Nível 400+</b> explorando biomas diferentes — mantendo 100% intacta a caça tradicional e o uso normal do bot.<br><br>
			A interface moderna abre em modo <b>bot-safe</b> (sem interferir nos cliques do jogo) com abas para seus <b>3 Contratos Diários</b>, a <b>Expedição Semanal de Biomas</b> e todas as regras de balanceamento.
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="30%"><b>Comando</b></td>
		<td class="white"><b>O que faz</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!contratos</b> <small>(ou <code>!contrato</code> / <code>!expedicao</code>)</small></td>
		<td>Abre a interface moderna (bot-safe) de Contratos Diários &amp; Expedição Semanal.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!contratos status</b></td>
		<td>Exibe no chat o andamento dos 3 contratos de hoje, dos 4 biomas da semana e a XP dinâmica estimada.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!contratos claim</b> <small>(ou <code>resgatar</code>)</small></td>
		<td>Resgata imediatamente todos os contratos diários ou a Expedição Semanal já concluídos.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!contratos reroll &lt;1-3&gt;</b> <small>(ou <code>trocar</code>)</small></td>
		<td>Usa seu <b>1 reroll gratuito por dia</b> para sortear outro bioma no slot escolhido (antes de resgatar).</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Veja também:</b> <a href="?subtopic=tasks"><b>!task</b></a> &amp; <a href="?subtopic=eventshop"><b>!eventshop</b></a></td>
		<td>Combine contratos com as <b>34 Tasks de Caça</b> e troque o <b>Golden Raid Token</b> semanal por prêmios!</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="26%"><b>Modalidade</b></td>
		<td class="white" width="24%"><b>Frequência &amp; Meta</b></td>
		<td class="white" width="28%"><b>Recompensas</b></td>
		<td class="white"><b>Trava Anti-Rush</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Contratos Diários</b></td>
		<td>3 slots aleatórios da sua faixa/dia<br>(1 reroll gratuito/dia)</td>
		<td><b>XP Dinâmico</b> pelo Stage + Gold no banco + <b>+15 min Stamina</b> por contrato</td>
		<td>Máx. <b>22% de 1 level</b> por contrato resgatado</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Expedição Semanal de Biomas</b></td>
		<td>4 biomas distintos na semana<br>(~65% dos abates por bioma)</td>
		<td><b>XP Dinâmico</b> acumulado + Gold no banco + <b>+45 min Stamina</b> + <b>1x Golden Raid Token</b></td>
		<td>Máx. <b>65% de 1 level</b> no total e máx. <b>1 Golden Token/semana por conta</b></td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="4"><b>Biomas Disponíveis por Faixa de Nível (32 Conjuntos)</b></td>
	</tr>
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="16%"><b>Faixa</b></td>
		<td class="white"><b>Biomas / Criaturas</b></td>
		<td class="white" width="14%" align="center"><b>Meta Diária</b></td>
		<td class="white" width="18%" align="center"><b>Gold Base</b></td>
	</tr>';

foreach($brackets as $idx => $b)
{
	$bg = ($idx % 2 === 0) ? $light : $dark;
	$main_content .= '
	<tr bgcolor="' . $bg . '">
		<td><b>' . htmlspecialchars($b[0]) . '</b></td>
		<td>' . htmlspecialchars($b[1]) . '</td>
		<td align="center">' . htmlspecialchars($b[2]) . '</td>
		<td align="center">' . htmlspecialchars($b[3]) . '</td>
	</tr>';
}

$main_content .= '
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Fórmula Dinâmica de XP &amp; Proteções Anti-Exploit</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			<ul style="margin: 6px 0 6px 18px; padding: 0;">
				<li><b>100% Adaptado ao Stage/ExpRate:</b> nenhuma recompensa usa XP fixo; o servidor consulta dinamicamente o multiplicador ativo do seu level (<a href="?subtopic=experiencetable">Experience Table</a>) e aplica sobre a XP média dos monstros do bioma. Se o administrador ajustar os stages no servidor, os contratos acompanham automaticamente.</li>
				<li><b>Limite Anti-Rush:</b> contratos complementam a caça com diversão e variedade — nunca substituem nem superam a velocidade da hunt normal.</li>
				<li><b>Proteção de Grupo, Summons &amp; Multi-Account:</b> summons e Training Monks não contam; em Party, apenas membros dentro de <b>14 sqm</b> no mesmo andar recebem o crédito; e o <b>Golden Raid Token</b> da Expedição Semanal é limitado no banco de dados a <b>1 resgate por semana por conta</b>.</li>
			</ul>
		</td>
	</tr>
</table>
';
?>
