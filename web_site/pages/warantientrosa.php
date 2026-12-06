<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark  = $config['site']['darkborder'];
$light = $config['site']['lightborder'];
$serverName = htmlspecialchars($config['server']['serverName']);

$main_content .= '
<style>
	.war-builder { background: '.$dark.'; border: 1px solid #8a7352; padding: 10px; margin-bottom: 12px; }
	.war-builder-grid { display: flex; flex-wrap: wrap; gap: 8px; }
	.war-field { flex: 1 1 155px; display: flex; flex-direction: column; gap: 3px; }
	.war-field label { font-size: 11px; font-weight: bold; color: #5A2800; }
	.war-field input, .war-field select { padding: 4px 6px; border: 1px solid #8a7352; background: #fff; font-size: 12px; }
	.war-cmd-box { margin-top: 10px; background: '.$light.'; border: 1px solid #8a7352; padding: 8px; }
	.war-cmd-row { display: flex; align-items: center; gap: 8px; margin: 4px 0; flex-wrap: wrap; }
	.war-cmd-code { flex: 1 1 260px; font-family: Consolas, monospace; font-size: 12px; background: #fff; border: 1px solid #b59d79; padding: 5px 8px; color: #b30000; font-weight: bold; }
	.war-copy-btn { padding: 4px 10px; background: '.$vdark.'; color: #fff; border: 1px solid #3a230a; cursor: pointer; font-size: 11px; font-weight: bold; border-radius: 2px; }
	.war-copy-btn:hover { opacity: 0.9; }
</style>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="'.$vdark.'"><td class="white"><b>Área Anti-Entrosa — '.$serverName.'</b></td></tr>
	<tr bgcolor="'.$dark.'">
		<td style="line-height:1.5;">
			O sistema <b>Anti-Entrosa</b> permite que <b>2 guilds</b> travem batalhas em mapas isolados sem interferência de outros jogadores.
			O tempo padrão de cada batalha é de <b>60 minutos</b> (estendido automaticamente caso nenhuma outra guild solicite o mapa).
			Após o envio do convite, o líder da guild inimiga tem <b>2 minutos</b> para aceitar.
		</td>
	</tr>
</table>
<br />

<div class="war-builder">
	<div style="font-weight:bold; color:#5A2800; margin-bottom:8px;">Gerador Interativo de Comandos (/citywar)</div>
	<div class="war-builder-grid">
		<div class="war-field">
			<label for="cwMap">Mapa</label>
			<select id="cwMap">
				<option value="edron">Edron (Edron vs Cormaya)</option>
				<option value="carlin">Carlin</option>
				<option value="darashia">Darashia</option>
				<option value="ankrahmun">Ankrahmun</option>
				<option value="libertybay">Liberty Bay</option>
			</select>
		</div>
		<div class="war-field">
			<label for="cwEnemy">Guild Inimiga</label>
			<input type="text" id="cwEnemy" value="Enemy Guild" placeholder="Nome exato da guild" />
		</div>
		<div class="war-field">
			<label for="cwYourGuild">Sua Guild (para Accept)</label>
			<input type="text" id="cwYourGuild" value="Sua Guild" placeholder="Nome da sua guild" />
		</div>
		<div class="war-field">
			<label for="cwP1">Runas &amp; Spells (Param 1)</label>
			<select id="cwP1">
				<option value="default">default (Todas liberadas)</option>
				<option value="onlysd">onlysd (Apenas SD / bloqueia área)</option>
			</select>
		</div>
		<div class="war-field">
			<label for="cwP2">Magias de Área / UE (Param 2)</label>
			<select id="cwP2">
				<option value="default">default (UE liberada)</option>
				<option value="notue">notue (Bloqueia UE)</option>
			</select>
		</div>
		<div class="war-field">
			<label for="cwP3">Limite de Players (Param 3)</label>
			<select id="cwP3">
				<option value="default">default (Sem limite)</option>
				<option value="10x10">10x10</option>
				<option value="15x15">15x15</option>
				<option value="20x20">20x20</option>
				<option value="25x25">25x25</option>
				<option value="30x30">30x30</option>
				<option value="35x35">35x35</option>
				<option value="40x40">40x40</option>
				<option value="45x45">45x45</option>
				<option value="50x50">50x50</option>
			</select>
		</div>
		<div class="war-field">
			<label for="cwP4">Potions (Param 4)</label>
			<select id="cwP4">
				<option value="default">default (Todas liberadas)</option>
				<option value="notpotions">notpotions (Bloqueia Ultimate/Supreme)</option>
			</select>
		</div>
	</div>

	<div class="war-cmd-box">
		<div class="war-cmd-row">
			<span style="min-width:110px;font-weight:bold;font-size:11px;">1. Convidar:</span>
			<span class="war-cmd-code" id="cwOutInvite"></span>
			<button type="button" class="war-copy-btn" data-target="cwOutInvite">Copiar</button>
		</div>
		<div class="war-cmd-row">
			<span style="min-width:110px;font-weight:bold;font-size:11px;">2. Aceitar (Inimigo):</span>
			<span class="war-cmd-code" id="cwOutAccept"></span>
			<button type="button" class="war-copy-btn" data-target="cwOutAccept">Copiar</button>
		</div>
		<div class="war-cmd-row">
			<span style="min-width:110px;font-weight:bold;font-size:11px;">3. Entrar (Ambos):</span>
			<span class="war-cmd-code" id="cwOutEnter"></span>
			<button type="button" class="war-copy-btn" data-target="cwOutEnter">Copiar</button>
		</div>
	</div>
</div>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="'.$vdark.'"><td class="white" colspan="2"><b>Referência dos Parâmetros</b></td></tr>
	<tr bgcolor="'.$light.'">
		<td width="22%"><b>Mapas Disponíveis</b></td>
		<td><b>edron</b> (Edron vs Cormaya), <b>carlin</b>, <b>darashia</b>, <b>ankrahmun</b>, <b>libertybay</b></td>
	</tr>
	<tr bgcolor="'.$dark.'">
		<td><b>Parametro 1</b></td>
		<td><b>default</b>: todas runas/spells liberadas &bull; <b>onlysd</b>: bloqueia Avalanche, GFB, Thunderstorm, Stone Shower e waves/strikes de área.</td>
	</tr>
	<tr bgcolor="'.$light.'">
		<td><b>Parametro 2</b></td>
		<td><b>default</b>: UEs liberadas &bull; <b>notue</b>: bloqueia <i>exevo gran mas flam/vis/frigo/tera</i>.</td>
	</tr>
	<tr bgcolor="'.$dark.'">
		<td><b>Parametro 3</b></td>
		<td><b>default</b>: sem limite &bull; <b>10x10</b> até <b>50x50</b> (de 5 em 5): limita jogadores por guild.</td>
	</tr>
	<tr bgcolor="'.$light.'">
		<td><b>Parametro 4</b></td>
		<td><b>default</b>: todas potions liberadas &bull; <b>notpotions</b>: bloqueia Ultimate Mana, Ultimate Spirit e Supreme Health Potion.</td>
	</tr>
</table>

<script type="text/javascript">
(function() {
	var map = document.getElementById("cwMap");
	var enemy = document.getElementById("cwEnemy");
	var yours = document.getElementById("cwYourGuild");
	var p1 = document.getElementById("cwP1");
	var p2 = document.getElementById("cwP2");
	var p3 = document.getElementById("cwP3");
	var p4 = document.getElementById("cwP4");

	var outInv = document.getElementById("cwOutInvite");
	var outAcc = document.getElementById("cwOutAccept");
	var outEnt = document.getElementById("cwOutEnter");

	function update() {
		var m = map.value;
		var e = (enemy.value || "Enemy Guild").trim();
		var y = (yours.value || "Sua Guild").trim();
		outInv.textContent = "/citywar " + m + ",invite," + e + "," + p1.value + "," + p2.value + "," + p3.value + "," + p4.value;
		outAcc.textContent = "/citywar " + m + ",accept," + y;
		outEnt.textContent = "/citywar " + m + ",enter";
	}

	[map, p1, p2, p3, p4].forEach(function(el) { el.addEventListener("change", update); });
	[enemy, yours].forEach(function(el) { el.addEventListener("input", update); });

	var btns = document.querySelectorAll(".war-copy-btn");
	for (var i = 0; i < btns.length; i++) {
		btns[i].addEventListener("click", function() {
			var btn = this;
			var el = document.getElementById(btn.getAttribute("data-target"));
			if (!el) return;
			var txt = el.textContent;
			if (navigator.clipboard && navigator.clipboard.writeText) {
				navigator.clipboard.writeText(txt);
			} else {
				var ta = document.createElement("textarea");
				ta.value = txt;
				document.body.appendChild(ta);
				ta.select();
				document.execCommand("copy");
				document.body.removeChild(ta);
			}
			var old = btn.textContent;
			btn.textContent = "Copiado!";
			setTimeout(function() { btn.textContent = old; }, 1200);
		});
	}
	update();
})();
</script>';
