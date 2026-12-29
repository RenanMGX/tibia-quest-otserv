<?php
if(!defined('INITIALIZED'))
	exit;

$main_content .= '
<style>
.al-doc {
	font-family: Verdana, Arial, Helvetica, sans-serif;
	color: #3b2613;
	font-size: 12px;
	line-height: 1.55;
}
.al-hero {
	background: linear-gradient(135deg, #3b2514 0%, #5a381d 55%, #2d1b0e 100%);
	border: 2px solid #8c6239;
	border-radius: 6px;
	padding: 16px 18px;
	color: #f7ead2;
	margin-bottom: 14px;
	box-shadow: 0 3px 10px rgba(0, 0, 0, 0.25);
}
.al-hero-top {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 14px;
	flex-wrap: wrap;
}
.al-hero-title-wrap {
	display: flex;
	align-items: center;
	gap: 12px;
}
.al-hero-icons {
	display: flex;
	align-items: center;
	gap: 4px;
	background: rgba(0, 0, 0, 0.32);
	border: 1px solid #9d7344;
	border-radius: 6px;
	padding: 6px 8px;
}
.al-hero-icons img {
	width: 32px;
	height: 32px;
	image-rendering: pixelated;
	display: block;
}
.al-hero h2 {
	margin: 0 0 4px 0;
	font-size: 17px;
	color: #ffe299;
	letter-spacing: 0.2px;
}
.al-hero p {
	margin: 0;
	font-size: 12px;
	color: #f0dfc0;
}
.al-badges {
	display: flex;
	flex-wrap: wrap;
	gap: 6px;
	margin-top: 12px;
}
.al-badge {
	background: rgba(255, 226, 153, 0.14);
	border: 1px solid rgba(255, 226, 153, 0.45);
	color: #ffefc2;
	border-radius: 999px;
	padding: 3px 10px;
	font-size: 11px;
	font-weight: bold;
}
.al-quick-cmd {
	display: inline-flex;
	align-items: center;
	gap: 8px;
	background: rgba(0, 0, 0, 0.35);
	border: 1px solid #b6894c;
	border-radius: 5px;
	padding: 6px 10px;
}
.al-quick-cmd code {
	color: #7ee787;
	font-family: Consolas, monospace;
	font-size: 13px;
	font-weight: bold;
}
.al-copy-btn {
	background: #8c5a2b;
	color: #fff8e7;
	border: 1px solid #d4a46a;
	border-radius: 4px;
	padding: 3px 8px;
	font-size: 10.5px;
	font-weight: bold;
	cursor: pointer;
	transition: background 0.15s ease;
}
.al-copy-btn:hover {
	background: #a96d35;
}
.al-copy-btn.copied {
	background: #1e6f43;
	border-color: #6ee7b7;
	color: #eafff4;
}
.al-tabs {
	display: flex;
	flex-wrap: wrap;
	gap: 6px;
	margin-bottom: 12px;
}
.al-tab-btn {
	background: #d4c0a1;
	color: #4a2d13;
	border: 1px solid #8c6239;
	border-radius: 5px;
	padding: 7px 12px;
	font-size: 11.5px;
	font-weight: bold;
	cursor: pointer;
	transition: all 0.15s ease;
}
.al-tab-btn:hover {
	background: #e6d4b8;
}
.al-tab-btn.active {
	background: #5a381d;
	color: #ffe299;
	border-color: #3b2514;
	box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.18);
}
.al-section {
	display: none;
}
.al-section.active {
	display: block;
}
.al-card {
	background: #f1e0c6;
	border: 1px solid #8c6239;
	border-radius: 6px;
	margin-bottom: 12px;
	overflow: hidden;
}
.al-card-header {
	background: #505050;
	background: linear-gradient(180deg, #5e3b1e 0%, #442913 100%);
	color: #fff3d6;
	font-weight: bold;
	font-size: 12.5px;
	padding: 8px 12px;
	border-bottom: 1px solid #351f0d;
}
.al-card-body {
	padding: 12px 14px;
}
.al-steps-grid {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(185px, 1fr));
	gap: 10px;
	margin-bottom: 12px;
}
.al-step-box {
	background: #fbf2e3;
	border: 1px solid #c3a47c;
	border-radius: 6px;
	padding: 10px 12px;
}
.al-step-num {
	display: inline-block;
	background: #5a381d;
	color: #ffe299;
	font-weight: bold;
	font-size: 11px;
	padding: 2px 8px;
	border-radius: 999px;
	margin-bottom: 6px;
}
.al-step-box h4 {
	margin: 0 0 4px 0;
	font-size: 12.5px;
	color: #3b2514;
}
.al-step-box p {
	margin: 0;
	font-size: 11.5px;
	color: #4f3620;
}
.al-figure {
	background: #181410;
	border: 1px solid #8c6239;
	border-radius: 6px;
	padding: 8px;
	text-align: center;
	margin: 10px 0;
}
.al-figure img {
	max-width: 100%;
	height: auto;
	border-radius: 4px;
	display: block;
	margin: 0 auto;
	cursor: zoom-in;
}
.al-figure-caption {
	color: #e4d3b6;
	font-size: 11px;
	margin-top: 6px;
}
.al-grid-2 {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(230px, 1fr));
	gap: 10px;
	margin-top: 10px;
}
.al-feature-box {
	background: #fbf2e3;
	border: 1px solid #c3a47c;
	border-left: 4px solid #7c4d24;
	border-radius: 5px;
	padding: 9px 11px;
}
.al-feature-box h4 {
	margin: 0 0 4px 0;
	font-size: 12px;
	color: #3b2514;
}
.al-feature-box p {
	margin: 0;
	font-size: 11.5px;
	color: #4f3620;
}
.al-search-wrap {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 10px;
	flex-wrap: wrap;
	margin-bottom: 10px;
}
.al-search-input {
	flex: 1;
	min-width: 200px;
	padding: 6px 10px;
	border: 1px solid #8c6239;
	border-radius: 4px;
	background: #fffaf0;
	color: #3b2613;
	font-size: 12px;
}
.al-cmd-table {
	width: 100%;
	border-collapse: collapse;
	font-size: 11.5px;
}
.al-cmd-table th {
	background: #6b4423;
	color: #fff3d6;
	text-align: left;
	padding: 7px 8px;
	border: 1px solid #523319;
}
.al-cmd-table td {
	padding: 7px 8px;
	border: 1px solid #cbb18b;
	vertical-align: middle;
}
.al-cmd-table tr:nth-child(even) td {
	background: #f8ecd9;
}
.al-cmd-table tr:nth-child(odd) td {
	background: #eedbb9;
}
.al-code-pill {
	display: inline-block;
	background: #2b1d12;
	color: #7ee787;
	font-family: Consolas, monospace;
	font-size: 11px;
	padding: 2px 6px;
	border-radius: 4px;
	margin: 1px 0;
}
.al-tips-grid {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
	gap: 10px;
}
.al-tip-card {
	background: #fbf2e3;
	border: 1px solid #c3a47c;
	border-radius: 6px;
	padding: 10px 12px;
	display: flex;
	gap: 10px;
	align-items: flex-start;
}
.al-tip-card img {
	width: 32px;
	height: 32px;
	image-rendering: pixelated;
	flex-shrink: 0;
}
.al-tip-card h4 {
	margin: 0 0 3px 0;
	font-size: 12px;
	color: #3b2514;
}
.al-tip-card p {
	margin: 0;
	font-size: 11.5px;
	color: #4f3620;
}
.al-lightbox {
	display: none;
	position: fixed;
	inset: 0;
	background: rgba(0, 0, 0, 0.85);
	z-index: 99999;
	align-items: center;
	justify-content: center;
	padding: 20px;
	cursor: zoom-out;
}
.al-lightbox.open {
	display: flex;
}
.al-lightbox img {
	max-width: 96vw;
	max-height: 92vh;
	border-radius: 8px;
	border: 2px solid #c89b54;
	box-shadow: 0 10px 35px rgba(0, 0, 0, 0.8);
}
</style>

