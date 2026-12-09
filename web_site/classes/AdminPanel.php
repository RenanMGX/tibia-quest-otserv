<?php
if(!defined('INITIALIZED'))
	exit;

/**
 * AdminPanel - Base class for admin panel functionality
 * Handles permission checks, logging, and common admin operations
 */
class AdminPanel
{
	// Permission levels
	const PERM_SUPER_ADMIN = 9999;
	const PERM_ADMIN = 100;
	const PERM_MODERATOR = 50;
	
	private $account;
	private $permissionLevel;
	private $isAdmin = false;
	private $accessibleModules = array();

	public function __construct($account = null)
	{
		if($account === null)
			$account = Visitor::getAccount();
		
		$this->account = $account;
		$this->permissionLevel = $account->getPageAccess();
		$this->initializeAccess();
	}
	
	/**
	 * Initialize access based on account permissions
	 */
	private function initializeAccess()
	{
		// Check if account is logged in and has admin access
		if(!$this->account->isLoaded())
		{
			$this->isAdmin = false;
			return;
		}

		// Use page_access field to check admin status
		// Config defines PERM_SUPER_ADMIN = 9999
		global $config;
		if($this->permissionLevel >= $config['site']['access_admin_panel'])
		{
			$this->isAdmin = true;
			
			// Define accessible modules based on permission level
			if($this->permissionLevel >= self::PERM_ADMIN)
			{
				// Define accessible modules for admin users
				$this->accessibleModules = array('dashboard', 'accounts', 'character_management', 'audit_logs', 'news', 'tutors', 'staff_management', 'permissions', 'item_search', 'server_systems', 'seasonal_events');
			}
			elseif($this->permissionLevel >= self::PERM_MODERATOR)
			{
				// Define accessible modules for moderators
				$this->accessibleModules = array('dashboard', 'accounts', 'character_management', 'news', 'item_search');
			}
			else
			{
				$this->accessibleModules = array();
			}
		}
		else
		{
			$this->isAdmin = false;
			$this->accessibleModules = array();
		}
	}
	
	/**
	 * Check if user has access to a specific module
	 */
	public function hasModuleAccess($module)
	{
		return in_array($module, $this->accessibleModules);
	}
	
	/**
	 * Check if the account is an admin
	 */
	public function isAdmin()
	{
		return $this->isAdmin;
	}

	public static function isOwnerAccount($accountId, $accountName = null)
	{
		global $config;
		if((int)$accountId === 0)
			return false;

		$ownerName = isset($config['admin_panel']['owner_account_name'])
			? $config['admin_panel']['owner_account_name']
			: 'admin';
		if($accountName !== null)
			return strcasecmp((string)$accountName, $ownerName) === 0;

		global $SQL;
		try
		{
			$row = $SQL->query('SELECT name, page_access FROM accounts WHERE id = ' . (int)$accountId . ' LIMIT 1')->fetch();
			return $row && (strcasecmp((string)$row['name'], $ownerName) === 0 || (int)$row['page_access'] >= self::PERM_SUPER_ADMIN);
		}
		catch(PDOException $e)
		{
			return false;
		}
	}

	/**
	 * Get the account associated with this admin
	 */
	public function getAccount()
	{
		return $this->account;
	}

	/**
	 * Get permission level
	 */
	public function getPermissionLevel()
	{
		return $this->permissionLevel;
	}

	/**
	 * Check if admin has permission for a specific action
	 */
	public function hasPermission($action)
	{
		if(!$this->isAdmin())
			return false;

		if($this->permissionLevel >= self::PERM_SUPER_ADMIN)
			return true;

		$actionLevels = array(
			'kick' => self::PERM_MODERATOR,
			'ban_account' => self::PERM_MODERATOR,
			'unban_account' => self::PERM_MODERATOR,
			'teleport_temple' => self::PERM_MODERATOR,
			'clear_skull' => self::PERM_MODERATOR,
			'manage_news' => self::PERM_MODERATOR,
			'manage_coins' => self::PERM_ADMIN,
			'send_items' => self::PERM_ADMIN,
			'ban_ip' => self::PERM_ADMIN,
			'edit_character' => self::PERM_ADMIN,
			'delete_account' => self::PERM_ADMIN,
			'delete_character' => self::PERM_ADMIN,
			'broadcast' => self::PERM_ADMIN,
			'manage_staff' => self::PERM_ADMIN,
			'manage_tutors' => self::PERM_ADMIN,
			'manage_systems' => self::PERM_ADMIN,
			'manage_events' => self::PERM_ADMIN,
			'view_audit' => self::PERM_ADMIN,
			'manage_permissions' => self::PERM_SUPER_ADMIN,
			'full_db_edit' => self::PERM_SUPER_ADMIN
		);

		if(!isset($actionLevels[$action]))
			return $this->permissionLevel >= self::PERM_ADMIN;

		return $this->permissionLevel >= $actionLevels[$action];
	}

