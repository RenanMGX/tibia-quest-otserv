<?php
if(!defined('INITIALIZED'))
	exit;

/**
 * AdminPanel - Base class for admin panel functionality, role hierarchy & DB alignment
 *
 * Account Access Levels (accounts.page_access):
 *   0    => Player Normal (sem acesso ao Admin Panel)
 *   50   => Moderador     (acesso aos módulos e ações de moderação)
 *   100  => Administrador (gestão operacional, equipe até CM/GOD próprio, sistemas, eventos e auditoria)
 *   9999 => Owner         (acesso total, incluindo Permissões, Editor DB Completo e GOD Owner)
 *
 * Character Cargos (players.group_id <-> server/data/XML/groups.xml):
 *   1 => Player
 *   2 => Tutor
 *   3 => Senior Tutor
 *   4 => Game Master
 *   5 => Community Manager
 *   6 => GOD
 *   7 => GOD Owner (reservado exclusivamente ao Dono do Servidor / Owner 9999)
 */
class AdminPanel
{
	// Account access levels (accounts.page_access)
	const PERM_PLAYER = 0;
	const PERM_MODERATOR = 50;
	const PERM_ADMIN = 100;
	const PERM_OWNER = 9999;
	const PERM_SUPER_ADMIN = 9999; // Alias mantido para compatibilidade

	// Character groups (players.group_id)
	const GROUP_PLAYER = 1;
	const GROUP_TUTOR = 2;
	const GROUP_SENIOR_TUTOR = 3;
	const GROUP_GAMEMASTER = 4;
	const GROUP_COMMUNITY_MANAGER = 5;
	const GROUP_GOD = 6;
	const GROUP_GOD_OWNER = 7;

	private $account;
	private $permissionLevel;
	private $isAdmin = false;
	private $accessibleModules = array();
	private static $alignmentChecked = false;

	public function __construct($account = null)
	{
		self::ensureRoleAlignment();

		if($account === null)
			$account = Visitor::getAccount();

		$this->account = $account;
		$this->permissionLevel = $account && $account->isLoaded() ? (int)$account->getPageAccess() : 0;
		$this->initializeAccess();
	}

	/**
	 * Official character cargos map (1..7)
	 */
	public static function getCharacterGroups()
	{
		return array(
			self::GROUP_PLAYER => 'Player',
			self::GROUP_TUTOR => 'Tutor',
			self::GROUP_SENIOR_TUTOR => 'Senior Tutor',
			self::GROUP_GAMEMASTER => 'Game Master',
			self::GROUP_COMMUNITY_MANAGER => 'Community Manager',
			self::GROUP_GOD => 'GOD',
			self::GROUP_GOD_OWNER => 'GOD Owner'
		);
	}

	public static function getCharacterGroupName($groupId)
	{
		$groups = self::getCharacterGroups();
		$gid = (int)$groupId;
		return isset($groups[$gid]) ? $groups[$gid] : 'Player';
	}

	/**
	 * Official account access levels map (0, 50, 100, 9999)
	 */
	public static function getAccountAccessLevels()
	{
		return array(
			self::PERM_PLAYER => 'Player Normal',
			self::PERM_MODERATOR => 'Moderador',
			self::PERM_ADMIN => 'Administrador',
			self::PERM_OWNER => 'Owner'
		);
	}

	public static function getAccountAccessLabel($pageAccess, $isOwner = false)
	{
		$lvl = (int)$pageAccess;
		if($isOwner || $lvl >= self::PERM_OWNER)
			return 'Owner';
		if($lvl >= self::PERM_ADMIN)
			return 'Administrador';
		if($lvl >= self::PERM_MODERATOR)
			return 'Moderador';
		return 'Player Normal';
	}

