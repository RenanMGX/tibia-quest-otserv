<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$main_content .= '
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Sistema de AutoLoot - Guia Completo</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			O <b>AutoLoot</b> permite coletar automaticamente itens e moedas dos monstros que você abate, tornando suas caçadas muito mais rápidas e práticas.<br><br>
			Ele funciona diretamente dentro do jogo através do comando <b>!autoloot</b> (que abre uma janela gráfica interativa) ou por comandos de texto no chat, sem precisar instalar nada extra. Tudo que você configurar fica salvo automaticamente no seu personagem.
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="2"><b>Comece em 3 Passos Simples</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td width="16%"><b>Passo 1</b></td>
		<td>Ative a coleta automática de moedas digitando <b>!autoloot gold</b> (gold, platinum e crystal coins vão direto para sua backpack).</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Passo 2</b></td>
		<td>Adicione os itens que deseja coletar usando o nome em inglês ou o ID do item. Exemplo: <b>!autoloot add dragon shield</b> ou <b>!autoloot add 2516</b>.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Passo 3</b></td>
		<td>Cace normalmente! Ao matar um monstro, os itens da sua lista (mesmo dentro de bags no corpo) serão movidos automaticamente para sua backpack.</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="32%"><b>Comando</b></td>
		<td class="white" width="28%"><b>Exemplo</b></td>
		<td class="white"><b>O que faz</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!autoloot</b></td>
		<td><code>!autoloot</code><br><code>!autoloot menu</code></td>
		<td>Abre a <b>interface gráfica</b> do AutoLoot para ligar/desligar opções, adicionar itens da backpack ou por categorias, remover itens e limpar a lista.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!autoloot help</b></td>
		<td><code>!autoloot help</code></td>
		<td>Exibe o resumo do seu status atual e a lista rápida de comandos no chat.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!autoloot on / off</b></td>
		<td><code>!autoloot off</code></td>
		<td>Liga ou desliga o AutoLoot temporariamente sem apagar sua lista de itens.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!autoloot add &lt;item&gt;</b></td>
		<td><code>!autoloot add dragon shield</code><br><code>!autoloot add 2516</code></td>
		<td>Adiciona um item à sua lista pelo nome (em inglês) ou pelo ID. Também funciona com vírgula (<code>!autoloot add, dragon shield</code>).</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!autoloot remove &lt;item&gt;</b></td>
		<td><code>!autoloot remove dragon shield</code><br><code>!autoloot del 2516</code></td>
		<td>Remove um item específico da sua lista de AutoLoot.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!autoloot list</b></td>
		<td><code>!autoloot list</code></td>
		<td>Mostra todos os itens salvos na sua lista (com ID), quantos slots estão em uso e suas configurações ativas.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!autoloot clear</b></td>
		<td><code>!autoloot clear</code></td>
		<td>Remove todos os itens da sua lista de uma só vez.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!autoloot gold</b></td>
		<td><code>!autoloot gold</code></td>
		<td>Ativa ou desativa a coleta automática de <b>Gold Coins</b>, <b>Platinum Coins</b> e <b>Crystal Coins</b> sem gastar slots da sua lista.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!autoloot msg</b></td>
		<td><code>!autoloot msg</code></td>
		<td>Ativa ou desativa as mensagens de resumo do loot coletado no chat (ideal para manter o chat limpo em hunts rápidas).</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!autoloot effect</b></td>
		<td><code>!autoloot effect</code></td>
		<td>Ativa ou desativa o efeito visual no corpo da criatura quando o AutoLoot coleta algum item.</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Regras, Limites e Dicas Importantes</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			<ul style="margin: 6px 0 6px 18px; padding: 0;">
				<li><b>Limite de itens na lista:</b> até <b>30 itens</b> para contas Free e até <b>50 itens</b> para contas Premium.</li>
				<li><b>Moedas não ocupam slots:</b> Gold, Platinum e Crystal Coins são controladas separadamente por <b>!autoloot gold</b>.</li>
				<li><b>Conversão rápida de moedas (1 clique):</b> clique com o botão direito em <b>100 Gold Coins</b> para virar <b>1 Platinum Coin</b>, ou em <b>100 Platinum Coins</b> para virar <b>1 Crystal Coin</b>. Clicar em menos de 100 Platinum ou Crystal Coins converte 1 moeda de volta para 100 da moeda anterior (100 Crystal Coins e menos de 100 Gold Coins não são alterados).</li>
				<li><b>Segurança de capacidade e backpack:</b> se sua backpack estiver cheia ou faltar capacidade (cap), o item <b>não é perdido</b> — ele permanece normalmente dentro do corpo da criatura.</li>
				<li><b>Backpacks dentro de backpacks:</b> o sistema procura espaço automaticamente nas suas backpacks internas e empilha itens acumuláveis.</li>
				<li><b>Caçadas em grupo (Party):</b> apenas o jogador dono do corpo (quem causou mais dano na criatura) executa a coleta automática.</li>
				<li><b>Comandos em português também funcionam:</b> você pode usar <code>adicionar</code>, <code>remover</code>, <code>lista</code>, <code>limpar</code>, <code>moedas</code> e <code>avisos</code>.</li>
			</ul>
		</td>
	</tr>
</table>
';
?>