<div class="al-doc">
	<div class="al-hero">
		<div class="al-hero-top">
			<div class="al-hero-title-wrap">
				<div class="al-hero-icons">
					<img src="<?php echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('images/items/1988.gif') : 'images/items/1988.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Backpack">
					<img src="<?php echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('images/items/2516.gif') : 'images/items/2516.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Dragon Shield">
					<img src="<?php echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('images/items/2160.gif') : 'images/items/2160.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Crystal Coin">
				</div>
				<div>
					<h2>Sistema de AutoLoot - Guia Interativo</h2>
					<p>Colete itens e moedas automaticamente dos monstros derrotados, com <b>janela grafica</b>, <b>arrastar e soltar</b> e <b>limite por item</b>.</p>
				</div>
			</div>
			<div class="al-quick-cmd">
				<code>!autoloot</code>
				<button type="button" class="al-copy-btn" data-copy="!autoloot">Copiar</button>
			</div>
		</div>
		<div class="al-badges">
			<span class="al-badge">Free: ate 30 slots</span>
			<span class="al-badge">Premium: ate 50 slots</span>
			<span class="al-badge">Moedas nao gastam slots</span>
			<span class="al-badge">Arrastar e Soltar (Drag &amp; Drop)</span>
			<span class="al-badge">Limite por Item no Inventario</span>
			<span class="al-badge">Salvo automaticamente</span>
		</div>
	</div>

	<div class="al-tabs" role="tablist">
		<button type="button" class="al-tab-btn active" data-tab="start">1. Comece Rapido</button>
		<button type="button" class="al-tab-btn" data-tab="gui">2. Janela no Jogo (!autoloot)</button>
		<button type="button" class="al-tab-btn" data-tab="commands">3. Comandos de Chat</button>
		<button type="button" class="al-tab-btn" data-tab="tips">4. Moedas, Limites e Regras</button>
		<button type="button" class="al-tab-btn" data-tab="all">Ver Tudo</button>
	</div>

	<!-- ABA 1: COMECE RAPIDO -->
	<div class="al-section active" data-section="start">
		<div class="al-card">
			<div class="al-card-header">Comece a usar em 30 segundos</div>
			<div class="al-card-body">
				<div class="al-steps-grid">
					<div class="al-step-box">
						<span class="al-step-num">Passo 1</span>
						<h4>Abra o AutoLoot</h4>
						<p>Clique no botao <b>AutoLoot</b> no topo do cliente ou digite <span class="al-code-pill">!autoloot</span> no chat.</p>
					</div>
					<div class="al-step-box">
						<span class="al-step-num">Passo 2</span>
						<h4>Ative Moedas e Escolha Itens</h4>
						<p>Na aba <b>Configuracoes</b>, ative <b>Moedas</b> (gratis, sem gastar slots). Depois arraste itens da bag para a caixa azul ou use a aba <b>Categorias</b>.</p>
					</div>
					<div class="al-step-box">
						<span class="al-step-num">Passo 3</span>
						<h4>Cace Normalmente!</h4>
						<p>Ao derrotar um monstro, tudo da sua lista (ate itens dentro de bags no corpo) vai direto para sua backpack, empilhado e seguro.</p>
					</div>
				</div>

				<div class="al-figure">
					<img src="images/autoloot/autoloot-fluxo.svg" alt="Fluxo de funcionamento do AutoLoot e conversao de moedas em 1 clique" data-zoom="1">
					<div class="al-figure-caption">Exemplo visual do fluxo de coleta automatica e conversao de moedas em 1 clique (clique na imagem para ampliar).</div>
				</div>
			</div>
		</div>
	</div>

	<!-- ABA 2: JANELA NO JOGO -->
	<div class="al-section" data-section="gui">
		<div class="al-card">
			<div class="al-card-header">Janela Grafica do AutoLoot (!autoloot)</div>
			<div class="al-card-body">
				<p style="margin-top:0;">Voce nao precisa decorar comandos! O cliente ja vem com uma interface completa dividida em <b>4 abas</b>:</p>

				<div class="al-figure">
					<img src="images/autoloot/autoloot-ui-lista.svg" alt="Interface grafica do Sistema de AutoLoot com guia numerado" data-zoom="1">
					<div class="al-figure-caption">Exemplo da aba <b>Minha Lista</b> com zona de arrastar e soltar, contador na bag e botao de limite (clique para ampliar).</div>
				</div>

				<div class="al-grid-2">
					<div class="al-feature-box">
						<h4>Aba Minha Lista (Arrastar e Soltar)</h4>
						<p>Arraste qualquer item da sua backpack direto na <b>caixa azul</b> para adicionar. Em cada item voce ve quantos possui na bag, pode definir um <b>Limite</b> ou clicar em <b>Remover</b>.</p>
					</div>
					<div class="al-feature-box">
						<h4>Aba Backpack</h4>
						<p>Lista automaticamente os itens que estao na sua backpack no momento, permitindo adicionar qualquer um deles com apenas <b>1 clique</b> em <b>+ Adicionar</b>.</p>
					</div>
					<div class="al-feature-box">
						<h4>Aba Categorias</h4>
						<p>Pacotes prontos separados por categoria (pocoes, pedras, equipamentos, creature products e mais). Voce pode adicionar item por item ou clicar em <b>Adicionar Todos da Categoria</b>.</p>
					</div>
					<div class="al-feature-box">
						<h4>Aba Configuracoes e Limite por Item</h4>
						<p>Ligue ou desligue o sistema, coleta de moedas, avisos no chat e efeito visual verde com 1 clique. O botao <b>Limite</b> permite travar a coleta de um item ao atingir X unidades na bag.</p>
					</div>
				</div>

				<div class="al-figure" style="margin-top:12px;">
					<img src="images/autoloot/autoloot-ui-config.svg" alt="Aba Configuracoes e janela Definir Limite no Inventario" data-zoom="1">
					<div class="al-figure-caption">A esquerda: <b>Aba Configuracoes</b> em 1 clique. A direita: janela <b>Definir Limite no Inventario</b> (clique para ampliar).</div>
				</div>
			</div>
		</div>
	</div>

	<!-- ABA 3: COMANDOS DE CHAT -->
	<div class="al-section" data-section="commands">
		<div class="al-card">
			<div class="al-card-header">Comandos Rapidos de Chat (com copia em 1 clique)</div>
			<div class="al-card-body">
				<div class="al-search-wrap">
					<input type="text" id="alCmdSearch" class="al-search-input" placeholder="Filtrar comandos (ex: gold, limit, add, clear, msg)...">
					<span style="font-size:11px;color:#5a381d;">Tambem aceita portugues: <code>adicionar</code>, <code>remover</code>, <code>limite</code>, <code>lista</code>, <code>limpar</code>, <code>moedas</code>, <code>avisos</code>.</span>
				</div>

				<table class="al-cmd-table" id="alCmdTable">
					<thead>
						<tr>
							<th width="25%">Comando</th>
							<th width="31%">Exemplo Pratico</th>
							<th>O que faz</th>
							<th width="72" style="text-align:center;">Copiar</th>
						</tr>
					</thead>
					<tbody>
						<tr>
							<td><b>!autoloot</b></td>
							<td><span class="al-code-pill">!autoloot</span></td>
							<td>Abre a <b>janela grafica</b> interativa do AutoLoot.</td>
							<td style="text-align:center;"><button type="button" class="al-copy-btn" data-copy="!autoloot">Copiar</button></td>
						</tr>
						<tr>
							<td><b>!autoloot gold</b></td>
							<td><span class="al-code-pill">!autoloot gold</span></td>
							<td>Liga/desliga a coleta automatica de <b>Gold, Platinum e Crystal Coins</b> sem ocupar slots.</td>
							<td style="text-align:center;"><button type="button" class="al-copy-btn" data-copy="!autoloot gold">Copiar</button></td>
						</tr>
						<tr>
							<td><b>!autoloot add &lt;item&gt;</b></td>
							<td><span class="al-code-pill">!autoloot add dragon shield</span><br><span class="al-code-pill">!autoloot add 2516</span></td>
							<td>Adiciona um item a sua lista pelo nome (em ingles) ou pelo ID.</td>
							<td style="text-align:center;"><button type="button" class="al-copy-btn" data-copy="!autoloot add dragon shield">Copiar</button></td>
						</tr>
						<tr>
							<td><b>!autoloot limit &lt;item&gt;, &lt;qtd&gt;</b></td>
							<td><span class="al-code-pill">!autoloot limit meat, 10</span><br><span class="al-code-pill">!autoloot limit meat, 0</span></td>
							<td>Define a quantidade maxima desse item no inventario (use <b>0</b> para remover o limite).</td>
							<td style="text-align:center;"><button type="button" class="al-copy-btn" data-copy="!autoloot limit meat, 10">Copiar</button></td>
						</tr>
						<tr>
							<td><b>!autoloot remove &lt;item&gt;</b></td>
							<td><span class="al-code-pill">!autoloot remove dragon shield</span><br><span class="al-code-pill">!autoloot del 2516</span></td>
							<td>Remove um item especifico da sua lista.</td>
							<td style="text-align:center;"><button type="button" class="al-copy-btn" data-copy="!autoloot remove dragon shield">Copiar</button></td>
						</tr>
						<tr>
							<td><b>!autoloot list</b></td>
							<td><span class="al-code-pill">!autoloot list</span></td>
							<td>Lista todos os seus itens salvos (com ID e limite), slots em uso e configuracoes ativas.</td>
							<td style="text-align:center;"><button type="button" class="al-copy-btn" data-copy="!autoloot list">Copiar</button></td>
						</tr>
						<tr>
							<td><b>!autoloot on / off</b></td>
							<td><span class="al-code-pill">!autoloot off</span></td>
							<td>Pausa ou reativa o AutoLoot temporariamente sem apagar sua lista.</td>
							<td style="text-align:center;"><button type="button" class="al-copy-btn" data-copy="!autoloot off">Copiar</button></td>
						</tr>
						<tr>
							<td><b>!autoloot msg</b></td>
							<td><span class="al-code-pill">!autoloot msg</span></td>
							<td>Liga/desliga as mensagens de resumo do loot coletado no chat.</td>
							<td style="text-align:center;"><button type="button" class="al-copy-btn" data-copy="!autoloot msg">Copiar</button></td>
						</tr>
						<tr>
							<td><b>!autoloot effect</b></td>
							<td><span class="al-code-pill">!autoloot effect</span></td>
							<td>Liga/desliga o efeito visual verde sobre o corpo ao coletar loot.</td>
							<td style="text-align:center;"><button type="button" class="al-copy-btn" data-copy="!autoloot effect">Copiar</button></td>
						</tr>
						<tr>
							<td><b>!autoloot clear</b></td>
							<td><span class="al-code-pill">!autoloot clear</span></td>
							<td>Remove todos os itens da sua lista de uma vez.</td>
							<td style="text-align:center;"><button type="button" class="al-copy-btn" data-copy="!autoloot clear">Copiar</button></td>
						</tr>
						<tr>
							<td><b>!autoloot help</b></td>
							<td><span class="al-code-pill">!autoloot help</span></td>
							<td>Mostra o resumo rapido dos comandos e status atual direto no chat.</td>
							<td style="text-align:center;"><button type="button" class="al-copy-btn" data-copy="!autoloot help">Copiar</button></td>
						</tr>
					</tbody>
				</table>
			</div>
		</div>
	</div>

	<!-- ABA 4: MOEDAS, LIMITES E REGRAS -->
	<div class="al-section" data-section="tips">
		<div class="al-card">
			<div class="al-card-header">Moedas, Limites e Regras Importantes</div>
			<div class="al-card-body">
				<div class="al-tips-grid">
					<div class="al-tip-card">
						<img src="<?php echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('images/items/2148.gif') : 'images/items/2148.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Gold Coin">
						<div>
							<h4>Moedas nao ocupam slots</h4>
							<p><b>Gold</b>, <b>Platinum</b> e <b>Crystal Coins</b> sao ativadas separadamente por <b>!autoloot gold</b> ou na aba <b>Configuracoes</b>, sem gastar nenhum slot da sua lista.</p>
						</div>
					</div>
					<div class="al-tip-card">
						<img src="<?php echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('images/items/2152.gif') : 'images/items/2152.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Platinum Coin">
						<div>
							<h4>Conversao rapida (1 clique)</h4>
							<p>Clique direito em <b>100 Gold</b> para virar <b>1 Platinum</b>, ou em <b>100 Platinum</b> para virar <b>1 Crystal</b>. Clicar em menos de 100 Platinum/Crystal troca 1 moeda por 100 da anterior.</p>
						</div>
					</div>
					<div class="al-tip-card">
						<img src="<?php echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('images/items/7591.gif') : 'images/items/7591.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Potion">
						<div>
							<h4>Limite por Item no Inventario</h4>
							<p>Ideal para comida, pocoes ou itens pesados: defina um limite (ex.: <code>100</code>) e o AutoLoot para de coletar aquele item assim que voce atingir a quantidade na bag.</p>
						</div>
					</div>
					<div class="al-tip-card">
						<img src="<?php echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('images/items/1988.gif') : 'images/items/1988.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Backpack">
						<div>
							<h4>Seguranca de Cap e Backpack</h4>
							<p>O sistema busca espaco em <b>backpacks internas</b> e empilha itens automaticamente. Se faltar cap ou espaco, o item <b>nunca e perdido</b>: ele fica normalmente no corpo do monstro.</p>
						</div>
					</div>
					<div class="al-tip-card">
						<img src="<?php echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('images/items/2516.gif') : 'images/items/2516.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Dragon Shield">
						<div>
							<h4>Slots Free e Premium</h4>
							<p>Contas <b>Free</b> podem salvar ate <b>30 itens</b> diferentes na lista, e contas <b>Premium</b> ate <b>50 itens</b>. Tudo fica salvo no personagem mesmo apos deslogar.</p>
						</div>
					</div>
					<div class="al-tip-card">
						<img src="<?php echo htmlspecialchars(function_exists('ot_asset_url') ? ot_asset_url('images/items/2492.gif') : 'images/items/2492.gif', ENT_QUOTES, 'UTF-8'); ?>" alt="Dragon Scale Mail">
						<div>
							<h4>Cacadas em Grupo (Party)</h4>
							<p>Em hunts em party, apenas o jogador <b>dono do corpo</b> (quem causou mais dano na criatura) executa a coleta automatica do loot.</p>
						</div>
					</div>
				</div>
			</div>
		</div>
	</div>
