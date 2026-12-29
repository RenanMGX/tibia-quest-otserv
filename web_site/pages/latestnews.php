<?php
// News page & admin posting handlers
$isWebClientOnline = isset($config['status']['serverStatus_online']) && (int)$config['status']['serverStatus_online'] === 1;
$webClientHeroAttrs = $isWebClientOnline
	? 'href="/play/" target="_blank" rel="noopener"'
	: 'aria-disabled="true"';
$webClientHeroClass = $isWebClientOnline ? '' : ' is-disabled';
$webClientHeroLabel = $isWebClientOnline ? 'Jogar no Navegador' : 'Servidor Offline';
$webClientHeroNote = $isWebClientOnline ? '100% Online &bull; Sem Download' : 'Servidor Offline';
$webClientHeroTitle = $isWebClientOnline ? 'Jogar direto pelo navegador sem download' : 'Servidor offline no momento';
$homeClientVer = htmlspecialchars((string) ($config['server']['clientVersionStr'] ?? '14.12'), ENT_QUOTES, 'UTF-8');
$main_content .= '
<div class="TableContainer" style="margin-bottom: 14px;">
	<div class="Table1">
		<div class="CaptionContainer">
			<div class="CaptionInnerContainer">
				<div class="CaptionEdgeLeftTop" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></div>
				<div class="CaptionEdgeRightTop" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></div>
				<div class="CaptionBorderTop" style="background-image:url(' . $layout_name . '/images/content/table-headline-border.gif);"></div>
				<div class="CaptionVerticalLeft" style="background-image:url(' . $layout_name . '/images/content/box-frame-vertical.gif);"></div>
				<div class="Text">Jogar Direto pelo Navegador &mdash; Web Client ' . $homeClientVer . '</div>
				<div class="CaptionVerticalRight" style="background-image:url(' . $layout_name . '/images/content/box-frame-vertical.gif);"></div>
				<div class="CaptionBorderBottom" style="background-image:url(' . $layout_name . '/images/content/table-headline-border.gif);"></div>
				<div class="CaptionEdgeLeftBottom" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></div>
				<div class="CaptionEdgeRightBottom" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></div>
			</div>
		</div>
		<div class="InnerTableContainer">
			<div class="webclient-hero-row">
				<div class="webclient-hero-info">
					<img class="webclient-hero-icon" src="' . $layout_name . '/images/content/play.png" alt="Jogar no Navegador" />
					<div>
						<div class="webclient-hero-title">Entre no mundo ' . $homeClientVer . ' agora mesmo sem baixar nada!</div>
						<p class="webclient-hero-desc">Jogue diretamente do navegador com nosso Web Client integrado (ou baixe o Desktop Client ' . $homeClientVer . ' com auto-updater). Clique ao lado para abrir o jogo instantaneamente.</p>
					</div>
				</div>
				<div class="webclient-hero-cta">
					<a ' . $webClientHeroAttrs . ' class="tibia-play-btn tibia-play-btn--hero' . $webClientHeroClass . '" data-webclient-btn="1" data-play-href="/play/" data-online-label="Jogar no Navegador" data-offline-label="Servidor Offline" title="' . $webClientHeroTitle . '">
						<span class="tibia-play-btn-icon">&#9654;</span>
						<span class="tibia-play-btn-label">' . $webClientHeroLabel . '</span>
					</a>
					<div class="webclient-hero-note" data-webclient-note="1" data-online-text="100% Online • Sem Download" data-offline-text="Servidor Offline">' . $webClientHeroNote . '</div>
				</div>
			</div>
		</div>
	</div>
</div>
<div class="InnerTableContainer">
	<table>
		<tbody>
			<tr>
				<td>
					<div class="TableShadowContainerRightTop">
						<div class="TableShadowRightTop" style="background-image: url('.$layout_name.'/images/content/table-shadow-rt.gif);"></div>
					</div>
						<div class="TableContentAndRightShadow" style="background-image: url('.$layout_name.'/images/content/table-shadow-rm.gif);">
							<div class="TableContentContainer">
								<table class="TableContent" style="border: 1px solid #faf0d7;">
									<tbody>
										<tr style="background-color: #505050;">
										</tr>
											<tr class="Table" style="background-color: #d4c0a1;">
												<td style="width: 100%; border: 1px; border-style: solid; border-color: #FAF0D7;">
													<div class="NewsHeadline">
														<div class="NewsHeadlineBackground" style="background-image:url(' . $layout_name . '/images/news/newsheadline_background.gif)">
															<table border="0">
																<tr>
																	<td style="text-align: center; font-weight: bold;">
																		<font color="white">Most powerful guilds</font>
																	</td>
																</tr>
															</table>
														</div>
													</div>
												<table border="0" cellspacing="3" cellpadding="4" width="100%">
											<tr>';
												foreach($SQL->query('SELECT `g`.`id` AS `id`, `g`.`name` AS `name`, COUNT(`g`.`name`) as `frags` FROM `players` p LEFT JOIN `player_deaths` pd ON `pd`.`killed_by` = `p`.`name` LEFT JOIN `guild_membership` gm ON `p`.`id` = `gm`.`player_id` LEFT JOIN `guilds` g ON `gm`.`guild_id` = `g`.`id` WHERE `g`.`id` > 0 AND `pd`.`unjustified` = 1 GROUP BY `name` ORDER BY `frags` DESC, `name` ASC LIMIT 4;') as $guild)
												$main_content .= '              
													<td style="width: 25%; text-align: center;">
														<a href="?subtopic=guilds&action=show&guild=' . $guild['id'] . '"><img src="/guild_image.php?id=' . $guild['id'] . '" width="64" height="64" border="0"/><br />' . $guild['name'] . '</a><br />' . $guild['frags'] . ' kills
													</td>';
												$main_content .= '
																			</tr>
																		</table>
																	</td>
																</tr>
															</tbody>
														</table>
													</div>
												</div>
											<div class="TableShadowContainer">
										<div class="TableBottomShadow" style="background-image: url('.$layout_name.'/images/content/table-shadow-bm.gif);">
									<div class="TableBottomLeftShadow" style="background-image: url('.$layout_name.'/images/content/table-shadow-bl.gif);"></div>
								<div class="TableBottomRightShadow" style="background-image: url('.$layout_name.'/images/content/table-shadow-br.gif);"></div>
							</div>
						</div>
					</td>
				</tr>
			</tbody>
		</table>
	</div>
<br />';
if(!defined('INITIALIZED'))
	exit;

$access_admin = isset($config['site']['access_admin_panel']) ? (int) $config['site']['access_admin_panel'] : 9999;
$access_news = isset($config['site']['access_news']) ? (int) $config['site']['access_news'] : $access_admin;
$access_tickers = isset($config['site']['access_tickers']) ? (int) $config['site']['access_tickers'] : $access_admin;

function renderNewsCharacterOptions($account_logged, $selectedCharId = 0)
{
	$players = $account_logged->getPlayers();
	$playerCount = count($players);
	if($playerCount === 0)
		return '<option value="0" selected="selected">(No character - Admin)</option>';

	$options = '<option value="0">(Choose character)</option>';
	foreach($players as $player)
	{
		$playerId = (int) $player->getID();
		$isSelected = ($selectedCharId > 0 && $playerId === (int) $selectedCharId) || ($selectedCharId === 0 && $playerCount === 1);
		$options .= '<option value="' . $playerId . '"' . ($isSelected ? ' selected="selected"' : '') . '>' . htmlspecialchars($player->getName()) . '</option>';
	}
	return $options;
}

