<?php
if(!defined('INITIALIZED'))
	exit;

echo '<?xml version="1.0" encoding="utf-8" standalone="yes"?>';
$name = trim($_REQUEST['name']);
$name_to_check = strtolower($name);
if(empty($name))
{
	echo '<font color="red">Please enter new character name.</font>';
	exit;
}

$first_words_blocked = array('gm ', 'cm ', 'god ', 'admin ', 'administrator ', 'administrador ', 'gamemaster ', 'game master ', 'game-master ', 'tutor ', "'", '-');
$names_blocked = array('gm', 'cm', 'god', 'admin', 'administrator', 'administrador', 'gamemaster', 'tutor');
$words_blocked = array(
	'gamemaster', 'game master', 'game-master', "game'master", 'administrator', 'administrador',
	'  ', '--', "''", "' ", " '", '- ', ' -', "-'", "'-", 'fuck', 'sux', 'suck', 'noob', 'tutor',
	'admin', 'god', 'porra', 'caralho', 'caralh', 'foda', 'fdp', 'puta', 'putinha', 'vadia',
	'buceta', 'bosta', 'merda', 'viado', 'viad', 'otario', 'otaria', 'retardado', 'retardada',
	'arrombado', 'arrombada', 'desgraca', 'desgraça', 'filho da puta', 'filha da puta', 'cu',
	'corno', 'corna', 'babaca', 'idiota', 'imbecil', 'pau'
);

$temp = strspn("$name", "qwertyuiopasdfghjklzxcvbnmQWERTYUIOPASDFGHJKLZXCVBNM0123456789- _.'");
if($temp != strlen($name))
{
	echo '<font color="red">Name contains illegal characters. Use letters, numbers, spaces, hyphens, underscores, dots or apostrophes.</font>';
	exit;
}
if(strlen($name) > 15)
{
	echo '<font color="red">Too long name. Max. length <b>15</b> letters.</font>';
	exit;
}
if(strlen($name) < 6)
{
	echo '<font color="red">Too short name. minimum length <b>6</b> letters.</font>';
	exit;
}
foreach($names_blocked as $word)
	if($word == $name_to_check)
	{
		echo '<font color="red">Blocked name.</font>';
		exit;
	}
foreach($first_words_blocked as $word)
	if($word == substr($name_to_check, 0, strlen($word)))
	{
		echo '<font color="red">Name starts with a blocked word.</font>';
		exit;
	}
if(substr($name_to_check, -1) == "'" || substr($name_to_check, -1) == "-")
{
	echo '<font color="red">Last letter can\'t be <b>\'</b> or <b>-</b></font>';
	exit;
}
foreach($words_blocked as $word)
	if(strpos($name_to_check, $word) !== false)
	{
		echo '<font color="red">Name contains blocked words.</font>';
		exit;
	}
for($i = 0; $i < strlen($name_to_check); $i++)
	if($name_to_check[$i] == $name_to_check[($i+1)] && $name_to_check[$i] == $name_to_check[($i+2)])
	{
		echo '<font color="red">Name can\'t contain 3 same letters one by one.</font>';
		exit;
	}
if(substr($name_to_check, 1, 1) == ' ')
{
	echo '<font color="red">Use normal name format.</font>';
	exit;
}
if(substr($name_to_check, -2, 1) == " ")
{
	echo '<font color="red">Use normal name format.</font>';
	exit;
}
$name_db = new Player();
$name_db->find($name);
if($name_db->isLoaded())
	echo '<font color="red"><b>Player with this name already exist.</b></font>';
else
	echo '<font color="green">Good. Your name will be:<br />"<b>'.htmlspecialchars($name).'</b>"</font>';
exit;
