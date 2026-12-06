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

$catalogFile = '/var/www/html/config/shop_catalog.php';
if (file_exists($catalogFile)) {
	require_once $catalogFile;
	$shopCatalogVersion = getDefaultShopCatalogVersion();
	$shopOffers = getDefaultShopCatalogOffers();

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
