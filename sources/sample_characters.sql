-- Mandatory starting-character templates copied from the original 10.99 database.

INSERT IGNORE INTO accounts
	(name, password, type, email, creation, page_access)
VALUES
	('otserver_templates', SHA1('change_this_template_password'), 1, '', 0, 0);

SET @template_account_id = (
	SELECT id FROM accounts WHERE name = 'otserver_templates' LIMIT 1
);

DELETE FROM players WHERE name = 'Starter Sample';

INSERT IGNORE INTO players
	(id, name, group_id, account_id, level, vocation, health, healthmax,
	experience, lookbody, lookfeet, lookhead, looklegs, looktype, lookaddons,
	maglevel, mana, manamax, manaspent, soul, town_id, posx, posy, posz,
	conditions, cap, sex, save, stamina, skill_fist, skill_club, skill_sword,
	skill_axe, skill_dist, skill_shielding, skill_fishing, hide_char)
VALUES
	(1, 'Nadega Sample', 1, @template_account_id, 8, 0, 180, 180, 4200, 0, 95, 78, 115, 128, 0, 0, 35, 35, 0, 0, 2, 32104, 32191, 6, '', 400, 0, 1, 2520, 10, 10, 10, 10, 10, 10, 10, 1),
	(2, 'Sorcerer Sample', 1, @template_account_id, 8, 1, 180, 180, 4200, 0, 95, 78, 115, 128, 0, 0, 35, 35, 0, 100, 2, 32104, 32191, 6, '', 400, 0, 1, 2520, 10, 10, 10, 10, 10, 10, 10, 1),
	(3, 'Druid Sample', 1, @template_account_id, 8, 2, 180, 180, 4200, 0, 95, 78, 115, 128, 0, 0, 35, 35, 0, 100, 2, 32104, 32191, 6, X'010004000002FFFFFFFF0360EA00001A001B00000000FE', 400, 0, 1, 2520, 10, 10, 10, 10, 10, 10, 10, 1),
	(4, 'Paladin Sample', 1, @template_account_id, 8, 3, 180, 180, 4200, 0, 95, 78, 115, 128, 0, 0, 35, 35, 0, 100, 2, 32104, 32191, 6, '', 400, 0, 1, 2520, 10, 10, 10, 10, 10, 10, 10, 1),
	(5, 'Knight Sample', 1, @template_account_id, 8, 4, 180, 180, 4200, 0, 95, 78, 115, 128, 0, 0, 35, 35, 0, 100, 2, 32104, 32191, 6, '', 400, 0, 1, 2520, 10, 10, 10, 10, 10, 10, 10, 1);

INSERT INTO players
	(name, group_id, account_id, level, vocation, health, healthmax,
	experience, lookbody, lookfeet, lookhead, looklegs, looktype, lookaddons,
	maglevel, mana, manamax, manaspent, soul, town_id, posx, posy, posz,
	conditions, cap, sex, save, stamina, skill_fist, skill_club, skill_sword,
	skill_axe, skill_dist, skill_shielding, skill_fishing, hide_char)
SELECT 'Monk Sample', 1, @template_account_id, 8, 20, 185, 185, 4200, 0, 95, 78, 115, 1247, 0, 0, 50, 50, 0, 100, 2, 32104, 32191, 6, '', 420, 0, 1, 2520, 10, 10, 10, 10, 10, 10, 10, 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM players WHERE name = 'Monk Sample');

UPDATE players
SET account_id = @template_account_id, hide_char = 1
WHERE name IN ('Nadega Sample', 'Sorcerer Sample', 'Druid Sample', 'Paladin Sample', 'Knight Sample', 'Monk Sample');

DELIMITER $$
DROP TRIGGER IF EXISTS prevent_sample_character_delete$$
CREATE TRIGGER prevent_sample_character_delete
BEFORE DELETE ON players
FOR EACH ROW
BEGIN
	IF OLD.name IN ('Nadega Sample', 'Sorcerer Sample', 'Druid Sample', 'Paladin Sample', 'Knight Sample', 'Monk Sample') THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'Starting-character templates cannot be deleted';
	END IF;
END$$
DELIMITER ;
