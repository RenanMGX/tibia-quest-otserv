<?php
if(!defined('INITIALIZED'))
	exit;

/**
 * AdminCharacter - Admin character management operations
 */
class AdminCharacter
{
	private static $db;

	public function __construct()
	{
		global $SQL;
		self::$db = $SQL;
	}

	/**
	 * Get character by ID
	 */
	public static function getCharacterById($id)
	{
		try
		{
			return self::$db->query('SELECT * FROM players WHERE id = ' . self::$db->quote((int)$id) . ';')->fetch();
		}
		catch(PDOException $e)
		{
			return null;
		}
	}

	/**
	 * Get character by name
	 */
	public static function getCharacterByName($name)
	{
		try
		{
			return self::$db->query('SELECT * FROM players WHERE name = ' . self::$db->quote($name) . ';')->fetch();
		}
		catch(PDOException $e)
		{
			return null;
		}
	}

	/**
	 * Get all characters with pagination
	 */
	public static function getAllCharacters($limit = 100, $offset = 0, $search = '')
	{
		try
		{
			$query = 'SELECT p.id, p.name, p.level, p.vocation, p.account_id, p.lastlogin, a.name as account_name 
					FROM players p 
					LEFT JOIN accounts a ON p.account_id = a.id 
					WHERE 1=1';
			
			if(!empty($search))
				$query .= ' AND p.name LIKE ' . self::$db->quote('%' . $search . '%');
			
			$query .= ' ORDER BY p.level DESC LIMIT ' . (int)$offset . ', ' . (int)$limit;
			
			return self::$db->query($query)->fetchAll();
		}
		catch(PDOException $e)
		{
			return array();
		}
	}

	/**
	 * Get total character count
	 */
	public static function getTotalCharacters($search = '')
	{
		try
		{
			$query = 'SELECT COUNT(*) as total FROM players WHERE 1=1';
			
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
	 * Get characters by account
	 */
	public static function getCharactersByAccount($account_id)
	{
		try
		{
			return self::$db->query('SELECT id, name, level, vocation, lastlogin FROM players WHERE account_id = ' . (int)$account_id . ' ORDER BY name;')->fetchAll();
		}
		catch(PDOException $e)
		{
			return array();
		}
	}

	/**
	 * Update character
	 */
	public static function updateCharacter($id, $data)
	{
		global $SQL;
		
		try
		{
			$id = (int)$id;
			$updates = array();

			// Allowable fields to update
			$allowed_fields = array('level', 'experience', 'health', 'mana', 'town_id', 'vocation', 'sex');

			foreach($allowed_fields as $field)
			{
				if(isset($data[$field]))
					$updates[] = $field . ' = ' . $SQL->quote($data[$field]);
			}

			if(empty($updates))
				return true;

			$query = 'UPDATE players SET ' . implode(', ', $updates) . ' WHERE id = ' . $id . ';';
			$SQL->query($query);

			return true;
		}
		catch(PDOException $e)
		{
			throw new Exception('Erro ao atualizar personagem: ' . $e->getMessage());
		}
	}

	/**
	 * Delete character
	 */
	public static function deleteCharacter($id)
	{
		global $SQL;
		
		try
		{
			$id = (int)$id;
			
			// Get character info first
			$char = self::getCharacterById($id);
			if(!$char)
				throw new Exception('Personagem não encontrado');

			$SQL->query('UPDATE houses SET owner = 0 WHERE owner = ' . $id . ';');
			$SQL->query('UPDATE players SET marriage_status = 0, marriage_spouse = 0 WHERE marriage_spouse = ' . $id . ';');
			$SQL->query('DELETE FROM players_online WHERE player_id = ' . $id . ';');
			$SQL->query('DELETE FROM players WHERE id = ' . $id . ';');

			return true;
		}
		catch(PDOException $e)
		{
			throw new Exception('Erro ao deletar personagem: ' . $e->getMessage());
		}
	}

	/**
	 * Get character deaths
	 */
	public static function getCharacterDeaths($id, $limit = 10)
	{
		try
		{
			return self::$db->query('SELECT * FROM player_deaths WHERE player_id = ' . (int)$id . ' ORDER BY time DESC LIMIT ' . (int)$limit . ';')->fetchAll();
		}
		catch(PDOException $e)
		{
			return array();
		}
	}

	/**
	 * Get character skills
	 */
	public static function getCharacterSkills($id)
	{
		try
		{
			$char = self::getCharacterById($id);
			if(!$char)
				return array();

			$skills = array(
				'melee' => $char['skill_fist'],
				'club' => $char['skill_club'],
				'sword' => $char['skill_sword'],
				'axe' => $char['skill_axe'],
				'distance' => $char['skill_dist'],
				'shielding' => $char['skill_shielding'],
				'fishing' => $char['skill_fish'],
				'magic' => $char['maglevel']
			);

			return $skills;
		}
		catch(PDOException $e)
		{
			return array();
		}
	}

	/**
	 * Reset character skills
	 */
	public static function resetCharacterSkills($id)
	{
		global $SQL;
		
		try
		{
			$id = (int)$id;
			
			$SQL->query('UPDATE players SET 
				skill_fist = 10,
				skill_club = 10,
				skill_sword = 10,
				skill_axe = 10,
				skill_dist = 10,
				skill_shielding = 10,
				skill_fish = 10,
				maglevel = 0
				WHERE id = ' . $id . ';');

			return true;
		}
		catch(PDOException $e)
		{
			throw new Exception('Erro ao resetar skills: ' . $e->getMessage());
		}
	}

	/**
	 * Reset character level
	 */
	public static function resetCharacterLevel($id)
	{
		global $SQL;
		
		try
		{
			$id = (int)$id;
			
			$SQL->query('UPDATE players SET 
				level = 1,
				experience = 0,
				health = 100,
				mana = 0
				WHERE id = ' . $id . ';');

			return true;
		}
		catch(PDOException $e)
		{
			throw new Exception('Erro ao resetar level: ' . $e->getMessage());
		}
	}
}
?>