function renderAddNewsForm($layout_name, $account_logged, $selectedIcon = 0, $postTopic = '', $text = '', $selectedCharId = 0, $includeCancel = false)
{
	$selectedIcon = (int) $selectedIcon;
	if($selectedIcon < 0 || $selectedIcon > 4)
		$selectedIcon = 0;

	$iconHeaders = '';
	$iconRadios = '';
	for($i = 0; $i <= 4; $i++)
	{
		$iconHeaders .= '<td><img src="' . $layout_name . '/images/news/icon_' . $i . '.gif" width="20"></td>';
		$checked = ($i === $selectedIcon) ? ' checked="checked"' : '';
		$iconRadios .= '<td><input type="radio" name="icon_id" value="' . $i . '"' . $checked . ' /></td>';
	}

	$tinyMceHtml = '';
	if(file_exists($layout_name . '/tiny_mce/tiny_mce.js'))
	{
		$tinyMceHtml = '
			<script type="text/javascript" src="' . $layout_name . '/tiny_mce/tiny_mce.js"></script>
			<script type="text/javascript">
				tinyMCE.init({
					mode : "textareas",
					theme : "advanced",
					plugins : "autolink,lists,pagebreak,style,layer,table,save,advhr,advimage,advlink,emotions,iespell,inlinepopups,insertdatetime,preview,media,searchreplace,print,contextmenu,paste,directionality,fullscreen,noneditable,visualchars,nonbreaking,xhtmlxtras,template,wordcount,advlist,autosave,visualblocks",
					theme_advanced_buttons1 : "newdocument,|,bold,italic,underline,strikethrough,|,justifyleft,justifycenter,justifyright,justifyfull,styleselect,formatselect,fontselect,fontsizeselect",
					theme_advanced_buttons2 : "cut,copy,paste,pastetext,pasteword,|,search,replace,|,bullist,numlist,|,outdent,indent,blockquote,|,link,unlink,anchor,image,cleanup,code,|,insertdate,inserttime,preview,|,forecolor,backcolor",
					theme_advanced_buttons3 : "tablecontrols,|,hr,removeformat,visualaid,|,sub,sup,|,charmap,emotions,iespell,media,advhr,|,ltr,rtl",
					theme_advanced_buttons4 : "insertlayer,moveforward,movebackward,absolute,|,styleprops,|,cite,abbr,acronym,del,ins,attribs,|,visualchars,nonbreaking,template,pagebreak,restoredraft,visualblocks",
					theme_advanced_toolbar_location : "top",
					theme_advanced_toolbar_align : "left",
					theme_advanced_statusbar_location : "bottom",
					theme_advanced_resizing : true
				});
			</script>';
	}

	$cancelButton = '';
	if($includeCancel)
	{
		$cancelButton = '<div class="BigButton" style="background-image:url(' . $layout_name . '/images/buttons/sbutton.gif)" ><div onMouseOver="MouseOverBigButton(this);" onMouseOut="MouseOutBigButton(this);" ><div class="BigButtonOver" style="background-image:url(' . $layout_name . '/images/buttons/sbutton_over.gif);" ></div><img class="ButtonText" id="CancelAddNews" src="' . $layout_name . '/images/buttons/_sbutton_cancel.gif" onClick="location.href=\'index.php?subtopic=latestnews\';" alt="CancelAddNews" /></div></div>';
	}

	return '
		<form action="index.php?subtopic=latestnews&action=newnews" method="post">
			<table border="0">
				<tr>
					<td bgcolor="D4C0A1" align="center"><b>Select icon:</b></td>
					<td>
						<table border="0" bgcolor="F1E0C6">
							<tr>' . $iconHeaders . '</tr>
							<tr bgcolor="D4C0A1">' . $iconRadios . '</tr>
						</table>
					</td>
				</tr>
				<tr>
					<td align="center" bgcolor="F1E0C6"><b>Topic:</b></td>
					<td><input type="text" name="topic" maxlength="255" style="width: 300px" value="' . htmlspecialchars($postTopic) . '"></td>
				</tr>
				<tr>
					<td align="center" bgcolor="D4C0A1"><b>News<br>text:</b></td>
					' . $tinyMceHtml . '
					<td bgcolor="F1E0C6">
						<textarea name="text" id="elm1" rows="6" cols="60">' . htmlspecialchars($text) . '</textarea>
					</td>
				</tr>
				<tr>
					<td width="180"><b>Character:</b></td>
					<td>
						<select name="char_id">' . renderNewsCharacterOptions($account_logged, $selectedCharId) . '</select>
					</td>
				</tr>
				<tr>
					<td></td>
					<td>
						<div class="BigButton" style="background-image:url(' . $layout_name . '/images/buttons/sbutton.gif)" ><div onMouseOver="MouseOverBigButton(this);" onMouseOut="MouseOutBigButton(this);" ><div class="BigButtonOver" style="background-image:url(' . $layout_name . '/images/buttons/sbutton_over.gif);" ></div><input class="ButtonText" type="image" name="Submit" alt="Submit" src="' . $layout_name . '/images/buttons/_sbutton_submit.gif" ></div></div>
						' . $cancelButton . '
					</td>
				</tr>
			</table>
		</form>';
}

//NEWSTICKER
$time = time();
$vTick = $SQL->query("SELECT " .$SQL->fieldName('date'). " FROM " .$SQL->tableName('z_news_tickers'). " WHERE " .$SQL->fieldName('hide_ticker'). " = '0'")->fetch();
$isTickerAdmin = $logged && $group_id_of_acc_logged >= $access_tickers;
if(isset($vTick['date']) || $isTickerAdmin || $action == 'newticker' || $action == 'deleteticker'){
$news_content .= '
	<div id="NewsTicker" class="Box">
    	<div class="Corner-tl" style="background-image: url('.$layout_name.'/images/content/corner-tl.gif);"></div>
    	<div class="Corner-tr" style="background-image: url('.$layout_name.'/images/content/corner-tr.gif);"></div>
    	<div class="Border_1" style="background-image: url('.$layout_name.'/images/content/border-1.gif);"></div>
    	<div class="BorderTitleText" style="background-image: url('.$layout_name.'/images/content/title-background-green.gif);"></div>
    	<img class="Title" src="'.$layout_name.'/images/header/headline-newsticker.gif" alt="Contentbox headline" />
    		<div class="Border_2">
      			<div class="Border_3">
        			<div class="BoxContent" style="background-image: url('.$layout_name.'/images/content/scroll.gif);">';
					//##################### ADD NEW TICKER #####################
					if($action == "newticker") {
						if($logged && $group_id_of_acc_logged >= $access_tickers) {
							$ticker_text = isset($_POST['new_ticker']) ? trim((string) $_POST['new_ticker']) : '';
							$ticker_icon = isset($_POST['icon_id']) ? (int) $_POST['icon_id'] : 0;
							if($ticker_icon < 0 || $ticker_icon > 4) {
								$ticker_icon = 0;
							}
							if(empty($ticker_text)) {
								$news_content .= 'You can\'t add empty ticker.';
							}
							else
							{
								while($SQL->query('SELECT `date` FROM ' . $SQL->tableName('z_news_tickers') . ' WHERE `date` = ' . (int) $time . ' LIMIT 1')->fetch()) {
									$time++;
								}
								$tickerInsert = $SQL->query('INSERT INTO '.$SQL->tableName('z_news_tickers').' (date, author, image_id, text, hide_ticker) VALUES ('.(int) $time.', '.(int) $account_logged->getId().', '.(int) $ticker_icon.', '.$SQL->quote($ticker_text).', 0)');
								if($tickerInsert === false) {
									$news_content .= 'Failed to add new ticker.';
								}
								else {
									$news_content .= '
						<center>
							<h2>
								<font color="red">Added new ticker:</font>
							</h2>
						</center>
						<hr/>
						<div id="newsticker" class="Box">
							<div id="TickerEntry-1" class="Row" onclick=\'TickerAction("TickerEntry-1")\'>
  								<div class="Odd">
    								<div class="NewsTickerIcon" style="background-image: url('.$layout_name.'/images/news/icon_'.$ticker_icon.'.gif);"></div>
    								<div id="TickerEntry-1-Button" class="NewsTickerExtend" style="background-image: url('.$layout_name.'/images/general/plus.gif);"></div>
    								<div class="NewsTickerText">
      										<span class="NewsTickerDate">'.date("d/m/Y", $time).' -</span> 
      										<div id="TickerEntry-1-ShortText" class="NewsTickerShortText">';
									$news_content .= '
						<a href="?subtopic=latestnews&action=deleteticker&id='.$time.'">
							<img src="'.$layout_name.'/images/news/delete.png" border="0">
						</a>';
									$news_content .= htmlspecialchars(short_text($ticker_text, 60)).'</div>
      					<div id="TickerEntry-1-FullText" class="NewsTickerFullText">';
									$news_content .= '<a href="?subtopic=latestnews&action=deleteticker&id='.$time.'"><img src="'.$layout_name.'/images/news/delete.png" border="0"></a>';
									$news_content .= htmlspecialchars($ticker_text).'
						</div>
    				</div>
  				</div>
			</div>
		</div>
	<hr/>';
								}
							}
						}
						else
						{
							$news_content .= 'You don\'t have admin rights. You can\'t add new ticker.';
						}
						$news_content .= '<form action="?subtopic=latestnews" METHOD=post><div class="BigButton" style="background-image:url('.$layout_name.'/images/buttons/sbutton.gif)" ><div onMouseOver="MouseOverBigButton(this);" onMouseOut="MouseOutBigButton(this);" ><div class="BigButtonOver" style="background-image:url('.$layout_name.'/images/buttons/sbutton_over.gif);" ></div><input class="ButtonText" type="image" name="Back" alt="Back" src="'.$layout_name.'/images/buttons/_sbutton_back.gif" ></div></div></form>';
					}
//#################### DELETE (HIDE only!) TICKER ############################
if($action == "deleteticker") {
if($logged && $group_id_of_acc_logged >= $access_tickers) {
$date = isset($_REQUEST['id']) ? (int) $_REQUEST['id'] : 0;
$SQL->query('UPDATE '.$SQL->tableName('z_news_tickers').' SET hide_ticker = 1 WHERE '.$SQL->fieldName('date').' = '.$date.';');
$news_content .= '<center>News tickets with <b>date '.date("j F Y, g:i a", $date).'</b> has been deleted.<form action="?subtopic=latestnews" METHOD=post><div class="BigButton" style="background-image:url('.$layout_name.'/images/buttons/sbutton.gif)" ><div onMouseOver="MouseOverBigButton(this);" onMouseOut="MouseOutBigButton(this);" ><div class="BigButtonOver" style="background-image:url('.$layout_name.'/images/buttons/sbutton_over.gif);" ></div><input class="ButtonText" type="image" name="Back" alt="Back" src="'.$layout_name.'/images/buttons/_sbutton_back.gif" ></div></div></form></center>';
}
else
{
$news_content .= '<center>You don\'t have admin rights. You can\'t delete tickers.<form action="?subtopic=latestnews" METHOD=post><div class="BigButton" style="background-image:url('.$layout_name.'/images/buttons/sbutton.gif)" ><div onMouseOver="MouseOverBigButton(this);" onMouseOut="MouseOutBigButton(this);" ><div class="BigButtonOver" style="background-image:url('.$layout_name.'/images/buttons/sbutton_over.gif);" ></div><input class="ButtonText" type="image" name="Back" alt="Back" src="'.$layout_name.'/images/buttons/_sbutton_back.gif" ></div></div></form></center>';
}
}
//show tickers if any in database or not blocked (tickers limit = 0)
$tickers = $SQL->query('SELECT * FROM `z_news_tickers` WHERE hide_ticker != 1 ORDER BY date DESC LIMIT 5;');
$number_of_tickers = 0;
$tickers_to_add = '';
if(is_object($tickers)) {
foreach($tickers as $ticker) {
if(is_int($number_of_tickers / 2))
        $color = "Odd";
else
        $color = "Even";
$tickers_to_add .= '<div id="TickerEntry-'.$number_of_tickers.'" class="Row" onclick=\'TickerAction("TickerEntry-'.$number_of_tickers.'")\'>
  <div class="'.$color.'">
    <div class="NewsTickerIcon" style="background-image: url('.$layout_name.'/images/news/icon_'.$ticker['image_id'].'.gif);"></div>
    <div id="TickerEntry-'.$number_of_tickers.'-Button" class="NewsTickerExtend" style="background-image: url('.$layout_name.'/images/general/plus.gif);"></div>
    <div class="NewsTickerText">
      <span class="NewsTickerDate">'.date("d/m/Y", $ticker['date']).' -</span>
      <div id="TickerEntry-'.$number_of_tickers.'-ShortText" class="NewsTickerShortText">';
//if admin show button to delete (hide) ticker
if($logged && $group_id_of_acc_logged >= $access_tickers) {
$tickers_to_add .= '<a href="?subtopic=latestnews&action=deleteticker&id='.$ticker['date'].'"><img src="'.$layout_name.'/images/news/delete.png" border="0"></a>';
}
$tickers_to_add .= short_text($ticker['text'], 60).'</div>
      <div id="TickerEntry-'.$number_of_tickers.'-FullText" class="NewsTickerFullText">';
//if admin show button to delete (hide) ticker
if($logged && $group_id_of_acc_logged >= $access_tickers) {
$tickers_to_add .= '<a href="?subtopic=latestnews&action=deleteticker&id='.$ticker['date'].'"><img src="'.$layout_name.'/images/news/delete.png" border="0"></a>';
}
$tickers_to_add .= $ticker['text'].'</div>
    </div>
  </div>
</div>';
$number_of_tickers++;
}
}
}

