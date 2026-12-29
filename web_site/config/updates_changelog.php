<?php
if (!defined('INITIALIZED')) {
	exit;
}

/**
 * Categorias visuais para novidades significativas mostradas aos jogadores.
 */
function getServerUpdatesCategories()
{
	return array(
		'sistema' => array(
			'label' => 'Novo Sistema',
			'color' => '#b83b1d',
			'bg' => '#fdeae3',
		),
		'expansao' => array(
			'label' => 'Expansão & Eventos',
			'color' => '#6b3fa0',
			'bg' => '#f2eafb',
		),
		'balanceamento' => array(
			'label' => 'Balanceamento & Loja',
			'color' => '#b78916',
			'bg' => '#fcf5de',
		),
		'seguranca' => array(
			'label' => 'Mapa & Segurança',
			'color' => '#0277bd',
			'bg' => '#e3f3fc',
		),
	);
}

/**
 * Catalogo cronologico (mais recente primeiro) de novidades significativas do servidor.
 * Regra editorial (AGENTS.md): registrar apenas novidades que impactam diretamente o jogador.
 */
function getServerUpdatesFeed()
{
	return array(
		array(
			'id' => '2026-12-28-sprites-oficiais-poderes-ocultos-multitier-v1411',
			'date' => '2026-12-28',
			'category' => 'sistema',
			'featured_home' => true,
			'title' => 'Poderes Ocultos Multi-Tier (63 Relíquias em Evolução), Sprites Oficiais Restauradas & Client v1.4.11',
			'summary' => 'Grande atualização visual e de progressão de endgame: 63 equipamentos icônicos e veteranos passaram a evoluir apenas o Poder Oculto entre Tiers 1, 2 e 3 assim que o jogador cumprir o nível mínimo E completar as respectivas Quests de Despertar Primordial (Lv. 550+ + {primordial}) e Astral (Lv. 700+ + {astral}), mantendo todos os atributos originais dos itens inalterados e substituindo o Tier inferior de forma equilibrada; além disso, 24 itens, baús e equipamentos (incluindo Corrupted Moonsilver, Rattica, Demon Powered/Mercenary Shield e cofres) receberam suas sprites oficiais reais no Desktop e WebClient v1.4.11.',
			'sprites' => array(
				array('id' => 40231, 'label' => 'Corrupted Moonsilver Ashstrider (Sprite Oficial Animada)'),
				array('id' => 40232, 'label' => 'Corrupted Moonsilver Flamestrider (Sprite Oficial Animada)'),
				array('id' => 2472,  'label' => 'Magic Plate Armor (Multi-Tier T1 • T2 • T3)'),
				array('id' => 40390, 'label' => 'Coffret of the Inferniarch (Sprite Corrigida)'),
			),
			'highlights' => array(
				'Sistema Multi-Tier nos Poderes Ocultos (63 Equipamentos): clássicos e peças-chave como Magic Plate Armor, Blue Robe, Dwarven Armor/Legs, Golden Legs/Boots, BoH, Soft Boots, Ferumbras\' Hat, SoV, Great Axe, Warsinger Bow, Destruction, Lion, Eldritch, Falcon, Soul War e peças de Monk evoluem seu Poder Oculto de forma balanceada em combinações T1+T2+T3 (20), T1+T3 (12), T1+T2 (14) e T2+T3 (17), sempre superando seu Tier anterior sem alterar os status originais do equipamento.',
				'Evolução por Quest + Substituição (Zero Exploit): apenas o nível não ativa Tiers 2 ou 3 — é obrigatório concluir as Quests Despertar Primordial (Lv. 550+ com {primordial}) e Despertar Astral (Tier 2 + Lv. 700+ com {astral}) em Archon Aurelius; ao equipar um item Multi-Tier, somente o maior Tier já desbloqueado é ativado (substituindo o anterior sem acumular efeitos) com paridade justa entre as 11 Super Classes.',
				'Look Inteligente, Molduras Pulsantes & Codex Renovado: o Look in-game mostra o poder do maior Tier ativo e avisa discretamente quando há um Tier superior ainda adormecido; a moldura pulsante no jogo e no Perfil do Personagem prioriza sempre Verde (T1) -> Roxo (T2) -> Dourado-Alaranjado (T3), e o Codex no site separa descobertas por Tier com sigilo preservado.',
				'24 Sprites Oficiais Restauradas (Zero IA): substituídos placeholders, cópias e ícones trocados das botas/calças Corrupted Moonsilver (com animações oficiais), conjunto Rat/Greedking (Quivers, Claws, Shield, Ratbooks, Ratwear), Demon Powered Shield, Mercenary Shield, Moonsilver Ingot, Gilded Rat Coin, Coffret of the Inferniarch, Moonsilver Coffer, Graveborn Vault Chest e cadáver do boss Phosphorus no Client v1.4.11, WebClient e miniaturas do site.',
			),
			'links' => array(
				array('label' => 'Codex Multi-Tier', 'href' => '?subtopic=hidden_affinities'),
				array('label' => 'Guia Super Promoções', 'href' => '?subtopic=super_promotions'),
				array('label' => 'Download Client v1.4.11', 'href' => '?subtopic=downloads'),
			),
		),
		array(
			'id' => '2026-12-28-monk-poderes-3tiers-levers-solo-v148',
			'date' => '2026-12-28',
			'category' => 'sistema',
			'featured_home' => true,
			'title' => 'Poderes Ocultos em 3 Tiers (550/700), Codex Reorganizado, Spells do Monk, Alavancas Solo c/ Aviso, Mounts de Token & Client v1.4.8',
			'summary' => 'Atualização abrangente de progressão, combate e qualidade de vida: Poderes Ocultos divididos em 3 Tiers (Tier 2 rebalanceado para Level 550+ e novo Tier 3 Astral no Level 700+), Codex do site agrupado por categoria e ordem de força com atributos reais de items.xml, auditoria completa das spells do Monk, liberação de alavancas/bosses multiplayer para 1+ player com confirmação de risco, correção dos itens de outfit/mount da Loja de Tokens e Client v1.4.8 com preservação de rolagem.',
			'sprites' => array(
				array('id' => 9941, 'label' => 'Catalisador Primordial (Tier 2 • Lv. 550+)'),
				array('id' => 10158, 'label' => 'Catalisador Astral (Tier 3 • Lv. 700+)'),
				array('id' => 40355, 'label' => 'Stellar Moonsilver Katar (Tier 3)'),
				array('id' => 24763, 'label' => 'Montarias & Outfits (Loja de Tokens)'),
			),
			'highlights' => array(
				'Poderes Ocultos em 3 Tiers (460 / 135 / 62 Itens): Tier 1 (< Lv. 300) automático na Super Classe; Tier 2 (Lv. 300–400: Falcon, Eldritch, Naga, Soul War e Primal) agora acessível no Nível 550+ via {primordial}; e NOVO Tier 3 — Despertar Astral (Lv. 401+: Crypt, Sanguine & Moonsilver) disponível no Nível 700+ via {astral} em Archon Aurelius com santuário instanciado solo contra os Soberanos Astrais.',
				'Novo Codex de Poderes Ocultos no Site: navegação fluida entre Tiers 1/2/3 e Super Classes, separação clara por tipo de equipamento (Swords, Axes, Clubs, Fist, Distance, Wands/Rods, Spellbooks, Escudos, Elmos, Armaduras, Calças, Botas, Amuletos e Anéis) em ordem crescente do mais fraco ao mais forte, exibindo todos os atributos base reais sem spoiler dos poderes (revelados apenas no Look in-game).',
				'Auditoria das Spells do Monk: Virtues de Crítico (+6% crit) e Mitigação defensiva ativas em combate, consumo de Harmonia/Chi apenas em acerto/cura efetiva, checagens de mesmo andar em curas/buffs de grupo e escalonamento corrigido nas artes de Storm/Jade Monk.',
				'Alavancas Solo com Aviso de Risco: todas as quests e bosses de alavanca multiplayer agora permitem entrada solo ou em grupo reduzido mediante janela de confirmação explícita de risco (bot-safe via Client v1.4.8), mantendo entrada instantânea sem popup quando o time completo estiver nos pisos.',
				'Outfits & Mounts por Token Corrigidos + Client v1.4.8: itens de desbloqueio da Loja de Tokens devidamente registrados e protegidos contra desperdício caso você já possua a montaria/outfit; Hunt Analyser, Poderes Ocultos (com filtro T1/T2/T3) e demais painéis dinâmicos agora preservam a posição da barra de rolagem ao atualizar.',
			),
			'links' => array(
				array('label' => 'Codex 3 Tiers', 'href' => '?subtopic=hidden_affinities'),
				array('label' => 'Guia Super Promoções', 'href' => '?subtopic=super_promotions'),
				array('label' => 'Loja de Tokens', 'href' => '?subtopic=eventshop'),
				array('label' => 'Download Client v1.4.8', 'href' => '?subtopic=downloads'),
			),
		),
		array(
			'id' => '2026-12-28-familiares-economia-hotbar-client-v146',
			'date' => '2026-12-28',
			'category' => 'balanceamento',
			'featured_home' => true,
			'title' => 'Reformulação de Loterias, Daily & Tokens, Reward Chest Infinito (7d), Familiares Aliados, !hotbar & Client v1.4.7',
			'summary' => 'Grande pacote de qualidade de vida, economia equilibrada e identidade visual oficial nos Clients: Reward Chest sem limite de bolsas com expiração automática de 7 dias, familiares tratados como aliados reais com comando !dismiss, !hotbar isolada por personagem com poções automáticas, Loterias/Daily/Loja de Tokens reformuladas e substituição completa dos ícones do Monk e animações das Super Classes.',
			'sprites' => array(
				array('id' => 36063, 'label' => 'Sovereign Elixir (Loja de Tokens / Bosses)'),
				array('id' => 32387, 'label' => 'Armas de Treino Duráveis (Token Shop)'),
				array('id' => 26029, 'label' => 'Ultimate Mana Potion'),
				array('id' => 37049, 'label' => 'Bag You Desire'),
			),
			'highlights' => array(
				'Reward Chest Infinito & Expiração de 7 Dias: agora é possível acumular quantas bolsas de recompensa desejar no Reward Chest sem bloqueio de slots; bolsas não resgatadas expiram automaticamente após 7 dias para manter o baú limpo e ágil.',
				'Familiares Aliados + Comando !dismiss / !familiar: familiares de todas as vocações agora são reconhecidos como aliados reais (nunca selecionados pelo Battle, alvo ou GameBot em caçadas) e podem ser dispensados a qualquer momento com !dismiss, !familiar ou clique direito ("Dispensar Familiar").',
				'!hotbar Revisada & Isolada por Personagem: cada personagem agora salva sua própria hotbar separadamente (sem vazar entre personagens/contas), com revisão de todas as classes (incluindo Monk e Super Classes) e preenchimento automático das poções corretas por level e vocação.',
				'Economia & Recompensas Calibradas: Daily Reward de 7 dias, Caixa Misteriosa, Loteria Online (escalando com a população online) e Loja de Tokens ampliada para 40 itens — com consumíveis, armas de treino, utilidades e equipamentos raros balanceados sem inflacionar sets endgame.',
				'Visual Autêntico nos Clients (Desktop v1.4.7 + WebClient): todos os 25 ícones oficiais de magias do Monk integrados junto de ícones RPG e animações de combate e mísseis revisados para as Super Classes (mantendo as auras originais), sincronizados via Auto-Updater (v1.4.7) e WebClient.',
			),
			'links' => array(
				array('label' => 'Guia Daily Reward', 'href' => '?subtopic=dailyreward'),
				array('label' => 'Loterias & Eventos', 'href' => '?subtopic=worldevents'),
				array('label' => 'Loja de Tokens', 'href' => '?subtopic=eventshop'),
				array('label' => 'Download Client v1.4.7', 'href' => '?subtopic=downloads'),
			),
		),
		array(
			'id' => '2026-12-28-radiant-dreamcourts-endgame-v142',
			'date' => '2026-12-28',
			'category' => 'expansao',
			'featured_home' => true,
			'title' => 'Expansão Thalassara & Radiant Ascendancy Real (15.32), Arenas de Dream Courts, Hunts Endgame & Client v1.4.3',
			'summary' => 'Grande atualização de conteúdo endgame e integridade do mundo: estreia o mapa oficial completo de Thalassara, Salgadora, Moonstone Crater e o Castelo da Radiant Ascendancy com os 11 NPCs da ilha (Captain Corsarah, Mayor Pocaro, Wayland Smythers, Doctor Marrow e moradores) e spawns reais, além das arenas oficiais completas de The Dream Courts, reforço de spawns em 9 áreas endgame, ajustes em Goshnar’s Megalomania / Primal Menace e sincronização do Client v1.4.3.',
			'images' => array(
				array(
					'src' => './images/updates/endgame_expansions_showcase.jpg',
					'alt' => 'Expansões Endgame — Thalassara, Dream Courts e Hunts Revisadas',
					'caption' => 'Thalassara / Radiant Ascendancy (mapa real 15.32), Dream Scar Arena e expansões endgame disponíveis (Client v1.4.3).'
				),
			),
			'sprites' => array(
				array('id' => 24665, 'label' => 'Dream Talisman (Dream Courts)'),
				array('id' => 37049, 'label' => 'Bag You Desire (Soul War)'),
				array('id' => 39170, 'label' => 'Bag You Covet (Rotten Blood)'),
				array('id' => 38768, 'label' => 'Primal Bag (Primal Ordeal)'),
			),
			'highlights' => array(
				'Thalassara, Salgadora, Moonstone Crater & Castelo da Radiant Ascendancy (Lv. 400+): mapa oficial 15.32 portado integralmente com +640 elementos arquiteturais, spawns reais (Radiant Acolyte, Inquisitor, Paragon, Warden, Zealot, variações Devoted Radiant, Moonstone Excavator/Overseer e Cult Initiate) e os 11 NPCs da ilha — viaje com Navigator Marwen ({thalassara}, {salgadora} ou {radiant}) ou retorne por Captain Corsarah.',
				'The Dream Courts Completo & Arena Diária (Dream Scar): acessos integrados a Summer e Winter Court, novos spawns no subsolo da Buried Cathedral e arenas oficiais da rotação diária (Plagueroot, Malofur Mangrinder, Maxxenius, Alptramun e Izcandar the Banished), além de The Nightmare Beast e Faceless Bane.',
				'Hunts Endgame & Bosses Revisados: mecânica completa dos 4 Aspects of Power no Goshnar’s Megalomania (Soul War), ajustes em The Primal Menace e novos spawns em Inferniarch, Podzilla, Candia, Nimmersatt, Iksupan/Mitmah (incluindo Iks Ahpututu e Mitmah Seer), Ingol, Kilmaresh, Pirats e Graveborn.',
				'Clients Desktop (.exe) & WebClient v1.4.3: novo Tibia.dat/Tibia.spr com sprites 15.32, minimapa completo regenerado, 1.019 marcadores de NPCs e sincronização automática via Auto-Updater.',
			),
			'links' => array(
				array('label' => 'Explorar Codex Tier 1 & Tier 2', 'href' => '?subtopic=hidden_affinities'),
				array('label' => 'Download do Client v1.4.3', 'href' => '?subtopic=downloads'),
			),
		),
		array(
			'id' => '2026-12-27-monk-super-classes-expansoes',
			'date' => '2026-12-27',
			'category' => 'expansao',
			'featured_home' => true,
			'title' => 'Nova Vocação Oficial Monk, Storm & Jade Monk (Super Classes), +330 Itens & Novas Regiões (v1.4.0)',
			'summary' => 'Chegou ao servidor a 5ª linhagem jogável — Monk & Exalted Monk — junto de suas duas Super Classes exclusivas no Nível 400+ (Storm Monk e Jade Monk), uma megamigração de 330 novos equipamentos/itens, mais de 65 criaturas e chefes em novas regiões do mapa e a expansão dos Poderes Ocultos Tier 1 & Tier 2 para todas as classes.',
			'images' => array(
				array(
					'src' => './images/super_promotions/class_art_22.jpg',
					'alt' => 'Storm Monk — Super Classe (Exalted Monk)',
					'caption' => 'Storm Monk (Lv. 400+): Punho da Tormenta Voltaica com combos Energy+Físico, Harmonia (0–5) e Cargas da Tormenta.'
				),
				array(
					'src' => './images/super_promotions/class_art_23.jpg',
					'alt' => 'Jade Monk — Super Classe (Exalted Monk)',
					'caption' => 'Jade Monk (Lv. 400+): Guardião do Santuário de Jade com Earth+Físico, Selos de Jade, Escudo de Bambu e cura em grupo.'
				),
			),
			'sprites' => array(
				array('id' => 40337, 'label' => 'Grand Sanguine Claws'),
				array('id' => 40332, 'label' => 'Draining Inferniarch Claws'),
				array('id' => 40334, 'label' => 'Falcon Sai'),
				array('id' => 40178, 'label' => 'Merudri Battle Mail'),
			),
			'highlights' => array(
				'Classe Oficial Monk & Exalted Monk: já disponível na criação de personagem, Oracle/Dawnport, poções, armas de treino (Gold & VIP), Tasks, Daily Reward, familiares Omniphant/Moonhunter, !hotbar e 25 magias oficiais com mecânica de Harmonia (0–5), Serenidade e 3 Virtudes Sagradas.',
				'Duas Super Classes de Monge (Lv. 400+): enfrente Ascension Grandmaster Kailor na Arena do Lótus Celestial e escolha entre Storm Monk (Outfits #1249/#1250, Aura Trovão Celeste, 8 magias Energy+Físico) ou Jade Monk (Outfits #1251/#1252, Aura Lótus Esmeralda, 8 magias Earth+Físico + Escudo de Bambu) — e no Nível 800+ enfrente o Eco Primordial de Kailor.',
				'Expansão Massiva de Mundo, Quests & Chefes: mais de 330 equipamentos e itens inéditos distribuídos entre Blue Valley (10 Altares do Monge), Azzilon Castle (Arbaziloth & Doomforge), Podzilla (The Rootkraken), Candia (Sugar Daddy/Mommy), Nimmersatt (Dragolisk/Mega Dragon), Iksupan (Ahau/Mitmah Vanguard), Ingol (The Monster), Kilmaresh (Urmahlullu), Feaster of Souls (The Pale Worm), Pirats (Ratmiral Blackwhiskers) e Graveborn/Moonsilver.',
				'Poderes Ocultos Tier 1 & Tier 2 Balanceados: agora são 657 equipamentos (460 Tier 1 < Lv. 300 e 197 Tier 2 Lv. 300+) e 1.267 ressonâncias distribuídas pelas 11 Super Classes com suporte a Fist Fighting, respeitando todos os tetos globais de PvE e PvP.',
				'Clients Desktop v1.4.0 & WebClient Sincronizados: novos outfits, efeitos, sprites, ícones de magias, minimapa completo e janelas do jogo atualizados com Auto-Updater automático.',
			),
			'links' => array(
				array('label' => 'Criar Personagem Monk Agora', 'href' => '?subtopic=accountmanagement'),
				array('label' => 'Guia das 11 Super Classes (Storm & Jade Monk)', 'href' => '?subtopic=super_promotions&lineage=monk'),
				array('label' => 'Explorar Codex Tier 1 & Tier 2 (657 Itens)', 'href' => '?subtopic=hidden_affinities'),
			),
		),
		array(
			'id' => '2026-12-26-poderes-ocultos-tier2-lv800',
			'date' => '2026-12-26',
			'category' => 'sistema',
			'featured_home' => true,
			'title' => 'Quest Despertar Primordial (Lv. 800+) & Poderes Ocultos em 2 Tiers para Itens 300+ (v1.3.5)',
			'summary' => 'Os Poderes Ocultos agora se dividem tecnicamente em 2 Tiers! Peças abaixo do Nível 300 formam o Tier 1 (automático ao ascender em uma Super Classe), enquanto todas as 74 relíquias endgame de Nível 300+ obtíveis in-game (Falcon, Eldritch, Naga, Soul War, Primal e Sanguine) inauguram o Tier 2 — desbloqueado após alcançar o Nível 800+ e concluir a nova quest imersiva Despertar Primordial em Santuário solo instanciado.',
			'images' => array(
				array(
					'src' => './images/super_promotions/tier2_primordial_awakening.jpg',
					'alt' => 'Despertar Primordial — Equipamentos Tier 2 (Lv. 300+)',
					'caption' => 'Despertar Primordial (Lv. 800+): libera os Poderes Ocultos Tier 2 em 74 equipamentos endgame Lv. 300–600.'
				),
				array(
					'src' => './images/super_promotions/tier2_sanctuary_duel.jpg',
					'alt' => 'Santuário Primordial — Duelo Solo Lv. 800+',
					'caption' => 'Duelo solo no Santuário Primordial contra o Eco Primordial (Fase 2 invoca 2 Ressonâncias Primordiais aos 50% de vida).'
				),
			),
			'sprites' => array(
				array('id' => 39164, 'label' => 'Grand Sanguine Coil (Tier 2 Lv. 600)'),
				array('id' => 37037, 'label' => 'Soulshredder (Tier 2 Lv. 400)'),
				array('id' => 38601, 'label' => 'Spiritthorn Armor (Tier 2 Lv. 400)'),
				array('id' => 9941, 'label' => 'Catalisador Primordial (Lv. 800+)'),
			),
			'highlights' => array(
				'Classificação em 2 Tiers (434 equipamentos / 753 ressonâncias): o Tier 1 (< Nv. 300: 360 peças) desperta automaticamente na ascensão; os 16 itens Nível 300 migrados (Falcon, Eldritch Folio/Tome, Midnight Tunic e Dawnfire Pantaloons) juntam-se a Naga, Soul War, Primal, Sanguine e Grand Sanguine no Tier 2 (74 peças / 169 ressonâncias) com correções de vocação.',
				'Nova Quest "Despertar Primordial" (Nível 800+): fale {primordial} com Archon Aurelius no terraço sul de Thais (32342, 32269, 6), abata 30 criaturas de caçadas Lv. 300+ (Falcons, Cobras, Nagas, Soul War, Gnomprona ou Rotten Blood), conquiste o Núcleo Primordial vencendo o Eco Primordial da sua linhagem no Santuário solo instanciado (Fase 2 aos 50% HP) e sele o despertar.',
				'Balanceamento Estrito & Transparência no Look: os poderes Tier 2 focam em sinergias táticas, cargas, ecos e mitigação controlada dentro dos tetos do servidor (com ICDs e 50% em PvP). Ao dar Look em itens 300+, personagens sem o Despertar Primordial veem o aviso de requisito.',
				'HUD In-Game & Codex v1.3.5: janela de Poderes Ocultos atualizada no Desktop (.exe + Auto-Updater) e WebClient com indicador do Despertar Primordial, filtros Tudo | Tier 1 | Tier 2 e seções separadas — além do Codex e tutorial ilustrado passo a passo no site.',
				'Torre da Ascensão Renovada (Thais Sul): o prédio de Archon Aurelius manteve suas dimensões originais, mas foi reconstruído em mármore branco, tapetes contínuos, vitrais, fontes cristalinas e Observatório Celeste — em Protection Zone em todos os pavimentos e habitado pelos pacíficos Guardião de Mármore (z=7), Cronista Lyra na Biblioteca (z=3) e Centelha Astral no topo (z=0).',
			),
			'links' => array(
				array('label' => 'Tutorial Completo: Despertar Primordial (Lv. 800+)', 'href' => '?subtopic=super_promotions&tab=tier2#tier2-quest'),
				array('label' => 'Explorar Codex Tier 1 & Tier 2', 'href' => '?subtopic=hidden_affinities'),
				array('label' => 'Guia das Super Promoções', 'href' => '?subtopic=super_promotions'),
			),
		),
		array(
			'id' => '2026-12-26-tempest-sorcerer-expurgo-endgame',
			'date' => '2026-12-26',
			'category' => 'expansao',
			'featured_home' => true,
			'title' => 'Tempest Sorcerer (9ª Super Classe), Expurgo Temático de Magias & Novas Mecânicas Endgame (v1.3.4)',
			'summary' => 'Grande expansão de identidade e gameplay endgame: nasceu a 9ª Super Classe oficial — Tempest Sorcerer (Senhor da Tormenta) para Master Sorcerer — com kit elétrico puro, Cadeia Voltaica, Outfit (#1245/#1246), Aura animada (#217) e 76 Poderes Ocultos. Além disso, todas as 9 Super Classes perderam magias base contraditórias e receberam 44 substitutas temáticas inéditas (pixel art nova), junto de mecânicas endgame e reforço de viabilidade solo segura em PvE e PvP.',
			'images' => array(
				array(
					'src' => './images/super_promotions/class_art_19.jpg',
					'alt' => 'Tempest Sorcerer — 9ª Super Classe (Master Sorcerer)',
					'caption' => 'Tempest Sorcerer (Outfits #1245 M / #1246 F & Aura #217): a 9ª Super Classe focada em Energy puro & Cadeia Voltaica.'
				),
			),
			'sprites' => array(
				array('id' => 21699, 'label' => 'Trapped Lightning (Poder Oculto Tempest)'),
				array('id' => 36363, 'label' => 'Lion Wand (Poder Oculto Tempest)'),
				array('id' => 12878, 'label' => 'Ascended Arcane Phial'),
				array('id' => 9980, 'label' => 'Selo da Ascensão'),
			),
			'highlights' => array(
				'Nova 9ª Super Classe — Tempest Sorcerer (Master Sorcerer Lv. 400+): acumula Cargas Tempestade (0–4), dispara Cadeia Voltaica saltando entre inimigos, 7 magias endgame (Volt Bolt ao Maelstrom Apocalypse) com quebra de imunidade, 4 substitutas elétricas base, 76 Poderes Ocultos, interface de 3 caminhos no cliente e suporte completo no !hotbar.',
				'Expurgo & 44 Substituições Temáticas 1:1: cada Super Classe agora é fiel ao seu arquétipo (ex.: Inferno é 100% Fogo/Solar sem Energy base; Void é 100% Death/Vazio sem Fire/Energy base; Terra é Earth/Cura sem Ice; Frost é Ice sem Earth; Holy & Iron têm versões e munições exclusivas; Blood & Templar têm posturas dedicadas).',
				'Novas Mecânicas Endgame & Viabilidade Solo Segura: Rastro de Brasas (Inferno), Entropia 0–5 (Void), Sobrecura Simbiótica com Escudo/Espinhos solo (Terra), Espelho 2 Cargas (Frost), Chuva Seráfica em 3 Selos (Holy), Concussão de Bastião por Shielding (Iron), Sacrifício 5% equilibrado (Blood) e Reflexo Universal Sacro sem penalidade de ataque no Templar (com travas rígidas contra loops infinitos e tetos PvP).',
				'Sincronização Desktop & WebClient v1.3.4: novo Sprite/DAT com 51 ícones inéditos de magia, novos efeitos visuais em pixel art, Outfit #1245/#1246, Aura #217 e Spell List / !hotbar filtrados exatamente por Super Classe.',
			),
			'links' => array(
				array('label' => 'Explorar as 9 Super Classes', 'href' => '?subtopic=super_promotions'),
				array('label' => 'Codex de Poderes Ocultos (625 Ressonâncias)', 'href' => '?subtopic=hidden_affinities'),
			),
		),
		array(
			'id' => '2026-12-26-rebalance-super-classes-outfits-auras',
			'date' => '2026-12-26',
			'category' => 'balanceamento',
			'featured_home' => true,
			'title' => 'Grande Rebalanceamento das Classes, Reformulação das 8 Super Promoções, Outfits & Auras Únicas (v1.3.2)',
			'summary' => 'Auditoria completa aplicada a todas as vocações tradicionais, familiares Lv 200+, armas elementais e as 8 Super Classes! Foram adicionadas 5 novas magias exclusivas (53 no total), soluções de quebra/conversão de imunidades para que nenhuma Super Promoção fique inutilizada em hunts ou bosses, 8 auras exclusivas animadas em sprite art, 8 pares inéditos de outfits masculinas e femininas completas com animação no idle e novos efeitos de magia no Desktop e WebClient (v1.3.2).',
			'sprites' => array(
				array('id' => 9980, 'label' => 'Ascensão (Outfits & Auras)'),
				array('id' => 39163, 'label' => 'Correção Soul/Sanguine ML'),
				array('id' => 29057, 'label' => 'Aljava & Paladinos'),
				array('id' => 31227, 'label' => 'Poções & !hotbar'),
			),
			'highlights' => array(
				'Quebra e Conversão de Imunidades Exclusiva das Novas Magias: apenas as 53 magias exclusivas das 8 Super Classes convertem automaticamente dano bloqueado em elemento secundário balanceado (~58%): Plasma Solar no Inferno, Ressonância Death<->Energy no Void, Esporos Corrosivos no Terra, Estilhaço Cinético no Frost, Luz/Arma no Holy & Iron e Hemorragia/Fervor no Blood & Templar — mantendo ataques básicos, runas e magias clássicas sob as imunidades normais.',
				'5 Novas Magias Exclusivas (Total de 53 Spells): Blazing Tether (Inferno), Void Step (Void), Permafrost Mirror (Frost), Celestial Quiver (Holy Paladin) e Blood Chains (Blood Knight), além de reequilíbrio geral de dano, cooldowns, cura segura no Templar e escala híbrida (Dist+Arma+ML) nos Super Paladinos.',
				'8 Outfits Exclusivas (Masculino & Feminino) com Animação no Idle + 8 Auras Animadas Inéditas: ao ascender (ou ao relogar já ascendido), você desbloqueia automaticamente a outfit exclusiva completa com Addons 1 & 2 e o nome da sua Super Classe (LookTypes 1229–1244) e exibe a nova aura animada exclusiva — sincronizadas no !hotbar e no Cliente v1.3.2.',
				'Classes Tradicionais & Correções Críticas: restaurado o dano completo das armas elementais corpo-a-corpo (Soul/Sanguine/Falcon/Lion/Naga), corrigido +ML perdido em wands/rods End-Game, ajustados Knights/Familiares/Poções e implementadas magias clássicas sincronizadas.',
			),
			'links' => array(
				array('label' => 'Guia das 8 Super Classes', 'href' => '?subtopic=super_promotions'),
				array('label' => 'Codex de Afinidades Ocultas', 'href' => '?subtopic=hidden_affinities'),
			),
		),
		array(
			'id' => '2026-12-25-motor-grafico-shaders-flamefury',
			'date' => '2026-12-25',
			'category' => 'sistema',
			'featured_home' => false,
			'title' => 'Motor Gráfico GLSL (Shaders / 60+ FPS), Outfit Flamefury Mage 64x64 & Estabilidade (v1.2.18)',
			'summary' => 'O cliente Desktop (v1.2.18) traz atualização completa do pipeline gráfico em OpenGL/GLSL (Ctrl+O -> Graphics), suporte a 60–240 FPS sem desfoque de pixel art, suavização de caminhada/transições (g_effects) e a nova arte 64x64 animada (8 frames) da outfit Flamefury Mage (Inferno Sorcerer).',
			'sprites' => array(
				array('id' => 7590, 'label' => 'Shaders & 60+ FPS'),
				array('id' => 1950, 'label' => 'Nitidez HD'),
				array('id' => 2160, 'label' => 'Flamefury Mage 64x64'),
				array('id' => 21584, 'label' => 'Atualização v1.2.18'),
			),
			'highlights' => array(
				'Shaders GLSL de Mapa (Ctrl+O -> Graphics): alterne entre Nitidez HD (Pixel Art nítida), Bloom + Luz Dinâmica, Água Viva com Cáusticas e Atmosfera Noturna com fallback automático caso a GPU não suporte algum efeito.',
				'Shaders de Outfit & Flamefury Mage 64x64: novos estilos visuais (Brilho Dourado e Pulso Arcano), outfit Flamefury Mage (lookType 1228) refeita em 64x64 com caminhada fluida de 8 frames e chamas nas mãos, além de interpolação de caminhada suavizada.',
				'Estabilidade Desktop: correção no encerramento da Action Bar e das caixas/menus pop-up, mantendo todas as novidades do Mapa Interativo, Task Solo Arenas, Async Save e Reward Chest.',
			),
			'links' => array(
				array('label' => 'Baixar Cliente v1.3.1', 'href' => '?subtopic=downloads'),
				array('label' => 'Histórico de atualizações', 'href' => '?subtopic=updates'),
			),
		),
		array(
			'id' => '2026-12-24-task-arena-training-reward-chest',
			'date' => '2026-12-24',
			'category' => 'sistema',
			'featured_home' => true,
			'title' => 'Arenas Solo de Task, Treino por Vocação e Reward Chest Seguro',
			'summary' => 'Os bosses das Tasks agora usam arenas instanciadas exclusivas por jogador, com retorno automático, timeout e limpeza em morte/logout. Itens de treino passaram a respeitar a linhagem das vocações tradicionais e das 8 Super Classes, e o Reward Chest ganhou novas cópias e limpeza segura por confirmação.',
			'sprites' => array(
				array('id' => 21584, 'label' => 'Reward Chest'),
				array('id' => 32124, 'label' => 'Treino Melee'),
				array('id' => 36069, 'label' => 'Treino Distance'),
				array('id' => 36070, 'label' => 'Treino Magic'),
			),
			'highlights' => array(
				'Arena Solo de Task: ao enfrentar o boss, o personagem é teleportado para uma instância exclusiva, com layout amplo para Knights e espaço de kiting para Paladins/Mages; morte, logout ou timeout limpam o boss e retornam o jogador ao templo ou posição de origem.',
				'Treino por Vocação: Sword/Axe/Club para Knights, Distance para Paladins, Wand/Rod mágico para Mages e Fist/Shield/Fishing universais, respeitando todas as 8 Super Classes.',
				'Reward Chest: cópias em Thais, Carlin e Darashia, além do comando simples !clearreward para limpar todas as bolsas da Reward Chest.',
			),
			'links' => array(
				array('label' => 'Guia de Tasks', 'href' => '?subtopic=tasks'),
				array('label' => 'Histórico de atualizações', 'href' => '?subtopic=updates'),
			),
		),
		array(
			'id' => '2026-12-24-mapa-interativo-qol-client',
			'date' => '2026-12-24',
			'category' => 'sistema',
			'featured_home' => true,
			'title' => 'Novo Mapa Interativo Fullscreen + Melhorias de QoL no Cliente (v1.2.11)',
			'summary' => 'O cliente Desktop e o WebClient agora contam com um botão "Expandir" diretamente no minimapa (ao lado do botão "NPC") para abrir o Mapa Interativo do Mundo em tela cheia, com localizador em tempo real de mais de 1.000 NPCs, filtros por serviço (Banco, Poções, Equipamentos, Barcos, Depot, Quests/Bless e Comida), rastreador automático de onde o Rashid está hoje, além de contagem de itens em tempo real na Action Bar, Auto-Stack de backpacks, autonomia do bot em bags fechadas e cronômetro numérico de cooldowns.',
			'sprites' => array(
				array('id' => 1950, 'label' => 'Mapa Interativo'),
				array('id' => 2160, 'label' => 'Localizador de Bancos'),
				array('id' => 7590, 'label' => 'Contagem na Hotbar'),
				array('id' => 30882, 'label' => 'Sets Gnome & Dream Courts'),
			),
			'highlights' => array(
				'Mapa Interativo Expandido no Minimapa: clique em "Expandir" no minimapa (ou no botão do menu superior) para abrir em tela cheia, navegar por andares (PageUp/PageDown), filtrar NPCs por categoria ou buscar por nome/cidade/palavra-chave e marcar destinos no minimapa.',
				'Rastreador Itinerante (Rashid & Yasir): botão dedicado no topo do mapa mostra em qual cidade o Rashid está no dia atual da semana e centraliza instantaneamente.',
				'Action Bar & Backpacks QoL: exibição automática da quantidade total de runas, poções e munições nos slots (incluindo itens em bags fechadas), botão "=" no topo de cada container para agrupar stacks e contagem regressiva numérica nos cooldowns de magia.',
				'Equipamentos Gnome, Dream Courts & Comandos de City War: ativados os bônus de atributos (skills, magic level e proteções) dos conjuntos Gnome (Lv 200+) e Dream Courts (Lv 180–250+), além dos comandos !wardara, !waredron e !warlb.',
			),
			'links' => array(
				array('label' => 'Jogar no WebClient', 'href' => '?subtopic=latestnews'),
				array('label' => 'Histórico de atualizações', 'href' => '?subtopic=updates'),
			),
		),
		array(
			'id' => '2026-12-22-hunts-asura-mirror-summer-court-wz5',
			'date' => '2026-12-22',
			'category' => 'expansao',
			'featured_home' => true,
			'title' => 'The Dream Courts Quest (Myzzi & Vanys), Asura Mirror 4 Andares, Warzone 5 & Rotas End-Game Lv 350+',
			'summary' => 'A quest The Dream Courts agora inicia oficialmente com a NPC Myzzi a nordeste de Edron (33273, 31722, 7), liberando o Dream Talisman, a travessia para Feyrist e a Summer Court com o NPC Vanys, 3 Ward Stones e o Dream Warrior Outfit. Além disso, o Asura Mirror recebeu 4 andares completos e todos os acessos end-game Lv 350+ (Zarganash/Soul War, Rotten Blood, Marapur/Timira e Falcon Bastion) foram revisados e liberados.',
			'sprites' => array(
				array('id' => 34770, 'label' => 'Dream Talisman'),
				array('id' => 34061, 'label' => 'Dream Shroud'),
				array('id' => 34062, 'label' => 'Pair of Dreamwalkers'),
				array('id' => 12206, 'label' => 'Asura Mirror'),
				array('id' => 37050, 'label' => 'Portais End-Game'),
			),
			'highlights' => array(
				'The Dream Courts & Summer Court: fale com Myzzi em Edron (33273, 31722, 7 — hi -> help -> yes) para receber o Dream Talisman, acessar Feyrist/Summer Court (Lv 250+), energizar as 3 Ward Stones e completar a missão de Vanys para conquistar o Dream Warrior Outfit + item raro.',
				'Asura Mirror (4 Andares) & Warzone 5: espelho no Asura Palace (32953, 32672, 7) com 4 andares conectados por rachaduras/escadas destacadas no minimapa, e portal da Warzone 5 no Gnomebase (33010, 31891, 9).',
				'Acessos End-Game Lv 350+ Revisados: portais de entrada/saída de Zarganash (Soul War) em Tiquanda (32885, 32520, 7) e Vengoth (32963, 31496, 7), portal de Vengoth (32955, 31497, 7) para o Blood Vestibule de Rotten Blood (+ Sacrificial Plate com 20x Demonic Essence), alavanca de Timira em Marapur (33810, 32702, 8) + rotas de barco em Thais/Venore/Edron/Port Hope e ritual do Falcon Bastion liberado a qualquer horário.',
			),
			'links' => array(
				array('label' => 'Histórico de atualizações', 'href' => '?subtopic=updates'),
			),
		),
		array(
			'id' => '2026-12-21-loja-sets-endgame',
			'date' => '2026-12-21',
			'category' => 'balanceamento',
			'featured_home' => false,
			'title' => 'Loja Premium Atualizada: Sets Cobra, Lion, Eldritch, Naga, Soul War, Primal & Sanguine',
			'summary' => 'A Loja do Site (?subtopic=shopsystem) recebeu 112 novos itens oficiais das novas expansões nas categorias Itens (Lv 200–300) e Items Vips (Lv 400–600), incluindo armas Sanguine/Grand Sanguine e Bags lendárias com sprites exclusivos.',
			'sprites' => array(
				array('id' => 36454, 'label' => 'Cobra Hood'),
				array('id' => 36368, 'label' => 'Lion Plate'),
				array('id' => 37398, 'label' => 'Gilded Eldritch Claymore'),
				array('id' => 38321, 'label' => 'Dawnfire Sherwani'),
				array('id' => 37049, 'label' => 'Bag You Desire'),
				array('id' => 38601, 'label' => 'Spiritthorn Armor'),
				array('id' => 38768, 'label' => 'Primal Bag'),
				array('id' => 39152, 'label' => 'Grand Sanguine Razor'),
				array('id' => 39159, 'label' => 'Grand Sanguine Bow'),
				array('id' => 39170, 'label' => 'Bag You Covet'),
			),
			'highlights' => array(
				'Categoria Itens (Lv 200–300): Sets completos Cobra, Lion, Eldritch & Gilded Eldritch e Naga (incluindo Enchanted Turtle Amulet).',
				'Categoria Items Vips (Lv 400–600): Sets Soul War, Primal Ordeal (Spiritthorn, Alicorn, Arcanomancer, Arboreal + Anéis Carregados) e Sanguine / Grand Sanguine.',
				'Bags Lendárias na Vitrine: Eldritch Casket, Bag You Desire, Primal Bag e Bag You Covet disponíveis com entrega automática na Inbox.'
			),
			'links' => array(
				array('label' => 'Abrir Loja Premium', 'href' => '?subtopic=shopsystem'),
			),
		),
		array(
			'id' => '2026-12-21-sets-oficiais-cobra-lion-soulwar-eldritch-naga-primal-rottenblood',
			'date' => '2026-12-21',
			'category' => 'expansao',
			'featured_home' => true,
			'title' => 'Mega Expansão End-Game: Cobra, Lion, Soul War, Eldritch, Naga, Gnomprona (Primal) & Rotten Blood (Sanguine)',
			'summary' => 'Chegaram 7 grandes expansões oficiais completas ao servidor com mapas, sprites, NPCs, monstros, bosses e equipamentos fiéis ao TibiaWiki: Cobra Bastion, Lion Sanctum, Soul War (Goshnar & Taints), Warzones 7–9 (Brainstealer), Marapur & Templo Naga (Timira), Gnomprona (Primal Ordeal) e Rotten Blood (Bakragore & Sanguine/Grand Sanguine). Client atualizado para v1.1.8.',
			'images' => array(
				array(
					'src' => './images/updates/endgame_expansions_showcase.jpg',
					'alt' => 'Expansões End-Game: Soul War, Gnomprona e Rotten Blood',
					'caption' => 'Novas regiões, bosses e equipamentos end-game (Lv 250–600) integrados ao mapa e client v1.1.8'
				),
				array(
					'src' => './images/Reward.png',
					'alt' => 'Recompensas oficiais Bag You Desire, Eldritch Casket, Primal Bag e Bag You Covet',
					'caption' => 'Bags de recompensa (Bag You Desire, Eldritch Casket, Primal Bag e Bag You Covet) com itens oficiais'
				),
			),
			'highlights' => array(
				'Cobra Bastion & Lion Sanctum (Lv 220–270): novos acessos e barco de Bounac (John), Scarlet Etzel e Drume com Reward Chest, além dos sets Cobra e Lion completos.',
				'The Soul War (Lv 250+ / Set Lv 400): Flickering Soul em Zarganash, 5 zonas de caça e Goshnar bosses (Malice, Hatred, Spite, Cruelty, Greed e Megalomania), comando !checktaint, mount Phantasmal Jade, outfit Revenant e Bag You Desire com Soul Set completo.',
				'Too Hot to Handle & Within the Tides (Lv 250–300): Warzones 7–9 com The Brainstealer e Eldritch Casket (Set Eldritch + versões Gilded), além de Marapur (acesso de tapete mágico e barco com Ziyad), Templo Naga e Timira the Many-Headed (Set Naga + Enchanted Turtle Amulet).',
				'Primal Ordeal — Gnomprona (Set Lv 400): viagem de barco a vapor por Brodrosch (Kazordoon) ou Gurbasch (Cormaya), carrinhos pelos jardins vulcânicos, Magma Bubble (Fire-Fighter Outfit) e The Primal Menace (mount Noxious Ripptor + Primal Bag com Spiritthorn, Alicorn, Arcanomancer e Arboreal).',
				'Rotten Blood — Bakragore (Set Lv 500–600): acesso com Bloodshade, os 4 santuários de bosses (Murcion, Chagorz, Ichgahal e Vemiath), sistema de 4 Taints para desafiar Bakragore (Decaying Defender Outfit), Altar de corações e Bag You Covet com itens Sanguine e Grand Sanguine.'
			),
			'links' => array(
				array('label' => 'Tasks Diárias & Bosses', 'href' => '?subtopic=tasks'),
				array('label' => 'Download & Client v1.1.8', 'href' => '?subtopic=downloads'),
				array('label' => 'Comandos do Servidor', 'href' => '?subtopic=help_commands'),
			),
		),
		array(
			'id' => '2026-12-21-ordem-do-falcao-bosses-endgame',
			'date' => '2026-12-21',
			'category' => 'expansao',
			'featured_home' => true,
			'title' => 'Ordem do Falcão (Falcon Bastion & Grand Master Oberon) e Recompensas Oficiais de Bosses',
			'summary' => 'Novo acesso ao Falcon Bastion por Edron e Zao, desafio completo com debate contra Grand Master Oberon e drops do Set Falcon (nível 300), além de correções em Heart of Destruction, Ferumbras\' Ascendant, Forgotten Knowledge, Gray Island, Warzones 1–3 e Eruaran.',
			'images' => array(
				array(
					'src' => './images/updates/falcon_bastion_showcase.jpg',
					'alt' => 'Falcon Bastion sobre os penhascos costeiros de Zao',
					'caption' => 'Falcon Bastion — novo acesso por Edron, docas de Zao, mini-bosses e sala de Grand Master Oberon'
				),
				array(
					'src' => './images/Reward.png',
					'alt' => 'Recompensas Oficiais em Reward Chests e Bosses',
					'caption' => 'Reward Chests, Tokens e baús oficiais restaurados em bosses end-game'
				),
			),
			'sprites' => array(
				array('id' => 32414, 'label' => 'Falcon Circlet (Lv 300)'),
				array('id' => 32415, 'label' => 'Falcon Coif (Lv 300)'),
				array('id' => 32416, 'label' => 'Falcon Rod (Lv 300)'),
				array('id' => 32417, 'label' => 'Falcon Wand (Lv 300)'),
				array('id' => 32418, 'label' => 'Falcon Bow (Lv 300)'),
				array('id' => 32419, 'label' => 'Falcon Plate (Lv 300)'),
				array('id' => 32420, 'label' => 'Falcon Greaves (Lv 300)'),
				array('id' => 32421, 'label' => 'Falcon Shield (Lv 300)'),
				array('id' => 32422, 'label' => 'Falcon Escutcheon (Lv 300)'),
				array('id' => 32423, 'label' => 'Falcon Longsword (Lv 300)'),
				array('id' => 32424, 'label' => 'Falcon Battleaxe (Lv 300)'),
				array('id' => 32425, 'label' => 'Falcon Mace (Lv 300)'),
				array('id' => 25377, 'label' => 'Gold Token (HoD)'),
				array('id' => 26342, 'label' => 'Devourer Core'),
				array('id' => 25172, 'label' => 'Silver Token (Ferumbras)'),
			),
			'highlights' => array(
				'Order of the Falcon (The Secret Library): pegue a página secreta no altar ao sul de Edron, ative o ritual com velas acesas e balde de água para cruzar às docas de Zao, libere o atalho de barco após derrotar Grand Canon Dominus e negocie com a Crowned Tree.',
				'Grand Master Oberon & Mini-Bosses: debata usando as frases oficiais durante as fases de imunidade do Oberon (cooldown de 20h, alavanca 1–5 jogadores e Reward Chest com drops Falcon, Spatial Warp Almanac e Grant of Arms), além de Falcon Knights/Paladins, Preceptor Lazare, Grand Chaplain Gaunder e Grand Commander Soeren.',
				'Heart of Destruction & Gold Tokens: World Devourer (20h mini-bosses / 13d 20h final), Eradicator, Rupture e Outburst agora entregam Gold Tokens, Mysterious Remains, itens de plasma/dimensionais e Devourer Core funcional (zera cooldown do World Devourer ao usar).',
				'Ferumbras\' Ascendant, Cledwyn & Addons: todos os 7 bosses de selos (44h), The Shatterer e Ferumbras (13d 20h) geram Reward Chest, o Baú Final de Ferumbras foi desbloqueado (5 Silver Tokens + Rift Warrior outfit) e Cledwyn vende os Addons 1 e 2 de Rift Warrior por 100 Silver Tokens cada.',
				'Forgotten Knowledge, Warzones 1–3, Gray Island & Eruaran: alavancas dos 6 bosses elementais e Baús de Tomes corrigidos com liberação do portal final com Albinius; Jaul/Tanjis/Obujos e Warzones 1–3 desbloqueiam os baús para todos os participantes; Eruaran corrigido para criação Umbral (20 Clusters) e Addons Dream Warden (Mask/Claw).'
			),
			'links' => array(
				array('label' => 'Guia Umbral (Eruaran)', 'href' => '?subtopic=umbral'),
				array('label' => 'Tasks Diárias & Bosses', 'href' => '?subtopic=tasks'),
				array('label' => 'Comandos do Servidor', 'href' => '?subtopic=help_commands'),
			),
		),
		array(
			'id' => '2026-12-20-treino-shield-fishing-autoloot-loja',
			'date' => '2026-12-20',
			'category' => 'balanceamento',
			'featured_home' => true,
			'title' => 'Expansão do Treino (Shielding & Fishing, Base 1h, Auto-Equip), Autoloot Recursivo & Compra em Quantidade',
			'summary' => 'Chegaram os novos Escudos e Varas de Pesca de Treinamento (Básico, Durável e Épico), duração base dobrada para 1 hora ativa com Auto-Equip inteligente ao quebrar, busca recursiva em sub-bags no AutoLoot e compra em múltiplas unidades na Loja do Site.',
			'images' => array(
				array(
					'src' => './images/updates/training_weapons_showcase.jpg',
					'alt' => 'Equipamentos de Treinamento incluindo Shield e Fishing Rod',
					'caption' => 'Treino completo para todas as 8 skills com duração ativa base de 1h'
				),
				array(
					'src' => './images/autoloot/autoloot-ui-config.svg',
					'alt' => 'AutoLoot recursivo em sub-bags com validação de capacidade',
					'caption' => 'AutoLoot agora preenche sub-mochilas internas recursivamente quando a bag principal enche'
				),
			),
			'sprites' => array(
				array('id' => 36072, 'label' => 'Básico Shield (25k | 1h | 1.6x)'),
				array('id' => 36073, 'label' => 'Durável Shield (350 Coins | 6h | 2.2x)'),
				array('id' => 36074, 'label' => 'Épico Shield (750 Coins | 16h | 2.8x)'),
				array('id' => 36075, 'label' => 'Básico Fishing Rod (25k | 1h | 1.6x)'),
				array('id' => 36076, 'label' => 'Durável Fishing Rod (350 Coins | 6h | 2.2x)'),
				array('id' => 36077, 'label' => 'Épico Fishing Rod (750 Coins | 16h | 2.8x)'),
			),
			'highlights' => array(
				'Novas Skills no Treino: Training Shield (Shielding) e Training Fishing Rod (Fishing) disponíveis na versão Básica (25.000 gp nos NPCs Lector, Frodo e Rookgaard Trainer) e nas versões Durável (350 TP$) e Épica (750 TP$) na Loja do Site.',
				'Nova Duração Base (1h Ativa): Básica agora dura 1h ativa (3.600 cargas), Durável dura 6h (21.600 cargas, 2.2x) e Épica dura 16h (57.600 cargas, 2.8x). Cargas descontam somente durante o treino ativo em Training Monks — nunca paradas na mochila ou offline.',
				'Zero Mana/Munição & Anti-Exploit: todas as armas treinam sem gastar mana nem munição e ficam totalmente bloqueadas fora dos Training Monks.',
				'Auto-Equip Inteligente: quando um item de treino quebra, o sistema busca recursivamente nas bags por outro item de treino igual ou faz fallback para equipamento comum compatível (respeitando 1/2 mãos, level e vocação).',
				'AutoLoot Recursivo & Loja em Quantidade: o AutoLoot agora completa stacks e ocupa slots livres em todas as sub-bags respeitando sua capacidade (cap), e a Loja do Site permite comprar até 50 unidades por pedido.'
			),
			'links' => array(
				array('label' => 'Abrir Loja (Categoria Treinamento)', 'href' => '?subtopic=shopsystem&ServiceCategoryID=7'),
				array('label' => 'Guia de AutoLoot (!autoloot)', 'href' => '?subtopic=autoloot'),
			),
		),
		array(
			'id' => '2026-12-20-armas-treino-rookgaard',
			'date' => '2026-12-20',
			'category' => 'sistema',
			'featured_home' => true,
			'title' => 'Armas de Treinamento Consumíveis & Trainers Isolados de Rookgaard',
			'summary' => 'Chegaram 18 armas de treinamento consumíveis (1 mão, mantendo o uso de Shield em paralelo) para Sword, Axe, Club, Distance, Magic Level e Fist Fighting, junto com uma sala de Trainers 100% exclusiva e isolada para Rookgaard.',
			'images' => array(
				array(
					'src' => './images/updates/training_weapons_showcase.jpg',
					'alt' => 'Arsenal de Armas de Treinamento Consumíveis ao lado de um Training Monk',
					'caption' => 'Armas consumíveis para todas as 6 skills (Sword, Axe, Club, Distance, ML e Fist)'
				),
				array(
					'src' => './images/updates/rookgaard_isolated_trainers.jpg',
					'alt' => 'Sala isolada e exclusiva de Trainers em Rookgaard',
					'caption' => 'Nova sala isolada de Rookgaard com 12 cabines, NPC próprio e sem contato com Main'
				),
			),
			'sprites' => array(
				array('id' => 32124, 'label' => 'Básica Sword (15k | 1.6x)'),
				array('id' => 32125, 'label' => 'Básica Axe (15k | 1.6x)'),
				array('id' => 32126, 'label' => 'Básica Club (15k | 1.6x)'),
				array('id' => 32127, 'label' => 'Básica Bow (15k | 1.6x)'),
				array('id' => 32129, 'label' => 'Básica Wand (15k | +45 mana)'),
				array('id' => 36064, 'label' => 'Básica Knuckles Fist (15k | 1.6x)'),
				array('id' => 32384, 'label' => 'Durável Sword (250 Coins | 2.2x)'),
				array('id' => 32385, 'label' => 'Durável Axe (250 Coins | 2.2x)'),
				array('id' => 32386, 'label' => 'Durável Club (250 Coins | 2.2x)'),
				array('id' => 32387, 'label' => 'Durável Bow (250 Coins | 2.2x)'),
				array('id' => 32388, 'label' => 'Durável Wand (250 Coins | +85 mana)'),
				array('id' => 36065, 'label' => 'Durável Knuckles (250 Coins | 2.2x)'),
				array('id' => 36066, 'label' => 'Épica Sword (550 Coins | 2.8x)'),
				array('id' => 36067, 'label' => 'Épica Axe (550 Coins | 2.8x)'),
				array('id' => 36068, 'label' => 'Épica Club (550 Coins | 2.8x)'),
				array('id' => 36069, 'label' => 'Épica Bow (550 Coins | 2.8x)'),
				array('id' => 36070, 'label' => 'Épica Wand (550 Coins | +130 mana)'),
				array('id' => 36071, 'label' => 'Épica Knuckles (550 Coins | 2.8x)'),
			),
			'highlights' => array(
				'Trava rigorosa Anti-Exploit: funcionam exclusivamente em Training Monks (attack="0"); ataques contra outros monstros ou players são bloqueados e não geram skill.',
				'Tier Básico (Gold — 15.000 gp | 1.200 cargas ~30 min | 1.6x / +45 mana/hit): disponível in-game nos NPCs Lector, Frodo e Rookgaard Trainer.',
				'Tiers Durável (250 Coins | 7.200 cargas ~3h | 2.2x) & Épico (550 Coins | 19.200 cargas ~8h | 2.8x): exclusivos na nova categoria Treinamento da Loja do Site.',
				'Rookgaard Isolada: o portal em Rookgaard (32095, 32219, 7) agora aceita apenas vocações de Rookgaard (None, Rook Guard e Rook Recruiter) em uma sala fechada com 12 cabines duplas e sem PvP.'
			),
			'links' => array(
				array('label' => 'Abrir Loja (Categoria Treinamento)', 'href' => '?subtopic=shopsystem'),
				array('label' => 'Ranking & Guia de Rookgaard', 'href' => '?subtopic=rookgaard'),
			),
		),
		array(
			'id' => '2026-12-20-contratos-antiafk-webclient',
			'date' => '2026-12-20',
			'category' => 'sistema',
			'featured_home' => true,
			'title' => 'Contratos Dinâmicos (!contratos), Confirmação Anti-AFK e Web Client',
			'summary' => 'Novo sistema de Contratos Diários & Expedição Semanal por biomas até o Nível 400+, janelas bot-safe em todo o cliente e Web Client WASM jogável direto do navegador.',
			'images' => array(
				array(
					'src' => './images/Reward.png',
					'alt' => 'Sistema de Contratos Dinâmicos e Recompensas',
					'caption' => 'Contratos Diários & Expedição Semanal (!contratos) com XP dinâmica e Golden Token'
				),
				array(
					'src' => './images/autoloot/autoloot-ui-config.svg',
					'alt' => 'Interface bot-safe integrada no OTClientV8 e WebClient',
					'caption' => 'Módulos customizados bot-safe sem roubar foco durante caçadas'
				),
			),
			'highlights' => array(
				'Contratos Diários (3 por dia, 1 reroll gratuito) & Expedição Semanal de 4 biomas com recompensa de XP dinâmico, gold no banco, +stamina e Golden Raid Token.',
				'Sistema Anti-AFK (!confirmar) e central unificada de modais (!daily, !lfg, !eventshop, !tutorial, !comandos) compatíveis com bot ativo.',
				'Web Client WASM disponível pelo botão Jogar no Navegador na página inicial e no menu lateral.'
			),
			'links' => array(
				array('label' => 'Guia de Contratos (!contratos)', 'href' => '?subtopic=contracts'),
				array('label' => 'Comandos do Servidor', 'href' => '?subtopic=help_commands'),
			),
		),
		array(
			'id' => '2026-12-14-super-promocoes-poderes-ocultos',
			'date' => '2026-12-14',
			'category' => 'expansao',
			'featured_home' => false,
			'title' => 'Super Promoções Nível 400+ (8 Super Classes) & Poderes Ocultos',
			'summary' => 'Personagens promovidos no Nível 400+ podem enfrentar a provação solo de Archon Aurelius em Thais para evoluir para 1 de 8 Super Classes definitivas com 48 magias exclusivas e afinidades ocultas em equipamentos.',
			'images' => array(
				array(
					'src' => './images/super_promotions/archon_aurelius.png',
					'alt' => 'Archon Aurelius em Thais',
					'caption' => 'NPC Archon Aurelius — Provação solo sobre os muros de Thais'
				),
				array(
					'src' => './images/super_promotions/class_art_11.jpg',
					'alt' => 'Inferno Sorcerer — Super Promoção',
					'caption' => 'Oito linhagens evoluídas com 48 magias novas e 4 poções exclusivas'
				),
			),
			'highlights' => array(
				'8 evoluções disponíveis: Inferno/Void Sorcerer, Terra/Frost Druid, Holy/Iron Paladin e Blood/Templar Knight.',
				'Desbloqueia 6 magias novas por Super Classe e bônus elementais via Poderes Ocultos nos itens equipados.'
			),
			'links' => array(
				array('label' => 'Ver as 8 Super Classes', 'href' => '?subtopic=super_promotions'),
				array('label' => 'Catálogo de Poderes Ocultos', 'href' => '?subtopic=hidden_affinities'),
			),
		),
		array(
			'id' => '2026-12-13-hunt-analyser',
			'date' => '2026-12-13',
			'category' => 'sistema',
			'featured_home' => false,
			'title' => 'Hunt Analyser em Tempo Real (!hunt)',
			'summary' => 'Medidor de sessão integrado ao cliente e ao AutoLoot para acompanhar XP/h, monstros abatidos, valor de loot, consumo de suprimentos e lucro líquido em tempo real.',
			'images' => array(
				array(
					'src' => './images/home-serverinfo.jpg',
					'alt' => 'Hunt Analyser em tempo real',
					'caption' => 'Acompanhamento automático de sessão e precificação dinâmica'
				),
			),
			'highlights' => array(
				'Use !hunt para abrir o analisador no cliente Desktop ou WebClient sem interromper o combate.',
				'Contabiliza automaticamente gold coletado pelo AutoLoot e suprimentos consumidos.'
			),
			'links' => array(
				array('label' => 'Guia do Hunt Analyser', 'href' => '?subtopic=huntanalyser'),
			),
		),
		array(
			'id' => '2026-12-06-autoloot-tasks-daily-sazonais',
			'date' => '2026-12-06',
			'category' => 'expansao',
			'featured_home' => false,
			'title' => 'AutoLoot, Task System (!task), Daily Reward, Maestria & Sazonais',
			'summary' => 'Grande pacote de sistemas de progressão e qualidade de vida: coleta automática de loot, 34 tasks com bosses, recompensa diária de 7 dias, pontos de Maestria e eventos sazonais nas cidades.',
			'images' => array(
				array(
					'src' => './images/autoloot/autoloot-fluxo.svg',
					'alt' => 'Fluxo do sistema AutoLoot',
					'caption' => 'Coleta automática configurável via !autoloot'
				),
				array(
					'src' => './images/christmas.jpg',
					'alt' => 'Eventos Sazonais nas cidades',
					'caption' => 'Decoração e bônus sazonais (!natal e !anonovo)'
				),
			),
			'highlights' => array(
				'AutoLoot (!autoloot), Task System (!task — 34 missões até Lv 400+), Maestria (!points) e Daily Reward (!daily).',
				'Atmosfera sazonal nas 17 cidades e ranking oficial de Rook Guard / Rook Recruiter no site.'
			),
			'links' => array(
				array('label' => 'AutoLoot', 'href' => '?subtopic=autoloot'),
				array('label' => 'Task System', 'href' => '?subtopic=tasks'),
				array('label' => 'Daily Reward', 'href' => '?subtopic=dailyreward'),
				array('label' => 'Maestria (!points)', 'href' => '?subtopic=mastery'),
			),
		),
	);
}