	/**
	 * Engine AccountType_t map (accounts.type in C++ OTX 3.7: 1..5)
	 */
	public static function getEngineAccountTypes()
	{
		return array(
			1 => 'Player Normal (ACCOUNT_TYPE_NORMAL)',
			2 => 'Tutor (ACCOUNT_TYPE_TUTOR)',
			3 => 'Senior Tutor (ACCOUNT_TYPE_SENIORTUTOR)',
			4 => 'Game Master / Community Manager (ACCOUNT_TYPE_GAMEMASTER)',
			5 => 'GOD / GOD Owner (ACCOUNT_TYPE_GOD)'
		);
	}

	public static function getOwnerConfiguredName()
	{
		global $config;
		if(isset($config['admin_panel']['owner_account_name']) && trim((string)$config['admin_panel']['owner_account_name']) !== '')
			return trim((string)$config['admin_panel']['owner_account_name']);
		$env = getenv('ADMIN_OWNER_ACCOUNT_NAME');
		return ($env !== false && trim($env) !== '') ? trim($env) : 'admin';
	}

	/**
	 * Non-destructive, idempotent DB alignment between Game, Website, and Database.
	 * Remaps legacy groups.xml IDs (2=GM, 3=GOD, 4=Tutor, 5=GOD Owner) once,
	 * enforces GOD Owner exclusivity to Owner accounts, and keeps accounts.type (1..5) synced.
	 */
	public static function ensureRoleAlignment()
	{
		if(self::$alignmentChecked)
			return;
		self::$alignmentChecked = true;

		global $SQL;
		if(!$SQL)
			return;

		try
		{
			$SQL->query("CREATE TABLE IF NOT EXISTS `z_schema_migrations` (
				`migration_key` VARCHAR(64) NOT NULL,
				`applied_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
				PRIMARY KEY (`migration_key`)
			) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;");

			$ownerLower = $SQL->quote(strtolower(self::getOwnerConfiguredName()));

			$already = $SQL->query("SELECT 1 FROM `z_schema_migrations` WHERE `migration_key` = 'roles_v2_1_to_7' LIMIT 1")->fetch();
			if(!$already)
			{
				$SQL->query("
					UPDATE `players` p
					INNER JOIN `accounts` a ON a.`id` = p.`account_id`
					SET p.`group_id` = CASE
						WHEN p.`group_id` = 5 AND (a.`page_access` >= 9999 OR LOWER(a.`name`) = " . $ownerLower . ") THEN 7
						WHEN p.`group_id` = 3 AND (a.`type` >= 5 OR a.`page_access` >= 100) THEN 6
						WHEN p.`group_id` = 2 AND (a.`type` = 4 OR a.`page_access` >= 50) THEN 4
						WHEN p.`group_id` = 4 AND a.`type` <= 2 AND a.`page_access` < 50 THEN 2
						WHEN p.`group_id` = 7 AND NOT (a.`page_access` >= 9999 OR LOWER(a.`name`) = " . $ownerLower . ") THEN 6
						ELSE p.`group_id`
					END
					WHERE p.`group_id` IN (2, 3, 4, 5, 7)
				");

				// Ensure configured owner account with admin access retains Owner 9999
				$SQL->query("UPDATE `accounts` SET `page_access` = 9999 WHERE LOWER(`name`) = " . $ownerLower . " AND `page_access` >= 100");

				// Normalize legacy non-standard page_access values without downgrading legitimate roles
				$SQL->query("
					UPDATE `accounts`
					SET `page_access` = CASE
						WHEN `page_access` >= 9999 THEN 9999
						WHEN `page_access` >= 100 THEN 100
						WHEN `page_access` >= 50 THEN 50
						ELSE 0
					END
					WHERE `page_access` NOT IN (0, 50, 100, 9999)
				");

				// Sync accounts.type (1..5) with character cargos & Owner status (also fixes legacy type=9999/100)
				$SQL->query("
					UPDATE `accounts` a
					LEFT JOIN (
						SELECT `account_id`, MAX(`group_id`) AS `max_group`
						FROM `players`
						WHERE `deletion` = 0
						GROUP BY `account_id`
					) pg ON pg.`account_id` = a.`id`
					SET a.`type` = CASE
						WHEN a.`page_access` >= 9999 OR LOWER(a.`name`) = " . $ownerLower . " OR COALESCE(pg.`max_group`, 1) >= 6 THEN 5
						WHEN COALESCE(pg.`max_group`, 1) >= 4 THEN 4
						WHEN COALESCE(pg.`max_group`, 1) = 3 THEN 3
						WHEN COALESCE(pg.`max_group`, 1) = 2 THEN 2
						ELSE 1
					END
				");

				$SQL->query("INSERT IGNORE INTO `z_schema_migrations` (`migration_key`) VALUES ('roles_v2_1_to_7')");
			}
			else
			{
				// Lightweight invariant check: fix any stray accounts.type > 5 or group_id = 7 outside Owner
				$SQL->query("
					UPDATE `players` p
					INNER JOIN `accounts` a ON a.`id` = p.`account_id`
					SET p.`group_id` = 6
					WHERE p.`group_id` = 7 AND NOT (a.`page_access` >= 9999 OR LOWER(a.`name`) = " . $ownerLower . ")
				");
				$SQL->query("UPDATE `accounts` SET `type` = 5 WHERE `type` > 5");
			}
		}
		catch(PDOException $e)
		{
			// Do not block site rendering if DB is read-only or migrating
		}
	}

	/**
	 * Synchronize accounts.type (and optionally minimum page_access when promoting/demoting in-game staff)
	 * from the account's active characters (players.group_id).
	 */
	public static function syncAccountRole($accountId, $adjustPageAccessForStaff = false)
	{
		global $SQL;
		$accountId = (int)$accountId;
		if($accountId <= 0 || !$SQL)
			return;

		$accStmt = $SQL->prepare('SELECT id, name, type, page_access FROM accounts WHERE id = ? LIMIT 1');
		$accStmt->execute(array($accountId));
		$account = $accStmt->fetch(PDO::FETCH_ASSOC);
		if(!$account)
			return;

		$isOwner = self::isOwnerAccount($accountId, (string)$account['name']) || (int)$account['page_access'] >= self::PERM_OWNER;

		// Non-owner accounts can never hold group_id = 7 (GOD Owner)
		if(!$isOwner)
		{
			$SQL->prepare('UPDATE players SET group_id = 6 WHERE account_id = ? AND group_id = 7')->execute(array($accountId));
		}

		$maxStmt = $SQL->prepare('SELECT COALESCE(MAX(group_id), 1) FROM players WHERE account_id = ? AND deletion = 0');
		$maxStmt->execute(array($accountId));
		$maxGroup = max(1, (int)$maxStmt->fetchColumn());

		if($isOwner || $maxGroup >= self::GROUP_GOD)
			$expectedType = 5;
		elseif($maxGroup >= self::GROUP_GAMEMASTER)
			$expectedType = 4;
		elseif($maxGroup === self::GROUP_SENIOR_TUTOR)
			$expectedType = 3;
		elseif($maxGroup === self::GROUP_TUTOR)
			$expectedType = 2;
		else
			$expectedType = 1;

		$newPageAccess = (int)$account['page_access'];
		if($isOwner)
		{
			if($newPageAccess < self::PERM_OWNER && strcasecmp((string)$account['name'], self::getOwnerConfiguredName()) === 0 && $maxGroup >= self::GROUP_GOD_OWNER)
				$newPageAccess = self::PERM_OWNER;
		}
		elseif($adjustPageAccessForStaff)
		{
			if($maxGroup >= self::GROUP_GOD)
				$newPageAccess = max($newPageAccess, self::PERM_ADMIN);
			elseif($maxGroup >= self::GROUP_GAMEMASTER)
				$newPageAccess = max($newPageAccess, self::PERM_MODERATOR);
			else
				$newPageAccess = 0;
		}

		$upd = $SQL->prepare('UPDATE accounts SET type = ?, page_access = ? WHERE id = ?');
		$upd->execute(array($expectedType, $newPageAccess, $accountId));
	}

	private static function enqueueServerControlRequest($action, $payload, $requestedBy = 'AdminPanel')
	{
		global $SQL;
		if(!$SQL)
			return;

		try
		{
			$SQL->query("CREATE TABLE IF NOT EXISTS `server_control_requests` (
				`id` INT NOT NULL AUTO_INCREMENT,
				`action` VARCHAR(64) NOT NULL,
				`payload` TEXT NULL,
				`requested_by` VARCHAR(64) NOT NULL DEFAULT '',
				`status` VARCHAR(20) NOT NULL DEFAULT 'pending',
				`requested_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
				`processed_at` TIMESTAMP NULL DEFAULT NULL,
				PRIMARY KEY (`id`),
				KEY `idx_status` (`status`)
			) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;");
			$col = $SQL->query("SHOW COLUMNS FROM `server_control_requests` LIKE 'payload'")->fetch();
			if(!$col)
				$SQL->query("ALTER TABLE `server_control_requests` ADD COLUMN `payload` TEXT NULL AFTER `action`");

			$stmt = $SQL->prepare("INSERT INTO `server_control_requests` (`action`, `payload`, `requested_by`, `status`) VALUES (?, ?, ?, 'pending')");
			$stmt->execute(array((string)$action, (string)$payload, (string)$requestedBy));
		}
		catch(PDOException $e) {}
	}

