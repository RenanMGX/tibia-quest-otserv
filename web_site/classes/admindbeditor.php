<?php
if(!defined('INITIALIZED'))
	exit;

/**
 * AdminDbEditor - Editor completo de colunas das tabelas accounts e players
 * Restrito exclusivamente ao perfil Owner (page_access >= 9999).
 */
class AdminDbEditor
{
	private static $allowedTables = array('accounts', 'players');

	public static function isSuperAdmin($adminPanel)
	{
		return $adminPanel
			&& $adminPanel->isAdmin()
			&& (int)$adminPanel->getPermissionLevel() >= AdminPanel::PERM_SUPER_ADMIN
			&& $adminPanel->hasPermission('full_db_edit');
	}

	public static function getTableColumns($SQL, $table)
	{
		if(!in_array($table, self::$allowedTables, true))
			return array();

		$columns = array();
		$rows = $SQL->query('SHOW COLUMNS FROM `' . $table . '`')->fetchAll(PDO::FETCH_ASSOC);
		foreach($rows as $col)
		{
			$columns[$col['Field']] = $col;
		}
		return $columns;
	}

	public static function isBinaryColumn($colMeta)
	{
		$type = strtolower((string)$colMeta['Type']);
		return (strpos($type, 'blob') !== false || strpos($type, 'binary') !== false);
	}

	public static function isIntegerColumn($colMeta)
	{
		$type = strtolower((string)$colMeta['Type']);
		return (bool)preg_match('/^(tinyint|smallint|mediumint|int|bigint)\b/', $type);
	}

	public static function isTextColumn($colMeta)
	{
		$type = strtolower((string)$colMeta['Type']);
		return (strpos($type, 'text') !== false);
	}

