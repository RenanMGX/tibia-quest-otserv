<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$raidsXmlPaths = array(
	'/opt/otserver/data/raids/raids.xml',
	__DIR__ . '/../../server/data/raids/raids.xml',
	'server/data/raids/raids.xml'
);
$raidsXmlPath = '';
foreach($raidsXmlPaths as $candidate)
{
	if(file_exists($candidate))
	{
		$raidsXmlPath = $candidate;
		break;
	}
}

$mountRaids = array();
$bossRaids = array();
$regularRaids = array();

$raidNotes = array(
	'Draptor' => 'Zao (Dragonblaze Mountains) — Montaria Draptor',
	'Midnight Panther' => 'Tiquanda / Port Hope — Montaria Midnight Panther',
	'Undead Cavebear' => 'Lich Hell (Drefia) — Montaria Undead Cavebear',
	'Titanica' => 'Calassa — Montaria Crustacea Gigantica',
	'MantaRay' => 'Calassa — Montaria Manta Ray',
	'Orc SamBPs' => 'Orc Fortress / Thais — Chance de Old and Used Backpack (Sam)',
	'Orc SamBP' => 'Orc Fortress / Thais — Chance de Old and Used Backpack (Sam)',
	'Mad Mage' => 'Edron (Mad Mage Tower) — Reward Chest',
	'Ferumbras' => 'Ferumbras Citadel — Reward Chest',
	'Morgaroth' => 'Goroma Volcano — Reward Chest',
	'Ghazbaran' => 'Formorgar Mines (Svargrond) — Reward Chest',
	'Orshabaal' => 'Edron (Cyclopolis / Demon) — Boss Clássico',
	'Gaz' => 'Roshamuul Prison — Gaz\'haragoth (Reward Chest)',
	'Omrafir' => 'Roshamuul Prison — Reward Chest',
	'Maw' => 'Roshamuul Coast — Mawhawk (Reward Chest)',
	'Roshamuul' => 'Roshamuul Coast — Frazzlemaws, Guzzlemaws, Silencers e Sight of Surrender',
	'Demodras' => 'Dragon Lair — Boss de Dragon Claw',
	'Horned Fox' => 'Mintwallin / Kazordoon — Boss de Nose Ring',
	'Necropharus' => 'Drefia / Necromancer — Boss de Soul Stone',
	'The Old Widow' => 'Plains of Havoc (PoH) — Boss de Sweet Smelling Bait',
	'Zulazza the Corruptor' => 'Zzaion (Zao) — Reward Chest',
	'The Pale Count' => 'Drefia (Vampire) — Reward Chest',
	'Furyosa' => 'Fury Gate — Reward Chest',
	'Zushuka' => 'Ice Witch Temple (Svargrond) — Reward Chest',
	'The Welter' => 'Tiquanda — Reward Chest',
	'Tyrn' => 'Darashia / Liberty Bay — Reward Chest',
	'Hirintror' => 'Formorgar Glacier — Reward Chest',
	'Ocyakao' => 'Nibelor — Reward Chest',
	'Chayenne' => 'Chayenne Realm — Reward Chest',
	'Feroxa' => 'Grimvale — Boss Especial',
	'Professor' => 'Oramond — Professor Maxxen',
	'Weakened Shlorg' => 'Drefia — Reward Chest',
	'White Pale' => 'Edron / Darashia / Liberty Bay — Reward Chest',
	'Gnarlhounds' => 'Zao Steppe — Invasão de Gnarlhounds',
	'Pirates' => 'Liberty Bay — Invasão de Piratas + 4 Bosses Piratas',
	'PiratesDarashia' => 'Norte de Darashia — Invasão de Piratas',
	'Insetos' => 'Oeste de Rookgaard/Main — Ancient Scarabs, Terramites, Ladybugs e Fleshcrawler',
	'Yeti' => 'Folda — Spawn raro de Yeti'
);

$formatInterval = function($minutes) {
	$minutes = (int)$minutes;
	if($minutes >= 1440)
	{
		$hours = round($minutes / 60, 1);
		return 'A cada ~' . $hours . 'h (' . $minutes . ' min)';
	}
	if($minutes >= 60)
	{
		$h = floor($minutes / 60);
		$m = $minutes % 60;
		return 'A cada ~' . $h . 'h' . ($m > 0 ? ' ' . $m . 'min' : '');
	}
	return 'A cada ~' . $minutes . ' min';
};

