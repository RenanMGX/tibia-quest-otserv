<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/headline-characters.gif" alt="Contentbox headline">
<?php
if(!defined('INITIALIZED'))
	exit;

require_once __DIR__ . '/../system/outfit_helper.php';
require_once __DIR__ . '/../system/achievements_helper.php';
require_once __DIR__ . '/../system/hidden_affinities_helper.php';

$name = '';
if(isset($_REQUEST['name']))
	$name = (string) $_REQUEST['name'];

$sample_account_name = getenv('SAMPLE_ACCOUNT_NAME');
if($sample_account_name === false || $sample_account_name === '')
	$sample_account_name = 'otserver_templates';

$can_view_sample = false;
if($logged)
{
	$viewer = $SQL->query('SELECT type, page_access FROM accounts WHERE id=' . (int)$account_logged->getId() . ' LIMIT 1')->fetch();
	if($viewer && ((int)$viewer['type'] >= 4 || (int)$viewer['page_access'] >= 100))
		$can_view_sample = true;
}

if(stripos($name, 'Sample') !== false && !$can_view_sample)
{
	$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%"><tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white"><b>Personagem indisponível</b></td></tr><tr bgcolor="' . $config['site']['lightborder'] . '"><td>Este personagem não está disponível para consulta pública.</td></tr></table>';
	$stop_character_search = true;
}

