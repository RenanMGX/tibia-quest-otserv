<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/headline-downloadclient.gif" alt="Contentbox headline">
<?php
$clientVersion = htmlspecialchars($config['server']['clientVersionStr'] ?? '14.12');
$clientAppVersion = $config['site']['clientAppVersion'] ?? ($config['server']['clientAppVersion'] ?? '1.0.0');
$manifestCtx = stream_context_create(['http' => ['timeout' => 1, 'ignore_errors' => true]]);
$manifestRaw = @file_get_contents('http://otserver-client/updater/manifest.json', false, $manifestCtx);
$exeName = 'otclient.exe';
$hasBundledExe = false;
if ($manifestRaw !== false && $manifestRaw !== '') {
	$manifestData = json_decode($manifestRaw, true);
	if (is_array($manifestData)) {
		if (!empty($manifestData['appVersion'])) {
			$clientAppVersion = (string)$manifestData['appVersion'];
		}
		if (!empty($manifestData['exeName'])) {
			$exeName = htmlspecialchars((string)$manifestData['exeName']);
		}
		if (!empty($manifestData['binaries']['win64']['file'])) {
			$hasBundledExe = true;
		}
	}
}
$clientAppVersionEsc = htmlspecialchars($clientAppVersion);
$serverName = htmlspecialchars($config['server']['serverName'] ?? 'OTServer');
$isWebClientOnline = isset($config['status']['serverStatus_online']) && (int)$config['status']['serverStatus_online'] === 1;
$webClientBtnAttrs = $isWebClientOnline ? 'href="/play/" target="_blank" rel="noopener"' : 'aria-disabled="true"';
$webClientBtnClass = $isWebClientOnline ? '' : ' is-disabled';
$webClientBtnLabel = $isWebClientOnline ? 'Jogar no Navegador' : 'Servidor Offline';
$webClientBtnTitle = $isWebClientOnline ? 'Jogar direto pelo navegador sem download' : 'Servidor offline no momento';
$zipLinkSuffix = $hasBundledExe
	? ' (auto-atualizavel)'
	: ' (pacote de assets/modulos — sem ' . $exeName . ' nesta build Docker)';
$exeNoticeHtml = $hasBundledExe
	? 'O client unificado (OTClient Redemption) ja vem configurado automaticamente para este servidor e possui <b>atualizacao automatica</b> ao abrir. Baixe o arquivo, extraia e execute o <b>' . $exeName . '</b>.<br/>
						<span style="font-size:12px;">Caso esteja usando uma versao antiga (OTClientV8) ou a atualizacao automatica falhe, baixe esta versao mais recente para conseguir logar.</span>'
	: 'O client unificado (OTClient Redemption) esta pronto para jogar imediatamente pelo botao <b>Jogar no Navegador</b> acima.<br/>
						<span style="font-size:12px;color:#8B0000;"><b>Aviso Desktop Windows:</b> este container Docker nao empacotou <b>' . $exeName . '</b> dentro de <code>client.zip</code> (build Win64 compilada via GitHub Actions: <i>Build OTClient Redemption Desktop</i>). Extraia o zip apenas como pasta de dados junto ao <b>' . $exeName . '</b>.</span>';
$downloadBadge = $hasBundledExe ? 'Windows x64 (.zip) &bull; Auto-Atualizavel' : 'Pacote de Dados (.zip)';
$downloadBtnTitle = 'Baixar Tibia Client ' . $clientVersion . ' - Cliente v' . $clientAppVersionEsc . $zipLinkSuffix;
$downloadIconSvg = '<svg viewBox="0 0 16 16" width="15" height="15" fill="currentColor" aria-hidden="true"><path d="M8 1a1 1 0 0 1 1 1v6.586l2.293-2.293a1 1 0 1 1 1.414 1.414l-4 4a1 1 0 0 1-1.414 0l-4-4a1 1 0 1 1 1.414-1.414L7 8.586V2a1 1 0 0 1 1-1z"/><path d="M2 13a1 1 0 0 1 1-1h10a1 1 0 1 1 0 2H3a1 1 0 0 1-1-1z"/></svg>';
$main_content .= '
<div class="TableContainer">
	<div class="Table1">
		<div class="CaptionContainer">
			<div class="CaptionInnerContainer">
				<div class="Text">Download Client</div>
			</div>
		</div>
		<div class="InnerTableContainer">
			<table width="100%">
				<tr>
					<td style="text-align:center;">
						<img style="width:180px;height:180px;border:0;" src="layouts/tibiacom/images/content/download_windows.gif" alt="Tibia ' . $clientVersion . ' client" />
					</td>
				</tr>
				<tr>
					<td style="text-align:center;padding:8px 10px 12px 10px;">
						<div class="downloads-cta-actions">
							<a ' . $webClientBtnAttrs . ' class="tibia-play-btn tibia-play-btn--hero' . $webClientBtnClass . '" data-webclient-btn="1" data-play-href="/play/" data-online-label="Jogar no Navegador" data-offline-label="Servidor Offline" title="' . $webClientBtnTitle . '">
								<span class="tibia-play-btn-icon">&#9654;</span>
								<span class="tibia-play-btn-label">' . $webClientBtnLabel . '</span>
							</a>
							<a href="/download/client.zip?v=' . rawurlencode($clientAppVersion) . '" download="' . htmlspecialchars($serverName . '-client-v' . $clientAppVersion . '.zip') . '" class="tibia-download-btn" title="' . $downloadBtnTitle . '">
								<span class="tibia-download-btn-icon">' . $downloadIconSvg . '</span>
								<span>Baixar Client Windows</span>
							</a>
						</div>
						<div class="downloads-meta-bar">
							<span><b>Versao do Jogo:</b> ' . $clientVersion . '</span>
							<span>&bull;</span>
							<span><b>Cliente:</b> v' . $clientAppVersionEsc . '</span>
							<span class="downloads-meta-badge">' . $downloadBadge . '</span>
						</div>
					</td>
				</tr>
				<tr>
					<td style="padding:15px;text-align:center;">
						' . $exeNoticeHtml . '
					</td>
				</tr>
				<tr>
					<td style="padding:0 15px 15px 15px;text-align:center;font-size:12px;">
						<b>Aviso do Windows (SmartScreen / Smart App Control):</b> Como este client open-source nao possui certificado comercial pago:<br/>
						&bull; Se aparecer <i>&quot;O Windows protegeu o computador&quot;</i>, clique em <b>Mais informacoes</b> &rarr; <b>Executar assim mesmo</b>.<br/>
						&bull; No Windows 11, se o <b>Controle Inteligente de Aplicativo (Smart App Control)</b> bloquear sem opcao de executar, e necessario desativa-lo em <i>Seguranca do Windows &rarr; Controle de aplicativos e do navegador</i> (ou rodar no Windows Sandbox).
					</td>
				</tr>
			</table>
		</div>
	</div>
</div>
';
