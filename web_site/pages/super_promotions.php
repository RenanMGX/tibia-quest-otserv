<?php
if(!defined('INITIALIZED'))
	exit;

// Contagem ao vivo de jogadores super promovidos no servidor
$ascendedCounts = array(
	11 => 0, 12 => 0, 13 => 0, 14 => 0,
	15 => 0, 16 => 0, 17 => 0, 18 => 0
);
$totalAscended = 0;
if(isset($SQL))
{
	try
	{
		$sampleAcc = getenv('SAMPLE_ACCOUNT_NAME');
		if($sampleAcc === false || $sampleAcc === '')
			$sampleAcc = 'otserver_templates';
		$rows = $SQL->query(
			'SELECT p.vocation, COUNT(*) AS total ' .
			'FROM players p ' .
			'JOIN accounts a ON a.id = p.account_id ' .
			'WHERE p.deleted = 0 AND p.group_id <= 1 AND p.vocation BETWEEN 11 AND 18 ' .
			'AND a.name != ' . $SQL->quote($sampleAcc) . ' AND p.name NOT LIKE \'%Sample%\' ' .
			'GROUP BY p.vocation'
		)->fetchAll();
		foreach($rows as $r)
		{
			$vid = (int)$r['vocation'];
			$cnt = (int)$r['total'];
			if(isset($ascendedCounts[$vid]))
			{
				$ascendedCounts[$vid] = $cnt;
				$totalAscended += $cnt;
			}
		}
	}
	catch(Exception $e)
	{
		// Fallback silencioso caso tabela/coluna varie
	}
}

