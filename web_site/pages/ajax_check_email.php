<?php
if(!defined('INITIALIZED'))
	exit;

header('Content-Type: text/html; charset=utf-8');
$email = isset($_REQUEST['email']) ? trim((string)$_REQUEST['email']) : '';
if(empty($email))
{
	echo '<span style="color:#c0392b;">Informe um e-mail.</span>';
	exit;
}
if(strlen($email) <= 255)
{
	if(filter_var($email, FILTER_VALIDATE_EMAIL))
	{
		if($config['site']['one_email'])
		{
			$email_db = new Account();
			$email_db->findByEMail($email);
			if($email_db->isLoaded())
				echo '<span style="color:#c0392b;">Já existe uma conta cadastrada com este e-mail.</span>';
			else
				echo '<span style="color:#1e7e34;">E-mail disponível!</span>';
		}
		else
			echo '<span style="color:#1e7e34;">E-mail válido!</span>';
	}
	else
		echo '<span style="color:#c0392b;">Formato de e-mail inválido.</span>';
}
else
	echo '<span style="color:#c0392b;">E-mail muito longo (máx. 255 caracteres).</span>';
exit;