<?php
if(!defined('INITIALIZED'))
	exit;

// Contagem ao vivo de jogadores super promovidos no servidor
$ascendedCounts = array(
	11 => 0, 12 => 0, 13 => 0, 14 => 0,
	15 => 0, 16 => 0, 17 => 0, 18 => 0,
	19 => 0, 22 => 0, 23 => 0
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
			'WHERE p.deleted = 0 AND p.group_id <= 1 AND (p.vocation BETWEEN 11 AND 19 OR p.vocation IN (22, 23)) ' .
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
		'tagline' => 'Linhagem com 3 especializações elementais puras: Fogo & Rastro de Brasas (Inferno), Death & Entropia (Void) ou Energy & Cadeia Voltaica (Tempest).',
		'arena' => 'Arena Arcana',
		'boss' => 'Ascension Archon Pyrovox',
		'arenaDesc' => 'Piso de mármore escuro com 4 pilares arcanos para posicionamento e kiting mágico.',
		'classes' => array(
			array(
				'id' => 11,
				'name' => 'Inferno Sorcerer',
				'archetype' => 'Piromante da Forja Solar',
				'poseTag' => 'Fogo Puro • Calor (0–5) & Rastro de Brasas',
				'color' => '#b83b1d',
				'art' => './images/super_promotions/class_art_11.jpg',
				'previewGif' => './images/superpromotions/preview_11.gif',
				'outfitName' => 'Inferno Sorcerer (Outfits #1229 M / #1230 F)',
				'auraName' => 'Aura Solar Incandescente (Anel de Brasas & Chamas)',
				'artAlt' => 'Concept art do Inferno Sorcerer conjurando plasma e chamas',
				'summary' => 'Piromante 100% Fogo/Solar que acumula Calor Arcano (0–5), deixa zonas pulsantes de Rastro de Brasas no solo e rompe imunes a Fogo via Plasma Solar.',
				'extractionLore' => 'Sua chama solar superaquece a têmpera adormecida de varinhas, tomos e relíquias clássicas, extraindo poder ígneo e crítico onde magos comuns só veem brasas frias.',
				'stats' => array(
					'Dano Burst' => 95,
					'Sobrevivência' => 54,
					'Sustentação' => 76,
					'Controle' => 68,
					'Mobilidade' => 80
				),
				'gains' => 'HP +7/lvl &bull; Mana +35/lvl &bull; Cap +12/lvl &bull; AtkSpeed 1380ms &bull; Speed 240 &bull; Mana Regen +55/s &bull; Def 1.04x',
				'passive' => 'Passiva & Mecânica: +10% Fire, +3% Crit Chance, Rastro de Brasas em solo e +6% dano em DoTs (+1,5% por carga de Calor, +7% sob Queimadura/Escaldar).',
				'substitutions' => 'Expurgadas Energy/Death/Ice base -> 9 Solares: Solar Spark, Solar Scorch, Solar Beam, Magma Beam, Pyroclastic Wave, Solar Flare, Ember Brand, Plasma Cataclysm e Pyre Burst.',
				'immunity' => 'Quebra de Imunidade (Plasma Solar — Magias Exclusivas): Apenas nas novas magias da Super Classe, golpes bloqueados por imunidade/alta resistência a Fogo (>=85%) convertem automaticamente para Energy (~58%) ou Plasma Verdadeiro (~55%). Magias clássicas, runas e ataques básicos seguem as imunidades normais.',
				'spells' => array(
					array('words' => 'exevo ignis', 'title' => 'Ignis Lance', 'meta' => 'Lvl 400 | Mana 210 | CD 4s | Premium', 'desc' => 'Lança solar em linha (4 tiles) aplicando Queimadura contínua e +1 Calor Arcano.'),
					array('words' => 'exori gran ignis', 'title' => 'Blazing Tether', 'meta' => 'Lvl 420 | Mana 280 | CD 6s | Range 6 | Nova!', 'desc' => 'Elo Solar 100% Fire no alvo: amplia Queimadura, gera +1–2 Calor Arcano e converte contra alvos resistentes a Fogo.'),
					array('words' => 'exevo max flam', 'title' => 'Infernal Cataclysm', 'meta' => 'Lvl 440 | Mana 720 | CD 12s | Premium', 'desc' => 'Explosão 3x3 de Fogo (+5% por carga de Calor, até +25%) com Queimadura Solar.'),
					array('words' => 'utamo gran flam', 'title' => 'Solar Overdrive', 'meta' => 'Lvl 470 | Mana 400 | CD 40s | Premium', 'desc' => 'Postura única (12s): +9 ML, +8% Crit Chance, +12% Crit Damage e dobra geração de Calor (-8% def física).'),
					array('words' => 'exevo meteor flam', 'title' => 'Cinder Meteor', 'meta' => 'Lvl 515 | Mana 680 | Soul 3 | CD 14s | Range 6', 'desc' => 'Meteoro 2x2 no alvo criando Rastro de Brasas pulsante no chão.'),
					array('words' => 'exori detonate flam', 'title' => 'Thermal Rupture', 'meta' => 'Lvl 560 | Mana 500 | Soul 3 | CD 12s | Premium', 'desc' => 'Consome Calor Arcano (0–5): explode em 3x3, deixa Rastro de Brasas (com 3+ cargas) e aplica Escaldar (+8% vs imunes).'),
					array('words' => 'exevo ultimas flam', 'title' => 'Supernova Apocalypse', 'meta' => 'Lvl 610 | Mana 1260 | Soul 8 | CD 32s | Premium', 'desc' => 'Cataclismo supremo 5x5 em dupla onda (Fire 5x5 + descarga Energy 3x3; bloqueada em War UE).')
				)
			),
			array(
				'id' => 12,
				'name' => 'Void Sorcerer',
				'archetype' => 'Tecelão do Vazio',
				'poseTag' => 'Death Puro • Entropia (0–5) & Mana Shield',
				'color' => '#6b3fa0',
				'art' => './images/super_promotions/class_art_12.jpg',
				'previewGif' => './images/superpromotions/preview_12.gif',
				'outfitName' => 'Void Sorcerer (Outfits #1231 M / #1232 F)',
				'auraName' => 'Aura do Horizonte de Eventos (Vórtice Violeta Orbital)',
				'artAlt' => 'Concept art do Void Sorcerer conjurando singularidade',
				'summary' => 'Tecelão dimensional 100% Death/Vazio que acumula Entropia (0–5), atrai hordas em singularidades, salta pelo espaço e amplifica seu Mana Shield.',
				'extractionLore' => 'Afinado às fendas entre Death e Energy, lê as fraturas invisíveis de equipamentos antigos para extrair sifão, proteção de mana e ressonância sombria.',
				'stats' => array(
					'Dano Burst' => 86,
					'Sobrevivência' => 84,
					'Sustentação' => 94,
					'Controle' => 88,
					'Mobilidade' => 84
				),
				'gains' => 'HP +9/lvl &bull; Mana +34/lvl &bull; Cap +12/lvl &bull; AtkSpeed 1400ms &bull; Speed 235 &bull; Def 1.10x &bull; Armor 1.08x',
				'passive' => 'Passiva & Mecânica: +10% Death, +3% Sifão de Mana, +12% Mana Shield e acúmulo de Entropia (0–5) amplificando detonações e retorno de mana.',
				'substitutions' => 'Expurgadas Fire/Energy/Ice base -> 10 Abissais Death: Shadow Spark, Strong Death Strike, Ultimate Death Strike, Shadow Lash, Shadow Wave, Abyssal Wave, Void Beam, Great Void Beam, Abyssal Oblivion e Shadow Blast.',
				'immunity' => 'Quebra de Imunidade (Ressonância Dual — Magias Exclusivas): Apenas nas novas magias da Super Classe, o motor converte automaticamente Death<->Energy (~58%) ou Vazio (~55%) contra imunes. Magias clássicas, runas e ataques básicos seguem as imunidades normais.',
				'spells' => array(
					array('words' => 'exori umbra', 'title' => 'Rift Bolt', 'meta' => 'Lvl 400 | Mana 195 | CD 4s | Range 6', 'desc' => 'Projétil Death puro gerando +1 Entropia, Selo Entrópico (6s) e retorno de mana.'),
					array('words' => 'utani umbra', 'title' => 'Void Step', 'meta' => 'Lvl 420 | Mana 260 | CD 14s | Suporte | Nova!', 'desc' => 'Salto dimensional com pulso Death (-25% slow PvP / -35% PvE), +1 Entropia e Haste.'),
					array('words' => 'exevo max mort', 'title' => 'Abyssal Singularity', 'meta' => 'Lvl 445 | Mana 700 | CD 12s | Range 6', 'desc' => 'Vórtice 3x3 que puxa monstros não-boss ao centro, amaldiçoa e aplica Selos Entrópicos.'),
					array('words' => 'utamo gran vita', 'title' => 'Aegis of the Void', 'meta' => 'Lvl 475 | Mana 420 | CD 40s | Suporte', 'desc' => 'Postura única (12s): -15% dano sofrido, +7% Mana Leech, +60 Speed e Barreira por Mana Máxima.'),
					array('words' => 'exevo umbra lux', 'title' => 'Entropic Collapse', 'meta' => 'Lvl 515 | Mana 440 | Soul 3 | CD 10s | Direcional', 'desc' => 'Feixe Death 7-tile que consome Entropia (0–5) para detonar Selos e recuperar mana.'),
					array('words' => 'exevo drain mort', 'title' => 'Soul Devourer', 'meta' => 'Lvl 560 | Mana 740 | Soul 4 | CD 16s | Range 6', 'desc' => 'Implosão 2x2 drenando até 5 alvos para restaurar Mana e HP com segurança.'),
					array('words' => 'exevo ultimas mort', 'title' => 'Cosmic Eclipse', 'meta' => 'Lvl 610 | Mana 1260 | Soul 8 | CD 34s | Premium', 'desc' => 'Eclipse 5x5 duplo 100% Death (-25% PvP / -35% PvE slow) + eco abissal 3x3.')
				)
			),
			array(
				'id' => 19,
				'name' => 'Tempest Sorcerer',
				'archetype' => 'Senhor da Tormenta',
				'poseTag' => 'Energy Puro • Cargas (0–4) & Cadeia Voltaica',
				'color' => '#0ea5e9',
				'art' => './images/super_promotions/class_art_19.jpg',
				'previewGif' => './images/superpromotions/preview_19.gif',
				'outfitName' => 'Tempest Sorcerer (Outfits #1245 M / #1246 F)',
				'auraName' => 'Aura Tempestade Arcana (Anel Ciano & Raios Orbitais)',
				'artAlt' => 'Concept art do Tempest Sorcerer canalizando relâmpagos em arco',
				'summary' => 'Nascido para preservar e elevar a maestria elétrica de Master Sorcerer: acumula Cargas Tempestade (0–4), dispara Cadeia Voltaica entre alvos e sobrecarrega escudos.',
				'extractionLore' => 'Canaliza relâmpagos através de varinhas, spellbooks e relíquias clássicas compatíveis, despertando velocidade de conjuração, crítico elétrico e recarga de mana.',
				'stats' => array(
					'Dano Burst' => 92,
					'Sobrevivência' => 62,
					'Sustentação' => 80,
					'Controle' => 76,
					'Mobilidade' => 96
				),
				'gains' => 'HP +7/lvl &bull; Mana +36/lvl &bull; Cap +12/lvl &bull; AtkSpeed 1340ms &bull; Speed 248 &bull; Mana Regen +58/s &bull; Def 1.05x',
				'passive' => 'Passiva & Mecânica: +10% Energy, +10 Speed base, Cadeia Voltaica saltando entre até 4 inimigos (com teto PvP e sem loops) e acúmulo de Cargas Tempestade (0–4).',
				'substitutions' => 'Expurgadas Fire/Death/Earth base -> 4 Elétricas: Arc Strike, Stormsurge Wave, Static Coil e Arcana Tempest (mantendo todo o arsenal Energy tradicional).',
				'immunity' => 'Quebra de Imunidade (Arco Voltaico — Magias Exclusivas): Nas 7 magias endgame (400+) de Tempest Sorcerer, alvos imunes a Energy sofrem conversão automática para Fire/Verdadeiro (~58%). Magias clássicas, runas e ataques básicos seguem imunidades normais.',
				'spells' => array(
					array('words' => 'exori fulgur', 'title' => 'Volt Bolt', 'meta' => 'Lvl 400 | Mana 190 | CD 4s | Range 6 | Nova!', 'desc' => 'Raio de precisão que gera +1 Carga Tempestade (máx. 4) e ativa Cadeia Voltaica.'),
					array('words' => 'utani fulgur', 'title' => 'Gale Step', 'meta' => 'Lvl 420 | Mana 250 | CD 14s | Suporte | Nova!', 'desc' => 'Arranque tempestuoso: libera pulso -25% slow, +Haste e +1 Carga Tempestade.'),
					array('words' => 'exevo max vis', 'title' => 'Thunderstorm Vortex', 'meta' => 'Lvl 445 | Mana 700 | CD 12s | Range 6 | Nova!', 'desc' => 'Vórtice elétrico 3x3 que atinge o grupo inteiro e concede +1 Carga Tempestade.'),
					array('words' => 'utamo gran vis', 'title' => 'Static Barrier', 'meta' => 'Lvl 475 | Mana 410 | CD 40s | Suporte | Nova!', 'desc' => 'Postura única (12s): +9 ML, +80 Speed, +7% Crit Dmg e Barreira Estática.'),
					array('words' => 'exevo fulgur lux', 'title' => 'Ion Railbeam', 'meta' => 'Lvl 515 | Mana 460 | CD 10s | Direcional | Nova!', 'desc' => 'Feixe iônico 7-tile que consome Cargas Tempestade para arcos extras e redução de defesa.'),
					array('words' => 'exevo chain vis', 'title' => 'Arc Overload', 'meta' => 'Lvl 560 | Mana 750 | Soul 4 | CD 14s | Cadeia | Nova!', 'desc' => 'Dispara Cadeia Voltaica saltando por até 4 alvos próximos com quebra de imunidade.'),
					array('words' => 'exevo ultimas vis', 'title' => 'Maelstrom Apocalypse', 'meta' => 'Lvl 610 | Mana 1260 | Soul 8 | CD 32s | Premium | Nova!', 'desc' => 'Maelstrom 5x5 duplo de energia pura com descargas em cadeia.')
				)
			)
		)
	),
	'druid' => array(
		'label' => 'Druid',
		'parent' => 'Elder Druid',
		'image' => './images/vocations/druid.png',
		'accent' => '#2e7d32',
		'tagline' => 'Escolha entre plantar Brotos de Gaia e corroer imunes com Esporos ou cristalizar hordas para estilhaços Físicos no Frost.',
		'arena' => 'Arena da Natureza',
		'boss' => 'Ascension Elder Sylvanor',
		'arenaDesc' => 'Clareira de pedra e grama antiga com 4 árvores protetoras como cobertura tática.',
		'classes' => array(
			array(
				'id' => 13,
				'name' => 'Terra Druid',
				'archetype' => 'Guardião Simbiótico',
				'poseTag' => 'Broto de Gaia (8s) • Esporos Corrosivos',
				'color' => '#2e7d32',
				'art' => './images/super_promotions/class_art_13.jpg',
				'previewGif' => './images/superpromotions/preview_13.gif',
				'outfitName' => 'Terra Druid (Outfits #1233 M / #1234 F)',
				'auraName' => 'Aura Simbiótica de Gaia (Folhas Esmeralda & Pólen)',
				'artAlt' => 'Concept art do Terra Druid com cajado de esmeralda',
				'summary' => 'Portador da semente da Árvore-Mundo: planta Brotos de Gaia pulsantes (8s), purifica debuffs em grupo e corrói imunidades a Terra com Esporos.',
				'extractionLore' => 'Pela simbiose com Gaia, desperta a seiva primordial selada em cajados e vestes clássicas, extraindo vigor, cura amplificada e esporos corrosivos.',
				'stats' => array(
					'Dano Burst' => 78,
					'Sobrevivência' => 86,
					'Sustentação' => 98,
					'Controle' => 90,
					'Mobilidade' => 78
				),
				'gains' => 'HP +9/lvl &bull; Mana +34/lvl &bull; Cap +13/lvl &bull; AtkSpeed 1420ms &bull; Speed 235 &bull; Regen 42 HP / 58 Mana &bull; Def 1.12x',
				'passive' => 'Passiva & Mecânica (Viabilidade Solo Healer): +14% potência em Curas, +8% Earth e Sobrecura Simbiótica (excesso de cura vira Refluxo Vital: Escudo + Espinhos em monstros).',
				'substitutions' => 'Expurgadas Ice/Energy base -> 5 Silvestres: Verdant Spark, Briar Strike, Verdant Surge, Rootbind Wave e Pollen Tempest.',
				'immunity' => 'Quebra de Imunidade (Esporos Corrosivos — Magias Exclusivas): Apenas nas novas magias da Super Classe, alvos imunes a Terra recebem conversão Física/Verdadeira (~58% / ~55%) + Esporos Corrosivos. Magias clássicas, runas e ataques básicos seguem as imunidades normais.',
				'spells' => array(
					array('words' => 'exori silva', 'title' => 'Thorn Pierce', 'meta' => 'Lvl 400 | Mana 190 | CD 4s | Range 6', 'desc' => 'Espinhos Earth com veneno escalado por ML, Esporos Corrosivos e autocura no impacto.'),
					array('words' => 'exura max sio', 'title' => 'Sanctuary Bloom', 'meta' => 'Lvl 425 | Mana 560 | CD 11s | Cura', 'desc' => 'Cura 3x3 em grupo que purifica veneno, fogo, energia, sangramento, maldição e paralisia + HoT 6s.'),
					array('words' => 'exevo silva hur', 'title' => 'Bramble Wave', 'meta' => 'Lvl 460 | Mana 370 | CD 9s | Direcional', 'desc' => 'Onda frontal de espinhos que aplica -45% slow em monstros e espalha Esporos Corrosivos.'),
					array('words' => 'utevo silva', 'title' => 'Grove Totem', 'meta' => 'Lvl 495 | Mana 520 | Soul 4 | CD 22s | Suporte', 'desc' => 'Invoca Broto de Gaia (8s) que limpa debuffs e pulsa 4x curando aliados 3x3 e ferindo monstros.'),
					array('words' => 'utamo silva', 'title' => 'Barkskin Aegis', 'meta' => 'Lvl 530 | Mana 460 | Soul 4 | CD 40s | Suporte', 'desc' => 'Postura única (12s): +7 ML, +500 Max HP, +12% Cura, +10% Earth, regen e Barreira de Casca.'),
					array('words' => 'exevo gran silva', 'title' => 'Gaia Wrath', 'meta' => 'Lvl 570 | Mana 780 | Soul 5 | CD 16s | Premium', 'desc' => 'Erupção Earth 3x3 que detona venenos/Esporos ativos e restaura 8% do HP máximo.'),
					array('words' => 'exevo ultimas tera', 'title' => 'Worldtree Cataclysm', 'meta' => 'Lvl 610 | Mana 1250 | Soul 8 | CD 34s | Premium', 'desc' => 'Cataclismo 5x5 Earth + Esporos e grande onda restauradora em aliados da party.')
				)
			),
			array(
				'id' => 14,
				'name' => 'Frost Druid',
				'archetype' => 'Soberano Criogênico',
				'poseTag' => 'Cristalização (1–3) • Estilhaço & Espelho',
				'color' => '#0277bd',
				'art' => './images/super_promotions/class_art_14.jpg',
				'previewGif' => './images/superpromotions/preview_14.gif',
				'outfitName' => 'Frost Druid (Outfits #1235 M / #1236 F)',
				'auraName' => 'Aura Permafrost (Cristais Hexagonais Ciano)',
				'artAlt' => 'Concept art do Frost Druid conjurando estilhaços glaciais',
				'summary' => 'Especialista ofensivo de Gelo que acumula Cristalização (1–3), defende-se com Espelho Permafrost reativo e estilhaça presas em dano Físico Cinético.',
				'extractionLore' => 'Cristaliza a essência latente de relíquias antigas sob frio absoluto, extraindo velocidade, foco glacial e estilhaços inacessíveis a druidas tradicionais.',
				'stats' => array(
					'Dano Burst' => 92,
					'Sobrevivência' => 68,
					'Sustentação' => 76,
					'Controle' => 90,
					'Mobilidade' => 94
				),
				'gains' => 'HP +7/lvl &bull; Mana +35/lvl &bull; Cap +12/lvl &bull; AtkSpeed 1360ms &bull; Speed 245 &bull; Mana Regen +54/s &bull; Def 1.05x',
				'passive' => 'Passiva & Mecânica: +10% Ice, +10 Speed base, Espelho Permafrost (2 cargas reativas / 5s) e Estilhaço Cinético (+70 Mana) ao 3º acúmulo de Cristalização.',
				'substitutions' => 'Expurgadas Earth/Poison/Fire base -> 7 Criogênicas: Frost Spark, Frostbite Strike, Shatter Spike, Glacial Rupture, Blizzard Wave, Permafrost Wrath e Frostburn.',
				'immunity' => 'Quebra de Imunidade (Estilhaço Cinético — Magias Exclusivas): Apenas nas novas magias de Frost (e detonações de Cristalização), alvos imunes a Gelo sofrem conversão automática Ice->Physical (~58%). Magias clássicas, runas e ataques básicos seguem as imunidades normais.',
				'spells' => array(
					array('words' => 'exori glacies', 'title' => 'Cryo Lance', 'meta' => 'Lvl 400 | Mana 185 | CD 4s | Range 6', 'desc' => 'Lança gélida que acumula Cristalização (estoura ao 3º acúmulo) e aplica -30% slow.'),
					array('words' => 'utamo glacies', 'title' => 'Permafrost Mirror', 'meta' => 'Lvl 425 | Mana 340 | CD 18s | Suporte | Nova!', 'desc' => 'Espelho gélido (5s): reduz -25% do dano sofrido, concede Barreira e gela atacantes próximos.'),
					array('words' => 'exevo glacies hur', 'title' => 'Glacial Cone', 'meta' => 'Lvl 450 | Mana 380 | CD 9s | Direcional', 'desc' => 'Cone congelante amplo que cristaliza múltiplos alvos e aplica -45% slow.'),
					array('words' => 'utani gran frigo', 'title' => 'Permafrost Surge', 'meta' => 'Lvl 480 | Mana 390 | CD 38s | Suporte', 'desc' => 'Postura única (12s): +8 ML, +6% Crit, +10% Crit Dmg, +85 Speed e remove Queimadura/Paralisia.'),
					array('words' => 'exevo max frigo', 'title' => 'Glacial Shatter', 'meta' => 'Lvl 520 | Mana 740 | Soul 4 | CD 13s | Premium', 'desc' => 'Explosão glacial 3x3 que estilhaça Cristalizados em ondas 2x2 de impacto Físico + mana.'),
					array('words' => 'exevo gran glacies', 'title' => 'Rime Cascade', 'meta' => 'Lvl 565 | Mana 790 | Soul 5 | CD 15s | Direcional', 'desc' => 'Feixe glacial 7-tile que acumula Cristalização e desacelera (-35%) em linha.'),
					array('words' => 'exevo ultimas frigo', 'title' => 'Absolute Borealis', 'meta' => 'Lvl 610 | Mana 1280 | Soul 8 | CD 34s | Premium', 'desc' => 'Nevasca 5x5 dupla (-50% slow) com Estilhaço Cinético 3x3 garantido.')
				)
			)
		)
	),
	'paladin' => array(
		'label' => 'Paladin',
		'parent' => 'Royal Paladin',
		'image' => './images/vocations/paladin.png',
		'accent' => '#b78916',
		'tagline' => 'Escolha entre escalar Dist+Arma+ML com Aljava Celestial & Selos Seráficos ou dominar a box com Cargas de Bastião (0–4).',
		'arena' => 'Arena do Horizonte',
		'boss' => 'Ascension Duelist Valkorath',
		'arenaDesc' => 'Arena ampla (9 SQMs de raio) em ladrilho claro ideal para movimentação e controle de distância.',
		'classes' => array(
			array(
				'id' => 15,
				'name' => 'Holy Paladin',
				'archetype' => 'Inquisidor Seráfico',
				'poseTag' => 'Dist+Arma+ML • Selos & Aljava',
				'color' => '#b78916',
				'art' => './images/super_promotions/class_art_15.jpg',
				'previewGif' => './images/superpromotions/preview_15.gif',
				'outfitName' => 'Holy Paladin (Outfits #1237 M / #1238 F)',
				'auraName' => 'Aura Seráfica Dourada (Estrelas Ascendentes)',
				'artAlt' => 'Concept art do Holy Paladin disparando flecha radiante',
				'summary' => 'Atirador sagrado com escala híbrida real (Distance + Ataque de Arma/Munição + ML), Selos Seráficos (1–3) e Aljava Celestial com penetração de armadura.',
				'extractionLore' => 'Com fé e precisão híbrida, extrai centelhas sagradas adormecidas em arcos, armaduras e amuletos clássicos para potencializar selos e golpes radiantes.',
				'stats' => array(
					'Dano Burst' => 94,
					'Sobrevivência' => 68,
					'Sustentação' => 78,
					'Controle' => 72,
					'Mobilidade' => 94
				),
				'gains' => 'HP +12/lvl &bull; Mana +19/lvl &bull; Cap +24/lvl &bull; AtkSpeed 1320ms &bull; Speed 245 &bull; Dist 1.22x &bull; Def 1.06x',
				'passive' => 'Passiva & Mecânica: +8% proc Holy físico, +6% dano Holy, Chuva Seráfica automática ao detonar 3 Selos Seráficos e munição santificada exclusiva.',
				'substitutions' => 'Expurgadas físicas/spear base -> 3 Sagradas: Hallowed Shot, Piercing Seraph e Conjure Sanctified Arrow (exevo con seraph).',
				'immunity' => 'Quebra de Imunidade (Luz & Munição — Magias Exclusivas): Apenas nas novas magias da Super Classe, o kit mescla Físico e Holy (Dist+Arma+ML) com conversão automática (~58%) para Fire/Physical/Holy contra imunes. Ataques básicos, runas e magias clássicas seguem as imunidades normais.',
				'spells' => array(
					array('words' => 'exori seraph con', 'title' => 'Seraphic Arrow', 'meta' => 'Lvl 400 | Mana 145 | CD 4s | Range 6', 'desc' => 'Flecha híbrida Physical+Holy (Dist+Arma+ML) que aplica +1 Selo Seráfico (máx. 3).'),
					array('words' => 'exevo max san', 'title' => 'Judgement Volley', 'meta' => 'Lvl 430 | Mana 360 | CD 9s | Premium', 'desc' => 'Saraivada 3x3 Holy que detona Selos Seráficos com burst adicional e autocura.'),
					array('words' => 'exeta gran con', 'title' => 'Celestial Quiver', 'meta' => 'Lvl 455 | Mana 220 | CD 24s | Suporte | Nova!', 'desc' => 'Repõe 100 Diamond Arrows/Spectral Bolts (ou +75 mana) e concede +8% Penetração de Armadura +6% Crit (12s).'),
					array('words' => 'utito gran san', 'title' => 'Radiant Focus', 'meta' => 'Lvl 480 | Mana 340 | CD 40s | Suporte', 'desc' => 'Postura única (10s): +16% Distance, +8% Crit, +14% Crit Dmg e +50 Speed (-15% Shield).'),
					array('words' => 'exevo lux san', 'title' => 'Luminous Cascade', 'meta' => 'Lvl 515 | Mana 290 | CD 9s | Direcional', 'desc' => 'Onda direcional sagrada que aplica Selo Seráfico nos alvos e cura o paladino.'),
					array('words' => 'exori gran san', 'title' => 'Divine Lance', 'meta' => 'Lvl 560 | Mana 330 | Soul 3 | CD 11s | Range 6', 'desc' => 'Lança de luz alcance 6 em alta potência detonando Selos Seráficos.'),
					array('words' => 'exevo ultimas san', 'title' => 'Heaven Decree', 'meta' => 'Lvl 610 | Mana 780 | Soul 7 | CD 32s | Premium', 'desc' => 'Decreto Celestial 5x5 que consome Selos próximos e cura aliados da party.')
				)
			),
			array(
				'id' => 16,
				'name' => 'Iron Paladin',
				'archetype' => 'Baluarte de Cerco',
				'poseTag' => 'Bastião (0–4) • Arma/Escudo Adaptativo',
				'color' => '#795548',
				'art' => './images/super_promotions/class_art_16.jpg',
				'previewGif' => './images/superpromotions/preview_16.gif',
				'outfitName' => 'Iron Paladin (Outfits #1239 M / #1240 F)',
				'auraName' => 'Aura Octagonal do Bastião (Runas Aço & Bronze)',
				'artAlt' => 'Concept art do Iron Paladin em postura defensiva',
				'summary' => 'Sentinela off-tank de box com armamento adaptativo (funciona com Arco, Besta ou Escudo+Lança/Arma 1H), puxão 2x2 e Cargas de Bastião (0–4) para o Canhão.',
				'extractionLore' => 'Sua disciplina de cerco desperta a têmpera oculta de escudos, lanças e peças pesadas, extraindo mitigação, firmeza e sustento que permaneciam selados.',
				'stats' => array(
					'Dano Burst' => 82,
					'Sobrevivência' => 94,
					'Sustentação' => 92,
					'Controle' => 84,
					'Mobilidade' => 76
				),
				'gains' => 'HP +14/lvl &bull; Mana +17/lvl &bull; Cap +26/lvl &bull; AtkSpeed 1380ms &bull; Speed 235 &bull; Dist 1.15x &bull; Def 1.18x &bull; Armor 1.12x',
				'passive' => 'Passiva & Mecânica: -8% dano recebido, +10% autocura, Concussão de Bastião escalada por Shielding e até +48% de dano com 4 Cargas no Bulwark Cannon.',
				'substitutions' => 'Expurgadas posturas frágeis (Sharpshooter/Swift Foot) -> 3 de Cerco: Bastion Overload, Iron March e Conjure Bastion Bolt (exevo con bastion).',
				'immunity' => 'Quebra de Imunidade (Cerco Rúnico — Magias Exclusivas): Apenas nas novas magias da Super Classe (Dist+Shield+Arma), o motor alterna/converte automaticamente entre Físico, Holy, Energy e Fire contra imunes. Ataques básicos, runas e magias clássicas seguem as imunidades normais.',
				'spells' => array(
					array('words' => 'exura max san', 'title' => 'Aegis Benediction', 'meta' => 'Lvl 400 | Mana 290 | CD 7s | Cura', 'desc' => 'Cura intensa + 100 mana, limpa debuffs, concede Barreira 6% e +1 Carga de Bastião (máx. 4).'),
					array('words' => 'exori max con', 'title' => 'Sanctified Spearstorm', 'meta' => 'Lvl 435 | Mana 195 | CD 5s | Range 5', 'desc' => 'Golpe adaptativo Physical+Holy com autocura no impacto e +1 Carga de Bastião (máx. 4).'),
					array('words' => 'exeta sentinel res', 'title' => 'Sanctified Guard', 'meta' => 'Lvl 470 | Mana 220 | CD 11s | Premium', 'desc' => 'Puxa até 4 inimigos à distância para a box 2x2, provoca (Exeta), +140 mana e +1 Bastião.'),
					array('words' => 'utamo sentinel', 'title' => 'Ironwarden Stance', 'meta' => 'Lvl 510 | Mana 350 | Soul 4 | CD 40s | Suporte', 'desc' => 'Postura única (9s): +12% Dist, +28% Shield, +600 HP, Barreira 9% e +1 Bastião (-8% speed).'),
					array('words' => 'exori bastion con', 'title' => 'Bulwark Cannon', 'meta' => 'Lvl 555 | Mana 390 | Soul 4 | CD 14s | Direcional', 'desc' => 'Feixe 5-tile (Bastion Skill) que consome todas as cargas para até +48% de dano extra.'),
					array('words' => 'exevo ultimas warden', 'title' => 'Colossus Judgement', 'meta' => 'Lvl 605 | Mana 650 | Soul 7 | CD 30s | Premium', 'desc' => 'Impacto 3x3 com -35% slow, Barreira 9%, Warden Ward (5s) e +1 Carga de Bastião.')
				)
			)
		)
	),
	'knight' => array(
		'label' => 'Knight',
		'parent' => 'Elite Knight',
		'image' => './images/vocations/knight.png',
		'accent' => '#a92222',
		'tagline' => 'Escolha entre puxar alvos para o melee com Correntes e executar feridos (Blood) ou comandar Fervor e barreiras em grupo (Templar).',
		'arena' => 'Arena de Ferro',
		'boss' => 'Ascension Juggernaut Ferronox',
		'arenaDesc' => 'Arena compacta e aberta em pedra e ferro (7 SQMs de raio), desenhada para duelo corpo a corpo justo.',
		'classes' => array(
			array(
				'id' => 17,
				'name' => 'Blood Knight',
				'archetype' => 'Carrasco Carmesim',
				'poseTag' => 'Correntes • Sacrifício & Lâmina Espectral',
				'color' => '#a92222',
				'art' => './images/super_promotions/class_art_17.jpg',
				'previewGif' => './images/superpromotions/preview_17.gif',
				'outfitName' => 'Blood Knight (Outfits #1241 M / #1242 F)',
				'auraName' => 'Aura Carmesim Sanguinária (Fendas Espirais)',
				'artAlt' => 'Concept art do Blood Knight desferindo golpe carmesim',
				'summary' => 'Carrasco de alto risco que puxa inimigos à distância com Correntes de Sangue, sacrifica frações de HP e estoura sangramentos e alvos abaixo de 40% HP.',
				'extractionLore' => 'Canaliza a própria fúria carmesim contra a forja de armas e armaduras clássicas, extraindo letalidade, execução e drenagem vital seladas ao aço comum.',
				'stats' => array(
					'Dano Burst' => 96,
					'Sobrevivência' => 70,
					'Sustentação' => 80,
					'Controle' => 80,
					'Mobilidade' => 88
				),
				'gains' => 'HP +18/lvl &bull; Mana +8/lvl &bull; Cap +28/lvl &bull; AtkSpeed 1290ms &bull; Speed 240 &bull; Melee 1.25x &bull; Def 1.10x',
				'passive' => 'Passiva & Mecânica: +10% Execução (<40% HP), +5% Life Leech físico natural e sacrifício de 5% com dreno seguro (teto PvP 450) mantendo alto risco e retorno justo.',
				'substitutions' => 'Expurgada postura defensiva Protector -> Crimson Frenzy (utito sanguis tempo).',
				'immunity' => 'Quebra de Imunidade (Lâmina Espectral — Magias Exclusivas): Apenas nas novas magias de Blood Knight, golpes contra imunes a Físico (fantasmas/espectros) convertem automaticamente para Death (~58%). Ataques básicos, runas e magias clássicas seguem as imunidades normais.',
				'spells' => array(
					array('words' => 'exori sanguis', 'title' => 'Hemorrhage Strike', 'meta' => 'Lvl 400 | Mana 150 | CD 4.5s | Range 1', 'desc' => 'Golpe brutal 1x1 com arma aplicando sangramento escalado por Melee + Level.'),
					array('words' => 'exori max', 'title' => 'Cataclysmic Cleave', 'meta' => 'Lvl 440 | Mana 300 | CD 8s | Premium', 'desc' => 'Giro 2x2 que sacrifica 4% do HP atual e detona dano extra em alvos sangrando ou <=40% HP.'),
					array('words' => 'exori sanguis res', 'title' => 'Blood Chains', 'meta' => 'Lvl 465 | Mana 210 | CD 12s | Melee | Nova!', 'desc' => 'Puxa monstros à distância (4 tiles) para o corpo-a-corpo, provoca e aplica sangramento.'),
					array('words' => 'utito sanguis', 'title' => 'Bloodlust Ascendant', 'meta' => 'Lvl 495 | Mana 330 | Soul 4 | CD 40s | Suporte', 'desc' => 'Postura única (9s): +26% Melee, +8% Crit, +12% Crit Dmg, +5% Leech (troca: +10% dano sofrido).'),
					array('words' => 'exori rush', 'title' => 'Savage Leap', 'meta' => 'Lvl 540 | Mana 240 | Soul 3 | CD 11s | Direcional', 'desc' => 'Investida frontal esmagadora concedendo explosão de +55 Speed por 3,5 segundos.'),
					array('words' => 'exori ultimas gore', 'title' => 'Carnage Apocalypse', 'meta' => 'Lvl 600 | Mana 580 | Soul 7 | CD 32s | Premium', 'desc' => 'Corte 3x3 duplo sacrificando 7% HP com drenagem vital balanceada (teto de 420 HP/cast).')
				)
			),
			array(
				'id' => 18,
				'name' => 'Templar Knight',
				'archetype' => 'Cruzado da Égide',
				'poseTag' => 'Fervor (0–5) • Aura & Cura Segura',
				'color' => '#455a64',
				'art' => './images/super_promotions/class_art_18.jpg',
				'previewGif' => './images/superpromotions/preview_18.gif',
				'outfitName' => 'Templar Knight (Outfits #1243 M / #1244 F)',
				'auraName' => 'Aura Santuário Templária (Anel Branco-Dourado & Cruzes)',
				'artAlt' => 'Concept art do Templar Knight com escudo dourado e martelo sacro',
				'summary' => 'Muralha suprema de grupo que lê a arma equipada em qualquer mão, acumula Fervor Templário (0–5) para amplificar Justiciar Hammer e projeta barreiras aliadas.',
				'extractionLore' => 'Pelo juramento da Égide, extrai a aura protetora adormecida em lâminas, elmos e escudos históricos, convertendo sua têmpera em fervor, reflexão e amparo.',
				'stats' => array(
					'Dano Burst' => 72,
					'Sobrevivência' => 100,
					'Sustentação' => 94,
					'Controle' => 98,
					'Mobilidade' => 72
				),
				'gains' => 'HP +21/lvl &bull; Mana +8/lvl &bull; Cap +30/lvl &bull; AtkSpeed 1380ms &bull; Speed 230 &bull; Def 1.25x &bull; Armor 1.14x',
				'passive' => 'Passiva & Mecânica: Sem penalidade de dano (-12% removida), Reflexo Sagrado Universal (ICD 450ms, imune a loops entre Templars, teto PvP 480) e Fervor Templário (0–5).',
				'substitutions' => 'Expurgadas Blood Rage/Inflict Wound -> Crusader Zeal (utito aegis tempo) e Sacred Censure (utori aegis).',
				'immunity' => 'Quebra de Imunidade (Luz & Contragolpe — Magias Exclusivas): Apenas nas novas magias de Templar Knight, danos bloqueados convertem automaticamente entre Holy e Físico (~58%). Ataques básicos, runas e magias clássicas seguem as imunidades normais.',
				'spells' => array(
					array('words' => 'exori aegis', 'title' => 'Aegis Bash', 'meta' => 'Lvl 400 | Mana 145 | CD 5s | Range 1', 'desc' => 'Escudada Physical+Holy equilibrada que provoca 1x1 e gera +1 Fervor Templário (máx. 5).'),
					array('words' => 'exeta max res', 'title' => 'Templar Decree', 'meta' => 'Lvl 435 | Mana 225 | CD 9s | Premium', 'desc' => 'Onda 3x3 sagrada que puxa e provoca hordas, aplica -30% slow e gera +1 Fervor.'),
					array('words' => 'utamo citadel', 'title' => 'Radiant Citadel', 'meta' => 'Lvl 480 | Mana 320 | Soul 4 | CD 40s | Suporte', 'desc' => 'Postura única (9s): +30% Shield, +650 HP, pulso 3x3 de Barreira na party e +1 Fervor.'),
					array('words' => 'exura citadel ico', 'title' => 'Consecrated Recovery', 'meta' => 'Lvl 525 | Mana 290 | CD 14s | Cura', 'desc' => 'Cura emergencial com teto seguro de HP (evita abuso em levels extremos) + limpeza completa de debuffs.'),
					array('words' => 'exori justiciar', 'title' => 'Justiciar Hammer', 'meta' => 'Lvl 565 | Mana 340 | Soul 3 | CD 13s | Direcional', 'desc' => 'Onda frontal que consome todo Fervor em dano Holy extra, aplica -35% slow e cura aliados.'),
					array('words' => 'exori ultimas aegis', 'title' => 'Sovereign Crusade', 'meta' => 'Lvl 610 | Mana 580 | Soul 7 | CD 32s | Premium', 'desc' => 'Domo 3x3 em duas ondas com taunt, aura de Barreira em aliados, 5s de Ward e +1 Fervor.')
				)
			)
		)
	),
	'monk' => array(
		'label' => 'Monk',
		'parent' => 'Exalted Monk',
		'image' => './images/vocations/monk.png',
		'accent' => '#0284c7',
		'tagline' => 'O Caminho do Punho e da Harmonia (0–5): herde todas as 25 técnicas oficiais de Monk & Exalted Monk e ascenda ao furacão crítico de Storm Monk ou ao santuário restaurador de Jade Monk.',
		'arena' => 'Arena do Lótus Celestial',
		'boss' => 'Ascension Grandmaster Kailor',
		'arenaDesc' => 'Monastério circular de pedra clara com 4 pilares sagrados onde Kailor alterna combos físicos com rajadas de Energy e Earth.',
		'classes' => array(
			array(
				'id' => 22,
				'name' => 'Storm Monk',
				'archetype' => 'Punho da Tormenta Voltaica',
				'poseTag' => 'Energy + Físico • Harmonia (0–5) & Carga da Tormenta',
				'color' => '#0284c7',
				'art' => './images/super_promotions/class_art_22.jpg',
				'previewGif' => './images/superpromotions/preview_22.gif',
				'outfitName' => 'Storm Monk (Outfits #1249 M / #1250 F)',
				'auraName' => 'Aura Trovão Celeste (Anel Voltaico Elétrico)',
				'artAlt' => 'Concept art do Storm Monk canalizando relâmpagos em combate marcial',
				'summary' => 'Especialista cinético em Energy + Físico: converte Harmonia (0–5), Serenidade e Cargas da Tormenta em arcos voltaicos de alto ritmo e mobilidade explosiva.',
				'extractionLore' => 'Eletriza garras, bastões marciais, vestes e amuletos com faíscas celestes, despertando velocidade de ataque, acertos críticos e sinergias de Tempestade.',
				'stats' => array(
					'Dano Burst' => 94,
					'Sobrevivência' => 66,
					'Sustentação' => 74,
					'Controle' => 78,
					'Mobilidade' => 96
				),
				'gains' => 'HP +11/lvl &bull; Mana +13/lvl &bull; Cap +26/lvl &bull; AtkSpeed 1280ms &bull; Speed 248 &bull; Melee 1.25x &bull; Def 1.08x',
				'passive' => 'Passiva & Mecânica: +8% Energy, +4% Crit Chance, +6% Crit Dmg, +15 Speed base, +2 Fist Fighting, reflexo elétrico em Voltaic Mantra e Cargas da Tormenta (0–5) para Gale Pierce e combos.',
				'substitutions' => 'Arsenal Marcial Completo: Preserva as 25 magias oficiais de Monk/Exalted Monk (Harmonia 0–5, Serenidade, Avatar of Balance e 3 Virtudes) e soma 8 técnicas voltaicas exclusivas (Nv. 400–610).',
				'immunity' => 'Quebra de Imunidade (Arco Voltaico — Magias Exclusivas): Nas 8 magias endgame de Storm Monk, alvos imunes a Energy ou Físico sofrem conversão automática para o elemento oposto (~58%) dentro dos tetos globais do servidor.',
				'spells' => array(
					array('words' => 'exori storm', 'title' => 'Storm Palm', 'meta' => 'Lvl 400 | Mana 220 | CD 2s | Range 1', 'desc' => 'Golpe rápido Energy+Físico que gera +1 Harmonia, +1 Carga da Tormenta e salta em Arco Voltaico.'),
					array('words' => 'utani storm', 'title' => 'Storm Step', 'meta' => 'Lvl 420 | Mana 260 | CD 6s | Direcional', 'desc' => 'Avanço cinético de até 3 SQMs com onda elétrica na chegada e +55 Speed.'),
					array('words' => 'exevo max storm', 'title' => 'Tempest Cyclone', 'meta' => 'Lvl 445 | Mana 390 | CD 5s | Área 2x2', 'desc' => 'Ciclone voltaico 2x2 que consome Harmonia (+8–10% de dano por carga acumulada).'),
					array('words' => 'utamo storm', 'title' => 'Voltaic Mantra', 'meta' => 'Lvl 475 | Mana 420 | CD 22s | Suporte', 'desc' => 'Postura 10s: +6% Crit Chance, +12% Crit Dmg, Barreira de 10% e reflexo elétrico ao ser atingido.'),
					array('words' => 'exevo storm lux', 'title' => 'Gale Pierce', 'meta' => 'Lvl 515 | Mana 480 | CD 6s | Feixe 7-SQM', 'desc' => 'Feixe perfurante de ki elétrico que consome Harmonia e Cargas da Tormenta para burst em linha.'),
					array('words' => 'exori gran storm', 'title' => 'Thunder Kick', 'meta' => 'Lvl 550 | Mana 540 | CD 6s | Range 1', 'desc' => 'Chute trovejante que gera +2 Harmonia, aplica lentidão PvE e dispara detonação secundária.'),
					array('words' => 'utito gran storm', 'title' => 'Lightning Ascension', 'meta' => 'Lvl 575 | Mana 680 | CD 30s | Sobrecarga', 'desc' => 'Desperta 10s de Sobrecarga: 5/5 Harmonia, Serenidade imediata, +8% Crit Chance e +65 Speed.'),
					array('words' => 'exevo ultimas storm', 'title' => 'Cataclysm Tempest', 'meta' => 'Lvl 610 | Mana 980 | CD 36s | Premium', 'desc' => 'Tempestade suprema 5x5 Energy+Físico com conversão contra monstros imunes.')
				)
			),
			array(
				'id' => 23,
				'name' => 'Jade Monk',
				'archetype' => 'Guardião do Santuário de Jade',
				'poseTag' => 'Earth + Físico • Selos de Jade & Lótus Restaurador',
				'color' => '#059669',
				'art' => './images/super_promotions/class_art_23.jpg',
				'previewGif' => './images/superpromotions/preview_23.gif',
				'outfitName' => 'Jade Monk (Outfits #1251 M / #1252 F)',
				'auraName' => 'Aura Lótus Esmeralda (Anel de Jade & Folhas)',
				'artAlt' => 'Concept art do Jade Monk invocando o escudo de jade e lótus',
				'summary' => 'Vanguarda de Earth + Físico e suporte espiritual: empilha Selos de Jade, sustenta aliados dentro de ondas restauradoras de lótus e ergue Escudo de Bambu.',
				'extractionLore' => 'Desperta a vitalidade adormecida em punhos de jade, escudos cerimoniais e túnicas antigas, convertendo resistência física em barreiras e amparo coletivo.',
				'stats' => array(
					'Dano Burst' => 78,
					'Sobrevivência' => 92,
					'Sustentação' => 94,
					'Controle' => 86,
					'Mobilidade' => 78
				),
				'gains' => 'HP +14/lvl &bull; Mana +12/lvl &bull; Cap +28/lvl &bull; AtkSpeed 1360ms &bull; Speed 236 &bull; Melee 1.16x &bull; Def 1.22x &bull; Armor 1.12x',
				'passive' => 'Passiva & Mecânica: -7% dano sofrido (dentro do teto global), +8% Earth, +12% potência em curas, +5% reflexão marcial, +2 Fist Fighting e Selos de Jade defensivos (0–4).',
				'substitutions' => 'Arsenal Marcial Completo: Preserva integralmente as 25 técnicas oficiais de Monk/Exalted Monk (Harmonia 0–5, Serenidade e Virtudes) e acrescenta 8 artes de Jade exclusivas (Nv. 400–610).',
				'immunity' => 'Quebra de Imunidade (Lótus Tectônico — Magias Exclusivas): Nas 8 magias de Jade Monk (400+), alvos imunes a Terra recebem conversão para Físico/Verdadeiro (~58%) mantendo pressão consistente em chefes.',
				'spells' => array(
					array('words' => 'exori jade', 'title' => 'Jade Palm', 'meta' => 'Lvl 400 | Mana 210 | CD 2s | Range 1', 'desc' => 'Palma Earth+Físico que rompe imunidade a Terra e gera +1 Harmonia e +1 Selo de Jade.'),
					array('words' => 'exori gran jade', 'title' => 'Tranquil Strike', 'meta' => 'Lvl 425 | Mana 280 | CD 4s | Range 1', 'desc' => 'Golpe marcial sereno que restaura 3% do HP máximo + Magic Level ao acertar (+1 Harmonia).'),
					array('words' => 'exevo jade hur', 'title' => 'Lotus Wave', 'meta' => 'Lvl 455 | Mana 380 | CD 5s | Direcional', 'desc' => 'Onda frontal de lótus que fere inimigos à frente enquanto cura o monge e aliados próximos.'),
					array('words' => 'utamo jade', 'title' => 'Iron Bamboo Shield', 'meta' => 'Lvl 485 | Mana 440 | CD 24s | Suporte', 'desc' => 'Postura 10s: consome Selos de Jade para erguer Barreira de 12–15%, +12% Mitigação e Taunt.'),
					array('words' => 'exeta jade res', 'title' => 'Jade Mantra', 'meta' => 'Lvl 515 | Mana 460 | CD 8s | Área 3x3', 'desc' => 'Pulso protetor 3x3 que provoca hordas e concede Barreira espiritual ao grupo.'),
					array('words' => 'exura gran mas jade', 'title' => 'Verdant Sanctuary', 'meta' => 'Lvl 545 | Mana 540 | CD 14s | Cura 3x3', 'desc' => 'Explosão curativa 3x3 para si e equipe que remove debuffs elementais ativos.'),
					array('words' => 'utura gran jade', 'title' => 'Serenity Bloom', 'meta' => 'Lvl 575 | Mana 620 | CD 35s | Suporte', 'desc' => 'Ativa Serenidade por 10s, concede 4 Selos de Jade e regeneração acelerada de HP/MP.'),
					array('words' => 'exevo ultimas jade', 'title' => 'Emerald Cataclysm', 'meta' => 'Lvl 610 | Mana 960 | CD 36s | Premium', 'desc' => 'Pisada dracônica 5x5 Earth+Físico quebrando imunidades e erguendo Barreira de 10%.')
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
	grid-template-columns: repeat(4, 46px);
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
.sp-immunity {
	background: #e5eff8;
	border: 1px solid #8fb4d6;
	border-left: 4px solid #1b5e91;
	border-radius: 4px;
	padding: 6px 9px;
	font-size: 11px;
	color: #163a59;
	margin-top: 6px;
}
.sp-lore-intro {
	background: #fbf2e3;
	border: 1px solid #c3a47c;
	border-left: 4px solid #b78916;
	border-radius: 5px;
	padding: 8px 11px;
	margin-bottom: 10px;
	font-size: 11.5px;
	color: #4a2d13;
}
.sp-lore {
	background: #f5e6c8;
	border: 1px solid #caa46a;
	border-left: 4px solid #9a6b06;
	border-radius: 4px;
	padding: 6px 9px;
	font-size: 11px;
	color: #3d2814;
}
.sp-outfit-aura-box {
	display: flex;
	align-items: center;
	gap: 10px;
	background: #231911;
	border: 1px solid #8c6239;
	border-radius: 5px;
	padding: 7px 9px;
	margin-top: 7px;
	color: #f4e6cc;
}
.sp-outfit-gif-wrap {
	width: 68px;
	height: 68px;
	flex-shrink: 0;
	border-radius: 5px;
	overflow: hidden;
	border: 1px solid #a87c4f;
	background: #13161c;
	cursor: pointer;
	display: flex;
	align-items: center;
	justify-content: center;
}
.sp-outfit-gif-wrap img {
	width: 64px;
	height: 64px;
	image-rendering: pixelated;
	image-rendering: crisp-edges;
	display: block;
}
.sp-outfit-meta {
	min-width: 0;
	font-size: 11px;
	line-height: 1.4;
}
.sp-outfit-meta b {
	color: #ffe299;
}
@media screen and (max-width: 960px) {
	.sp-compare-grid { grid-template-columns: 1fr; }
	.sp-loc-grid { grid-template-columns: 1fr; }
	.sp-mystery-grid { grid-template-columns: repeat(3, 1fr); }
	.sp-hero-strip { grid-template-columns: repeat(3, 44px); }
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
				<h2>Super Promoções &mdash; Os Onze Caminhos da Ascensão</h2>
				<p>Ao alcançar o <b>Nível 400+</b> e possuir sua promoção tradicional (incluindo o novo <b>Monk / Exalted Monk</b>), você pode cumprir a <b>Provação da Ascensão</b> junto a <b>Archon Aurelius</b> e escolher <b>1 entre 2 evoluções definitivas</b> para Druids, Paladins, Knights e Exalted Monks (ou 1 entre 3 para Master Sorcerer) — desbloqueando <b>novas magias exclusivas (Nv. 400 ao 610)</b>, <b>4 poções exclusivas</b>, passivas, arenas individuais e o <b>Sistema de Poderes Ocultos em 3 Tiers</b>: <b>Tier 1 (&lt; Lv. 300)</b> automático na ascensão (460 peças), <b>Tier 2 (Lv. 300–400)</b> via Despertar Primordial no <b>Nível 550+</b> (135 peças) e <b>Tier 3 (Lv. 401+: Crypt, Sanguine &amp; Moonsilver)</b> via Despertar Astral no <b>Nível 700+</b> (62 peças).</p>
			</div>
			<div class="sp-hero-strip" aria-label="Prévia das 11 Super Classes">';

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
			<span class="sp-badge">11 Super Classes</span>
			<span class="sp-badge">76 Endgame (400+) &amp; 44 Substitutas</span>
			<span class="sp-badge">4 Poções Exclusivas (400+)</span>
			<span class="sp-badge">11 Outfits &amp; 11 Auras Únicas</span>
			<span class="sp-badge">5 Arenas Instanciadas</span>
			<span class="sp-badge sp-badge--gold">Tier 2 Primordial (Lv. 550+)</span>
			<span class="sp-badge sp-badge--gold">Tier 3 Astral (Lv. 700+)</span>
			<span class="sp-badge">Escolha Irreversível</span>
			<span class="sp-badge">' . (int)$totalAscended . ' Jogadores Ascendidos</span>
		</div>
	</div>

	<div class="sp-tabs" role="tablist">
		<button type="button" class="sp-tab-btn active" data-sp-main="classes">1. As 11 Super Classes</button>
		<button type="button" class="sp-tab-btn" data-sp-main="journey">2. Jornada &amp; Arenas</button>
		<button type="button" class="sp-tab-btn" data-sp-main="npc">3. Local do NPC (Thais)</button>
		<button type="button" class="sp-tab-btn" data-sp-main="affinity">4. Afinidade Oculta</button>
		<button type="button" class="sp-tab-btn" data-sp-main="tier2">5. Despertar Tier 2 (550+) &amp; Tier 3 (700+)</button>
		<button type="button" class="sp-tab-btn" data-sp-main="all">Ver Tudo</button>
	</div>

	<!-- ABA 1: AS 11 SUPER CLASSES -->
	<div class="sp-section active" data-sp-section="classes">
		<div class="sp-card">
			<div class="sp-card-header">
				<span>Explorador das 11 Super Classes (Comparativo por Linhagem)</span>
				<span style="font-size:11px; color:#ffe299; font-weight:normal;">Clique nas ilustrações para ampliar em tela cheia</span>
			</div>
			<div class="sp-card-body">
				<div class="sp-lore-intro">
					<b>Maestria de Extração em 3 Tiers:</b> Toda Super Classe desperta automaticamente as <b>460 peças do Tier 1 (&lt; Nível 300)</b>; no <b>Nível 550+</b> desbloqueia via <b>Despertar Primordial</b> as <b>135 relíquias Tier 2 (Lv. 300–400</b>: <i>Falcon, Eldritch, Naga, Soul War, Primal &amp; Monk</i>); e no <b>Nível 700+</b> libera pelo <b>Despertar Astral</b> os <b>62 artefatos supremos Tier 3 (Lv. 401+</b>: <i>Crypt, Sanguine &amp; Moonsilver</i>).
				</div>
				<div class="sp-lin-bar">
					<div class="sp-lin-tabs" role="tablist" aria-label="Filtrar por vocação base">';

$firstLinTab = true;
foreach($lineages as $key => $lin)
{
	$activeCls = $firstLinTab ? ' is-active' : '';
	$main_content .= '
						<button type="button" class="sp-lin-btn' . $activeCls . '" data-sp-tab="' . htmlspecialchars($key) . '" onclick="spSelectLineage(\'' . htmlspecialchars($key) . '\')">
							<img src="' . htmlspecialchars($lin['image']) . '" alt="' . htmlspecialchars($lin['label']) . '">
							<span>' . htmlspecialchars($lin['parent']) . ' (' . count($lin['classes']) . ')</span>
						</button>';
	$firstLinTab = false;
}

$main_content .= '
						<button type="button" class="sp-lin-btn" data-sp-tab="all" onclick="spSelectLineage(\'all\')">
							<span>Todas as Classes (11)</span>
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
							<div class="sp-immunity">' . htmlspecialchars($cls['immunity']) . '</div>';
		if(!empty($cls['substitutions']))
		{
			$main_content .= '
							<div class="sp-lore" style="border-left-color:#c48f2c; background:#fff7e6;"><b>Expurgo &amp; Substituições Base:</b> ' . htmlspecialchars($cls['substitutions']) . '</div>';
		}
		$main_content .= '
							<div class="sp-lore" style="border-left-color:' . htmlspecialchars($cls['color']) . ';"><b>Extração de Poder Oculto:</b> ' . htmlspecialchars($cls['extractionLore']) . '</div>
							<div class="sp-outfit-aura-box">
								<div class="sp-outfit-gif-wrap" data-sp-full="' . htmlspecialchars($cls['previewGif']) . '" data-sp-pixel="1" data-sp-cap="' . htmlspecialchars($cls['outfitName'] . ' + ' . $cls['auraName']) . '" onclick="spOpenPhotoBox(this)" title="Clique para ampliar Outfit e Aura animada">
									<img src="' . htmlspecialchars($cls['previewGif']) . '" alt="' . htmlspecialchars($cls['outfitName']) . '" loading="lazy">
								</div>
								<div class="sp-outfit-meta">
									<div><b>Outfit Exclusiva:</b> ' . htmlspecialchars($cls['outfitName']) . '</div>
									<div><b>Aura Animada:</b> ' . htmlspecialchars($cls['auraName']) . '</div>
									<div style="color:#d7be92; font-size:10px;">Desbloqueada automaticamente na Ascensão (Addons 1 &amp; 2 completos).</div>
								</div>
							</div>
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
						<p>Alcance o <b>Nível 400+</b> com promoção tradicional ativa (<i>Master Sorcerer, Elder Druid, Royal Paladin, Elite Knight ou Exalted Monk</i>). Vá até a sacada protegida de Thais (<code>32342, 32269, 6</code>) e diga <span class="sp-code-pill">hi</span> &rarr; <span class="sp-code-pill">mission</span> &rarr; <span class="sp-code-pill">yes</span>.</p>
					</div>
					<div class="sp-step-box">
						<div class="sp-step-sprite"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/9942.gif') : './images/items/9942.gif', ENT_QUOTES, 'UTF-8') . '" width="32" height="32" alt="Cristal da Provação" title="Cristal da Provação"></div>
						<span class="sp-step-num">Passo 2</span>
						<h4>Prova dos Ecos (20 Abates)</h4>
						<p>Abata <b>20 criaturas de alto escalão</b> (<i>Demons, Hellhounds, Juggernauts, Grim Reapers, Furies, Vexclaws, Grimeleeches, Hellflayers, Frazzlemaws, Guzzlemaws, Asuras, Dark Torturers, Drakens</i> e similares) e volte ao NPC falando <span class="sp-code-pill">mission</span> ou <span class="sp-code-pill">crystal</span>.</p>
					</div>
					<div class="sp-step-box">
						<div class="sp-step-sprite"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/9980.gif') : './images/items/9980.gif', ENT_QUOTES, 'UTF-8') . '" width="32" height="32" alt="Selo da Ascensão" title="Selo da Ascensão"></div>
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
						<p>A janela gráfica exibida in-game ao dizer <span class="sp-code-pill">choose</span> mostra os retratos, descrições, substituições e poderes de todas as opções da sua vocação. Após confirmar, a troca é <b>permanente</b>.</p>
					</div>
				</div>

				<div style="margin-top:12px; background:#e9f7ef; border:1px solid #198754; border-left:4px solid #14532d; border-radius:6px; padding:10px 12px; display:flex; flex-wrap:wrap; align-items:center; justify-content:space-between; gap:10px;">
					<div style="flex:1 1 360px; font-size:11.5px; color:#0f5132;">
						<b>Já é Super Classe (Lv. 550+ ou Lv. 700+)?</b> Cumpra o <b>Despertar Primordial (Lv. 550+ / Tier 2: 300–400)</b> e depois o <b>Despertar Astral (Lv. 700+ / Tier 3: 401+)</b> para liberar todas as relíquias endgame!
					</div>
					<button type="button" class="sp-cta-btn" onclick="spActivateMainTab(\'tier2\'); document.getElementById(\'tier2-quest\').scrollIntoView({behavior:\'smooth\', block:\'start\'});">Tutorial: Quests Tier 2 (550+) &amp; Tier 3 (700+) &rarr;</button>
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
						<div class="sp-photo-box" data-sp-full="./images/super_promotions/archon_aurelius.png" data-sp-pixel="1" data-sp-cap="Archon Aurelius — Guardião dos Onze Caminhos em seu Terraço Real (32342, 32269, 6)" onclick="spOpenPhotoBox(this)">
							<img src="./images/super_promotions/archon_aurelius.png" alt="NPC Archon Aurelius no terraço de mármore de Thais">
							<span class="sp-photo-hint">Ampliar</span>
						</div>
						<div style="font-size:11.5px;">
							Reconhecível pelo traje <b>Mage dourado e negro</b> com chapéu pontudo e cajado arcano sobre o tapete real no terraço de mármore (<b>Protection Zone</b>).
							<div class="sp-kw-row">
								<button type="button" class="sp-copy-btn" data-copy="hi">Copiar: hi</button>
								<button type="button" class="sp-copy-btn" data-copy="mission">mission</button>
								<button type="button" class="sp-copy-btn" data-copy="crystal">crystal</button>
								<button type="button" class="sp-copy-btn" data-copy="seal">seal</button>
								<button type="button" class="sp-copy-btn" data-copy="choose">choose</button>
								<button type="button" class="sp-copy-btn" data-copy="paths">paths</button>
								<button type="button" class="sp-copy-btn" data-copy="primordial">primordial</button>
							</div>
						</div>
					</div>
					<div class="sp-loc-card">
						<div class="sp-loc-title">
							<span>Torre da Ascensão (Thais Sul)</span>
							<span class="sp-loc-badge">32342, 32269, 6</span>
						</div>
						<div class="sp-photo-box" data-sp-full="./images/super_promotions/archon_local.png" data-sp-pixel="1" data-sp-cap="Torre da Ascensão em Thais — Pórtico de Mármore z=7, Terraço PZ de Archon z=6 e Andares Superiores z=5..0" onclick="spOpenPhotoBox(this)">
							<img src="./images/super_promotions/archon_local.png" alt="Torre da Ascensão de Archon Aurelius em Thais (32342, 32269, 6)">
							<span class="sp-photo-hint">Ampliar</span>
						</div>
						<div style="font-size:11.5px;">
							A torre foi inteiramente erguida em <b>mármore real</b> com 8 pavimentos seguros (<b>PZ</b>):
							<ol style="margin:4px 0 0 16px; padding:0;">
								<li>No térreo (<code>z=7</code>), entre pela colunata de mármore guardada pelo pacífico <b>Guardião de Mármore</b> (ao lado da Caixa de Correio/Estante).</li>
								<li>Suba a escadaria interna (<code>32344, 32265, 7</code>) e atravesse a porta dourada aberta até o terraço de mosaico (<code>32342, 32269, 6</code>).</li>
								<li>Subindo ainda mais pela escada do vestíbulo, visite a <b>Biblioteca</b> (<code>z=3</code>, NPC <b>Cronista Lyra</b>), a <b>Câmara Cristalina</b> (<code>z=2</code>), o <b>Sanctum Real</b> (<code>z=1</code>) e o <b>Observatório Celeste</b> (<code>z=0</code>, com a inofensiva <b>Centelha Astral</b>).</li>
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
			<div class="sp-card-header">Maestria da Ascensão &mdash; Extração de Poderes Ocultos Adormecidos</div>
			<div class="sp-card-body">
				<p style="margin-top:0;"><b>O Poder Oculto evolui em 3 Tiers progressivos (com 63 Relíquias Multi-Tier):</b> <b>Tier 1</b> (<b>460 relíquias</b> &lt; Nv. 300) desperta automaticamente ao ascender; <b>Tier 2 — Despertar Primordial</b> (<b>135 relíquias nativas</b> Lv. 300–400 + evoluções Multi-Tier) exige <b>Nível 550+</b> com <span class="sp-code-pill">{primordial}</span>; e <b>Tier 3 — Despertar Astral</b> (<b>62 relíquias nativas</b> Lv. 401+ + evoluções Multi-Tier) exige Tier 2 concluído + <b>Nível 700+</b> com <span class="sp-code-pill">{astral}</span> em Archon Aurelius. Nos itens <b>Multi-Tier</b>, o maior Tier desbloqueado <b>evolui e substitui</b> o anterior (sem acúmulo quebrado).</p>

				<div class="sp-tips-grid">
					<div class="sp-feature-box">
						<h4>Adormecido até a Extração (Look)</h4>
						<p>Classes comuns enxergam no <b>Look</b> apenas a indicação de que o equipamento sela um potencial adormecido. Somente uma Super Classe compatível consegue extrair sua força real e revelar os selos <span class="sp-code-pill">[Poder Oculto Extraído]</span>.</p>
					</div>
					<div class="sp-feature-box">
						<h4>Equilíbrio entre Tiers 1, 2 (550+) e 3 (700+)</h4>
						<p>Cada uma das 11 Super Classes extrai efeitos calibrados à sua identidade (crítico, drenagens, amplificação elemental, mitigação, execução e sinergias). Nos Tiers 2 (300–400) e 3 (401+), todos os bônus respeitam rigorosamente os tetos combinados e reduções PvP.</p>
					</div>
					<div class="sp-feature-box">
						<h4>Ressonância Distinta por Classe</h4>
						<p>Um mesmo equipamento pode despertar efeitos completamente diferentes conforme a Super Classe que o empunha e canaliza o que dorme em sua forja.</p>
					</div>
				</div>

				<div class="sp-mystery-grid">
					<div class="sp-mystery-slot"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/22400.gif') : './images/items/22400.gif', ENT_QUOTES, 'UTF-8') . '" alt="Armas"><span class="sp-mystery-q">Armas ???</span></div>
					<div class="sp-mystery-slot"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/22424.gif') : './images/items/22424.gif', ENT_QUOTES, 'UTF-8') . '" alt="Escudos e Tomos"><span class="sp-mystery-q">Escudos/Tomos ???</span></div>
					<div class="sp-mystery-slot"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/22418.gif') : './images/items/22418.gif', ENT_QUOTES, 'UTF-8') . '" alt="Arcos e Munição"><span class="sp-mystery-q">Arcos/Munição ???</span></div>
					<div class="sp-mystery-slot"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/6132.gif') : './images/items/6132.gif', ENT_QUOTES, 'UTF-8') . '" alt="Armaduras e Botas"><span class="sp-mystery-q">Armaduras/Botas ???</span></div>
					<div class="sp-mystery-slot"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/18408.gif') : './images/items/18408.gif', ENT_QUOTES, 'UTF-8') . '" alt="Anéis e Amuletos"><span class="sp-mystery-q">Anéis/Amuletos ???</span></div>
					<div class="sp-mystery-slot"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/2365.gif') : './images/items/2365.gif', ENT_QUOTES, 'UTF-8') . '" alt="Mochilas"><span class="sp-mystery-q">Mochilas ???</span></div>
				</div>

				
				<div style="margin-top:14px; background:#fbf2e3; border:1px solid #c3a47c; border-radius:6px; padding:10px 12px;">
					<h4 style="margin:0 0 6px 0; color:#3b2514;">Poções Exclusivas de Super Promoção &amp; Comando <code>!hotbar</code></h4>
					<p style="margin:0 0 6px 0; font-size:11.5px; color:#4f3620;">Vendidas nos principais NPCs de poções das cidades (Thais, Edron, Venore, Darashia, Carlin, Kazordoon, Yalahar, etc.) e bloqueadas para classes comuns:</p>
					<ul style="margin:0 0 6px 18px; padding:0; font-size:11.5px; color:#4f3620;">
						<li><b>Ascended Crimson Elixir</b> (<i>Super Knights, Lvl 400+, 820 gp</i>): restaura 1250–1550 HP e 200–260 Mana.</li>
						<li><b>Ascended Arcane Phial</b> (<i>Super Sorcerers &amp; Druids, Lvl 400+, 620 gp</i>): restaura 680–840 Mana.</li>
						<li><b>Ascended Spirit Draught</b> (<i>Super Paladins &amp; Super Monks, Lvl 400+, 640 gp</i>): restaura 620–780 HP e 260–360 Mana.</li>
						<li><b>Sovereign Rejuvenation Elixir</b> (<i>Todas as Super Classes, Lvl 450+, 1650 gp, CD 12s</i>): restaura 1050–1300 HP, 550–700 Mana, dissipa veneno/fogo/energia/sangramento/maldição e concede +6s de regeneração bônus.</li>
					</ul>
					<p style="margin:0; font-size:11px; color:#5a2800;"><b>Dica In-Game:</b> Digite <span class="sp-code-pill">!hotbar</span> para limpar completamente a action bar e preencher automaticamente com as poções e magias desbloqueadas para o seu level e Super Classe.</p>
				</div>

				<div style="text-align:center; margin-top:12px; display:flex; flex-wrap:wrap; justify-content:center; gap:10px;">
					<button type="button" class="sp-cta-btn" onclick="spActivateMainTab(\'tier2\'); document.getElementById(\'tier2-quest\').scrollIntoView({behavior:\'smooth\', block:\'start\'});">Tutorial: Despertar Tier 2 (550+) &amp; Tier 3 (700+) &rarr;</button>
					<a href="?subtopic=hidden_affinities" class="sp-cta-btn">Ver Catálogo de Itens &amp; Classes Compatíveis &rarr;</a>
				</div>
			</div>
		</div>
	</div>

	<!-- ABA 5: DESPERTAR PRIMORDIAL (LV. 550+) & DESPERTAR ASTRAL (LV. 700+) -->
	<div id="tier2-quest" class="sp-section" data-sp-section="tier2">
		<div class="sp-card">
			<div class="sp-card-header">
				<span>Quest Tier 2: Despertar Primordial (Lv. 550+) &amp; Quest Tier 3: Despertar Astral (Lv. 700+)</span>
				<span style="font-size:11px; color:#bbf7d0; font-weight:normal;">Libera Tier 2 (Lv. 300–400 | 135 itens) e Tier 3 (Lv. 401+ | 62 itens)</span>
			</div>
			<div class="sp-card-body">
				<div class="sp-lore-intro" style="border-left-color:#14532d; background:#edf7f1; color:#0f5132;">
					<b>Jornada do Tier 2 (Nível 550+):</b> As <b>135 relíquias de Nível 300 a 400</b> (<i>Falcon, Eldritch, Naga, Soul War, Primal &amp; conjuntos de Monge 300–400</i>) agora têm seu despertar calibrado para o <b>Nível 550+</b> via <span class="sp-code-pill">{primordial}</span> em <b>Archon Aurelius</b> (Thais: <code>32342, 32269, 6</code>).
				</div>

				<div class="sp-steps-grid" style="grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));">
					<div class="sp-step-box">
						<div class="sp-step-sprite"><img src="./images/super_promotions/archon_aurelius.png" width="32" height="32" alt="Archon Aurelius" title="Archon Aurelius"></div>
						<span class="sp-step-num" style="background:#14532d; color:#bbf7d0;">Passo 1</span>
						<h4>Inicie no Nível 550+</h4>
						<p>Já em sua Super Classe e com <b>Nível 550+</b>, suba até a sacada segura (PZ) de <b>Archon Aurelius</b> em Thais (<code>32342, 32269, 6</code>) e diga <span class="sp-code-pill">hi</span> &rarr; <span class="sp-code-pill">primordial</span> &rarr; <span class="sp-code-pill">yes</span>.</p>
					</div>
					<div class="sp-step-box">
						<div class="sp-step-sprite"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/37037.gif') : './images/items/37037.gif', ENT_QUOTES, 'UTF-8') . '" width="32" height="32" alt="Caçada Lv. 300+" title="Sintonização Primordial"></div>
						<span class="sp-step-num" style="background:#14532d; color:#bbf7d0;">Passo 2</span>
						<h4>Sintonização (30 Abates 300+)</h4>
						<p>Abata <b>30 criaturas</b> em zonas de caça Lv. 300+ (<i>Falcons, Cobras, Nagas/Marapur, Soul War, Gnomprona/Primal ou Rotten Blood</i>). Acompanhe o progresso <code>|0/30|</code> direto no seu <b>Quest Log</b>.</p>
					</div>
					<div class="sp-step-box">
						<div class="sp-step-sprite"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/9941.gif') : './images/items/9941.gif', ENT_QUOTES, 'UTF-8') . '" width="32" height="32" alt="Catalisador Primordial" title="Catalisador Primordial (Soulbound)"></div>
						<span class="sp-step-num" style="background:#14532d; color:#bbf7d0;">Passo 3</span>
						<h4>Catalisador &amp; Santuário Solo</h4>
						<p>Volte ao NPC e diga <span class="sp-code-pill">primordial</span> ou <span class="sp-code-pill">catalyst</span> para receber o <b>Catalisador Primordial</b>. Use-o <b>sem PZ Lock</b> para entrar na arena solo contra o <b>Eco Primordial</b> da sua linhagem (até 7 minutos)!</p>
					</div>
					<div class="sp-step-box">
						<div class="sp-step-sprite"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/21401.gif') : './images/items/21401.gif', ENT_QUOTES, 'UTF-8') . '" width="32" height="32" alt="Núcleo Primordial Desperto" title="Núcleo Primordial Desperto (Soulbound)"></div>
						<span class="sp-step-num" style="background:#14532d; color:#bbf7d0;">Passo 4</span>
						<h4>Núcleo &amp; Despertar Definitivo</h4>
						<p>Vencendo o chefe, você conquista o <b>Núcleo Primordial Desperto</b>. Fale <span class="sp-code-pill">primordial</span> com Archon Aurelius (ou use o Núcleo perto dele) para ganhar a conquista <i>Primordial Awakener</i> e despertar os 135 itens Lv. 300–400 na hora!</p>
					</div>
				</div>

				<h4 style="margin: 12px 0 6px 0; color:#3b2514;">Guia Visual da Quest &mdash; NPC, Rota, Santuário &amp; Ritual</h4>
				<div class="sp-loc-grid" style="grid-template-columns: repeat(2, 1fr);">
					<div class="sp-loc-card">
						<div class="sp-loc-title">
							<span>1. Juramento Primordial em Archon Aurelius</span>
							<span class="sp-loc-badge">Thais z=6 (PZ)</span>
						</div>
						<div class="sp-photo-box" data-sp-full="./images/super_promotions/archon_aurelius.png" data-sp-pixel="1" data-sp-cap="Archon Aurelius em Thais (32342, 32269, 6) — Fale {primordial} (Lv. 550+) ou {astral} (Lv. 700+) com Super Classe" onclick="spOpenPhotoBox(this)">
							<img src="./images/super_promotions/archon_aurelius.png" alt="Archon Aurelius orientando o Despertar Primordial">
							<span class="sp-photo-hint">Ampliar</span>
						</div>
						<div style="font-size:11.5px;">
							Archon Aurelius é o mesmo guardião da sua Ascensão, na sacada sul protegida de Thais. Use os botões abaixo para copiar as falas exatas do ritual:
							<div class="sp-kw-row">
								<button type="button" class="sp-copy-btn" data-copy="hi">Copiar: hi</button>
								<button type="button" class="sp-copy-btn" data-copy="primordial">primordial</button>
								<button type="button" class="sp-copy-btn" data-copy="astral">astral</button>
								<button type="button" class="sp-copy-btn" data-copy="despertar">despertar</button>
								<button type="button" class="sp-copy-btn" data-copy="yes">yes</button>
								<button type="button" class="sp-copy-btn" data-copy="catalyst">catalyst</button>
								<button type="button" class="sp-copy-btn" data-copy="affinities">affinities</button>
							</div>
						</div>
					</div>

					<div class="sp-loc-card">
						<div class="sp-loc-title">
							<span>2. Como Chegar a partir do Templo de Thais</span>
							<span class="sp-loc-badge">32342, 32269, 6</span>
						</div>
						<div class="sp-photo-box" data-sp-full="./images/super_promotions/archon_minimap.png" data-sp-pixel="1" data-sp-cap="Rota do Templo de Thais até a escada z=7 -> terraço PZ z=6 (32342, 32269, 6)" onclick="spOpenPhotoBox(this)">
							<img src="./images/super_promotions/archon_minimap.png" alt="Mini-mapa da rota até Archon Aurelius para o Despertar Primordial">
							<span class="sp-photo-hint">Ampliar</span>
						</div>
						<div style="font-size:11.5px;">
							Saia pela porta norte do Templo, siga a oeste até a viela ao sul rumo ao Correio, entre pela colunata de mármore no térreo (<code>z=7</code>), suba a escada (<code>32344, 32265, 7</code>) e atravesse a porta dourada aberta até o terraço oeste (<code>z=6</code>).
							<div style="margin-top:6px;">
								<button type="button" class="sp-copy-btn" data-sp-full="./images/super_promotions/archon_local.png" data-sp-pixel="1" data-sp-cap="Torre da Ascensão renovada: pórtico z=7, terraço PZ de Archon z=6 e andares superiores (32342, 32269, 6)" onclick="spOpenPhotoBox(this)">Ver torre renovada e escada &rarr;</button>
							</div>
						</div>
					</div>

					<div class="sp-loc-card">
						<div class="sp-loc-title">
							<span>3. Santuário Primordial Solo &amp; Fase 2 (50% HP)</span>
							<span class="sp-loc-badge">Instância 7 min</span>
						</div>
						<div class="sp-photo-box" data-sp-full="./images/super_promotions/tier2_sanctuary_duel.jpg" data-sp-pixel="0" data-sp-cap="Santuário Primordial Instanciado: duelo solo contra o Eco Primordial (Fase 2 invoca 2 Ressonâncias aos 50% HP)" onclick="spOpenPhotoBox(this)">
							<img src="./images/super_promotions/tier2_sanctuary_duel.jpg" style="image-rendering:auto; object-fit:cover;" alt="Duelo solo contra Eco Primordial no Santuário Primordial (Fase 2)">
							<span class="sp-photo-hint">Ampliar</span>
						</div>
						<div style="font-size:11.5px;">
							Ao clicar no <b>Catalisador Primordial</b> (<code>id=9941</code>) sem PZ Lock, você entra sozinho em um dos 100 santuários privados. Cuidado: quando a vida do chefe cai para <b>50% ou menos</b>, ele entra em sobrecarga (<b>Fase 2</b>) e invoca <b>2 Primordial Resonance</b> ao redor do centro!
						</div>
					</div>

					<div class="sp-loc-card">
						<div class="sp-loc-title">
							<span>4. Ritual do Núcleo &amp; Sets 300+ Despertos</span>
							<span class="sp-loc-badge">135 Itens Tier 2 (300–400)</span>
						</div>
						<div class="sp-photo-box" data-sp-full="./images/super_promotions/tier2_primordial_awakening.jpg" data-sp-pixel="0" data-sp-cap="Consagração do Núcleo Primordial com Archon Aurelius despertando relíquias Falcon, Soul War, Primal e Sanguine" onclick="spOpenPhotoBox(this)">
							<img src="./images/super_promotions/tier2_primordial_awakening.jpg" style="image-rendering:auto; object-fit:cover;" alt="Ritual do Despertar Primordial ativando itens Level 300+">
							<span class="sp-photo-hint">Ampliar</span>
						</div>
						<div style="font-size:11.5px;">
							Concluindo o ritual com o <b>Núcleo Primordial Desperto</b>, todos os <b>135 equipamentos Lv. 300–400</b> (<i>Tier 2</i>: Falcon, Eldritch, Naga, Soul War e Primal) são ativados em esmeralda na janela <b>Poderes Ocultos</b>:
							<div style="display:flex; flex-wrap:wrap; gap:6px; align-items:center; margin-top:6px;">
								<span title="Falcon Plate (Lv. 300)" style="background:#2f2015; border:1px solid #9d7344; border-radius:4px; padding:3px;"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/32419.gif') : './images/items/32419.gif', ENT_QUOTES, 'UTF-8') . '" width="24" height="24" alt="Falcon"></span>
								<span title="Eldritch Folio (Lv. 300)" style="background:#2f2015; border:1px solid #9d7344; border-radius:4px; padding:3px;"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/37412.gif') : './images/items/37412.gif', ENT_QUOTES, 'UTF-8') . '" width="24" height="24" alt="Eldritch"></span>
								<span title="Naga Sword (Lv. 300)" style="background:#2f2015; border:1px solid #9d7344; border-radius:4px; padding:3px;"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/38312.gif') : './images/items/38312.gif', ENT_QUOTES, 'UTF-8') . '" width="24" height="24" alt="Naga"></span>
								<span title="Soulshredder (Lv. 400)" style="background:#2f2015; border:1px solid #9d7344; border-radius:4px; padding:3px;"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/37037.gif') : './images/items/37037.gif', ENT_QUOTES, 'UTF-8') . '" width="24" height="24" alt="Soul War"></span>
								<span title="Spiritthorn Armor (Lv. 400)" style="background:#2f2015; border:1px solid #9d7344; border-radius:4px; padding:3px;"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/38601.gif') : './images/items/38601.gif', ENT_QUOTES, 'UTF-8') . '" width="24" height="24" alt="Primal"></span>
								<span title="Grand Sanguine Coil (Lv. 600)" style="background:#2f2015; border:1px solid #9d7344; border-radius:4px; padding:3px;"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/39164.gif') : './images/items/39164.gif', ENT_QUOTES, 'UTF-8') . '" width="24" height="24" alt="Sanguine"></span>
							</div>
						</div>
					</div>
				</div>

				<h4 style="margin: 14px 0 4px 0; color:#3b2514;">Guardiões &amp; Santuários do Despertar Primordial (Provação Solo)</h4>
				<p style="margin:0 0 6px 0; font-size:11.5px; color:#4f3620;">O santuário se adapta automaticamente à sua linhagem de Super Classe, garantindo fraquezas justas para todos os caminhos elementais:</p>
				<table class="sp-table">
					<thead>
						<tr>
							<th width="20%">Linhagem</th>
							<th width="24%">Santuário Instanciado</th>
							<th width="22%">Chefe (Boss)</th>
							<th width="10%">HP</th>
							<th>Elementos &amp; Dinâmica (Fase 2 aos 50% HP)</th>
						</tr>
					</thead>
					<tbody>
						<tr>
							<td><b>Super Sorcerer</b><br><span style="font-size:10px; color:#5f4d41;">Inferno, Void &amp; Tempest</span></td>
							<td>Santuário Primordial da Forja Arcana</td>
							<td><b>Eco Primordial de Pyre</b></td>
							<td><b>44.000</b></td>
							<td>Fire, Energy e Death calibrados p/ Lv. 550+ (-5% Fire/Energy/Death). Aos 50% HP invoca 2 <i>Primordial Resonance</i> (7.5k HP).</td>
						</tr>
						<tr>
							<td><b>Super Druid</b><br><span style="font-size:10px; color:#5f4d41;">Terra &amp; Frost</span></td>
							<td>Santuário Primordial do Ciclo Eterno</td>
							<td><b>Eco Primordial de Sylvan</b></td>
							<td><b>44.000</b></td>
							<td>Ice, Earth e Death calibrados p/ Lv. 550+ (-5% Ice/Earth). Aos 50% HP invoca 2 <i>Primordial Resonance</i> (7.5k HP).</td>
						</tr>
						<tr>
							<td><b>Super Paladin</b><br><span style="font-size:10px; color:#5f4d41;">Holy &amp; Iron</span></td>
							<td>Santuário Primordial da Vigília Astral</td>
							<td><b>Eco Primordial de Valkor</b></td>
							<td><b>50.000</b></td>
							<td>Physical, Holy e Energy (-5% Physical/Holy). Aos 50% HP invoca 2 <i>Primordial Resonance</i>.</td>
						</tr>
						<tr>
							<td><b>Super Knight</b><br><span style="font-size:10px; color:#5f4d41;">Blood &amp; Templar</span></td>
							<td>Santuário Primordial do Bastião de Sangue</td>
							<td><b>Eco Primordial de Ferron</b></td>
							<td><b>56.000</b></td>
							<td>Melee + Groundshaker + Fire (-8% Physical, -5% elementais). Aos 50% HP invoca 2 <i>Primordial Resonance</i>.</td>
						</tr>
						<tr>
							<td><b>Super Monk</b><br><span style="font-size:10px; color:#5f4d41;">Storm &amp; Jade</span></td>
							<td>Santuário Primordial do Lótus Eterno</td>
							<td><b>Eco Primordial de Kailor</b></td>
							<td><b>52.000</b></td>
							<td>Energy, Earth e Físico (-5% Físico/Fire/Ice). Aos 50% HP invoca 2 <i>Primordial Resonance</i>.</td>
						</tr>
					</tbody>
				</table>

				<div style="margin-top:12px; background:#fbf2e3; border:1px solid #c3a47c; border-radius:6px; padding:10px 12px;">
					<h4 style="margin:0 0 6px 0; color:#3b2514;">Onde Caçar os 30 Abates da Etapa 1 (Sintonização Primordial)</h4>
					<p style="margin:0 0 6px 0; font-size:11.5px; color:#4f3620;">Contam para os <b>30 abates</b> todas as principais criaturas de áreas endgame Lv. 300+ do mapa:</p>
					<ul style="margin:0; padding-left:18px; font-size:11.5px; color:#4f3620; line-height:1.5;">
						<li><b>Falcon &amp; Cobra Bastion / Marapur:</b> <i>Falcon Knight, Falcon Paladin, Cobra Assassin/Scout/Vizier, Naga Archer/Warrior, Makara, Foam Stalker</i>.</li>
						<li><b>Soul War:</b> <i>Cloak of Terror, Vibrant/Capricious/Infernal/Mould/Distorted Phantom, Courage Leech, Bony Sea Devil, Turbulent Elemental, Brachiodemon, Infernal Demon, Branchy Crawler, Rotten Golem, Many Faces, Mirror Image</i>.</li>
						<li><b>Gnomprona (Primal):</b> <i>Emerald Tortoise, Gore Horn, Gorerilla, Headpecker, Hulking Prehemoth, Mantosaurus, Mercurial Menace, Nighthunter, Noxious Ripptor, Sabretooth, Shrieking Cry-Stal, Stalking Stalk, Sulphider, Sulphur Spouter, Undertaker</i>.</li>
						<li><b>Rotten Blood:</b> <i>Darklight Construct/Emitter/Matter/Source/Striker, Bloated/Rotten Man-Maggot, Oozing/Sopping Carcass/Corpus, Walking/Wandering Pillar, Meandering Mushroom, Mycobiontic Beetle, Converter</i>.</li>
					</ul>
				</div>

				<hr style="border:0; border-top:2px solid #c3a47c; margin:16px 0 14px 0;">

				<div class="sp-lore-intro" style="border-left-color:#581c87; background:#f5effd; color:#3b0764;">
					<b>NOVO — Quest Tier 3: Despertar Astral (Nível 700+ | Relíquias 401+):</b> Após conquistar sua <b>Super Classe</b> e selar o <b>Despertar Primordial (Tier 2)</b>, heróis de <b>Nível 700+</b> podem iniciar o ritual supremo em <b>Archon Aurelius</b> falando <span class="sp-code-pill">hi</span> &rarr; <span class="sp-code-pill">astral</span> &rarr; <span class="sp-code-pill">yes</span> para despertar os <b>62 artefatos Lv. 401+</b> (<i>Crypt, Sanguine, Grand Sanguine &amp; Moonsilver</i>).
				</div>

				<div class="sp-steps-grid" style="grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));">
					<div class="sp-step-box">
						<span class="sp-step-num" style="background:#4c1d95; color:#f3e8ff;">Tier 3 - Etapa 1</span>
						<h4>Sintonização Astral (40 Apex)</h4>
						<p>Exige <b>Tier 2 ativo + Nível 700+</b>. Abata <b>40 criaturas apex</b> em <i>Soul War, Gnomprona (Primal) ou Rotten Blood</i>.</p>
					</div>
					<div class="sp-step-box">
						<div class="sp-step-sprite"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/10158.gif') : './images/items/10158.gif', ENT_QUOTES, 'UTF-8') . '" width="32" height="32" alt="Catalisador Astral" title="Catalisador Astral (Soulbound)"></div>
						<span class="sp-step-num" style="background:#4c1d95; color:#f3e8ff;">Tier 3 - Etapa 2</span>
						<h4>Catalisador Astral (Solo 8 min)</h4>
						<p>Fale <span class="sp-code-pill">astral</span> para receber o <b>Catalisador Astral</b> (<code>id=10158</code>). Use-o sem PZ Lock para entrar no <b>Santuário Astral</b> solo contra o <b>Soberano Astral</b> (88k–108k HP; 60% HP invoca 2 <i>Astral Resonance</i>, 25% HP invoca <i>Astral Singularity</i>)!</p>
					</div>
					<div class="sp-step-box">
						<div class="sp-step-sprite"><img src="' . htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('./images/items/10155.gif') : './images/items/10155.gif', ENT_QUOTES, 'UTF-8') . '" width="32" height="32" alt="Núcleo Astral Desperto" title="Núcleo Astral Desperto (Soulbound)"></div>
						<span class="sp-step-num" style="background:#4c1d95; color:#f3e8ff;">Tier 3 - Etapa 3</span>
						<h4>Núcleo &amp; Soberano Astral</h4>
						<p>Entregue o <b>Núcleo Astral Desperto</b> (<code>id=10155</code>) a Archon Aurelius falando <span class="sp-code-pill">astral</span> para obter a conquista <i>Astral Sovereign</i> e liberar todo o arsenal 401+!</p>
					</div>
				</div>

				<div class="sp-tips-grid">
					<div class="sp-feature-box">
						<h4>Regras das Provações &amp; Anti-Exploit</h4>
						<p>Tanto no Santuário Primordial (<b>7 min</b>) quanto no Santuário Astral (<b>8 min</b>), morrer ou desconectar encerra a instância com segurança — basta solicitar novo Catalisador ao NPC sem refazer os abates. Todos os itens da quest são <b>100% Soulbound</b>.</p>
					</div>
					<div class="sp-feature-box">
						<h4>Sistema Multi-Tier &amp; Look Inteligente (Client v1.4.12)</h4>
						<p>Em equipamentos <b>Multi-Tier</b>, a moldura pulsante (<b>Verde / Roxo / Dourado-Alaranjado</b>) e o poder ativo refletem sempre o <b>maior Tier desbloqueado</b>, enquanto o <b>Look</b> indica discretamente quando ainda há uma evolução Primordial ou Astral adormecida. No painel <b>Poderes Ocultos</b> in-game, acompanhe o progresso e filtre entre <span class="sp-code-pill">Todos | T1 | T2 | T3</span>.</p>
					</div>
					<div class="sp-feature-box">
						<h4>Equilíbrio em PvE &amp; PvP</h4>
						<p>Todos os <b>657 equipamentos</b> (incluindo os <b>63 Multi-Tier</b> entre T1/T2/T3) respeitam tetos globais de mitigação, esquiva, crítico, leech e reflexão, cooldowns internos e substituição automática sem soma duplicada entre Tiers.</p>
					</div>
				</div>

				<div style="text-align:center; margin-top:12px; display:flex; flex-wrap:wrap; justify-content:center; gap:10px;">
					<a href="?subtopic=hidden_affinities" class="sp-cta-btn">Abrir Codex 3 Tiers (657 Itens c/ Atributos Base) &rarr;</a>
					<button type="button" class="sp-cta-btn" onclick="spActivateMainTab(\'journey\'); window.scrollTo({top:0, behavior:\'smooth\'});">Precisa da Super Classe antes? Ver Jornada Lv. 400+ &rarr;</button>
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
		if (h === "journey" || h === "npc" || h === "affinity" || h === "tier2" || h === "all" || h === "classes") {
			spActivateMainTab(h);
		} else if (h === "tier2-quest") {
			spActivateMainTab("tier2");
			var t2El = document.getElementById("tier2-quest");
			if (t2El && t2El.scrollIntoView) {
				setTimeout(function() { t2El.scrollIntoView({ behavior: "smooth", block: "start" }); }, 60);
			}
		} else if (h.indexOf("class-") === 0) {
			var cid = parseInt(h.replace("class-", ""), 10);
			var linMap = {11:"sorcerer",12:"sorcerer",19:"sorcerer",13:"druid",14:"druid",15:"paladin",16:"paladin",17:"knight",18:"knight",22:"monk",23:"monk"};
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
