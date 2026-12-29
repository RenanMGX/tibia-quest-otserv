<?php
if(!defined('INITIALIZED'))
    exit;

$activeSeasonalEvent = class_exists('SeasonalEvents') ? SeasonalEvents::getActiveEvent($SQL) : null;
$seasonalBodyClass = $activeSeasonalEvent ? 'seasonal-theme-' . htmlspecialchars($activeSeasonalEvent['info']['key'], ENT_QUOTES, 'UTF-8') : '';
$siteClientVersion = htmlspecialchars((string) ($config['server']['clientVersionStr'] ?? '14.12'), ENT_QUOTES, 'UTF-8');
$siteServerName = htmlspecialchars((string) ($config['server']['serverName'] ?? ($config['site']['serverName'] ?? 'OTServer')), ENT_QUOTES, 'UTF-8');
$isSiteOnline = isset($config['status']['serverStatus_online']) && (int) $config['status']['serverStatus_online'] === 1;
$sitePlayersOnline = $isSiteOnline && isset($config['status']['serverStatus_players']) ? (int) $config['status']['serverStatus_players'] : 0;
// 'worlds' só é definido em instalações com mais de um mundo; sem ele, o site aponta para o mundo 0.
$siteHasMultipleWorlds = is_array($config['site']['worlds'] ?? null) && count($config['site']['worlds']) > 1;
$siteWhoIsOnlineHref = $siteHasMultipleWorlds ? 'index.php?subtopic=whoisonline' : 'index.php?subtopic=whoisonline&world=0';
?>
<head>
  <title><?PHP echo htmlspecialchars((string) $title, ENT_QUOTES, 'UTF-8'); ?> - <?PHP echo $siteServerName; ?> <?PHP echo $siteClientVersion; ?></title>
  <meta name="description" content="<?PHP echo $siteServerName; ?> <?PHP echo $siteClientVersion; ?> — Servidor OTServer Global com Soul War, Primal Ordeal, Rotten Blood, Super Promoções e WebClient integrado. <?PHP echo htmlspecialchars($config['site']['serverUrl'], ENT_QUOTES, 'UTF-8'); ?>" />
  <meta name="author" content="<?PHP echo $siteServerName; ?>" />
  <meta http-equiv="content-language" content="pt-br" />
  <meta http-equiv="content-type" content="text/html; charset=UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <meta name="robots" content="index, follow" />
<?php
$seoBaseUrl = rtrim((string) ($config['site']['serverUrl'] ?? ''), '/');
if ($seoBaseUrl !== '') {
    $seoSubtopic = isset($_REQUEST['subtopic']) ? preg_replace('/[^a-zA-Z0-9_-]/', '', (string) $_REQUEST['subtopic']) : '';
    $seoCanonical = $seoSubtopic !== '' && $seoSubtopic !== 'latestnews'
        ? $seoBaseUrl . '/?subtopic=' . $seoSubtopic
        : $seoBaseUrl . '/';
    echo '  <link rel="canonical" href="' . htmlspecialchars($seoCanonical, ENT_QUOTES, 'UTF-8') . '" />' . "\n";
}
$googleVerify = trim((string) ($config['site']['google_site_verification'] ?? ''));
if ($googleVerify !== '' && substr($googleVerify, -5) !== '.html') {
    echo '  <meta name="google-site-verification" content="' . htmlspecialchars($googleVerify, ENT_QUOTES, 'UTF-8') . '" />' . "\n";
}
$googleAnalyticsId = trim((string) ($config['site']['google_analytics_id'] ?? ''));
if ($googleAnalyticsId !== '') {
    $gaIdEscaped = htmlspecialchars($googleAnalyticsId, ENT_QUOTES, 'UTF-8');
    echo '  <script async src="https://www.googletagmanager.com/gtag/js?id=' . $gaIdEscaped . '"></script>' . "\n";
    echo '  <script>window.dataLayer = window.dataLayer || []; function gtag(){dataLayer.push(arguments);} gtag(\'js\', new Date()); gtag(\'config\', \'' . $gaIdEscaped . '\');</script>' . "\n";
}
?>
  <meta name="keywords" content="<?PHP echo $siteServerName; ?>, Tibia <?PHP echo $siteClientVersion; ?>, OTServer <?PHP echo $siteClientVersion; ?>, Rotten Blood, Soul War, Primal Ordeal, Sanguine, WebClient, MMORPG, Tibia Global" />
  <link rel="shortcut icon" href="<?PHP echo $layout_name; ?>/images/general/favicon.ico" type="image/x-icon">
  <link rel="icon" href="favicon.ico" type="image/x-icon" />
  <?PHP echo $layout_header; ?>
  <link href="<?PHP echo $layout_name; ?>/basic.css?v=20261221-1412c" rel="stylesheet" type="text/css">
  <link href="<?PHP echo $layout_name; ?>/mobile.css?v=20261221-1412c" rel="stylesheet" type="text/css" media="screen and (max-width: 960px)">
  <link href="<?PHP echo $layout_name; ?>/seasonal.css?v=20261221-1412c" rel="stylesheet" type="text/css">
  <script type='text/javascript'> var IMAGES=0; IMAGES='<?PHP echo $layout_name; ?>/images'; var g_FormField='';  var LINK_ACCOUNT=0; LINK_ACCOUNT='';</script>
  <script type="text/javascript" src="<?PHP echo $layout_name; ?>/initialize.js?v=20261221c"></script>
  <script src="//ajax.googleapis.com/ajax/libs/angularjs/1.2.25/angular.min.js"></script>
 <style type="text/css">
body,input
    {
    font-family:"Trebuchet ms",arial;font-size:0.9em;
    color:#333;
    }
.spoiler
    {
    border:0px solid #ddd;
    padding:0px;
    }
.spoiler .inner
    {
    border:0px solid #eee;
    padding:3px;margin:3px;
    }
    </style>
    <script type="text/javascript">