$lineages = array(
	'sorcerer' => array(
		'label' => 'Sorcerer',
		'parent' => 'Master Sorcerer',
		'image' => './images/vocations/sorcerer.png',
		'accent' => '#b83b1d',
		'tagline' => 'Escolha entre a devastação piromântica pura em área ou o domínio sombrio com drenagem arcana de mana.',
		'arena' => 'Arena Arcana',
		'boss' => 'Ascension Archon Pyrovox',
		'arenaDesc' => 'Piso de mármore escuro com 4 pilares arcanos para posicionamento e kiting mágico.',
		'classes' => array(
			array(
				'id' => 11,
				'name' => 'Inferno Sorcerer',
				'archetype' => 'Piromante Explosivo',
				'poseTag' => 'Ofensivo • Burst Elemental',
				'color' => '#b83b1d',
				'art' => './images/super_promotions/class_art_11.jpg',
				'artAlt' => 'Concept art do Inferno Sorcerer em pose de ataque conjurando fogo e raios',
				'summary' => 'Canhão elemental focado em explosões massivas de Fire e Energy, acertos críticos mágicos e regeneração agressiva de mana.',
				'stats' => array(
					'Dano Burst' => 98,
					'Sobrevivência' => 62,
					'Sustentação' => 76,
					'Controle' => 65,
					'Mobilidade' => 84
				),
				'gains' => 'HP +7/lvl &bull; Mana +35/lvl &bull; Cap +12/lvl &bull; AtkSpeed 1350ms &bull; Speed 240 &bull; Mana Regen +55/s &bull; Def 1.05x',
				'passive' => 'Passiva Inata: +8% de dano em Fire e +4% em Energy em todas as magias e ataques.',
				'spells' => array(
					array('words' => 'exevo max flam', 'title' => 'Infernal Cataclysm', 'meta' => 'Lvl 400 | Mana 950 | CD 16s | Premium', 'desc' => 'Explosão de fogo em área 3x3 com alto escalonamento de ML e queimadura contínua.'),
					array('words' => 'utamo gran flam', 'title' => 'Pyre Overdrive', 'meta' => 'Lvl 420 | Mana 450 | CD 45s | Premium', 'desc' => 'Concede +12 Magic Level, +10% Crit Chance e +15% Crit Damage por 12 segundos.'),
					array('words' => 'exori ignis', 'title' => 'Scorching Lance', 'meta' => 'Lvl 440 | Mana 240 | CD 6s | Premium', 'desc' => 'Lança solar concentrada de Fogo com queimadura contínua de 4 ticks.'),
					array('words' => 'exevo ignis hur', 'title' => 'Solar Flare Wave', 'meta' => 'Lvl 475 | Mana 420 | CD 10s | Premium', 'desc' => 'Cone frontal de fogo que expõe os alvos a +10% dano de Fogo por 5s.'),
					array('words' => 'utamo ignis', 'title' => 'Phoenix Mantle', 'meta' => 'Lvl 510 | Mana 520 | Soul 4 | CD 38s | Premium', 'desc' => 'Manto da Fênix: +10 ML, +8% Crit Chance, +12% Dano Fire e cura inicial por 10s.'),
					array('words' => 'exevo meteor flam', 'title' => 'Cinder Meteor', 'meta' => 'Lvl 545 | Mana 780 | Soul 4 | CD 16s | Premium', 'desc' => 'Meteoro em área 2x2 no alvo seguido de segunda explosão incendiária (320ms).'),
					array('words' => 'exevo gran ignis lux', 'title' => 'Magma Fissure', 'meta' => 'Lvl 580 | Mana 920 | Soul 6 | CD 20s | Premium', 'desc' => 'Feixe perfurante de magma em 7 tiles aplicando queimadura pesada.'),
					array('words' => 'exevo ultimas flam', 'title' => 'Supernova Apocalypse', 'meta' => 'Lvl 620 | Mana 1450 | Soul 10 | CD 36s | Premium', 'desc' => 'Cataclismo supremo 5x5 em dupla onda solar (requer Soul e não-UE PvP).')
				)
			),
			array(
				'id' => 12,
				'name' => 'Void Sorcerer',
				'archetype' => 'Arcanista Sombrio',
				'poseTag' => 'Tático • Sifão & Mitigação',
				'color' => '#6b3fa0',
				'art' => './images/super_promotions/class_art_12.jpg',
				'artAlt' => 'Concept art do Void Sorcerer em prontidão sustentando tomo e esfera do vazio',
				'summary' => 'Especialista em Death e Energy que converte dano mágico em mana, amaldiçoa alvos prioritários e resiste a combates prolongados.',
				'stats' => array(
					'Dano Burst' => 88,
					'Sobrevivência' => 82,
					'Sustentação' => 94,
					'Controle' => 80,
					'Mobilidade' => 80
				),
				'gains' => 'HP +9/lvl &bull; Mana +33/lvl &bull; Cap +12/lvl &bull; AtkSpeed 1400ms &bull; Speed 235 &bull; Def 1.12x &bull; Armor 1.08x',
				'passive' => 'Passiva Inata: +7% dano Death, +4% Energy e sifão automático de 2% do dano mágico em Mana.',
				'spells' => array(
					array('words' => 'exevo max mort', 'title' => 'Abyssal Singularity', 'meta' => 'Lvl 400 | Mana 900 | CD 14s | Premium', 'desc' => 'Implosão Death + Energy no alvo (área 2x2) que amaldiçoa e restaura até 260 de mana.'),
					array('words' => 'utamo gran vita', 'title' => 'Aegis of the Void', 'meta' => 'Lvl 420 | Mana 500 | CD 45s | Premium', 'desc' => 'Reduz dano recebido em 18%, adiciona +8% Mana Leech e +35 Speed por 12 segundos.'),
					array('words' => 'exori umbra', 'title' => 'Rift Bolt', 'meta' => 'Lvl 440 | Mana 230 | CD 6s | Premium', 'desc' => 'Projétil híbrido Death + Energy que restaura 45 de mana ao atingir.'),
					array('words' => 'exevo umbra lux', 'title' => 'Entropic Beam', 'meta' => 'Lvl 475 | Mana 430 | CD 10s | Premium', 'desc' => 'Feixe entrópico 7-tile que amaldiçoa alvos (+10% vuln Death/Energy por 5s).'),
					array('words' => 'utamo umbra', 'title' => 'Umbral Pact', 'meta' => 'Lvl 510 | Mana 480 | Soul 5 | CD 40s | Premium', 'desc' => 'Pacto Umbral: +12 ML, +6% Mana Leech, +10% Death/Energy (+10% dano sofrido).'),
					array('words' => 'exori storm mort', 'title' => 'Neural Shatter', 'meta' => 'Lvl 545 | Mana 690 | Soul 4 | CD 14s | Premium', 'desc' => 'Onda psicocinética Energy em cone que atordoa e reduz velocidade (-35%).'),
					array('words' => 'exevo drain mort', 'title' => 'Soul Devourer', 'meta' => 'Lvl 580 | Mana 860 | Soul 6 | CD 22s | Premium', 'desc' => 'Implosão 2x2 drenando até 5 alvos para restaurar 2% da mana máxima por acerto.'),
					array('words' => 'exevo ultimas mort', 'title' => 'Cosmic Eclipse', 'meta' => 'Lvl 620 | Mana 1400 | Soul 10 | CD 38s | Premium', 'desc' => 'Eclipse Cósmico 5x5: implosão Death seguida de onda de choque Energy.')
				)
			)
		)
	),
	'druid' => array(
		'label' => 'Druid',
		'parent' => 'Elder Druid',
		'image' => './images/vocations/druid.png',
		'accent' => '#2e7d32',
		'tagline' => 'Escolha entre sustentar o grupo com curas supremas e controle natural ou dominar a hunt com gelo letal.',
		'arena' => 'Arena da Natureza',
		'boss' => 'Ascension Elder Sylvanor',
		'arenaDesc' => 'Clareira de pedra e grama antiga com 4 árvores protetoras como cobertura tática.',
		'classes' => array(
			array(
				'id' => 13,
				'name' => 'Terra Druid',
				'archetype' => 'Guardião Vital',
				'poseTag' => 'Suporte Supremo • Controle Earth',
				'color' => '#2e7d32',
				'art' => './images/super_promotions/class_art_13.jpg',
				'artAlt' => 'Concept art do Terra Druid em prontidão com cajado de esmeralda e aura restauradora',
				'summary' => 'Pilar da party: cura em área inigualável que purifica condições negativas, combinada com tempestades terrestres de lentidão.',
				'stats' => array(
					'Dano Burst' => 78,
					'Sobrevivência' => 85,
					'Sustentação' => 98,
					'Controle' => 92,
					'Mobilidade' => 80
				),
				'gains' => 'HP +9/lvl &bull; Mana +34/lvl &bull; Cap +13/lvl &bull; AtkSpeed 1400ms &bull; Speed 235 &bull; Regen 42 HP / 58 Mana &bull; Def 1.12x',
				'passive' => 'Passiva Inata: +15% de potência em todas as curas e +6% de dano em magias de Earth.',
				'spells' => array(
					array('words' => 'exura max sio', 'title' => 'Sanctuary Bloom', 'meta' => 'Lvl 400 | Mana 650 | CD 14s | Premium', 'desc' => 'Grande cura em área 3x3 que limpa veneno, fogo, energia, sangramento, maldição e paralisia + regen.'),
					array('words' => 'exevo max tera', 'title' => 'Verdant Tempest', 'meta' => 'Lvl 420 | Mana 880 | CD 16s | Premium', 'desc' => 'Tempestade Earth em área 3x3 que envenena e aplica lentidão de 50% em monstros.'),
					array('words' => 'exori silva', 'title' => 'Thorn Pierce', 'meta' => 'Lvl 440 | Mana 210 | CD 6s | Premium', 'desc' => 'Espinho silvestre Earth com veneno contínuo que cura o druida ao acertar.'),
					array('words' => 'exevo silva hur', 'title' => 'Bramble Wave', 'meta' => 'Lvl 475 | Mana 390 | CD 10s | Premium', 'desc' => 'Onda de espinhos frontal que reduz a velocidade de monstros em 45% por 3s.'),
					array('words' => 'utamo silva', 'title' => 'Heartwood Sanctuary', 'meta' => 'Lvl 510 | Mana 540 | Soul 4 | CD 40s | Premium', 'desc' => 'Santuário do Cerne: +8 ML, +600 Max HP, alta regeneração, +15% Cura e +10% Earth (10s).'),
					array('words' => 'exura silva mas', 'title' => 'Verdant Renewal', 'meta' => 'Lvl 545 | Mana 680 | Soul 4 | CD 16s | Premium', 'desc' => 'Renovação 3x3 de cura poderosa que remove veneno, fogo, energia, sangramento e paralisia.'),
					array('words' => 'exevo gran silva', 'title' => 'Gaia Wrath', 'meta' => 'Lvl 580 | Mana 900 | Soul 6 | CD 22s | Premium', 'desc' => 'Erupção violenta 3x3 de Terra restaurando 10% do HP máximo do conjurador.'),
					array('words' => 'exevo ultimas tera', 'title' => 'Worldtree Cataclysm', 'meta' => 'Lvl 620 | Mana 1380 | Soul 10 | CD 36s | Premium', 'desc' => 'Cataclismo da Árvore-Mundo 5x5: dano + veneno massivo e cura de aliados próximos.')
				)
			),
			array(
				'id' => 14,
				'name' => 'Frost Druid',
				'archetype' => 'Soberano Criogênico',
				'poseTag' => 'Ofensivo • Ice & Kiting',
				'color' => '#0277bd',
				'art' => './images/super_promotions/class_art_14.jpg',
				'artAlt' => 'Concept art do Frost Druid em ataque lançando estilhaços de gelo com cajado cristalino',
				'summary' => 'Druida ofensivo de Ice pura desenhado para alto DPS solo e em grupo, críticos congelantes e mobilidade superior.',
				'stats' => array(
					'Dano Burst' => 94,
					'Sobrevivência' => 68,
					'Sustentação' => 80,
					'Controle' => 86,
					'Mobilidade' => 92
				),
				'gains' => 'HP +7/lvl &bull; Mana +35/lvl &bull; Cap +12/lvl &bull; AtkSpeed 1350ms &bull; Speed 245 &bull; Mana Regen +54/s &bull; Def 1.05x',
				'passive' => 'Passiva Inata: +10% de dano em todas as magias e efeitos de Ice.',
				'spells' => array(
					array('words' => 'exevo max frigo', 'title' => 'Glacial Shatter', 'meta' => 'Lvl 400 | Mana 950 | CD 18s | Premium', 'desc' => 'Explosão glacial 3x3 de alto escalonamento com retardo criogênico imediato em monstros.'),
					array('words' => 'utani gran frigo', 'title' => 'Permafrost Surge', 'meta' => 'Lvl 420 | Mana 420 | CD 40s | Premium', 'desc' => 'Concede +10 Magic Level, +8% Crit Chance, +12% Crit Damage e grande velocidade por 12s.'),
					array('words' => 'exori glacies', 'title' => 'Cryo Lance', 'meta' => 'Lvl 440 | Mana 220 | CD 6s | Premium', 'desc' => 'Lança criogênica focada que aplica lentidão glacial de 30% em monstros.'),
					array('words' => 'exevo glacies hur', 'title' => 'Glacial Cone', 'meta' => 'Lvl 475 | Mana 410 | CD 10s | Premium', 'desc' => 'Cone congelante amplo com lentidão glacial de 45% nos monstros.'),
					array('words' => 'utamo glacies', 'title' => 'Permafrost Armor', 'meta' => 'Lvl 510 | Mana 490 | Soul 4 | CD 40s | Premium', 'desc' => 'Armadura Permafrost: +6 ML, +500 Max HP, -15% dano recebido e remove queimadura (8s).'),
					array('words' => 'exevo hail frigo', 'title' => 'Hailstone Barrage', 'meta' => 'Lvl 545 | Mana 740 | Soul 4 | CD 14s | Premium', 'desc' => 'Tempestade de granizo 2x2 no alvo com dupla onda congelante.'),
					array('words' => 'exevo gran glacies', 'title' => 'Rime Cascade', 'meta' => 'Lvl 580 | Mana 890 | Soul 6 | CD 20s | Premium', 'desc' => 'Feixe glacial 7-tile que causa dano extra em alvos já sob lentidão.'),
					array('words' => 'exevo ultimas frigo', 'title' => 'Absolute Borealis', 'meta' => 'Lvl 620 | Mana 1420 | Soul 10 | CD 36s | Premium', 'desc' => 'Borealis Absoluta 5x5 em dupla ruptura glacial aplicando -50% lentidão.')
				)
			)
		)
	),
	'paladin' => array(
		'label' => 'Paladin',
		'parent' => 'Royal Paladin',
		'image' => './images/vocations/paladin.png',
		'accent' => '#b78916',
		'tagline' => 'Escolha entre a precisão sagrada de longo alcance ou a versatilidade blindada para segurar boxes intensas.',
		'arena' => 'Arena do Horizonte',
		'boss' => 'Ascension Duelist Valkorath',
		'arenaDesc' => 'Arena ampla (9 SQMs de raio) em ladrilho claro ideal para movimentação e controle de distância.',
		'classes' => array(
			array(
				'id' => 15,
				'name' => 'Holy Paladin',
				'archetype' => 'Atirador Sagrado',
				'poseTag' => 'Ofensivo • Crítico & Proc Holy',
				'color' => '#b78916',
				'art' => './images/super_promotions/class_art_15.jpg',
				'artAlt' => 'Concept art do Holy Paladin em pose de disparo com arco dourado e flecha radiante',
				'summary' => 'Arqueiro/besteiro de precisão implacável com ataques acelerados, descarga sagrada automática em disparos e críticos devastadores.',
				'stats' => array(
					'Dano Burst' => 95,
					'Sobrevivência' => 72,
					'Sustentação' => 78,
					'Controle' => 70,
					'Mobilidade' => 95
				),
				'gains' => 'HP +12/lvl &bull; Mana +19/lvl &bull; Cap +24/lvl &bull; AtkSpeed 1300ms &bull; Speed 245 &bull; Dist 1.22x',
				'passive' => 'Passiva Inata: Disparos físicos adicionam +6% de dano bônus Holy automaticamente.',
				'spells' => array(
					array('words' => 'exevo max san', 'title' => 'Judgement Volley', 'meta' => 'Lvl 400 | Mana 420 | CD 10s | Premium', 'desc' => 'Saraivada sagrada em área 3x3 muito superior ao Divine Caldera.'),
					array('words' => 'utito gran san', 'title' => 'Radiant Focus', 'meta' => 'Lvl 420 | Mana 380 | CD 45s | Premium', 'desc' => 'Aumenta Distance em +18%, Crit Chance em +10%, Crit Damage em +15% e Speed sem travar cura.'),
					array('words' => 'exori seraph con', 'title' => 'Seraphic Arrow', 'meta' => 'Lvl 440 | Mana 160 | CD 5s | Premium', 'desc' => 'Flecha serafica Physical + Holy aplicando +8% vulnerabilidade sagrada por 5s.'),
					array('words' => 'exevo lux san', 'title' => 'Luminous Cascade', 'meta' => 'Lvl 475 | Mana 310 | CD 10s | Premium', 'desc' => 'Cascata direcional sagrada que fere inimigos e cura o paladino.'),
					array('words' => 'utito seraph san', 'title' => 'Archangel Valor', 'meta' => 'Lvl 510 | Mana 420 | Soul 4 | CD 42s | Premium', 'desc' => 'Valor Arcangélico: +20% Distance, +12% Crit, +18% Crit Dmg e +8% Holy proc (sem travar cura).'),
					array('words' => 'exori gran san', 'title' => 'Divine Lance', 'meta' => 'Lvl 545 | Mana 360 | Soul 4 | CD 12s | Premium', 'desc' => 'Lança divina de alta velocidade que ignora redução física de armadura.'),
					array('words' => 'exevo gran seraph san', 'title' => 'Solar Judgement', 'meta' => 'Lvl 580 | Mana 580 | Soul 6 | CD 20s | Premium', 'desc' => 'Julgamento Solar 3x3 seguido de rajada celestial secundária.'),
					array('words' => 'exevo ultimas san', 'title' => 'Heaven Decree', 'meta' => 'Lvl 620 | Mana 880 | Soul 8 | CD 34s | Premium', 'desc' => 'Decreto Celestial 5x5 que golpeia inimigos e cura aliados próximos.')
				)
			),
			array(
				'id' => 16,
				'name' => 'Iron Paladin',
				'archetype' => 'Sentinela Blindada',
				'poseTag' => 'Off-Tank • Sustain & Defesa',
				'color' => '#795548',
				'art' => './images/super_promotions/class_art_16.jpg',
				'artAlt' => 'Concept art do Iron Paladin em postura defensiva com escudo rúnico e lança prateada',
				'summary' => 'Paladino híbrido de linha de frente projetado para aguentar boxes pesadas com redução natural de dano, cura e escudo rúnico.',
				'stats' => array(
					'Dano Burst' => 82,
					'Sobrevivência' => 92,
					'Sustentação' => 92,
					'Controle' => 74,
					'Mobilidade' => 82
				),
				'gains' => 'HP +14/lvl &bull; Mana +17/lvl &bull; Cap +26/lvl &bull; AtkSpeed 1380ms &bull; Speed 235 &bull; Dist 1.16x &bull; Def 1.18x &bull; Armor 1.12x',
				'passive' => 'Passiva Inata: -8% de todo dano recebido e +8% de potência em todas as curas.',
				'spells' => array(
					array('words' => 'exura max san', 'title' => 'Aegis Benediction', 'meta' => 'Lvl 400 | Mana 320 | CD 8s | Premium', 'desc' => 'Cura intensa de HP + 120 de Mana + remove sangramento/paralisia + -15% dano sofrido por 5s.'),
					array('words' => 'exori max con', 'title' => 'Sanctified Spearstorm', 'meta' => 'Lvl 420 | Mana 220 | CD 8s | Premium', 'desc' => 'Ataque duplo Physical + Holy à distância com cura instantânea garantida no impacto.'),
					array('words' => 'exori sentinel con', 'title' => 'Sentinel Javelin', 'meta' => 'Lvl 440 | Mana 150 | CD 5s | Premium', 'desc' => 'Dardo blindado que reduz velocidade em 35% e cura o Iron Paladin.'),
					array('words' => 'exeta sentinel res', 'title' => 'Sanctified Wall', 'meta' => 'Lvl 475 | Mana 260 | CD 12s | Premium', 'desc' => 'Onda 2x2 que provoca monstros (Exeta) e restaura 180 de mana.'),
					array('words' => 'utamo sentinel', 'title' => 'Ironwarden Stance', 'meta' => 'Lvl 510 | Mana 390 | Soul 4 | CD 42s | Premium', 'desc' => 'Postura Sentinela: +15% Distance, +25% Shielding, +600 HP, -18% dano e +8% Reflect (-10% speed).'),
					array('words' => 'exura sentinel san', 'title' => 'Vanguard Purification', 'meta' => 'Lvl 545 | Mana 360 | Soul 4 | CD 14s | Premium', 'desc' => 'Purificação 2x2 em grupo que limpa debuffs e restaura +200 de mana.'),
					array('words' => 'exori bastion con', 'title' => 'Bulwark Cannon', 'meta' => 'Lvl 580 | Mana 460 | Soul 5 | CD 18s | Premium', 'desc' => 'Disparo pesado em feixe de 5 tiles escalando com Distance + Shielding.'),
					array('words' => 'exevo ultimas warden', 'title' => 'Colossus Judgement', 'meta' => 'Lvl 620 | Mana 720 | Soul 8 | CD 32s | Premium', 'desc' => 'Impacto sísmico 3x3 Physical + Holy garantindo 4s de Warden Ward (-15% dano).')
				)
			)
		)
	),
	'knight' => array(
		'label' => 'Knight',
		'parent' => 'Elite Knight',
		'image' => './images/vocations/knight.png',
		'accent' => '#a92222',
		'tagline' => 'Escolha entre a fúria sangrenta de execução física ou a muralha sagrada impenetrável dos templários.',
		'arena' => 'Arena de Ferro',
		'boss' => 'Ascension Juggernaut Ferronox',
		'arenaDesc' => 'Arena compacta e aberta em pedra e ferro (7 SQMs de raio), desenhada para duelo corpo a corpo justo.',
		'classes' => array(
			array(
				'id' => 17,
				'name' => 'Blood Knight',
				'archetype' => 'Brutamontes de Execução',
				'poseTag' => 'Ofensivo • Execução & Leech',
				'color' => '#a92222',
				'art' => './images/super_promotions/class_art_17.jpg',
				'artAlt' => 'Concept art do Blood Knight em ataque feroz desferindo golpe com espada rúnica',
				'summary' => 'Cavaleiro de dano físico avassalador, ataques mais rápidos, sangramento brutal e bônus massivo para finalizar alvos feridos.',
				'stats' => array(
					'Dano Burst' => 98,
					'Sobrevivência' => 82,
					'Sustentação' => 84,
					'Controle' => 74,
					'Mobilidade' => 84
				),
				'gains' => 'HP +18/lvl &bull; Mana +8/lvl &bull; Cap +28/lvl &bull; AtkSpeed 1280ms &bull; Speed 240 &bull; Melee 1.28x &bull; Def 1.12x',
				'passive' => 'Passiva Inata: +12% de dano bônus contra alvos abaixo de 40% de HP (Execução).',
				'spells' => array(
					array('words' => 'exori max', 'title' => 'Cataclysmic Cleave', 'meta' => 'Lvl 400 | Mana 380 | CD 10s | Premium', 'desc' => 'Golpe giratório 2x2 devastador com multiplicador elevado de arma/skill e sangramento.'),
					array('words' => 'utito gran tempo', 'title' => 'Warlord Frenzy', 'meta' => 'Lvl 420 | Mana 340 | CD 45s | Premium', 'desc' => 'Concede +30% Melee Skill, +10% Crit (+20% Crit Dmg) e +6% Life Leech sem zerar a defesa.'),
					array('words' => 'exori sanguis', 'title' => 'Hemorrhage Strike', 'meta' => 'Lvl 440 | Mana 170 | CD 5s | Premium', 'desc' => 'Golpe brutal com arma aplicando sangramento severo e roubo de vida.'),
					array('words' => 'exori gran sanguis', 'title' => 'Reaver Whirlwind', 'meta' => 'Lvl 475 | Mana 290 | CD 9s | Premium', 'desc' => 'Redemoinho 2x2 com corte extra de Execução em alvos abaixo de 40% de HP.'),
					array('words' => 'utito sanguis', 'title' => 'Bloodlust Ascendant', 'meta' => 'Lvl 510 | Mana 360 | Soul 5 | CD 42s | Premium', 'desc' => 'Sede Ascendente: +22% Melee, +12% Crit, +8% Life Leech e +14% Execução (+12% dano sofrido).'),
					array('words' => 'exori rush', 'title' => 'Savage Leap', 'meta' => 'Lvl 545 | Mana 260 | Soul 3 | CD 12s | Premium', 'desc' => 'Investida frontal 3x2 esmagando inimigos enquanto concede +40 Speed por 3s.'),
					array('words' => 'exori decimate', 'title' => 'Crimson Guillotine', 'meta' => 'Lvl 580 | Mana 450 | Soul 6 | CD 18s | Premium', 'desc' => 'Guilhotina Carmesim: corte executor escalado pelo HP perdido do alvo.'),
					array('words' => 'exori ultimas gore', 'title' => 'Carnage Apocalypse', 'meta' => 'Lvl 620 | Mana 680 | Soul 8 | CD 34s | Premium', 'desc' => 'Apocalipse Carnificina 3x3 em dupla onda drenando vida por alvo atingido.')
				)
			),
			array(
				'id' => 18,
				'name' => 'Templar Knight',
				'archetype' => 'Muralha Sagrada',
				'poseTag' => 'Tanque Supremo • Reflexão Holy',
				'color' => '#455a64',
				'art' => './images/super_promotions/class_art_18.jpg',
				'artAlt' => 'Concept art do Templar Knight em postura imponente com escudo dourado e espada longa',
				'summary' => 'O tanque definitivo para hunts extremas e bosses: HP máximo massivo, mitigação natural, provocação 2x2 e contra-ataque sagrado.',
				'stats' => array(
					'Dano Burst' => 76,
					'Sobrevivência' => 100,
					'Sustentação' => 94,
					'Controle' => 94,
					'Mobilidade' => 74
				),
				'gains' => 'HP +21/lvl &bull; Mana +8/lvl &bull; Cap +30/lvl &bull; AtkSpeed 1380ms &bull; Speed 230 &bull; Def 1.28x &bull; Armor 1.15x',
				'passive' => 'Passiva Inata: -10% de todo dano recebido e reflete 6% do dano físico corpo-a-corpo em Holy.',
				'spells' => array(
					array('words' => 'exeta gran res', 'title' => 'Iron Bastion', 'meta' => 'Lvl 400 | Mana 280 | CD 12s | Premium', 'desc' => 'Provoca monstros em área 2x2, concede +15% Shielding, 120 HP regen/s e -20% dano por 6s.'),
					array('words' => 'exori max shield', 'title' => 'Sovereign Retribution', 'meta' => 'Lvl 420 | Mana 260 | CD 10s | Premium', 'desc' => 'Onda de choque sagrada que escala com Shielding + Melee + HP Máximo e aplica slow.'),
					array('words' => 'exori aegis', 'title' => 'Aegis Bash', 'meta' => 'Lvl 440 | Mana 140 | CD 5s | Premium', 'desc' => 'Escudada com arma que escala com Shielding + Dano Holy e força aggro.'),
					array('words' => 'exeta max res', 'title' => 'Templar Decree', 'meta' => 'Lvl 475 | Mana 240 | CD 10s | Premium', 'desc' => 'Decreto 3x3 sagrado que provoca todos os monstros e aplica -30% slow.'),
					array('words' => 'utamo citadel', 'title' => 'Radiant Citadel', 'meta' => 'Lvl 510 | Mana 340 | Soul 4 | CD 42s | Premium', 'desc' => 'Cidadela Radiante: +30% Shielding, +750 Max HP, -18% dano recebido e +12% Reflect (8s).'),
					array('words' => 'exura citadel ico', 'title' => 'Consecrated Recovery', 'meta' => 'Lvl 545 | Mana 300 | Soul 4 | CD 14s | Premium', 'desc' => 'Recuperação emergencial escalada pelo HP Máximo + limpeza de sangramento/veneno/paralisia.'),
					array('words' => 'exori justiciar', 'title' => 'Justiciar Hammer', 'meta' => 'Lvl 580 | Mana 390 | Soul 6 | CD 16s | Premium', 'desc' => 'Onda frontal da Cruzada causando dano Physical + Holy e curando aliados próximos.'),
					array('words' => 'exori ultimas aegis', 'title' => 'Sovereign Crusade', 'meta' => 'Lvl 620 | Mana 640 | Soul 8 | CD 34s | Premium', 'desc' => 'Domo sagrado 3x3 escalado por Max HP + Shielding garantindo 5s de Templar Bastion.')
				)
			)
		)
	)
);

