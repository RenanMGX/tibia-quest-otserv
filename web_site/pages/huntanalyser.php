<?php
if (!defined('INITIALIZED'))
	exit;

$main_content .= '
<style>
.ha-doc {
	font-family: Verdana, Arial, Helvetica, sans-serif;
	color: #3b2613;
	font-size: 12px;
	line-height: 1.55;
}
.ha-hero {
	background: linear-gradient(135deg, #3b2514 0%, #5a381d 55%, #2d1b0e 100%);
	border: 2px solid #8c6239;
	border-radius: 6px;
	padding: 16px 18px;
	color: #f7ead2;
	margin-bottom: 14px;
	box-shadow: 0 3px 10px rgba(0, 0, 0, 0.25);
}
.ha-hero h2 {
	margin: 0 0 6px 0;
	font-size: 18px;
	color: #ffd97d;
}
.ha-hero p {
	margin: 0;
	color: #f0dec0;
}
.ha-grid {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(230px, 1fr));
	gap: 10px;
	margin-bottom: 14px;
}
.ha-card {
	background: #f6ecd7;
	border: 1px solid #b58c5a;
	border-radius: 5px;
	padding: 12px 14px;
}
.ha-card h3 {
	margin: 0 0 6px 0;
	font-size: 13px;
	color: #5a3310;
	border-bottom: 1px solid #d7be98;
	padding-bottom: 4px;
}
.ha-card p, .ha-card ul {
	margin: 0;
}
.ha-card ul {
	padding-left: 18px;
}
.ha-card li {
	margin-bottom: 4px;
}
.ha-cmd-table {
	width: 100%;
	border-collapse: collapse;
	margin-top: 6px;
	background: #fbf4e4;
}
.ha-cmd-table th, .ha-cmd-table td {
	border: 1px solid #c6a172;
	padding: 7px 9px;
	text-align: left;
}
.ha-cmd-table th {
	background: #e5cea6;
	color: #4b2a0b;
}
.ha-code {
	display: inline-block;
	background: #332011;
	color: #ffd97d;
	padding: 2px 6px;
	border-radius: 3px;
	font-family: Consolas, monospace;
	font-size: 11px;
}
.ha-tip {
	background: #fff7df;
	border-left: 4px solid #c98a2c;
	padding: 10px 12px;
	border-radius: 4px;
	margin-top: 12px;
}
</style>

<div class="ha-doc">
	<div class="ha-hero">
		<h2>Hunt Analyser</h2>
		<p>Acompanhe em tempo real sua efici&ecirc;ncia de ca&ccedil;a: monstros abatidos, experi&ecirc;ncia ganha, XP/h, valor total do loot pelos pre&ccedil;os reais de NPC, gastos com suprimentos e profit l&iacute;quido &mdash; direto no cliente (.exe e navegador) ou por comando.</p>
	</div>

	<div class="ha-grid">
		<div class="ha-card">
			<h3>Como Abrir no Cliente</h3>
			<ul>
				<li>Clique no &iacute;cone do <strong>Hunt Analyser</strong> (barra de bot&otilde;es logo abaixo dos seus equipamentos no canto direito, tanto no cliente <strong>.exe</strong> quanto no <strong>navegador</strong>).</li>
				<li>A janela abre acoplada no painel lateral para voc&ecirc; acompanhar tudo sem atrapalhar a tela do jogo.</li>
			</ul>
		</div>

		<div class="ha-card">
			<h3>Controles da Sess&atilde;o</h3>
			<ul>
				<li><strong>Iniciar:</strong> Inicia ou retoma a contagem de tempo, abates, XP, drops e gastos.</li>
				<li><strong>Pausar:</strong> Congela o cron&ocirc;metro e pausa o registro sem perder os dados atuais.</li>
				<li><strong>Reset:</strong> Zera todos os contadores e reinicia o tempo da sess&atilde;o.</li>
				<li><strong>Copy:</strong> Copia um resumo completo da hunt para colar no chat ou Discord.</li>
			</ul>
		</div>

		<div class="ha-card">
			<h3>Abas Dispon&iacute;veis</h3>
			<ul>
				<li><strong>Resumo:</strong> XP ganha, XP/h, tempo estimado para o pr&oacute;ximo level, abates, kills/h, valor de loot (NPC), gastos e profit.</li>
				<li><strong>Drops:</strong> Lista item por item dropado com &iacute;cone, quantidade, pre&ccedil;o unit&aacute;rio de NPC e total.</li>
				<li><strong>Mobs:</strong> Quantidade de cada monstro abatido na sess&atilde;o.</li>
				<li><strong>Gastos:</strong> Po&ccedil;&otilde;es consumidas e custo calculado pelo pre&ccedil;o de NPC.</li>
			</ul>
		</div>
	</div>

	<div class="ha-card">
		<h3>Comandos no Chat</h3>
		<p>Voc&ecirc; tamb&eacute;m pode controlar o Hunt Analyser a qualquer momento digitando no chat do jogo:</p>
		<table class="ha-cmd-table">
			<thead>
				<tr>
					<th>Comando</th>
					<th>Atalho</th>
					<th>Descri&ccedil;&atilde;o</th>
				</tr>
			</thead>
			<tbody>
				<tr>
					<td><span class="ha-code">!huntanalyser start</span></td>
					<td><span class="ha-code">!hunt start</span></td>
					<td>Inicia ou retoma a sess&atilde;o do Hunt Analyser.</td>
				</tr>
				<tr>
					<td><span class="ha-code">!huntanalyser pause</span></td>
					<td><span class="ha-code">!hunt pause</span></td>
					<td>Pausa a contagem sem apagar os dados acumulados.</td>
				</tr>
				<tr>
					<td><span class="ha-code">!huntanalyser reset</span></td>
					<td><span class="ha-code">!hunt reset</span></td>
					<td>Zera tempo, abates, XP, drops, gastos e profit.</td>
				</tr>
				<tr>
					<td><span class="ha-code">!huntanalyser status</span></td>
					<td><span class="ha-code">!hunt</span></td>
					<td>Exibe no chat o resumo atual da sua sess&atilde;o de hunt.</td>
				</tr>
			</tbody>
		</table>

		<div class="ha-tip">
			<strong>Dica:</strong> Mesmo usando o <strong>AutoLoot</strong>, o Hunt Analyser contabiliza automaticamente todos os itens dropados pelos monstros usando a tabela oficial de pre&ccedil;os dos NPCs do servidor.
		</div>
	</div>
</div>
';
