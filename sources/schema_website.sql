DROP PROCEDURE IF EXISTS `add_accounts_flag`;

DELIMITER //
CREATE PROCEDURE `add_accounts_flag`()
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'accounts'
      AND COLUMN_NAME = 'flag'
  ) THEN
    ALTER TABLE `accounts`
      ADD COLUMN `flag` varchar(2) NOT NULL DEFAULT '' AFTER `page_access`;
  END IF;
END//
DELIMITER ;

CALL `add_accounts_flag`;
DROP PROCEDURE `add_accounts_flag`;

DROP PROCEDURE IF EXISTS `add_accounts_compat_fields`;

DELIMITER //
CREATE PROCEDURE `add_accounts_compat_fields`()
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'accounts' AND COLUMN_NAME = 'key') THEN
    ALTER TABLE `accounts` ADD COLUMN `key` varchar(40) NOT NULL DEFAULT '';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'accounts' AND COLUMN_NAME = 'create_ip') THEN
    ALTER TABLE `accounts` ADD COLUMN `create_ip` int(11) NOT NULL DEFAULT 0;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'accounts' AND COLUMN_NAME = 'premium_points') THEN
    ALTER TABLE `accounts` ADD COLUMN `premium_points` int(12) NOT NULL DEFAULT 0;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'accounts' AND COLUMN_NAME = 'location') THEN
    ALTER TABLE `accounts` ADD COLUMN `location` varchar(255) NOT NULL DEFAULT '';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'accounts' AND COLUMN_NAME = 'rlname') THEN
    ALTER TABLE `accounts` ADD COLUMN `rlname` varchar(255) NOT NULL DEFAULT '';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'accounts' AND COLUMN_NAME = 'email_new') THEN
    ALTER TABLE `accounts` ADD COLUMN `email_new` varchar(255) NOT NULL DEFAULT '';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'accounts' AND COLUMN_NAME = 'email_new_time') THEN
    ALTER TABLE `accounts` ADD COLUMN `email_new_time` int(11) NOT NULL DEFAULT 0;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'accounts' AND COLUMN_NAME = 'email_code') THEN
    ALTER TABLE `accounts` ADD COLUMN `email_code` varchar(40) NOT NULL DEFAULT '';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'accounts' AND COLUMN_NAME = 'next_email') THEN
    ALTER TABLE `accounts` ADD COLUMN `next_email` int(11) NOT NULL DEFAULT 0;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'accounts' AND COLUMN_NAME = 'last_post') THEN
    ALTER TABLE `accounts` ADD COLUMN `last_post` int(11) unsigned NOT NULL DEFAULT 0;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'accounts' AND COLUMN_NAME = 'guild_points') THEN
    ALTER TABLE `accounts` ADD COLUMN `guild_points` int(11) NOT NULL DEFAULT 0;
  END IF;
END//
DELIMITER ;

CALL `add_accounts_compat_fields`;
DROP PROCEDURE `add_accounts_compat_fields`;

CREATE TABLE IF NOT EXISTS `mercadopago_orders` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `external_reference` varchar(80) NOT NULL,
  `account_id` int(11) NOT NULL,
  `package_id` varchar(20) NOT NULL,
  `points` int(11) NOT NULL,
  `amount_cents` int(11) NOT NULL,
  `currency` varchar(3) NOT NULL DEFAULT 'BRL',
  `preference_id` varchar(80) DEFAULT NULL,
  `order_id` varchar(80) DEFAULT NULL,
  `payment_id` varchar(80) DEFAULT NULL,
  `status` varchar(30) NOT NULL DEFAULT 'pending',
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE `accounts`
  MODIFY COLUMN `flag` varchar(32) NOT NULL DEFAULT '',
  MODIFY COLUMN `vote` int(11) NOT NULL DEFAULT '0',
  MODIFY COLUMN `vip_time` int(11) NOT NULL DEFAULT '0',
  MODIFY COLUMN `birth_date` varchar(50) NOT NULL DEFAULT '',
  MODIFY COLUMN `gender` varchar(20) NOT NULL DEFAULT '',
  MODIFY COLUMN `authToken` varchar(100) NOT NULL DEFAULT '';

ALTER TABLE `players`
  MODIFY COLUMN `signature` varchar(255) NOT NULL DEFAULT '';

