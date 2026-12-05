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
if ($config['mercadopago']['environment'] === 'production') {
	if ($config['mercadopago']['public_url'] === '' || strpos($config['mercadopago']['public_url'], 'https://') !== 0) {
		$main_content .= '<div class="TableContainer"><div class="InnerTableContainer"><b>Configuracao incompleta: MERCADOPAGO_PUBLIC_URL deve usar HTTPS em producao.</b></div></div>';
		return;
	}
	if ($config['mercadopago']['webhook_secret'] === '') {
		$main_content .= '<div class="TableContainer"><div class="InnerTableContainer"><b>Configuracao incompleta: MERCADOPAGO_WEBHOOK_SECRET e obrigatorio em producao.</b></div></div>';
		return;
	}
}

$packages = mercadopagoPackages();
$baseUrl = $config['mercadopago']['public_url'] !== '' ? $config['mercadopago']['public_url'] : ('http://' . $_SERVER['HTTP_HOST']);
$error = '';

if (!isset($_SESSION['mercadopago_csrf'])) {
	$_SESSION['mercadopago_csrf'] = bin2hex(random_bytes(32));
}
$csrfToken = $_SESSION['mercadopago_csrf'];

if (isset($_POST['package_id']) && $_SERVER['REQUEST_METHOD'] === 'POST') {
	if (!isset($_POST['csrf_token']) || !hash_equals($csrfToken, (string) $_POST['csrf_token'])) {
		$error = 'Sessao de pagamento invalida. Atualize a pagina e tente novamente.';
	} else
	{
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

		$totalAmount = number_format($package['amount_cents'] / 100, 2, '.', '');
		$payer = array();
		if (!empty($account_logged->getMail()) && filter_var($account_logged->getMail(), FILTER_VALIDATE_EMAIL)) {
			$payer['email'] = $account_logged->getMail();
		}
		$body = array(
			'type' => 'online',
			'processing_mode' => 'manual',
			'capture_mode' => 'automatic_async',
			'total_amount' => $totalAmount,
			'external_reference' => $externalReference,
			'expiration_time' => 'P1D',
			'description' => $package['points'] . ' Premium Points - ' . $config['server']['serverName'],
			'items' => array(array(
				'title' => $package['points'] . ' Premium Points - ' . $config['server']['serverName'],
				'quantity' => 1,
				'unit_price' => $totalAmount
			)),
			'config' => array(
				'online' => array(
					'success_url' => $baseUrl . '/index.php?subtopic=mercadopago&order=' . urlencode($externalReference),
					'failure_url' => $baseUrl . '/index.php?subtopic=mercadopago&order=' . urlencode($externalReference),
					'pending_url' => $baseUrl . '/index.php?subtopic=mercadopago&order=' . urlencode($externalReference),
					'auto_return' => 'approved'
				)
			)
		);
		if (!empty($payer)) {
			$body['payer'] = $payer;
		}
		$result = mercadopagoApiRequest(
			'POST',
			'/v1/orders',
			$config['mercadopago']['access_token'],
			$body,
			$externalReference
		);
		if (!$result['ok'] || empty($result['body']['id']) || empty($result['body']['checkout_url'])) {
			$SQL->prepare('UPDATE mercadopago_orders SET status = :status, last_error = :error, updated_at = NOW() WHERE external_reference = :reference')
				->execute(array(
					':status' => 'failed',
					':error' => 'Falha ao criar order',
					':reference' => $externalReference
				));
			$error = 'Nao foi possivel iniciar o pagamento. Tente novamente.';
		} else {
			$orderId = (string) $result['body']['id'];
			$SQL->prepare('UPDATE mercadopago_orders SET order_id = :order_id, preference_id = :order_id, updated_at = NOW() WHERE external_reference = :reference')
				->execute(array(':order_id' => $orderId, ':reference' => $externalReference));
			$checkoutUrl = $result['body']['checkout_url'];
			header('Location: ' . $checkoutUrl);
			exit;
		}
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
		<input type="hidden" name="csrf_token" value="' . htmlspecialchars($csrfToken) . '">
		<input type="submit" value="Pagar com Mercado Pago">
		</form></td></tr>';
}
$main_content .= '</tbody></table></div>';
