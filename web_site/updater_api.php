<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
header('Pragma: no-cache');

$manifestUrl = 'http://otserver-client/updater/manifest.json';
$ctx = stream_context_create([
    'http' => [
        'timeout' => 5,
        'ignore_errors' => true,
    ],
]);

$rawManifest = @file_get_contents($manifestUrl, false, $ctx);
if ($rawManifest === false || $rawManifest === '') {
    http_response_code(503);
    echo json_encode([
        'error' => 'Servico de atualizacao temporariamente indisponivel. Baixe o cliente mais recente no site.',
    ], JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
    exit;
}

$manifest = json_decode($rawManifest, true);
if (!is_array($manifest) || !isset($manifest['files']) || !is_array($manifest['files'])) {
    http_response_code(500);
    echo json_encode([
        'error' => 'Manifesto de atualizacao invalido no servidor.',
    ], JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
    exit;
}

$rawBody = file_get_contents('php://input');
$requestData = is_string($rawBody) && $rawBody !== '' ? json_decode($rawBody, true) : [];
if (!is_array($requestData)) {
    $requestData = [];
}

$scheme = 'http';
if (!empty($_SERVER['HTTP_X_FORWARDED_PROTO'])) {
    $forwardedProto = strtolower(trim(explode(',', (string)$_SERVER['HTTP_X_FORWARDED_PROTO'])[0]));
    if ($forwardedProto === 'https' || $forwardedProto === 'http') {
        $scheme = $forwardedProto;
    }
} elseif (!empty($_SERVER['HTTPS']) && strtolower((string)$_SERVER['HTTPS']) !== 'off') {
    $scheme = 'https';
}

$host = !empty($_SERVER['HTTP_X_FORWARDED_HOST'])
    ? trim(explode(',', (string)$_SERVER['HTTP_X_FORWARDED_HOST'])[0])
    : (string)($_SERVER['HTTP_HOST'] ?? '127.0.0.1');

$baseUrl = $scheme . '://' . $host;

$platform = strtoupper((string)($requestData['platform'] ?? ''));
$clientVersionCode = (int)($requestData['version'] ?? 0);
$engine = strtolower(trim((string)($requestData['engine'] ?? '')));

$isLegacyV8 = ($engine !== 'redemption') && (
    ($clientVersionCode > 0 && $clientVersionCode < 10410)
    || $platform === 'WIN32-D3D9'
);
if ($isLegacyV8) {
    $appVer = (string)($manifest['appVersion'] ?? '1.4.14');
    $downloadsUrl = $baseUrl . '/?subtopic=downloads';
    echo json_encode([
        'error' => 'Esta versao utiliza o cliente legado (OTClientV8) e nao pode migrar automaticamente. Baixe o novo cliente unificado (v' . $appVer . ') em: ' . $downloadsUrl,
        'downloadUrl' => $downloadsUrl,
        'appVersion' => $appVer,
        'appVersionCode' => (int)($manifest['appVersionCode'] ?? 10414),
    ], JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
    exit;
}

$binaries = is_array($manifest['binaries'] ?? null) ? $manifest['binaries'] : [];
$selectedBinary = null;

if (isset($binaries['win64']) && is_array($binaries['win64'])) {
    $selectedBinary = $binaries['win64'];
} elseif ($platform === 'WIN32-WGL' && isset($binaries['gl']) && is_array($binaries['gl'])) {
    $selectedBinary = $binaries['gl'];
} elseif (isset($binaries['dx']) && is_array($binaries['dx'])) {
    $selectedBinary = $binaries['dx'];
}

$response = [
    'url' => $baseUrl . '/updater/files',
    'files' => $manifest['files'],
    'keepFiles' => false,
    'appVersion' => (string)($manifest['appVersion'] ?? '1.0.0'),
    'appVersionCode' => (int)($manifest['appVersionCode'] ?? 10000),
    'gameVersion' => (string)($manifest['gameVersion'] ?? '14.12'),
    'downloadUrl' => $baseUrl . '/?subtopic=downloads',
];

if ($selectedBinary !== null && !empty($selectedBinary['file']) && !empty($selectedBinary['checksum'])) {
    $response['binary'] = [
        'file' => (string)$selectedBinary['file'],
        'checksum' => strtolower((string)$selectedBinary['checksum']),
    ];
}

echo json_encode($response, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