	/**
	 * Notify the running game server (SystemControlPoll) to update an online player's Group & AccountType in memory
	 * so logging out does not overwrite the new group_id in the database.
	 */
	public static function enqueueOnlineRoleSync($characterName, $newGroupId, $requestedBy = 'AdminPanel')
	{
		if(trim((string)$characterName) === '')
			return;
		$safeChar = str_replace('|', '', trim((string)$characterName));
		self::enqueueServerControlRequest('sync_player_role', $safeChar . '|' . (int)$newGroupId, $requestedBy);
	}

	/**
	 * Notify the running game server (SystemControlPoll) to update an online player's Vocation in memory.
	 */
	public static function enqueueOnlineVocationSync($characterName, $newVocId, $requestedBy = 'AdminPanel')
	{
		if(trim((string)$characterName) === '')
			return;
		$safeChar = str_replace('|', '', trim((string)$characterName));
		self::enqueueServerControlRequest('set_player_vocation', $safeChar . '|' . (int)$newVocId, $requestedBy);
	}

	/**
	 * Initialize access based on account permissions (Moderador = 50, Administrador = 100, Owner = 9999)
	 */
	private function initializeAccess()
	{
		if(!$this->account || !$this->account->isLoaded())
		{
			$this->isAdmin = false;
			$this->accessibleModules = array();
			return;
		}

		if($this->permissionLevel >= self::PERM_MODERATOR)
		{
			$this->isAdmin = true;
			$modules = $this->getAvailableModules();
			$this->accessibleModules = array();
			foreach($modules as $key => $meta)
			{
				if($this->permissionLevel >= (int)$meta['access'])
					$this->accessibleModules[] = $key;
			}
		}
		else
		{
			$this->isAdmin = false;
			$this->accessibleModules = array();
		}
	}

