<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$tasks = array(
	// Tier 1: Iniciante (Lv 8 - 49)
	array('Tier 1: Iniciante', 'Crocodiles', '8+', '150', 'Dinâmico (Stage)', '3.500 gp', '2 pts', 'The Snapper'),
	array('Tier 1: Iniciante', 'Tarantulas', '8+', '150', 'Dinâmico (Stage)', '4.500 gp', '2 pts', 'Hide'),
	array('Tier 1: Iniciante', 'Minotaurs (todos)', '8+', '200', 'Dinâmico (Stage)', '5.500 gp', '3 pts', 'The Horned Fox'),
	array('Tier 1: Iniciante', 'Carniphilas', '20+', '150', 'Dinâmico (Stage)', '6.500 gp', '3 pts', 'Deathbine'),
	array('Tier 1: Iniciante', 'Mammoths', '20+', '150', 'Dinâmico (Stage)', '6.500 gp', '3 pts', 'The Bloodtusk'),
	array('Tier 1: Iniciante', 'Apes & Merlkins', '25+', '200', 'Dinâmico (Stage)', '8.000 gp', '3 pts', 'Hairman the Huge'),
	array('Tier 1: Iniciante', 'Pirates', '35+', '220', 'Dinâmico (Stage)', '9.500 gp', '4 pts', 'Brutus Bloodbeard'),

	// Tier 2: Intermediário (Lv 50 - 119)
	array('Tier 2: Intermediário', 'Ancient Scarabs', '50+', '200', 'Dinâmico (Stage)', '14.000 gp', '4 pts', 'Fleshcrawler'),
	array('Tier 2: Intermediário', 'Bonebeasts', '50+', '200', 'Dinâmico (Stage)', '12.000 gp', '4 pts', 'Ribstride'),
	array('Tier 2: Intermediário', 'Mutated Rats', '50+', '200', 'Dinâmico (Stage)', '13.500 gp', '4 pts', 'Esmeralda'),
	array('Tier 2: Intermediário', 'Ice Golems', '50+', '200', 'Dinâmico (Stage)', '12.000 gp', '4 pts', 'Shardhead'),
	array('Tier 2: Intermediário', 'Crystal Spiders', '55+', '220', 'Dinâmico (Stage)', '15.000 gp', '5 pts', 'The Bloodweb'),
	array('Tier 2: Intermediário', 'Necromancers & Priestesses', '60+', '250', 'Dinâmico (Stage)', '18.000 gp', '5 pts', 'Necropharus'),
	array('Tier 2: Intermediário', 'Giant Spiders', '80+', '280', 'Dinâmico (Stage)', '25.000 gp', '6 pts', 'The Old Widow'),
	array('Tier 2: Intermediário', 'Dragons & Dragon Lords', '80+', '300', 'Dinâmico (Stage)', '30.000 gp', '6 pts', 'Demodras'),
	array('Tier 2: Intermediário', 'Wyrms & Elder Wyrms', '95+', '280', 'Dinâmico (Stage)', '34.000 gp', '7 pts', 'Tyrn'),

	// Tier 3: Avançado (Lv 120 - 219)
	array('Tier 3: Avançado', 'Sea Serpents', '120+', '320', 'Dinâmico (Stage)', '45.000 gp', '8 pts', 'Leviathan'),
	array('Tier 3: Avançado', 'Hydras', '130+', '300', 'Dinâmico (Stage)', '48.000 gp', '8 pts', 'The Many'),
	array('Tier 3: Avançado', 'Serpent Spawns & Medusas', '150+', '320', 'Dinâmico (Stage)', '55.000 gp', '9 pts', 'The Noxious Spawn'),
	array('Tier 3: Avançado', 'Frost Dragons', '150+', '300', 'Dinâmico (Stage)', '52.000 gp', '9 pts', 'Gelidrazah'),
	array('Tier 3: Avançado', 'Hellspawns & Plaguesmiths', '160+', '320', 'Dinâmico (Stage)', '58.000 gp', '9 pts', 'Flameborn'),
	array('Tier 3: Avançado', 'Behemoths', '170+', '300', 'Dinâmico (Stage)', '60.000 gp', '10 pts', 'Stonecracker'),
	array('Tier 3: Avançado', 'Lizard Chosen & Zaoguns', '180+', '350', 'Dinâmico (Stage)', '62.000 gp', '10 pts', 'Fazzrah'),

	// Tier 4: Elite (Lv 200 - 299)
	array('Tier 4: Elite', 'Hellhounds', '200+', '260', 'Dinâmico (Stage)', '65.000 gp', '11 pts', 'Kerberos'),
	array('Tier 4: Elite', 'Ghastly Dragons', '200+', '300', 'Dinâmico (Stage)', '70.000 gp', '11 pts', 'Ethershreck'),
	array('Tier 4: Elite', 'Draken Warmasters & Elite', '220+', '350', 'Dinâmico (Stage)', '78.000 gp', '12 pts', 'Paiz the Pauperizer'),
	array('Tier 4: Elite', 'Grim Reapers', '240+', '350', 'Dinâmico (Stage)', '82.000 gp', '12 pts', 'Tormentor'),
	array('Tier 4: Elite', 'Demons', '250+', '350', 'Dinâmico (Stage)', '90.000 gp', '13 pts', 'Ungreez'),
	array('Tier 4: Elite', 'Glooth Bandits & Brigands', '260+', '400', 'Dinâmico (Stage)', '95.000 gp', '13 pts', 'Tanjis'),

	// Tier 5: End-Game (Lv 300 - 400+)
	array('Tier 5: End-Game', 'Asuras (Palácio)', '300+', '400', 'Dinâmico (Stage)', '110.000 gp', '15 pts', 'Furyosa'),
	array('Tier 5: End-Game', 'Roshamuul (Frazzle & Silencer)', '320+', '400', 'Dinâmico (Stage)', '120.000 gp', '16 pts', 'Horadron'),
	array('Tier 5: End-Game', 'Roshamuul Profundo', '340+', '380', 'Dinâmico (Stage)', '130.000 gp', '17 pts', 'Terofar'),
	array('Tier 5: End-Game', 'Otherworld (Vexclaw & Grime)', '360+', '400', 'Dinâmico (Stage)', '145.000 gp', '18 pts', 'The Pale Count'),
	array('Tier 5: End-Game', 'Undead Dragons & Torturers', '380+', '350', 'Dinâmico (Stage)', '150.000 gp', '18 pts', 'Zanakeph')
);

