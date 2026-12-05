<?php
if (!defined('INITIALIZED')) {
	exit;
}

require_once('./custom_scripts/mercadopago/functions.php');

http_response_code(200);
header('Content-Type: application/json');

if (!$config['mercadopago']['enabled']) {
	echo json_encode(array('ignored' => true));
	exit;
}

$rawBody = file_get_contents('php://input');
$event = json_decode($rawBody, true);
$paymentId = isset($event['data']['id']) ? (string) $event['data']['id'] : '';
if ($paymentId === '' && isset($_GET['data_id'])) {
	$paymentId = (string) $_GET['data_id'];
}
if ($paymentId === '' && isset($_GET['data.id'])) {
	$paymentId = (string) $_GET['data.id'];
}
if ($paymentId === '') {
	echo json_encode(array('ignored' => true));
	exit;
}

$secret = $config['mercadopago']['webhook_secret'];
if (($secret === '' && $config['mercadopago']['environment'] === 'production')
	|| ($secret !== '' && !mercadopagoWebhookSignatureValid($secret, $paymentId))) {
	http_response_code(401);
	echo json_encode(array('error' => 'invalid signature'));
	exit;
}

$paymentResult = mercadopagoApiRequest(
	'GET',
	'/v1/payments/' . rawurlencode($paymentId),
	$config['mercadopago']['access_token']
);
if (!$paymentResult['ok']) {
	http_response_code(503);
	echo json_encode(array('error' => 'payment lookup failed'));
	exit;
}
$payment = $paymentResult['body'];
$paymentId = isset($payment['id']) ? (string) $payment['id'] : $paymentId;
$externalReference = isset($payment['external_reference']) ? (string) $payment['external_reference'] : '';

if (isset($payment['status']) && $payment['status'] === 'approved') {
	mercadopagoDeliverApprovedPayment($SQL, $payment);
} elseif (isset($payment['status']) && in_array($payment['status'], array('refunded', 'charged_back'), true)) {
	mercadopagoReconcileRefund($SQL, $payment);
}
echo json_encode(array('received' => true));
