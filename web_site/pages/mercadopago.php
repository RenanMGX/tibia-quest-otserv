<?php
if (!defined('INITIALIZED')) {
	exit;
}

require_once('./custom_scripts/mercadopago/functions.php');

if (!$logged) {
	$main_content .= '<div class="TableContainer"><div class="InnerTableContainer"><b>Faca login para comprar Premium Points.</b></div></div>';
	return;
}

if (!$config['mercadopago']['enabled'] || $config['mercadopago']['access_token'] === '') {
	$main_content .= '<div class="TableContainer"><div class="InnerTableContainer"><b>Mercado Pago esta temporariamente desativado.</b></div></div>';
	return;
}

$packages = mercadopagoPackages();
$baseUrl = $config['mercadopago']['public_url'] !== '' ? $config['mercadopago']['public_url'] : ('http://' . $_SERVER['HTTP_HOST']);
$error = '';

if (isset($_POST['package_id']) && $_SERVER['REQUEST_METHOD'] === 'POST') {
	$packageId = (string) $_POST['package_id'];
	if (!isset($packages[$packageId])) {
		$error = 'Pacote selecionado invalido.';
	} else {
		$package = $packages[$packageId];
		$accountId = (int) $account_logged->getID();
		$externalReference = 'MP-' . $accountId . '-' . bin2hex(random_bytes(12));

		$stmt = $SQL->prepare(
			'INSERT INTO mercadopago_orders (external_reference, account_id, package_id, points, amount_cents, currency, status, created_at, updated_at) VALUES (:external_reference, :account_id, :package_id, :points, :amount_cents, :currency, :status, NOW(), NOW())'
		);
		$stmt->execute(array(
			':external_reference' => $externalReference,
			':account_id' => $accountId,
			':package_id' => $packageId,
			':points' => $package['points'],
			':amount_cents' => $package['amount_cents'],
			':currency' => 'BRL',
			':status' => 'pending'
		));

		$body = array(
			'items' => array(array(
				'id' => $packageId,
				'title' => $package['points'] . ' Premium Points - ' . $config['server']['serverName'],
				'description' => 'Credito de Premium Points na conta ' . $account_logged->getName(),
				'quantity' => 1,
				'currency_id' => 'BRL',
				'unit_price' => $package['amount_cents'] / 100
			)),
			'payer' => array(
				'name' => $account_logged->getName(),
				'email' => $account_logged->getMail()
			),
			'external_reference' => $externalReference,
			'metadata' => array(
				'account_id' => $accountId,
				'package_id' => $packageId,
				'points' => $package['points']
			),
			'notification_url' => $baseUrl . '/mercadopago_webhook.php',
			'back_urls' => array(
				'success' => $baseUrl . '/index.php?subtopic=mercadopago&order=' . urlencode($externalReference),
				'failure' => $baseUrl . '/index.php?subtopic=mercadopago&order=' . urlencode($externalReference),
				'pending' => $baseUrl . '/index.php?subtopic=mercadopago&order=' . urlencode($externalReference)
			)
		);
		$result = mercadopagoApiRequest('POST', '/checkout/preferences', $config['mercadopago']['access_token'], $body);
		if (!$result['ok'] || empty($result['body']['id'])) {
			$SQL->prepare('UPDATE mercadopago_orders SET status = :status, last_error = :error, updated_at = NOW() WHERE external_reference = :reference')
				->execute(array(
					':status' => 'failed',
					':error' => 'Falha ao criar Preference',
					':reference' => $externalReference
				));
			$error = 'Nao foi possivel iniciar o pagamento. Tente novamente.';
		} else {
			$preferenceId = (string) $result['body']['id'];
			$SQL->prepare('UPDATE mercadopago_orders SET preference_id = :preference_id, updated_at = NOW() WHERE external_reference = :reference')
				->execute(array(':preference_id' => $preferenceId, ':reference' => $externalReference));
			$checkoutUrl = $config['mercadopago']['environment'] === 'test'
				&& !empty($result['body']['sandbox_init_point'])
				? $result['body']['sandbox_init_point']
				: $result['body']['init_point'];
			header('Location: ' . $checkoutUrl);
			exit;
		}
	}
}

$orderStatus = '';
$orderReference = isset($_GET['order']) ? (string) $_GET['order'] : '';
if ($orderReference !== '') {
	$stmt = $SQL->prepare('SELECT status, points, amount_cents, payment_id, credited_at FROM mercadopago_orders WHERE external_reference = :reference AND account_id = :account_id LIMIT 1');
	$stmt->execute(array(':reference' => $orderReference, ':account_id' => (int) $account_logged->getID()));
	$orderStatus = $stmt->fetch(PDO::FETCH_ASSOC);
}

$main_content .= '<div class="TableContainer"><div class="CaptionContainer"><div class="Text">Comprar Premium Points - Mercado Pago</div></div>';
if ($error !== '') {
	$main_content .= '<div class="TableContainer"><div class="InnerTableContainer"><b style="color:red;">' . htmlspecialchars($error) . '</b></div></div>';
}
if (is_array($orderStatus)) {
	$statusLabels = array(
		'pending' => 'Aguardando pagamento',
		'approved' => 'Pagamento aprovado',
		'rejected' => 'Pagamento rejeitado',
		'cancelled' => 'Pagamento cancelado',
		'failed' => 'Falha ao iniciar pagamento'
	);
	$orderStatusLabel = isset($statusLabels[$orderStatus['status']]) ? $statusLabels[$orderStatus['status']] : $orderStatus['status'];
	$main_content .= '<div class="TableContainer"><div class="InnerTableContainer">Status: <b>' . htmlspecialchars($orderStatusLabel) . '</b>';
	if (!empty($orderStatus['credited_at'])) {
		$main_content .= '<br>' . (int) $orderStatus['points'] . ' Premium Points creditados.';
	}
	$main_content .= '</div></div>';
}

$main_content .= '<table class="Table1" width="100%" cellpadding="4" cellspacing="0"><tbody>';
foreach ($packages as $packageId => $package) {
	$main_content .= '<tr><td>' . htmlspecialchars($package['label']) . '</td><td>' . number_format($package['points'], 0, ',', '.') . ' Premium Points</td><td>
		<form method="post" action="index.php?subtopic=mercadopago">
		<input type="hidden" name="package_id" value="' . htmlspecialchars($packageId) . '">
		<input type="submit" value="Pagar com Mercado Pago">
		</form></td></tr>';
}
$main_content .= '</tbody></table></div>';
