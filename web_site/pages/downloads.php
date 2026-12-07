<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/headline-downloadclient.gif" alt="Contentbox headline">
<?php
$clientVersion = htmlspecialchars($config['server']['clientVersionStr'] ?? '11.71');
$serverName = htmlspecialchars($config['server']['serverName'] ?? 'OTServer');
$exeName = $serverName . '-' . $clientVersion . '.exe';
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
					<td style="text-align:center;">
						<a href="/download/client.zip">Baixar Tibia Client ' . $clientVersion . ' (configurado)</a>
					</td>
				</tr>
				<tr>
					<td style="padding:15px;text-align:center;">
						O client (OTClientV8) ja vem configurado automaticamente para este servidor. Baixe o arquivo, extraia e execute o <b>' . $exeName . '</b>.
					</td>
				</tr>
			</table>
		</div>
	</div>
</div>
';
