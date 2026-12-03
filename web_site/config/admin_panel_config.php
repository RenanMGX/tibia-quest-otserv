<?php
// Admin Panel Configuration
// This file contains configuration settings for the enhanced admin panel

$config['admin_panel'] = array(
	'owner_account_name' => 'admin',
	'owner_display_name' => 'Administrador Dono',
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
		'max_login_attempts' => 5,
		'lockout_duration' => 300 // seconds (5 minutes)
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
		'theme' => 'dark', // dark, light, classic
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

// Define access levels
$config['admin_access_levels'] = array(
	'0' => 'Usuário Normal',
	'50' => 'Moderador',
	'100' => 'Administrador Staff / GM',
	'9999' => 'Administrador Dono'
);

?>