	public static function getColumnLabel($table, $colName)
	{
		static $labels = array(
			'accounts' => array(
				'id' => 'ID da Conta',
				'name' => 'Nome da Conta (Login)',
				'password' => 'Senha (Hash SHA-1)',
				'secret' => 'Chave 2FA (Authenticator)',
				'type' => 'Tipo da Conta (In-game)',
				'page_access' => 'Acesso ao Painel (page_access)',
				'premdays' => 'Dias de Premium (VIP)',
				'lastday' => 'Último Dia Premium (Timestamp)',
				'coins' => 'Tibia Coins (Store In-game)',
				'premium_points' => 'Premium Points (Loja Site)',
				'vip_time' => 'Tempo VIP Extra (Timestamp)',
				'guild_points' => 'Pontos de Guild',
				'guild_points_stats' => 'Status Pontos de Guild',
				'loyalty_points' => 'Pontos de Fidelidade (Loyalty)',
				'vote' => 'Pontos de Voto',
				'email' => 'E-mail Principal',
				'rlname' => 'Nome Real',
				'location' => 'Localização / Cidade',
				'birth_date' => 'Data de Nascimento',
				'gender' => 'Gênero',
				'flag' => 'País / Bandeira',
				'key' => 'Recovery Key',
				'email_new' => 'Novo E-mail Pendente',
				'email_new_time' => 'Prazo Troca de E-mail',
				'email_code' => 'Código de Verificação E-mail',
				'next_email' => 'Próxima Troca de E-mail',
				'creation' => 'Data de Criação (Timestamp)',
				'create_date' => 'Data de Criação (Alt)',
				'create_ip' => 'IP de Criação',
				'last_post' => 'Último Post no Fórum',
				'passed' => 'Verificação Passed',
				'block' => 'Bloqueio (Block)',
				'refresh' => 'Refresh',
				'authToken' => 'Token de Autenticação'
			),
			'players' => array(
				'id' => 'ID do Personagem',
				'name' => 'Nome do Personagem',
				'account_id' => 'ID da Conta Dona',
				'group_id' => 'Grupo / Cargo In-game',
				'vocation' => 'Vocação',
				'sex' => 'Sexo',
				'former' => 'Nome Anterior',
				'level' => 'Level (Nível)',
				'experience' => 'Experiência Total',
				'health' => 'Vida Atual (HP)',
				'healthmax' => 'Vida Máxima (Max HP)',
				'mana' => 'Mana Atual (MP)',
				'manamax' => 'Mana Máxima (Max MP)',
				'maglevel' => 'Magic Level (ML)',
				'manaspent' => 'Mana Gasta (Progresso ML)',
				'soul' => 'Soul Points',
				'cap' => 'Capacidade (Cap)',
				'stamina' => 'Stamina (em minutos)',
				'balance' => 'Saldo no Banco (Gold)',
				'town_id' => 'Cidade Natal (Town ID)',
				'posx' => 'Posição X',
				'posy' => 'Posição Y',
				'posz' => 'Posição Z (Andar)',
				'looktype' => 'Outfit (LookType)',
				'lookhead' => 'Cor da Cabeça (Head)',
				'lookbody' => 'Cor do Corpo (Body)',
				'looklegs' => 'Cor das Pernas (Legs)',
				'lookfeet' => 'Cor dos Pés (Feet)',
				'lookaddons' => 'Addons (0-3)',
				'skill_fist' => 'Fist Fighting',
				'skill_fist_tries' => 'Fist (Tries)',
				'skill_club' => 'Club Fighting',
				'skill_club_tries' => 'Club (Tries)',
				'skill_sword' => 'Sword Fighting',
				'skill_sword_tries' => 'Sword (Tries)',
				'skill_axe' => 'Axe Fighting',
				'skill_axe_tries' => 'Axe (Tries)',
				'skill_dist' => 'Distance Fighting',
				'skill_dist_tries' => 'Distance (Tries)',
				'skill_shielding' => 'Shielding',
				'skill_shielding_tries' => 'Shielding (Tries)',
				'skill_fishing' => 'Fishing',
				'skill_fishing_tries' => 'Fishing (Tries)',
				'skill_critical_hit_chance' => 'Critical Chance',
				'skill_critical_hit_chance_tries' => 'Critical Chance (Tries)',
				'skill_critical_hit_damage' => 'Critical Damage',
				'skill_critical_hit_damage_tries' => 'Critical Damage (Tries)',
				'skill_life_leech_chance' => 'Life Leech Chance',
				'skill_life_leech_chance_tries' => 'Life Leech Chance (Tries)',
				'skill_life_leech_amount' => 'Life Leech Amount',
				'skill_life_leech_amount_tries' => 'Life Leech Amount (Tries)',
				'skill_mana_leech_chance' => 'Mana Leech Chance',
				'skill_mana_leech_chance_tries' => 'Mana Leech Chance (Tries)',
				'skill_mana_leech_amount' => 'Mana Leech Amount',
				'skill_mana_leech_amount_tries' => 'Mana Leech Amount (Tries)',
				'skill_criticalhit_chance' => 'Critical Chance (Alt)',
				'skill_criticalhit_damage' => 'Critical Damage (Alt)',
				'skill_lifeleech_chance' => 'Life Leech Chance (Alt)',
				'skill_lifeleech_amount' => 'Life Leech Amount (Alt)',
				'skill_manaleech_chance' => 'Mana Leech Chance (Alt)',
				'skill_manaleech_amount' => 'Mana Leech Amount (Alt)',
				'blessings' => 'Blessings (Bitmask)',
				'blessings1' => 'Blessing 1 (Wisdom of Solitude)',
				'blessings2' => 'Blessing 2 (Spark of the Phoenix)',
				'blessings3' => 'Blessing 3 (Fire of the Suns)',
				'blessings4' => 'Blessing 4 (Spiritual Shielding)',
				'blessings5' => 'Blessing 5 (Embrace of Tibia)',
				'blessings6' => 'Blessing 6 (Twist of Fate)',
				'blessings7' => 'Blessing 7 (Heart of the Mountain)',
				'blessings8' => 'Blessing 8 (Blood of the Mountain)',
				'skull' => 'Tipo de Skull (0-5)',
				'skulltime' => 'Tempo de Skull (Timestamp)',
				'offlinetraining_time' => 'Treino Offline (segundos)',
				'offlinetraining_skill' => 'Skill Treino Offline (-1=off)',
				'prey_stamina_1' => 'Prey Slot 1 Stamina',
				'prey_stamina_2' => 'Prey Slot 2 Stamina',
				'prey_stamina_3' => 'Prey Slot 3 Stamina',
				'prey_column' => 'Coluna Prey',
				'bonus_reroll' => 'Prey Bonus Rerolls',
				'xpboost_stamina' => 'Store XP Boost (segundos)',
				'xpboost_value' => 'Store XP Boost (%)',
				'comment' => 'Comentário do Perfil',
				'description' => 'Descrição (Look)',
				'signature' => 'Assinatura no Fórum',
				'hide_char' => 'Ocultar Personagem (0/1)',
				'hide_skills' => 'Ocultar Skills (0/1)',
				'hide_set' => 'Ocultar Equipamentos (0/1)',
				'marriage_status' => 'Status de Casamento',
				'marriage_spouse' => 'ID do Cônjuge',
				'loyalty_ranking' => 'Exibir no Ranking Loyalty',
				'cast' => 'Cast Ativo (0/1)',
				'save' => 'Salvar ao Deslogar (0/1)',
				'deleted' => 'Deletado (0/1)',
				'deletion' => 'Agendamento Deleção',
				'lastlogin' => 'Último Login',
				'lastlogout' => 'Último Logout',
				'lastip' => 'Último IP',
				'onlinetime' => 'Tempo Online (segundos)',
				'create_ip' => 'IP de Criação',
				'create_date' => 'Data de Criação',
				'conditions' => 'Condições Ativas (Binário)'
			)
		);

		if(isset($labels[$table][$colName]))
			return $labels[$table][$colName];

		return ucwords(str_replace('_', ' ', $colName));
	}