$main_content .= '
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Task System &amp; Contratos Dinâmicos (Lv 8 ao 400+)</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			O <b>Task System</b> conta com <b>34 missões de caça</b> divididas em 5 faixas de progressão até o <b>Nível 400+</b>, permitindo até <b>3 missões simultâneas</b> via <b>!task</b> em uma interface moderna (compatível com bot ativo sem interromper suas ações).<br><br>
			Todas as recompensas de experiência são <b>100% dinâmicas</b>, calculadas automaticamente conforme o <b>stage/expRate atual do servidor</b> para o seu nível, com bônus de <b>1ª conclusão (+25% gold e +1 Task Point extra)</b>.<br><br>
			Quer mais variedade ainda até o Nível 400+? Confira também a página de <a href="?subtopic=contracts"><b>Contratos Dinâmicos &amp; Expedição Semanal (!contratos)</b></a>!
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
		<td>Abre a interface moderna (bot-safe) do Task System com filtros por Tier, progresso em tempo real, resgate e bosses.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!task status</b> <small>(ou <code>lista</code>)</small></td>
		<td>Mostra no chat seu Rank, Task Points, Boss Points e o andamento detalhado das tasks ativas.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!task claim</b> <small>(ou <code>resgatar</code>)</small></td>
		<td>Resgata imediatamente a recompensa de todas as suas tasks já concluídas.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!task boss &lt;nome&gt;</b></td>
		<td>Gasta <b>1 Boss Point</b> para invocar o boss de uma task já concluída (fora de Protection Zone).</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!task cancel &lt;nome&gt;</b></td>
		<td>Cancela uma task ativa para liberar espaço para outra.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!contratos</b></td>
		<td>Abre os <a href="?subtopic=contracts"><b>Contratos Diários &amp; Expedição Semanal</b></a> com XP dinâmico, gold, stamina e Golden Token.</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Faixa (Tier)</b></td>
		<td class="white"><b>Task (34 opções)</b></td>
		<td class="white" align="center"><b>Nível</b></td>
		<td class="white" align="center"><b>Kills</b></td>
		<td class="white" align="center"><b>EXP</b></td>
		<td class="white" align="center"><b>Gold Base</b></td>
		<td class="white" align="center"><b>Task Pts</b></td>
		<td class="white"><b>Boss (+1 Boss Pt)</b></td>
	</tr>';

foreach($tasks as $idx => $t)
{
	$bg = ($idx % 2 === 0) ? $light : $dark;
	$main_content .= '
	<tr bgcolor="' . $bg . '">
		<td>' . htmlspecialchars($t[0]) . '</td>
		<td><b>' . htmlspecialchars($t[1]) . '</b></td>
		<td align="center">' . htmlspecialchars($t[2]) . '</td>
		<td align="center">' . htmlspecialchars($t[3]) . '</td>
		<td align="center">' . htmlspecialchars($t[4]) . '</td>
		<td align="center">' . htmlspecialchars($t[5]) . '</td>
		<td align="center">' . htmlspecialchars($t[6]) . '</td>
		<td><b>' . htmlspecialchars($t[7]) . '</b></td>
	</tr>';
}

$main_content .= '
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Ranks, Recompensas Dinâmicas e Bosses</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			<ul style="margin: 6px 0 6px 18px; padding: 0;">
				<li><b>Ranks de Caçador:</b> Iniciante (0 pts) &rarr; Batedor (10 pts) &rarr; Caçador (25 pts) &rarr; Veterano (50 pts) &rarr; Mestre Caçador (90 pts) &rarr; Lenda da Caça (150 pts) &rarr; Grão-Mestre (240 pts).</li>
				<li><b>Escala Dinâmica por Stage:</b> cada recompensa usa a fórmula dinâmica do servidor baseada na XP média da criatura e no multiplicador do seu level, evitando rush abusivo e mantendo valor em qualquer taxa de XP.</li>
				<li><b>Bônus de 1ª Conclusão:</b> concluir uma task pela primeira vez garante <b>+25% de Gold</b> e <b>+1 Task Point extra</b> para estimular explorar diferentes hunts.</li>
				<li><b>Proteção Anti-Exploit:</b> summons e Training Monks não contam abates; em Party, apenas membros a até 14 sqm no mesmo andar recebem progresso.</li>
				<li><b>Como enfrentar o boss:</b> após concluir a task ao menos uma vez, saia de uma Protection Zone, abra <b>!task</b> na aba <b>Bosses</b> e invoque o boss desejado (custo: <b>1 Boss Point</b>, cooldown de 60s).</li>
			</ul>
		</td>
	</tr>
</table>
';
?>
