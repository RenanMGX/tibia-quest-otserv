<?php
// Admin Panel Configuration
// Centralizes account access levels (0, 50, 100, 9999) and character cargos (1..7)

$_ownerAccEnv = getenv('ADMIN_OWNER_ACCOUNT_NAME');
$_ownerDispEnv = getenv('ADMIN_OWNER_DISPLAY_NAME');

$config['admin_panel'] = array(
	'owner_account_name' => ($_ownerAccEnv !== false && trim($_ownerAccEnv) !== '') ? trim($_ownerAccEnv) : 'admin',
	'owner_display_name' => ($_ownerDispEnv !== false && trim($_ownerDispEnv) !== '') ? trim($_ownerDispEnv) : 'Owner',
	// Dashboard settings
	'dashboard' => array(
		'show_stats' => true,
		'show_recent_activity' => true,
		'show_system_status' => true,
		'show_quick_actions' => true
	),

	// Security settings
	'security' => array(
		'csrf_protection' => true,
		'ip_logging' => true,
		'action_logging' => true,
		'max_login_attempts' => (int)(getenv('ADMIN_MAX_LOGIN_ATTEMPTS') ?: 5),
		'lockout_duration' => (int)(getenv('ADMIN_LOCKOUT_DURATION_SECONDS') ?: 300)
	),

	// Features
	'features' => array(
		'user_activity_monitoring' => true,
		'character_management' => true,
		'advanced_account_search' => true,
		'bulk_operations' => true,
		'reporting' => true
	),

	// UI Settings
	'ui' => array(
		'theme' => 'dark',
		'notifications' => true,
		'sidebar_collapsible' => true,
		'quick_access_toolbar' => true
	),

	// Database settings
	'database' => array(
		'audit_log_table' => 'z_admin_audit_log',
		'news_table' => 'z_news',
		'accounts_table' => 'accounts',
		'characters_table' => 'players'
	)
);

// Official website account access levels (accounts.page_access)
$config['admin_access_levels'] = array(
	0 => 'Player Normal',
	50 => 'Moderador',
	100 => 'Administrador',
	9999 => 'Owner'
);

// Official character cargos aligned with server/data/XML/groups.xml and players.group_id
$config['character_groups'] = array(
	1 => 'Player',
	2 => 'Tutor',
	3 => 'Senior Tutor',
	4 => 'Game Master',
	5 => 'Community Manager',
	6 => 'GOD',
	7 => 'GOD Owner'
);
?>