	public static function getAccountGroups()
	{
		return array(
			'Identidade & Acesso' => array('id', 'name', 'email', 'type', 'page_access', 'secret', 'authToken', 'key', 'flag'),
			'Premium, Coins & Pontos' => array('premdays', 'lastday', 'coins', 'premium_points', 'vip_time', 'guild_points', 'guild_points_stats', 'loyalty_points', 'vote'),
			'Dados Pessoais & Troca de E-mail' => array('rlname', 'location', 'birth_date', 'gender', 'email_new', 'email_new_time', 'email_code', 'next_email'),
			'Sistema & Controle' => array('creation', 'create_date', 'create_ip', 'last_post', 'passed', 'block', 'refresh')
		);
	}

	public static function getPlayerGroups()
	{
		return array(
			'Identidade & Conta' => array('id', 'name', 'account_id', 'group_id', 'vocation', 'sex', 'former'),
			'Nível, Vida, Mana & Banco' => array('level', 'experience', 'health', 'healthmax', 'mana', 'manamax', 'maglevel', 'manaspent', 'soul', 'cap', 'stamina', 'balance'),
			'Posição & Mapa' => array('town_id', 'posx', 'posy', 'posz'),
			'Aparência (Outfit)' => array('looktype', 'lookhead', 'lookbody', 'looklegs', 'lookfeet', 'lookaddons'),
			'Skills Principais' => array(
				'skill_fist', 'skill_fist_tries',
				'skill_club', 'skill_club_tries',
				'skill_sword', 'skill_sword_tries',
				'skill_axe', 'skill_axe_tries',
				'skill_dist', 'skill_dist_tries',
				'skill_shielding', 'skill_shielding_tries',
				'skill_fishing', 'skill_fishing_tries'
			),
			'Skills Especiais (Critical / Leech)' => array(
				'skill_critical_hit_chance', 'skill_critical_hit_chance_tries',
				'skill_critical_hit_damage', 'skill_critical_hit_damage_tries',
				'skill_life_leech_chance', 'skill_life_leech_chance_tries',
				'skill_life_leech_amount', 'skill_life_leech_amount_tries',
				'skill_mana_leech_chance', 'skill_mana_leech_chance_tries',
				'skill_mana_leech_amount', 'skill_mana_leech_amount_tries',
				'skill_criticalhit_chance', 'skill_criticalhit_damage',
				'skill_lifeleech_chance', 'skill_lifeleech_amount',
				'skill_manaleech_chance', 'skill_manaleech_amount'
			),
			'Blessings & Skull' => array('blessings', 'blessings1', 'blessings2', 'blessings3', 'blessings4', 'blessings5', 'blessings6', 'blessings7', 'blessings8', 'skull', 'skulltime'),
			'Treino Offline, Prey & XP Boost' => array('offlinetraining_time', 'offlinetraining_skill', 'prey_stamina_1', 'prey_stamina_2', 'prey_stamina_3', 'prey_column', 'bonus_reroll', 'xpboost_stamina', 'xpboost_value'),
			'Perfil, Social & Visibilidade' => array('comment', 'description', 'signature', 'hide_char', 'hide_skills', 'hide_set', 'marriage_status', 'marriage_spouse', 'loyalty_ranking', 'cast'),
			'Sistema, Sessão & Deleção' => array('save', 'deleted', 'deletion', 'lastlogin', 'lastlogout', 'lastip', 'onlinetime', 'create_ip', 'create_date', 'conditions')
		);
	}

	public static function getColumnHint($colName, $value)
	{
		if($value === null || $value === '')
			return '';

		if(in_array($colName, array('lastip', 'create_ip'), true))
		{
			$intVal = (int)$value;
			if($intVal !== 0)
				return 'IPv4: ' . long2ip($intVal);
		}
		if($colName === 'stamina')
		{
			$m = max(0, (int)$value);
			return sprintf('Equivale a %dh %02dm (máx. padrão: 2520 = 42h)', floor($m / 60), $m % 60);
		}
		if($colName === 'offlinetraining_time' || $colName === 'onlinetime')
		{
			$s = max(0, (int)$value);
			return sprintf('Equivale a %dh %02dm', floor($s / 3600), floor(($s % 3600) / 60));
		}
		if($colName === 'balance')
		{
			return number_format((float)$value, 0, ',', '.') . ' gp';
		}
		if($colName === 'experience')
		{
			return number_format((float)$value, 0, ',', '.') . ' XP';
		}
		if(in_array($colName, array('creation', 'create_date', 'lastlogin', 'lastlogout', 'lastday', 'email_new_time', 'next_email', 'last_post', 'vip_time', 'deletion', 'skulltime'), true))
		{
			$ts = (int)$value;
			if($ts > 1000000000)
				return 'Data: ' . date('d/m/Y H:i:s', $ts);
		}
		return '';
	}

