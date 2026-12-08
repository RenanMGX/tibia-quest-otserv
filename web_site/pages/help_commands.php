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

		if(strpos($content, 'ACCOUNT_TYPE_GOD') !== false)
			$info['required'] = 5;
		elseif(strpos($content, 'ACCOUNT_TYPE_GAMEMASTER') !== false)
			$info['required'] = 4;
		elseif(strpos($content, 'ACCOUNT_TYPE_SENIORTUTOR') !== false || strpos($content, 'ACCOUNT_TYPE_TUTOR') !== false)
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
			if($level === 'player')
				$required = 1;
			elseif($level === 'tutor')
				$required = 2;
			elseif($level === 'gm')
				$required = 4;
			elseif($level === 'god')
				$required = 5;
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

$required_labels = array(1 => 'Jogador', 2 => 'Tutor', 4 => 'Gamemaster', 5 => 'Administrador');
uasort($commands, function($a, $b) {
	if($a['required'] !== $b['required'])
		return ($a['required'] < $b['required']) ? -1 : 1;
	return strcasecmp($a['word'], $b['word']);
});

$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white"><b>Help - Comandos disponíveis</b></td></tr>
	<tr bgcolor="' . $config['site']['darkborder'] . '"><td>Seu cargo atual: <b>' . htmlspecialchars($role_name) . '</b>. Esta lista é gerada automaticamente a partir do talkactions.xml do servidor e organizada por cargo (de Jogador até Administrador).</td></tr>
</table><br>';

$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white"><b>Comando</b></td><td class="white"><b>Para qual cargo</b></td><td class="white"><b>O que faz</b></td></tr>';

$visible_count = 0;
$current_group = null;
foreach($commands as $command)
{
	if($command['required'] > $role_level)
		continue;
	if($current_group !== $command['required'])
	{
		$current_group = $command['required'];
		$main_content .= '<tr bgcolor="' . $config['site']['vdarkborder'] . '"><td colspan="3" class="white"><b>' . htmlspecialchars($required_labels[$current_group]) . '</b></td></tr>';
	}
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
