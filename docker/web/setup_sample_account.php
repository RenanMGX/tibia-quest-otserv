<?php
$host = getenv('MYSQL_HOST') ?: 'otserver-db';
$port = (int) (getenv('MYSQL_PORT') ?: 3306);
$database = getenv('MYSQL_DATABASE') ?: 'otserv';
$username = getenv('MYSQL_USER') ?: 'otserver';
$password = getenv('MYSQL_PASSWORD') ?: '';
$accountName = getenv('SAMPLE_ACCOUNT_NAME') ?: 'otserver_templates';
$accountPassword = getenv('SAMPLE_ACCOUNT_PASSWORD') ?: '';

$mysqli = @new mysqli($host, $username, $password, $database, $port);
if($mysqli->connect_errno)
	exit(1);

$mysqli->query(
	'CREATE TABLE IF NOT EXISTS `mercadopago_orders` (
		`id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
		`external_reference` varchar(80) NOT NULL,
		`account_id` int(11) NOT NULL,
		`package_id` varchar(20) NOT NULL,
		`points` int(11) NOT NULL,
		`amount_cents` int(11) NOT NULL,
		`currency` varchar(3) NOT NULL DEFAULT \'BRL\',
		`preference_id` varchar(80) DEFAULT NULL,
		`order_id` varchar(80) DEFAULT NULL,
		`payment_id` varchar(80) DEFAULT NULL,
		`status` varchar(30) NOT NULL DEFAULT \'pending\',
		`attempt_count` int(11) NOT NULL DEFAULT 0,
		`last_error` varchar(255) DEFAULT NULL,
		`notification_payload` mediumtext,
		`created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
		`updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
		`payment_at` timestamp NULL DEFAULT NULL,
		`credited_at` timestamp NULL DEFAULT NULL,
		`refunded_at` timestamp NULL DEFAULT NULL,
		PRIMARY KEY (`id`),
		UNIQUE KEY `uq_mp_external_reference` (`external_reference`),
		UNIQUE KEY `uq_mp_payment_id` (`payment_id`),
		KEY `idx_mp_account_status` (`account_id`, `status`),
		KEY `idx_mp_status_updated` (`status`, `updated_at`)
	) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4'
);

$orderIdColumn = $mysqli->query("SHOW COLUMNS FROM `mercadopago_orders` LIKE 'order_id'");
if ($orderIdColumn && $orderIdColumn->num_rows === 0) {
	$mysqli->query('ALTER TABLE `mercadopago_orders` ADD COLUMN `order_id` varchar(80) DEFAULT NULL AFTER `preference_id`');
}
$refundedAtColumn = $mysqli->query("SHOW COLUMNS FROM `mercadopago_orders` LIKE 'refunded_at'");
if ($refundedAtColumn && $refundedAtColumn->num_rows === 0) {
	$mysqli->query('ALTER TABLE `mercadopago_orders` ADD COLUMN `refunded_at` timestamp NULL DEFAULT NULL AFTER `credited_at`');
}

$mysqli->query(
	'CREATE TABLE IF NOT EXISTS `z_shop_offer` (
		`id` int(11) NOT NULL AUTO_INCREMENT,
		`points` int(11) NOT NULL DEFAULT 0,
		`itemid1` int(11) NOT NULL DEFAULT 0,
		`count1` int(11) NOT NULL DEFAULT 1,
		`itemid2` int(11) NOT NULL DEFAULT 0,
		`count2` int(11) NOT NULL DEFAULT 0,
		`offer_type` varchar(50) NOT NULL DEFAULT \'\',
		`offer_description` varchar(255) NOT NULL DEFAULT \'\',
		`offer_name` varchar(255) NOT NULL DEFAULT \'\',
		`offer_category` int(11) NOT NULL DEFAULT 1,
		`offer_new` tinyint(1) NOT NULL DEFAULT 0,
		`pid` int(11) NOT NULL DEFAULT 0,
		PRIMARY KEY (`id`)
	) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4'
);

$mysqli->query(
	'CREATE TABLE IF NOT EXISTS `z_shop_catalog_version` (
		`version` varchar(64) NOT NULL,
		`applied_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
		PRIMARY KEY (`version`)
	) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4'
);

