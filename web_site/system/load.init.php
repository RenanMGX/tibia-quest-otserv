<?php
if(!defined('INITIALIZED'))
	exit;

$time_start = microtime(true);
$sessionLifetime = 43200;
if(defined('PHP_SESSION_ACTIVE') && session_status() !== PHP_SESSION_ACTIVE)
{
	$secureCookie = !empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off';
	session_set_cookie_params($sessionLifetime, '/', '', $secureCookie, true);
}
session_start();

function autoLoadClass($className)
{
	if(!class_exists($className))
	{
		$classFile = './classes/' . strtolower($className) . '.php';

		if(!file_exists($classFile))
		{
			$exactClassFile = './classes/' . $className . '.php';
			if(file_exists($exactClassFile))
				$classFile = $exactClassFile;
			else
			{
				static $classFiles = null;
				if($classFiles === null)
				{
					$classFiles = array();
					foreach(scandir('./classes') as $fileName)
					{
						if(substr($fileName, -4) === '.php')
							$classFiles[strtolower(substr($fileName, 0, -4))] = $fileName;
					}
				}

				$classKey = strtolower($className);
				if(isset($classFiles[$classKey]))
					$classFile = './classes/' . $classFiles[$classKey];
			}
		}

		if(file_exists($classFile))
			include_once($classFile);
		else
			new Error_Critic('#E-7', 'Cannot load class <b>' . $className . '</b>, file <b>./classes/' . strtolower($className) . '.php</b> doesn\'t exist');
	}
}
spl_autoload_register('autoLoadClass');

//load acc. maker config to $config['site']
$config = array();
include('./config/config.php');
//load server config $config['server']
if(Website::getWebsiteConfig()->getValue('useServerConfigCache'))
{
	// use cache to make website load faster
	if(Website::fileExists('./config/server.config.php'))
	{
		$tmp_php_config = new ConfigPHP('./config/server.config.php');
		$config['server'] = $tmp_php_config->getConfig();
	}
	else
	{
		// if file isn't cached we should load .lua file and make .php cache
		$tmp_lua_config = new ConfigLUA(Website::getWebsiteConfig()->getValue('serverPath') . 'config.lua');
		$config['server'] = $tmp_lua_config->getConfig();
		$tmp_php_config = new ConfigPHP();
		$tmp_php_config->setConfig($tmp_lua_config->getConfig());
		$tmp_php_config->saveToFile('./config/server.config.php');
	}
}
else
{
	$tmp_lua_config = new ConfigLUA(Website::getWebsiteConfig()->getValue('serverPath') . 'config.lua');
	$config['server'] = $tmp_lua_config->getConfig();
}

// remove magic quotes, to make it compatible with some bad PHP configurations, 'stripslashes' in scripts is not needed anymore!
if(function_exists('get_magic_quotes_gpc') && get_magic_quotes_gpc())
{
    $process = array(&$_GET, &$_POST, &$_COOKIE, &$_REQUEST);
    while(list($key, $val) = each($process))
	{
        foreach ($val as $k => $v)
		{
            unset($process[$key][$k]);
            if(is_array($v))
			{
                $process[$key][stripslashes($k)] = $v;
                $process[] = &$process[$key][stripslashes($k)];
            }
			else
                $process[$key][stripslashes($k)] = stripslashes($v);
        }
    }
    unset($process);
}

if(!function_exists('ot_item_img_url'))
{
	function ot_item_img_url($itemId, $base = './images/items/', $ext = '.gif')
	{
		$id = (int)$itemId;
		$baseStr = ($base !== null && $base !== '') ? (string)$base : './images/items/';
		$extStr = ($ext !== null && $ext !== '') ? (string)$ext : '.gif';
		$fsPath = __DIR__ . '/../images/items/' . $id . $extStr;
		$ver = @is_file($fsPath) ? (int)@filemtime($fsPath) : 0;
		$url = $baseStr . $id . $extStr;
		return $ver > 0 ? ($url . '?v=' . $ver) : $url;
	}
}

if(!function_exists('ot_asset_url'))
{
	function ot_asset_url($relPath)
	{
		$path = (string)$relPath;
		$clean = ltrim($path, './');
		$fsPath = __DIR__ . '/../' . $clean;
		$ver = @is_file($fsPath) ? (int)@filemtime($fsPath) : 0;
		return $ver > 0 ? ($path . '?v=' . $ver) : $path;
	}
}