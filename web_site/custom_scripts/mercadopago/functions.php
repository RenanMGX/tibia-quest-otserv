<?php
if (!defined('INITIALIZED')) {
	exit;
}

function mercadopagoPackages()
{
	return array(
		'5' => array('label' => 'R$ 5,00', 'amount_cents' => 500, 'points' => 500),
		'10' => array('label' => 'R$ 10,00', 'amount_cents' => 1000, 'points' => 1000),
		'20' => array('label' => 'R$ 20,00', 'amount_cents' => 2000, 'points' => 2000),
		'30' => array('label' => 'R$ 30,00', 'amount_cents' => 3000, 'points' => 3000),
		'50' => array('label' => 'R$ 50,00', 'amount_cents' => 5000, 'points' => 5000),
		'100' => array('label' => 'R$ 100,00', 'amount_cents' => 10000, 'points' => 10000),
		'150' => array('label' => 'R$ 150,00', 'amount_cents' => 15000, 'points' => 15000),
		'200' => array('label' => 'R$ 200,00', 'amount_cents' => 20000, 'points' => 20000),
		'250' => array('label' => 'R$ 250,00', 'amount_cents' => 25000, 'points' => 25000),
		'500' => array('label' => 'R$ 500,00', 'amount_cents' => 50000, 'points' => 50000)
	);
}

function mercadopagoApiRequest($method, $path, $token, $body = null, $idempotencyKey = '')
{
	$curl = curl_init();
	curl_setopt($curl, CURLOPT_URL, 'https://api.mercadopago.com' . $path);
	curl_setopt($curl, CURLOPT_RETURNTRANSFER, true);
	curl_setopt($curl, CURLOPT_TIMEOUT, 30);
	curl_setopt($curl, CURLOPT_CUSTOMREQUEST, $method);
	$headers = array(
		'Authorization: Bearer ' . $token,
		'Content-Type: application/json',
		'Accept: application/json'
	);
	if ($method === 'POST' && $idempotencyKey !== '') {
		$headers[] = 'X-Idempotency-Key: ' . $idempotencyKey;
	}
	curl_setopt($curl, CURLOPT_HTTPHEADER, $headers);
	if ($body !== null) {
		curl_setopt($curl, CURLOPT_POSTFIELDS, json_encode($body, JSON_UNESCAPED_UNICODE));
	}
	$response = curl_exec($curl);
	$status = (int) curl_getinfo($curl, CURLINFO_HTTP_CODE);
	if ($response === false) {
		$error = curl_error($curl);
		curl_close($curl);
		return array('ok' => false, 'status' => 0, 'body' => array('message' => $error));
	}
	curl_close($curl);
	$decoded = json_decode($response, true);
	return array(
		'ok' => $status >= 200 && $status < 300,
		'status' => $status,
		'body' => is_array($decoded) ? $decoded : array('raw' => $response)
	);
}

function mercadopagoWebhookSignatureValid($secret, $fallbackDataId = '')
{
	if ($secret === '') {
		return false;
	}
	$headers = function_exists('getallheaders') ? getallheaders() : (function_exists('apache_request_headers') ? apache_request_headers() : array());
	$signature = '';
	$requestId = '';
	foreach ($headers as $name => $value) {
		$lower = strtolower($name);
		if ($lower === 'x-signature') {
			$signature = $value;
		}
		if ($lower === 'x-request-id') {
			$requestId = $value;
		}
	}
	$timestamp = '';
	$received = '';
	foreach (explode(',', $signature) as $part) {
		$part = trim($part);
		if (strpos($part, 'ts=') === 0) {
			$timestamp = substr($part, 3);
		}
		if (strpos($part, 'v1=') === 0) {
			$received = substr($part, 3);
		}
	}
	if ($timestamp === '' || $received === '') {
		return false;
	}
	if (abs(time() - (int) $timestamp) > 300) {
		return false;
	}
	$dataId = '';
	if (isset($_GET['data_id']) && $_GET['data_id'] !== '') {
		$dataId = (string) $_GET['data_id'];
	} elseif (isset($_GET['data.id']) && $_GET['data.id'] !== '') {
		$dataId = (string) $_GET['data.id'];
	} else {
		$dataId = (string) $fallbackDataId;
	}
	$manifestParts = array();
	if ($dataId !== '') {
		$manifestParts[] = 'id:' . strtolower($dataId);
	}
	if ($requestId !== '') {
		$manifestParts[] = 'request-id:' . $requestId;
	}
	$manifestParts[] = 'ts:' . $timestamp;
	$template = implode(';', $manifestParts) . ';';
	$expected = hash_hmac('sha256', $template, $secret);
	return hash_equals($expected, $received);
}

