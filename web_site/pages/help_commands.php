<?php
if(!defined('INITIALIZED'))
	exit;

$role_level = 1;
$role_name = 'Jogador';
if($logged)
{
	$role = $SQL->query('SELECT type, page_access FROM accounts WHERE id=' . (int)$account_logged->getId() . ' LIMIT 1')->fetch();
	if($role)
	{
		$type = (int)$role['type'];
		$page_access = (int)$role['page_access'];
		if($page_access >= 9999 || $type >= 5)
		{
			$role_level = 5;
			$role_name = 'Administrador Dono';
		}
		elseif($type >= 4 || $page_access >= 100)
		{
			$role_level = 4;
			$role_name = 'Staff / Gamemaster';
		}
		elseif($type === 2)
		{
			$role_level = 2;
			$role_name = 'Tutor';
		}
	}
}

$templeCooldownMinutes = max(0, (int)(getenv('GAME_TEMPLE_COOLDOWN_MINUTES') ?: 10));

$descriptions = array(
	'/hidewebsite' => 'Oculta ou mostra a conta apenas na página pública da equipe. Não afeta a invisibilidade dentro do jogo.',
	'/ghost' => 'Ativa ou desativa o modo invisível dentro do jogo.',
	'/ghost1' => 'Ativa ou desativa o modo invisível avançado dentro do jogo.',
	'/mute' => 'Silencia um jogador no canal Help por uso inadequado.',
	'/unmute' => 'Remove o silêncio de um jogador no canal Help.',
	'/mute2' => 'Silencia um jogador usando o sistema alternativo de mute.',
	'/unmute2' => 'Remove o silêncio usando o sistema alternativo.',
	'/addtutor' => 'Promove um jogador normal ao cargo Tutor.',
	'/removetutor' => 'Remove o cargo Tutor de uma conta.',
	'/ban' => 'Aplica um banimento em uma conta ou personagem.',
	'/ipban' => 'Banimento por endereco IP.',
	'/unban' => 'Remove um banimento existente.',
	'/kick' => 'Expulsa um personagem conectado.',
	'/goto' => 'Teleporta ate um personagem.',
	'/c' => 'Teleporta um personagem até sua posição.',
	'/gotopos' => 'Teleporta para uma coordenada.',
	'/up' => 'Sobe um andar.',
	'/down' => 'Desce um andar.',
	'/t' => 'Teleporta para a posição inicial.',
	'/town' => 'Teleporta um personagem para uma cidade.',
	'/a' => 'Teleporta vários tiles em uma direção.',
	'/pos' => 'Mostra sua posição atual.',
	'/info' => 'Mostra informações administrativas de um personagem.',
	'/B' => 'Envia uma mensagem global.',
	'/looktype' => 'Altera temporariamente o looktype.',
	'/i' => 'Cria um item.',
	'/m' => 'Cria um monstro.',
	'/s' => 'Cria um NPC.',
	'/summon' => 'Invoca uma criatura.',
	'/clean' => 'Remove criaturas não naturais da área.',
	'/save' => 'Força o salvamento do servidor.',
	'/closeserver' => 'Fecha o servidor para novas conexões.',
	'/openserver' => 'Reabre o servidor.',
	'/owner' => 'Define o dono de uma house.',
	'/mccheck' => 'Verifica contas com múltiplos clientes.',
	'/chameleon' => 'Altera temporariamente a aparência para a de outra criatura.',
	'/addskill' => 'Adiciona skill a um personagem.',
	'/r' => 'Remove o objeto ou a criatura indicada.',
	'/addach' => 'Adiciona uma conquista.',
	'/removeach' => 'Remove uma conquista.',
	'/citywar' => 'Gerencia um City War.',
	'!buyhouse' => 'Compra uma house disponível.',
	'!leavehouse' => 'Sai da house atual.',
	'!uptime' => 'Mostra há quanto tempo o servidor está online.',
	'!spectators' => 'Mostra espectadores de uma transmissão.',
	'!cast' => 'Inicia uma transmissão.',
	'!stopcast' => 'Para uma transmissão.',
	'!outfit' => 'Gerencia outfit de guilda.',
	'!frags' => 'Mostra frags do personagem.',
	'!kills' => 'Mostra kills do personagem.',
	'!online' => 'Lista jogadores online.',
	'!guildpoints' => 'Mostra ou altera pontos de guilda conforme permissão.',
	'!serverinfo' => 'Mostra informações do servidor.',
	'!aol' => 'Compra ou verifica o Amuleto da Perda conforme as regras.',
	'!bless' => 'Consulta ou adiciona bênçãos conforme as regras.',
	'!exp' => 'Mostra experiência ou informações relacionadas.',
	'!points' => 'Abre o painel Character Mastery para distribuir pontos de maestria ganhos ao subir de nível (Vida, Mana, Cap, ML e Skills).',
	'!temple' => 'Teleporta o personagem ao templo da sua cidade uma vez a cada ' . $templeCooldownMinutes . ' minuto(s). Não pode ser usado em combate ou com caveira vermelha/preta.',
	'!autoloot' => 'Configura o sistema de AutoLoot (on/off, add, remove, list, clear, gold e msg). Veja o guia completo na página AutoLoot.',
	'!daily' => 'Abre a janela de Recompensa Diária / Streak (ou use !daily claim, !daily status e !daily list).',
	'!task' => 'Abre a janela do Task System com contador na tela (ou use !task status, !task claim, !task boss e !task cancel).',
	'!lfg' => 'Abre o painel do Party Finder / LFG para anunciar ou encontrar grupos por vocação, nível e Shared XP.',
	'!party' => 'Atalho para o painel do Party Finder / LFG (!lfg).',
	'!forge' => 'Abre o sistema de Forge / Tier (+1 a +5) para aprimorar ou fundir equipamentos com bônus de Fatal e Esquiva.',
	'!eventshop' => 'Abre o Event Shop para trocar Golden Raid Tokens ganhos nos eventos por recompensas exclusivas.'
);