	/**
	 * Ensure the audit table exists before any audit operation.
	 */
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
			`action` VARCHAR(20) NOT NULL,
			`reason` TEXT NOT NULL,
			`staff_account_id` INT NOT NULL,
			`staff_name` VARCHAR(32) NOT NULL,
			`created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
			INDEX idx_tutor_account(account_id),
			INDEX idx_tutor_action(action),
			INDEX idx_tutor_created(created_at)
		);");
	}

	/**
	 * Log an admin action to database
	 */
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
			// Log to error handler but don't throw
			new Error('Admin Audit Log', 'Failed to log action: ' . $e->getMessage());
		}
	}

	/**
	 * Get audit log entries
	 */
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

	/**
	 * Check CSRF token
	 */
	public static function validateCSRFToken($token = null)
	{
		if($token === null)
			$token = isset($_POST['_csrf_token']) ? $_POST['_csrf_token'] : null;

		if(!isset($_SESSION['csrf_token']) || !is_string($token))
			return false;

		return hash_equals($_SESSION['csrf_token'], $token);
	}

	/**
	 * Redirect with a one-time flash HTML notice (Post/Redirect/Get pattern)
	 */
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

	/**
	 * Consume one-time flash HTML notice if present
	 */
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

	/**
	 * Generate CSRF token for forms
	 */
	public static function getCSRFToken()
	{
		if(!isset($_SESSION['csrf_token']))
		{
			$_SESSION['csrf_token'] = bin2hex(random_bytes(32));
		}
		return $_SESSION['csrf_token'];
	}

	/**
	 * Get list of all available admin modules
	 */
	public function getAvailableModules()
	{
		return array(
			'dashboard' => array('name' => 'Dashboard', 'icon' => 'dashboard', 'access' => self::PERM_MODERATOR),
			'accounts' => array('name' => 'Gerenciar Contas', 'icon' => 'people', 'access' => self::PERM_MODERATOR),
			'character_management' => array('name' => 'Gerenciar Personagens', 'icon' => 'user-friends', 'access' => self::PERM_MODERATOR),
			'news' => array('name' => 'Gerenciar Notícias', 'icon' => 'newspaper', 'access' => self::PERM_MODERATOR),
			'item_search' => array('name' => 'Pesquisar Itens', 'icon' => 'box', 'access' => self::PERM_MODERATOR),
			'staff_management' => array('name' => 'Administradores do Jogo', 'icon' => 'shield', 'access' => self::PERM_ADMIN),
			'tutors' => array('name' => 'Tutores', 'icon' => 'book', 'access' => self::PERM_ADMIN),
			'server_systems' => array('name' => 'Sistemas & Servidor', 'icon' => 'sliders', 'access' => self::PERM_ADMIN),
			'server_commands' => array('name' => 'Comandos do Servidor', 'icon' => 'terminal', 'access' => self::PERM_ADMIN),
			'seasonal_events' => array('name' => 'Eventos Sazonais', 'icon' => 'calendar', 'access' => self::PERM_ADMIN),
			'audit_logs' => array('name' => 'Logs de Auditoria', 'icon' => 'history', 'access' => self::PERM_ADMIN),
			'permissions' => array('name' => 'Permissões', 'icon' => 'lock', 'access' => self::PERM_SUPER_ADMIN),
		);
	}

	/**
	 * Check if a specific module is accessible by this admin
	 */
	public function canAccessModule($module)
	{
		if(!$this->isAdmin())
			return false;

		$modules = $this->getAvailableModules();
		if(!isset($modules[$module]))
			return false;

		return $this->permissionLevel >= $modules[$module]['access'];
	}

	/**
	 * Get all accessible modules for sidebar
	 */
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

	/**
	 * Sanitize input string for database
	 */
	public static function sanitizeInput($input)
	{
		return htmlspecialchars(trim($input), ENT_QUOTES, 'UTF-8');
	}

	/**
	 * Sanitize input for SQL queries
	 */
	public static function sanitizeSQL($input)
	{
		global $SQL;
		return $SQL->quote($input);
	}

	/**
	 * Get server statistics for dashboard
	 */
	public static function getServerStats()
	{
		global $SQL;
		
		try
		{
			$stats = array();
			
			// Total accounts
			$result = $SQL->query('SELECT COUNT(*) as total FROM accounts;')->fetch();
			$stats['total_accounts'] = $result ? (int)$result['total'] : 0;
			
			// Total characters
			$result = $SQL->query('SELECT COUNT(*) as total FROM players;')->fetch();
			$stats['total_characters'] = $result ? (int)$result['total'] : 0;
			
			// Online players
			$result = $SQL->query('SELECT COUNT(*) as total FROM players_online;')->fetch();
			$stats['online_players'] = $result ? (int)$result['total'] : 0;

			// Active bans
			$result = $SQL->query('SELECT COUNT(*) as total FROM account_bans WHERE expires_at = 0 OR expires_at > UNIX_TIMESTAMP();')->fetch();
			$stats['active_bans'] = $result ? (int)$result['total'] : 0;
			
			return $stats;
		}
		catch(PDOException $e)
		{
			return array();
		}
	}

	/**
	 * Get recent server activity
	 */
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