$main_content .= '
<style>
.sp-doc {
	font-family: Verdana, Arial, Helvetica, sans-serif;
	color: #3b2613;
	font-size: 12px;
	line-height: 1.55;
}
.sp-hero {
	background: linear-gradient(135deg, #3b2514 0%, #5a381d 55%, #2d1b0e 100%);
	border: 2px solid #8c6239;
	border-radius: 6px;
	padding: 16px 18px;
	color: #f7ead2;
	margin-bottom: 14px;
	box-shadow: 0 3px 10px rgba(0, 0, 0, 0.28);
}
.sp-hero-top {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 16px;
	flex-wrap: wrap;
}
.sp-hero-copy {
	flex: 1 1 320px;
}
.sp-hero h2 {
	margin: 0 0 5px 0;
	font-size: 17px;
	color: #ffe299;
	letter-spacing: 0.2px;
}
.sp-hero p {
	margin: 0;
	font-size: 12px;
	color: #f0dfc0;
}
.sp-hero-strip {
	display: grid;
	grid-template-columns: repeat(4, 48px);
	gap: 5px;
	background: rgba(0, 0, 0, 0.34);
	border: 1px solid #9d7344;
	border-radius: 6px;
	padding: 7px;
}
.sp-hero-thumb {
	display: block;
	width: 48px;
	height: 60px;
	border-radius: 4px;
	overflow: hidden;
	border: 1px solid #8c6239;
	background: #1a120c;
	transition: transform 0.15s ease, border-color 0.15s ease;
	cursor: pointer;
}
.sp-hero-thumb:hover {
	transform: translateY(-2px);
	border-color: #ffe299;
}
.sp-hero-thumb img {
	width: 100%;
	height: 100%;
	object-fit: cover;
	object-position: top center;
	display: block;
}
.sp-badges {
	display: flex;
	flex-wrap: wrap;
	gap: 6px;
	margin-top: 12px;
}
.sp-badge {
	background: rgba(255, 226, 153, 0.14);
	border: 1px solid rgba(255, 226, 153, 0.45);
	color: #ffefc2;
	border-radius: 999px;
	padding: 3px 10px;
	font-size: 11px;
	font-weight: bold;
}
.sp-badge--gold {
	background: rgba(196, 143, 44, 0.28);
	border-color: #ffd56b;
	color: #fff6d6;
}
.sp-tabs {
	display: flex;
	flex-wrap: wrap;
	gap: 6px;
	margin-bottom: 12px;
}
.sp-tab-btn {
	background: #d4c0a1;
	color: #4a2d13;
	border: 1px solid #8c6239;
	border-radius: 5px;
	padding: 7px 12px;
	font-family: Verdana, Arial, Helvetica, sans-serif;
	font-size: 11.5px;
	font-weight: bold;
	cursor: pointer;
	transition: all 0.15s ease;
}
.sp-tab-btn:hover {
	background: #e6d4b8;
}
.sp-tab-btn.active {
	background: #5a381d;
	color: #ffe299;
	border-color: #3b2514;
	box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.18);
}
.sp-section {
	display: none;
}
.sp-section.active {
	display: block;
}
.sp-card {
	background: #f1e0c6;
	border: 1px solid #8c6239;
	border-radius: 6px;
	margin-bottom: 12px;
	overflow: hidden;
}
.sp-card-header {
	background: linear-gradient(180deg, #5e3b1e 0%, #442913 100%);
	color: #fff3d6;
	font-weight: bold;
	font-size: 12.5px;
	padding: 8px 12px;
	border-bottom: 1px solid #351f0d;
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 8px;
	flex-wrap: wrap;
}
.sp-card-body {
	padding: 12px 14px;
}
.sp-lin-bar {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	justify-content: space-between;
	gap: 8px;
	margin-bottom: 12px;
}
.sp-lin-tabs {
	display: flex;
	flex-wrap: wrap;
	gap: 6px;
}
.sp-lin-btn {
	display: inline-flex;
	align-items: center;
	gap: 6px;
	padding: 6px 11px;
	border: 1px solid #8c6239;
	background: #fbf2e3;
	color: #4a2d13;
	font-family: Verdana, Arial, Helvetica, sans-serif;
	font-size: 11px;
	font-weight: bold;
	border-radius: 5px;
	cursor: pointer;
	transition: all 0.15s ease;
}
.sp-lin-btn:hover {
	background: #e9d6b8;
}
.sp-lin-btn.is-active {
	background: #5a381d;
	color: #ffe299;
	border-color: #3b2514;
}
.sp-lin-btn img {
	width: 18px;
	height: 18px;
	object-fit: contain;
}
.sp-lineage-pane {
	display: none;
}
.sp-lineage-pane.is-active {
	display: block;
}
.sp-lineage-banner {
	background: #fbf2e3;
	border: 1px solid #c3a47c;
	border-radius: 5px;
	padding: 9px 12px;
	margin-bottom: 12px;
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	justify-content: space-between;
	gap: 8px;
}
.sp-compare-grid {
	display: grid;
	grid-template-columns: repeat(2, 1fr);
	gap: 12px;
	margin-bottom: 10px;
}
.sp-class-card {
	background: #fbf2e3;
	border: 1px solid #b59268;
	border-radius: 6px;
	padding: 12px;
	display: flex;
	flex-direction: column;
	gap: 10px;
	box-shadow: 0 2px 6px rgba(59, 37, 20, 0.08);
	transition: box-shadow 0.15s ease, transform 0.15s ease;
}
.sp-class-card:hover {
	box-shadow: 0 4px 12px rgba(59, 37, 20, 0.16);
}
.sp-class-top {
	display: grid;
	grid-template-columns: 128px 1fr;
	gap: 12px;
	align-items: start;
}
.sp-art-frame {
	position: relative;
	border-radius: 6px;
	overflow: hidden;
	border: 2px solid #8c6239;
	background: #17110b;
	aspect-ratio: 3 / 4;
	cursor: zoom-in;
	box-shadow: 0 3px 8px rgba(0, 0, 0, 0.25);
}
.sp-art-frame img {
	width: 100%;
	height: 100%;
	object-fit: cover;
	object-position: top center;
	display: block;
	transition: transform 0.25s ease;
}
.sp-art-frame:hover img {
	transform: scale(1.05);
}
.sp-art-zoom-tag {
	position: absolute;
	left: 5px;
	right: 5px;
	bottom: 5px;
	background: rgba(18, 12, 8, 0.82);
	color: #ffe299;
	font-size: 9.5px;
	font-weight: bold;
	text-align: center;
	padding: 2px 4px;
	border-radius: 3px;
	border: 1px solid rgba(255, 226, 153, 0.35);
	pointer-events: none;
}
.sp-class-meta {
	display: flex;
	flex-direction: column;
	gap: 6px;
	min-width: 0;
}
.sp-class-title-row {
	display: flex;
	align-items: flex-start;
	justify-content: space-between;
	gap: 6px;
	flex-wrap: wrap;
}
.sp-class-title {
	margin: 0;
	font-size: 14.5px;
	font-weight: bold;
	color: #3b2009;
}
.sp-role-pill {
	display: inline-block;
	padding: 2px 7px;
	border-radius: 3px;
	font-size: 10px;
	font-weight: bold;
	color: #fff;
	text-transform: uppercase;
	letter-spacing: 0.3px;
}
.sp-pose-chip {
	font-size: 10px;
	color: #5e4229;
	font-weight: bold;
}
.sp-count-chip {
	background: #ead7b7;
	border: 1px solid #9d7b52;
	padding: 2px 7px;
	border-radius: 999px;
	font-size: 10px;
	font-weight: bold;
	color: #4a2d13;
	white-space: nowrap;
}
.sp-bars {
	display: flex;
	flex-direction: column;
	gap: 4px;
	background: #f1e0c6;
	border: 1px solid #cbb18b;
	padding: 7px 9px;
	border-radius: 5px;
}
.sp-bar-row {
	display: grid;
	grid-template-columns: 92px 1fr 26px;
	align-items: center;
	gap: 6px;
	font-size: 10.5px;
}
.sp-bar-track {
	height: 7px;
	background: #d4be98;
	border: 1px solid #9a7d58;
	border-radius: 999px;
	overflow: hidden;
}
.sp-bar-fill {
	height: 100%;
	border-radius: 999px;
}
.sp-gains {
	background: #efe0c6;
	border-left: 4px solid #7c4d24;
	border-radius: 4px;
	padding: 6px 9px;
	font-size: 11px;
}
.sp-passive {
	background: #e7efe0;
	border: 1px solid #8ca87a;
	border-radius: 4px;
	padding: 6px 9px;
	font-size: 11px;
	color: #223b16;
}
.sp-spell-list {
	display: flex;
	flex-direction: column;
	gap: 6px;
}
.sp-spell-box {
	background: #f1e0c6;
	border: 1px solid #c3a47c;
	border-radius: 5px;
	padding: 7px 9px;
}
.sp-spell-top {
	display: flex;
	flex-wrap: wrap;
	justify-content: space-between;
	gap: 4px;
	align-items: center;
	margin-bottom: 3px;
}
.sp-code-pill {
	display: inline-block;
	background: #2b1d12;
	color: #7ee787;
	font-family: Consolas, monospace;
	font-size: 11px;
	padding: 1px 6px;
	border-radius: 4px;
}
.sp-spell-meta {
	font-size: 10px;
	color: #5f4d41;
	font-weight: bold;
}
.sp-steps-grid {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
	gap: 10px;
	margin-bottom: 12px;
}
.sp-step-box {
	background: #fbf2e3;
	border: 1px solid #c3a47c;
	border-radius: 6px;
	padding: 10px 12px;
}
.sp-step-num {
	display: inline-block;
	background: #5a381d;
	color: #ffe299;
	font-weight: bold;
	font-size: 11px;
	padding: 2px 8px;
	border-radius: 999px;
	margin-bottom: 6px;
}
.sp-step-sprite {
	float: right;
	margin: 0 0 4px 8px;
	background: #e8d3b2;
	border: 1px solid #9d7b52;
	padding: 4px;
	border-radius: 5px;
}
.sp-step-box h4 {
	margin: 0 0 4px 0;
	font-size: 12.5px;
	color: #3b2514;
}
.sp-step-box p {
	margin: 0;
	font-size: 11.5px;
	color: #4f3620;
}
.sp-table {
	width: 100%;
	border-collapse: collapse;
	font-size: 11.5px;
	margin-top: 8px;
}
.sp-table th {
	background: #6b4423;
	color: #fff3d6;
	text-align: left;
	padding: 7px 9px;
	border: 1px solid #523319;
}
.sp-table td {
	padding: 7px 9px;
	border: 1px solid #cbb18b;
	vertical-align: middle;
}
.sp-table tr:nth-child(even) td {
	background: #f8ecd9;
}
.sp-table tr:nth-child(odd) td {
	background: #eedbb9;
}
.sp-tips-grid {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(230px, 1fr));
	gap: 10px;
	margin-top: 10px;
}
.sp-feature-box {
	background: #fbf2e3;
	border: 1px solid #c3a47c;
	border-left: 4px solid #7c4d24;
	border-radius: 5px;
	padding: 9px 11px;
}
.sp-feature-box h4 {
	margin: 0 0 4px 0;
	font-size: 12px;
	color: #3b2514;
}
.sp-feature-box p {
	margin: 0;
	font-size: 11.5px;
	color: #4f3620;
}
.sp-loc-grid {
	display: grid;
	grid-template-columns: repeat(3, 1fr);
	gap: 12px;
	align-items: stretch;
}
.sp-loc-card {
	background: #fbf2e3;
	border: 1px solid #c3a47c;
	border-radius: 6px;
	padding: 10px;
	display: flex;
	flex-direction: column;
	gap: 8px;
}
.sp-loc-title {
	font-weight: bold;
	color: #5a2800;
	font-size: 12px;
	border-bottom: 1px solid #d5ba92;
	padding-bottom: 5px;
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 6px;
}
.sp-loc-badge {
	background: #5a381d;
	color: #ffe299;
	font-size: 10px;
	padding: 2px 7px;
	border-radius: 999px;
	font-weight: bold;
	white-space: nowrap;
}
.sp-photo-box {
	background: #181410;
	border: 2px solid #8c6239;
	border-radius: 5px;
	overflow: hidden;
	cursor: zoom-in;
	position: relative;
	display: flex;
	align-items: center;
	justify-content: center;
	min-height: 185px;
}
.sp-photo-box img {
	display: block;
	width: 100%;
	height: 210px;
	object-fit: contain;
	image-rendering: pixelated;
	transition: transform 0.15s ease;
}
.sp-photo-box:hover img {
	transform: scale(1.03);
}
.sp-photo-hint {
	position: absolute;
	right: 6px;
	bottom: 6px;
	background: rgba(18, 12, 8, 0.85);
	color: #ffe299;
	border: 1px solid #8c6239;
	font-size: 9.5px;
	padding: 2px 6px;
	border-radius: 3px;
	pointer-events: none;
}
.sp-kw-row {
	display: flex;
	flex-wrap: wrap;
	gap: 6px;
	margin-top: 8px;
}
.sp-copy-btn {
	background: #8c5a2b;
	color: #fff8e7;
	border: 1px solid #d4a46a;
	border-radius: 4px;
	padding: 3px 8px;
	font-size: 10.5px;
	font-weight: bold;
	cursor: pointer;
	transition: background 0.15s ease;
}
.sp-copy-btn:hover {
	background: #a96d35;
}
.sp-copy-btn.copied {
	background: #1e6f43;
	border-color: #6ee7b7;
	color: #eafff4;
}
.sp-mystery-grid {
	display: grid;
	grid-template-columns: repeat(6, 1fr);
	gap: 8px;
	margin: 12px 0;
}
.sp-mystery-slot {
	background: #2f2015;
	border: 1px solid #9d7344;
	padding: 9px 6px;
	border-radius: 6px;
	text-align: center;
	color: #f1e0c6;
}
.sp-mystery-slot img {
	width: 32px;
	height: 32px;
	filter: drop-shadow(0 0 4px rgba(255, 213, 107, 0.45));
}
.sp-mystery-q {
	display: block;
	margin-top: 4px;
	font-size: 10px;
	font-weight: bold;
	color: #ffe299;
}
.sp-cta-btn {
	display: inline-block;
	padding: 8px 16px;
	background: linear-gradient(180deg, #8c5a2b 0%, #5a381d 100%);
	border: 1px solid #d4a46a;
	border-radius: 5px;
	color: #fff8e7 !important;
	font-weight: bold;
	font-size: 11.5px;
	text-decoration: none;
	cursor: pointer;
	transition: filter 0.15s ease;
}
.sp-cta-btn:hover {
	filter: brightness(1.12);
	text-decoration: none;
}
.sp-lightbox {
	display: none;
	position: fixed;
	inset: 0;
	background: rgba(10, 7, 4, 0.88);
	z-index: 99999;
	align-items: center;
	justify-content: center;
	padding: 20px;
	cursor: zoom-out;
}
.sp-lightbox.is-open {
	display: flex;
}
.sp-lightbox-inner {
	background: #261b12;
	border: 2px solid #c89b54;
	border-radius: 8px;
	padding: 12px;
	max-width: 94vw;
	max-height: 92vh;
	text-align: center;
	box-shadow: 0 12px 38px rgba(0, 0, 0, 0.85);
	cursor: default;
}
.sp-lightbox-inner img {
	display: block;
	max-width: 86vw;
	max-height: 78vh;
	width: auto;
	height: auto;
	border-radius: 4px;
	margin: 0 auto;
}
.sp-lightbox-inner img.is-pixel {
	image-rendering: pixelated;
	image-rendering: crisp-edges;
}
.sp-lightbox-cap {
	color: #ffe299;
	font-size: 12.5px;
	font-weight: bold;
	margin-top: 8px;
}
@media screen and (max-width: 960px) {
	.sp-compare-grid { grid-template-columns: 1fr; }
	.sp-loc-grid { grid-template-columns: 1fr; }
	.sp-mystery-grid { grid-template-columns: repeat(3, 1fr); }
	.sp-hero-strip { grid-template-columns: repeat(4, 44px); }
	.sp-hero-thumb { width: 44px; height: 56px; }
}
@media screen and (max-width: 560px) {
	.sp-class-top { grid-template-columns: 1fr; }
	.sp-art-frame { max-width: 220px; margin: 0 auto; }
}
</style>

<div class="sp-doc">
	<div class="sp-hero">
		<div class="sp-hero-top">
			<div class="sp-hero-copy">
				<h2>Super Promoções &mdash; Os Oito Caminhos da Ascensão</h2>
				<p>Ao alcançar o <b>Nível 400+</b> e possuir sua promoção tradicional, você pode cumprir a <b>Provação da Ascensão</b> junto a <b>Archon Aurelius</b> e escolher <b>1 entre 2 evoluções definitivas</b> para sua vocação — desbloqueando <b>64 novas magias (Nv. 400 ao 620)</b>, <b>4 poções exclusivas</b>, passivas, arenas individuais e <b>525 itens com Afinidade Oculta</b> (896 ressonâncias distribuídas igualmente entre as 8 Super Classes).</p>
			</div>
			<div class="sp-hero-strip" aria-label="Prévia das 8 Super Classes">';

foreach($lineages as $linKey => $linData)
{
	foreach($linData['classes'] as $clsThumb)
	{
		$main_content .= '
				<span class="sp-hero-thumb" title="' . htmlspecialchars($clsThumb['name']) . ' (' . htmlspecialchars($linData['parent']) . ')" onclick="spJumpToClass(\'' . htmlspecialchars($linKey) . '\', \'class-' . (int)$clsThumb['id'] . '\')">
					<img src="' . htmlspecialchars($clsThumb['art']) . '" alt="' . htmlspecialchars($clsThumb['name']) . '">
				</span>';
	}
}

$main_content .= '
			</div>
		</div>
		<div class="sp-badges">
			<span class="sp-badge sp-badge--gold">Nível 400+</span>
			<span class="sp-badge">8 Super Classes</span>
			<span class="sp-badge">64 Magias Exclusivas</span>
			<span class="sp-badge">4 Poções Exclusivas (400+)</span>
			<span class="sp-badge">525 Itens Ocultos</span>
			<span class="sp-badge">4 Arenas Instanciadas</span>
			<span class="sp-badge">Escolha Irreversível</span>
			<span class="sp-badge">' . (int)$totalAscended . ' Jogadores Ascendidos</span>
		</div>
	</div>

	<div class="sp-tabs" role="tablist">
		<button type="button" class="sp-tab-btn active" data-sp-main="classes">1. As 8 Super Classes</button>
		<button type="button" class="sp-tab-btn" data-sp-main="journey">2. Jornada &amp; Arenas</button>
		<button type="button" class="sp-tab-btn" data-sp-main="npc">3. Local do NPC (Thais)</button>
		<button type="button" class="sp-tab-btn" data-sp-main="affinity">4. Afinidade Oculta</button>
		<button type="button" class="sp-tab-btn" data-sp-main="all">Ver Tudo</button>
	</div>

	<!-- ABA 1: AS 8 SUPER CLASSES -->
	<div class="sp-section active" data-sp-section="classes">
		<div class="sp-card">
			<div class="sp-card-header">
				<span>Explorador das 8 Super Classes (Comparativo por Linhagem)</span>
				<span style="font-size:11px; color:#ffe299; font-weight:normal;">Clique nas ilustrações para ampliar em tela cheia</span>
			</div>
			<div class="sp-card-body">
				<div class="sp-lin-bar">
					<div class="sp-lin-tabs" role="tablist" aria-label="Filtrar por vocação base">';

$firstLinTab = true;
foreach($lineages as $key => $lin)
{
	$activeCls = $firstLinTab ? ' is-active' : '';
	$main_content .= '
						<button type="button" class="sp-lin-btn' . $activeCls . '" data-sp-tab="' . htmlspecialchars($key) . '" onclick="spSelectLineage(\'' . htmlspecialchars($key) . '\')">
							<img src="' . htmlspecialchars($lin['image']) . '" alt="' . htmlspecialchars($lin['label']) . '">
							<span>' . htmlspecialchars($lin['parent']) . ' (2)</span>
						</button>';
	$firstLinTab = false;
}

$main_content .= '
						<button type="button" class="sp-lin-btn" data-sp-tab="all" onclick="spSelectLineage(\'all\')">
							<span>Todas as Classes (8)</span>
						</button>
					</div>
					<button type="button" class="sp-copy-btn" onclick="spActivateMainTab(\'journey\')">Como Desbloquear &rarr;</button>
				</div>';

$firstPane = true;
foreach($lineages as $key => $lin)
{
	$paneCls = $firstPane ? ' is-active' : '';
	$main_content .= '
				<div id="lineage-' . htmlspecialchars($key) . '" class="sp-lineage-pane' . $paneCls . '" data-sp-pane="' . htmlspecialchars($key) . '">
					<div class="sp-lineage-banner" style="border-left: 4px solid ' . htmlspecialchars($lin['accent']) . ';">
						<div>
							<b>Linhagem ' . htmlspecialchars($lin['parent']) . ':</b> ' . htmlspecialchars($lin['tagline']) . '<br>
							<small><b>Guardião da Provação:</b> ' . htmlspecialchars($lin['boss']) . ' (<i>' . htmlspecialchars($lin['arena']) . '</i>)</small>
						</div>
						<small><b>Equipamentos:</b> Herda todos os itens de ' . htmlspecialchars($lin['label']) . ' / ' . htmlspecialchars($lin['parent']) . ' com bloqueio estrito contra outras linhagens.</small>
					</div>
					<div class="sp-compare-grid">';

	foreach($lin['classes'] as $cls)
	{
		$cid = (int)$cls['id'];
		$count = isset($ascendedCounts[$cid]) ? (int)$ascendedCounts[$cid] : 0;
		$main_content .= '
						<div id="class-' . $cid . '" class="sp-class-card" style="border-top: 4px solid ' . htmlspecialchars($cls['color']) . ';">
							<div class="sp-class-top">
								<div class="sp-art-frame" data-sp-full="' . htmlspecialchars($cls['art']) . '" data-sp-cap="' . htmlspecialchars($cls['name'] . ' — ' . $cls['archetype'] . ' (' . $lin['parent'] . ')') . '" onclick="spOpenPhotoBox(this)">
									<img src="' . htmlspecialchars($cls['art']) . '" alt="' . htmlspecialchars($cls['artAlt']) . '" loading="lazy">
									<span class="sp-art-zoom-tag">Ampliar Arte</span>
								</div>
								<div class="sp-class-meta">
									<div class="sp-class-title-row">
										<div>
											<h3 class="sp-class-title">' . htmlspecialchars($cls['name']) . '</h3>
											<span class="sp-role-pill" style="background:' . htmlspecialchars($cls['color']) . ';">' . htmlspecialchars($cls['archetype']) . '</span>
										</div>
										<span class="sp-count-chip">' . $count . ' jogador(es)</span>
									</div>
									<div class="sp-pose-chip">' . htmlspecialchars($cls['poseTag']) . '</div>
									<div style="font-size:11.5px; color:#3f2a17;">' . htmlspecialchars($cls['summary']) . '</div>
									<div class="sp-bars">';
		foreach($cls['stats'] as $sLabel => $sVal)
		{
			$main_content .= '
										<div class="sp-bar-row">
											<span><b>' . htmlspecialchars($sLabel) . '</b></span>
											<div class="sp-bar-track"><div class="sp-bar-fill" style="width:' . (int)$sVal . '%; background:' . htmlspecialchars($cls['color']) . ';"></div></div>
											<span style="text-align:right;"><b>' . (int)$sVal . '</b></span>
										</div>';
		}
		$main_content .= '
									</div>
								</div>
							</div>
							<div class="sp-gains"><b>Atributos &amp; Escalabilidade:</b> ' . $cls['gains'] . '</div>
							<div class="sp-passive">' . htmlspecialchars($cls['passive']) . '</div>
							<div class="sp-spell-list">
								<b>Magias Exclusivas da Ascensão:</b>';
		foreach($cls['spells'] as $sp)
		{
			$main_content .= '
								<div class="sp-spell-box">
									<div class="sp-spell-top">
										<span><b>' . htmlspecialchars($sp['title']) . '</b> &mdash; <span class="sp-code-pill">' . htmlspecialchars($sp['words']) . '</span></span>
										<span class="sp-spell-meta">' . htmlspecialchars($sp['meta']) . '</span>
									</div>
									<div style="font-size:11px;">' . htmlspecialchars($sp['desc']) . '</div>
								</div>';
		}
		$main_content .= '
							</div>
						</div>';
	}

	$main_content .= '
					</div>
				</div>';
	$firstPane = false;
}

$main_content .= '
			</div>
		</div>
	</div>

	<!-- ABA 2: JORNADA & ARENAS INSTANCIADAS -->
	<div class="sp-section" data-sp-section="journey">
		<div class="sp-card">
			<div class="sp-card-header">Jornada da Ascensão &mdash; Passo a Passo e Arenas Exclusivas</div>
			<div class="sp-card-body">
				<div class="sp-steps-grid">
					<div class="sp-step-box">
						<span class="sp-step-num">Passo 1</span>
						<h4>Converse com Archon Aurelius</h4>
						<p>Alcance o <b>Nível 400+</b> com promoção tradicional ativa (<i>Master Sorcerer, Elder Druid, Royal Paladin ou Elite Knight</i>). Vá até a sacada protegida de Thais (<code>32342, 32269, 6</code>) e diga <span class="sp-code-pill">hi</span> &rarr; <span class="sp-code-pill">mission</span> &rarr; <span class="sp-code-pill">yes</span>.</p>
					</div>
					<div class="sp-step-box">
						<div class="sp-step-sprite"><img src="./images/items/9942.gif" width="32" height="32" alt="Cristal da Provação" title="Cristal da Provação"></div>
						<span class="sp-step-num">Passo 2</span>
						<h4>Prova dos Ecos (20 Abates)</h4>
						<p>Abata <b>20 criaturas de alto escalão</b> (<i>Demons, Hellhounds, Juggernauts, Grim Reapers, Furies, Vexclaws, Grimeleeches, Hellflayers, Frazzlemaws, Guzzlemaws, Asuras, Dark Torturers, Drakens</i> e similares) e volte ao NPC falando <span class="sp-code-pill">mission</span> ou <span class="sp-code-pill">crystal</span>.</p>
					</div>
					<div class="sp-step-box">
						<div class="sp-step-sprite"><img src="./images/items/9980.gif" width="32" height="32" alt="Selo da Ascensão" title="Selo da Ascensão"></div>
						<span class="sp-step-num">Passo 3</span>
						<h4>Arena Solo &amp; Juramento Final</h4>
						<p>Use o <b>Cristal da Provação</b> (fora de combate/PZ Lock) para entrar na <b>arena instanciada da sua classe</b> por até 5 minutos. Vença o guardião para receber o <b>Selo da Ascensão</b> e diga <span class="sp-code-pill">seal</span> ou <span class="sp-code-pill">choose</span> no NPC para abrir a janela de escolha irreversível!</p>
					</div>
				</div>

				<h4 style="margin: 12px 0 4px 0; color:#3b2514;">Arenas &amp; Guardiões por Vocação</h4>
				<p style="margin:0 0 6px 0; font-size:11.5px; color:#4f3620;">Cada jogador entra em sua própria <b>instância privada dinâmica</b>: vários jogadores podem enfrentar seus chefes ao mesmo tempo sem interferência ou fila.</p>
				<table class="sp-table">
					<thead>
						<tr>
							<th width="18%">Vocação</th>
							<th width="20%">Arena Instanciada</th>
							<th width="26%">Guardião da Provação</th>
							<th>Terreno &amp; Dinâmica da Luta</th>
						</tr>
					</thead>
					<tbody>';

foreach($lineages as $lin)
{
	$main_content .= '
						<tr>
							<td><b>' . htmlspecialchars($lin['parent']) . '</b></td>
							<td>' . htmlspecialchars($lin['arena']) . '</td>
							<td><b>' . htmlspecialchars($lin['boss']) . '</b></td>
							<td>' . htmlspecialchars($lin['arenaDesc']) . '</td>
						</tr>';
}

$main_content .= '
					</tbody>
				</table>

				<div class="sp-tips-grid">
					<div class="sp-feature-box">
						<h4>Regras da Arena &amp; Derrota</h4>
						<p>O duelo dura no máximo <b>5 minutos (300s)</b> e o cristal tem recarga de <b>60s</b>. Morrer, desconectar durante a luta ou estourar o tempo conta como derrota: você retorna ao templo e precisa pedir outro cristal ao NPC (sem refazer os 20 abates).</p>
					</div>
					<div class="sp-feature-box">
						<h4>Itens Vinculados (Soulbound)</h4>
						<p>O <b>Cristal da Provação</b> e o <b>Selo da Ascensão</b> pertencem exclusivamente ao personagem que os conquistou: não podem ser trocados, jogados no chão ou movidos para depot/parcel.</p>
					</div>
					<div class="sp-feature-box">
						<h4>Decisão Única e Definitiva</h4>
						<p>A janela gráfica exibida in-game ao dizer <span class="sp-code-pill">choose</span> mostra os retratos, descrições e poderes das suas duas opções. Após confirmar, a troca é <b>permanente</b>.</p>
					</div>
				</div>
			</div>
		</div>
	</div>

	<!-- ABA 3: LOCALIZAÇÃO DO NPC -->
	<div class="sp-section" data-sp-section="npc">
		<div class="sp-card">
			<div class="sp-card-header">
				<span>Onde Encontrar Archon Aurelius &mdash; Thais (32342, 32269, 6)</span>
				<span style="font-size:11px; color:#ffe299; font-weight:normal;">Protection Zone (PZ) Ativa na Sacada</span>
			</div>
			<div class="sp-card-body">
				<div class="sp-loc-grid">
					<div class="sp-loc-card">
						<div class="sp-loc-title">
							<span>NPC: Archon Aurelius</span>
							<span class="sp-loc-badge">In-Game</span>
						</div>
						<div class="sp-photo-box" data-sp-full="./images/super_promotions/archon_aurelius.png" data-sp-pixel="1" data-sp-cap="Archon Aurelius — Guardião dos Oito Caminhos (32342, 32269, 6)" onclick="spOpenPhotoBox(this)">
							<img src="./images/super_promotions/archon_aurelius.png" alt="NPC Archon Aurelius no terraço de Thais">
							<span class="sp-photo-hint">Ampliar</span>
						</div>
						<div style="font-size:11.5px;">
							Reconhecível pelo traje <b>Mage dourado e negro</b> com chapéu pontudo e cajado arcano sobre a sacada segura (<b>Protection Zone</b>).
							<div class="sp-kw-row">
								<button type="button" class="sp-copy-btn" data-copy="hi">Copiar: hi</button>
								<button type="button" class="sp-copy-btn" data-copy="mission">mission</button>
								<button type="button" class="sp-copy-btn" data-copy="crystal">crystal</button>
								<button type="button" class="sp-copy-btn" data-copy="seal">seal</button>
								<button type="button" class="sp-copy-btn" data-copy="choose">choose</button>
								<button type="button" class="sp-copy-btn" data-copy="paths">paths</button>
							</div>
						</div>
					</div>
					<div class="sp-loc-card">
						<div class="sp-loc-title">
							<span>Terraço Sul de Thais</span>
							<span class="sp-loc-badge">32342, 32269, 6</span>
						</div>
						<div class="sp-photo-box" data-sp-full="./images/super_promotions/archon_local.png" data-sp-pixel="1" data-sp-cap="Local de Archon Aurelius em Thais — Entrada z=7, Escada +1 e Terraço PZ z=6 (32342, 32269, 6)" onclick="spOpenPhotoBox(this)">
							<img src="./images/super_promotions/archon_local.png" alt="Foto do local de Archon Aurelius em Thais (32342, 32269, 6)">
							<span class="sp-photo-hint">Ampliar</span>
						</div>
						<div style="font-size:11.5px;">
							Archon Aurelius aguarda na sacada elevada de piso quadriculado (<code>z=6</code>):
							<ol style="margin:4px 0 0 16px; padding:0;">
								<li>No térreo (<code>z=7</code>), entre pelo <b>arco de pedra</b> próximo à <b>Caixa de Correio (Mailbox)</b>.</li>
								<li>Suba a escada interna (<code>32344, 32265, 7</code>) para o 2º piso.</li>
								<li>Atravesse a porta para oeste até a sacada protegida (<code>32342, 32269, 6</code>).</li>
							</ol>
						</div>
					</div>
					<div class="sp-loc-card">
						<div class="sp-loc-title">
							<span>Rota a partir do Templo</span>
							<span class="sp-loc-badge">Mini-Mapa Thais</span>
						</div>
						<div class="sp-photo-box" data-sp-full="./images/super_promotions/archon_minimap.png" data-sp-pixel="1" data-sp-cap="Rota pelo mapa do Templo de Thais até Archon Aurelius (32342, 32269, 6)" onclick="spOpenPhotoBox(this)">
							<img src="./images/super_promotions/archon_minimap.png" alt="Mini-mapa da rota entre o Templo de Thais e Archon Aurelius">
							<span class="sp-photo-hint">Ampliar</span>
						</div>
						<div style="font-size:11.5px;">
							Saindo pela porta norte do <b>Templo de Thais</b>, siga a oeste até a primeira passagem entre as casas, desça pela viela gramada ao sul até o cruzamento do Correio e entre pelo arco.<br><br>
							<span style="color:#5a2800;"><b>Dica:</b></span> Pontos amarelos marcam o térreo (<code>z=7</code>) e cianos indicam o terraço (<code>z=6</code>).
						</div>
					</div>
				</div>
			</div>
		</div>
	</div>

	<!-- ABA 4: AFINIDADE OCULTA -->
	<div class="sp-section" data-sp-section="affinity">
		<div class="sp-card">
			<div class="sp-card-header">Segredo In-Game &mdash; Sistema de Afinidade Oculta de Itens</div>
			<div class="sp-card-body">
				<p style="margin-top:0;"><b>Nem todo poder está visível na superfície dos equipamentos...</b> Diversas peças clássicas e lendárias guardam uma <b>Afinidade Oculta</b> adormecida em todos os slots equipáveis.</p>

				<div class="sp-tips-grid">
					<div class="sp-feature-box">
						<h4>Revelado apenas no Look</h4>
						<p>Jogadores tradicionais enxergam apenas a descrição comum do equipamento. Somente quem já conquistou uma Super Promoção passa a ver os selos <span class="sp-code-pill">[Afinidade Oculta]</span> despertados no jogo.</p>
					</div>
					<div class="sp-feature-box">
						<h4>Poderes Exclusivos (Sem Repetição)</h4>
						<p>Cada uma das 8 Super Classes libera efeitos próprios e únicos — como bônus de atributos, críticos, drenagens, amplificação elemental, execução, cura ou reflexão sagrada.</p>
					</div>
					<div class="sp-feature-box">
						<h4>Ressonância Dupla</h4>
						<p>Um mesmo item pode despertar poderes completamente diferentes dependendo de qual Super Classe o equipa.</p>
					</div>
				</div>

				<div class="sp-mystery-grid">
					<div class="sp-mystery-slot"><img src="./images/items/22400.gif" alt="Armas"><span class="sp-mystery-q">Armas ???</span></div>
					<div class="sp-mystery-slot"><img src="./images/items/22424.gif" alt="Escudos e Tomos"><span class="sp-mystery-q">Escudos/Tomos ???</span></div>
					<div class="sp-mystery-slot"><img src="./images/items/22418.gif" alt="Arcos e Munição"><span class="sp-mystery-q">Arcos/Munição ???</span></div>
					<div class="sp-mystery-slot"><img src="./images/items/6132.gif" alt="Armaduras e Botas"><span class="sp-mystery-q">Armaduras/Botas ???</span></div>
					<div class="sp-mystery-slot"><img src="./images/items/18408.gif" alt="Anéis e Amuletos"><span class="sp-mystery-q">Anéis/Amuletos ???</span></div>
					<div class="sp-mystery-slot"><img src="./images/items/2365.gif" alt="Mochilas"><span class="sp-mystery-q">Mochilas ???</span></div>
				</div>

				
				<div style="margin-top:14px; background:#fbf2e3; border:1px solid #c3a47c; border-radius:6px; padding:10px 12px;">
					<h4 style="margin:0 0 6px 0; color:#3b2514;">Poções Exclusivas de Super Promoção &amp; Comando <code>!hotbar</code></h4>
					<p style="margin:0 0 6px 0; font-size:11.5px; color:#4f3620;">Vendidas nos principais NPCs de poções das cidades (Thais, Edron, Venore, Darashia, Carlin, Kazordoon, Yalahar, etc.) e bloqueadas para classes comuns:</p>
					<ul style="margin:0 0 6px 18px; padding:0; font-size:11.5px; color:#4f3620;">
						<li><b>Ascended Crimson Elixir</b> (<i>Super Knights, Lvl 400+, 820 gp</i>): restaura 1250–1550 HP e 200–260 Mana.</li>
						<li><b>Ascended Arcane Phial</b> (<i>Super Sorcerers &amp; Druids, Lvl 400+, 620 gp</i>): restaura 680–840 Mana.</li>
						<li><b>Ascended Spirit Draught</b> (<i>Super Paladins, Lvl 400+, 640 gp</i>): restaura 620–780 HP e 260–360 Mana.</li>
						<li><b>Sovereign Rejuvenation Elixir</b> (<i>Todas as Super Classes, Lvl 450+, 1650 gp, CD 12s</i>): restaura 1050–1300 HP, 550–700 Mana, dissipa veneno/fogo/energia/sangramento/maldição e concede +6s de regeneração bônus.</li>
					</ul>
					<p style="margin:0; font-size:11px; color:#5a2800;"><b>Dica In-Game:</b> Digite <span class="sp-code-pill">!hotbar</span> para limpar completamente a action bar e preencher automaticamente com as poções e magias desbloqueadas para o seu level e Super Classe.</p>
				</div>

				<div style="text-align:center; margin-top:12px;">
					<a href="?subtopic=hidden_affinities" class="sp-cta-btn">Ver Catálogo de Itens &amp; Classes Compatíveis (Sem Spoilers) &rarr;</a>
				</div>
			</div>
		</div>
	</div>
</div>

<div id="spLightbox" class="sp-lightbox" onclick="spCloseLightbox(event)" role="dialog" aria-modal="true" aria-label="Visualização ampliada">
	<div class="sp-lightbox-inner" onclick="event.stopPropagation()">
		<img id="spLightboxImg" src="" alt="">
		<div id="spLightboxCap" class="sp-lightbox-cap"></div>
		<div style="margin-top:6px; font-size:10px; color:#d4c0a1;">Clique fora da imagem ou pressione <code>ESC</code> para fechar</div>
	</div>
</div>

<script type="text/javascript">
function spActivateMainTab(tabName) {
	var btns = document.querySelectorAll(".sp-tab-btn[data-sp-main]");
	var secs = document.querySelectorAll(".sp-section[data-sp-section]");
	for (var i = 0; i < btns.length; i++) {
		btns[i].classList.toggle("active", btns[i].getAttribute("data-sp-main") === tabName);
	}
	for (var j = 0; j < secs.length; j++) {
		if (tabName === "all") {
			secs[j].classList.add("active");
		} else {
			secs[j].classList.toggle("active", secs[j].getAttribute("data-sp-section") === tabName);
		}
	}
}
function spSelectLineage(key) {
	var btns = document.querySelectorAll(".sp-lin-btn[data-sp-tab]");
	var panes = document.querySelectorAll(".sp-lineage-pane[data-sp-pane]");
	for (var i = 0; i < btns.length; i++) {
		btns[i].classList.toggle("is-active", btns[i].getAttribute("data-sp-tab") === key);
	}
	for (var j = 0; j < panes.length; j++) {
		var match = (key === "all" || panes[j].getAttribute("data-sp-pane") === key);
		panes[j].classList.toggle("is-active", match);
	}
}
function spJumpToClass(lineageKey, elementId) {
	spActivateMainTab("classes");
	spSelectLineage(lineageKey);
	var el = document.getElementById(elementId);
	if (el && el.scrollIntoView) {
		el.scrollIntoView({ behavior: "smooth", block: "center" });
	}
}
function spOpenPhotoBox(el) {
	if (!el) return;
	var src = el.getAttribute("data-sp-full") || "";
	var caption = el.getAttribute("data-sp-cap") || "";
	var isPixel = el.getAttribute("data-sp-pixel") === "1";
	spOpenLightbox(src, caption, isPixel);
}
function spOpenLightbox(src, caption, isPixel) {
	var box = document.getElementById("spLightbox");
	var img = document.getElementById("spLightboxImg");
	var cap = document.getElementById("spLightboxCap");
	if (!box || !img || !cap) return;
	img.src = src;
	img.alt = caption || "";
	img.classList.toggle("is-pixel", !!isPixel);
	cap.textContent = caption || "";
	box.classList.add("is-open");
}
function spCloseLightbox() {
	var box = document.getElementById("spLightbox");
	if (box) box.classList.remove("is-open");
}
(function() {
	document.querySelectorAll(".sp-tab-btn[data-sp-main]").forEach(function(btn) {
		btn.addEventListener("click", function() {
			spActivateMainTab(btn.getAttribute("data-sp-main"));
		});
	});
	document.querySelectorAll(".sp-copy-btn[data-copy]").forEach(function(btn) {
		btn.addEventListener("click", function() {
			var text = btn.getAttribute("data-copy") || "";
			if (!text) return;
			function showCopied() {
				var orig = btn.textContent;
				btn.textContent = "Copiado!";
				btn.classList.add("copied");
				setTimeout(function() {
					btn.textContent = orig;
					btn.classList.remove("copied");
				}, 1400);
			}
			if (navigator.clipboard && navigator.clipboard.writeText) {
				navigator.clipboard.writeText(text).then(showCopied).catch(showCopied);
			} else {
				var ta = document.createElement("textarea");
				ta.value = text;
				document.body.appendChild(ta);
				ta.select();
				try { document.execCommand("copy"); } catch (e) {}
				document.body.removeChild(ta);
				showCopied();
			}
		});
	});
	document.addEventListener("keydown", function(ev) {
		if (ev.key === "Escape") spCloseLightbox();
	});

	// Deep link support from Home (e.g. ?subtopic=super_promotions&lineage=druid#class-13 or #journey)
	var params = new URLSearchParams(window.location.search || "");
	var linParam = params.get("lineage");
	var tabParam = params.get("tab");
	if (tabParam) {
		spActivateMainTab(tabParam);
	}
	if (linParam) {
		spActivateMainTab("classes");
		spSelectLineage(linParam);
	}
	if (window.location.hash) {
		var h = window.location.hash.replace("#", "");
		if (h === "journey" || h === "npc" || h === "affinity" || h === "all" || h === "classes") {
			spActivateMainTab(h);
		} else if (h.indexOf("class-") === 0) {
			var cid = parseInt(h.replace("class-", ""), 10);
			var linMap = {11:"sorcerer",12:"sorcerer",13:"druid",14:"druid",15:"paladin",16:"paladin",17:"knight",18:"knight"};
			if (linMap[cid]) {
				spActivateMainTab("classes");
				spSelectLineage(linMap[cid]);
				var target = document.getElementById(h);
				if (target && target.scrollIntoView) {
					setTimeout(function() { target.scrollIntoView({ behavior: "smooth", block: "center" }); }, 60);
				}
			}
		}
	}
})();
</script>
';
?>