// Catalogo reformulado (escala Mercado Pago: 100 TP$ = R$ 1,00)
// Formato: array(points, itemid1, count1, offer_type, offer_description, offer_name, offer_category, offer_new)
$shopCatalogVersion = 'v2_premium_rework';
$shopOffers = array(
	// === CATEGORIA 1: ITEMS VIPS (Armas Umbral Master, Reliquias Lendarias e Exclusivos) ===
	array(4500, 22400, 1, 'item', 'Espada de uma mao lendaria. O apice de ataque e poder para Knights de elite.', 'Umbral Masterblade', 1, 1),
	array(5000, 22403, 1, 'item', 'Espada de duas maos devastadora para hunts de altissimo nivel e PvP.', 'Umbral Master Slayer', 1, 1),
	array(4500, 22406, 1, 'item', 'Machado de uma mao lendario com dano brutal para guerreiros implacaveis.', 'Umbral Master Axe', 1, 1),
	array(5000, 22409, 1, 'item', 'Machado de duas maos lendario feito para destruir qualquer alvo.', 'Umbral Master Chopper', 1, 1),
	array(4500, 22412, 1, 'item', 'Clava de uma mao lendaria com ataque extremo para mestres de Club.', 'Umbral Master Mace', 1, 1),
	array(5000, 22415, 1, 'item', 'Martelo de duas maos lendario de impacto esmagador.', 'Umbral Master Hammer', 1, 1),
	array(5000, 22418, 1, 'item', 'Arco lendario com precisao absoluta e dano inigualavel para Paladins.', 'Umbral Master Bow', 1, 1),
	array(5000, 22421, 1, 'item', 'Besta lendaria de impacto massivo para Paladins dominarem bosses e guerras.', 'Umbral Master Crossbow', 1, 1),
	array(4500, 22424, 1, 'item', 'Livro arcano lendario com +4 Magic Level e protecoes elementais para Mages.', 'Umbral Master Spellbook', 1, 1),
	array(6000, 2390, 1, 'item', 'A mitica Cyclopmania Sword. Reliquia lendaria de ataque colossal e prestigio supremo.', 'Magic Longsword', 1, 1),
	array(5500, 5903, 1, 'item', 'O chapeu mais cobicado do Tibia! Desbloqueia o lendario Mage Addon completo.', 'Ferumbras Hat', 1, 1),
	array(3500, 8925, 1, 'item', 'Machado raro de uma mao com ataque altissimo e prestigio lendario.', 'Solar Axe', 1, 0),
	array(3800, 8926, 1, 'item', 'Machado demoniaco de duas maos com poder ofensivo brutal.', 'Demonwing Axe', 1, 0),
	array(3500, 8927, 1, 'item', 'Clava rarissima de uma mao forjada para guerreiros de elite.', 'Dark Trinity Mace', 1, 0),
	array(3500, 2646, 1, 'item', 'Botas douradas rarissimas, simbolo maximo de poder, defesa e ostentacao.', 'Golden Boots', 1, 1),
	array(2000, 6132, 1, 'item', 'Regeneracao acelerada de vida e mana. Indispensavel para lucrar em qualquer hunt.', 'Pair of Soft Boots', 1, 1),
	array(1800, 9932, 1, 'item', 'Protecao contra fogo e visual marcante para hunts perigosas.', 'Firewalker Boots', 1, 0),
	array(3000, 8905, 1, 'item', 'Escudo rarissimo encantavel que se adapta a qualquer situacao de combate.', 'Rainbow Shield', 1, 0),
	array(2800, 12644, 1, 'item', 'Escudo lendario com +3 Sword Fighting e defesa de elite.', 'Shield of Corruption', 1, 0),
	array(2800, 16112, 1, 'item', 'Spellbook de elite com +4 Magic Level para explosoes de dano magico.', 'Spellbook of Ancient Arcana', 1, 0),

	// === CATEGORIA 2: ITENS (Sets Endgame e Armas Top-Tier) ===
	array(2200, 15406, 1, 'item', 'Armadura top-tier para Knights com protecao fisica superior.', 'Ornate Chestplate', 2, 1),
	array(1600, 15412, 1, 'item', 'Calca de elite para Knights com excelente reducao de dano fisico.', 'Ornate Legs', 2, 0),
	array(1500, 15413, 1, 'item', 'Escudo pesado de elite com protecao fisica para tanques de linha de frente.', 'Ornate Shield', 2, 0),
	array(1400, 15410, 1, 'item', 'Botas pesadas de elite com protecao fisica para Knights.', 'Depth Calcei', 2, 0),
	array(2000, 15407, 1, 'item', 'Armadura top-tier para Paladins com bonus de Distance e protecao Death.', 'Depth Lorica', 2, 1),
	array(1500, 18404, 1, 'item', 'Armadura prismatica agil com velocidade e protecao fisica.', 'Prismatic Armor', 2, 0),
	array(1400, 18405, 1, 'item', 'Calca prismatica de alto nivel com Distance Fighting e protecao fisica.', 'Prismatic Legs', 2, 0),
	array(1300, 18403, 1, 'item', 'Elmo prismatico com protecao fisica para hunts intensas.', 'Prismatic Helmet', 2, 0),
	array(1200, 18406, 1, 'item', 'Botas velozes com protecao fisica para sobreviver a qualquer lure.', 'Prismatic Boots', 2, 0),
	array(1400, 18410, 1, 'item', 'Escudo prismatico com bonus de Shielding e reducao de dano fisico.', 'Prismatic Shield', 2, 0),
	array(1300, 18398, 1, 'item', 'Elmo de elite para Mages com bonus de Magic Level e protecao Earth.', 'Gill Gugel', 2, 0),
	array(1600, 18399, 1, 'item', 'Manto arcano de elite com Magic Level para maximizar seu dano magico.', 'Gill Coat', 2, 1),
	array(1400, 18400, 1, 'item', 'Calca arcana de elite com bonus de Magic Level para Mages.', 'Gill Legs', 2, 0),
	array(1800, 12643, 1, 'item', 'Manto lendario para Mages com Magic Level e protecao contra Fire.', 'Royal Scale Robe', 2, 0),
	array(1800, 12642, 1, 'item', 'Armadura pesada com bonus de Shielding e forte protecao fisica.', 'Royal Draken Mail', 2, 0),
	array(1100, 9778, 1, 'item', 'Mascara classica de Mages com +2 Magic Level.', 'Yalahari Mask', 2, 0),
	array(1100, 9777, 1, 'item', 'Calca de Paladins com Distance Fighting e protecao contra Death.', 'Yalahari Leg Piece', 2, 0),
	array(2000, 18465, 1, 'item', 'Espada de uma mao top-tier com bonus de Sword Fighting e brilho proprio.', 'Shiny Blade', 2, 1),
	array(2000, 18451, 1, 'item', 'Machado cristalino de altissimo ataque e bonus de Axe Fighting.', 'Crystalline Axe', 2, 1),
	array(2000, 18452, 1, 'item', 'Clava poderosa de uma mao com bonus de Club Fighting.', 'Mycological Mace', 2, 1),
	array(1900, 18454, 1, 'item', 'Arco preciso de alto nivel com excelente bonus de ataque para Paladins.', 'Mycological Bow', 2, 0),
	array(2100, 16111, 1, 'item', 'Besta brutal de dano massivo para Paladins explodirem bosses.', 'Thorn Spitter', 2, 1),
	array(1200, 18390, 1, 'item', 'Varinha de energia de alto nivel com bonus de Magic Level para Sorcerers.', 'Wand of Defiance', 2, 0),
	array(1200, 18409, 1, 'item', 'Varinha de fogo de alto nivel com bonus de Magic Level para Sorcerers.', 'Wand of Everblazing', 2, 0),
	array(1200, 18412, 1, 'item', 'Cajado de gelo de alto nivel com bonus de Magic Level para Druids.', 'Glacial Rod', 2, 0),
	array(1200, 18411, 1, 'item', 'Cajado de terra de alto nivel com bonus de Magic Level para Druids.', 'Muck Rod', 2, 0),
	array(1500, 2503, 1, 'item', 'Armadura rara e leve com excelente protecao fisica.', 'Dwarven Armor', 2, 0),
	array(1000, 2504, 1, 'item', 'Calca classica com reducao de dano fisico para qualquer vocacao.', 'Dwarven Legs', 2, 0),

	// === CATEGORIA 3: UTILITARIOS (Boosts, Conforto VIP, PvP e Kits de Guerra) ===
	array(500, 8981, 1, 'item', 'Ativa +30% de Experiencia por 12 horas! Acumula com stamina verde e outros cards.', 'Experience Card (+30% XP / 12h)', 3, 1),
	array(600, 12544, 1, 'item', 'Restaura sua Stamina instantaneamente para 42 horas completas! Volte a upar com bonus agora.', 'Stamina Refiller (42h Full)', 3, 1),
	array(1200, 11144, 1, 'item', 'Remove Red Skull ou Black Skull imediatamente e limpa seus frags injustificados!', 'Frag & Skull Remover', 3, 1),
	array(350, 2173, 1, 'bless', 'Ativa todas as 5 Blessings instantaneamente no seu personagem sem precisar viajar pelo mapa!', 'Pacote Full Blessings (5/5)', 3, 1),
	array(1000, 16101, 30, 'pacc', 'Adiciona 30 dias de Premium Account imediatamente na sua conta!', '30 Dias de Premium Account', 3, 1),
	array(900, 2365, 1, 'item', 'Mochila rarissima de 24 espacos e peso leve. Carregue muito mais loot e suprimentos!', 'Backpack of Holding', 3, 1),
	array(450, 5801, 1, 'item', 'Mochila rara de 22 espacos para organizacao e hunts longas.', 'Jewelled Backpack', 3, 0),
	array(400, 10518, 1, 'item', 'Mochila estilosa de 20 espacos para aventureiros de elite.', 'Demon Backpack', 3, 0),
	array(450, 18408, 1, 'item', 'Anel prismatico com protecao fisica e energia para sobreviver a combos pesados.', 'Prismatic Ring', 3, 0),
	array(400, 18407, 1, 'item', 'Colar prismatico com protecao fisica e energia para bosses e guerras.', 'Prismatic Necklace', 3, 0),
	array(350, 2197, 5, 'item', 'Kit com 5 Stone Skin Amulets completos (80% de protecao fisica e death) para PvP e bosses.', 'Kit 5x Stone Skin Amulet', 3, 0),
	array(300, 2164, 5, 'item', 'Kit com 5 Might Rings completos (20% de protecao contra todos os danos).', 'Kit 5x Might Ring', 3, 0),
	array(250, 2268, 200, 'item', 'Pacote de guerra com 200 Sudden Death Runes entregue direto no seu depot.', 'Pacote 200x Sudden Death', 3, 0),
	array(250, 2293, 200, 'item', 'Pacote de PvP com 200 Magic Wall Runes para controlar qualquer batalha.', 'Pacote 200x Magic Wall', 3, 0),
	array(250, 8473, 200, 'item', 'Pacote de sobrevivencia com 200 Ultimate Health Potions.', 'Pacote 200x Ultimate Health Potion', 3, 0),
	array(250, 7590, 200, 'item', 'Pacote de hunt com 200 Great Mana Potions para Mages.', 'Pacote 200x Great Mana Potion', 3, 0),
	array(250, 8472, 200, 'item', 'Pacote de hunt com 200 Great Spirit Potions para Paladins.', 'Pacote 200x Great Spirit Potion', 3, 0),

	// === CATEGORIA 4: MONTARIAS (Raras e Exclusivas, +20 Velocidade Permanente) ===
	array(2500, 87, 1, 'mount', 'Montaria mitica da fenda dimensional (+20 velocidade). O topo absoluto da ostentacao.', 'Rift Runner', 4, 1),
	array(2300, 53, 1, 'mount', 'Fera colossal anunciadora da ruina (+20 velocidade). Presenca intimidadora garantida.', 'Doombringer', 4, 1),
	array(2200, 24, 1, 'mount', 'Draptor das sombras exclusivo de loja (+20 velocidade). Destaque em qualquer cidade.', 'Shadow Draptor', 4, 1),
	array(2200, 47, 1, 'mount', 'Corcel de chamas infernais (+20 velocidade). Visual lendario que chama atencao de longe.', 'Flamesteed', 4, 1),
	array(2200, 50, 1, 'mount', 'Corcel espectral das trevas (+20 velocidade). Elegancia sombria de alto prestigio.', 'Nethersteed', 4, 1),
	array(2000, 5, 1, 'mount', 'Uma das montarias mais raras e cobicadas do Tibia (+20 velocidade).', 'Midnight Panther', 4, 1),
	array(2000, 52, 1, 'mount', 'Montaria real gelida de rara beleza (+20 velocidade).', 'Winter King', 4, 0),
	array(2000, 66, 1, 'mount', 'Tapete magico voador classico e exclusivo (+20 velocidade).', 'Magic Carpet', 4, 1),
	array(1800, 6, 1, 'mount', 'Dragao veloz de invasoes raras (+20 velocidade). Imponencia garantida.', 'Draptor', 4, 0),
	array(1800, 12, 1, 'mount', 'Urso sombrio lendario (+20 velocidade). Perfeito para guerreiros destemidos.', 'Undead Cavebear', 4, 0),
	array(1800, 31, 1, 'mount', 'Dragao flamejante raro (+20 velocidade) com visual marcante.', 'Dragonling', 4, 0),
	array(1700, 33, 1, 'mount', 'Arraia carmesim exclusiva (+20 velocidade) com estilo diferenciado.', 'Crimson Ray', 4, 0),
	array(1600, 23, 1, 'mount', 'Cavalo de guerra blindado (+20 velocidade) digno de um comandante.', 'Armoured War Horse', 4, 0),
	array(1600, 34, 1, 'mount', 'Passaro blindado raro (+20 velocidade) para viajar com imponencia.', 'Steelbeak', 4, 0),
);