CREATE TABLE IF NOT EXISTS `z_staff_web_visibility` (
  `account_id` int(11) NOT NULL,
  `hidden` tinyint(1) NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`account_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `z_ots_comunication` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL DEFAULT '',
  `type` varchar(50) NOT NULL DEFAULT '',
  `action` varchar(50) NOT NULL DEFAULT '',
  `param1` varchar(255) NOT NULL DEFAULT '',
  `param2` varchar(255) NOT NULL DEFAULT '',
  `param3` varchar(255) NOT NULL DEFAULT '',
  `param4` varchar(255) NOT NULL DEFAULT '',
  `param5` varchar(255) NOT NULL DEFAULT '',
  `param6` varchar(255) NOT NULL DEFAULT '',
  `param7` varchar(255) NOT NULL DEFAULT '',
  `delete_it` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `z_ots_guildcomunication` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL DEFAULT '',
  `type` varchar(50) NOT NULL DEFAULT '',
  `action` varchar(50) NOT NULL DEFAULT '',
  `param1` varchar(255) NOT NULL DEFAULT '',
  `param2` varchar(255) NOT NULL DEFAULT '',
  `param3` varchar(255) NOT NULL DEFAULT '',
  `param4` varchar(255) NOT NULL DEFAULT '',
  `param5` varchar(255) NOT NULL DEFAULT '',
  `param6` varchar(255) NOT NULL DEFAULT '',
  `param7` varchar(255) NOT NULL DEFAULT '',
  `delete_it` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `z_shop_history_item` (
  `id` int(11) NOT NULL,
  `to_name` varchar(255) NOT NULL DEFAULT '',
  `to_account` int(11) NOT NULL DEFAULT 0,
  `from_nick` varchar(255) NOT NULL DEFAULT '',
  `from_account` int(11) NOT NULL DEFAULT 0,
  `price` int(11) NOT NULL DEFAULT 0,
  `offer_id` varchar(255) NOT NULL DEFAULT '',
  `trans_state` varchar(50) NOT NULL DEFAULT 'wait',
  `trans_start` int(11) NOT NULL DEFAULT 0,
  `trans_real` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `z_shop_offer` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `points` int(11) NOT NULL DEFAULT 0,
  `itemid1` int(11) NOT NULL DEFAULT 0,
  `count1` int(11) NOT NULL DEFAULT 1,
  `itemid2` int(11) NOT NULL DEFAULT 0,
  `count2` int(11) NOT NULL DEFAULT 0,
  `offer_type` varchar(50) NOT NULL DEFAULT '',
  `offer_description` varchar(255) NOT NULL DEFAULT '',
  `offer_name` varchar(255) NOT NULL DEFAULT '',
  `offer_category` int(11) NOT NULL DEFAULT 1,
  `offer_new` tinyint(1) NOT NULL DEFAULT 0,
  `pid` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `z_shop_offer`
  (`points`, `itemid1`, `count1`, `itemid2`, `count2`, `offer_type`, `offer_description`, `offer_name`, `offer_category`, `offer_new`, `pid`)
SELECT seed.*
FROM (
  SELECT 50 AS points, 2165 AS itemid1, 1 AS count1, 0 AS itemid2, 0 AS count2, 'item' AS offer_type, 'Ring with invisibility properties.' AS offer_description, 'Stealth Ring' AS offer_name, 1 AS offer_category, 0 AS offer_new, 0 AS pid
  UNION ALL SELECT 10, 2120, 1, 0, 0, 'item', 'Useful rope for your adventures.', 'Rope', 2, 0, 0
  UNION ALL SELECT 10, 2554, 1, 0, 0, 'item', 'Basic tool for digging.', 'Shovel', 2, 0, 0
  UNION ALL SELECT 25, 7591, 10, 0, 0, 'item', 'Restores health during hunts.', 'Great Health Potion', 2, 0, 0
  UNION ALL SELECT 5, 2595, 1, 0, 0, 'item', 'Package for in-game mail and delivery.', 'Parcel', 3, 0, 0
) AS seed
WHERE (SELECT COUNT(*) FROM `z_shop_offer`) = 0;

CREATE TABLE IF NOT EXISTS `z_news_tickers` (
  `date` int(11) unsigned NOT NULL,
  `author` int(11) unsigned NOT NULL DEFAULT '0',
  `image_id` int(11) unsigned NOT NULL DEFAULT '0',
  `text` text NOT NULL,
  `hide_ticker` tinyint(1) unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`date`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `z_forum` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `first_post` int(11) unsigned NOT NULL DEFAULT '0',
  `last_post` int(11) unsigned NOT NULL DEFAULT '0',
  `section` int(11) unsigned NOT NULL DEFAULT '0',
  `replies` int(11) unsigned NOT NULL DEFAULT '0',
  `views` int(11) unsigned NOT NULL DEFAULT '0',
  `author_aid` int(11) unsigned NOT NULL DEFAULT '0',
  `author_guid` int(11) unsigned NOT NULL DEFAULT '0',
  `post_text` text NOT NULL,
  `post_topic` varchar(255) NOT NULL DEFAULT '',
  `post_smile` int(11) unsigned NOT NULL DEFAULT '0',
  `post_date` int(11) unsigned NOT NULL DEFAULT '0',
  `last_edit_aid` int(11) unsigned NOT NULL DEFAULT '0',
  `edit_date` int(11) unsigned NOT NULL DEFAULT '0',
  `post_ip` varchar(45) NOT NULL DEFAULT '',
  `icon_id` int(11) unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `forum_section` (`section`),
  KEY `forum_first_post` (`first_post`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `super_promo_discoveries` (
  `account_id` INT(11) NOT NULL,
  `item_id` INT(11) UNSIGNED NOT NULL,
  `vocation_id` TINYINT(3) UNSIGNED NOT NULL,
  `tier` TINYINT(3) UNSIGNED NOT NULL DEFAULT 1,
  `discovered_at` INT(11) UNSIGNED NOT NULL,
  PRIMARY KEY (`account_id`, `item_id`, `vocation_id`, `tier`),
  KEY `idx_spd_acc_voc` (`account_id`, `vocation_id`, `tier`),
  CONSTRAINT `fk_spd_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
