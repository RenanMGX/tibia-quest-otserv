<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/headline-serverinfo.gif" alt="Contentbox headline"><?php
if(!defined('INITIALIZED'))
	exit;

	function serverInfoEnvInt($name, $default) {
		$value = getenv($name);
		return ($value !== false && $value !== '' && is_numeric($value)) ? (int) $value : $default;
	}

	function serverInfoDuration($milliseconds) {
		$milliseconds = (int) $milliseconds;
		if($milliseconds <= 0)
			return '0 Segundos';
		if($milliseconds % 3600000 === 0)
			return ($milliseconds / 3600000).' Horas';
		if($milliseconds !== 60000 && $milliseconds % 60000 === 0)
			return ($milliseconds / 60000).' Minutos';
		return (int) ceil($milliseconds / 1000).' Segundos';
	}

	$rateExp = (isset($config['server']['rateExp']) ? (float) $config['server']['rateExp'] : serverInfoEnvInt('GAME_RATE_EXP', 100));
	$rateSkill = (isset($config['server']['rateSkill']) ? (float) $config['server']['rateSkill'] : serverInfoEnvInt('GAME_RATE_SKILL', 5));
	$rateLoot = (isset($config['server']['rateLoot']) ? (float) $config['server']['rateLoot'] : serverInfoEnvInt('GAME_RATE_LOOT', 2));
	$rateMagic = (isset($config['server']['rateMagic']) ? (float) $config['server']['rateMagic'] : serverInfoEnvInt('GAME_RATE_MAGIC', 4));
	$whiteSkullTime = (int) (isset($config['server']['whiteSkullTime']) ? $config['server']['whiteSkullTime'] : serverInfoEnvInt('GAME_WHITE_SKULL_TIME', 420000));
	$timeToDecreaseFrags = (int) (isset($config['server']['timeToDecreaseFrags']) ? $config['server']['timeToDecreaseFrags'] : serverInfoEnvInt('GAME_TIME_TO_DECREASE_FRAGS', 14400000));
	$killsToRedSkull = (int) (isset($config['server']['killsToRedSkull']) ? $config['server']['killsToRedSkull'] : serverInfoEnvInt('GAME_KILLS_TO_RED_SKULL', 5));
	$killsToBlackSkull = (int) (isset($config['server']['killsToBlackSkull']) ? $config['server']['killsToBlackSkull'] : serverInfoEnvInt('GAME_KILLS_TO_BLACK_SKULL', 10));
	$pzLocked = (int) (isset($config['server']['pzLocked']) ? $config['server']['pzLocked'] : serverInfoEnvInt('GAME_PZ_LOCKED', 60000));
	$kickIdle = (int) (isset($config['server']['kickIdlePlayerAfterMinutes']) ? $config['server']['kickIdlePlayerAfterMinutes'] : serverInfoEnvInt('GAME_KICK_IDLE_PLAYER_AFTER_MINUTES', 15));
	$freePremium = isset($config['server']['freePremium']) ? (bool) $config['server']['freePremium'] : filter_var(getenv('GAME_FREE_PREMIUM'), FILTER_VALIDATE_BOOLEAN);
	$freeBlessLevel = isset($config['server']['freeBlessMaxLevel']) ? (int) $config['server']['freeBlessMaxLevel'] : serverInfoEnvInt('GAME_FREE_BLESS_LEVEL', 120);
	$levelToBuyHouse = isset($config['server']['buyHouseLevel']) ? (int) $config['server']['buyHouseLevel'] : serverInfoEnvInt('GAME_LEVEL_TO_BUY_HOUSE', 150);
	$levelToCreateGuild = isset($config['site']['guild_need_level']) ? (int) $config['site']['guild_need_level'] : serverInfoEnvInt('GAME_LEVEL_TO_CREATE_GUILD', 1);

	$experienceStages = array(
		'1-8' => (isset($config['server']['rateRookExp']) ? (float) $config['server']['rateRookExp'] : serverInfoEnvInt('GAME_RATE_ROOK_EXP', 50)),
		'9-20' => serverInfoEnvInt('GAME_EXP_STAGE_9_20', 100),
		'21-50' => serverInfoEnvInt('GAME_EXP_STAGE_21_50', 80),
		'51-100' => serverInfoEnvInt('GAME_EXP_STAGE_51_100', 60),
		'101-180' => serverInfoEnvInt('GAME_EXP_STAGE_101_180', 40),
		'181-250' => serverInfoEnvInt('GAME_EXP_STAGE_181_250', 20),
		'251-350' => serverInfoEnvInt('GAME_EXP_STAGE_251_350', 10),
		'351+' => serverInfoEnvInt('GAME_EXP_STAGE_351_PLUS', 5)
	);
	$experienceStageText = '';
	foreach($experienceStages as $range => $multiplier)
		$experienceStageText .= '<span>Lv. '.$range.': '.$multiplier.'x</span><br>';
	$main_content .= '<br><center>
		<table border="0" cellpadding="4" cellspacing="1" width="95%">
			<tr bgcolor="'.$config['site']['vdarkborder'].'">
				<td colspan="2"><font class="white"><b>Status</b></font></td>
			</tr>
			<tr bgcolor="'.$config['site']['vdarkborder'].'">
				<td width="50%"><font class="white"><b>Name</b></font></td><td><font class="white"><b>Value</b></font></td>
			</tr>
			<tr bgcolor="'.$config['site']['darkborder'].'">
				<td>Server Status:</td><td>'.($config['status']['serverStatus_online'] == 1 ? '<font class="green">ONLINE</font>' : '<font class="red">OFFLINE</font>').'</td>
			</tr>
		</table>
		<br>';
	$main_content .= '<table border="0" cellpadding="4" cellspacing="1" width="95%">
			<tr bgcolor="'.$config['site']['vdarkborder'].'">
				<td colspan="2"><font class="white"><b>Rates</b></font></td>
			</tr>
			<tr bgcolor="'.$config['site']['vdarkborder'].'">
				<td><font class="white"><b>Name</b></font></td><td><font class="white"><b>Value</b></font></td>
			</tr>
			<tr bgcolor="'.$config['site']['darkborder'].'">
				<td width="50%">Experience</td><td>'.$experienceStageText.'</td>
			</tr>
			<tr bgcolor="'.$config['site']['lightborder'].'">
				<td>Skill</td><td>'.rtrim(rtrim((string) $rateSkill, '0'), '.').'x</td>
			</tr>
			<tr bgcolor="'.$config['site']['darkborder'].'">
				<td>Magic</td><td>'.rtrim(rtrim((string) $rateMagic, '0'), '.').'x</td>
			</tr>
			<tr bgcolor="'.$config['site']['lightborder'].'">
				<td>Loot</td><td>'.rtrim(rtrim((string) $rateLoot, '0'), '.').'x</td>
			</tr>
		</table><br>';

	$main_content .= '<table border="0" cellpadding="4" cellspacing="1" width="95%">
		<tr bgcolor="'.$config['site']['vdarkborder'].'">
			<td colspan="2"><font class="white"><b>Info Server</b></font></td>
		</tr>
		<tr bgcolor="'.$config['site']['vdarkborder'].'">
			<td width="50%"><font class="white"><b>Name</b></font></td><td><font class="white"><b>Value</b></font></td>
		</tr>
		<tr bgcolor="'.$config['site']['darkborder'].'">
			<td>Public Host</td><td>'.htmlspecialchars($config['server']['publicHost']).'</td>
		</tr>
		<tr bgcolor="'.$config['site']['lightborder'].'">
			<td>Client Version</td><td>'.htmlspecialchars($config['server']['clientVersionStr'] ?? '14.12').'</td>
		</tr>
		<tr bgcolor="'.$config['site']['darkborder'].'">
			<td>World Type</td><td>'.htmlspecialchars($config['server']['worldType']).'</td>
		</tr>
		<tr bgcolor="'.$config['site']['lightborder'].'">
			<td>Login / Game Ports</td><td>'.$config['server']['loginProtocolPort'].' / '.$config['server']['gameProtocolPort'].'</td>
		</tr>
		<tr bgcolor="'.$config['site']['darkborder'].'">
			<td>Status / Cast Ports</td><td>'.$config['server']['statusProtocolPort'].' / '.$config['server']['liveCastPort'].'</td>
		</tr>
		<tr bgcolor="'.$config['site']['lightborder'].'">
			<td>Server motd</td><td>'.$config['server']['motd'].'</td>
		</tr>
	</table><br>';
	$main_content .= '<table border="0" cellpadding="4" cellspacing="1" width="95%">
		<tr bgcolor="'.$config['site']['vdarkborder'].'">
			<td colspan="2"><font class="white"><b>Frags</b></font></td>
		</tr>
		<tr bgcolor="'.$config['site']['vdarkborder'].'">
			<td width="50%"><font class="white"><b>Name</b></font></td><td><font class="white"><b>Value</b></font></td>
		</tr>
		<tr bgcolor="'.$config['site']['darkborder'].'">
			<td>White Skull Time</td><td>'.serverInfoDuration($whiteSkullTime).'</td>
		</tr>
		<tr bgcolor="'.$config['site']['lightborder'].'">
			<td>Frags Time</td><td>'.serverInfoDuration($timeToDecreaseFrags).'</td>
		</tr>
		<tr bgcolor="'.$config['site']['darkborder'].'">
			<td>Frags to Red Skull</td><td>'.$killsToRedSkull.' Frags</td>
		</tr>
		<tr bgcolor="'.$config['site']['lightborder'].'">
			<td>Frags to Black Skull</td><td>'.$killsToBlackSkull.' Frags</td>
		</tr>
	</table><br>';
	$main_content .= '<table border="0" cellpadding="4" cellspacing="1" width="95%">
		<tr bgcolor="'.$config['site']['vdarkborder'].'">
			<td colspan="2"><font class="white"><b>Onther information</b></font></td>
		</tr>
		<tr bgcolor="'.$config['site']['vdarkborder'].'">
			<td width="50%"><font class="white"><b>Name</b></font></td><td><font class="white"><b>Value</b></font></td>
		</tr>
		<tr bgcolor="'.$config['site']['darkborder'].'">
			<td>Premium</td><td>'.($freePremium ? 'Free' : 'Premium Required').'</td>
		</tr>
		<tr bgcolor="'.$config['site']['lightborder'].'">
			<td>Bank System</td><td>Ativo</td>
		</tr>
		<tr bgcolor="'.$config['site']['darkborder'].'">
			<td>Guild halls</td><td>Inativo</td>
		</tr>
		<tr bgcolor="'.$config['site']['lightborder'].'">
			<td>Kick Time</td><td>'.$kickIdle.' Minutos</td>
		</tr>
		<tr bgcolor="'.$config['site']['darkborder'].'">
			<td>PZ Lock</td><td>'.serverInfoDuration($pzLocked).'</td>
		</tr>
		<tr bgcolor="'.$config['site']['lightborder'].'">
			<td>Free Bless Level</td><td>'.$freeBlessLevel.'</td>
		</tr>
		<tr bgcolor="'.$config['site']['darkborder'].'">
			<td>Level to buy house</td><td>'.$levelToBuyHouse.'</td>
		</tr>
		<tr bgcolor="'.$config['site']['lightborder'].'">
			<td>Level to create guild</td><td>'.$levelToCreateGuild.'</td>
		</tr>
		<!--
		<tr bgcolor="'.$config['site']['darkborder'].'">
			<td></td><td></td>
		</tr>
		<tr bgcolor="'.$config['site']['lightborder'].'">
			<td></td><td></td>
		</tr>
		-->
	</table><br>';
	$main_content .= '</center>';