$checkVersion = $mysqli->prepare('SELECT `version` FROM `z_shop_catalog_version` WHERE `version` = ? LIMIT 1');
$checkVersion->bind_param('s', $shopCatalogVersion);
$checkVersion->execute();
$checkVersion->store_result();
$catalogApplied = ($checkVersion->num_rows > 0);
$checkVersion->free_result();
$checkVersion->close();

if (!$catalogApplied) {
	$mysqli->query('DELETE FROM `z_shop_offer`');
	$mysqli->query('ALTER TABLE `z_shop_offer` AUTO_INCREMENT = 1');

	$insertShopOffer = $mysqli->prepare(
		'INSERT INTO `z_shop_offer`
		 (`points`, `itemid1`, `count1`, `itemid2`, `count2`, `offer_type`, `offer_description`, `offer_name`, `offer_category`, `offer_new`, `pid`)
		 VALUES (?, ?, ?, 0, 0, ?, ?, ?, ?, ?, 0)'
	);
	foreach ($shopOffers as $offer) {
		$offerNew = isset($offer[7]) ? (int) $offer[7] : 0;
		$insertShopOffer->bind_param(
			'iiisssii',
			$offer[0],
			$offer[1],
			$offer[2],
			$offer[3],
			$offer[4],
			$offer[5],
			$offer[6],
			$offerNew
		);
		$insertShopOffer->execute();
	}
	$insertShopOffer->close();

	$saveVersion = $mysqli->prepare('INSERT IGNORE INTO `z_shop_catalog_version` (`version`) VALUES (?)');
	$saveVersion->bind_param('s', $shopCatalogVersion);
	$saveVersion->execute();
	$saveVersion->close();
}

if($accountPassword !== '')
{
	$hash = sha1($accountPassword);
	$stmt = $mysqli->prepare(
		'INSERT INTO accounts (name, password, type, email, creation, page_access) ' .
		'VALUES (?, ?, 1, ?, 0, 0) ON DUPLICATE KEY UPDATE password = VALUES(password)'
	);
	$email = '';
	$stmt->bind_param('sss', $accountName, $hash, $email);
	$stmt->execute();
	$stmt->close();
}

$stmt = $mysqli->prepare('SELECT id FROM accounts WHERE name = ? LIMIT 1');
$stmt->bind_param('s', $accountName);
$stmt->execute();
$result = $stmt->get_result();
$account = $result->fetch_assoc();
$stmt->close();

if(!$account)
	exit(1);

$accountId = (int) $account['id'];
$names = array('Nadega Sample', 'Sorcerer Sample', 'Druid Sample', 'Paladin Sample', 'Knight Sample');
foreach($names as $name)
{
	$stmt = $mysqli->prepare('UPDATE players SET account_id = ?, hide_char = 1 WHERE name = ?');
	$stmt->bind_param('is', $accountId, $name);
	$stmt->execute();
	$stmt->close();
}
$mysqli->close();
