<?php
if(!defined('INITIALIZED'))
	exit;

// Admin Panel Dashboard
// Check if user has admin access
if($group_id_of_acc_logged < $config['site']['access_adminpanel'])
{
	$main_content .= '<h2>Acesso Negado</h2>Você não tem permissão para acessar o painel administrativo.';
	exit;
}

// Initialize admin panel
$admin_panel = new AdminPanel($account_logged);

if(!$admin_panel->isAdmin())
{
	$main_content .= '<h2>Acesso Negado</h2>Você não tem permissão para acessar o painel administrativo.';
	exit;
}

// Handle different admin modules
$admin_module = isset($_REQUEST['admin_module']) ? (string)$_REQUEST['admin_module'] : 'dashboard';

// Security: Validate module name
if(!preg_match('/^[a-z_]+$/', $admin_module))
	$admin_module = 'dashboard';

// Check if module is accessible
if(!$admin_panel->canAccessModule($admin_module))
{
	$main_content .= '<h2>Módulo Não Acessível</h2>Você não tem permissão para acessar este módulo.';
	exit;
}

// Include the appropriate module
$module_path = 'pages/admin_panel/' . $admin_module . '.php';

if(file_exists($module_path))
{
	include($module_path);
}
else
{
	// Default to dashboard if module not found
	$admin_module = 'dashboard';
	include('pages/admin_panel/dashboard.php');
}
?>