function showSpoiler(obj)
    {
    var inner = obj.parentNode.getElementsByTagName("div")[0];
    if (inner.style.display == "none")
        inner.style.display = "";
    else
        inner.style.display = "none";
    }
    </script>
</head>
<body class="ot-theme-1412 <?PHP echo $seasonalBodyClass; ?>" onBeforeUnLoad="SaveMenu();" onUnload="SaveMenu();">

<script src="https://code.jquery.com/jquery-2.2.3.min.js" integrity="sha256-a23g1Nt4dtEYOj7bR+vTu7+T8VP13humZFBJNIYoEJo=" crossorigin="anonymous"></script>
<script type="text/javascript" src="<?PHP echo $layout_name; ?>/shop.js?v=20261221c"></script>
<a name="top"></a>
<header id="TopBar1412" role="banner">
  <div class="topbar-1412-inner">
    <div class="topbar-1412-left">
      <a class="topbar-1412-brand" href="index.php?subtopic=latestnews">
        <span class="topbar-1412-title"><?PHP echo $siteServerName; ?></span>
        <span class="topbar-1412-ver"><?PHP echo $siteClientVersion; ?></span>
      </a>
      <a id="TopBar1412Status" class="topbar-1412-status <?PHP echo $isSiteOnline ? 'is-online' : 'is-offline'; ?>" href="<?PHP echo $siteWhoIsOnlineHref; ?>">
        <span class="topbar-1412-dot"></span>
        <span class="topbar-1412-status-text"><?PHP echo $isSiteOnline ? ('ONLINE &bull; ' . $sitePlayersOnline . ' Jogadores') : 'OFFLINE'; ?></span>
      </a>
    </div>
    <nav class="topbar-1412-nav" aria-label="Navegação rápida">
      <a href="index.php?subtopic=latestnews">In&iacute;cio</a>
      <a href="index.php?subtopic=updates">Novidades</a>
      <a href="index.php?subtopic=highscores">Ranking</a>
      <a href="index.php?subtopic=shopsystem">Loja 14.12</a>
      <a href="index.php?subtopic=super_promotions">Super Promo&ccedil;&otilde;es</a>
      <a href="index.php?subtopic=downloads">Downloads</a>
    </nav>
    <div class="topbar-1412-actions">
      <?PHP if ($logged): ?>
        <a class="topbar-1412-link" href="index.php?subtopic=accountmanagement">Minha Conta</a>
      <?PHP else: ?>
        <a class="topbar-1412-link" href="index.php?subtopic=createaccount">Criar Conta</a>
        <a class="topbar-1412-link" href="index.php?subtopic=accountmanagement">Entrar</a>
      <?PHP endif; ?>
      <a <?PHP echo $isSiteOnline ? 'href="/play/" target="_blank" rel="noopener"' : 'aria-disabled="true"'; ?> class="tibia-play-btn tibia-play-btn--topbar<?PHP echo $isSiteOnline ? '' : ' is-disabled'; ?>" data-webclient-btn="1" data-play-href="/play/" data-online-label="Jogar Web" data-offline-label="Offline" title="<?PHP echo $isSiteOnline ? 'Jogar direto pelo navegador' : 'Servidor offline no momento'; ?>"><span class="tibia-play-btn-icon">&#9654;</span><span class="tibia-play-btn-label"><?PHP echo $isSiteOnline ? 'Jogar Web' : 'Offline'; ?></span></a>
    </div>
  </div>
</header>
<div id="HeaderArtworkDiv" style="background-image:url(<?PHP echo $layout_name; ?>/images/header/background-artwork-1412.jpg);"></div>
<div id="Bodycontainer">
<div id="MobileHeader">
  <?PHP $isWebClientServerOnline = $isSiteOnline; ?>
  <button type="button" id="MobileMenuToggle" aria-expanded="false" aria-controls="MenuColumn" onclick="toggleMobileMenu()">&#9776; Menu</button>
  <a id="MobileBrand" href="index.php?subtopic=latestnews"><?PHP echo $siteServerName; ?> <span class="mobile-ver-pill"><?PHP echo $siteClientVersion; ?></span></a>
  <a <?PHP echo $isWebClientServerOnline ? 'href="/play/" target="_blank" rel="noopener"' : 'aria-disabled="true"'; ?> class="tibia-play-btn tibia-play-btn--mobile<?PHP echo $isWebClientServerOnline ? '' : ' is-disabled'; ?>" data-webclient-btn="1" data-play-href="/play/" data-online-label="Jogar" data-offline-label="Offline" title="<?PHP echo $isWebClientServerOnline ? 'Jogar direto pelo navegador' : 'Servidor offline no momento'; ?>"><span class="tibia-play-btn-icon">&#9654;</span><span class="tibia-play-btn-label"><?PHP echo $isWebClientServerOnline ? 'Jogar' : 'Offline'; ?></span></a>
  <?PHP
    $mobileOnlineHref = $siteWhoIsOnlineHref;
  ?>
  <a id="MobileOnlineBadge" href="<?PHP echo $mobileOnlineHref; ?>">
    <?PHP
      if($config['status']['serverStatus_online'] == 1)
        echo (int)$config['status']['serverStatus_players'] . ' Online';
      else
        echo '<span style="color:#ff5555;">OFFLINE</span>';
    ?>
  </a>