//adding news
if($action == "newnews") {
if($logged && $group_id_of_acc_logged >= $access_news) {
$text = isset($_REQUEST['text']) ? (string) $_REQUEST['text'] : '';
$char_id = isset($_REQUEST['char_id']) ? (int) $_REQUEST['char_id'] : 0;
$post_topic = isset($_REQUEST['topic']) ? trim((string) $_REQUEST['topic']) : '';
$smile = isset($_REQUEST['smile']) ? (int) $_REQUEST['smile'] : 0;
$news_icon = isset($_REQUEST['icon_id']) ? (int) $_REQUEST['icon_id'] : 0;
if($news_icon < 0 || $news_icon > 4) {
$news_icon = 0;
}
$an_errors = array();
if(empty($post_topic)) {
$an_errors[] = 'You can\'t add news without topic.';
}
if(trim($text) === '') {
$an_errors[] = 'You can\'t add empty news.';
}
$accountPlayers = $account_logged->getPlayers();
if(count($accountPlayers) > 0) {
	if($char_id <= 0) {
		$an_errors[] = 'Select character.';
	} else {
		$ownsChar = false;
		foreach($accountPlayers as $accountPlayer) {
			if((int) $accountPlayer->getID() === $char_id) {
				$ownsChar = true;
				break;
			}
		}
		if(!$ownsChar) {
			$an_errors[] = 'Selected character does not belong to your account.';
		}
	}
} else {
	$char_id = 0;
}
//execute query
if(empty($an_errors)) {
$now = time();
$postIp = isset($_SERVER['REMOTE_ADDR']) ? (string) $_SERVER['REMOTE_ADDR'] : '';
$insertNews = $SQL->query("INSERT INTO `z_forum` (`first_post`, `last_post`, `section`, `replies`, `views`, `author_aid`, `author_guid`, `post_text`, `post_topic`, `post_smile`, `post_date`, `last_edit_aid`, `edit_date`, `post_ip`, `icon_id`) VALUES ('0', '".$now."', '1', '0', '0', '".(int) $account_logged->getId()."', '".(int) $char_id."', ".$SQL->quote($text).", ".$SQL->quote($post_topic).", '".(int) $smile."', '".$now."', '0', '0', ".$SQL->quote($postIp).", '".(int) $news_icon."')");
$thread_id = ($insertNews !== false) ? (int) $SQL->lastInsertId() : 0;
if($insertNews !== false && $thread_id > 0) {
$SQL->query("UPDATE `z_forum` SET `first_post`=".$thread_id." WHERE `id` = ".$thread_id);
$main_content .= '<div style="margin: 10px 0; padding: 8px 12px; background-color: #dff0d8; border: 1px solid #5cb85c; color: #2b542c;"><b>News added successfully.</b></div>';
$main_content .= '<form action="index.php?subtopic=latestnews" METHOD=post><div class="BigButton" style="background-image:url('.$layout_name.'/images/buttons/sbutton.gif)" ><div onMouseOver="MouseOverBigButton(this);" onMouseOut="MouseOutBigButton(this);" ><div class="BigButtonOver" style="background-image:url('.$layout_name.'/images/buttons/sbutton_over.gif);" ></div><input class="ButtonText" type="image" name="Back" alt="Back" src="'.$layout_name.'/images/buttons/_sbutton_back.gif" ></div></div></form><hr/>';
} else {
$an_errors[] = 'Database error while saving news post.';
}
}
if(!empty($an_errors))
{
//show errors
$main_content .= '<div class="SmallBox" >  <div class="MessageContainer" >    <div class="BoxFrameHorizontal" style="background-image:url('.$layout_name.'/images/content/box-frame-horizontal.gif);" /></div>    <div class="BoxFrameEdgeLeftTop" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);" /></div>    <div class="BoxFrameEdgeRightTop" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);" /></div>    <div class="ErrorMessage" >      <div class="BoxFrameVerticalLeft" style="background-image:url('.$layout_name.'/images/content/box-frame-vertical.gif);" /></div>      <div class="BoxFrameVerticalRight" style="background-image:url('.$layout_name.'/images/content/box-frame-vertical.gif);" /></div>      <div class="AttentionSign" style="background-image:url('.$layout_name.'/images/content/attentionsign.gif);" /></div><b>The Following Errors Have Occurred:</b><br/>';
foreach($an_errors as $an_error) {
	$main_content .= '<li>'.htmlspecialchars($an_error);
}
$main_content .= '</div>    <div class="BoxFrameHorizontal" style="background-image:url('.$layout_name.'/images/content/box-frame-horizontal.gif);" /></div>    <div class="BoxFrameEdgeRightBottom" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);" /></div>    <div class="BoxFrameEdgeLeftBottom" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);" /></div>  </div></div><br/>';
$main_content .= renderAddNewsForm($layout_name, $account_logged, $news_icon, $post_topic, $text, $char_id, true);
}
}
else
{
$main_content .= 'You don\'t have site-admin rights. You can\'t add news.';}
}