</div>

<div class="al-lightbox" id="alLightbox" title="Clique ou pressione ESC para fechar">
	<img src="" alt="Visualizacao ampliada" id="alLightboxImg">
</div>

<script>
(function() {
	var tabButtons = document.querySelectorAll(".al-tab-btn");
	var sections = document.querySelectorAll(".al-section");

	function activateTab(tabName) {
		tabButtons.forEach(function(btn) {
			btn.classList.toggle("active", btn.getAttribute("data-tab") === tabName);
		});
		sections.forEach(function(sec) {
			if (tabName === "all") {
				sec.classList.add("active");
			} else {
				sec.classList.toggle("active", sec.getAttribute("data-section") === tabName);
			}
		});
	}

	tabButtons.forEach(function(btn) {
		btn.addEventListener("click", function() {
			activateTab(btn.getAttribute("data-tab"));
		});
	});

	// Copy command buttons
	document.querySelectorAll(".al-copy-btn").forEach(function(btn) {
		btn.addEventListener("click", function() {
			var text = btn.getAttribute("data-copy") || "";
			if (!text) return;
			function showCopied() {
				var orig = btn.textContent;
				btn.textContent = "Copiado!";
				btn.classList.add("copied");
				setTimeout(function() {
					btn.textContent = orig;
					btn.classList.remove("copied");
				}, 1400);
			}
			if (navigator.clipboard && navigator.clipboard.writeText) {
				navigator.clipboard.writeText(text).then(showCopied).catch(showCopied);
			} else {
				var ta = document.createElement("textarea");
				ta.value = text;
				document.body.appendChild(ta);
				ta.select();
				try { document.execCommand("copy"); } catch (e) {}
				document.body.removeChild(ta);
				showCopied();
			}
		});
	});

	// Instant command filter
	var searchInput = document.getElementById("alCmdSearch");
	var cmdTable = document.getElementById("alCmdTable");
	if (searchInput && cmdTable) {
		searchInput.addEventListener("input", function() {
			var q = (searchInput.value || "").toLowerCase().trim();
			var rows = cmdTable.querySelectorAll("tbody tr");
			rows.forEach(function(row) {
				var hay = (row.textContent || "").toLowerCase();
				row.style.display = (!q || hay.indexOf(q) !== -1) ? "" : "none";
			});
		});
	}

	// Image lightbox zoom
	var lb = document.getElementById("alLightbox");
	var lbImg = document.getElementById("alLightboxImg");
	if (lb && lbImg) {
		document.querySelectorAll(".al-figure img[data-zoom]").forEach(function(img) {
			img.addEventListener("click", function() {
				lbImg.src = img.getAttribute("src");
				lbImg.alt = img.getAttribute("alt") || "";
				lb.classList.add("open");
			});
		});
		lb.addEventListener("click", function() {
			lb.classList.remove("open");
		});
		document.addEventListener("keydown", function(e) {
			if (e.key === "Escape") lb.classList.remove("open");
		});
	}
})();
</script>
';
?>
