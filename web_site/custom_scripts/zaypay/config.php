<?php
$option300Id = getenv('ZAYPAY_OPTION_300_PRICE_ID') ?: 130114;
$option300PayalogueId = getenv('ZAYPAY_OPTION_300_PAYALOGUE_ID') ?: 119754;
$option300Key = getenv('ZAYPAY_OPTION_300_PRICE_KEY') ?: '';
$options[$option300Id]['name'] = 'Buy 300 premium points';
$options[$option300Id]['payalogue_id'] = (int) $option300PayalogueId;
$options[$option300Id]['price_id'] = (int) $option300Id;
$options[$option300Id]['price_key'] = $option300Key;
$options[$option300Id]['points'] = 300;

$option600Id = getenv('ZAYPAY_OPTION_600_PRICE_ID') ?: 130124;
$option600PayalogueId = getenv('ZAYPAY_OPTION_600_PAYALOGUE_ID') ?: 119764;
$option600Key = getenv('ZAYPAY_OPTION_600_PRICE_KEY') ?: '';
$options[$option600Id]['name'] = 'Buy 600 premium points';
$options[$option600Id]['payalogue_id'] = (int) $option600PayalogueId;
$options[$option600Id]['price_id'] = (int) $option600Id;
$options[$option600Id]['price_key'] = $option600Key;
$options[$option600Id]['points'] = 600;

$option900Id = getenv('ZAYPAY_OPTION_900_PRICE_ID') ?: 130134;
$option900PayalogueId = getenv('ZAYPAY_OPTION_900_PAYALOGUE_ID') ?: 119774;
$option900Key = getenv('ZAYPAY_OPTION_900_PRICE_KEY') ?: '';
$options[$option900Id]['name'] = 'Buy 900 premium points';
$options[$option900Id]['payalogue_id'] = (int) $option900PayalogueId;
$options[$option900Id]['price_id'] = (int) $option900Id;
$options[$option900Id]['price_key'] = $option900Key;
$options[$option900Id]['points'] = 900;