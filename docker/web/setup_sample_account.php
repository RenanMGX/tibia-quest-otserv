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

$shopOffers = array(
	array(50, 2165, 1, 'item', 'Ring with invisibility properties.', 'Stealth Ring', 1),
	array(30, 2168, 1, 'item', 'Faster regeneration while hunting.', 'Life Ring', 1),
	array(40, 2167, 1, 'item', 'Magic shield support for mages.', 'Energy Ring', 1),
	array(40, 2166, 1, 'item', 'Improves fist combat damage.', 'Power Ring', 1),
	array(35, 2164, 1, 'item', 'Strong melee protection ring.', 'Might Ring', 1),
	array(45, 2213, 1, 'item', 'Heavy dwarven ring.', 'Dwarven Ring', 1),
	array(60, 2171, 1, 'item', 'Valuable platinum amulet.', 'Platinum Amulet', 1),
	array(70, 2138, 1, 'item', 'Powerful sapphire amulet.', 'Sapphire Amulet', 1),
	array(90, 2197, 1, 'item', 'Protective stone skin amulet.', 'Stone Skin Amulet', 1),
	array(50, 2175, 1, 'item', 'Open your spellbook anywhere.', 'Spellbook', 1),
	array(55, 2186, 1, 'item', 'Balanced magical rod.', 'Moonlight Rod', 1),
	array(60, 2181, 1, 'item', 'Earth elemental wand for druids.', 'Terra Rod', 1),
	array(70, 2183, 1, 'item', 'Ice elemental rod for druids.', 'Hailstorm Rod', 1),
	array(80, 2189, 1, 'item', 'Energetic wand for sorcerers.', 'Wand of Cosmic Energy', 1),
	array(70, 2191, 1, 'item', 'Fire breath wand for sorcerers.', 'Wand of Dragonbreath', 1),
	array(180, 2136, 1, 'item', 'Rare demonbone amulet.', 'Demonbone Amulet', 1),
	array(160, 2141, 1, 'item', 'Rare holy falcon accessory.', 'Holy Falcon', 1),
	array(220, 18407, 1, 'item', 'Rare prismatic necklace.', 'Prismatic Necklace', 1),
	array(200, 18408, 1, 'item', 'Rare prismatic ring.', 'Prismatic Ring', 1),

	array(15, 1988, 1, 'item', 'Standard backpack.', 'Backpack', 2),
	array(30, 2001, 1, 'item', 'Purple backpack.', 'Purple Backpack', 2),
	array(50, 2004, 1, 'item', 'Golden backpack.', 'Golden Backpack', 2),
	array(20, 2376, 1, 'item', 'Reliable one-handed sword.', 'Sword', 2),
	array(80, 2377, 1, 'item', 'Heavy two-handed sword.', 'Two Handed Sword', 2),
	array(150, 2392, 1, 'item', 'Powerful enchanted fire sword.', 'Fire Sword', 2),
	array(250, 2400, 1, 'item', 'Legendary magic sword.', 'Magic Sword', 2),
	array(70, 2383, 1, 'item', 'Sharp spike sword.', 'Spike Sword', 2),
	array(180, 2432, 1, 'item', 'Powerful fire axe.', 'Fire Axe', 2),
	array(200, 2454, 1, 'item', 'Heavy war axe.', 'War Axe', 2),
	array(30, 2457, 1, 'item', 'Standard steel helmet.', 'Steel Helmet', 2),
	array(150, 2471, 1, 'item', 'Golden helmet.', 'Golden Helmet', 2),
	array(200, 2498, 1, 'item', 'Royal knight helmet.', 'Royal Helmet', 2),
	array(260, 2493, 1, 'item', 'Demon-themed helmet.', 'Demon Helmet', 2),
	array(40, 2465, 1, 'item', 'Light chain armor.', 'Chain Armor', 2),
	array(200, 2466, 1, 'item', 'Premium golden armor.', 'Golden Armor', 2),
	array(300, 2472, 1, 'item', 'Legendary magic plate armor.', 'Magic Plate Armor', 2),
	array(120, 2476, 1, 'item', 'Heavy knight armor.', 'Knight Armor', 2),
	array(180, 2487, 1, 'item', 'Elegant crown armor.', 'Crown Armor', 2),
	array(300, 2494, 1, 'item', 'Elite demon armor.', 'Demon Armor', 2),
	array(10, 2512, 1, 'item', 'Light wooden shield.', 'Wooden Shield', 2),
	array(20, 2509, 1, 'item', 'Reliable steel shield.', 'Steel Shield', 2),
	array(180, 2516, 1, 'item', 'Strong dragon shield.', 'Dragon Shield', 2),
	array(220, 2520, 1, 'item', 'Powerful demon shield.', 'Demon Shield', 2),
	array(280, 2523, 1, 'item', 'Exceptional blessed shield.', 'Blessed Shield', 2),

	array(320, 7382, 1, 'item', 'Demonrage sword with extreme melee power.', 'Demonrage Sword', 2),
	array(260, 2446, 1, 'item', 'Rare pharaoh sword with exceptional value.', 'Pharaoh Sword', 2),
	array(300, 7434, 1, 'item', 'Royal axe forged for elite warriors.', 'Royal Axe', 2),
	array(220, 7411, 1, 'item', 'Rare ornamented axe.', 'Ornamented Axe', 2),
	array(240, 7429, 1, 'item', 'Blessed sceptre sought for protection quests.', 'Blessed Sceptre', 2),
	array(180, 2408, 1, 'item', 'Powerful warlord sword.', 'Warlord Sword', 2),
	array(170, 2414, 1, 'item', 'Balanced dragon lance for paladins.', 'Dragon Lance', 2),
	array(420, 2492, 1, 'item', 'Rare dragon scale mail.', 'Dragon Scale Mail', 2),
	array(380, 2469, 1, 'item', 'Rare dragon scale legs.', 'Dragon Scale Legs', 2),
	array(400, 2495, 1, 'item', 'Heavy demon legs.', 'Demon Legs', 2),
	array(360, 2515, 1, 'item', 'Guardian shield for demanding hunts.', 'Guardian Shield', 2),
	array(340, 2514, 1, 'item', 'Mastermind shield with rare magical protection.', 'Mastermind Shield', 2),
	array(350, 2524, 1, 'item', 'Ornamented shield of great historical value.', 'Ornamented Shield', 2),
	array(450, 12642, 1, 'item', 'Royal draken mail for advanced warriors.', 'Royal Draken Mail', 2),
	array(430, 12643, 1, 'item', 'Royal scale robe for advanced casters.', 'Royal Scale Robe', 2),
	array(380, 11118, 1, 'item', 'Rare dragon scale boots.', 'Dragon Scale Boots', 2),
	array(360, 11240, 1, 'item', 'Guardian boots for difficult hunts.', 'Guardian Boots', 2),
	array(470, 18403, 1, 'item', 'High-level prismatic helmet.', 'Prismatic Helmet', 2),
	array(500, 18404, 1, 'item', 'High-level prismatic armor.', 'Prismatic Armor', 2),
	array(480, 18405, 1, 'item', 'High-level prismatic legs.', 'Prismatic Legs', 2),
	array(460, 18406, 1, 'item', 'High-level prismatic boots.', 'Prismatic Boots', 2),
	array(420, 18410, 1, 'item', 'High-level prismatic shield.', 'Prismatic Shield', 2),

	array(10, 2120, 1, 'item', 'Useful rope for your adventures.', 'Rope', 3),
	array(10, 2554, 1, 'item', 'Basic tool for digging.', 'Shovel', 3),
	array(5, 2595, 1, 'item', 'Package for in-game mail and delivery.', 'Parcel', 3),
	array(20, 7618, 100, 'item', 'Bundle of health potions.', 'Health Potion', 3),
	array(40, 7588, 100, 'item', 'Bundle of strong health potions.', 'Strong Health Potion', 3),
	array(60, 7591, 100, 'item', 'Bundle of great health potions.', 'Great Health Potion', 3),
	array(100, 8473, 100, 'item', 'Bundle of ultimate health potions.', 'Ultimate Health Potion', 3),
	array(30, 2265, 100, 'item', 'Bundle of intense healing runes.', 'Intense Healing Rune', 3),
	array(50, 2273, 100, 'item', 'Bundle of ultimate healing runes.', 'Ultimate Healing Rune', 3),
	array(60, 2268, 100, 'item', 'Bundle of sudden death runes.', 'Sudden Death Rune', 3),
	array(40, 2313, 100, 'item', 'Bundle of explosion runes.', 'Explosion Rune', 3),
	array(30, 2302, 100, 'item', 'Bundle of fireball runes.', 'Fireball Rune', 3),
	array(45, 2304, 100, 'item', 'Bundle of great fireball runes.', 'Great Fireball Rune', 3),
	array(35, 2303, 100, 'item', 'Bundle of fire wall runes.', 'Fire Wall Rune', 3),
	array(10, 2287, 100, 'item', 'Bundle of light magic missile runes.', 'Light Magic Missile Rune', 3),
	array(60, 2293, 100, 'item', 'Bundle of magic wall runes.', 'Magic Wall Rune', 3),
	array(25, 2292, 100, 'item', 'Bundle of stalagmite runes.', 'Stalagmite Rune', 3),
	array(15, 2261, 100, 'item', 'Bundle of destroy field runes.', 'Destroy Field Rune', 3),
	array(30, 2269, 100, 'item', 'Bundle of wild growth runes.', 'Wild Growth Rune', 3),
	array(35, 2262, 100, 'item', 'Bundle of energy bomb runes.', 'Energy Bomb Rune', 3),
	array(25, 2285, 100, 'item', 'Bundle of poison field runes.', 'Poison Field Rune', 3),
	array(20, 2266, 100, 'item', 'Bundle of cure poison runes.', 'Cure Poison Rune', 3)
	,array(180, 26031, 100, 'item', 'Bundle of supreme health potions.', 'Supreme Health Potion', 3)
	,array(160, 26030, 100, 'item', 'Bundle of ultimate spirit potions.', 'Ultimate Spirit Potion', 3)
	,array(160, 26029, 100, 'item', 'Bundle of ultimate mana potions.', 'Ultimate Mana Potion', 3)
	,array(100, 2278, 100, 'item', 'Bundle of paralyze runes.', 'Paralyze Rune', 3)
	,array(80, 2308, 100, 'item', 'Bundle of soulfire runes.', 'Soulfire Rune', 3)
	,array(90, 2315, 100, 'item', 'Bundle of thunderstorm runes.', 'Thunderstorm Rune', 3)
	,array(70, 2279, 100, 'item', 'Bundle of energy wall runes.', 'Energy Wall Rune', 3)
	,array(75, 2289, 100, 'item', 'Bundle of poison wall runes.', 'Poison Wall Rune', 3)
	,array(65, 2295, 100, 'item', 'Bundle of holy missile runes.', 'Holy Missile Rune', 3)
	,array(85, 2316, 100, 'item', 'Bundle of animate dead runes.', 'Animate Dead Rune', 3)
	,array(55, 2310, 100, 'item', 'Bundle of disintegrate runes.', 'Disintegrate Rune', 3)
);

$checkShopOffer = $mysqli->prepare('SELECT id FROM `z_shop_offer` WHERE `offer_name` = ? AND `offer_category` = ? LIMIT 1');
$insertShopOffer = $mysqli->prepare(
	'INSERT INTO `z_shop_offer`
	 (`points`, `itemid1`, `count1`, `itemid2`, `count2`, `offer_type`, `offer_description`, `offer_name`, `offer_category`, `offer_new`, `pid`)
	 VALUES (?, ?, ?, 0, 0, ?, ?, ?, ?, 0, 0)'
);
foreach ($shopOffers as $offer) {
	$checkShopOffer->bind_param('si', $offer[5], $offer[6]);
	$checkShopOffer->execute();
	$checkShopOffer->store_result();
	if ($checkShopOffer->num_rows === 0) {
		$insertShopOffer->bind_param(
			'iiisssi',
			$offer[0],
			$offer[1],
			$offer[2],
			$offer[3],
			$offer[4],
			$offer[5],
			$offer[6]
		);
		$insertShopOffer->execute();
	}
	$checkShopOffer->free_result();
}
$checkShopOffer->close();
$insertShopOffer->close();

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