if(isset($vTick['date']) || $isTickerAdmin || $action == 'newticker' || $action == 'deleteticker') {
if($logged && $group_id_of_acc_logged >= $access_tickers && $action != 'newticker')
$news_content .= '<script type="text/javascript">
var showednewticker_state = "0";
function showNewTickerForm()
{
if(showednewticker_state == "0") {
document.getElementById("newtickerform").innerHTML = \'<form action="?subtopic=latestnews&action=newticker" method="post" ><table border="0"><tr><td bgcolor="D4C0A1" align="center"><b>Select icon:</b></td><td><table border="0" bgcolor="F1E0C6"><tr><td><img src="'.$layout_name.'/images/news/icon_0.gif" width="20"></td><td><img src="'.$layout_name.'/images/news/icon_1.gif" width="20"></td><td><img src="'.$layout_name.'/images/news/icon_2.gif" width="20"></td><td><img src="'.$layout_name.'/images/news/icon_3.gif" width="20"></td><td><img src="'.$layout_name.'/images/news/icon_4.gif" width="20"></td></tr><tr><td><input type="radio" name="icon_id" value="0" checked="checked"></td><td><input type="radio" name="icon_id" value="1"></td><td><input type="radio" name="icon_id" value="2"></td><td><input type="radio" name="icon_id" value="3"></td><td><input type="radio" name="icon_id" value="4"></td></tr></table></td></tr><tr><td align="center" bgcolor="D4C0A1"><b>New<br>ticker<br>text:</b></td><td bgcolor="F1E0C6"><textarea name="new_ticker" rows="3" cols="45"></textarea></td></tr><tr><td></td><td><div class="BigButton" style="background-image:url('.$layout_name.'/images/buttons/sbutton.gif)" ><div onMouseOver="MouseOverBigButton(this);" onMouseOut="MouseOutBigButton(this);" ><div class="BigButtonOver" style="background-image:url('.$layout_name.'/images/buttons/sbutton_over.gif);" ></div><input class="ButtonText" type="image" name="Submit" alt="Submit" src="'.$layout_name.'/images/buttons/_sbutton_submit.gif" ></div></div><div class="BigButton" style="background-image:url('.$layout_name.'/images/buttons/sbutton.gif)" ><div onMouseOver="MouseOverBigButton(this);" onMouseOut="MouseOutBigButton(this);" ><div class="BigButtonOver" style="background-image:url('.$layout_name.'/images/buttons/sbutton_over.gif);" ></div><img class="ButtonText" id="AddTicker" src="'.$layout_name.'/images/buttons/_sbutton_cancel.gif" onClick="showNewTickerForm()" alt="AddTicker" /></div></div></td></tr></table></form>\';
document.getElementById("jajo").innerHTML = \'\';
showednewticker_state = "1";
}
else {
document.getElementById("newtickerform").innerHTML = \'\';
document.getElementById("jajo").innerHTML = \'<div class="BigButton" style="background-image:url('.$layout_name.'/images/buttons/sbutton.gif)" ><div onMouseOver="MouseOverBigButton(this);" onMouseOut="MouseOutBigButton(this);" ><div class="BigButtonOver" style="background-image:url('.$layout_name.'/images/buttons/sbutton_over.gif);" ></div><img class="ButtonText" id="AddTicker" src="'.$layout_name.'/images/buttons/addticker.gif" onClick="showNewTickerForm()" alt="AddTicker" /></div></div>\';
showednewticker_state = "0";
}
}
</script><div id="newtickerform"></div><div id="jajo"><div class="BigButton" style="background-image:url('.$layout_name.'/images/buttons/sbutton.gif)" ><div onMouseOver="MouseOverBigButton(this);" onMouseOut="MouseOutBigButton(this);" ><div class="BigButtonOver" style="background-image:url('.$layout_name.'/images/buttons/sbutton_over.gif);" ></div><img class="ButtonText" id="AddTicker" src="'.$layout_name.'/images/buttons/addticker.gif" onClick="showNewTickerForm()" alt="AddTicker" /></div></div></div><hr/>';
//add tickers list
$news_content .= $tickers_to_add;
//koniec
$news_content .= '</div>
      </div>
    </div>
    <div class="Border_1" style="background-image: url('.$layout_name.'/images/content/border-1.gif);"></div>
    <div class="CornerWrapper-b"><div class="Corner-bl" style="background-image: url('.$layout_name.'/images/content/corner-bl.gif);"></div></div>
    <div class="CornerWrapper-b"><div class="Corner-br" style="background-image: url('.$layout_name.'/images/content/corner-br.gif);"></div></div>
  </div>';
}
//NEWSTICKER END

//featured article
//sem creditos do autor, apenas postado por Dhenyz Shady no X-tibia.
///Queries ///
$sample_account_name = getenv('SAMPLE_ACCOUNT_NAME');
if($sample_account_name === false || $sample_account_name === '')
	$sample_account_name = 'otserver_templates';