	public function hasModuleAccess($module)
	{
		return in_array($module, $this->accessibleModules, true);
	}

	public function isAdmin()
	{
		return $this->isAdmin;
	}

	public function isOwner()
	{
		if(!$this->account || !$this->account->isLoaded())
			return false;
		return $this->permissionLevel >= self::PERM_OWNER || self::isOwnerAccount((int)$this->account->getId(), (string)$this->account->getName());
	}

	public static function isOwnerAccount($accountId, $accountName = null)
	{
		if((int)$accountId === 0)
			return false;

		$ownerName = self::getOwnerConfiguredName();
		if($accountName !== null && strcasecmp((string)$accountName, $ownerName) === 0)
			return true;

		global $SQL;
		if(!$SQL)
			return false;

		try
		{
			$row = $SQL->query('SELECT name, page_access FROM accounts WHERE id = ' . (int)$accountId . ' LIMIT 1')->fetch();
			return $row && (strcasecmp((string)$row['name'], $ownerName) === 0 || (int)$row['page_access'] >= self::PERM_OWNER);
		}
		catch(PDOException $e)
		{
			return false;
		}
	}

	public function getAccount()
	{
		return $this->account;
	}

	public function getPermissionLevel()
	{
		return $this->permissionLevel;
	}

	/**
	 * Granular action permissions separating Moderador (50), Administrador (100), and Owner (9999)
	 */
	public function hasPermission($action)
	{
		if(!$this->isAdmin())
			return false;

		if($this->permissionLevel >= self::PERM_OWNER)
			return true;

		$actionLevels = array(
			// Moderador (50): moderação de jogadores, suporte inicial (Tutor), notícias e consulta
			'kick' => self::PERM_MODERATOR,
			'ban_account' => self::PERM_MODERATOR,
			'unban_account' => self::PERM_MODERATOR,
			'teleport_temple' => self::PERM_MODERATOR,
			'clear_skull' => self::PERM_MODERATOR,
			'manage_news' => self::PERM_MODERATOR,
			'manage_tutors' => self::PERM_MODERATOR,

			// Administrador (100): gestão operacional de contas/personagens, Senior Tutors, Staff (GM/CM), sistemas, eventos e auditoria
			'create_account' => self::PERM_ADMIN,
			'edit_account' => self::PERM_ADMIN,
			'delete_account' => self::PERM_ADMIN,
			'manage_coins' => self::PERM_ADMIN,
			'send_items' => self::PERM_ADMIN,
			'ban_ip' => self::PERM_ADMIN,
			'edit_character' => self::PERM_ADMIN,
			'manage_inventory' => self::PERM_ADMIN,
			'delete_character' => self::PERM_ADMIN,
			'broadcast' => self::PERM_ADMIN,
			'manage_senior_tutors' => self::PERM_ADMIN,
			'manage_staff' => self::PERM_ADMIN,
			'manage_systems' => self::PERM_ADMIN,
			'manage_commands' => self::PERM_ADMIN,
			'manage_events' => self::PERM_ADMIN,
			'view_audit' => self::PERM_ADMIN,

			// Owner (9999): exclusivo do dono do servidor
			'manage_permissions' => self::PERM_OWNER,
			'full_db_edit' => self::PERM_OWNER,
			'manage_admins' => self::PERM_OWNER,
			'assign_god_other' => self::PERM_OWNER,
			'assign_god_owner' => self::PERM_OWNER
		);

		if(!isset($actionLevels[$action]))
			return $this->permissionLevel >= self::PERM_ADMIN;

		return $this->permissionLevel >= $actionLevels[$action];
	}

