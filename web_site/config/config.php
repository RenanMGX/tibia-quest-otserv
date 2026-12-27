<?php
function envValue($name, $default = '')
{
	$value = getenv($name);
	return $value !== false && $value !== '' ? $value : $default;
}

function envBool($name, $default = false)
{
	$value = getenv($name);
	if ($value === false) {
		return $default;
	}
	return filter_var($value, FILTER_VALIDATE_BOOLEAN);
}

function envInt($name, $default)
{
	$value = getenv($name);
	return ($value !== false && $value !== '' && is_numeric($value)) ? (int) $value : $default;
}

# Account Maker Config
$config['site']['serverPath'] = envValue('WEB_SERVER_PATH', 'O:/OTServ 8.60/forgottenserver-8.6/');
$config['site']['serverName'] = envValue('GAME_SERVER_NAME', 'OTServer');
$config['site']['serverUrl'] = envValue('GAME_URL', 'http://www.example.com');
$config['site']['google_site_verification'] = envValue('GOOGLE_SITE_VERIFICATION', '');
$config['site']['google_analytics_id'] = envValue('GOOGLE_ANALYTICS_ID', '');
$config['site']['serverLocation'] = envValue('GAME_LOCATION', 'Your Location');
$config['site']['ownerName'] = envValue('GAME_OWNER_NAME', '');
$config['site']['ownerEmail'] = envValue('GAME_OWNER_EMAIL', '');
$config['site']['useServerConfigCache'] = false;
$towns_list = array(1 => 'Venore', 2 => 'Thais', 3 => 'Kazordoon', 4 => 'Carlin', 5 => 'Ab Dendriel', 6 => 'Rookgaard', 7 => 'Liberty Bay', 8 => 'Port Hope', 9 => 'Ankrahmun', 10 => 'Darashia', 11 => 'Edron', 12 => 'Svargrond', 13 => 'Yalahar', 14 => 'Farmine', 15 => 'Gray Beach', 16 => 'Roshamuul', 30 => 'Rathleton');

$config['site']['outfit_images_url'] = 'https://outfit-images.ots.me/outfit.php';
$config['site']['addons_images_url'] = 'images/addons/';
$config['site']['addons_images_extension'] = '.gif';
$config['site']['mounts_images_url'] = 'images/mounts/';
$config['site']['mounts_images_extension'] = '.gif';
$config['site']['item_images_url'] = '/images/items/';
$config['site']['item_images_extension'] = '.gif';
$config['site']['flag_images_url'] = 'http://flag-images.ots.me/';
$config['site']['flag_images_extension'] = '.png';

# Create Account Options
$config['site']['one_email'] = true;
$config['site']['create_account_verify_mail'] = envBool('CREATE_ACCOUNT_VERIFY_MAIL', false);
$config['site']['verify_code'] = envBool('VERIFY_ACCOUNT_CODE', true);
$config['site']['email_days_to_change'] = envInt('EMAIL_DAYS_TO_CHANGE', 3);
$config['site']['newaccount_premdays'] = 3065;
$config['site']['send_register_email'] = envBool('SEND_REGISTER_EMAIL', false);

# Create Character Options
$config['site']['newchar_vocations'] = array(
	0 => 'Nadega Sample',
	1 => 'Sorcerer Sample',
	2 => 'Druid Sample',
	3 => 'Paladin Sample',
	4 => 'Knight Sample',
	20 => 'Monk Sample'
);
$config['site']['newchar_towns'] = array(6, 2, 1, 4);
$config['site']['max_players_per_account'] = max(1, envInt('MAX_CHARACTERS_PER_ACCOUNT', 20));


# Emails Config
$config['site']['lost_acc'] = envBool('LOST_ACCOUNT_ENABLED', true);
$config['site']['send_emails'] = envBool('SEND_EMAILS', false);
$config['site']['mail_address'] = envValue('MAIL_ADDRESS', 'no-reply@example.com');
$config['site']['smtp_enabled'] = envBool('SMTP_ENABLED', false);
$config['site']['smtp_host'] = envValue('SMTP_HOST', 'smtp.example.com');
$config['site']['smtp_port'] = envInt('SMTP_PORT', 587);
$config['site']['smtp_auth'] = envBool('SMTP_AUTH', true);
$config['site']['smtp_user'] = envValue('SMTP_USER', 'no-reply@example.com');
$config['site']['smtp_pass'] = envValue('SMTP_PASS', '');


# PAGE: whoisonline.php
$config['site']['private-servlist.com_server_id'] = 1;
/*
Server id on 'private-servlist.com' to show Players Online Chart (whoisonline.php page), set 0 to disable Chart feature.
To use this feature you must register on 'private-servlist.com' and add your server.
Format: number, 0 [disable] or higher
*/

# PAGE: characters.php
$config['site']['quests'] = array();
$config['site']['show_skills_info'] = true;
$config['site']['show_vip_storage'] = 0;

# PAGE: accountmanagement.php
$config['site']['send_mail_when_change_password'] = true;
$config['site']['send_mail_when_generate_reckey'] = true;
$config['site']['generate_new_reckey'] = false;
$config['site']['generate_new_reckey_price'] = 500;