function formatServerUpdateDate($isoDate)
{
	$ts = strtotime((string)$isoDate);
	if ($ts === false) {
		return htmlspecialchars((string)$isoDate, ENT_QUOTES, 'UTF-8');
	}
	return date('d/m/Y', $ts);
}

/**
 * Emite o CSS compartilhado das novidades uma única vez por request.
 */
function getServerUpdatesCssOnce()
{
	static $emitted = false;
	if ($emitted) {
		return '';
	}
	$emitted = true;

	return '<style>
.su-wrap {
	font-family: Verdana, Arial, Helvetica, sans-serif;
	color: #3b2613;
}
.su-hero-bar {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	justify-content: space-between;
	gap: 10px;
	background: linear-gradient(135deg, #3b2514 0%, #52331a 60%, #2d1b0e 100%);
	border: 1px solid #8c6239;
	border-radius: 5px;
	padding: 10px 13px;
	color: #f3e4c8;
	margin-bottom: 10px;
}
.su-hero-title {
	font-size: 13px;
	font-weight: bold;
	color: #ffe299;
	margin: 0 0 3px 0;
}
.su-hero-sub {
	font-size: 11px;
	color: #ead9b8;
	margin: 0;
	line-height: 1.4;
}
.su-pill-row {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	gap: 6px;
}
.su-pill {
	display: inline-block;
	padding: 4px 9px;
	border-radius: 3px;
	background: rgba(255, 255, 255, 0.12);
	border: 1px solid #9d7344;
	color: #ffe8b3 !important;
	font-size: 10.5px;
	font-weight: bold;
	text-decoration: none !important;
}
.su-pill:hover, .su-pill.is-active {
	background: #8c5a2b;
	border-color: #ffd56b;
	color: #fff !important;
}
.su-card {
	background: #fbf2e3;
	border: 1px solid #a8865c;
	border-radius: 5px;
	padding: 11px 13px;
	margin-bottom: 10px;
	box-shadow: 0 1px 4px rgba(45, 27, 14, 0.12);
}
.su-card-head {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	justify-content: space-between;
	gap: 6px;
	margin-bottom: 6px;
	border-bottom: 1px solid #dcc49e;
	padding-bottom: 6px;
}
.su-card-meta {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	gap: 6px;
}
.su-badge {
	display: inline-block;
	padding: 2px 7px;
	border-radius: 3px;
	font-size: 10px;
	font-weight: bold;
	color: #fff;
	text-transform: uppercase;
	letter-spacing: 0.3px;
}
.su-date {
	display: inline-block;
	padding: 2px 7px;
	border-radius: 3px;
	background: #e9d6b5;
	border: 1px solid #b59465;
	color: #4a2a10;
	font-size: 10px;
	font-weight: bold;
}
.su-title {
	margin: 0 0 6px 0;
	font-size: 13.5px;
	font-weight: bold;
	color: #4b2307;
}
.su-summary {
	margin: 0 0 9px 0;
	font-size: 11px;
	line-height: 1.5;
	color: #3f240e;
}
.su-gallery {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
	gap: 8px;
	margin-bottom: 9px;
}
.su-figure {
	margin: 0;
	background: #23170e;
	border: 1px solid #7d5731;
	border-radius: 4px;
	overflow: hidden;
}
.su-figure a {
	display: block;
}
.su-figure img {
	width: 100%;
	height: 165px;
	object-fit: cover;
	display: block;
}
.su-figure figcaption {
	padding: 5px 8px;
	font-size: 10px;
	color: #f3dfb8;
	background: #332012;
	line-height: 1.35;
}
.su-sprites {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	gap: 4px;
	background: #efe0c6;
	border: 1px solid #c5a374;
	border-radius: 4px;
	padding: 6px 8px;
	margin-bottom: 9px;
}
.su-sprites-label {
	font-size: 10.5px;
	font-weight: bold;
	color: #5a2800;
	margin-right: 4px;
}
.su-sprites img {
	width: 28px;
	height: 28px;
	image-rendering: pixelated;
	background: #231810;
	border: 1px solid #8c6239;
	border-radius: 3px;
	padding: 1px;
}
.su-highlights {
	margin: 0 0 9px 16px;
	padding: 0;
	font-size: 11px;
	line-height: 1.48;
	color: #3a210c;
}
.su-highlights li {
	margin-bottom: 3px;
}
.su-actions {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	gap: 8px;
}
.su-btn {
	display: inline-block;
	padding: 5px 11px;
	background: linear-gradient(180deg, #8c5a2b 0%, #5a381d 100%);
	border: 1px solid #c89b54;
	border-radius: 4px;
	color: #fff6dc !important;
	font-weight: bold;
	font-size: 10.5px;
	text-decoration: none !important;
}
.su-btn:hover {
	filter: brightness(1.12);
}
.su-history-strip {
	background: #f1e0c6;
	border: 1px solid #b59465;
	border-radius: 4px;
	padding: 8px 10px;
}
.su-history-head {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	justify-content: space-between;
	gap: 8px;
	margin-bottom: 6px;
}
.su-history-head strong {
	font-size: 11.5px;
	color: #5a2800;
}
.su-history-list {
	list-style: none;
	margin: 0;
	padding: 0;
}
.su-history-list li {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	gap: 6px;
	padding: 4px 0;
	border-top: 1px dashed #d3b88f;
	font-size: 11px;
}
.su-history-list li:first-child {
	border-top: none;
}
.su-history-list a {
	color: #5a2800 !important;
	font-weight: bold;
	text-decoration: none;
}
.su-history-list a:hover {
	text-decoration: underline;
}
.su-filter-bar {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	justify-content: space-between;
	gap: 10px;
	background: #f1e0c6;
	border: 1px solid #b59465;
	border-radius: 4px;
	padding: 9px 11px;
	margin-bottom: 12px;
}
.su-filter-chips {
	display: flex;
	flex-wrap: wrap;
	gap: 5px;
}
.su-chip {
	display: inline-block;
	padding: 4px 9px;
	border-radius: 3px;
	background: #fbf2e3;
	border: 1px solid #a8865c;
	color: #4a2a10 !important;
	font-size: 10.5px;
	font-weight: bold;
	text-decoration: none !important;
}
.su-chip.is-active, .su-chip:hover {
	background: #5a381d;
	border-color: #c89b54;
	color: #fff6dc !important;
}
@media screen and (max-width: 640px) {
	.su-gallery { grid-template-columns: 1fr; }
	.su-figure img { height: 150px; }
}
</style>';
}

/**
 * Renderiza o card HTML completo de uma novidade.
 */
function renderServerUpdateCard($update, $categories, $options = array())
{
	$id = htmlspecialchars((string)$update['id'], ENT_QUOTES, 'UTF-8');
	$catKey = isset($update['category']) ? (string)$update['category'] : 'sistema';
	$cat = isset($categories[$catKey]) ? $categories[$catKey] : $categories['sistema'];
	$dateLabel = formatServerUpdateDate($update['date']);
	$isCompact = !empty($options['compact']);
	$anchorPrefix = !empty($options['anchor_id']) ? ' id="' . $id . '"' : '';

	$html = '<div' . $anchorPrefix . ' class="su-card" style="border-left:4px solid ' . htmlspecialchars($cat['color'], ENT_QUOTES, 'UTF-8') . ';">';
	$html .= '<div class="su-card-head"><div class="su-card-meta">';
	$html .= '<span class="su-badge" style="background:' . htmlspecialchars($cat['color'], ENT_QUOTES, 'UTF-8') . ';">' . htmlspecialchars($cat['label'], ENT_QUOTES, 'UTF-8') . '</span>';
	$html .= '<span class="su-date">' . $dateLabel . '</span>';
	$html .= '</div>';
	$html .= '<a href="?subtopic=updates#' . $id . '" style="font-size:10px; color:#5a2800; font-weight:bold;">Link no Hist&oacute;rico &rarr;</a>';
	$html .= '</div>';

	$html .= '<h3 class="su-title">' . htmlspecialchars((string)$update['title'], ENT_QUOTES, 'UTF-8') . '</h3>';
	$html .= '<p class="su-summary">' . htmlspecialchars((string)$update['summary'], ENT_QUOTES, 'UTF-8') . '</p>';

	if (!empty($update['images']) && is_array($update['images'])) {
		$images = $isCompact ? array_slice($update['images'], 0, 2) : $update['images'];
		$html .= '<div class="su-gallery">';
		foreach ($images as $img) {
			$src = htmlspecialchars((string)$img['src'], ENT_QUOTES, 'UTF-8');
			$alt = htmlspecialchars((string)($img['alt'] ?? $update['title']), ENT_QUOTES, 'UTF-8');
			$cap = htmlspecialchars((string)($img['caption'] ?? ''), ENT_QUOTES, 'UTF-8');
			$html .= '<figure class="su-figure">';
			$html .= '<a href="' . $src . '" target="_blank" rel="noopener" title="Clique para ampliar a imagem"><img src="' . $src . '" alt="' . $alt . '" loading="lazy"></a>';
			if ($cap !== '') {
				$html .= '<figcaption>' . $cap . '</figcaption>';
			}
			$html .= '</figure>';
		}
		$html .= '</div>';
	}

	if (!empty($update['sprites']) && is_array($update['sprites'])) {
		$html .= '<div class="su-sprites"><span class="su-sprites-label">Itens da Atualiza&ccedil;&atilde;o:</span>';
		foreach ($update['sprites'] as $sp) {
			$spId = (int)$sp['id'];
			$spTitle = htmlspecialchars((string)($sp['label'] ?? ('Item #' . $spId)), ENT_QUOTES, 'UTF-8');
			$spFs = __DIR__ . '/../images/items/' . $spId . '.gif';
			$spVer = @is_file($spFs) ? (int)@filemtime($spFs) : 0;
			$spSrc = './images/items/' . $spId . '.gif' . ($spVer > 0 ? ('?v=' . $spVer) : '');
			$html .= '<img src="' . $spSrc . '" alt="' . $spTitle . '" title="' . $spTitle . '">';
		}
		$html .= '</div>';
	}

	if (!empty($update['highlights']) && is_array($update['highlights'])) {
		$items = $isCompact ? array_slice($update['highlights'], 0, 4) : $update['highlights'];
		$html .= '<ul class="su-highlights">';
		foreach ($items as $hl) {
			$html .= '<li>' . htmlspecialchars((string)$hl, ENT_QUOTES, 'UTF-8') . '</li>';
		}
		$html .= '</ul>';
	}

	if (!empty($update['links']) && is_array($update['links'])) {
		$html .= '<div class="su-actions">';
		foreach ($update['links'] as $lnk) {
			$href = htmlspecialchars((string)$lnk['href'], ENT_QUOTES, 'UTF-8');
			$lbl = htmlspecialchars((string)$lnk['label'], ENT_QUOTES, 'UTF-8');
			$html .= '<a class="su-btn" href="' . $href . '">' . $lbl . '</a>';
		}
		$html .= '</div>';
	}

	$html .= '</div>';
	return $html;
}