	public static function ensureAuditTable()
	{
		global $SQL;

		$SQL->query("CREATE TABLE IF NOT EXISTS `z_admin_audit_log` (
			`id` INT AUTO_INCREMENT PRIMARY KEY,
			`admin_id` INT NOT NULL,
			`admin_name` VARCHAR(255) NOT NULL,
			`action` VARCHAR(100) NOT NULL,
			`details` TEXT,
			`target_id` INT,
			`target_type` VARCHAR(50),
			`ip_address` VARCHAR(45),
			`success` TINYINT(1) DEFAULT 1,
			`created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
			INDEX idx_admin(admin_id),
			INDEX idx_action(action),
			INDEX idx_created(created_at)
		);");
	}

	public static function ensureTutorHistoryTable()
	{
		global $SQL;
		$SQL->query("CREATE TABLE IF NOT EXISTS `z_admin_tutor_history` (
			`id` INT AUTO_INCREMENT PRIMARY KEY,
			`account_id` INT NOT NULL,
			`account_name` VARCHAR(32) NOT NULL,
			`action` VARCHAR(32) NOT NULL,
			`reason` TEXT NOT NULL,
			`staff_account_id` INT NOT NULL,
			`staff_name` VARCHAR(32) NOT NULL,
			`created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
			INDEX idx_tutor_account(account_id),
			INDEX idx_tutor_action(action),
			INDEX idx_tutor_created(created_at)
		);");
	}

