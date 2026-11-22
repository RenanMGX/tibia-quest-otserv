<?php
if(!defined('INITIALIZED'))
	exit;

/**
 * AdminAccount - Admin account management operations
 */
class AdminAccount
{
	private static $db;

	public function __construct()
	{
		global $SQL;
		self::$db = $SQL;
	}

	/**
	 * Get account by ID
	 */
	public static function getAccountById($id)
	{
		try
		{
			return self::$db->query('SELECT * FROM accounts WHERE id = ' . self::$db->quote((int)$id) . ';')->fetch();
		}
		catch(PDOException $e)
		{
			return null;
		}
	}

	/**
	 * Get account by name
	 */
	public static function getAccountByName($name)
	{
		try
		{
			return self::$db->query('SELECT * FROM accounts WHERE name = ' . self::$db->quote($name) . ';')->fetch();
		}
		catch(PDOException $e)
		{
			return null;
		}
	}

	/**
	 * Get all accounts with pagination
	 */
	public static function getAllAccounts($limit = 100, $offset = 0, $search = '')
	{
		try
		{
			$query = 'SELECT id, name, email, creation, page_access FROM accounts WHERE 1=1';
			
			if(!empty($search))
				$query .= ' AND name LIKE ' . self::$db->quote('%' . $search . '%');
			
			$query .= ' ORDER BY creation DESC LIMIT ' . (int)$offset . ', ' . (int)$limit;
			
			return self::$db->query($query)->fetchAll();
		}
		catch(PDOException $e)
		{
			return array();
		}
	}

	/**
	 * Get total account count
	 */
	public static function getTotalAccounts($search = '')
	{
		try
		{
			$query = 'SELECT COUNT(*) as total FROM accounts WHERE 1=1';
			
			if(!empty($search))
				$query .= ' AND name LIKE ' . self::$db->quote('%' . $search . '%');
			
			$result = self::$db->query($query)->fetch();
			return $result['total'];
		}
		catch(PDOException $e)
		{
			return 0;
		}
	}

	/**
	 * Create new account
	 */
	public static function createAccount($name, $password, $email = '', $page_access = 0)
	{
		global $SQL;
		
		// Validation
		if(empty($name) || strlen($name) < 3 || strlen($name) > 32)
			throw new Exception('Nome deve ter entre 3 e 32 caracteres');
		
		if(!preg_match('/^[a-zA-Z0-9_]+$/', $name))
			throw new Exception('Nome contém caracteres inválidos');
		
		if(empty($password) || strlen($password) < 6)
			throw new Exception('Senha deve ter no mínimo 6 caracteres');
		
		if(!empty($email) && !filter_var($email, FILTER_VALIDATE_EMAIL))
			throw new Exception('Email inválido');

		try
		{
			// Check if account already exists
			$existing = $SQL->query('SELECT id FROM accounts WHERE name = ' . $SQL->quote($name) . ';')->fetch();
			if($existing)
				throw new Exception('Esta conta já existe');

			// Create account
			$password_hash = sha1($password);
			$SQL->query('INSERT INTO accounts (name, password, email, creation, page_access) VALUES (
				' . $SQL->quote($name) . ',
				' . $SQL->quote($password_hash) . ',
				' . $SQL->quote($email) . ',
				' . time() . ',
				' . (int)$page_access . '
			);');

			return true;
		}
		catch(PDOException $e)
		{
			throw new Exception('Erro ao criar conta: ' . $e->getMessage());
		}
	}

	/**
	 * Update account
	 */
	public static function updateAccount($id, $data)
	{
		global $SQL;
		
		try
		{
			$id = (int)$id;
			$updates = array();

			if(isset($data['email']))
			{
				if(!empty($data['email']) && !filter_var($data['email'], FILTER_VALIDATE_EMAIL))
					throw new Exception('Email inválido');
				$updates[] = 'email = ' . $SQL->quote($data['email']);
			}

			if(isset($data['password']) && !empty($data['password']))
			{
				if(strlen($data['password']) < 6)
					throw new Exception('Senha deve ter no mínimo 6 caracteres');
				$updates[] = 'password = ' . $SQL->quote(sha1($data['password']));
			}

			if(isset($data['page_access']))
				$updates[] = 'page_access = ' . (int)$data['page_access'];

			if(empty($updates))
				return true;

			$query = 'UPDATE accounts SET ' . implode(', ', $updates) . ' WHERE id = ' . $id . ';';
			$SQL->query($query);

			return true;
		}
		catch(PDOException $e)
		{
			throw new Exception('Erro ao atualizar conta: ' . $e->getMessage());
		}
	}

	/**
	 * Delete account
	 */
	public static function deleteAccount($id)
	{
		global $SQL;
		
		try
		{
			$id = (int)$id;
			
			// Delete account characters first
			$SQL->query('DELETE FROM players WHERE account_id = ' . $id . ';');
			
			// Delete account
			$SQL->query('DELETE FROM accounts WHERE id = ' . $id . ';');

			return true;
		}
		catch(PDOException $e)
		{
			throw new Exception('Erro ao deletar conta: ' . $e->getMessage());
		}
	}

	/**
	 * Ban account
	 */
	public static function banAccount($id, $reason = '')
	{
		global $SQL;
		
		try
		{
			$id = (int)$id;
			
			// Create ban record
			$SQL->query('INSERT INTO account_bans (account_id, reason, created) VALUES (
				' . $id . ',
				' . $SQL->quote($reason) . ',
				' . time() . '
			);');

			return true;
		}
		catch(PDOException $e)
		{
			// Table might not exist, create it
			try
			{
				$SQL->query("CREATE TABLE IF NOT EXISTS `account_bans` (
					`id` INT AUTO_INCREMENT PRIMARY KEY,
					`account_id` INT NOT NULL,
					`reason` TEXT,
					`created` INT,
					`unban_time` INT,
					INDEX idx_account(account_id)
				);");
				
				$SQL->query('INSERT INTO account_bans (account_id, reason, created) VALUES (
					' . $id . ',
					' . $SQL->quote($reason) . ',
					' . time() . '
				);');

				return true;
			}
			catch(PDOException $e2)
			{
				throw new Exception('Erro ao banir conta: ' . $e2->getMessage());
			}
		}
	}

	/**
	 * Unban account
	 */
	public static function unbanAccount($id)
	{
		global $SQL;
		
		try
		{
			$id = (int)$id;
			$SQL->query('DELETE FROM account_bans WHERE account_id = ' . $id . ';');
			return true;
		}
		catch(PDOException $e)
		{
			throw new Exception('Erro ao desbanir conta: ' . $e->getMessage());
		}
	}

	/**
	 * Check if account is banned
	 */
	public static function isAccountBanned($id)
	{
		global $SQL;
		
		try
		{
			$id = (int)$id;
			$ban = $SQL->query('SELECT id FROM account_bans WHERE account_id = ' . $id . ' AND (unban_time IS NULL OR unban_time > ' . time() . ');')->fetch();
			return !empty($ban);
		}
		catch(PDOException $e)
		{
			return false;
		}
	}

	/**
	 * Get account characters
	 */
	public static function getAccountCharacters($account_id)
	{
		global $SQL;
		
		try
		{
			return $SQL->query('SELECT id, name, level, vocation, lastlogin FROM players WHERE account_id = ' . (int)$account_id . ' ORDER BY name;')->fetchAll();
		}
		catch(PDOException $e)
		{
			return array();
		}
	}
}
?>
