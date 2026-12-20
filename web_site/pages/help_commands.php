<?php
if(!defined('INITIALIZED'))
	exit;

if(class_exists('AdminPanel'))
	AdminPanel::ensureRoleAlignment();

$required_labels = array(
	1 => 'Player',
	2 => 'Tutor',
	3 => 'Senior Tutor',
	4 => 'Game Master',
	5 => 'Community Manager',
	6 => 'GOD',
	7 => 'GOD Owner'
);

$role_level = 1;
if($logged)
{
	$accId = (int)$account_logged->getId();
	$accRow = $SQL->query('SELECT id, name, type, page_access FROM accounts WHERE id=' . $accId . ' LIMIT 1')->fetch();
	$maxCharRow = $SQL->query('SELECT COALESCE(MAX(group_id), 1) AS max_group FROM players WHERE account_id=' . $accId . ' AND deletion=0')->fetch();
	$maxCharGroup = $maxCharRow ? max(1, min(7, (int)$maxCharRow['max_group'])) : 1;

	$role_level = $maxCharGroup;
	if($accRow)
	{
		$page_access = (int)$accRow['page_access'];
		$is_owner = class_exists('AdminPanel') && AdminPanel::isOwnerAccount($accId, (string)$accRow['name']);
		if($is_owner || $page_access >= 9999)
			$role_level = 7;
		elseif($page_access >= 100 && $role_level < 6)
			$role_level = 6;
		elseif($page_access >= 50 && $role_level < 4)
			$role_level = 4;
	}
}
$role_name = isset($required_labels[$role_level]) ? $required_labels[$role_level] : 'Player';

$templeCooldownMinutes = max(0, (int)(getenv('GAME_TEMPLE_COOLDOWN_MINUTES') ?: 10));

if(!function_exists('help_commands_to_utf8'))
{
	function help_commands_to_utf8($text)
	{
		$text = (string)$text;
		if($text === '')
			return '';
		if(function_exists('mb_check_encoding') && mb_check_encoding($text, 'UTF-8'))
			return $text;
		if(function_exists('mb_convert_encoding'))
			return mb_convert_encoding($text, 'UTF-8', 'ISO-8859-1');
		if(function_exists('utf8_encode'))
			return utf8_encode($text);
		return $text;
	}
}

if(!function_exists('help_commands_infer_from_script'))
{
	function help_commands_infer_from_script($script_path)
	{
		$info = array('required' => null, 'description' => '');
		if(!is_file($script_path) || !is_readable($script_path))
			return $info;

		$content = @file_get_contents($script_path);
		if($content === false || $content === '')
			return $info;

		if(preg_match('/^\s*--\s*@description\s+(.+)$/mi', $content, $m))
			$info['description'] = trim(help_commands_to_utf8($m[1]));

		if(strpos($content, 'StaffRoles.GOD_OWNER') !== false)
			$info['required'] = 7;
		elseif(strpos($content, 'StaffRoles.GOD') !== false || strpos($content, 'ACCOUNT_TYPE_GOD') !== false)
			$info['required'] = 6;
		elseif(strpos($content, 'StaffRoles.COMMUNITY_MANAGER') !== false)
			$info['required'] = 5;
		elseif(strpos($content, 'StaffRoles.GAMEMASTER') !== false || strpos($content, 'ACCOUNT_TYPE_GAMEMASTER') !== false)
			$info['required'] = 4;
		elseif(strpos($content, 'StaffRoles.SENIOR_TUTOR') !== false || strpos($content, 'ACCOUNT_TYPE_SENIORTUTOR') !== false)
			$info['required'] = 3;
		elseif(strpos($content, 'StaffRoles.TUTOR') !== false || strpos($content, 'ACCOUNT_TYPE_TUTOR') !== false)
			$info['required'] = 2;
		elseif(strpos($content, 'getAccess()') !== false || strpos($content, 'PlayerFlag_CanBroadcast') !== false)
			$info['required'] = 4;
		else
			$info['required'] = 1;

		return $info;
	}
}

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

$level_map = array(
	'player' => 1,
	'tutor' => 2,
	'seniortutor' => 3,
	'senior_tutor' => 3,
	'gm' => 4,
	'gamemaster' => 4,
	'cm' => 5,
	'community_manager' => 5,
	'god' => 6,
	'owner' => 7,
	'god_owner' => 7
);

