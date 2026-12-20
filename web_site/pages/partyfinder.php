<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$main_content .= '
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Party Finder / LFG (Procurar Grupo no Jogo)</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			O <b>Party Finder (LFG)</b> permite anunciar e encontrar grupos para <b>Hunts</b>, <b>Quests</b> e <b>Bosses</b> diretamente dentro do jogo, sem depender de Discord ou ficar gritando no chat.<br><br>
			O painel calcula automaticamente a <b>faixa de nível de Shared Experience</b> do seu personagem, marca com <b>[OK]</b> os grupos compatíveis com sua vocação e nível, e permite pedir entrada ou enviar convites com um clique.
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="2"><b>Como usar em 2 cliques</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td width="18%"><b>Procurar grupo</b></td>
		<td>Digite <b>!lfg</b> (ou <b>!party</b>), use o botão <b>Filtrar p/ Mim</b> para ver apenas grupos compatíveis com sua vocação e nível, selecione o anúncio e clique em <b>Pedir Grupo</b>.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Anunciar grupo</b></td>
		<td>Clique em <b>Anunciar</b> dentro do painel <b>!lfg</b> para escolher um modelo rápido, ou use o comando personalizado: <code>!lfg add Hunt, ED/RP, Asura Palace</code>.</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="34%"><b>Comando</b></td>
		<td class="white" width="28%"><b>Exemplo</b></td>
		<td class="white"><b>O que faz</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!lfg</b> ou <b>!party</b></td>
		<td><code>!lfg</code></td>
		<td>Abre o painel moderno (bot-safe) do Party Finder com todos os anúncios ativos, filtro por compatibilidade e criação rápida ou personalizada.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!lfg add &lt;tipo&gt;, &lt;vocs&gt;, &lt;texto&gt;</b></td>
		<td><code>!lfg add Hunt, ED/RP, Asura Palace</code><br><code>!lfg add Quest, ALL, Inquisition</code></td>
		<td>Publica um anúncio personalizado com atividade (<code>Hunt</code>, <code>Quest</code> ou <code>Boss</code>), vocações desejadas e local/descrição.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!lfg filter &lt;filtro&gt;</b></td>
		<td><code>!lfg filter me</code><br><code>!lfg filter ed</code></td>
		<td>Abre o painel filtrado por vocação (<code>ek</code>, <code>ed</code>, <code>ms</code>, <code>rp</code>), compatíveis com você (<code>me</code>) ou todos (<code>all</code>).</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!lfg range &lt;min&gt; &lt;max&gt;</b></td>
		<td><code>!lfg range 120 200</code></td>
		<td>Personaliza a faixa de nível aceita no seu anúncio ativo.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!lfg share</b></td>
		<td><code>!lfg share</code></td>
		<td>Liga ou desliga o indicador de <b>Shared XP</b> no seu anúncio (e também alterna o Shared Experience da party se você for o líder).</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!lfg invite &lt;jogador&gt;</b></td>
		<td><code>!lfg invite Fulano</code></td>
		<td>Envia convite de party diretamente para o jogador (quando você é o líder da party).</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>!lfg remove</b></td>
		<td><code>!lfg remove</code></td>
		<td>Remove o seu anúncio ativo imediatamente.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>!lfg list</b></td>
		<td><code>!lfg list</code></td>
		<td>Lista no chat todos os grupos anunciados no momento.</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Regras e Facilidades</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			<ul style="margin: 6px 0 6px 18px; padding: 0;">
				<li><b>Faixa automática de Shared XP:</b> ao criar um anúncio, o sistema já calcula automaticamente a faixa de 2/3 até 3/2 do seu nível.</li>
				<li><b>Sem anúncios fantasmas:</b> cada anúncio dura <b>30 minutos</b> e é removido automaticamente caso o jogador saia do jogo.</li>
				<li><b>Convite rápido:</b> se você já for líder de party e clicar em <b>Pedir Grupo</b> em um jogador solo, o convite de party é enviado automaticamente.</li>
			</ul>
		</td>
	</tr>
</table>
';
?>
