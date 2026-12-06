<?php
if(!defined('INITIALIZED'))
	exit;

$useEmailPassword = !empty($config['site']['create_account_verify_mail']) && !empty($config['site']['send_emails']);
$useVerifyCode = !empty($config['site']['verify_code']);
$serverName = htmlspecialchars((string)$config['server']['serverName']);

$reg_form_errors = array();
$prefill_name = '';
$prefill_email = '';
$account_created = false;

// PROCESS FORM SUBMISSION
if($action == "saveaccount")
{
	$reg_name = isset($_POST['reg_name']) ? strtoupper(trim((string)$_POST['reg_name'])) : '';
	$reg_email = isset($_POST['reg_email']) ? trim((string)$_POST['reg_email']) : '';
	$reg_password = isset($_POST['reg_password']) ? trim((string)$_POST['reg_password']) : '';
	$reg_password2 = isset($_POST['reg_password2']) ? trim((string)$_POST['reg_password2']) : '';
	$reg_code = isset($_POST['reg_code']) ? trim((string)$_POST['reg_code']) : '';
	$reg_rules = isset($_POST['rules']) && $_POST['rules'] === 'true';

	$prefill_name = $reg_name;
	$prefill_email = $reg_email;

	if(empty($reg_name))
		$reg_form_errors[] = "Por favor, informe o nome da conta.";
	elseif(!check_account_name($reg_name))
		$reg_form_errors[] = "Nome da conta inválido. Use apenas letras (A-Z) e números (0-9), de 1 a 32 caracteres.";

	if(empty($reg_email))
		$reg_form_errors[] = "Por favor, informe seu endereço de e-mail.";
	elseif(strlen($reg_email) > 255 || !filter_var($reg_email, FILTER_VALIDATE_EMAIL))
		$reg_form_errors[] = "O endereço de e-mail informado é inválido.";

	if(!$useEmailPassword)
	{
		if(empty($reg_password))
			$reg_form_errors[] = "Por favor, informe uma senha para sua conta.";
		elseif(!check_password($reg_password))
			$reg_form_errors[] = "A senha deve ter entre 6 e 40 caracteres válidos e não pode conter espaços.";
		elseif($reg_password !== $reg_password2)
			$reg_form_errors[] = "A confirmação de senha não confere com a senha digitada.";
	}

	if($useVerifyCode)
	{
		$string = isset($_SESSION['string']) ? strtoupper((string)$_SESSION['string']) : '';
		$userstring = strtoupper($reg_code);
		if(empty($string))
			$reg_form_errors[] = "O código de verificação expirou. Tente novamente com o novo código exibido.";
		elseif(empty($userstring))
			$reg_form_errors[] = "Por favor, digite o código de verificação da imagem.";
		elseif($string != $userstring)
			$reg_form_errors[] = "Código de verificação incorreto.";
	}

	if(!$reg_rules)
		$reg_form_errors[] = "Você precisa aceitar as regras do servidor para criar uma conta.";

	if(empty($reg_form_errors))
	{
		if($config['site']['one_email'])
		{
			$test_email_account = new Account();
			$test_email_account->findByEmail($reg_email);
			if($test_email_account->isLoaded())
				$reg_form_errors[] = "Já existe uma conta cadastrada com este endereço de e-mail.";
		}
		$account_db = new Account();
		$account_db->find($reg_name);
		if($account_db->isLoaded())
			$reg_form_errors[] = "Já existe uma conta com este nome.";
	}

	if(empty($reg_form_errors))
	{
		if($useEmailPassword)
		{
			$reg_password = '';
			for($i = 1; $i <= 6; $i++)
				$reg_password .= mt_rand(0, 9);
		}

		$reg_account = new Account();
		$reg_account->setName($reg_name);
		$reg_account->setPassword($reg_password);
		$reg_account->setEMail($reg_email);
		$reg_account->setCreateDate(time());
		$reg_account->setCreateIP(Visitor::getIP());
		$reg_account->setFlag(Website::getCountryCode(long2ip(Visitor::getIP())));
		if(isset($config['site']['newaccount_premdays']) && $config['site']['newaccount_premdays'] > 0)
		{
			$reg_account->set("premdays", $config['site']['newaccount_premdays']);
			$reg_account->set("lastday", time());
		}

		$account_saved = $reg_account->save();
		if(!$account_saved)
		{
			$database_error = !empty($reg_account->saveError) ? ' Erro no banco: ' . htmlspecialchars($reg_account->saveError) : '';
			$reg_form_errors[] = "Não foi possível criar a conta no momento." . $database_error;
		}
		else
		{
			unset($_SESSION['string']);
			$account_created = true;

			$email_notice = '';
			if($useEmailPassword)
			{
				$mailBody = '<html><body>
					<h3>Your account name and password!</h3>
					<p>You registered on <a href="'.$config['server']['url'].'"><b>'.$serverName.'</b></a> with this e-mail.</p>
					<p>Account name: <b>'.htmlspecialchars($reg_name).'</b></p>
					<p>Password: <b>'.htmlspecialchars(trim($reg_password)).'</b></p>
					</body></html>';
				$mail = new PHPMailer();
				if($config['site']['smtp_enabled'])
				{
					$mail->IsSMTP();
					$mail->Host = $config['site']['smtp_host'];
					$mail->Port = (int)$config['site']['smtp_port'];
					$mail->SMTPAuth = $config['site']['smtp_auth'];
					$mail->Username = $config['site']['smtp_user'];
					$mail->Password = $config['site']['smtp_pass'];
				}
				else
					$mail->IsMail();
				$mail->IsHTML(true);
				$mail->From = $config['site']['mail_address'];
				$mail->AddAddress($reg_email);
				$mail->Subject = $config['server']['serverName']." - Registration";
				$mail->Body = $mailBody;
				if($mail->Send())
					$email_notice = 'As informações da sua conta foram enviadas para <b>'.htmlspecialchars($reg_email).'</b>.';
				else
				{
					$reg_account->delete();
					$account_created = false;
					$reg_form_errors[] = "Erro ao enviar e-mail de confirmação. Conta não criada. Tente novamente.";
				}
			}
			elseif($config['site']['send_emails'] && $config['site']['send_register_email'])
			{
				$mailBody = '<html><body>
					<h3>Bem-vindo ao '.$serverName.'!</h3>
					<p>Sua conta foi criada com sucesso.</p>
					<p>Account name: <b>'.htmlspecialchars($reg_name).'</b></p>
					</body></html>';
				$mail = new PHPMailer();
				if($config['site']['smtp_enabled'])
				{
					$mail->IsSMTP();
					$mail->Host = $config['site']['smtp_host'];
					$mail->Port = (int)$config['site']['smtp_port'];
					$mail->SMTPAuth = $config['site']['smtp_auth'];
					$mail->Username = $config['site']['smtp_user'];
					$mail->Password = $config['site']['smtp_pass'];
				}
				else
					$mail->IsMail();
				$mail->IsHTML(true);
				$mail->From = $config['site']['mail_address'];
				$mail->AddAddress($reg_email);
				$mail->Subject = $config['server']['serverName']." - Registration";
				$mail->Body = $mailBody;
				if($mail->Send())
					$email_notice = 'Um e-mail com os dados de registro foi enviado para <b>'.htmlspecialchars($reg_email).'</b>.';
			}

			if($account_created)
			{
				$premdays_granted = isset($config['site']['newaccount_premdays']) ? (int)$config['site']['newaccount_premdays'] : 0;
				$main_content .= '
				<style>
					.ca-success-card { background:#f7ebd7; border:1px solid #9d7a52; border-radius:6px; padding:18px; color:#3b2613; font-family:Verdana,Arial,sans-serif; }
					.ca-success-header { display:flex; align-items:center; gap:10px; margin-bottom:12px; border-bottom:1px solid #d4b995; padding-bottom:10px; }
					.ca-success-badge { background:#27ae60; color:#fff; width:28px; height:28px; border-radius:50%; display:inline-flex; align-items:center; justify-content:center; font-weight:bold; font-size:16px; }
					.ca-success-title { font-size:16px; font-weight:bold; color:#1e7e34; margin:0; }
					.ca-summary-box { background:#fffaf0; border:1px solid #d8c3a5; border-radius:4px; padding:12px 14px; margin:12px 0; }
					.ca-summary-row { display:flex; justify-content:space-between; padding:5px 0; border-bottom:1px dashed #e6d6be; font-size:12px; }
					.ca-summary-row:last-child { border-bottom:none; }
					.ca-actions { display:flex; flex-wrap:wrap; gap:10px; margin-top:16px; }
					.ca-btn { display:inline-block; padding:9px 16px; border-radius:4px; text-decoration:none !important; font-weight:bold; font-size:12px; border:1px solid transparent; cursor:pointer; }
					.ca-btn-primary { background:#5a2800; color:#fff !important; border-color:#3b1a00; }
					.ca-btn-primary:hover { background:#753603; }
					.ca-btn-secondary { background:#e6d3b3; color:#3b2613 !important; border-color:#b7986c; }
					.ca-btn-secondary:hover { background:#dac29a; }
				</style>
				<div class="TableContainer">
					<div class="CaptionContainer">
						<div class="CaptionInnerContainer">
							<span class="CaptionEdgeLeftTop" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);"></span>
							<span class="CaptionEdgeRightTop" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);"></span>
							<span class="CaptionBorderTop" style="background-image:url('.$layout_name.'/images/content/table-headline-border.gif);"></span>
							<span class="CaptionVerticalLeft" style="background-image:url('.$layout_name.'/images/content/box-frame-vertical.gif);"></span>
							<div class="Text">Conta Criada com Sucesso</div>
							<span class="CaptionVerticalRight" style="background-image:url('.$layout_name.'/images/content/box-frame-vertical.gif);"></span>
							<span class="CaptionBorderBottom" style="background-image:url('.$layout_name.'/images/content/table-headline-border.gif);"></span>
							<span class="CaptionEdgeLeftBottom" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);"></span>
							<span class="CaptionEdgeRightBottom" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);"></span>
						</div>
					</div>
					<table class="Table1" cellpadding="0" cellspacing="0">
						<tr><td>
							<div class="InnerTableContainer">
								<div class="ca-success-card">
									<div class="ca-success-header">
										<span class="ca-success-badge">&#10003;</span>
										<div>
											<h3 class="ca-success-title">Bem-vindo ao '.$serverName.'!</h3>
											<div style="font-size:12px;color:#5c442d;">Sua conta já está ativa. Agora você pode entrar e criar seu primeiro personagem.</div>
										</div>
									</div>
									<div class="ca-summary-box">
										<div class="ca-summary-row"><span>Nome da Conta:</span><strong>'.htmlspecialchars($reg_name).'</strong></div>
										<div class="ca-summary-row"><span>E-mail cadastrado:</span><strong>'.htmlspecialchars($reg_email).'</strong></div>';
				if($premdays_granted > 0)
					$main_content .= '<div class="ca-summary-row"><span>Bônus Inicial (VIP):</span><strong style="color:#1e7e34;">'.$premdays_granted.' dias</strong></div>';
				$main_content .= '
									</div>';
				if(!empty($email_notice))
					$main_content .= '<p style="font-size:12px;">'.$email_notice.'</p>';
				$main_content .= '
									<p style="font-size:11px;color:#6e5237;margin:8px 0 0;">Guarde seu nome de conta e senha em local seguro e nunca os compartilhe com ninguém.</p>
									<div class="ca-actions">
										<a href="?subtopic=accountmanagement" class="ca-btn ca-btn-primary">Fazer Login e Criar Personagem</a>
										<a href="?subtopic=downloads" class="ca-btn ca-btn-secondary">Baixar Cliente</a>
										<a href="?subtopic=latestnews" class="ca-btn ca-btn-secondary">Página Inicial</a>
									</div>
								</div>
							</div>
						</td></tr>
					</table>
				</div>';
			}
		}
	}
}

// RENDER CREATE ACCOUNT FORM (initial load OR when there are validation errors)
if(!$account_created)
{
	$main_content .= '
	<style>
		.ca-wrapper { font-family:Verdana,Arial,sans-serif; color:#3b2613; }
		.ca-intro { background:#f7ebd7; border:1px solid #c9ad84; border-radius:4px; padding:10px 14px; margin-bottom:12px; font-size:12px; line-height:1.5; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px; }
		.ca-login-hint { font-size:11px; }
		.ca-login-hint a { color:#5a2800; font-weight:bold; }
		.ca-error-box { background:#fdecea; border:1px solid #e57373; color:#8b1e1e; border-radius:4px; padding:10px 14px; margin-bottom:12px; font-size:12px; }
		.ca-error-box ul { margin:6px 0 0 18px; padding:0; }
		.ca-form-grid { display:flex; flex-direction:column; gap:14px; padding:6px; }
		.ca-field { display:flex; flex-direction:column; gap:4px; }
		.ca-label-row { display:flex; justify-content:space-between; align-items:center; }
		.ca-label { font-weight:bold; font-size:12px; color:#3b2613; }
		.ca-hint { font-size:11px; color:#6e5237; }
		.ca-input-wrap { position:relative; display:flex; align-items:center; gap:6px; }
		.ca-input { width:100%; max-width:360px; padding:8px 10px; border:1px solid #b59469; border-radius:4px; background:#fffdf8; color:#2b1a0c; font-size:13px; box-sizing:border-box; }
		.ca-input:focus { outline:none; border-color:#5a2800; box-shadow:0 0 0 2px rgba(90,40,0,0.15); }
		.ca-input.is-invalid { border-color:#c0392b; background:#fff6f5; }
		.ca-input.is-valid { border-color:#27ae60; }
		.ca-toggle-pw { padding:7px 10px; font-size:11px; background:#e6d3b3; border:1px solid #b59469; border-radius:4px; cursor:pointer; color:#3b2613; font-weight:bold; }
		.ca-toggle-pw:hover { background:#dac29a; }
		.ca-status { font-size:11px; min-height:16px; font-weight:bold; }
		.ca-pw-meter { width:100%; max-width:360px; height:6px; background:#e2cfb2; border-radius:3px; overflow:hidden; margin-top:2px; }
		.ca-pw-meter-bar { height:100%; width:0%; transition:width 0.2s ease, background-color 0.2s ease; }
		.ca-captcha-row { display:flex; align-items:center; gap:10px; flex-wrap:wrap; }
		.ca-captcha-img { border:1px solid #9d7a52; border-radius:4px; height:34px; background:#676767; }
		.ca-refresh-btn { padding:6px 10px; font-size:11px; background:#e6d3b3; border:1px solid #b59469; border-radius:4px; cursor:pointer; color:#3b2613; font-weight:bold; }
		.ca-refresh-btn:hover { background:#dac29a; }
		.ca-rules-box { width:100%; box-sizing:border-box; height:130px; padding:8px; border:1px solid #b59469; border-radius:4px; background:#fffdf8; font-size:11px; color:#3b2613; resize:vertical; }
		.ca-checkbox-row { display:flex; align-items:center; gap:8px; font-size:12px; cursor:pointer; user-select:none; padding:4px 0; }
		.ca-actions { display:flex; align-items:center; gap:10px; flex-wrap:wrap; margin-top:6px; padding-top:10px; border-top:1px solid #d4b995; }
		.ca-btn-submit { background:#5a2800; color:#fff; border:1px solid #3b1a00; padding:10px 22px; font-size:13px; font-weight:bold; border-radius:4px; cursor:pointer; }
		.ca-btn-submit:hover { background:#753603; }
		.ca-btn-cancel { display:inline-block; background:#e6d3b3; color:#3b2613 !important; border:1px solid #b59469; padding:9px 16px; font-size:12px; font-weight:bold; border-radius:4px; text-decoration:none !important; }
		.ca-btn-cancel:hover { background:#dac29a; }
		.ca-inline-err { color:#c0392b; font-size:11px; font-weight:bold; display:none; }
	</style>
	<div class="ca-wrapper">';

	if($logged)
	{
		$main_content .= '<div class="ca-intro" style="background:#eef6ee;border-color:#8bc34a;">
			<span>Você já está conectado na conta <strong>'.htmlspecialchars($account_logged->getName()).'</strong>.</span>
			<a href="?subtopic=accountmanagement" style="font-weight:bold;color:#1e7e34;">Ir para Gerenciar Conta &rarr;</a>
		</div>';
	}

	$main_content .= '<div class="ca-intro">
		<div>Crie sua conta no <strong>'.$serverName.'</strong> em menos de 1 minuto para começar a jogar.</div>
		<div class="ca-login-hint">Já tem uma conta? <a href="?subtopic=accountmanagement">Fazer Login</a></div>
	</div>';

	if(!empty($reg_form_errors))
	{
		$main_content .= '<div class="ca-error-box" id="caServerErrors">
			<strong>Corrija os seguintes erros antes de continuar:</strong>
			<ul>';
		foreach($reg_form_errors as $err)
			$main_content .= '<li>'.htmlspecialchars($err).'</li>';
		$main_content .= '</ul></div>';
	}

	$main_content .= '
	<div class="TableContainer">
		<div class="CaptionContainer">
			<div class="CaptionInnerContainer">
				<span class="CaptionEdgeLeftTop" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionEdgeRightTop" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionBorderTop" style="background-image:url('.$layout_name.'/images/content/table-headline-border.gif);"></span>
				<span class="CaptionVerticalLeft" style="background-image:url('.$layout_name.'/images/content/box-frame-vertical.gif);"></span>
				<div class="Text">Criar Conta no '.$serverName.'</div>
				<span class="CaptionVerticalRight" style="background-image:url('.$layout_name.'/images/content/box-frame-vertical.gif);"></span>
				<span class="CaptionBorderBottom" style="background-image:url('.$layout_name.'/images/content/table-headline-border.gif);"></span>
				<span class="CaptionEdgeLeftBottom" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionEdgeRightBottom" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);"></span>
			</div>
		</div>
		<table class="Table1" cellpadding="0" cellspacing="0">
			<tr><td>
				<div class="InnerTableContainer">
					<form id="caForm" action="?subtopic=createaccount&action=saveaccount" method="post" novalidate>
						<div class="ca-form-grid">

							<div class="ca-field">
								<label class="ca-label" for="account_name">Nome da Conta (Account Name) *</label>
								<div class="ca-input-wrap">
									<input type="text" id="account_name" name="reg_name" class="ca-input" value="'.htmlspecialchars($prefill_name).'" maxlength="32" autocomplete="username" placeholder="Ex: PLAYER123" required>
								</div>
								<div class="ca-status" id="acc_name_check"><span class="ca-hint">Use apenas letras (A-Z) e números (0-9), sem espaços.</span></div>
								<div class="ca-inline-err" id="err_account_name"></div>
							</div>

							<div class="ca-field">
								<label class="ca-label" for="email">Endereço de E-mail *</label>
								<div class="ca-input-wrap">
									<input type="email" id="email" name="reg_email" class="ca-input" value="'.htmlspecialchars($prefill_email).'" maxlength="255" autocomplete="email" placeholder="seu@email.com" required>
								</div>
								<div class="ca-status" id="email_check"><span class="ca-hint">Necessário apenas para recuperação da conta (sem confirmação por e-mail no momento).</span></div>
								<div class="ca-inline-err" id="err_email"></div>
							</div>';

	if(!$useEmailPassword)
	{
		$main_content .= '
							<div class="ca-field">
								<label class="ca-label" for="passor">Senha *</label>
								<div class="ca-input-wrap">
									<input type="password" id="passor" name="reg_password" class="ca-input" value="" minlength="6" maxlength="40" autocomplete="new-password" placeholder="Mínimo 6 caracteres, sem espaços" required>
									<button type="button" class="ca-toggle-pw" data-target="passor">Mostrar</button>
								</div>
								<div class="ca-pw-meter"><div class="ca-pw-meter-bar" id="pwMeterBar"></div></div>
								<div class="ca-status" id="pw_strength_text"><span class="ca-hint">Entre 6 e 40 caracteres, sem espaços.</span></div>
								<div class="ca-inline-err" id="err_passor"></div>
							</div>

							<div class="ca-field">
								<label class="ca-label" for="passor2">Confirmar Senha *</label>
								<div class="ca-input-wrap">
									<input type="password" id="passor2" name="reg_password2" class="ca-input" value="" minlength="6" maxlength="40" autocomplete="new-password" placeholder="Digite a senha novamente" required>
									<button type="button" class="ca-toggle-pw" data-target="passor2">Mostrar</button>
								</div>
								<div class="ca-status" id="pw_match_text"></div>
								<div class="ca-inline-err" id="err_passor2"></div>
							</div>';
	}

	if($useVerifyCode)
	{
		$main_content .= '
							<div class="ca-field">
								<label class="ca-label" for="verify">Código de Verificação *</label>
								<div class="ca-captcha-row">
									<img id="caCaptchaImg" class="ca-captcha-img" src="?subtopic=imagebuilder&amp;image_refresher='.mt_rand(1, 99999).'" alt="Código de verificação">
									<button type="button" class="ca-refresh-btn" id="caRefreshCaptcha">&#8635; Novo código</button>
								</div>
								<div class="ca-input-wrap" style="margin-top:4px;">
									<input type="text" id="verify" name="reg_code" class="ca-input" style="max-width:200px;text-transform:uppercase;" value="" maxlength="10" autocomplete="off" placeholder="Digite os 4 caracteres" required>
								</div>
								<div class="ca-inline-err" id="err_verify"></div>
							</div>';
	}

	$main_content .= '
							<div class="ca-field">
								<label class="ca-label">Regras do '.$serverName.'</label>
								<textarea class="ca-rules-box" readonly>';
	include("pages/tibiarules.php");
	$main_content .= '</textarea>
								<label class="ca-checkbox-row" for="rules">
									<input type="checkbox" name="rules" id="rules" value="true">
									<span>Li e concordo com as <strong>Regras do '.$serverName.'</strong>.</span>
								</label>
								<div class="ca-inline-err" id="err_rules"></div>
							</div>

							<div class="ca-actions">
								<button type="submit" class="ca-btn-submit">Criar Conta</button>
								<a href="?subtopic=latestnews" class="ca-btn-cancel">Cancelar</a>
							</div>

						</div>
					</form>
				</div>
			</td></tr>
		</table>
	</div>
	</div>

	<script type="text/javascript">
	(function() {
		var usePassword = '.($useEmailPassword ? 'false' : 'true').';
		var useVerify = '.($useVerifyCode ? 'true' : 'false').';

		var accInput = document.getElementById("account_name");
		var emailInput = document.getElementById("email");
		var pass1 = document.getElementById("passor");
		var pass2 = document.getElementById("passor2");
		var verifyInput = document.getElementById("verify");
		var rulesCheckbox = document.getElementById("rules");
		var form = document.getElementById("caForm");

		var accTimer = null;
		var emailTimer = null;

		function setInlineErr(id, msg, inputEl) {
			var el = document.getElementById(id);
			if (!el) return;
			if (msg) {
				el.textContent = msg;
				el.style.display = "block";
				if (inputEl) { inputEl.classList.add("is-invalid"); inputEl.classList.remove("is-valid"); }
			} else {
				el.textContent = "";
				el.style.display = "none";
				if (inputEl) { inputEl.classList.remove("is-invalid"); }
			}
		}

		function fetchText(url, cb) {
			if (window.fetch) {
				fetch(url, { credentials: "same-origin" })
					.then(function(r) { return r.text(); })
					.then(cb)
					.catch(function() {});
			} else {
				var xhr = new XMLHttpRequest();
				xhr.onreadystatechange = function() {
					if (xhr.readyState === 4 && xhr.status === 200) cb(xhr.responseText);
				};
				xhr.open("GET", url, true);
				xhr.send(null);
			}
		}

		function checkAccount() {
			var val = accInput.value.trim();
			var statusEl = document.getElementById("acc_name_check");
			setInlineErr("err_account_name", "", accInput);
			if (!val) {
				statusEl.innerHTML = \'<span class="ca-hint">Use apenas letras (A-Z) e números (0-9), sem espaços.</span>\';
				return;
			}
			if (!/^[a-zA-Z0-9]{1,32}$/.test(val)) {
				statusEl.innerHTML = \'<span style="color:#c0392b;">Use apenas letras (A-Z) e números (0-9), máx. 32 caracteres.</span>\';
				accInput.classList.add("is-invalid");
				return;
			}
			statusEl.innerHTML = \'<span class="ca-hint">Verificando disponibilidade...</span>\';
			fetchText("?subtopic=ajax_check_account&account=" + encodeURIComponent(val) + "&uid=" + Math.random(), function(html) {
				statusEl.innerHTML = html;
				if (html.indexOf("#1e7e34") !== -1) accInput.classList.add("is-valid");
			});
		}

		function checkEmail() {
			var val = emailInput.value.trim();
			var statusEl = document.getElementById("email_check");
			setInlineErr("err_email", "", emailInput);
			if (!val) {
				statusEl.innerHTML = \'<span class="ca-hint">Necessário apenas para recuperação da conta (sem confirmação por e-mail no momento).</span>\';
				return;
			}
			if (!/^[^\\s@]+@[^\\s@]+\\.[^\\s@]{2,}$/.test(val)) {
				statusEl.innerHTML = \'<span style="color:#c0392b;">Formato de e-mail inválido.</span>\';
				emailInput.classList.add("is-invalid");
				return;
			}
			statusEl.innerHTML = \'<span class="ca-hint">Verificando e-mail...</span>\';
			fetchText("?subtopic=ajax_check_email&email=" + encodeURIComponent(val) + "&uid=" + Math.random(), function(html) {
				statusEl.innerHTML = html;
				if (html.indexOf("#1e7e34") !== -1) emailInput.classList.add("is-valid");
			});
		}

		if (accInput) {
			accInput.addEventListener("input", function() {
				clearTimeout(accTimer);
				accTimer = setTimeout(checkAccount, 300);
			});
			if (accInput.value.trim() !== "") checkAccount();
		}

		if (emailInput) {
			emailInput.addEventListener("input", function() {
				clearTimeout(emailTimer);
				emailTimer = setTimeout(checkEmail, 350);
			});
			if (emailInput.value.trim() !== "") checkEmail();
		}

		function updatePasswordUI() {
			if (!pass1) return;
			var val = pass1.value;
			var bar = document.getElementById("pwMeterBar");
			var txt = document.getElementById("pw_strength_text");
			setInlineErr("err_passor", "", pass1);

			if (!val) {
				bar.style.width = "0%";
				txt.innerHTML = \'<span class="ca-hint">Entre 6 e 40 caracteres, sem espaços.</span>\';
			} else if (/\\s/.test(val)) {
				bar.style.width = "20%";
				bar.style.backgroundColor = "#c0392b";
				txt.innerHTML = \'<span style="color:#c0392b;">A senha não pode conter espaços.</span>\';
			} else if (val.length < 6) {
				bar.style.width = "30%";
				bar.style.backgroundColor = "#e67e22";
				txt.innerHTML = \'<span style="color:#e67e22;">Muito curta (mínimo 6 caracteres).</span>\';
			} else {
				var score = 1;
				if (val.length >= 10) score++;
				if (/[A-Z]/.test(val) && /[a-z]/.test(val)) score++;
				if (/[0-9]/.test(val)) score++;
				if (/[^A-Za-z0-9]/.test(val)) score++;
				if (score <= 2) {
					bar.style.width = "55%";
					bar.style.backgroundColor = "#f39c12";
					txt.innerHTML = \'<span style="color:#b7791f;">Força média — adicione números ou maiúsculas.</span>\';
				} else if (score === 3) {
					bar.style.width = "80%";
					bar.style.backgroundColor = "#2ecc71";
					txt.innerHTML = \'<span style="color:#1e7e34;">Senha boa!</span>\';
				} else {
					bar.style.width = "100%";
					bar.style.backgroundColor = "#1e7e34";
					txt.innerHTML = \'<span style="color:#1e7e34;">Senha forte!</span>\';
				}
			}
			updateMatchUI();
		}

		function updateMatchUI() {
			if (!pass1 || !pass2) return;
			var matchEl = document.getElementById("pw_match_text");
			setInlineErr("err_passor2", "", pass2);
			if (!pass2.value) {
				matchEl.innerHTML = "";
				return;
			}
			if (pass1.value === pass2.value) {
				matchEl.innerHTML = \'<span style="color:#1e7e34;">As senhas conferem!</span>\';
				pass2.classList.add("is-valid");
			} else {
				matchEl.innerHTML = \'<span style="color:#c0392b;">As senhas não conferem.</span>\';
				pass2.classList.add("is-invalid");
			}
		}

		if (pass1) pass1.addEventListener("input", updatePasswordUI);
		if (pass2) pass2.addEventListener("input", updateMatchUI);

		var toggles = document.querySelectorAll(".ca-toggle-pw");
		for (var i = 0; i < toggles.length; i++) {
			toggles[i].addEventListener("click", function() {
				var target = document.getElementById(this.getAttribute("data-target"));
				if (!target) return;
				if (target.type === "password") {
					target.type = "text";
					this.textContent = "Ocultar";
				} else {
					target.type = "password";
					this.textContent = "Mostrar";
				}
			});
		}

		var refreshBtn = document.getElementById("caRefreshCaptcha");
		if (refreshBtn) {
			refreshBtn.addEventListener("click", function() {
				var img = document.getElementById("caCaptchaImg");
				if (img) img.src = "?subtopic=imagebuilder&image_refresher=" + Date.now();
				if (verifyInput) { verifyInput.value = ""; verifyInput.focus(); }
			});
		}

		if (form) {
			form.addEventListener("submit", function(e) {
				var firstInvalid = null;

				var accVal = accInput.value.trim();
				if (!accVal) {
					setInlineErr("err_account_name", "Informe o nome da conta.", accInput);
					firstInvalid = firstInvalid || accInput;
				} else if (!/^[a-zA-Z0-9]{1,32}$/.test(accVal)) {
					setInlineErr("err_account_name", "Use apenas letras (A-Z) e números (0-9), de 1 a 32 caracteres.", accInput);
					firstInvalid = firstInvalid || accInput;
				} else {
					setInlineErr("err_account_name", "", accInput);
				}

				var emailVal = emailInput.value.trim();
				if (!emailVal) {
					setInlineErr("err_email", "Informe seu endereço de e-mail.", emailInput);
					firstInvalid = firstInvalid || emailInput;
				} else if (!/^[^\\s@]+@[^\\s@]+\\.[^\\s@]{2,}$/.test(emailVal)) {
					setInlineErr("err_email", "Informe um e-mail válido.", emailInput);
					firstInvalid = firstInvalid || emailInput;
				} else {
					setInlineErr("err_email", "", emailInput);
				}

				if (usePassword && pass1 && pass2) {
					var p1 = pass1.value;
					var p2 = pass2.value;
					if (!p1) {
						setInlineErr("err_passor", "Informe uma senha.", pass1);
						firstInvalid = firstInvalid || pass1;
					} else if (/\\s/.test(p1) || p1.length < 6 || p1.length > 40) {
						setInlineErr("err_passor", "A senha deve ter entre 6 e 40 caracteres e não conter espaços.", pass1);
						firstInvalid = firstInvalid || pass1;
					} else {
						setInlineErr("err_passor", "", pass1);
					}

					if (!p2) {
						setInlineErr("err_passor2", "Repita a senha.", pass2);
						firstInvalid = firstInvalid || pass2;
					} else if (p1 !== p2) {
						setInlineErr("err_passor2", "As senhas não conferem.", pass2);
						firstInvalid = firstInvalid || pass2;
					} else {
						setInlineErr("err_passor2", "", pass2);
					}
				}

				if (useVerify && verifyInput) {
					if (!verifyInput.value.trim()) {
						setInlineErr("err_verify", "Digite o código de verificação da imagem.", verifyInput);
						firstInvalid = firstInvalid || verifyInput;
					} else {
						setInlineErr("err_verify", "", verifyInput);
					}
				}

				if (rulesCheckbox && !rulesCheckbox.checked) {
					setInlineErr("err_rules", "Você precisa aceitar as regras do servidor.", null);
					firstInvalid = firstInvalid || rulesCheckbox;
				} else {
					setInlineErr("err_rules", "", null);
				}

				if (firstInvalid) {
					e.preventDefault();
					firstInvalid.focus();
				}
			});
		}
	})();
	</script>';
}