$commands = array();
if($xml_path !== '' && file_exists($xml_path))
{
	$scripts_dir = dirname($xml_path) . '/scripts/';
	$dom = new DOMDocument();
	if($dom->load($xml_path))
	{
		foreach($dom->getElementsByTagName('talkaction') as $node)
		{
			$word = trim((string)$node->getAttribute('words'));
			$script = trim((string)$node->getAttribute('script'));
			if($word === '' || $script === '')
				continue;

			$script_meta = help_commands_infer_from_script($scripts_dir . $script);

			$level = $node->hasAttribute('level') ? strtolower(trim((string)$node->getAttribute('level'))) : '';
			if(isset($level_map[$level]))
				$required = $level_map[$level];
			elseif($script_meta['required'] !== null)
				$required = $script_meta['required'];
			else
				$required = 4;

			$description = $node->hasAttribute('description') ? trim((string)$node->getAttribute('description')) : '';
			if($description === '' && $script_meta['description'] !== '')
				$description = $script_meta['description'];
			if($description === '')
				$description = 'Sem descrição cadastrada (' . $script . ').';
			else
				$description = str_replace('{temple_cooldown}', (string)$templeCooldownMinutes, $description);

			$key = strtolower($word);
			if(isset($commands[$key]))
			{
				if($required < $commands[$key]['required'])
					$commands[$key]['required'] = $required;
				if($commands[$key]['description'] === '' && $description !== '')
					$commands[$key]['description'] = $description;
				continue;
			}

			$commands[$key] = array(
				'word' => $word,
				'required' => $required,
				'script' => $script,
				'description' => $description
			);
		}
	}
}

uasort($commands, function($a, $b) {
	if($a['required'] !== $b['required'])
		return ($a['required'] < $b['required']) ? -1 : 1;
	return strcasecmp($a['word'], $b['word']);
});

$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white"><b>Help - Comandos disponíveis</b></td></tr>
	<tr bgcolor="' . $config['site']['darkborder'] . '"><td>Seu cargo atual: <b>' . htmlspecialchars($role_name) . '</b>. Esta lista é gerada automaticamente a partir do <code>talkactions.xml</code> do servidor e organizada conforme a hierarquia oficial (Player &rarr; Tutor &rarr; Senior Tutor &rarr; Game Master &rarr; Community Manager &rarr; GOD &rarr; GOD Owner).</td></tr>
</table><br>';

$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white"><b>Comando</b></td><td class="white"><b>Cargo mínimo</b></td><td class="white"><b>O que faz</b></td></tr>';

$visible_count = 0;
$current_group = null;
foreach($commands as $command)
{
	if($command['required'] > $role_level)
		continue;
	$groupLabel = isset($required_labels[$command['required']]) ? $required_labels[$command['required']] : 'Player';
	if($current_group !== $command['required'])
	{
		$current_group = $command['required'];
		$main_content .= '<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td colspan="3" class="white"><b>' . htmlspecialchars($groupLabel) . '</b></td></tr>';
	}
	$visible_count++;
	$bgcolor = ($visible_count % 2 == 0) ? $config['site']['darkborder'] : $config['site']['lightborder'];
	$main_content .= '<tr bgcolor="' . $bgcolor . '">
		<td><b>' . htmlspecialchars($command['word']) . '</b></td>
		<td>' . htmlspecialchars($groupLabel) . '</td>
		<td>' . htmlspecialchars($command['description']) . '</td>
	</tr>';
}

if($visible_count === 0)
	$main_content .= '<tr bgcolor="' . $config['site']['lightborder'] . '"><td colspan="3">Nenhum comando disponível foi encontrado.</td></tr>';
$main_content .= '</table><br>
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white" colspan="3"><b>House Spells (Magias Essenciais de Casa)</b></td></tr>
	<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white" width="24%"><b>Magia / Atalho</b></td><td class="white" width="18%"><b>Uso</b></td><td class="white"><b>O que faz</b></td></tr>
	<tr bgcolor="' . $config['site']['lightborder'] . '"><td><b>aleta sio</b> / <code>!aletasio</code></td><td>Dono / Sub-dono</td><td>Abre e edita a lista de convidados com permissão para entrar na house.</td></tr>
	<tr bgcolor="' . $config['site']['darkborder'] . '"><td><b>aleta som</b> / <code>!aletasom</code></td><td>Dono</td><td>Abre e edita a lista de sub-donos da house.</td></tr>
	<tr bgcolor="' . $config['site']['lightborder'] . '"><td><b>aleta grav</b> / <code>!aletagrav</code></td><td>Olhando p/ porta</td><td>Edita a lista de quem pode abrir a porta imediatamente à sua frente.</td></tr>
	<tr bgcolor="' . $config['site']['darkborder'] . '"><td><b>alana sio [nome]</b> / <code>!alanasio</code></td><td>Convidado / Dono</td><td>Expulsa o jogador informado da house (aceita nomes compostos sem aspas) ou teleporta você para fora se usado sem nome.</td></tr>
</table>';
?>
