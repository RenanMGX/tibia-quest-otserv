<?php
$host = getenv('MYSQL_HOST') ?: 'otserver-db';
$port = (int) (getenv('MYSQL_PORT') ?: 3306);
$database = getenv('MYSQL_DATABASE') ?: 'otserv';
$username = getenv('MYSQL_USER') ?: 'otserver';
$password = getenv('MYSQL_PASSWORD') ?: '';
$accountName = getenv('SAMPLE_ACCOUNT_NAME') ?: 'otserver_templates';
$accountPassword = getenv('SAMPLE_ACCOUNT_PASSWORD') ?: '';

$mysqli = @new mysqli($host, $username, $password, $database, $port);
if($mysqli->connect_errno)
	exit(1);

if($accountPassword !== '')
{
	$hash = sha1($accountPassword);
	$stmt = $mysqli->prepare(
		'INSERT INTO accounts (name, password, type, email, creation, page_access) ' .
		'VALUES (?, ?, 1, ?, 0, 0) ON DUPLICATE KEY UPDATE password = VALUES(password)'
	);
	$email = '';
	$stmt->bind_param('sss', $accountName, $hash, $email);
	$stmt->execute();
	$stmt->close();
}

$stmt = $mysqli->prepare('SELECT id FROM accounts WHERE name = ? LIMIT 1');
$stmt->bind_param('s', $accountName);
$stmt->execute();
$result = $stmt->get_result();
$account = $result->fetch_assoc();
$stmt->close();

if(!$account)
	exit(1);

$accountId = (int) $account['id'];
$names = array('Nadega Sample', 'Sorcerer Sample', 'Druid Sample', 'Paladin Sample', 'Knight Sample');
foreach($names as $name)
{
	$stmt = $mysqli->prepare('UPDATE players SET account_id = ?, hide_char = 1 WHERE name = ?');
	$stmt->bind_param('is', $accountId, $name);
	$stmt->execute();
	$stmt->close();
}
$mysqli->close();
