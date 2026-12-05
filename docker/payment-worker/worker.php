<?php
$host = getenv('MYSQL_HOST') ?: 'otserver-db';
$port = (int) (getenv('MYSQL_PORT') ?: 3306);
$database = getenv('MYSQL_DATABASE') ?: 'otserv';
$username = getenv('MYSQL_USER') ?: 'otserver';
$password = getenv('MYSQL_PASSWORD') ?: '';
$token = getenv('MERCADOPAGO_ACCESS_TOKEN') ?: '';
$enabled = filter_var(getenv('MERCADOPAGO_ENABLED'), FILTER_VALIDATE_BOOLEAN);
$interval = (int) (getenv('MERCADOPAGO_WORKER_INTERVAL') ?: 15);
$environment = getenv('MERCADOPAGO_ENVIRONMENT') ?: 'test';
if ($interval < 5) {
	$interval = 5;
}

function logLine($message)
{
	echo '[' . date('Y-m-d H:i:s') . '] ' . $message . PHP_EOL;
}

function apiGet($path, $token)
{
	$curl = curl_init('https://api.mercadopago.com' . $path);
	curl_setopt($curl, CURLOPT_RETURNTRANSFER, true);
	curl_setopt($curl, CURLOPT_TIMEOUT, 30);
	curl_setopt($curl, CURLOPT_HTTPHEADER, array(
		'Authorization: Bearer ' . $token,
		'Accept: application/json'
	));
	$response = curl_exec($curl);
	$status = (int) curl_getinfo($curl, CURLINFO_HTTP_CODE);
	curl_close($curl);
	if ($response === false) {
		return null;
	}
	$body = json_decode($response, true);
	return $status >= 200 && $status < 300 && is_array($body) ? $body : null;
}

function deliverPayment(PDO $pdo, array $payment)
{
	$paymentId = isset($payment['id']) ? (string) $payment['id'] : '';
	$reference = isset($payment['external_reference']) ? (string) $payment['external_reference'] : '';
	if ($paymentId === '' || $reference === '' || (!isset($payment['status']) || $payment['status'] !== 'approved')) {
		return false;
	}

	$pdo->beginTransaction();
	$stmt = $pdo->prepare('SELECT * FROM mercadopago_orders WHERE external_reference = :reference LIMIT 1 FOR UPDATE');
	$stmt->execute(array(':reference' => $reference));
	$order = $stmt->fetch(PDO::FETCH_ASSOC);
	if (!$order) {
		$pdo->rollBack();
		return false;
	}
	$amount = (int) round(((float) $payment['transaction_amount']) * 100);
	if ((string) $payment['currency_id'] !== (string) $order['currency'] || $amount !== (int) $order['amount_cents']) {
		$update = $pdo->prepare(
			'UPDATE mercadopago_orders SET status = :status, payment_id = :payment_id, last_error = :error, attempt_count = attempt_count + 1, updated_at = NOW() WHERE id = :id'
		);
		$update->execute(array(
			':status' => 'rejected',
			':payment_id' => $paymentId,
			':error' => 'Valor ou moeda nao conferem',
			':id' => (int) $order['id']
		));
		$pdo->commit();
		return false;
	}
	if (!empty($order['credited_at'])) {
		$pdo->commit();
		return true;
	}

	$update = $pdo->prepare(
		'UPDATE mercadopago_orders SET status = :status, payment_id = :payment_id, payment_at = NOW(), credited_at = NOW(), attempt_count = attempt_count + 1, last_error = NULL, updated_at = NOW() WHERE id = :id AND credited_at IS NULL'
	);
	$update->execute(array(
		':status' => 'approved',
		':payment_id' => $paymentId,
		':id' => (int) $order['id']
	));
	if ($update->rowCount() !== 1) {
		$pdo->rollBack();
		return false;
	}
	$accountUpdate = $pdo->prepare('UPDATE accounts SET premium_points = premium_points + :points WHERE id = :account_id');
	$accountUpdate->execute(array(
		':points' => (int) $order['points'],
		':account_id' => (int) $order['account_id']
	));
	if ($accountUpdate->errorCode() !== '00000') {
		$pdo->rollBack();
		return false;
	}
	$pdo->commit();
	logLine('Credited ' . (int) $order['points'] . ' points to account ' . (int) $order['account_id'] . ' for payment ' . $paymentId);
	return true;
}

function reconcileRefund(PDO $pdo, array $payment)
{
	$paymentId = isset($payment['id']) ? (string) $payment['id'] : '';
	$reference = isset($payment['external_reference']) ? (string) $payment['external_reference'] : '';
	$status = isset($payment['status']) ? (string) $payment['status'] : '';
	if ($paymentId === '' || $reference === '' || !in_array($status, array('refunded', 'charged_back'), true)) {
		return false;
	}
	$pdo->beginTransaction();
	$stmt = $pdo->prepare('SELECT * FROM mercadopago_orders WHERE external_reference = :reference LIMIT 1 FOR UPDATE');
	$stmt->execute(array(':reference' => $reference));
	$order = $stmt->fetch(PDO::FETCH_ASSOC);
	if (!$order || empty($order['credited_at']) || !empty($order['refunded_at'])) {
		$pdo->rollBack();
		return $order && !empty($order['refunded_at']);
	}
	$update = $pdo->prepare(
		'UPDATE mercadopago_orders SET status = :status, payment_id = :payment_id, refunded_at = NOW(), updated_at = NOW() WHERE id = :id AND refunded_at IS NULL'
	);
	$update->execute(array(
		':status' => $status,
		':payment_id' => $paymentId,
		':id' => (int) $order['id']
	));
	if ($update->rowCount() !== 1) {
		$pdo->rollBack();
		return false;
	}
	$accountUpdate = $pdo->prepare(
		'UPDATE accounts SET premium_points = GREATEST(premium_points - :points, 0) WHERE id = :account_id'
	);
	$accountUpdate->execute(array(
		':points' => (int) $order['points'],
		':account_id' => (int) $order['account_id']
	));
	if ($accountUpdate->rowCount() !== 1) {
		$pdo->rollBack();
		return false;
	}
	$pdo->commit();
	logLine('Deducted ' . (int) $order['points'] . ' points for refunded payment ' . $paymentId);
	return true;
}