$query = $SQL->query('SELECT p.`name`,p.`id`,p.`level`,p.`experience`,p.`group_id`
	FROM `players` p
	JOIN `accounts` a ON a.`id` = p.`account_id`
	WHERE p.`deleted` = 0
	AND p.`group_id` <= 1
	AND p.`account_id` != 1
	AND a.`name` != ' . $SQL->quote($sample_account_name) . '
	AND p.`name` NOT LIKE \'%Sample%\'
	ORDER BY p.`level` DESC LIMIT 1;')->fetch();
$query2 = $SQL->query('SELECT p.`id`, p.`name`
	FROM `players` p
	JOIN `accounts` a ON a.`id` = p.`account_id`
	WHERE p.`deleted` = 0
	AND p.`hide_char` = 0
	AND p.`group_id` <= 1
	AND p.`account_id` != 1
	AND a.`name` != ' . $SQL->quote($sample_account_name) . '
	AND p.`name` NOT LIKE \'%Sample%\'
	ORDER BY p.`id` DESC LIMIT 1;')->fetch();
$housesfree = $SQL->query('SELECT COUNT(*) FROM `houses` WHERE `owner` = 0;')->fetch();
$housesrented = $SQL->query('SELECT COUNT(*) FROM `houses` WHERE `owner` > 0;')->fetch();
$players = $SQL->query('SELECT COUNT(*)
	FROM `players` p
	JOIN `accounts` a ON a.`id` = p.`account_id`
	WHERE p.`id` > 0
	AND p.`deleted` = 0
	AND p.`hide_char` = 0
	AND p.`group_id` <= 1
	AND p.`account_id` != 1
	AND a.`name` != ' . $SQL->quote($sample_account_name) . '
	AND p.`name` NOT LIKE \'%Sample%\';')->fetch();
$accounts = $SQL->query('SELECT COUNT(*) FROM `accounts` WHERE `id` > 0;')->fetch();
$banned = $SQL->query('SELECT COUNT(*) FROM `account_bans` WHERE `account_id` > 0;')->fetch();
$guilds = $SQL->query('SELECT COUNT(*) FROM `guilds` WHERE `id` > 0;')->fetch();

$isServerOnline = isset($config['status']['serverStatus_online']) && (int) $config['status']['serverStatus_online'] === 1;
$playersOnline = $isServerOnline && isset($config['status']['serverStatus_players']) ? (int) $config['status']['serverStatus_players'] : 0;
$playersMax = $isServerOnline && isset($config['status']['serverStatus_playersMax']) ? (int) $config['status']['serverStatus_playersMax'] : 0;
$serverUptime = $isServerOnline && !empty($config['status']['serverStatus_uptime']) ? htmlspecialchars($config['status']['serverStatus_uptime']) : '0h 0m';
$serverStatusHtml = $isServerOnline
	? '<font color="green"><b>ONLINE</b></font>'
	: '<font color="red"><b>OFFLINE</b></font>';
$onlineDisplay = $playersMax > 0 ? $playersOnline . ' / ' . $playersMax : (string) $playersOnline;

$worldType = !empty($config['server']['worldType']) ? ucfirst(htmlspecialchars($config['server']['worldType'])) : 'Open';
$rateSkill = isset($config['server']['rateSkill']) ? rtrim(rtrim((string) (float) $config['server']['rateSkill'], '0'), '.') : '5';
$rateMagic = isset($config['server']['rateMagic']) ? rtrim(rtrim((string) (float) $config['server']['rateMagic'], '0'), '.') : '4';
$rateLoot = isset($config['server']['rateLoot']) ? rtrim(rtrim((string) (float) $config['server']['rateLoot'], '0'), '.') : '2';

$newestPlayerHtml = 'Nenhum jogador criado ainda.';
if($query2 && !empty($query2['name']))
{
	$newestPlayerName = htmlspecialchars($query2['name']);
	$newestPlayerUrl = '?subtopic=characters&name=' . urlencode($query2['name']);
	$newestPlayerHtml = '<a href="' . $newestPlayerUrl . '">' . $newestPlayerName . '</a>, player number ' . (int) $query2['id'] . '. Bem-vindo e tenha um bom jogo!';
}

$topPlayerHtml = 'N/A';
if($query && !empty($query['name']))
{
	$topPlayerName = htmlspecialchars($query['name']);
	$topPlayerUrl = '?subtopic=characters&name=' . urlencode($query['name']);
	$topPlayerHtml = '<a href="' . $topPlayerUrl . '">' . $topPlayerName . '</a> (Lv. ' . (int) $query['level'] . ')';
}

///End Queries ///

$news_content .= '
    <div id="news" class="Box">
    <div class="Corner-tl" style="background-image:url('.$layout_name.'/images/content/corner-tl.gif);"></div>
    <div class="Corner-tr" style="background-image:url('.$layout_name.'/images/content/corner-tr.gif);"></div>
    <div class="Border_1" style="background-image:url('.$layout_name.'/images/content/border-1.gif);"></div>
    <div class="BorderTitleText" style="background-image:url(layouts/tibiacom/images/content/title-background-green.gif);"></div>
   <img class="Title" src="/images/head/Featured Article.png" alt="Contentbox headline" />
    <div class="Border_2">
        <div class="Border_3">
            <div class="BoxContent" style="background-image:url('.$layout_name.'/images/content/scroll.gif);">
	<table bgcolor='.$config['site']['darkborder'].' border=0 cellpadding=1 cellspacing=1 width=100%>
    <tr bgcolor='. $config['site']['vdarkborder'] .'><td align="center" class=white><b>Bem-vindo ao '.htmlspecialchars($config['server']['serverName']).' Global</b></td></tr>
    <tr><td>
      <table border=0 cellpadding=2 cellspacing=1 width=100%>
        <tr bgcolor='. $config['site']['lightborder'] .'>
          <td width="34%" align="center"><b>IP:</b> '.htmlspecialchars($config['server']['publicHost']).'</td>
          <td width="33%" align="center"><b>Version:</b> '.htmlspecialchars($config['server']['clientVersionStr'] ?? ($config['server']['clientVersionMin'].'/'.$config['server']['clientVersionMax'])).'</td>
          <td width="33%" align="center"><b>Porta:</b> '.(int) $config['server']['loginProtocolPort'].'</td>
        </tr>
        <tr bgcolor='. $config['site']['darkborder'] .'>
          <td align="center"><b>Status:</b> '.$serverStatusHtml.'</td>
          <td align="center"><b>Online:</b> '.$onlineDisplay.'</td>
          <td align="center"><b>Uptime:</b> '.$serverUptime.'</td>
        </tr>
      </table>
      <table border=0 cellpadding=2 cellspacing=1 width=100%>
        <tr bgcolor='. $config['site']['lightborder'] .'>
          <td colspan="2" align="center"><b>Novo Player Criado</b>: '.$newestPlayerHtml.'</td>
        </tr>
        <tr bgcolor='. $config['site']['darkborder'] .'>
          <td width="50%" align="center"><b>Top Level:</b> '.$topPlayerHtml.'</td>
          <td width="50%" align="center"><b>World Type:</b> '.$worldType.' PvP</td>
        </tr>
        <tr bgcolor='. $config['site']['lightborder'] .'>
          <td colspan="2" align="center"><b>Rates:</b> Exp Stages (<a href="?subtopic=serverinfo">ver tabela</a>) | <b>Skill:</b> '.$rateSkill.'x | <b>Magic:</b> '.$rateMagic.'x | <b>Loot:</b> '.$rateLoot.'x</td>
        </tr>
        <tr bgcolor='. $config['site']['darkborder'] .'>
          <td align="center"><b>Casas Vazias:</b> '.(int) $housesfree[0].'</td>
          <td align="center"><b>Casas Alugadas:</b> '.(int) $housesrented[0].'</td>
        </tr>
        <tr bgcolor='. $config['site']['lightborder'] .'>
          <td align="center"><b>Accounts Criadas:</b> '.(int) $accounts[0].'</td>
          <td align="center"><b>Players Criados:</b> '.(int) $players[0].'</td>
        </tr>
        <tr bgcolor='. $config['site']['darkborder'] .'>
          <td align="center"><b>Contas Banidas:</b> '.(int) $banned[0].'</td>
          <td align="center"><b>Guilds Fundadas:</b> '.(int) $guilds[0].'</td>
        </tr>
      </table>
    </td></tr>
	</table>
				<div class="endgame-strip-1412">
					<div class="endgame-strip-head">
						<strong>Conte&uacute;do &amp; Expans&otilde;es '.htmlspecialchars($config['server']['clientVersionStr'] ?? '14.12', ENT_QUOTES, 'UTF-8').' End-Game Dispon&iacute;veis</strong>
						<a href="?subtopic=updates">Ver Guia Completo &amp; Novidades &rarr;</a>
					</div>
					<div class="endgame-strip-grid">
						<a class="endgame-strip-card" href="?subtopic=updates#2026-12-21-sets-oficiais-cobra-lion-soulwar-eldritch-naga-primal-rottenblood">
							<img src="<?php echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('/images/items/39170.gif') : '/images/items/39170.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Rotten Blood" loading="lazy">
							<strong>Rotten Blood</strong>
							<span>Sanguine Lv 500-600</span>
						</a>
						<a class="endgame-strip-card" href="?subtopic=updates#2026-12-21-sets-oficiais-cobra-lion-soulwar-eldritch-naga-primal-rottenblood">
							<img src="<?php echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('/images/items/38768.gif') : '/images/items/38768.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Primal Ordeal" loading="lazy">
							<strong>Gnomprona</strong>
							<span>Set Primal Lv 400</span>
						</a>
						<a class="endgame-strip-card" href="?subtopic=updates#2026-12-21-sets-oficiais-cobra-lion-soulwar-eldritch-naga-primal-rottenblood">
							<img src="<?php echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('/images/items/37049.gif') : '/images/items/37049.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Soul War" loading="lazy">
							<strong>Soul War</strong>
							<span>Goshnar &amp; Taints</span>
						</a>
						<a class="endgame-strip-card" href="?subtopic=updates#2026-12-21-sets-oficiais-cobra-lion-soulwar-eldritch-naga-primal-rottenblood">
							<img src="<?php echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('/images/items/37481.gif') : '/images/items/37481.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Eldritch e Naga" loading="lazy">
							<strong>Eldritch &amp; Naga</strong>
							<span>WZ 7-9 &amp; Marapur</span>
						</a>
						<a class="endgame-strip-card" href="?subtopic=shopsystem">
							<img src="<?php echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('/images/items/39152.gif') : '/images/items/39152.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Loja 14.12" loading="lazy">
							<strong>Loja 14.12</strong>
							<span>112 Novos Itens</span>
						</a>
					</div>
				</div>
				<div class="home-quick-tiles">
					<a class="home-quick-tile" href="/index.php?subtopic=serverinfo">
						<img src="/images/home-serverinfo.jpg" alt="Informa&ccedil;&otilde;es do servidor">
						<span>Informa&ccedil;&otilde;es &amp; Rates</span>
					</a>
					<a class="home-quick-tile" href="/index.php?subtopic=updates">
						<img src="/images/home-quests.jpg" alt="Expans&otilde;es e Quests 14.12">
						<span>Expans&otilde;es 14.12</span>
					</a>
					<a class="home-quick-tile" href="/index.php?subtopic=worldevents">
						<img src="/images/home-events.jpg" alt="Eventos e Loteria">
						<span>Eventos &amp; Loteria</span>
					</a>
					<a class="home-quick-tile" href="/index.php?subtopic=downloads">
						<img src="/images/home-downloads.jpg" alt="Downloads Client 14.12">
						<span>Downloads 14.12</span>
					</a>
				</div>
				</div>
				</div>
            </div>
    <div class="Border_1" style="background-image: url('.$layout_name.'/images/content/border-1.gif);"></div>
    <div class="CornerWrapper-b"><div class="Corner-bl" style="background-image: url('.$layout_name.'/images/content/corner-bl.gif);"></div></div>
    <div class="CornerWrapper-b"><div class="Corner-br" style="background-image: url('.$layout_name.'/images/content/corner-br.gif);"></div></div>
    </div>
';
//Fim do featured Article

include_once __DIR__ . '/../config/updates_changelog.php';
$homeUpdatesCats = getServerUpdatesCategories();
$homeUpdatesFeed = getServerUpdatesFeed();
$homeFeaturedUpdates = array_slice($homeUpdatesFeed, 0, 2);
$homeHistoryUpdates = array_slice($homeUpdatesFeed, 2, 5);

$homeUpdatesHtml = '';
foreach ($homeFeaturedUpdates as $homeUpd) {
	$homeUpdatesHtml .= renderServerUpdateCard($homeUpd, $homeUpdatesCats, array(
		'compact' => true,
		'anchor_id' => false,
	));
}

$homeHistoryLinksHtml = '';
foreach ($homeHistoryUpdates as $histUpd) {
	$hCat = isset($homeUpdatesCats[$histUpd['category']]) ? $homeUpdatesCats[$histUpd['category']] : $homeUpdatesCats['sistema'];
	$hId = htmlspecialchars((string)$histUpd['id'], ENT_QUOTES, 'UTF-8');
	$homeHistoryLinksHtml .= '<li>
		<span class="su-date">' . formatServerUpdateDate($histUpd['date']) . '</span>
		<span class="su-badge" style="background:' . htmlspecialchars($hCat['color'], ENT_QUOTES, 'UTF-8') . ';">' . htmlspecialchars($hCat['label'], ENT_QUOTES, 'UTF-8') . '</span>
		<a href="?subtopic=updates#' . $hId . '">' . htmlspecialchars((string)$histUpd['title'], ENT_QUOTES, 'UTF-8') . '</a>
	</li>';
}

$homeCatPillsHtml = '';
foreach ($homeUpdatesCats as $cKey => $cMeta) {
	$homeCatPillsHtml .= '<a class="su-pill" href="?subtopic=updates&amp;cat=' . htmlspecialchars($cKey, ENT_QUOTES, 'UTF-8') . '">' . htmlspecialchars($cMeta['label'], ENT_QUOTES, 'UTF-8') . '</a>';
}

$homeBaseClasses = array(
	array('lin' => 'sorcerer', 'img' => './images/vocations/sorcerer.png', 'color' => '#b83b1d', 'name' => 'Sorcerer', 'promo' => 'Master Sorcerer', 'paths' => 'Inferno &bull; Void &bull; Tempest', 'isNew' => false),
	array('lin' => 'druid',    'img' => './images/vocations/druid.png',    'color' => '#2e7d32', 'name' => 'Druid',    'promo' => 'Elder Druid',     'paths' => 'Terra &bull; Frost',              'isNew' => false),
	array('lin' => 'paladin',  'img' => './images/vocations/paladin.png',  'color' => '#b78916', 'name' => 'Paladin',  'promo' => 'Royal Paladin',   'paths' => 'Holy &bull; Iron',                'isNew' => false),
	array('lin' => 'knight',   'img' => './images/vocations/knight.png',   'color' => '#a92222', 'name' => 'Knight',   'promo' => 'Elite Knight',    'paths' => 'Blood &bull; Templar',            'isNew' => false),
	array('lin' => 'monk',     'img' => './images/vocations/monk.png',     'color' => '#0284c7', 'name' => 'Monk',     'promo' => 'Exalted Monk',    'paths' => 'Storm &bull; Jade',               'isNew' => true)
);

$homeBaseHtml = '';
foreach($homeBaseClasses as $hbc)
{
	$bHref = 'index.php?subtopic=super_promotions&amp;lineage=' . htmlspecialchars($hbc['lin'], ENT_QUOTES, 'UTF-8');
	$newBadge = !empty($hbc['isNew']) ? '<span class="home-voc-new">NOVO</span>' : '';
	$homeBaseHtml .= '
		<a class="home-voc-item" href="' . $bHref . '" style="border-top:3px solid ' . htmlspecialchars($hbc['color'], ENT_QUOTES, 'UTF-8') . ';">
			' . $newBadge . '
			<div class="home-voc-sprite"><img src="' . htmlspecialchars($hbc['img'], ENT_QUOTES, 'UTF-8') . '" alt="' . htmlspecialchars($hbc['name'], ENT_QUOTES, 'UTF-8') . '" loading="lazy"></div>
			<div class="home-voc-title">' . htmlspecialchars($hbc['name'], ENT_QUOTES, 'UTF-8') . '</div>
			<div class="home-voc-promo">' . htmlspecialchars($hbc['promo'], ENT_QUOTES, 'UTF-8') . '</div>
			<div class="home-voc-paths" style="color:' . htmlspecialchars($hbc['color'], ENT_QUOTES, 'UTF-8') . ';">' . $hbc['paths'] . '</div>
		</a>';
}

$homeSuperClasses = array(
	array('id' => 11, 'lin' => 'sorcerer', 'tag' => 'MS', 'color' => '#b83b1d', 'name' => 'Inferno Sorcerer'),
	array('id' => 12, 'lin' => 'sorcerer', 'tag' => 'MS', 'color' => '#6b3fa0', 'name' => 'Void Sorcerer'),
	array('id' => 19, 'lin' => 'sorcerer', 'tag' => 'MS', 'color' => '#0ea5e9', 'name' => 'Tempest Sorcerer'),
	array('id' => 13, 'lin' => 'druid',    'tag' => 'ED', 'color' => '#2e7d32', 'name' => 'Terra Druid'),
	array('id' => 14, 'lin' => 'druid',    'tag' => 'ED', 'color' => '#0277bd', 'name' => 'Frost Druid'),
	array('id' => 15, 'lin' => 'paladin',  'tag' => 'RP', 'color' => '#b78916', 'name' => 'Holy Paladin'),
	array('id' => 16, 'lin' => 'paladin',  'tag' => 'RP', 'color' => '#795548', 'name' => 'Iron Paladin'),
	array('id' => 17, 'lin' => 'knight',   'tag' => 'EK', 'color' => '#a92222', 'name' => 'Blood Knight'),
	array('id' => 18, 'lin' => 'knight',   'tag' => 'EK', 'color' => '#455a64', 'name' => 'Templar Knight'),
	array('id' => 22, 'lin' => 'monk',     'tag' => 'EM', 'color' => '#0284c7', 'name' => 'Storm Monk'),
	array('id' => 23, 'lin' => 'monk',     'tag' => 'EM', 'color' => '#059669', 'name' => 'Jade Monk')
);

$homeCardsHtml = '';
foreach($homeSuperClasses as $hsc)
{
	$hid = (int)$hsc['id'];
	$hHref = 'index.php?subtopic=super_promotions&amp;lineage=' . htmlspecialchars($hsc['lin'], ENT_QUOTES, 'UTF-8') . '#class-' . $hid;
	$newTag = ($hid === 22 || $hid === 23) ? '<span class="home-sp-new">NOVO</span>' : '';
	$homeCardsHtml .= '
		<a class="home-sp-item" href="' . $hHref . '" style="border-top:3px solid ' . htmlspecialchars($hsc['color'], ENT_QUOTES, 'UTF-8') . ';" title="' . htmlspecialchars($hsc['name'], ENT_QUOTES, 'UTF-8') . '">
			<div class="home-sp-thumb">
				<img src="./images/super_promotions/class_art_' . $hid . '.jpg" alt="' . htmlspecialchars($hsc['name'], ENT_QUOTES, 'UTF-8') . '" loading="lazy">
				<span class="home-sp-tag" style="background:' . htmlspecialchars($hsc['color'], ENT_QUOTES, 'UTF-8') . ';">' . htmlspecialchars($hsc['tag'], ENT_QUOTES, 'UTF-8') . '</span>
				' . $newTag . '
			</div>
			<div class="home-sp-name">' . htmlspecialchars($hsc['name'], ENT_QUOTES, 'UTF-8') . '</div>
		</a>';
}

$news_content .= getServerUpdatesCssOnce() . '
<style>
.home-sp-wrap {
	font-family: Verdana, Arial, Helvetica, sans-serif;
	color: #3b2613;
}
.home-sp-lead {
	background: linear-gradient(135deg, #2d1b0e 0%, #52331a 55%, #231409 100%);
	border: 1px solid #9d7344;
	border-radius: 5px;
	padding: 13px 15px;
	color: #f3e4c8;
	margin-bottom: 10px;
	box-shadow: inset 0 1px 0 rgba(255, 226, 153, 0.14);
}
.home-sp-lead-title {
	font-size: 14px;
	font-weight: bold;
	color: #ffe299;
	margin: 0 0 5px 0;
}
.home-sp-lead-text {
	margin: 0;
	font-size: 11.5px;
	line-height: 1.55;
	color: #ead9b8;
}
.home-voc-grid {
	display: grid;
	grid-template-columns: repeat(5, 1fr);
	gap: 7px;
	margin-bottom: 10px;
}
.home-voc-item {
	position: relative;
	display: flex;
	flex-direction: column;
	align-items: center;
	background: linear-gradient(180deg, #fff8eb 0%, #f1e0c6 100%);
	border: 1px solid #a8865c;
	border-radius: 4px;
	padding: 7px 6px 6px 6px;
	text-decoration: none !important;
	color: #3b2514 !important;
	text-align: center;
	transition: transform 0.15s ease, box-shadow 0.15s ease;
}
.home-voc-item:hover {
	transform: translateY(-2px);
	box-shadow: 0 4px 10px rgba(45, 27, 14, 0.22);
}
.home-voc-new {
	position: absolute;
	top: 4px;
	right: 4px;
	background: #b83b1d;
	color: #fff6d6;
	font-size: 8.5px;
	font-weight: bold;
	padding: 1px 4px;
	border-radius: 2px;
	letter-spacing: 0.3px;
}
.home-voc-sprite {
	width: 48px;
	height: 52px;
	display: flex;
	align-items: center;
	justify-content: center;
	margin-bottom: 3px;
}
.home-voc-sprite img {
	max-width: 48px;
	max-height: 52px;
	object-fit: contain;
	display: block;
}
.home-voc-title {
	font-size: 11px;
	font-weight: bold;
	color: #3b2009;
	line-height: 1.2;
}
.home-voc-promo {
	font-size: 9.5px;
	color: #6b4e35;
	margin-top: 1px;
}
.home-voc-paths {
	font-size: 9.5px;
	font-weight: bold;
	margin-top: 3px;
}
.home-sp-subhead {
	font-size: 11px;
	font-weight: bold;
	color: #5a2800;
	margin: 2px 0 6px 0;
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	justify-content: space-between;
	gap: 6px;
}
.home-sp-grid {
	display: flex;
	flex-wrap: wrap;
	justify-content: center;
	gap: 7px;
	margin-bottom: 10px;
}
.home-sp-item {
	flex: 0 0 calc(16.666% - 6px);
	min-width: 96px;
	display: flex;
	flex-direction: column;
	background: #fbf2e3;
	border: 1px solid #a8865c;
	border-radius: 4px;
	overflow: hidden;
	text-decoration: none !important;
	color: #3b2514 !important;
	transition: transform 0.15s ease, box-shadow 0.15s ease;
}
.home-sp-item:hover {
	transform: translateY(-2px);
	box-shadow: 0 4px 10px rgba(45, 27, 14, 0.25);
}
.home-sp-thumb {
	position: relative;
	width: 100%;
	aspect-ratio: 3 / 4;
	background: #1a120c;
	overflow: hidden;
}
.home-sp-thumb img {
	width: 100%;
	height: 100%;
	object-fit: cover;
	object-position: top center;
	display: block;
}
.home-sp-tag {
	position: absolute;
	top: 4px;
	left: 4px;
	font-size: 9px;
	font-weight: bold;
	color: #fff;
	padding: 1px 4px;
	border-radius: 2px;
	letter-spacing: 0.3px;
}
.home-sp-new {
	position: absolute;
	top: 4px;
	right: 4px;
	font-size: 8.5px;
	font-weight: bold;
	background: #059669;
	color: #ecfdf5;
	padding: 1px 4px;
	border-radius: 2px;
	letter-spacing: 0.3px;
}
.home-sp-name {
	padding: 5px 4px;
	font-size: 10px;
	font-weight: bold;
	text-align: center;
	line-height: 1.2;
	color: #3b2009;
}
.home-sp-footer {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	justify-content: space-between;
	gap: 8px;
	font-size: 11px;
	color: #54381e;
}
.home-sp-actions {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	gap: 10px;
}
.home-sp-btn {
	display: inline-block;
	padding: 6px 13px;
	background: linear-gradient(180deg, #8c5a2b 0%, #5a381d 100%);
	border: 1px solid #c89b54;
	border-radius: 4px;
	color: #fff6dc !important;
	font-weight: bold;
	font-size: 11px;
	text-decoration: none !important;
}
.home-sp-btn:hover {
	filter: brightness(1.12);
}
.home-sp-sublink {
	color: #5a2800 !important;
	font-weight: bold;
	text-decoration: underline;
	font-size: 11px;
}
@media screen and (max-width: 960px) {
	.home-voc-grid { grid-template-columns: repeat(3, 1fr); }
	.home-sp-item { flex: 0 0 calc(33.333% - 5px); }
}
@media screen and (max-width: 520px) {
	.home-voc-grid { grid-template-columns: repeat(2, 1fr); }
	.home-sp-item { flex: 0 0 calc(50% - 4px); }
}
</style>
<div class="TableContainer" style="margin-top: 12px; margin-bottom: 14px;">
	<div class="Table1">
		<div class="CaptionContainer">
			<div class="CaptionInnerContainer">
				<div class="CaptionEdgeLeftTop" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></div>
				<div class="CaptionEdgeRightTop" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></div>
				<div class="CaptionBorderTop" style="background-image:url(' . $layout_name . '/images/content/table-headline-border.gif);"></div>
				<div class="CaptionVerticalLeft" style="background-image:url(' . $layout_name . '/images/content/box-frame-vertical.gif);"></div>
				<div class="Text">Personagens, Linhagens &amp; Os Onze Caminhos da Ascens&atilde;o</div>
				<div class="CaptionVerticalRight" style="background-image:url(' . $layout_name . '/images/content/box-frame-vertical.gif);"></div>
				<div class="CaptionBorderBottom" style="background-image:url(' . $layout_name . '/images/content/table-headline-border.gif);"></div>
				<div class="CaptionEdgeLeftBottom" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></div>
				<div class="CaptionEdgeRightBottom" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></div>
			</div>
		</div>
		<div class="InnerTableContainer">
			<div class="home-sp-wrap">
				<div class="home-sp-lead">
					<div class="home-sp-lead-title">Das cinco sendas primordiais aos onze tronos da Ascens&atilde;o</div>
					<p class="home-sp-lead-text">Cinco voca&ccedil;&otilde;es moldam o destino deste mundo &mdash; agora unidas pela disciplina marcial do <b>Monk</b>. Quando um her&oacute;i j&aacute; promovido alcan&ccedil;a o <b>N&iacute;vel 400+</b>, as chamas da <b>Torre da Ascens&atilde;o</b> sobre os muros de Thais aguardam por sua prova&ccedil;&atilde;o diante de <b>Archon Aurelius</b>. Quem triunfa na arena sagrada desperta uma das <b>11 Formas Lend&aacute;rias</b>, empunhando artes elementais e marciais puras, auras vivas e a sensibilidade para revelar os <b>Poderes Ocultos</b> selados em rel&iacute;quias antigas.</p>
				</div>
				<div class="home-voc-grid">' . $homeBaseHtml . '</div>
				<div class="home-sp-subhead">
					<span>Formas da Ascens&atilde;o (Lv. 400+) &mdash; Clique em qualquer retrato para explorar seu arsenal</span>
					<span style="font-weight:normal; color:#6b4e35;">Despertar Primordial (Lv. 550+) &amp; Despertar Astral (Lv. 700+)</span>
				</div>
				<div class="home-sp-grid">' . $homeCardsHtml . '</div>
				<div class="home-sp-footer">
					<span>5 Voca&ccedil;&otilde;es (Lv. 8+) &bull; 11 Super Classes (Lv. 400+) &bull; 76 Artes Lend&aacute;rias &bull; 657 Rel&iacute;quias com Poder Oculto</span>
					<div class="home-sp-actions">
						<a href="index.php?subtopic=accountmanagement" class="home-sp-sublink">Criar Personagem</a>
						<a href="index.php?subtopic=hidden_affinities" class="home-sp-sublink">Codex de Poderes Ocultos</a>
						<a href="index.php?subtopic=super_promotions" class="home-sp-btn">Explorar os Onze Caminhos &rarr;</a>
					</div>
				</div>
			</div>
		</div>
	</div>
</div>
<div class="TableContainer" style="margin-top: 12px; margin-bottom: 12px;">
	<div class="Table1">
		<div class="CaptionContainer">
			<div class="CaptionInnerContainer">
				<div class="CaptionEdgeLeftTop" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></div>
				<div class="CaptionEdgeRightTop" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></div>
				<div class="CaptionBorderTop" style="background-image:url(' . $layout_name . '/images/content/table-headline-border.gif);"></div>
				<div class="CaptionVerticalLeft" style="background-image:url(' . $layout_name . '/images/content/box-frame-vertical.gif);"></div>
				<div class="Text">Novidades &amp; Atualiza&ccedil;&otilde;es do Servidor</div>
				<div class="CaptionVerticalRight" style="background-image:url(' . $layout_name . '/images/content/box-frame-vertical.gif);"></div>
				<div class="CaptionBorderBottom" style="background-image:url(' . $layout_name . '/images/content/table-headline-border.gif);"></div>
				<div class="CaptionEdgeLeftBottom" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></div>
				<div class="CaptionEdgeRightBottom" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></div>
			</div>
		</div>
		<div class="InnerTableContainer">
			<div class="su-wrap">
				<div class="su-hero-bar">
					<div>
						<div class="su-hero-title">Fique por dentro de cada novidade importante do mundo!</div>
						<p class="su-hero-sub">Sempre que lan&ccedil;amos um sistema novo, conte&uacute;do relevante ou mudan&ccedil;a importante de balanceamento, postamos aqui com imagens e data no hist&oacute;rico.</p>
					</div>
					<div class="su-pill-row">
						' . $homeCatPillsHtml . '
						<a class="su-btn" href="index.php?subtopic=updates">Ver Hist&oacute;rico Completo (' . count($homeUpdatesFeed) . ') &rarr;</a>
					</div>
				</div>
				' . $homeUpdatesHtml . '
				<div class="su-history-strip">
					<div class="su-history-head">
						<strong>Atualiza&ccedil;&otilde;es Anteriores por Data</strong>
						<a href="index.php?subtopic=updates" style="font-size:11px; font-weight:bold; color:#5a2800;">Abrir Linha do Tempo Completa &rarr;</a>
					</div>
					<ul class="su-history-list">' . $homeHistoryLinksHtml . '</ul>
				</div>
			</div>
		</div>
	</div>
</div>
';
		
function replaceSmile($text, $smile)
{
    return $text;
}

function replaceAll($text, $smile)
{
    $rows = 0;
    while(stripos($text, '[code]') !== false && stripos($text, '[/code]') !== false )
    {
        $code = substr($text, stripos($text, '[code]')+6, stripos($text, '[/code]') - stripos($text, '[code]') - 6);
        if(!is_int($rows / 2)) { $bgcolor = 'ABED25'; } else { $bgcolor = '23ED25'; } $rows++;
        $text = str_ireplace('[code]'.$code.'[/code]', '<i>Code:</i><br /><table cellpadding="0" style="background-color: #'.$bgcolor.'; width: 480px; border-style: dotted; border-color: #CCCCCC; border-width: 2px"><tr><td>'.$code.'</td></tr></table>', $text);
    }
    $rows = 0;
    while(stripos($text, '[quote]') !== false && stripos($text, '[/quote]') !== false )
    {
        $quote = substr($text, stripos($text, '[quote]')+7, stripos($text, '[/quote]') - stripos($text, '[quote]') - 7);
        if(!is_int($rows / 2)) { $bgcolor = 'AAAAAA'; } else { $bgcolor = 'CCCCCC'; } $rows++;
        $text = str_ireplace('[quote]'.$quote.'[/quote]', '<table cellpadding="0" style="background-color: #'.$bgcolor.'; width: 480px; border-style: dotted; border-color: #007900; border-width: 2px"><tr><td>'.$quote.'</td></tr></table>', $text);
    }
    $rows = 0;
    while(stripos($text, '[url]') !== false && stripos($text, '[/url]') !== false )
    {
        $url = substr($text, stripos($text, '[url]')+5, stripos($text, '[/url]') - stripos($text, '[url]') - 5);
        $text = str_ireplace('[url]'.$url.'[/url]', '<a href="'.$url.'" target="_blank">'.$url.'</a>', $text);
    }
    while(stripos($text, '[player]') !== false && stripos($text, '[/player]') !== false )
    {
        $player = substr($text, stripos($text, '[player]')+8, stripos($text, '[/player]') - stripos($text, '[player]') - 8);
        $text = str_ireplace('[player]'.$player.'[/player]', '<a href="?subtopic=&name='.urlencode($player).'">'.$player.'</a>', $text);
    }
	 while(stripos($text, '[letter]') !== false && stripos($text, '[/letter]') !== false )
    {
        $letter = substr($text, stripos($text, '[letter]')+8, stripos($text, '[/letter]') - stripos($text, '[letter]') - 8);
        $text = str_ireplace('[letter]'.$letter.'[/letter]', '<img src="images/letters/letter_martel_'.$letter.'.gif">', $text);
    }
    while(stripos($text, '[img]') !== false && stripos($text, '[/img]') !== false )
    {
        $img = substr($text, stripos($text, '[img]')+5, stripos($text, '[/img]') - stripos($text, '[img]') - 5);
        $text = str_ireplace('[img]'.$img.'[/img]', '<img src="'.$img.'">', $text);
    }
    while(stripos($text, '[b]') !== false && stripos($text, '[/b]') !== false )
    {
        $b = substr($text, stripos($text, '[b]')+3, stripos($text, '[/b]') - stripos($text, '[b]') - 3);
        $text = str_ireplace('[b]'.$b.'[/b]', '<b>'.$b.'</b>', $text);
    }
    while(stripos($text, '[i]') !== false && stripos($text, '[/i]') !== false )
    {
        $i = substr($text, stripos($text, '[i]')+3, stripos($text, '[/i]') - stripos($text, '[i]') - 3);
        $text = str_ireplace('[i]'.$i.'[/i]', '<i>'.$i.'</i>', $text);
    }
    while(stripos($text, '[u]') !== false && stripos($text, '[/u]') !== false )
    {
        $u = substr($text, stripos($text, '[u]')+3, stripos($text, '[/u]') - stripos($text, '[u]') - 3);
        $text = str_ireplace('[u]'.$u.'[/u]', '<u>'.$u.'</u>', $text);
    }
    return replaceSmile($text, $smile);
}

function showPost($topic, $text, $smile)
{
    $text = nl2br($text);
    $post = '';
    if(!empty($topic))
        $post .= '<b>'.replaceSmile($topic, $smile).'</b>';
    $post .= replaceAll($text, $smile);
    return $post;
}

if($logged && $group_id_of_acc_logged >= $access_news && $action != 'newnews')
{
	$main_content .= '<font style="font-size: 16px; font-weight: bold; margin-left: 20px;">Adding News</font>';
	$main_content .= renderAddNewsForm($layout_name, $account_logged);
	$main_content .= '<hr/>';
}


    $last_threads = $SQL->query('SELECT ' . $SQL->tableName('players') . '.' . $SQL->fieldName('name') . ', ' . $SQL->tableName('z_forum') . '.' . $SQL->fieldName('post_text') . ', ' . $SQL->tableName('z_forum') . '.' . $SQL->fieldName('post_topic') . ', ' . $SQL->tableName('z_forum') . '.' . $SQL->fieldName('icon_id') . ', ' . $SQL->tableName('z_forum') . '.' . $SQL->fieldName('post_smile') . ', ' . $SQL->tableName('z_forum') . '.' . $SQL->fieldName('id') . ', ' . $SQL->tableName('z_forum') . '.' . $SQL->fieldName('replies') . ', ' . $SQL->tableName('z_forum') . '.' . $SQL->fieldName('post_date') . ' FROM ' . $SQL->tableName('z_forum') . ' LEFT JOIN ' . $SQL->tableName('players') . ' ON ' . $SQL->tableName('players') . '.' . $SQL->fieldName('id') . ' = ' . $SQL->tableName('z_forum') . '.' . $SQL->fieldName('author_guid') . ' WHERE ' . $SQL->tableName('z_forum') . '.' . $SQL->fieldName('section') . ' = 1 AND ' . $SQL->tableName('z_forum') . '.' . $SQL->fieldName('first_post') . ' = ' . $SQL->tableName('z_forum') . '.' . $SQL->fieldName('id') . ' ORDER BY ' . $SQL->tableName('z_forum') . '.' . $SQL->fieldName('last_post') . ' DESC LIMIT ' . $config['site']['news_limit'])->fetchAll();
	
	//Here start news
    if(isset($last_threads[0]))
    {
        foreach($last_threads as $thread)
        {
            $main_content .= '
				<div class="NewsHeadline">
					<div class="NewsHeadlineBackground" style="background-image:url('.$layout_name.'/images/news/newsheadline_background.gif)">
						<img src="'.$layout_name.'/images/news/icons/newsicon_'.$thread['icon_id'].'.gif" class="NewsHeadlineIcon" alt=\'\' />
						<div class="NewsHeadlineDate">'.date('d M Y', $thread['post_date']).' -</div>
    					<div class="NewsHeadlineText">'.htmlspecialchars($thread['post_topic']).'</div>
					</div>
				</div>
				<table style=\'clear:both\' border=0 cellpadding=0 cellspacing=0 width=\'100%\'>
				<tr>';
            $main_content .= '
				<td style=\'padding-left:10px;padding-right:10px;\' >' . showPost('', $thread['post_text'], $thread['post_smile']) . '<br><p align="right"><a href="?subtopic=forum&action=show_thread&id=' . $thread['id'] . '">» Comment on this news</a></p></td>';
        
			$main_content .= '
				<td>
					<img src="'.$layout_name.'/images/general/blank.gif" width=10 height=1 border=0 alt=\'\' />
				</td>
			</tr>
		</table><br />';
		}
    }
    else
        $main_content .= '<h3>No news. Go forum and make new thread on board News.</h3>';