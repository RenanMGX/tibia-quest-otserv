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

ALTER TABLE `accounts`
  MODIFY COLUMN `flag` varchar(32) NOT NULL DEFAULT '';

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