if($raidsXmlPath !== '')
{
	$dom = new DOMDocument();
	if(@$dom->load($raidsXmlPath))
	{
		foreach($dom->getElementsByTagName('raid') as $node)
		{
			$rName = trim((string)$node->getAttribute('name'));
			$rFile = trim((string)$node->getAttribute('file'));
			$rInterval = (int)$node->getAttribute('interval2');
			if($rName === '' || $rFile === '')
				continue;

			$entry = array(
				'name' => $rName,
				'file' => $rFile,
				'interval' => $rInterval,
				'note' => isset($raidNotes[$rName]) ? $raidNotes[$rName] : ''
			);

			$lowerFile = strtolower($rFile);
			if(strpos($lowerFile, 'special/') === 0)
				$mountRaids[] = $entry;
			elseif(strpos($lowerFile, 'bosses/') === 0)
				$bossRaids[] = $entry;
			else
				$regularRaids[] = $entry;
		}
	}
}

$totalRaids = count($mountRaids) + count($bossRaids) + count($regularRaids);

$main_content .= '
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Raids &amp; Invasões do Servidor (' . $totalRaids . ' raids ativas)</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			As <b>Raids</b> acontecem automaticamente em horários variados ao longo do dia, com avisos globais no jogo antes de cada invasão.<br><br>
			Em bosses especiais (como Ferumbras, Morgaroth, Ghazbaran, Orshabaal, Gaz\'haragoth, Omrafir e outros), o sistema de <b>Reward Chest</b> garante loot individual para todos os participantes!
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="3"><b>Raids Especiais &amp; Montarias Raras</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td width="110" align="center"><img src="/images/originals/Draptor.gif" alt="Draptor"></td>
		<td width="24%"><b>Draptor</b></td>
		<td>Invade as montanhas de Zao junto com Dragons. Aproveite para domar sua montaria!</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td align="center"><img src="/images/originals/Midnight_Panther.gif" alt="Midnight Panther"></td>
		<td><b>Midnight Panther</b></td>
		<td>Aparece na selva de Tiquanda (Port Hope). Montaria rara e muito disputada.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td align="center"><img src="/images/originals/Undead_Cavebear.gif" alt="Undead Cavebear"></td>
		<td><b>Undead Cavebear</b></td>
		<td>Surge nas profundezas de Drefia (Lich Hell) pronta para ser domada.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td align="center"><img src="/images/originals/Crustacea_Gigantica.gif" alt="Crustacea Gigantica"></td>
		<td><b>Crustacea Gigantica &amp; Manta Ray</b></td>
		<td>Ambas invadem as águas profundas de <b>Calassa</b> em raids separadas para quem busca montarias aquáticas.</td>
	</tr>
</table>
<br>';

$renderSection = function($title, $items) use ($vdark, $dark, $light, $formatInterval) {
	$html = '
	<table border="0" cellspacing="1" cellpadding="4" width="100%">
		<tr bgcolor="' . $vdark . '">
			<td class="white" colspan="3"><b>' . htmlspecialchars($title) . ' (' . count($items) . ')</b></td>
		</tr>
		<tr bgcolor="' . $vdark . '">
			<td class="white" width="26%"><b>Raid</b></td>
			<td class="white" width="24%"><b>Frequência Média</b></td>
			<td class="white"><b>Local / Observação</b></td>
		</tr>';

	foreach($items as $idx => $item)
	{
		$bg = ($idx % 2 === 0) ? $light : $dark;
		$location = $item['note'] !== '' ? $item['note'] : str_replace(array('.xml', 'normal/', 'new/', 'Ab\'Dendriel/', 'Ankrahmun/', 'Carlin/', 'bosses/', 'Special/'), array('', 'Invasão Clássica — ', 'Área Especial — ', 'Ab\'Dendriel — ', 'Ankrahmun — ', 'Carlin — ', 'Boss — ', 'Especial — '), $item['file']);
		$html .= '
		<tr bgcolor="' . $bg . '">
			<td><b>' . htmlspecialchars($item['name']) . '</b></td>
			<td>' . htmlspecialchars($formatInterval($item['interval'])) . '</td>
			<td>' . htmlspecialchars($location) . '</td>
		</tr>';
	}

	$html .= '</table><br>';
	return $html;
};

if(!empty($mountRaids))
	$main_content .= $renderSection('Raids Especiais & Montarias', $mountRaids);
if(!empty($bossRaids))
	$main_content .= $renderSection('Raids de Bosses', $bossRaids);
if(!empty($regularRaids))
	$main_content .= $renderSection('Invasões em Cidades & Áreas de Caça', $regularRaids);
?>