function mercadopagoDeliverApprovedPayment($database, $payment)
{
	$paymentId = isset($payment['id']) ? (string) $payment['id'] : '';
	$externalReference = isset($payment['external_reference']) ? (string) $payment['external_reference'] : '';
	$status = isset($payment['status']) ? (string) $payment['status'] : '';
	if ($paymentId === '' || $externalReference === '' || $status !== 'approved') {
		return false;
	}

	$database->beginTransaction();
	$stmt = $database->prepare('SELECT * FROM mercadopago_orders WHERE external_reference = :reference LIMIT 1 FOR UPDATE');
	$stmt->execute(array(':reference' => $externalReference));
	$order = $stmt->fetch(PDO::FETCH_ASSOC);
	if (!$order) {
		$database->rollBack();
		return false;
	}
	$amount = (int) round(((float) $payment['transaction_amount']) * 100);
	if ((string) $payment['currency_id'] !== $order['currency'] || $amount !== (int) $order['amount_cents']) {
		$database->prepare(
			'UPDATE mercadopago_orders SET status = :status, payment_id = :payment_id, last_error = :error, attempt_count = attempt_count + 1, updated_at = NOW() WHERE id = :id'
		)->execute(array(
			':status' => 'rejected',
			':payment_id' => $paymentId,
			':error' => 'Valor ou moeda nao conferem',
			':id' => (int) $order['id']
		));
		$database->commit();
		return false;
	}

	if (!empty($order['credited_at'])) {
		$database->commit();
		return true;
	}

	$updateOrder = $database->prepare(
		'UPDATE mercadopago_orders SET status = :status, payment_id = :payment_id, payment_at = NOW(), credited_at = NOW(), attempt_count = attempt_count + 1, last_error = NULL, updated_at = NOW() WHERE id = :id AND credited_at IS NULL'
	);
	$updateOrder->execute(array(
		':status' => 'approved',
		':payment_id' => $paymentId,
		':id' => (int) $order['id']
	));
	if ($updateOrder->rowCount() !== 1) {
		$database->rollBack();
		return false;
	}

	$updateAccount = $database->prepare('UPDATE accounts SET premium_points = premium_points + :points WHERE id = :account_id');
	$updateAccount->execute(array(
		':points' => (int) $order['points'],
		':account_id' => (int) $order['account_id']
	));
	if ($updateAccount->errorCode() !== '00000') {
		$database->rollBack();
		return false;
	}
	$database->commit();
	return true;
}

function mercadopagoReconcileRefund($database, $payment)
{
	$paymentId = isset($payment['id']) ? (string) $payment['id'] : '';
	$externalReference = isset($payment['external_reference']) ? (string) $payment['external_reference'] : '';
	$status = isset($payment['status']) ? (string) $payment['status'] : '';
	if ($paymentId === '' || $externalReference === '' || !in_array($status, array('refunded', 'charged_back'), true)) {
		return false;
	}

	$database->beginTransaction();
	$stmt = $database->prepare('SELECT * FROM mercadopago_orders WHERE external_reference = :reference LIMIT 1 FOR UPDATE');
	$stmt->execute(array(':reference' => $externalReference));
	$order = $stmt->fetch(PDO::FETCH_ASSOC);
	if (!$order || empty($order['credited_at']) || !empty($order['refunded_at'])) {
		$database->rollBack();
		return $order && !empty($order['refunded_at']);
	}

	$updateOrder = $database->prepare(
		'UPDATE mercadopago_orders SET status = :status, payment_id = :payment_id, refunded_at = NOW(), updated_at = NOW() WHERE id = :id AND refunded_at IS NULL'
	);
	$updateOrder->execute(array(
		':status' => $status,
		':payment_id' => $paymentId,
		':id' => (int) $order['id']
	));
	if ($updateOrder->rowCount() !== 1) {
		$database->rollBack();
		return false;
	}

	$updateAccount = $database->prepare(
		'UPDATE accounts SET premium_points = GREATEST(premium_points - :points, 0) WHERE id = :account_id'
	);
	$updateAccount->execute(array(
		':points' => (int) $order['points'],
		':account_id' => (int) $order['account_id']
	));
	if ($updateAccount->rowCount() !== 1) {
		$database->rollBack();
		return false;
	}
	$database->commit();
	return true;
}