	public static function processUpdate($SQL, $table, $rowId, $currentRow, $postData, $options = array())
	{
		$result = array('ok' => false, 'changed' => array(), 'errors' => array(), 'log_summary' => '');
		if(!in_array($table, self::$allowedTables, true))
		{
			$result['errors'][] = 'Tabela inválida.';
			return $result;
		}

		$columns = self::getTableColumns($SQL, $table);
		if(empty($columns))
		{
			$result['errors'][] = 'Não foi possível ler as colunas da tabela ' . $table . '.';
			return $result;
		}

		$postedCols = isset($postData['db_col']) && is_array($postData['db_col']) ? $postData['db_col'] : array();
		$nullCols = isset($postData['db_null']) && is_array($postData['db_null']) ? $postData['db_null'] : array();
		$loggedAccountId = isset($options['logged_account_id']) ? (int)$options['logged_account_id'] : 0;

		$setClauses = array();
		$bindParams = array();
		$changedLog = array();

		foreach($columns as $colName => $colMeta)
		{
			if($colName === 'id' || self::isBinaryColumn($colMeta))
				continue;

			if($table === 'accounts' && $colName === 'password')
			{
				$plainPass = isset($postData['db_password_plain']) ? (string)$postData['db_password_plain'] : '';
				$rawHash = isset($postedCols['password']) ? trim((string)$postedCols['password']) : '';
				$newHash = null;

				if($plainPass !== '')
				{
					if(strlen($plainPass) < 4)
					{
						$result['errors'][] = 'A nova senha em texto puro deve ter no mínimo 4 caracteres.';
						continue;
					}
					$newHash = sha1($plainPass);
				}
				elseif($rawHash !== '' && $rawHash !== (string)$currentRow['password'])
				{
					if(!preg_match('/^[a-fA-F0-9]{40}$/', $rawHash))
					{
						$result['errors'][] = 'O hash direto da coluna password deve ter exatamente 40 caracteres hexadecimais (SHA-1).';
						continue;
					}
					$newHash = strtolower($rawHash);
				}

				if($newHash !== null && $newHash !== (string)$currentRow['password'])
				{
					$setClauses[] = '`password` = ?';
					$bindParams[] = array('value' => $newHash, 'is_null' => false);
					$changedLog[] = 'password=[alterada]';
				}
				continue;
			}

			if(!array_key_exists($colName, $postedCols) && !isset($nullCols[$colName]))
				continue;

			$allowsNull = (strtoupper((string)$colMeta['Null']) === 'YES');
			$isNullRequested = $allowsNull && isset($nullCols[$colName]) && (string)$nullCols[$colName] === '1';
			$oldVal = array_key_exists($colName, $currentRow) ? $currentRow[$colName] : null;

			if($isNullRequested)
			{
				if($oldVal !== null)
				{
					$setClauses[] = '`' . $colName . '` = ?';
					$bindParams[] = array('value' => null, 'is_null' => true);
					$changedLog[] = $colName . ':' . (string)$oldVal . '->NULL';
				}
				continue;
			}

			$rawVal = isset($postedCols[$colName]) ? (string)$postedCols[$colName] : '';

			if(self::isIntegerColumn($colMeta))
			{
				$trimmed = trim($rawVal);
				if($trimmed === '' && $allowsNull)
				{
					if($oldVal !== null)
					{
						$setClauses[] = '`' . $colName . '` = ?';
						$bindParams[] = array('value' => null, 'is_null' => true);
						$changedLog[] = $colName . ':' . (string)$oldVal . '->NULL';
					}
					continue;
				}
				if(!preg_match('/^-?\d+$/', $trimmed))
				{
					$result['errors'][] = 'A coluna "' . $colName . '" exige um número inteiro válido (recebido: "' . $trimmed . '").';
					continue;
				}
				$newVal = $trimmed;
			}
			else
			{
				$newVal = $rawVal;
			}

			if($table === 'accounts' && $colName === 'page_access' && (int)$rowId === $loggedAccountId && (int)$newVal < AdminPanel::PERM_OWNER)
			{
				$result['errors'][] = 'Não é permitido reduzir o próprio page_access abaixo de 9999 (Owner).';
				continue;
			}
			if($table === 'accounts' && $colName === 'page_access' && !in_array((int)$newVal, array(0, 50, 100, 9999), true))
			{
				$result['errors'][] = 'A coluna page_access aceita apenas os níveis oficiais: 0 (Player Normal), 50 (Moderador), 100 (Administrador) ou 9999 (Owner).';
				continue;
			}
			if($table === 'accounts' && $colName === 'type' && ((int)$newVal < 1 || (int)$newVal > 5))
			{
				$result['errors'][] = 'A coluna type do motor C++ aceita apenas valores de 1 a 5 (AccountType_t).';
				continue;
			}
			if($table === 'players' && $colName === 'group_id')
			{
				$gidCheck = (int)$newVal;
				if($gidCheck < 1 || $gidCheck > 7)
				{
					$result['errors'][] = 'A coluna group_id aceita apenas os cargos oficiais de 1 (Player) a 7 (GOD Owner).';
					continue;
				}
				if($gidCheck === AdminPanel::GROUP_GOD_OWNER)
				{
					$effectiveAccId = isset($postedCols['account_id']) && preg_match('/^\d+$/', trim((string)$postedCols['account_id']))
						? (int)$postedCols['account_id']
						: (int)$currentRow['account_id'];
					if(!AdminPanel::isOwnerAccount($effectiveAccId))
					{
						$result['errors'][] = 'O cargo 7 (GOD Owner) é reservado exclusivamente para personagens da conta Owner (9999).';
						continue;
					}
				}
				if($gidCheck < AdminPanel::GROUP_GAMEMASTER && !array_key_exists('vocation', $postedCols) && (int)$currentRow['vocation'] === 24)
				{
					$setClauses[] = '`vocation` = ?';
					$bindParams[] = array('value' => '1', 'is_null' => false);
					$changedLog[] = 'vocation:24->1';
				}
			}

			if($table === 'players' && $colName === 'vocation')
			{
				$effectiveGroupId = (isset($postedCols['group_id']) && preg_match('/^\d+$/', trim((string)$postedCols['group_id'])))
					? (int)$postedCols['group_id']
					: (int)$currentRow['group_id'];
				if((int)$newVal === 24 && $effectiveGroupId < AdminPanel::GROUP_GAMEMASTER)
				{
					if((int)$currentRow['vocation'] === 24)
					{
						$newVal = '1';
					}
					else
					{
						$result['errors'][] = 'A classe exclusiva "The Others" (vocation 24) é restrita a personagens da Staff (GM / CM / GOD / GOD Owner, group_id >= 4).';
						continue;
					}
				}
			}

			if($colName === 'name')
			{
				$newVal = trim($newVal);
				if($newVal === '')
				{
					$result['errors'][] = 'A coluna "name" não pode ficar vazia.';
					continue;
				}
				if($newVal !== (string)$oldVal)
				{
					$dupStmt = $SQL->prepare('SELECT id FROM `' . $table . '` WHERE `name` = ? AND `id` != ? LIMIT 1');
					$dupStmt->execute(array($newVal, (int)$rowId));
					if($dupStmt->fetch())
					{
						$result['errors'][] = 'Já existe outro registro em "' . $table . '" com o nome "' . $newVal . '".';
						continue;
					}
				}
			}

			if($table === 'players' && $colName === 'account_id' && (string)$newVal !== (string)$oldVal)
			{
				$accCheck = $SQL->prepare('SELECT id FROM `accounts` WHERE `id` = ? LIMIT 1');
				$accCheck->execute(array((int)$newVal));
				if(!$accCheck->fetch())
				{
					$result['errors'][] = 'A conta informada em account_id (' . $newVal . ') não existe na tabela accounts.';
					continue;
				}
			}

			$oldComparable = ($oldVal === null) ? null : (string)$oldVal;
			if($oldComparable === (string)$newVal)
				continue;

			$setClauses[] = '`' . $colName . '` = ?';
			$bindParams[] = array('value' => $newVal, 'is_null' => false);
			$logOld = ($oldVal === null) ? 'NULL' : (function_exists('mb_substr') ? mb_substr((string)$oldVal, 0, 40, 'UTF-8') : substr((string)$oldVal, 0, 40));
			$logNew = function_exists('mb_substr') ? mb_substr((string)$newVal, 0, 40, 'UTF-8') : substr((string)$newVal, 0, 40);
			$changedLog[] = $colName . ':' . $logOld . '->' . $logNew;
		}

		if(!empty($result['errors']))
			return $result;

		if(empty($setClauses))
		{
			$result['ok'] = true;
			$result['changed'] = array();
			$result['log_summary'] = 'Nenhuma coluna foi alterada.';
			return $result;
		}

		try
		{
			$sql = 'UPDATE `' . $table . '` SET ' . implode(', ', $setClauses) . ' WHERE `id` = ?';
			$stmt = $SQL->prepare($sql);
			$paramIdx = 1;
			foreach($bindParams as $bp)
			{
				if($bp['is_null'])
					$stmt->bindValue($paramIdx, null, PDO::PARAM_NULL);
				else
					$stmt->bindValue($paramIdx, $bp['value'], PDO::PARAM_STR);
				$paramIdx++;
			}
			$stmt->bindValue($paramIdx, (int)$rowId, PDO::PARAM_INT);
			$stmt->execute();

			$result['ok'] = true;
			$result['changed'] = $changedLog;
			$result['log_summary'] = implode(', ', $changedLog);
		}
		catch(PDOException $e)
		{
			$result['errors'][] = 'Erro ao salvar no banco de dados: ' . $e->getMessage();
		}

		return $result;
	}