</div>
<div id="ContentRow">
<div id="MenuColumn">
<div id="LeftArtwork">
<img src="<?PHP echo $layout_name; ?>/images/header/tibia-logo-artwork-top.gif" alt="logoartwork" name="TibiaLogoArtworkTop" id="TibiaLogoArtworkTop" onClick="window.location = 'index.php?subtopic=latestnews';" />
</div>
<div id="Loginbox" >
<div id="LoginTop" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/general/box-top.gif)" ></div>
<div id="BorderLeft" class="LoginBorder" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/general/chain.gif)" ></div>
<div id="LoginButtonContainer" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/loginbox/loginbox-textfield-background.gif)" >
<div id="PlayNowContainer" ><form class="MediumButtonForm" action="?subtopic=accountmanagement" method="post" ><input type="hidden" name="page" value="overview" ><div class="MediumButtonBackground" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/buttons/mediumbutton.gif)" onMouseOver="MouseOverMediumButton(this);" onMouseOut="MouseOutMediumButton(this);" ><div class="MediumButtonOver" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/buttons/mediumbutton-over.gif)" onMouseOver="MouseOverMediumButton(this);" onMouseOut="MouseOutMediumButton(this);" ></div><input class="MediumButtonText" type="image" name="Play Now" alt="Play Now" src="<?PHP echo "$layout_name"; ?>/images/buttons/mediumbutton_playnow.png" /></div></form></div>
</div>
<div class="Loginstatus" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/loginbox/loginbox-textfield-background.gif)" >
<div id="LoginstatusText_1" onClick="LoginstatusTextAction(this);" onMouseOver="MouseOverLoginBoxText(this);" onMouseOut="MouseOutLoginBoxText(this);" ><div id="LoginstatusText_1_1" name="LoginstatusText_1" class="LoginstatusText" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/loginbox/loginbox-font-create-account.gif)" ></div><div id="LoginstatusText_2" class="LoginstatusText" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/loginbox/loginbox-font-create-account-over.gif)" ></div></div>        <div id="ButtonText" ></div>
</div>
<div id="BorderRight" class="LoginBorder" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/general/chain.gif)" ></div>
<div id="LoginBottom" class="Loginstatus" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/general/box-bottom.gif)" ></div>
</div>
<div id="WebClientBox">
  <div id="WebClientTop" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/general/box-top.gif);"></div>
  <div id="WebClientBorderLeft" class="WebClientBorder" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/general/chain.gif);"></div>
  <div id="WebClientInner" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/loginbox/loginbox-textfield-background.gif);">
    <a <?PHP echo $isWebClientServerOnline ? 'href="/play/" target="_blank" rel="noopener"' : 'aria-disabled="true"'; ?> class="tibia-play-btn tibia-play-btn--sidebar<?PHP echo $isWebClientServerOnline ? '' : ' is-disabled'; ?>" data-webclient-btn="1" data-play-href="/play/" data-online-label="Jogar Web" data-offline-label="Offline" title="<?PHP echo $isWebClientServerOnline ? 'Jogar direto pelo navegador sem download' : 'Servidor offline no momento'; ?>">
      <span class="tibia-play-btn-icon">&#9654;</span>
      <span class="tibia-play-btn-label"><?PHP echo $isWebClientServerOnline ? 'Jogar Web' : 'Offline'; ?></span>
    </a>
    <div class="WebClientSubtext" data-webclient-note="1" data-online-text="Client <?PHP echo $siteClientVersion; ?> &bull; Sem Download" data-offline-text="Servidor Offline"><?PHP echo $isWebClientServerOnline ? ('Client ' . $siteClientVersion . ' &bull; Sem Download') : 'Servidor Offline'; ?></div>
  </div>
  <div id="WebClientBorderRight" class="WebClientBorder" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/general/chain.gif);"></div>
  <div id="WebClientBottom" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/general/box-bottom.gif);"></div>
</div>
<div id="SocialLinkup" class="Submenu">
  <a href="?subtopic=updates">
    <div id="submenu_updates_quick" class="Submenuitem quick-nav-1412" onmouseover="MouseOverSubmenuItem(this)" onmouseout="MouseOutSubmenuItem(this)">
      <div class="LeftChain" style="background-image:url(./layouts/tibiacom/images/general/chain.gif);"></div>
      <div class="SubmenuitemLabel" style="padding-left: 12px; color: #ffd56b;">Expans&otilde;es <?PHP echo $siteClientVersion; ?></div>
      <div class="RightChain" style="background-image:url(./layouts/tibiacom/images/general/chain.gif);"></div>
    </div>
  </a>
  <a href="?subtopic=help_commands">
    <div id="submenu_commands_quick" class="Submenuitem quick-nav-1412" onmouseover="MouseOverSubmenuItem(this)" onmouseout="MouseOutSubmenuItem(this)">
      <div class="LeftChain" style="background-image:url(./layouts/tibiacom/images/general/chain.gif);"></div>
      <img class="SocialLinkupLogo" src="./layouts/tibiacom/images/help.png" alt="Comandos">
      <div class="SubmenuitemLabel">Comandos (!)</div>
      <div class="RightChain" style="background-image:url(./layouts/tibiacom/images/general/chain.gif);"></div>
    </div>
  </a>
  <a href="https://tibiawiki.com.br/" target="_blank" rel="noopener">
    <div id="submenu_tibiawiki" class="Submenuitem quick-nav-1412" onmouseover="MouseOverSubmenuItem(this)" onmouseout="MouseOutSubmenuItem(this)">
      <div class="LeftChain" style="background-image:url(./layouts/tibiacom/images/general/chain.gif);"></div>
      <div class="SubmenuitemLabel" style="padding-left: 12px;">Tibia Wiki BR</div>
      <div class="RightChain" style="background-image:url(./layouts/tibiacom/images/general/chain.gif);"></div>
    </div>
  </a>
</div>
<div id='Menu'>
<div id='MenuTop' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/general/box-top.gif);'></div>
<div id='news' class='menuitem'>
<span onClick="MenuItemAction('news')">
  <div class='MenuButton' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/menu/button-background.gif);'>
    <div onMouseOver='MouseOverMenuItem(this);' onMouseOut='MouseOutMenuItem(this);'><div class='Button' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/menu/button-background-over.gif);'></div>
      <span id='news_Lights' class='Lights'>
        <div class='light_lu' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/menu/green-light.gif);'></div>
        <div class='light_ld' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/menu/green-light.gif);'></div>
        <div class='light_ru' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/menu/green-light.gif);'></div>
      </span>
      <div id='news_Icon' class='Icon' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/menu/icon-news.gif);'></div>
      <div id='news_Label' class='Label' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/menu/label-news.gif);'></div>
      <div id='news_Extend' class='Extend' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/general/plus.gif);'></div>
    </div>
  </div>