if (!$enabled) {
	logLine('Mercado Pago worker disabled');
	while (true) {
		sleep($interval);
	}
}
if ($token === '') {
	logLine('Mercado Pago worker missing access token');
	while (true) {
		sleep($interval);
	}
}
if ($enabled && $environment === 'production' && $token === '') {
	logLine('Mercado Pago worker missing production access token');
	while (true) {
		sleep($interval);
	}
}

while (true) {
	try {
		$pdo = new PDO(
			'mysql:host=' . $host . ';port=' . $port . ';dbname=' . $database . ';charset=utf8mb4',
			$username,
			$password,
			array(PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION)
		);
		$pdo->exec(
			'CREATE TABLE IF NOT EXISTS `mercadopago_orders` (
				`id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
				`external_reference` varchar(80) NOT NULL,
				`account_id` int(11) NOT NULL,
				`package_id` varchar(20) NOT NULL,
				`points` int(11) NOT NULL,
				`amount_cents` int(11) NOT NULL,
				`currency` varchar(3) NOT NULL DEFAULT \'BRL\',
				`preference_id` varchar(80) DEFAULT NULL,
				`order_id` varchar(80) DEFAULT NULL,
				`payment_id` varchar(80) DEFAULT NULL,
				`status` varchar(30) NOT NULL DEFAULT \'pending\',
				`attempt_count` int(11) NOT NULL DEFAULT 0,
				`last_error` varchar(255) DEFAULT NULL,
				`notification_payload` mediumtext,
				`created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
				`updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
				`payment_at` timestamp NULL DEFAULT NULL,
				`credited_at` timestamp NULL DEFAULT NULL,
				`refunded_at` timestamp NULL DEFAULT NULL,
				PRIMARY KEY (`id`),
				UNIQUE KEY `uq_mp_external_reference` (`external_reference`),
				UNIQUE KEY `uq_mp_payment_id` (`payment_id`),
				KEY `idx_mp_account_status` (`account_id`, `status`),
				KEY `idx_mp_status_updated` (`status`, `updated_at`)
			) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4'
		);
		$workerColumns = $pdo->query("SHOW COLUMNS FROM `mercadopago_orders`");
		$workerColumnNames = array();
		foreach ($workerColumns->fetchAll(PDO::FETCH_ASSOC) as $workerColumn) {
			$workerColumnNames[] = $workerColumn['Field'];
		}
		if (!in_array('order_id', $workerColumnNames, true)) {
			$pdo->exec('ALTER TABLE `mercadopago_orders` ADD COLUMN `order_id` varchar(80) DEFAULT NULL AFTER `preference_id`');
		}
		if (!in_array('refunded_at', $workerColumnNames, true)) {
			$pdo->exec('ALTER TABLE `mercadopago_orders` ADD COLUMN `refunded_at` timestamp NULL DEFAULT NULL AFTER `credited_at`');
		}
		while (true) {
			$stmt = $pdo->prepare(
				'SELECT id, external_reference, preference_id, payment_id, account_id, points, status FROM mercadopago_orders
				 WHERE status IN (\'pending\', \'in_process\', \'authorized\', \'processing\')
				   AND created_at >= NOW() - INTERVAL 30 DAY
				 ORDER BY created_at ASC LIMIT 20'
			);
			$stmt->execute();
			$orders = $stmt->fetchAll(PDO::FETCH_ASSOC);

			foreach ($orders as $order) {
				$payment = null;
				if (!empty($order['payment_id'])) {
					$payment = apiGet('/v1/payments/' . rawurlencode($order['payment_id']), $token);
				} else {
					$search = apiGet(
						'/v1/payments/search?external_reference=' . rawurlencode($order['external_reference']) . '&sort=date_created&criteria=desc',
						$token
					);
					if ($search && isset($search['results']) && count($search['results']) > 0) {
						$payment = $search['results'][0];
					}
				}
				if (!$payment) {
					continue;
				}
				$status = isset($payment['status']) ? (string) $payment['status'] : 'unknown';
				$paymentId = isset($payment['id']) ? (string) $payment['id'] : '';
				if ($status === 'approved') {
					deliverPayment($pdo, $payment);
				} elseif (in_array($status, array('refunded', 'charged_back'), true)) {
					reconcileRefund($pdo, $payment);
				} elseif (in_array($status, array('rejected', 'cancelled', 'refunded', 'charged_back'), true)) {
					$update = $pdo->prepare(
						'UPDATE mercadopago_orders SET status = :status, payment_id = :payment_id, attempt_count = attempt_count + 1, updated_at = NOW() WHERE id = :id'
					);
					$update->execute(array(
						':status' => $status,
						':payment_id' => $paymentId,
						':id' => (int) $order['id']
					));
				} else {
					$update = $pdo->prepare(
						'UPDATE mercadopago_orders SET status = :status, payment_id = :payment_id, attempt_count = attempt_count + 1, updated_at = NOW() WHERE id = :id'
					);
					$update->execute(array(
						':status' => $status,
						':payment_id' => $paymentId,
						':id' => (int) $order['id']
					));
				}
			}
			sleep($interval);
		}
	} catch (Throwable $error) {
		logLine('Worker error: ' . $error->getMessage());
		sleep($interval);
	}
}
