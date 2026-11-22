<?php
if(!defined('INITIALIZED'))
	exit;

/**
 * AdminAudit - Admin audit logging and management
 */
class AdminAudit
{
	private static $db;
	private static $table = 'z_admin_audit_log';

	public function __construct()
	{
		global $SQL;
		self::$db = $SQL;
		self::ensureTableExists();
	}

	/**
	 * Ensure audit log table exists
	 */
	public static function ensureTableExists()
	{
		global $SQL;
		
		try
		{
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
		catch(PDOException $e)
		{
			// Table already exists
		}
	}

	/**
	 * Log an admin action
	 */
	public static function log($adminId, $action, $details, $targetId = null, $success = true)
	{
		global $SQL;

		try
		{
			self::ensureTableExists();

			$adminId = (int)$adminId;
			$ip = isset($_SERVER['REMOTE_ADDR']) ? $_SERVER['REMOTE_ADDR'] : '0.0.0.0';
			
			$account = Visitor::getAccount();
			$adminName = $account ? $account->getName() : 'Unknown';
			
			$SQL->query("INSERT INTO " . self::$table . " 
				(admin_id, admin_name, action, details, target_id, ip_address, success) 
				VALUES 
				(".$SQL->quote($adminId).", ".$SQL->quote($adminName).", ".$SQL->quote($action).", ".$SQL->quote($details).", ".$SQL->quote($targetId).", ".$SQL->quote($ip).", ".$SQL->quote($success ? 1 : 0).");");

			return true;
		}
		catch(PDOException $e)
		{
			return false;
		}
	}

	/**
	 * Get audit logs with pagination
	 */
	public static function getLogs($limit = 50, $offset = 0, $filters = array())
	{
		global $SQL;

		try
		{
			self::ensureTableExists();

			$query = "SELECT * FROM " . self::$table . " WHERE 1=1";

			if(isset($filters['admin_id']) && !empty($filters['admin_id']))
				$query .= " AND admin_id = ".$SQL->quote((int)$filters['admin_id']);

			if(isset($filters['action']) && !empty($filters['action']))
				$query .= " AND action LIKE ".$SQL->quote('%' . $filters['action'] . '%');

			if(isset($filters['from_date']) && !empty($filters['from_date']))
				$query .= " AND DATE(created_at) >= ".$SQL->quote($filters['from_date']);

			if(isset($filters['to_date']) && !empty($filters['to_date']))
				$query .= " AND DATE(created_at) <= ".$SQL->quote($filters['to_date']);

			$query .= " ORDER BY created_at DESC LIMIT ".(int)$offset.", ".(int)$limit;

			$result = $SQL->query($query)->fetchAll();
			return $result ? $result : array();
		}
		catch(PDOException $e)
		{
			return array();
		}
	}

	/**
	 * Get total logs count
	 */
	public static function getTotalLogs($filters = array())
	{
		global $SQL;

		try
		{
			self::ensureTableExists();

			$query = "SELECT COUNT(*) as total FROM " . self::$table . " WHERE 1=1";

			if(isset($filters['admin_id']) && !empty($filters['admin_id']))
				$query .= " AND admin_id = ".$SQL->quote((int)$filters['admin_id']);

			if(isset($filters['action']) && !empty($filters['action']))
				$query .= " AND action LIKE ".$SQL->quote('%' . $filters['action'] . '%');

			if(isset($filters['from_date']) && !empty($filters['from_date']))
				$query .= " AND DATE(created_at) >= ".$SQL->quote($filters['from_date']);

			if(isset($filters['to_date']) && !empty($filters['to_date']))
				$query .= " AND DATE(created_at) <= ".$SQL->quote($filters['to_date']);

			$result = $SQL->query($query)->fetch();
			return $result['total'];
		}
		catch(PDOException $e)
		{
			return 0;
		}
	}

	/**
	 * Get logs by admin
	 */
	public static function getLogsByAdmin($adminId, $limit = 50)
	{
		global $SQL;

		try
		{
			self::ensureTableExists();

			return $SQL->query("SELECT * FROM " . self::$table . " WHERE admin_id = ".$SQL->quote((int)$adminId)." ORDER BY created_at DESC LIMIT ".(int)$limit)->fetchAll();
		}
		catch(PDOException $e)
		{
			return array();
		}
	}

	/**
	 * Get logs by action
	 */
	public static function getLogsByAction($action, $limit = 50)
	{
		global $SQL;

		try
		{
			self::ensureTableExists();

			return $SQL->query("SELECT * FROM " . self::$table . " WHERE action = ".$SQL->quote($action)." ORDER BY created_at DESC LIMIT ".(int)$limit)->fetchAll();
		}
		catch(PDOException $e)
		{
			return array();
		}
	}

	/**
	 * Clean old logs
	 */
	public static function cleanOldLogs($days = 90)
	{
		global $SQL;

		try
		{
			self::ensureTableExists();

			$cutoff_date = date('Y-m-d', strtotime('-' . (int)$days . ' days'));
			$SQL->query("DELETE FROM " . self::$table . " WHERE DATE(created_at) < ".$SQL->quote($cutoff_date));

			return true;
		}
		catch(PDOException $e)
		{
			return false;
		}
	}

	/**
	 * Get action statistics
	 */
	public static function getActionStatistics($days = 7)
	{
		global $SQL;

		try
		{
			self::ensureTableExists();

			$cutoff_date = date('Y-m-d', strtotime('-' . (int)$days . ' days'));
			
			return $SQL->query("SELECT action, COUNT(*) as count FROM " . self::$table . " 
				WHERE DATE(created_at) >= ".$SQL->quote($cutoff_date)." 
				GROUP BY action 
				ORDER BY count DESC")->fetchAll();
		}
		catch(PDOException $e)
		{
			return array();
		}
	}

	/**
	 * Get admin activity
	 */
	public static function getAdminActivity($days = 7)
	{
		global $SQL;

		try
		{
			self::ensureTableExists();

			$cutoff_date = date('Y-m-d', strtotime('-' . (int)$days . ' days'));
			
			return $SQL->query("SELECT admin_name, COUNT(*) as actions FROM " . self::$table . " 
				WHERE DATE(created_at) >= ".$SQL->quote($cutoff_date)." 
				GROUP BY admin_name 
				ORDER BY actions DESC")->fetchAll();
		}
		catch(PDOException $e)
		{
			return array();
		}
	}
}
?>
