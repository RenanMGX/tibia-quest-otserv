<?php
if(!defined('INITIALIZED'))
	exit;

header('Content-Type: text/html; charset=utf-8');
$account = isset($_REQUEST['account']) ? strtoupper(trim((string)$_REQUEST['account'])) : '';
if(empty($account))
{
	echo '<span style="color:#c0392b;">Digite um nome de conta.</span>';
	exit;
}
if(strlen($account) <= 32)
{
	if(!check_account_name($account))
	{
		echo '<span style="color:#c0392b;">Formato inválido. Use apenas letras (A-Z) e números (0-9).</span>';
		exit;
	}
	$account_db = new Account();
	$account_db->find($account);
	if($account_db->isLoaded())
		echo '<span style="color:#c0392b;">Este nome de conta já está em uso.</span>';
	else
		echo '<span style="color:#1e7e34;">Nome disponível (<strong>'.htmlspecialchars($account).'</strong>)!</span>';
}
else
	echo '<span style="color:#c0392b;">Nome muito longo (máx. 32 caracteres).</span>';
exit;