$god_scripts = array('add_skill.lua','removething.lua','chameleon.lua','clean.lua','closeserver.lua','save.lua','create_item.lua','ghost.lua','hide.lua','mccheck.lua','openserver.lua','owner.lua','place_monster.lua','place_npc.lua','place_summon.lua','portal.lua','achievements.lua','add_skill.lua');
$gm_scripts = array('ban.lua','ipban.lua','unban.lua','up.lua','down.lua','teleport_creature_here.lua','teleport_to_creature.lua','teleport_to_pos.lua','teleport_home.lua','teleport_to_town.lua','teleport_ntiles.lua','position.lua','info.lua','kick.lua','broadcast.lua','looktype.lua','ghost1.lua','mute.lua','mute2.lua','hidewebsite.lua','add_tutor.lua','remove_tutor.lua','wardarashia.lua','waredron.lua','warlb.lua');
$tutor_scripts = array('mute.lua','mute2.lua');
$player_scripts = array('buyhouse.lua','leavehouse.lua','uptime.lua','spectators.lua','start_cast.lua','stop_cast.lua','guild_outfit.lua','kills.lua','online.lua','guildpoints.lua','serverinfo.lua','aol.lua','bless.lua','exp.lua','sp.lua','temple.lua','autoloot.lua','dailyreward.lua','tasksystem.lua','partyfinder.lua','forge.lua','eventshop.lua');

$xml_paths = array(
	'/opt/otserver/data/talkactions/talkactions.xml',
	__DIR__ . '/../../server/data/talkactions/talkactions.xml',
	'server/data/talkactions/talkactions.xml'
);
$xml_path = '';
foreach($xml_paths as $candidate)
{
	if(file_exists($candidate))
	{
		$xml_path = $candidate;
		break;
	}
}

$commands = array();
if(file_exists($xml_path))
{
	$dom = new DOMDocument();
	if($dom->load($xml_path))
	{
		foreach($dom->getElementsByTagName('talkaction') as $node)
		{
			$word = trim((string)$node->getAttribute('words'));
			$script = trim((string)$node->getAttribute('script'));
			if($word === '' || $script === '')
				continue;

			$level = $node->hasAttribute('level') ? strtolower((string)$node->getAttribute('level')) : '';
			if($level === 'player') $required = 1;
			elseif($level === 'tutor') $required = 2;
			elseif($level === 'gm') $required = 4;
			elseif($level === 'god') $required = 5;
			elseif(in_array($script, $god_scripts, true)) $required = 5;
			elseif(in_array($script, $tutor_scripts, true)) $required = 2;
			elseif(in_array($script, $gm_scripts, true)) $required = 4;
			elseif(in_array($script, $player_scripts, true)) $required = 1;
			else $required = 4;

			if($node->hasAttribute('level') && strtolower((string)$node->getAttribute('level')) === 'gm')
				$required = 4;
			if($node->hasAttribute('level') && strtolower((string)$node->getAttribute('level')) === 'god')
				$required = 5;

			$key = strtolower($word);
			if(isset($commands[$key]))
				continue;
			$commands[$key] = array(
				'word' => $word,
				'required' => $required,
				'script' => $script,
				'description' => isset($descriptions[$word]) ? $descriptions[$word] : 'Comando administrativo disponível no servidor: ' . $script
			);
		}
	}
}

$required_labels = array(1 => 'Jogador', 2 => 'Tutor', 4 => 'Gamemaster', 5 => 'Administrador');
ksort($commands);

$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white"><b>Help - Comandos disponíveis</b></td></tr>
	<tr bgcolor="' . $config['site']['darkborder'] . '"><td>Seu cargo atual: <b>' . htmlspecialchars($role_name) . '</b>. Esta lista é gerada a partir do talkactions.xml do servidor.</td></tr>
</table><br>';

$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white"><b>Comando</b></td><td class="white"><b>Para qual cargo</b></td><td class="white"><b>O que faz</b></td></tr>';

$visible_count = 0;
foreach($commands as $command)
{
	if($command['required'] > $role_level)
		continue;
	$visible_count++;
	$bgcolor = ($visible_count % 2 == 0) ? $config['site']['darkborder'] : $config['site']['lightborder'];
	$main_content .= '<tr bgcolor="' . $bgcolor . '">
		<td><b>' . htmlspecialchars($command['word']) . '</b></td>
		<td>' . htmlspecialchars($required_labels[$command['required']]) . '</td>
		<td>' . htmlspecialchars($command['description']) . '</td>
	</tr>';
}

if($visible_count === 0)
	$main_content .= '<tr bgcolor="' . $config['site']['lightborder'] . '"><td colspan="3">Nenhum comando disponível foi encontrado.</td></tr>';
$main_content .= '</table>';
?>