	public static function logAction($adminId, $action, $details, $targetId = null, $success = true)
	{
		global $SQL;

		try
		{
			self::ensureAuditTable();

			$adminId = (int)$adminId;
			$ip = isset($_SERVER['REMOTE_ADDR']) ? $_SERVER['REMOTE_ADDR'] : '0.0.0.0';

			$SQL->query("INSERT INTO z_admin_audit_log 
				(admin_id, admin_name, action, details, target_id, ip_address, success) 
				VALUES 
				(".$SQL->quote($adminId).", ".$SQL->quote(Visitor::getAccount()->getName()).", ".$SQL->quote($action).", ".$SQL->quote($details).", ".$SQL->quote($targetId).", ".$SQL->quote($ip).", ".$SQL->quote($success ? 1 : 0).");");
		}
		catch(PDOException $e)
		{
			new Error('Admin Audit Log', 'Failed to log action: ' . $e->getMessage());
		}
	}

	public static function getAuditLog($limit = 50, $offset = 0, $filters = array())
	{
		global $SQL;

		try
		{
			self::ensureAuditTable();
			$query = "SELECT * FROM z_admin_audit_log WHERE 1=1";

			if(isset($filters['admin_id']) && !empty($filters['admin_id']))
				$query .= " AND admin_id = ".$SQL->quote((int)$filters['admin_id']);

			if(isset($filters['action']) && !empty($filters['action']))
				$query .= " AND action LIKE ".$SQL->quote('%' . $filters['action'] . '%');

			if(isset($filters['from_date']) && !empty($filters['from_date']))
				$query .= " AND created_at >= ".$SQL->quote($filters['from_date']);

			if(isset($filters['to_date']) && !empty($filters['to_date']))
				$query .= " AND created_at <= ".$SQL->quote($filters['to_date']);

			$query .= " ORDER BY created_at DESC LIMIT ".(int)$offset.", ".(int)$limit;

			$result = $SQL->query($query);
			if(!$result)
				return array();
			$result = $result->fetchAll();
			return $result ? $result : array();
		}
		catch(PDOException $e)
		{
			new Error('Audit Log Query', 'Failed to fetch audit log: ' . $e->getMessage());
			return array();
		}
	}

	public static function validateCSRFToken($token = null)
	{
		if($token === null)
			$token = isset($_POST['_csrf_token']) ? $_POST['_csrf_token'] : null;

		if(!isset($_SESSION['csrf_token']) || !is_string($token))
			return false;

		return hash_equals($_SESSION['csrf_token'], $token);
	}

	public static function redirectWithFlash($url, $noticeHtml)
	{
		if($noticeHtml !== '')
			$_SESSION['admin_panel_flash'] = (string)$noticeHtml;

		if(!headers_sent())
		{
			header('Location: ' . $url);
			exit;
		}
		echo '<script>window.location.replace(' . json_encode($url) . ');</script>';
		exit;
	}

	public static function consumeFlash()
	{
		if(isset($_SESSION['admin_panel_flash']))
		{
			$msg = (string)$_SESSION['admin_panel_flash'];
			unset($_SESSION['admin_panel_flash']);
			return $msg;
		}
		return '';
	}

	public static function getCSRFToken()
	{
		if(!isset($_SESSION['csrf_token']))
		{
			$_SESSION['csrf_token'] = bin2hex(random_bytes(32));
		}
		return $_SESSION['csrf_token'];
	}

	/**
	 * Modules available in Admin Panel with exact minimum access level (50, 100, 9999)
	 */
	public function getAvailableModules()
	{
		return array(
			'dashboard' => array('name' => 'Dashboard', 'icon' => 'dashboard', 'access' => self::PERM_MODERATOR),
			'accounts' => array('name' => 'Gerenciar Contas', 'icon' => 'people', 'access' => self::PERM_MODERATOR),
			'character_management' => array('name' => 'Gerenciar Personagens', 'icon' => 'user-friends', 'access' => self::PERM_MODERATOR),
			'player_inventory' => array('name' => 'Inventário de Jogadores', 'icon' => 'briefcase', 'access' => self::PERM_ADMIN),
			'tutors' => array('name' => 'Tutores', 'icon' => 'book', 'access' => self::PERM_MODERATOR),
			'news' => array('name' => 'Gerenciar Notícias', 'icon' => 'newspaper', 'access' => self::PERM_MODERATOR),
			'item_search' => array('name' => 'Pesquisar Itens', 'icon' => 'box', 'access' => self::PERM_MODERATOR),
			'staff_management' => array('name' => 'Cargos da Equipe', 'icon' => 'shield', 'access' => self::PERM_ADMIN),
			'server_systems' => array('name' => 'Sistemas & Servidor', 'icon' => 'sliders', 'access' => self::PERM_ADMIN),
			'server_commands' => array('name' => 'Comandos do Servidor', 'icon' => 'terminal', 'access' => self::PERM_ADMIN),
			'seasonal_events' => array('name' => 'Eventos Sazonais', 'icon' => 'calendar', 'access' => self::PERM_ADMIN),
			'audit_logs' => array('name' => 'Logs de Auditoria', 'icon' => 'history', 'access' => self::PERM_ADMIN),
			'permissions' => array('name' => 'Permissões de Contas', 'icon' => 'lock', 'access' => self::PERM_OWNER),
		);
	}

	public function canAccessModule($module)
	{
		if(!$this->isAdmin())
			return false;

		$modules = $this->getAvailableModules();
		if(!isset($modules[$module]))
			return false;

		return $this->permissionLevel >= $modules[$module]['access'];
	}

	public function getAccessibleModules()
	{
		if(!$this->isAdmin())
			return array();

		$modules = $this->getAvailableModules();
		$accessible = array();

		foreach($modules as $key => $module)
		{
			if($this->canAccessModule($key))
				$accessible[$key] = $module;
		}

		return $accessible;
	}

	public static function sanitizeInput($input)
	{
		return htmlspecialchars(trim($input), ENT_QUOTES, 'UTF-8');
	}

	public static function sanitizeSQL($input)
	{
		global $SQL;
		return $SQL->quote($input);
	}

	public static function getServerStats()
	{
		global $SQL;

		try
		{
			$stats = array();

			$result = $SQL->query('SELECT COUNT(*) as total FROM accounts;')->fetch();
			$stats['total_accounts'] = $result ? (int)$result['total'] : 0;

			$result = $SQL->query('SELECT COUNT(*) as total FROM players;')->fetch();
			$stats['total_characters'] = $result ? (int)$result['total'] : 0;

			$result = $SQL->query('SELECT COUNT(*) as total FROM players_online;')->fetch();
			$stats['online_players'] = $result ? (int)$result['total'] : 0;

			$result = $SQL->query('SELECT COUNT(*) as total FROM account_bans WHERE expires_at = 0 OR expires_at > UNIX_TIMESTAMP();')->fetch();
			$stats['active_bans'] = $result ? (int)$result['total'] : 0;

			return $stats;
		}
		catch(PDOException $e)
		{
			return array();
		}
	}

	public static function getRecentActivity($limit = 5)
	{
		global $SQL;

		try
		{
			$query = "SELECT * FROM z_admin_audit_log 
					  ORDER BY created_at DESC 
					  LIMIT ".(int)$limit;

			$result = $SQL->query($query)->fetchAll();
			return $result ? $result : array();
		}
		catch(PDOException $e)
		{
			return array();
		}
	}
}
?>