if(!empty($name) && empty($stop_character_search))
{
	$player = new Player();
	$player->find($name);
	if($player->isLoaded())
	{
		$account = $player->getAccount();
		if(strcasecmp((string)$account->getName(), $sample_account_name) === 0 && !$can_view_sample)
		{
			$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%"><tr bgcolor="' . $config['site']['vdarkborder'] . '"><td class="white"><b>Personagem indisponível</b></td></tr><tr bgcolor="' . $config['site']['lightborder'] . '"><td>Este personagem não está disponível para consulta pública.</td></tr></table>';
		}
		else
		{
		$number_of_rows = 0;
		$skull = '';
		if ($player->getSkull() == 4)
			$skull = "<img style='border: 0;' src='./images/skulls/redskull.gif'/>";
		else if ($player->getSkull() == 5)
			$skull = "<img style='border: 0;' src='./images/skulls/blackskull.gif'/>";
		$main_content .= '<table border="0" cellspacing="1" cellpadding="4" width="100%"><tr bgcolor="'.$config['site']['vdarkborder'].'"><td colspan="2" style="font-weight:bold;color:white">Character Information</td></tr>';
		$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
		$main_content .= '<tr bgcolor="' . $bgcolor . '"><td width="20%">Name:</td><td>' . htmlspecialchars($player->getName()) . ' ' . $skull . '';
		if($player->isBanned() || $account->isBanned())
			$main_content .= '<span style="color:red">[BANNED]</span>';
		if($player->isNamelocked())
			$main_content .= '<span style="color:red">[NAMELOCKED]</span>';
		$main_content .= '<br /></td></tr>';

		$isTheOthers = ((int)$player->getVocation() === 24);
		$hideTheOthersInternal = ($isTheOthers && !$can_view_sample);
		if(in_array($player->getGroup(), $config['site']['groups_support']))
		{
			$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
			$main_content .= '<tr bgcolor="' . $bgcolor . '"><td>Group:</td><td>' . htmlspecialchars(Website::getGroupName($player->getGroup())) . '</td></tr>';
		}
		$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
		$main_content .= '<tr bgcolor="' . $bgcolor . '"><td>Sex:</td><td>' . htmlspecialchars((($player->getSex() == 0) ? 'female' : 'male')) . '</td></tr>';
		$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
		$main_content .= '<tr bgcolor="' . $bgcolor . '"><td>Profession:</td><td>' . htmlspecialchars($isTheOthers ? 'The Others' : Website::getVocationName($player->getVocation())) . '</td></tr>';
		if(!$hideTheOthersInternal)
		{
			$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
			$main_content .= '<tr bgcolor="' . $bgcolor . '"><td>Level:</td><td>' . htmlspecialchars($player->getLevel()) . '</td></tr>';
		}
		$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
		$main_content .= '<tr bgcolor="' . $bgcolor . '"><td>Residence:</td><td>' . htmlspecialchars($towns_list[$player->getTownID()]) . '</td></tr>';
		$rank_of_player = $player->getRank();
		if(!empty($rank_of_player))
		{
			$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
			$main_content .= '<tr bgcolor="' . $bgcolor . '"><td>Guild Membership:</td><td>' . htmlspecialchars($rank_of_player->getName()) . ' of the <a href="?subtopic=guilds&action=show&guild='. $rank_of_player->getGuild()->getID() .'">' . htmlspecialchars($rank_of_player->getGuild()->getName()) . '</a></td></tr>';
		}
		$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);

		$main_content .= '<tr bgcolor="' . $bgcolor . '"><td>Last login:</td><td>' . (($player->getLastLogin() > 0) ? date("j F Y, g:i a", $player->getLastLogin()) : 'Never logged in.') . '</td></tr>';

		$comment = $player->getComment();
		$newlines = array("\r\n", "\n", "\r");
		$comment_with_lines = str_replace($newlines, '<br />', $comment, $count);
		if($count < 50)
			$comment = $comment_with_lines;
		if(!empty($comment))
		{
			$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
			$main_content .= '<tr bgcolor="' . $bgcolor . '"><td>Comment:</td><td>' . $comment . '</td></tr>';
		}
		$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
		$main_content .= '<tr bgcolor="' . $bgcolor . '"><TD>Account&#160;Status:</TD><TD>';
		$main_content .= ($account->isPremium() > 0) ? 'Premium Account' : 'Premium Account';
		$main_content .= '</TABLE>';
		$main_content .= '</br>';

		$outfitsMap = loadServerOutfitsMap();
		$lookType = (int)$player->getLookType();
		$lookAddons = (int)$player->getLookAddons();
		$lookHead = (int)$player->getLookHead();
		$lookBody = (int)$player->getLookBody();
		$lookLegs = (int)$player->getLookLegs();
		$lookFeet = (int)$player->getLookFeet();
		$equippedMount = getPlayerEquippedMount($SQL, (int)$player->getID());
		$mountClientId = (int)$equippedMount['clientid'];
		$outfitName = isset($outfitsMap[$lookType]) ? $outfitsMap[$lookType] : ('Outfit #' . $lookType);
		$addonsLabel = getOutfitAddonsLabel($lookAddons);
		$mountLabel = ($equippedMount['id'] > 0) ? $equippedMount['name'] : 'None';
		$charOutfitUrl = buildOutfitImageUrl($lookType, $lookAddons, $lookHead, $lookBody, $lookLegs, $lookFeet, 0, 3, true);
		$charMountUrl = ($mountClientId > 0) ? buildOutfitImageUrl($mountClientId, 0, 0, 0, 0, 0, 0, 3, true) : '';
		$charOutfitBase = getOutfitBaseUrl(true);

		$main_content .= '
		<style>
			.char-appearance-grid { display:flex; flex-wrap:wrap; gap:12px; padding:10px; background:'.$config['site']['lightborder'].'; }
			.char-appearance-card { flex:1 1 240px; display:flex; align-items:center; gap:14px; background:linear-gradient(135deg,#f9f1d8 0%,#edd6ad 100%); border:1px solid #8a7352; border-radius:6px; padding:10px 12px; box-shadow:inset 0 0 0 1px rgba(255,250,232,.75); }
			.char-outfit-stage { position:relative; width:90px; height:96px; flex:0 0 90px; display:block; overflow:hidden; border:2px solid #8a7458; border-radius:8px 8px 5px 5px; background:radial-gradient(circle at 50% 74%,#fffbea 0,#ead3a5 58%,#c7a66d 100%); box-shadow:inset 0 0 0 3px #f8ecc9,0 2px 5px rgba(72,51,31,.22); }
			.char-outfit-stage:before { content:""; position:absolute; left:11px; right:11px; bottom:-7px; height:18px; border:1px solid rgba(91,69,45,.25); border-radius:50%; background:rgba(103,79,48,.14); }
			.char-outfit-stage img { position:absolute; z-index:1; left:50%; bottom:10px; width:76px; height:76px; max-width:none; max-height:none; image-rendering:auto; transform:translateX(-72%); filter:drop-shadow(0 2px 3px rgba(60,40,20,.28)); pointer-events:none; }
			.char-stage-empty { position:absolute; inset:0; display:flex; align-items:center; justify-content:center; text-align:center; font-size:11px; color:#7a654a; padding:6px; font-weight:bold; }
			.char-appearance-info { flex:1 1 130px; line-height:1.55; font-size:12px; }
			.char-appearance-title { font-size:12px; font-weight:bold; color:#5A2800; text-transform:uppercase; letter-spacing:0.4px; margin-bottom:4px; border-bottom:1px solid rgba(104,82,57,.22); padding-bottom:2px; }
			.char-appearance-controls { margin-top:7px; display:flex; flex-wrap:wrap; gap:5px; align-items:center; }
			.char-ctrl-btn { padding:3px 7px; background:'.$config['site']['vdarkborder'].'; color:#fff; border:1px solid #3a230a; border-radius:2px; font-size:11px; font-weight:bold; cursor:pointer; }
			.char-ctrl-btn:hover { opacity:0.88; }
		</style>
		<table border="0" cellspacing="1" cellpadding="4" width="100%">
			<tr bgcolor="'.$config['site']['vdarkborder'].'"><td style="font-weight:bold;color:white">Character Appearance</td></tr>
			<tr><td style="padding:0;">
				<div class="char-appearance-grid">
					<div class="char-appearance-card">
						<div class="char-outfit-stage">
							<img id="charOutfitImg" src="'.htmlspecialchars($charOutfitUrl).'" alt="Outfit de '.htmlspecialchars($player->getName()).'" />
						</div>
						<div class="char-appearance-info">
							<div class="char-appearance-title">Outfit</div>
							<div><b>Name:</b> '.htmlspecialchars($outfitName).'</div>
							<div><b>Addons:</b> '.htmlspecialchars($addonsLabel).'</div>
							<div class="char-appearance-controls">
								<button type="button" class="char-ctrl-btn" id="charOutfitPrev">&laquo; Turn</button>
								<button type="button" class="char-ctrl-btn" id="charOutfitNext">Turn &raquo;</button>
							</div>
						</div>
					</div>
					<div class="char-appearance-card">
						<div class="char-outfit-stage">'.
							($charMountUrl !== ''
								? '<img id="charMountImg" src="'.htmlspecialchars($charMountUrl).'" alt="Mount de '.htmlspecialchars($player->getName()).'" />'
								: '<div class="char-stage-empty">No Mount</div>').'
						</div>
						<div class="char-appearance-info">
							<div class="char-appearance-title">Mount</div>
							<div><b>Equipped:</b> '.htmlspecialchars($mountLabel).'</div>'.
							($charMountUrl !== ''
								? '<div class="char-appearance-controls">
									<button type="button" class="char-ctrl-btn" id="charMountPrev">&laquo; Turn</button>
									<button type="button" class="char-ctrl-btn" id="charMountNext">Turn &raquo;</button>
								   </div>'
								: '<div style="font-size:11px;color:#7a654a;margin-top:2px;">This character has no mount equipped.</div>').'
						</div>
					</div>
				</div>
			</td></tr>
		</table>
		<br />
		<script type="text/javascript">
		(function() {
			var base = '.json_encode($charOutfitBase).';
			var dirs = [3, 2, 1, 4];

			var outfitImg = document.getElementById("charOutfitImg");
			if (outfitImg) {
				var oDirIdx = 0;
				function updateOutfit() {
					outfitImg.src = base + "?id='.$lookType.'&addons='.$lookAddons.'&head='.$lookHead.'&body='.$lookBody.'&legs='.$lookLegs.'&feet='.$lookFeet.'&mount=0&direction=" + dirs[oDirIdx];
				}
				var oPrev = document.getElementById("charOutfitPrev");
				var oNext = document.getElementById("charOutfitNext");
				if (oPrev) oPrev.addEventListener("click", function() { oDirIdx = (oDirIdx + 3) % 4; updateOutfit(); });
				if (oNext) oNext.addEventListener("click", function() { oDirIdx = (oDirIdx + 1) % 4; updateOutfit(); });
			}

			var mountImg = document.getElementById("charMountImg");
			if (mountImg && '.$mountClientId.' > 0) {
				var mDirIdx = 0;
				function updateMount() {
					mountImg.src = base + "?id='.$mountClientId.'&addons=0&head=0&body=0&legs=0&feet=0&mount=0&direction=" + dirs[mDirIdx];
				}
				var mPrev = document.getElementById("charMountPrev");
				var mNext = document.getElementById("charMountNext");
				if (mPrev) mPrev.addEventListener("click", function() { mDirIdx = (mDirIdx + 3) % 4; updateMount(); });
				if (mNext) mNext.addEventListener("click", function() { mDirIdx = (mDirIdx + 1) % 4; updateMount(); });
			}
		})();
		</script>';

	$main_content .= '
		<style>
			.char-hp-slot {
				position: relative;
				display: flex;
				align-items: center;
				justify-content: center;
				width: 45px;
				height: 45px;
				box-sizing: border-box;
				border-radius: 3px;
			}
			.char-hp-slot img { display: block; position: relative; z-index: 1; }
			.char-hp-slot.is-t1 {
				border: 2px solid #22c55e;
				background: radial-gradient(circle, rgba(34,197,94,0.16) 0%, rgba(20,83,45,0.06) 72%, transparent 100%);
				animation: charHpPulseT1 2.8s ease-in-out infinite;
			}
			.char-hp-slot.is-t2 {
				border: 2px solid #a855f7;
				background: radial-gradient(circle, rgba(168,85,247,0.18) 0%, rgba(76,29,149,0.07) 72%, transparent 100%);
				animation: charHpPulseT2 2.8s ease-in-out infinite;
			}
			.char-hp-slot.is-t3 {
				border: 2px solid #f59e0b;
				background: radial-gradient(circle, rgba(255,159,28,0.22) 0%, rgba(154,52,18,0.08) 72%, transparent 100%);
				animation: charHpPulseT3 2.8s ease-in-out infinite;
			}
			@keyframes charHpPulseT1 {
				0%, 100% { border-color: #16a34a; box-shadow: inset 0 0 4px rgba(34,197,94,0.35), 0 0 3px rgba(34,197,94,0.28); }
				50% { border-color: #4ade80; box-shadow: inset 0 0 8px rgba(74,222,128,0.65), 0 0 9px rgba(34,197,94,0.72); }
			}
			@keyframes charHpPulseT2 {
				0%, 100% { border-color: #9333ea; box-shadow: inset 0 0 4px rgba(168,85,247,0.38), 0 0 3px rgba(168,85,247,0.30); }
				50% { border-color: #c084fc; box-shadow: inset 0 0 8px rgba(192,132,252,0.70), 0 0 10px rgba(168,85,247,0.78); }
			}
			@keyframes charHpPulseT3 {
				0%, 100% { border-color: #ea580c; box-shadow: inset 0 0 5px rgba(245,158,11,0.45), 0 0 4px rgba(245,158,11,0.35); }
				50% { border-color: #ffb703; box-shadow: inset 0 0 9px rgba(255,183,3,0.78), 0 0 11px rgba(255,159,28,0.85); }
			}
		</style>
		<table width=100%><tr>';
		$itemsList = $player->getItems();
		$charVocId = (int)$player->getVocation();
		$charGroupId = (int)$player->getGroup();
		$charLevel = (int)$player->getLevel();
		$charT2Storage = $player->getStorage(650040);
		$charT3Storage = $player->getStorage(650051);
		$main_content .= '<td align=center><table with=100% style="border: solid 1px #888888;" CELLSPACING="1"><TR>';		
		$list = array('2','1','3','6','4','5','9','7','10','8');
		foreach ($list as $number_of_items_showed => $slot)
		{
			if($slot == '8') // add Soul before show 'feet'
			{
				$main_content .= '<td style="background-color: '.$config['site']['darkborder'].'; text-align: center;">'.($hideTheOthersInternal ? '&nbsp;' : ('Soul:<br/>'. $player->getSoul())).'</td>';
			}
			if($itemsList->getSlot($slot) === false) // item does not exist in database
			{
				$slotSrc = function_exists('ot_item_img_url') ? ot_item_img_url($slot, $config['site']['item_images_url'], $config['site']['item_images_extension']) : ($config['site']['item_images_url'] . $slot . $config['site']['item_images_extension']);
				$main_content .= '<TD style="background-color: '.$config['site']['darkborder'].';"><img src="' . htmlspecialchars($slotSrc, ENT_QUOTES, 'UTF-8') . '" width="45"/></TD>';
			}
			else
			{
				$slotItemId = (int)$itemsList->getSlot($slot)->getID();
				$activeTier = ha_resolve_active_item_tier($slotItemId, $charVocId, $charGroupId, $charLevel, $charT2Storage, $charT3Storage);
				$itemSrc = function_exists('ot_item_img_url') ? ot_item_img_url($slotItemId, $config['site']['item_images_url'], $config['site']['item_images_extension']) : ($config['site']['item_images_url'] . $slotItemId . $config['site']['item_images_extension']);
				$itemImgHtml = '<img src="' . htmlspecialchars($itemSrc, ENT_QUOTES, 'UTF-8') . '" width="45"/>';
				if($activeTier >= 1 && $activeTier <= 3)
					$itemImgHtml = '<div class="char-hp-slot is-t' . $activeTier . '">' . $itemImgHtml . '</div>';
				$main_content .= '<TD style="background-color: '.$config['site']['darkborder'].';">' . $itemImgHtml . '</TD>';
			}
			if($number_of_items_showed % 3 == 2)
			{
				$main_content .= '</tr><tr>';
			}
			if($slot == '8') // add Capacity after show 'feet'
			{
				$main_content .= '<td style="background-color: '.$config['site']['darkborder'].'; text-align: center;">'.($hideTheOthersInternal ? '&nbsp;' : ('Cap:<br/>'. $player->getCap())).'</td>';
			}
		}
		$main_content .= '</tr></TABLE></td>';

		if($hideTheOthersInternal)
		{
			$main_content .= '<td align="center" valign="middle"><table CELLSPACING="1" CELLPADDING="4" width="100%"><tr><td BGCOLOR="'.$config['site']['darkborder'].'" align="center" style="padding:18px;color:#5A2800;"><b>The Others</b><br/><span style="font-size:11px;color:#6d583c;">Atributos internos, nível e habilidades estão ocultos. Apenas a aparência e os equipamentos visíveis podem ser observados.</span></td></tr></table></td></tr></TABLE></td>';
		}
		else
		{
			$hpPercent = max(0, min(100, $player->getHealth() / max(1, $player->getHealthMax()) * 100));
			$manaPercent = max(0, min(100, $player->getMana() / max(1, $player->getManaMax()) * 100));
			$main_content .= '<td align=center ><table width=100%><tr><td align=center><table CELLSPACING="1" CELLPADDING="4" width="100%"><tr><td BGCOLOR="'.$config['site']['lightborder'].'" align="left" width="20%"><b>Player Health:</b></td>
			<td BGCOLOR="'.$config['site']['lightborder'].'" align="left">'.$player->getHealth().'/'.$player->getHealthMax().'<div style="width: 100%; height: 3px; border: 1px solid #000;"><div style="background: red; width: ' . $hpPercent . '%; height: 3px;"></td></tr>
			<tr><td BGCOLOR="'.$config['site']['darkborder'].'" align="left"><b>Player Mana:</b></td><td BGCOLOR="'.$config['site']['darkborder'].'" align="left">' . $player->getMana() . '/' . $player->getManaMax() . '<div style="width: 100%; height: 3px; border: 1px solid #000;"><div style="background: blue; width: '.$manaPercent.'%; height: 3px;"></td></tr></table><tr>';

			$expCurrent = Functions::getExpForLevel($player->getLevel());
			$expNext = Functions::getExpForLevel($player->getLevel() + 1);
			$expLeft = bcsub($expNext, $player->getExperience(), 0);


			$expLeftPercent = max(0, min(100, ($player->getExperience() - $expCurrent) / ($expNext - $expCurrent) * 100));
			$main_content .= '<tr><table CELLSPACING="1" CELLPADDING="4"><tr><td BGCOLOR="'.$config['site']['lightborder'].'" align="left" width="20%"><b>Player Level:</b></td><td BGCOLOR="'.$config['site']['lightborder'].'" align="left">'.$player->getLevel().'</td></tr>
			<tr><td BGCOLOR="'.$config['site']['darkborder'].'" align="left"><b>Player Experience:</b></td><td BGCOLOR="'.$config['site']['darkborder'].'" align="left">' . $player->getExperience() . ' EXP.</td></tr>
			<tr><td BGCOLOR="' . $config['site']['lightborder'].'" align="left"><b>To Next Level:</b></td><td BGCOLOR="'.$config['site']['lightborder'].'" align="left">You need <b>' . $expLeft . ' EXP</b> to Level <b>' . ($player->getLevel() + 1) . '</b>.<div title="' . (100 - $expLeftPercent)  . '% left" style="width: 100%; height: 3px; border: 1px solid #000;"><div style="background: red; width: '.$expLeftPercent.'%; height: 3px;"></td></tr></table></td></tr></table></tr></TABLE></td>';
		}

		if($config['site']['show_skills_info'] && !$hideTheOthersInternal)
		{
			$main_content .= '<center><strong>Skills</strong><table cellspacing="0" cellpadding="0" border="1" width="200">
				
				<tbody>
					<tr>
						<td style="text-align: center;"><a href="?subtopic=highscores&list=experience"><img src="images/skills/level.gif" alt="" style="border-style: none"/></td>
						<td style="text-align: center;"><a href="?subtopic=highscores&list=magic"><img src="images/skills/ml.gif" alt="" style="border-style: none"/></td>
						<td style="text-align: center;"><a href="?subtopic=highscores&list=fist"><img src="images/skills/fist.gif" alt="" style="border-style: none"/></td>
						<td style="text-align: center;"><a href="?subtopic=highscores&list=club"><img src="images/skills/club.gif" alt="" style="border-style: none"/></td>
						<td style="text-align: center;"><a href="?subtopic=highscores&list=sword"><img src="images/skills/sword.gif" alt="" style="border-style: none"/></td>
						<td style="text-align: center;"><a href="?subtopic=highscores&list=axe"><img src="images/skills/axe.gif" alt="" style="border-style: none"/></td>
						<td style="text-align: center;"><a href="?subtopic=highscores&list=distance"><img src="images/skills/dist.gif" alt="" style="border-style: none"/></td>
						<td style="text-align: center;"><a href="?subtopic=highscores&list=shield"><img src="images/skills/def.gif" alt="" style="border-style: none"/></td>
						<td style="text-align: center;"><a href="?subtopic=highscores&list=fishing"><img src="images/skills/fish.gif" alt="" style="border-style: none"/></td>
					</tr>
					<tr>
						<tr bgcolor="' . $config['site']['darkborder'] . '"><td style="text-align: center;"><strong>Level</strong></td>
						<td style="text-align: center;"><strong>ML</strong></td>
						<td style="text-align: center;"><strong>Fist</strong></td>
						<td style="text-align: center;"><strong>Mace</strong></td>
						<td style="text-align: center;"><strong>Sword</strong></td>
						<td style="text-align: center;"><strong>Axe</strong></td>
						<td style="text-align: center;"><strong>Dist</strong></td>
						<td style="text-align: center;"><strong>Def</strong></td>
						<td style="text-align: center;"><strong>Fish</strong></td>
					</tr>
					<tr>
						<tr bgcolor="' . $config['site']['lightborder'] . '"><td style="text-align: center;">' . $player->getLevel() . '</td>
						<td style="text-align: center;">' . $player->getMagLevel().'</td>
						<td style="text-align: center;">' . $player->getSkill(0) . '</td>
						<td style="text-align: center;">' . $player->getSkill(1) . '</td>
						<td style="text-align: center;">' . $player->getSkill(2) . '</td>
						<td style="text-align: center;">' . $player->getSkill(3) . '</td>
						<td style="text-align: center;">' . $player->getSkill(4) . '</td>
						<td style="text-align: center;">' . $player->getSkill(5) . '</td>
						<td style="text-align: center;">' . $player->getSkill(6) . '</td>
					</tr>
				</tbody>
			</table>
			<div style="text-align: center;">&nbsp;<br />&nbsp;</div></center>';
		}

		$achievementsData = getPlayerAchievementsData($player);
		$achUnlocked = (int)$achievementsData['unlocked_count'];
		$achTotal = (int)$achievementsData['total_available'];
		$achPoints = (int)$achievementsData['total_points'];
		$achSecretCount = (int)$achievementsData['secret_count'];
		$achItems = $achievementsData['items'];

		$main_content .= '
		<style>
			.char-ach-summary { display:flex; flex-wrap:wrap; gap:12px; align-items:center; justify-content:space-between; font-size:12px; }
			.char-ach-stats { display:flex; flex-wrap:wrap; gap:14px; }
			.char-ach-list-wrap { max-height:360px; overflow-y:auto; border-top:1px solid #b9a482; }
			.char-ach-grade { white-space:nowrap; text-align:center; width:64px; }
			.char-ach-grade img { vertical-align:middle; }
			.char-ach-name { font-weight:bold; color:#5A2800; }
			.char-ach-secret { display:inline-block; margin-left:6px; padding:1px 5px; font-size:10px; font-weight:bold; color:#fff; background:#6b4c8c; border-radius:3px; vertical-align:middle; }
			.char-ach-desc { font-size:11px; color:#4a3b2a; margin-top:2px; line-height:1.35; }
			.char-ach-points { text-align:center; white-space:nowrap; width:65px; font-weight:bold; }
		</style>
		<table border="0" cellspacing="1" cellpadding="4" width="100%">
			<tr bgcolor="'.$config['site']['vdarkborder'].'">
				<td colspan="3" style="font-weight:bold;color:white;">
					<img src="images/originals/Achievement.gif" width="16" height="16" style="vertical-align:middle;margin-right:4px;" alt="" />
					Achievements
				</td>
			</tr>
			<tr bgcolor="'.$config['site']['darkborder'].'">
				<td colspan="3">
					<div class="char-ach-summary">
						<div class="char-ach-stats">
							<span><b>Unlocked:</b> '.$achUnlocked.($achTotal > 0 ? ' / '.$achTotal : '').'</span>
							<span><b>Achievement Points:</b> '.$achPoints.'</span>'.
							($achSecretCount > 0 ? '<span><b>Secret:</b> '.$achSecretCount.'</span>' : '').'
						</div>
					</div>
				</td>
			</tr>';

		if($achUnlocked > 0)
		{
			$main_content .= '
			<tr>
				<td colspan="3" style="padding:0;">
					<div class="char-ach-list-wrap">
						<table border="0" cellspacing="1" cellpadding="4" width="100%">
							<tr bgcolor="'.$config['site']['darkborder'].'">
								<td class="char-ach-grade"><b>Grade</b></td>
								<td><b>Achievement</b></td>
								<td class="char-ach-points"><b>Points</b></td>
							</tr>';
			foreach($achItems as $ach)
			{
				$bgcolor = (($number_of_rows++ % 2 == 1) ? $config['site']['darkborder'] : $config['site']['lightborder']);
				$gradeIcons = str_repeat('<img src="images/originals/Achievement.gif" width="14" height="14" alt="*" />', (int)$ach['grade']);
				$secretBadge = !empty($ach['secret']) ? '<span class="char-ach-secret">Secret</span>' : '';
				$descHtml = !empty($ach['description']) ? '<div class="char-ach-desc">'.htmlspecialchars($ach['description'], ENT_QUOTES, 'UTF-8').'</div>' : '';
				$main_content .= '
							<tr bgcolor="'.$bgcolor.'">
								<td class="char-ach-grade" title="Grade '.(int)$ach['grade'].'">'.$gradeIcons.'</td>
								<td>
									<div class="char-ach-name">'.htmlspecialchars($ach['name'], ENT_QUOTES, 'UTF-8').$secretBadge.'</div>
									'.$descHtml.'
								</td>
								<td class="char-ach-points">'.(int)$ach['points'].'</td>
							</tr>';
			}
			$main_content .= '
						</table>
					</div>
				</td>
			</tr>';
		}
		else
		{
			$main_content .= '
			<tr bgcolor="'.$config['site']['lightborder'].'">
				<td colspan="3">This character has not earned any achievements yet.</td>
			</tr>';
		}

		$main_content .= '</table><br />';

		if(isset($config['site']['quests']) && is_array($config['site']['quests']) && count($config['site']['quests']) > 0)
		{
			$main_content .= '<TABLE BORDER=0 CELLSPACING=1 CELLPADDING=4 WIDTH=100%><TR BGCOLOR="'.$config['site']['vdarkborder'].'"><TD align="left" COLSPAN=2 CLASS=white><B>Quests</B></TD></TD align="right"></TD></TR>';		
			$number_of_quests = 0;
			foreach($config['site']['quests'] as $questName => $storageID)
			{
				$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
				$number_of_quests++;
				$main_content .= '<TR BGCOLOR="' . $bgcolor . '"><TD WIDTH=95%>' . $questName . '</TD>';
				if($player->getStorage($storageID) === null)
				{
					$main_content .= '<TD><img src="images/false.png"/></TD></TR>';
				}
				else
				{
					$main_content .= '<TD><img src="images/true.png"/></TD></TR>';
				}
			}
			$main_content .= '</TABLE></td></tr></table><br />';
		}

		$deads = 0;


		//deaths list
		$player_deaths = new DatabaseList('PlayerDeath');
		$player_deaths->setFilter(new SQL_Filter(new SQL_Filter(new SQL_Field('player_id'), SQL_Filter::EQUAL, $player->getId()), SQL_Filter::CRITERIUM_AND,new SQL_Filter(new SQL_Field('id', 'players'), SQL_Filter::EQUAL, new SQL_Field('player_id', 'player_deaths'))));
		$player_deaths->addOrder(new SQL_Order(new SQL_Field('time'), SQL_Order::DESC));
		$player_deaths->setLimit(20);

		foreach($player_deaths as $death)
		{
			$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
			$deads++;
			$deadLevelText = $hideTheOthersInternal ? "" : (" at level " . $death->getLevel());
			$dead_add_content .= "<tr bgcolor=\"".$bgcolor."\"><td width=\"20%\" align=\"center\">".date("j M Y, H:i", $death->getTime())."</td><td>Died" . $deadLevelText . " by " . $death->getKillerString();
			if($death->getMostDamageString() != '' && $death->getKillerString() != $death->getMostDamageString())
				$dead_add_content .= ' and ' . $death->getMostDamageString();
			$dead_add_content .= "</td></tr>";
		}

		if($deads > 0)
			$main_content .= '<TABLE BORDER=0 CELLSPACING=1 CELLPADDING=4 WIDTH=100%><TR BGCOLOR="'.$config['site']['vdarkborder'].'"><TD COLSPAN=2 CLASS=white><B>Character Deaths</B></TD></TR>' . $dead_add_content . '</TABLE><br />';

		if(!$player->getHideChar())
		{
			$main_content .= '<TABLE BORDER=0><TR><TD></TD></TR></TABLE><TABLE BORDER=0 CELLSPACING=1 CELLPADDING=4 WIDTH=100%><TR BGCOLOR="'.$config['site']['vdarkborder'].'"><TD COLSPAN=2 CLASS=white><B>Account Information</B></TD></TR>';
			if($account->getRLName())
			{
				$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
				$main_content .= '<TR BGCOLOR="' . $bgcolor . '"><TD WIDTH=20%>Real name:</TD><TD>' . $account->getRLName() . '</TD></TR>';
			}
			if($account->getLocation())
			{
				$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
				$main_content .= '<TR BGCOLOR="' . $bgcolor . '"><TD WIDTH=20%>Location:</TD><TD>' . $account->getLocation() . '</TD></TR>';
			}
			$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
			if($account->getCreateDate())
			{
				$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
				$main_content .= '<TR BGCOLOR="' . $bgcolor . '"><TD WIDTH=20%>Created:</TD><TD>' . date("j F Y, g:i a", $account->getCreateDate()) . '</TD></TR>';
			}
			$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);

			if($account->isBanned())
			{
				if($account->getBanTime() > 0)
					$main_content .= '<font color="red"> [Banished until '.date("j F Y, G:i", $account->getBanTime()).']</font>';
				else
					$main_content .= '<font color="red"> [Banished FOREVER]</font>';
			}
			$main_content .= '</TD></TR></TABLE>';
			$main_content .= '<br><TABLE BORDER=0><TR><TD></TD></TR></TABLE><TABLE BORDER=0 CELLSPACING=1 CELLPADDING=4 WIDTH=100%><TR BGCOLOR="'.$config['site']['vdarkborder'].'"><TD COLSPAN=5 CLASS=white><B>Characters</B></TD></TR>
			<TR BGCOLOR="' . $bgcolor . '"><TD><B>Name</B></TD><TD><B>Level</B></TD><TD><b>Status</b></TD><TD><B>&#160;</B></TD></TR>';
			$account_players = $account->getPlayersList();
			$player_number = 0;
			foreach($account_players as $player_list)
			{
				if(!$player_list->getHideChar())
				{
					$player_number++;
					$bgcolor = (($number_of_rows++ % 2 == 1) ?  $config['site']['darkborder'] : $config['site']['lightborder']);
					if(!$player_list->isOnline())
						$player_list_status = '<font color="red">Offline</font>';
					else
						$player_list_status = '<font color="green">Online</font>';
					$main_content .= '<TR BGCOLOR="' . $bgcolor . '"><TD WIDTH=52%><NOBR>'.$player_number.'.&#160;'.htmlspecialchars($player_list->getName());
					$main_content .= ($player_list->isDeleted()) ? '<font color="red"> [DELETED]</font>' : '';
					$isListOthers = ((int)$player_list->getVocation() === 24 && !$can_view_sample);
					$main_content .= '</NOBR></TD><TD WIDTH=25%>'.($isListOthers ? 'The Others' : ($player_list->getLevel().' '.htmlspecialchars($vocation_name[$player_list->getVocation()]))).'</TD><TD WIDTH="8%"><b>'.$player_list_status.'</b></TD><TD><TABLE BORDER=0 CELLSPACING=0 CELLPADDING=0><FORM ACTION="?subtopic=characters" METHOD=post><TR><TD><INPUT TYPE="hidden" NAME="name" VALUE="'.htmlspecialchars($player_list->getName()).'"><INPUT TYPE=image NAME="View '.htmlspecialchars($player_list->getName()).'" ALT="View '.htmlspecialchars($player_list->getName()).'" SRC="'.$layout_name.'/images/buttons/sbutton_view.gif" BORDER=0 WIDTH=120 HEIGHT=18></TD></TR></FORM></TABLE></TD></TR>';
				}
			}
			$main_content .= '</TABLE></TD><TD><IMG SRC="'.$layout_name.'/images/blank.gif" WIDTH=10 HEIGHT=1 BORDER=0></TD></TR></TABLE>';
		}
		}
	}
	else
		$search_errors[] = 'Character <b>'.htmlspecialchars($name).'</b> does not exist.';	
}
if(!empty($search_errors))
{
	$main_content .= '<div class="SmallBox" >  <div class="MessageContainer" >    <div class="BoxFrameHorizontal" style="background-image:url('.$layout_name.'/images/content/box-frame-horizontal.gif);" /></div>    <div class="BoxFrameEdgeLeftTop" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);" /></div>    <div class="BoxFrameEdgeRightTop" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);" /></div>    <div class="ErrorMessage" >      <div class="BoxFrameVerticalLeft" style="background-image:url('.$layout_name.'/images/content/box-frame-vertical.gif);" /></div>      <div class="BoxFrameVerticalRight" style="background-image:url('.$layout_name.'/images/content/box-frame-vertical.gif);" /></div>      <div class="AttentionSign" style="background-image:url('.$layout_name.'/images/content/attentionsign.gif);" /></div><b>The Following Errors Have Occurred:</b><br/>';
	foreach($search_errors as $search_error)
		$main_content .= '<li>'.$search_error;
	$main_content .= '</div>    <div class="BoxFrameHorizontal" style="background-image:url('.$layout_name.'/images/content/box-frame-horizontal.gif);" /></div>    <div class="BoxFrameEdgeRightBottom" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);" /></div>    <div class="BoxFrameEdgeLeftBottom" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);" /></div>  </div></div><br/>';
}
$main_content .= '<BR><BR><FORM ACTION="?subtopic=characters" METHOD=post id="charSearchForm"><TABLE WIDTH=100% BORDER=0 CELLSPACING=1 CELLPADDING=4><TR><TD BGCOLOR="'.$config['site']['vdarkborder'].'" CLASS=white><B>Search Character</B></TD></TR><TR><TD BGCOLOR="'.$config['site']['darkborder'].'"><TABLE BORDER=0 CELLPADDING=1><TR><TD>Name:</TD><TD><INPUT NAME="name" id="charSearchInput" VALUE="'.htmlspecialchars($name).'" SIZE=29 MAXLENGTH=29 placeholder="Enter character name..."></TD><TD><INPUT TYPE=image NAME="Submit" SRC="'.$layout_name.'/images/buttons/sbutton_submit.gif" BORDER=0 WIDTH=120 HEIGHT=18></TD></TR></TABLE><div id="charRecentWrap" style="margin-top:6px;font-size:11px;display:none;"><b>Recent:</b> <span id="charRecentLinks"></span></div></TD></TR></TABLE></FORM>';
$main_content .= '<script type="text/javascript">
(function() {
	var currentName = '.json_encode(trim((string)$name)).';
	var key = "ot_recent_chars";
	var list = [];
	try { list = JSON.parse(localStorage.getItem(key) || "[]"); } catch(e) { list = []; }
	if (!Array.isArray(list)) list = [];
	if (currentName && '.(isset($player) && $player->isLoaded() ? 'true' : 'false').') {
		list = list.filter(function(n) { return n.toLowerCase() !== currentName.toLowerCase(); });
		list.unshift(currentName);
		list = list.slice(0, 6);
		try { localStorage.setItem(key, JSON.stringify(list)); } catch(e) {}
	}
	var wrap = document.getElementById("charRecentWrap");
	var links = document.getElementById("charRecentLinks");
	if (wrap && links && list.length > 0) {
		links.innerHTML = list.map(function(n) {
			return "<a href=\"?subtopic=characters&name=" + encodeURIComponent(n) + "\" style=\"margin-right:8px;\">" + n.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;") + "</a>";
		}).join("");
		wrap.style.display = "block";
	}
	if (!currentName) {
		var inp = document.getElementById("charSearchInput");
		if (inp) inp.focus();
	}
})();
</script>';
$main_content .= '</TABLE>';