</span>
<div id='news_Submenu' class='Submenu'>
<a href='index.php?subtopic=latestnews'>
  <div id='submenu_latestnews' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_latestnews' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Latest News</div>
    <div class='RightChain' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=updates'>
  <div id='submenu_updates' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_updates' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="#ffd56b">Novidades &amp; Hist&oacute;rico</font></div>
    <div class='RightChain' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=archive'>
  <div id='submenu_archive' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_archive' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>News Archive</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=castsystem'>
  <div id='submenu_castsystem' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_archive' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Cast System</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
</div>
</div>

<div id='account' class='menuitem'>
<span onClick="MenuItemAction('account')">
  <div class='MenuButton' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/button-background.gif);'>
    <div onMouseOver='MouseOverMenuItem(this);' onMouseOut='MouseOutMenuItem(this);'><div class='Button' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/button-background-over.gif);'></div>
      <span id='account_Lights' class='Lights'>
        <div class='light_lu' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/green-light.gif);'></div>
        <div class='light_ld' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/green-light.gif);'></div>
        <div class='light_ru' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/green-light.gif);'></div>
      </span>
      <div id='account_Icon' class='Icon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-account.gif);'></div>
      <div id='account_Label' class='Label' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/label-account.gif);'></div>
      <div id='account_Extend' class='Extend' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/plus.gif);'></div>
    </div>
  </div>
</span>
<div id='account_Submenu' class='Submenu'>
<a href='?subtopic=accountmanagement'>
  <div id='submenu_accountmanagement' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_accountmanagement' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Account Management</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<?PHP if($logged && $group_id_of_acc_logged >= $config['site']['access_admin_panel']): ?><a href="?subtopic=adminpanel&admin_module=dashboard">
  <div id='submenu_admin_panel' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_admin_panel' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Admin Panel</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<?PHP endif; ?>
<a href='?subtopic=createaccount'>
  <div id='submenu_createaccount' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_createaccount' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Create Account</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=downloads'>
  <div id='submenu_downloads' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_downloads' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Downloads</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=lostaccount'>
  <div id='submenu_lostaccount' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_lostaccount' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Lost Account?</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
</div>
</div>

<div id='community' class='menuitem'>
<span onClick="MenuItemAction('community')">
  <div class='MenuButton' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/button-background.gif);'>
    <div onMouseOver='MouseOverMenuItem(this);' onMouseOut='MouseOutMenuItem(this);'><div class='Button' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/button-background-over.gif);'></div>
      <span id='community_Lights' class='Lights'>
        <div class='light_lu' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/green-light.gif);'></div>
        <div class='light_ld' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/green-light.gif);'></div>
        <div class='light_ru' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/green-light.gif);'></div>
      </span>
      <div id='community_Icon' class='Icon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-community.gif);'></div>
      <div id='community_Label' class='Label' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/label-community.gif);'></div>
      <div id='community_Extend' class='Extend' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/plus.gif);'></div>

    </div>
  </div>
</span>
<div id='community_Submenu' class='Submenu'>
<a href='?subtopic=characters'>
  <div id='submenu_characters' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_characters' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Characters</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>

  </div>
</a>
<a href='?subtopic=whoisonline'>
  <div id='submenu_whoisonline' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_whoisonline' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Who Is Online?</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=highscores'>
  <div id='submenu_highscores' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_highscores' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Highscores</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=rookgaard'>
  <div id='submenu_rookgaard' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_rookgaard' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Rookgaard Rank</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=houses'>
  <div id='submenu_houses' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_houses' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Houses</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=fraggers'>
  <div id='submenu_fraggers' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_fraggers' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Top Fraggers</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=killstatistics'>
  <div id='submenu_killstatistics' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_killstatistics' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Last Kills</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=guilds'>
  <div id='submenu_guilds' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>

    <div id='ActiveSubmenuItemIcon_guilds' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Guilds</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<a href='index.php?subtopic=wars'>
  <div id='submenu_wars' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/general/chain.gif);'></div>

    <div id='ActiveSubmenuItemIcon_wars' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel' style="color: red;">Guild War</div>
    <div class='RightChain' style='background-image:url(<?PHP echo "$layout_name"; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<a href='index.php?subtopic=warantientrosa'>
  <div id='submenu_warantientrosa' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>

    <div id='ActiveSubmenuItemIcon_warantientrosa' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="yellow">War Anti-Entrosa</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=team'>
  <div id='submenu_team' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_team' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Equipe Oficial</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=help_commands'>
  <div id='submenu_help_commands' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_help_commands' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Comandos do Servidor</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
</div>
</div>

<?PHP
echo "<div id='forum' class='menuitem'>
         <span onClick=\"MenuItemAction('forum')\">
	 <div class='MenuButton' style='background-image:url(".$layout_name."/images/menu/button-background.gif);'>
	     <div onMouseOver='MouseOverMenuItem(this);' onMouseOut='MouseOutMenuItem(this);'><div class='Button' style='background-image:url(".$layout_name."/images/menu/button-background-over.gif);'></div>
               <span id='forum_Lights' class='Lights'>
                <div class='light_lu' style='background-image:url(".$layout_name."/images/menu/green-light.gif);'></div>
                <div class='light_ld' style='background-image:url(".$layout_name."/images/menu/green-light.gif);'></div>
                <div class='light_ru' style='background-image:url(".$layout_name."/images/menu/green-light.gif);'></div>
               </span>
               <div id='forum_Icon' class='Icon' style='background-image:url(".$layout_name."/images/menu/icon-forum.gif);'></div>
               <div id='forum_Label' class='Label' style='background-image:url(".$layout_name."/images/menu/label-forum.gif);'></div>
               <div id='forum_Extend' class='Extend' style='background-image:url(".$layout_name."/images/general/plus.gif);'></div>
             </div>
           </div>
          </span>
       <div id='forum_Submenu' class='Submenu'>
          <a href='?subtopic=forum'>
           <div id='submenu_forum' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
             <div class='LeftChain' style='background-image:url(".$layout_name."/images/general/chain.gif);'></div>
             <div id='ActiveSubmenuItemIcon_forum' class='ActiveSubmenuItemIcon' style='background-image:url(".$layout_name."/images/menu/icon-activesubmenu.gif);'></div>
             <div class='SubmenuitemLabel'>Server Forum</div>
             <div class='RightChain' style='background-image:url(".$layout_name."/images/general/chain.gif);'></div>
           </div>
          </a>
        </div>
       </div>";