	public static function renderEditorHtml($table, $row, $columns, $groups, $csrfToken, $hiddenFields, $options = array())
	{
		$editorId = 'dbEditor_' . preg_replace('/[^a-z0-9_]/i', '', $table);
		$title = isset($options['title']) ? $options['title'] : ('Editor Completo da Tabela `' . $table . '`');
		$subtitle = isset($options['subtitle']) ? $options['subtitle'] : 'Acesso exclusivo Owner (9999) a todas as colunas do banco de dados.';
		$warningHtml = isset($options['warning_html']) ? $options['warning_html'] : '';
		$selectOptions = isset($options['select_options']) && is_array($options['select_options']) ? $options['select_options'] : array();
		$totalCols = count($columns);

		$groupedCols = array();
		$resolvedGroups = array();
		foreach($groups as $groupName => $colNames)
		{
			$validCols = array();
			foreach($colNames as $cName)
			{
				if(isset($columns[$cName]))
				{
					$validCols[] = $cName;
					$groupedCols[$cName] = true;
				}
			}
			if(!empty($validCols))
				$resolvedGroups[$groupName] = $validCols;
		}

		$extraCols = array();
		foreach($columns as $cName => $cMeta)
		{
			if($table === 'accounts' && $cName === 'password')
				continue;
			if(!isset($groupedCols[$cName]))
				$extraCols[] = $cName;
		}
		if(!empty($extraCols))
			$resolvedGroups['Outras Colunas do Banco'] = $extraCols;

		$html = '<div class="dbe-shell" id="' . htmlspecialchars($editorId) . '">';
		$html .= '<div class="dbe-header">
			<div>
				<h3 class="dbe-title">' . htmlspecialchars($title) . ' <span class="dbe-badge-9999">OWNER 9999</span></h3>
				<p class="dbe-subtitle">' . htmlspecialchars($subtitle) . ' &bull; <strong>' . $totalCols . ' colunas</strong> carregadas diretamente do MySQL.</p>
			</div>
		</div>';

		if($warningHtml !== '')
			$html .= $warningHtml;

		// Toolbar de busca e filtro rápido
		$html .= '<div class="dbe-toolbar">
			<input type="search" class="dbe-search" data-target="' . htmlspecialchars($editorId) . '" placeholder="Buscar campo por nome ou coluna SQL (ex: saldo, balance, coins, sword, stamina)...">
		</div>';

		// Pílulas de categoria
		$html .= '<div class="dbe-pills" data-target="' . htmlspecialchars($editorId) . '">
			<button type="button" class="dbe-pill is-active" data-group="__all__">Todas (' . $totalCols . ')</button>';
		if($table === 'accounts' && isset($columns['password']))
			$html .= '<button type="button" class="dbe-pill" data-group="grp_password">Senha</button>';
		$gIdx = 0;
		foreach($resolvedGroups as $groupName => $colNames)
		{
			$gKey = 'grp_' . $gIdx;
			$gIdx++;
			$html .= '<button type="button" class="dbe-pill" data-group="' . $gKey . '">' . htmlspecialchars($groupName) . ' (' . count($colNames) . ')</button>';
		}
		$html .= '</div>';

		$html .= '<form method="post" class="dbe-form" data-editor="' . htmlspecialchars($editorId) . '">
			<input type="hidden" name="_csrf_token" value="' . htmlspecialchars($csrfToken) . '">';
		foreach($hiddenFields as $hName => $hVal)
		{
			$html .= '<input type="hidden" name="' . htmlspecialchars($hName) . '" value="' . htmlspecialchars((string)$hVal) . '">';
		}

		// Seção especial de senha para tabela accounts
		if($table === 'accounts' && isset($columns['password']))
		{
			$html .= '<div class="dbe-group" data-group-key="grp_password">
				<div class="dbe-group-head"><span>Alterar Senha da Conta</span><span class="dbe-group-count">coluna password</span></div>
				<div class="dbe-grid">
					<div class="dbe-field" data-search="senha nova password texto puro">
						<div class="dbe-field-top"><span class="dbe-field-label">Nova Senha (texto puro)</span><span class="dbe-col-tag">SHA-1 auto</span></div>
						<input type="password" name="db_password_plain" value="" data-orig="" autocomplete="new-password" placeholder="Deixe vazio para manter a atual" class="dbe-input dbe-track">
						<span class="dbe-hint">Se preenchida, aplica SHA-1 automaticamente.</span>
					</div>
					<div class="dbe-field" data-search="password hash sha1 senha">
						<div class="dbe-field-top"><span class="dbe-field-label">Hash SHA-1 Atual</span><span class="dbe-col-tag">password</span></div>
						<input type="text" name="db_col[password]" value="' . htmlspecialchars((string)$row['password']) . '" data-orig="' . htmlspecialchars((string)$row['password']) . '" class="dbe-input dbe-track" style="font-family:monospace;font-size:11px;">
						<span class="dbe-field-meta">' . htmlspecialchars($columns['password']['Type']) . ' &bull; altere apenas para gravar hash direto</span>
					</div>
				</div>
			</div>';
		}

		$gIdx = 0;
		foreach($resolvedGroups as $groupName => $colNames)
		{
			$gKey = 'grp_' . $gIdx;
			$gIdx++;
			$html .= '<div class="dbe-group" data-group-key="' . $gKey . '">
				<div class="dbe-group-head"><span>' . htmlspecialchars($groupName) . '</span><span class="dbe-group-count">' . count($colNames) . ' campos</span></div>
				<div class="dbe-grid">';

			foreach($colNames as $colName)
			{
				$colMeta = $columns[$colName];
				$val = array_key_exists($colName, $row) ? $row[$colName] : null;
				$isNull = ($val === null);
				$allowsNull = (strtoupper((string)$colMeta['Null']) === 'YES');
				$isBinary = self::isBinaryColumn($colMeta);
				$isPk = ($colName === 'id');
				$label = self::getColumnLabel($table, $colName);
				$hint = self::getColumnHint($colName, $val);
				$searchBlob = strtolower($colName . ' ' . $label . ' ' . $groupName);
				$origStr = $isNull ? '' : (string)$val;

				$html .= '<div class="dbe-field" data-search="' . htmlspecialchars($searchBlob) . '">';
				$html .= '<div class="dbe-field-top">
					<span class="dbe-field-label">' . htmlspecialchars($label) . '</span>
				</div>
				<div class="dbe-field-meta">
					<span class="dbe-col-tag">' . htmlspecialchars($colName) . '</span>
					<span>' . htmlspecialchars($colMeta['Type']) . '</span>
				</div>';

				if($isPk)
				{
					$html .= '<input type="text" value="' . htmlspecialchars((string)$val) . '" disabled class="dbe-input">';
					$html .= '<span class="dbe-field-meta">Chave primária (somente leitura)</span>';
				}
				elseif($isBinary)
				{
					$byteLen = is_string($val) ? strlen($val) : 0;
					$html .= '<input type="text" value="[BINÁRIO / BLOB: ' . $byteLen . ' bytes]" disabled class="dbe-input">';
					$html .= '<span class="dbe-field-meta">Protegido contra corrupção binária</span>';
				}
				elseif(isset($selectOptions[$colName]) && is_array($selectOptions[$colName]))
				{
					$opts = $selectOptions[$colName];
					$strVal = (string)$val;
					$html .= '<select name="db_col[' . htmlspecialchars($colName) . ']" data-orig="' . htmlspecialchars($origStr) . '" class="dbe-select dbe-track">';
					$matched = false;
					foreach($opts as $optVal => $optLabel)
					{
						$sel = ($strVal === (string)$optVal) ? ' selected' : '';
						if($sel !== '') $matched = true;
						$html .= '<option value="' . htmlspecialchars((string)$optVal) . '"' . $sel . '>' . htmlspecialchars((string)$optVal . ' - ' . $optLabel) . '</option>';
					}
					if(!$matched && !$isNull)
						$html .= '<option value="' . htmlspecialchars($strVal) . '" selected>' . htmlspecialchars($strVal . ' (Valor atual)') . '</option>';
					$html .= '</select>';
				}
				elseif(self::isTextColumn($colMeta))
				{
					$html .= '<textarea name="db_col[' . htmlspecialchars($colName) . ']" data-orig="' . htmlspecialchars($origStr) . '" rows="2" class="dbe-textarea dbe-track">' . htmlspecialchars($origStr) . '</textarea>';
				}
				else
				{
					$inputMode = self::isIntegerColumn($colMeta) ? ' inputmode="numeric"' : '';
					$html .= '<input type="text"' . $inputMode . ' name="db_col[' . htmlspecialchars($colName) . ']" value="' . htmlspecialchars($origStr) . '" data-orig="' . htmlspecialchars($origStr) . '" class="dbe-input dbe-track">';
				}

				if($allowsNull && !$isPk && !$isBinary)
				{
					$html .= '<label class="dbe-null-toggle">
						<input type="checkbox" name="db_null[' . htmlspecialchars($colName) . ']" value="1" data-orig-null="' . ($isNull ? '1' : '0') . '" class="dbe-track-null"' . ($isNull ? ' checked' : '') . '> Definir como NULL
					</label>';
				}

				if($hint !== '')
					$html .= '<span class="dbe-hint">' . htmlspecialchars($hint) . '</span>';

				$html .= '</div>';
			}

			$html .= '</div></div>';
		}

		$html .= '<div class="dbe-sticky-bar">
			<span class="dbe-dirty-counter" data-counter="' . htmlspecialchars($editorId) . '">Nenhuma alteração pendente</span>
			<div style="display:flex;gap:8px;flex-wrap:wrap;">
				<button type="reset" class="btn btn-secondary" style="padding:6px 12px;">Desfazer Alterações</button>
				<button type="submit" class="btn btn-success" style="padding:6px 14px;" onclick="return confirm(\'Salvar as colunas alteradas diretamente no banco de dados?\')">Salvar Alterações no Banco</button>
			</div>
		</div></form></div>';

		$html .= '<script>
		(function(){
			if(window.__adminDbEditorV2) return;
			window.__adminDbEditorV2 = true;

			function applyFilters(root) {
				var searchEl = root.querySelector(".dbe-search");
				var q = searchEl ? searchEl.value.trim().toLowerCase() : "";
				var activePill = root.querySelector(".dbe-pill.is-active");
				var activeGroup = activePill ? activePill.getAttribute("data-group") : "__all__";
				var groups = root.querySelectorAll(".dbe-group");
				groups.forEach(function(g){
					var gKey = g.getAttribute("data-group-key");
					var groupAllowed = (q !== "" || activeGroup === "__all__" || activeGroup === gKey);
					if(!groupAllowed) {
						g.style.display = "none";
						return;
					}
					var fields = g.querySelectorAll(".dbe-field");
					var visible = 0;
					fields.forEach(function(f){
						var hay = f.getAttribute("data-search") || "";
						var ok = (q === "" || hay.indexOf(q) !== -1);
						f.style.display = ok ? "" : "none";
						if(ok) visible++;
					});
					g.style.display = (visible > 0) ? "" : "none";
				});
			}

			function updateDirty(form) {
				var root = document.getElementById(form.getAttribute("data-editor"));
				if(!root) return;
				var dirtyCount = 0;
				form.querySelectorAll(".dbe-field").forEach(function(field){
					var isDirty = false;
					var inp = field.querySelector(".dbe-track");
					if(inp && inp.value !== (inp.getAttribute("data-orig") || "")) isDirty = true;
					var chk = field.querySelector(".dbe-track-null");
					if(chk && (chk.checked ? "1" : "0") !== (chk.getAttribute("data-orig-null") || "0")) isDirty = true;
					field.classList.toggle("is-dirty", isDirty);
					if(isDirty) dirtyCount++;
				});
				var counter = root.querySelector(".dbe-dirty-counter");
				if(counter) {
					counter.textContent = dirtyCount === 0
						? "Nenhuma alteração pendente"
						: dirtyCount + " campo(s) alterado(s) pronto(s) para salvar";
				}
			}

			document.addEventListener("input", function(e){
				if(e.target.classList && e.target.classList.contains("dbe-search")) {
					var root = document.getElementById(e.target.getAttribute("data-target"));
					if(root) applyFilters(root);
				}
				if(e.target.classList && e.target.classList.contains("dbe-track")) {
					var form = e.target.closest("form.dbe-form");
					if(form) updateDirty(form);
				}
			});

			document.addEventListener("change", function(e){
				if(e.target.classList && (e.target.classList.contains("dbe-track") || e.target.classList.contains("dbe-track-null"))) {
					var form = e.target.closest("form.dbe-form");
					if(form) updateDirty(form);
				}
			});

			document.addEventListener("reset", function(e){
				if(e.target && e.target.classList && e.target.classList.contains("dbe-form")) {
					setTimeout(function(){ updateDirty(e.target); }, 0);
				}
			});

			document.addEventListener("click", function(e){
				if(e.target.classList && e.target.classList.contains("dbe-pill")) {
					var pillsWrap = e.target.closest(".dbe-pills");
					if(!pillsWrap) return;
					pillsWrap.querySelectorAll(".dbe-pill").forEach(function(b){ b.classList.remove("is-active"); });
					e.target.classList.add("is-active");
					var root = document.getElementById(pillsWrap.getAttribute("data-target"));
					if(root) applyFilters(root);
				}
			});
		})();
		</script>';

		return $html;
	}
}
?>