# PAGE: guilds.php
$config['site']['guild_need_level'] = envInt('GAME_LEVEL_TO_CREATE_GUILD', 1);
$config['site']['guild_need_pacc'] = false;
$config['site']['guild_image_size_kb'] = 50;
$config['site']['guild_description_chars_limit'] = 2000;
$config['site']['guild_description_lines_limit'] = 6;
$config['site']['guild_motd_chars_limit'] = 250;

# PAGE: adminpanel.php
$config['site']['access_admin_panel'] = 50;
$config['site']['access_shop_admin'] = 100;

# PAGE: latestnews.php
$config['site']['news_limit'] = 6;

# PAGE: killstatistics.php
$config['site']['last_deaths_limit'] = 40;

# PAGE: team.php
$config['site']['groups_support'] = array(2, 3, 4, 5, 6, 7);

# PAGE: highscores.php
$config['site']['groups_hidden'] = array(2, 3, 4, 5, 6, 7);
$config['site']['accounts_hidden'] = array(1);

# PAGE: shopsystem.php
$config['site']['shop_system'] = true;

# PAGE: lostaccount.php
$config['site']['email_lai_sec_interval'] = 180;

# Layout Config
$config['site']['layout'] = 'tibiacom';
$config['site']['vdarkborder'] = '#505050';
$config['site']['darkborder'] = '#D4C0A1';
$config['site']['lightborder'] = '#F1E0C6';
$config['site']['download_page'] = false;
$config['site']['serverinfo_page'] = true;

#SHOP GUILD
$config['site']['shopguild_system'] = 1;
$config['site']['access_adminguild_panel'] = 8347;

############################
## PagSeguro/Paypal Email ##
############################
$config['pagseguro']['email'] = envValue('PAGSEGURO_EMAIL', '');
$config['paypal']['email'] = envValue('PAYPAL_EMAIL', '');

// PagSeguro automatico by Matheus e Victor for TibiaKing.com
// Seu email cadastrado no PagSeguro
$config['pagseguro']['email'] = envValue('PAGSEGURO_EMAIL', '');

// Nome do produto
$config['pagseguro']['produtoNome'] = envValue('PAGSEGURO_PRODUCT_NAME', 'Premium Points');

// Valor de cada ponto
// Exemplo de valores:
// 100 = R$ 1,00
// 250 = R$ 2,50
$config['pagseguro']['produtoValor'] = envValue('PAGSEGURO_PRODUCT_VALUE', '100');

## Formas de pagamento [1 = ativo | 0 = inativo] ##
$config['site']['pagseguro'] = envBool('PAGSEGURO_ENABLED', false) ? 1 : 0;
$config['site']['paypal'] = envBool('PAYPAL_ENABLED', false) ? 1 : 0;
$config['site']['caixa'] = 1;
$config['site']['bonusPoints'] = 0;
$config['mercadopago']['enabled'] = envBool('MERCADOPAGO_ENABLED', false);
$config['mercadopago']['access_token'] = envValue('MERCADOPAGO_ACCESS_TOKEN', '');
$config['mercadopago']['webhook_secret'] = envValue('MERCADOPAGO_WEBHOOK_SECRET', '');
$config['mercadopago']['public_url'] = rtrim(envValue('MERCADOPAGO_PUBLIC_URL', envValue('GAME_URL', '')), '/');
$config['mercadopago']['environment'] = envValue('MERCADOPAGO_ENVIRONMENT', 'test');


#############################
######### C A I X A ########
#############################
#! Informa��es do pagamento com caixa economica federal !#
$config['site']['CaixaCont'] = "
MEIO DE PAGAMENTO DESATIVADO
";

# Se��es Shop Gesior Premium
$config['site']['shop_categories'] = array(
	#ITEMS VIPS
	"Items Vips" => array("id" => 1, "description" => "Sets Soul War (Lv 400), Primal, Sanguine & Grand Sanguine (Lv 500-600), Bags lendarias e Umbral Master.", "new" => 1, "enabled" => true),
	#ITEMS NORMAIS
	"Itens" => array("id" => 2, "description" => "Sets Cobra, Lion, Eldritch & Gilded e Naga (Lv 220-300), alem de sets e armas top-tier para hunt.", "new" => 1, "enabled" => true),
	#UTILITARIOS
	"Utilitarios" => array("id" => 3, "description" => "Boost +30% XP, Stamina Full 42h, Removedor de Red/Black Skull, Blessings e kits de guerra.", "new" => 1, "enabled" => true),
	#Montarias
	"Montarias" => array("id" => 4, "description" => "Montarias raras e exclusivas com bonus variados de velocidade (+12 a +56) e visual imponente.", "new" => 1, "enabled" => true),
	#Outfits
	"Outfits" => array("id" => 5, "description" => "Outfits raros e completos (Full Addons 1 e 2) para destacar seu personagem.", "new" => 1, "enabled" => true),
	#Itens de Quest
	"Itens de Quest" => array("id" => 6, "description" => "Itens chave de quests (como Holy Icon, Frozen Starlight e outros) necessarios para iniciar ou liberar novas quests e acessos.", "new" => 1, "enabled" => true),
	"Treinamento" => array("id" => 7, "description" => "Armas, Escudos e Varas de Pesca de treinamento Duraveis (6h, 2.2x) e Epicas (16h, 2.8x), exclusivas para Training Monks.", "new" => 1, "enabled" => true),
);

# Admin Panel Config
include 'config/admin_panel_config.php';