?>

<div id='library' class='menuitem'>
<span onClick="MenuItemAction('library')">
  <div class='MenuButton' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/button-background.gif);'>
    <div onMouseOver='MouseOverMenuItem(this);' onMouseOut='MouseOutMenuItem(this);'><div class='Button' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/button-background-over.gif);'></div>
      <span id='library_Lights' class='Lights'>
        <div class='light_lu' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/green-light.gif);'></div>
        <div class='light_ld' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/green-light.gif);'></div>
        <div class='light_ru' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/green-light.gif);'></div>
      </span>
      <div id='library_Icon' class='Icon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-library.gif);'></div>
      <div id='library_Label' class='Label' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/label-library.gif);'></div>
      <div id='library_Extend' class='Extend' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/plus.gif);'></div>
    </div>
  </div>
</span>
<div id='library_Submenu' class='Submenu'>
<?PHP
if($config['site']['serverinfo_page'])
echo "<a href='?subtopic=serverinfo'>
  <div id='submenu_serverinfo' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(".$layout_name."/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_serverinfo' class='ActiveSubmenuItemIcon' style='background-image:url(".$layout_name."/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Server Info</div>
    <div class='RightChain' style='background-image:url(".$layout_name."/images/general/chain.gif);'></div>
  </div>
</a>";
?>
<a href='?subtopic=raids'>
  <div id='submenu_raids' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_raids' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="yellow">Raids</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=reward'>
  <div id='submenu_reward' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_reward' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="yellow">Reward System</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=autoloot'>
  <div id='submenu_autoloot' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_autoloot' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="yellow">AutoLoot</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=huntanalyser'>
  <div id='submenu_huntanalyser' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_huntanalyser' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="yellow">Hunt Analyser</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=dailyreward'>
  <div id='submenu_dailyreward' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_dailyreward' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="yellow">Daily Reward</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=tasks'>
  <div id='submenu_tasks' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_tasks' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="yellow">Task System</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=contracts'>
  <div id='submenu_contracts' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_contracts' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="yellow">Contratos (!contratos)</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=partyfinder'>
  <div id='submenu_partyfinder' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_partyfinder' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="yellow">Party Finder</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=mastery'>
  <div id='submenu_mastery' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_mastery' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="yellow">Maestria (!points)</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=super_promotions'>
  <div id='submenu_super_promotions' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_super_promotions' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="#ffd56b">Super Promoções</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=hidden_affinities'>
  <div id='submenu_hidden_affinities' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_hidden_affinities' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="#fde68a">Poderes Ocultos (Itens)</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=umbral'>
  <div id='submenu_umbral' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_umbral' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Umbral Creation</div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=experiencetable'>
  <div id='submenu_experiencetable' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_experiencetable' class='ActiveSubmenuItemIcon' style='background-image:url(<?PHP echo $layout_name; ?>/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Experience Table</div>
    <div class='RightChain' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/chain.gif);'></div>
  </div>
</a>
</div>
</div>
<div id='events' class='menuitem'>
<span onClick="MenuItemAction('events')">
  <div class='MenuButton' style='background-image:url(./layouts/tibiacom/images/menu/button-background.gif);'>
    <div onMouseOver='MouseOverMenuItem(this);' onMouseOut='MouseOutMenuItem(this);'><div class='Button' style='background-image:url(./layouts/tibiacom/images/menu/button-background-over.gif);'></div>
      <span id='events_Lights' class='Lights'>
        <div class='light_lu' style='background-image:url(./layouts/tibiacom/images/menu/green-light.gif);'></div>
        <div class='light_ld' style='background-image:url(./layouts/tibiacom/images/menu/green-light.gif);'></div>
        <div class='light_ru' style='background-image:url(./layouts/tibiacom/images/menu/green-light.gif);'></div>
      </span>
      <div id='events_Icon' class='Icon' style='background-image:url(./layouts/tibiacom/images/menu/bicon-events.gif);'></div>
      <div id='events_Label' class='Label' style='background-image:url(./layouts/tibiacom/images/menu/label-events.gif);'></div>
      <div id='events_Extend' class='Extend' style='background-image:url(./layouts/tibiacom/images/general/plus.gif);'></div>
    
	</div>
  </div>
</span>
<div id='events_Submenu' class='Submenu'>
<a href='?subtopic=battlefield'>
  <div id='submenu_battlefield' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_battlefield' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="White">Battlefield</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=laststandindevent'>
  <div id='submenu_laststandindevent' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_battlefield' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="White">Last Standing Event</font> </div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=capturetheflag'>
  <div id='submenu_capturetheflag' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_CapturetheFlag' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="White">Capture the Flag</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=zombie'>
  <div id='submenu_zombie' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_battlefield' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="White">Zombie</font> </div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=eventshop'>
  <div id='submenu_eventshop' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_eventshop' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Events Shop</div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=worldevents'>
  <div id='submenu_worldevents' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_worldevents' class='ActiveSubmenuItemIcon' style='background-image:url(./layouts/tibiacom/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><font color="yellow">Loteria &amp; Happy Hour</font></div>
    <div class='RightChain' style='background-image:url(./layouts/tibiacom/images/general/chain.gif);'></div>
  </div>
</a>
</div>
</div>

<?PHP
if($config['site']['shop_system'])
{
echo "<div id='shops' class='menuitem'>
<span onClick=\"MenuItemAction('shops')\">
  <div class='MenuButton' style='background-image:url(".$layout_name."/images/menu/button-background.gif);'>
    <div onMouseOver='MouseOverMenuItem(this);' onMouseOut='MouseOutMenuItem(this);'><div class='Button' style='background-image:url(".$layout_name."/images/menu/button-background-over.gif);'></div>
      <span id='shops_Lights' class='Lights'>
        <div class='light_lu' style='background-image:url(".$layout_name."/images/menu/green-light.gif);'></div>
        <div class='light_ld' style='background-image:url(".$layout_name."/images/menu/green-light.gif);'></div>
        <div class='light_ru' style='background-image:url(".$layout_name."/images/menu/green-light.gif);'></div>
      </span>
      <div id='shops_Icon' class='Icon' style='background-image:url(".$layout_name."/images/menu/icon-shops.gif);'></div>
      <div id='shops_Label' class='Label' style='background-image:url(".$layout_name."/images/menu/label-shops.gif);'></div>
      <div id='shops_Extend' class='Extend' style='background-image:url(".$layout_name."/images/general/plus.gif);'></div>
    </div>
  </div>
</span>
</div>
<div id='shops_Submenu' class='Submenu'>
<a href='?subtopic=buypoints'>
  <div id='submenu_buypoints' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(".$layout_name."/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_buypoints' class='ActiveSubmenuItemIcon' style='background-image:url(".$layout_name."/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><div style=\"color: orange;\">Buy Points</div></div>
    <div class='RightChain' style='background-image:url(".$layout_name."/images/general/chain.gif);'></div>
  </div>
</a>
<a href='?subtopic=shopsystem'>
  <div id='submenu_shopsystem' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(".$layout_name."/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_shopsystem' class='ActiveSubmenuItemIcon' style='background-image:url(".$layout_name."/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><div style=\"color: green;\">Shop Store</div></div>
    <div class='RightChain' style='background-image:url(".$layout_name."/images/general/chain.gif);'></div>
  </div>
</a>";
if($logged)
echo "<a href='?subtopic=sellchar'>
  <div id='submenu_sellchar' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(".$layout_name."/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_sellchar' class='ActiveSubmenuItemIcon' style='background-image:url(".$layout_name."/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'>Trade Char</div>
    <div class='RightChain' style='background-image:url(".$layout_name."/images/general/chain.gif);'></div>
  </div>
</a>";
$showShopAdminMenu = false;
if($logged) {
  $minShopAdmin = isset($config['site']['access_shop_admin']) ? (int)$config['site']['access_shop_admin'] : 100;
  if($group_id_of_acc_logged >= $minShopAdmin) {
    $showShopAdminMenu = true;
  } elseif(isset($account_logged) && isset($SQL)) {
    $accTypeRow = $SQL->query('SELECT `type` FROM `accounts` WHERE `id` = ' . (int)$account_logged->getId() . ' LIMIT 1')->fetch();
    if($accTypeRow && (int)$accTypeRow['type'] >= 4) {
      $showShopAdminMenu = true;
    }
  }
}
if($showShopAdminMenu)
echo "<a href='?subtopic=shopadmin'>
  <div id='submenu_shopadmin' class='Submenuitem' onMouseOver='MouseOverSubmenuItem(this)' onMouseOut='MouseOutSubmenuItem(this)'>
    <div class='LeftChain' style='background-image:url(".$layout_name."/images/general/chain.gif);'></div>
    <div id='ActiveSubmenuItemIcon_shopadmin' class='ActiveSubmenuItemIcon' style='background-image:url(".$layout_name."/images/menu/icon-activesubmenu.gif);'></div>
    <div class='SubmenuitemLabel'><span style='color:#ff6b6b;'>Shop Admin</span></div>
    <div class='RightChain' style='background-image:url(".$layout_name."/images/general/chain.gif);'></div>
  </div>
</a>";
echo "</div>";
}
?>
<div id='MenuBottom' style='background-image:url(<?PHP echo $layout_name; ?>/images/general/box-bottom.gif);'></div>
</div>
  <script type='text/javascript'>InitializePage();</script></div>
        <div id="ContentColumn">
          <div class="Content">
            <div id="ContentHelper">
			<?PHP if($activeSeasonalEvent): ?>
			<div class="seasonal-banner">
				<div class="seasonal-banner-text">
					<strong><?PHP echo htmlspecialchars($activeSeasonalEvent['info']['banner_title'], ENT_QUOTES, 'UTF-8'); ?></strong>
					<span><?PHP echo htmlspecialchars($activeSeasonalEvent['info']['banner_desc'], ENT_QUOTES, 'UTF-8'); ?></span>
				</div>
				<div class="seasonal-banner-badge">+<?PHP echo (int)$activeSeasonalEvent['info']['xp_bonus']; ?>% XP &bull; <?PHP echo htmlspecialchars($activeSeasonalEvent['info']['command'], ENT_QUOTES, 'UTF-8'); ?></div>
			</div>
			<?PHP endif; ?>
			<script type="text/javascript" src="<?PHP echo "$layout_name"; ?>/newsticker.js"></script>
			<?PHP echo "$news_content"; ?>
    <div id="<?PHP echo $subtopic; ?>" class="Box">
    <div class="Corner-tl" style="background-image:url(<?PHP echo $layout_name; ?>/images/content/corner-tl.gif);"></div>
    <div class="Corner-tr" style="background-image:url(<?PHP echo $layout_name; ?>/images/content/corner-tr.gif);"></div>
    <div class="Border_1" style="background-image:url(<?PHP echo $layout_name; ?>/images/content/border-1.gif);"></div>
    <div class="BorderTitleText" style="background-image:url(<?PHP echo $layout_name; ?>/images/content/title-background-green.gif);"></div>
	<img id="ContentBoxHeadline" class="Title" src="pages/headline.php?txt=<?PHP echo ucwords(str_replace('_', ' ', strtolower($subtopic))); ?>" alt="Contentbox headline">
    <div class="Border_2">
      <div class="Border_3">
        <div class="BoxContent" style="background-image:url(<?PHP echo $layout_name; ?>/images/content/scroll.gif);">
	<?PHP echo $main_content; ?>
      </div>
      </div>
    </div>
    <div class="Border_1" style="background-image:url(<?PHP echo $layout_name; ?>/images/content/border-1.gif);"></div>

    <div class="CornerWrapper-b"><div class="Corner-bl" style="background-image:url(<?PHP echo $layout_name; ?>/images/content/corner-bl.gif);"></div></div>
    <div class="CornerWrapper-b"><div class="Corner-br" style="background-image:url(<?PHP echo $layout_name; ?>/images/content/corner-br.gif);"></div></div>
  </div>
           </div>
          </div>
<div id="Footer">
  <div class="footer-1412-bar">
    <strong><?PHP echo $siteServerName; ?></strong> &bull; Vers&atilde;o <b><?PHP echo $siteClientVersion; ?></b> &bull;
    <a href="?subtopic=serverinfo">Server Info</a> &bull;
    <a href="?subtopic=updates">Novidades 14.12</a> &bull;
    <a href="?subtopic=downloads">Downloads</a> &bull;
    <a href="?subtopic=tibiarules">Regras</a>
  </div>
  <div class="footer-1412-copy">Base visual Tibia.com (CipSoft GmbH) modernizada para <?PHP echo $siteServerName; ?> <?PHP echo $siteClientVersion; ?>.</div>
</div>
</div>
<div id="ThemeboxesColumn">
<div id="RightArtwork">
<a href="?subtopic=updates#2026-12-21-sets-oficiais-cobra-lion-soulwar-eldritch-naga-primal-rottenblood" title="Goshnar's Cruelty (Soul War / 14.12) &mdash; Ver Bosses &amp; Expans&otilde;es">
  <img id="Monster" class="monster-pedestal-1412" src="<?PHP echo $layout_name; ?>/images/boss-pedestal-1412.png?v=20261221-1412c" alt="Goshnar's Cruelty Boss 14.12" />
</a>
<img id="PedestalAndOnline" src="<?PHP echo "$layout_name"; ?>/images/header/pedestal-and-online.gif" alt="Monster Pedestal and Players Online Box"/>
<?PHP
$whoisonlineworld = $siteWhoIsOnlineHref;
?>
<div id="PlayersOnline" onClick="window.location='<?PHP echo "$whoisonlineworld"; ?>'">
          <?PHP
            if($config['status']['serverStatus_online'] == 1)
                echo ''.$config['status']['serverStatus_players'].'<br />Players Online';
            else
                echo '<font color="red"><b>Server<br />OFFLINE</b></font>';
          ?></div>
        </div>
<div id="Themeboxes">
<?php
$sample_account_name = getenv('SAMPLE_ACCOUNT_NAME');
if($sample_account_name === false || $sample_account_name === '')
	$sample_account_name = 'otserver_templates';
$skills = $SQL->query(
	'SELECT p.* FROM players p
	JOIN accounts a ON a.id = p.account_id
	WHERE p.deleted = 0
	AND p.group_id <= 1
	AND p.account_id != 1
	AND a.name != ' . $SQL->quote($sample_account_name) . '
	AND p.name NOT LIKE \'%Sample%\'
	ORDER BY p.level DESC LIMIT 5'
);
?>
<style type="text/css" media="all">
  .Toplevelbox {
    top: -4px;
    position: relative;
    margin-bottom: 10px;
    width: 180px;
    height: 200px;
  }
  .top_level {
    position: absolute;
    top: 29px;
    left: 6px;
    height: 160px;
    width: 168px;
    z-index: 20;
    text-align: center;
    padding-top: 6px;
    font-family: Tahoma, Geneva, sans-serif;
    font-size: 9.2pt;
    color: #FFF;
    font-weight: bold;
    text-align: right;
    text-decoration: inherit;
    text-shadow: 0.1em 0.1em #333
  }
  #Topbar a {
  text-decoration: none;
  cursor: auto;
  }
  a.topfont {
    font-family: Verdana, Arial, Helvetica;
    font-size: 11px;
        color: #00FF00;
    text-decoration: none
  }
  a:hover.topfont {
    font-family: Verdana, Arial, Helvetica;
    font-size: 11px;
    color: #CCC;
    text-decoration:none
  }
</style>
<div id="Topbar" class="Toplevelbox" style="background-image:url(<?PHP echo $layout_name; ?>/images/themeboxes/top_level.png);">
  <div class="top_level" style="background:url(<?PHP echo $layout_name; ?>/images/themeboxes/bg_top.png)" align="	">
    <?php
    $a = 1;
    foreach($skills as $skill) {
      echo '<div align="left"><a href="?subtopic=characters&name='.$skill['name'].'" class="topfont">
        <font color="#CCC">&nbsp;&nbsp;&nbsp;&nbsp;'.$a.' - </font>'.$skill['name'].'
        <br>
        <small><font color="white">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Level: ('.$skill['level'].')</font></small>
        <br>
      </a>
      </div>';
      $a++;
    }
    ?>
    <div class="Bottom" style="background-image:url(<?PHP echo $layout_name; ?>/images/general/box-bottom.gif); top: 159px; left:-5px;">
	</div>
</div>
</div>
	<div id="PremiumBox" class="Themebox" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/themeboxes/premiumbox.gif);">
	 <div class="ThemeboxButton" onClick="BigButtonAction('index.php?subtopic=store')" onMouseOver="MouseOverBigButton(this);" onMouseOut="MouseOutBigButton(this);" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/buttons/sbutton_green.gif);"><div class="BigButtonOver" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/buttons/sbutton_green_over.gif);"></div>
	 <div class="ButtonText" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/buttons/_sbutton_getpremium.gif);"></div>
	 </div>
	<div class="Bottom" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/general/box-bottom.gif);"></div>
	</div>

<!-- 14.12 End-Game & Eventos Themebox -->
<div id="Endgame1412Box" class="Themebox endgame-1412-box">
  <div class="endgame-1412-top" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/general/box-top.gif);"></div>
  <div class="endgame-1412-border-l" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/general/chain.gif);"></div>
  <div class="endgame-1412-border-r" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/general/chain.gif);"></div>
  <div class="endgame-1412-head">META <?PHP echo $siteClientVersion; ?> END-GAME</div>
  <div class="endgame-1412-list">
    <a class="endgame-1412-item" href="?subtopic=updates#2026-12-21-sets-oficiais-cobra-lion-soulwar-eldritch-naga-primal-rottenblood">
      <img src="<?PHP echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('images/items/39170.gif') : 'images/items/39170.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Rotten Blood" />
      <div><strong>Rotten Blood</strong><span>Sanguine Lv 500-600</span></div>
    </a>
    <a class="endgame-1412-item" href="?subtopic=updates#2026-12-21-sets-oficiais-cobra-lion-soulwar-eldritch-naga-primal-rottenblood">
      <img src="<?PHP echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('images/items/38768.gif') : 'images/items/38768.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Primal Ordeal" />
      <div><strong>Primal Ordeal</strong><span>Gnomprona Lv 400</span></div>
    </a>
    <a class="endgame-1412-item" href="?subtopic=updates#2026-12-21-sets-oficiais-cobra-lion-soulwar-eldritch-naga-primal-rottenblood">
      <img src="<?PHP echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('images/items/37049.gif') : 'images/items/37049.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Soul War" />
      <div><strong>Soul War</strong><span>Goshnar &amp; 5 Taints</span></div>
    </a>
    <a class="endgame-1412-item" href="?subtopic=shopsystem">
      <img src="<?PHP echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('images/items/39152.gif') : 'images/items/39152.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Loja 14.12" />
      <div><strong>Loja <?PHP echo $siteClientVersion; ?></strong><span>112 Novos Itens</span></div>
    </a>
  </div>
  <div class="Bottom" style="background-image:url(<?PHP echo "$layout_name"; ?>/images/general/box-bottom.gif);"></div>
</div>

        </div>
      </div>
     </div>
    </div>
<script type="text/javascript">
function toggleMobileMenu() {
  var menuCol = document.getElementById('MenuColumn');
  var toggleBtn = document.getElementById('MobileMenuToggle');
  if (!menuCol) return;
  var isOpen = menuCol.classList.toggle('mobile-menu-open');
  if (toggleBtn) {
    toggleBtn.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
  }
}

(function() {
  function applyWebClientStatus(isOnline) {
    var btns = document.querySelectorAll('.tibia-play-btn[data-webclient-btn="1"]');
    for (var i = 0; i < btns.length; i++) {
      var btn = btns[i];
      var labelEl = btn.querySelector('.tibia-play-btn-label');
      var onlineLabel = btn.getAttribute('data-online-label') || 'Jogar no Navegador';
      var offlineLabel = btn.getAttribute('data-offline-label') || 'Servidor Offline';
      var playHref = btn.getAttribute('data-play-href') || '/play/';

      if (isOnline) {
        btn.classList.remove('is-disabled');
        btn.setAttribute('aria-disabled', 'false');
        btn.setAttribute('href', playHref);
        btn.setAttribute('target', '_blank');
        btn.setAttribute('rel', 'noopener');
        btn.setAttribute('title', 'Jogar direto pelo navegador sem download');
        if (labelEl) labelEl.textContent = onlineLabel;
      } else {
        btn.classList.add('is-disabled');
        btn.setAttribute('aria-disabled', 'true');
        btn.removeAttribute('href');
        btn.removeAttribute('target');
        btn.setAttribute('title', 'Servidor offline no momento');
        if (labelEl) labelEl.textContent = offlineLabel;
      }
    }

    var notes = document.querySelectorAll('[data-webclient-note="1"]');
    for (var j = 0; j < notes.length; j++) {
      var note = notes[j];
      var text = isOnline ? note.getAttribute('data-online-text') : note.getAttribute('data-offline-text');
      if (text !== null) note.textContent = text;
    }
  }

  function applyOnlineCounters(isOnline, playersCount) {
    var count = (typeof playersCount === 'number' && playersCount >= 0) ? Math.floor(playersCount) : 0;
    var desktopBox = document.getElementById('PlayersOnline');
    if (desktopBox) {
      desktopBox.innerHTML = isOnline
        ? (count + '<br />Players Online')
        : '<font color="red"><b>Server<br />OFFLINE</b></font>';
    }
    var mobileBadge = document.getElementById('MobileOnlineBadge');
    if (mobileBadge) {
      mobileBadge.innerHTML = isOnline
        ? (count + ' Online')
        : '<span style="color:#ff5555;">OFFLINE</span>';
    }
    var topbarStatus = document.getElementById('TopBar1412Status');
    if (topbarStatus) {
      topbarStatus.classList.toggle('is-online', !!isOnline);
      topbarStatus.classList.toggle('is-offline', !isOnline);
      var txtEl = topbarStatus.querySelector('.topbar-1412-status-text');
      if (txtEl) {
        txtEl.innerHTML = isOnline ? ('ONLINE &bull; ' + count + ' Jogadores') : 'OFFLINE';
      }
    }
  }

  document.addEventListener('click', function(e) {
    var btn = e.target && e.target.closest ? e.target.closest('.tibia-play-btn[data-webclient-btn="1"]') : null;
    if (btn && btn.classList.contains('is-disabled')) {
      e.preventDefault();
    }
  });

  function pollServerStatus() {
    if (typeof fetch !== 'function') return;
    fetch('server_status.php?_=' + Date.now(), { cache: 'no-store' })
      .then(function(res) { return res.ok ? res.json() : null; })
      .then(function(data) {
        if (data && typeof data.online === 'boolean') {
          applyWebClientStatus(data.online);
          applyOnlineCounters(data.online, data.players);
        }
      })
      .catch(function() {});
  }

  setInterval(pollServerStatus, 15000);
  document.addEventListener('visibilitychange', function() {
    if (!document.hidden) pollServerStatus();
  });
})();
</script>
<script type="text/javascript" src="<?PHP echo $layout_name; ?>/seasonal.js?v=20261206"></script>
</body>
</html>
