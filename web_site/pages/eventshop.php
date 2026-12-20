<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/headline-eventshop.png" alt="Contentbox headline">
<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$shopItems = array(
	array('/images/originals/Blood_Herb.gif', '3x Blood Herb', 'Conjunto com 3 Blood Herbs clássicas para decoração ou troca.', '1 Token'),
	array('/images/originals/Zaoan_Chess_Box.gif', 'Mystery Box (Caixa da Sorte)', 'Caixa surpresa com chance de Crystal Coins, Stamina Refill, XP Card, Soft Boots e Mounts raras!', '2 Tokens'),
	array('/images/originals/Bar_of_Gold.gif', '100k Gold (10x Crystal Coins)', 'Dinheiro extra para financiar suas hunts, bênçãos ou imbuements.', '2 Tokens'),
	array('/images/originals/Essence_of_Wishful_Thinking.gif', 'Obsidian Knife', 'Ferramenta essencial para extrair couros e itens raros de monstros.', '2 Tokens'),
	array('/images/originals/Essence_of_Wishful_Thinking.gif', 'Blessed Wooden Stake', 'Ferramenta para coletar Vampire Dusts e Demon Dusts.', '2 Tokens'),
	array('/images/originals/Essence_of_Wishful_Thinking.gif', 'Stamina Refill (42h)', 'Restaura toda a sua Stamina para 42 horas ao usar.', '3 Tokens'),
	array('/images/originals/Essence_of_Wishful_Thinking.gif', 'Experience Card (12h)', 'Ativa bônus de experiência por 12 horas (acumula tempo com outros cards).', '4 Tokens'),
	array('/images/originals/Pannier_Backpack.gif', 'Pannier Backpack', 'Backpack exclusiva (Vol: 20, peso 18.00 oz).', '5 Tokens'),
	array('/images/originals/Green_Light.gif', 'Green Light', 'Item luminoso decorativo raro para houses.', '5 Tokens'),
	array('/images/originals/Draken_Doll.gif', 'Draken Doll', 'Boneco colecionável raro (15.00 oz).', '5 Tokens'),
	array('/images/originals/Bear_Doll.gif', 'Bear Doll', 'Boneco colecionável clássico (5.90 oz).', '5 Tokens'),
	array('/images/originals/Pannier_Backpack.gif', 'Backpack of Holding', 'Backpack leve de alto valor com 24 slots (Vol: 24).', '6 Tokens'),
	array('/images/originals/Zaoan_Chess_Box.gif', 'Zaoan Chess Box', 'Caixa especial de colecionador feita de jade e obsidiana (Vol: 32).', '8 Tokens'),
	array('/images/originals/Bar_of_Gold.gif', 'Pair of Soft Boots', 'Bota clássica com regeneração contínua de vida e mana.', '10 Tokens'),
	array('/images/originals/Draken_Doll.gif', 'Rift Runner Mount Doll', 'Item exclusivo que desbloqueia a montaria Rift Runner ao usar.', '12 Tokens'),
	array('/images/originals/Bear_Doll.gif', 'Vibrant Egg (Mount)', 'Ovo raro que desbloqueia uma montaria exclusiva de evento ao usar.', '15 Tokens')
);

$main_content .= '
<center><h2><b><font color="red">EVENT SHOP</font></b></h2></center>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Como conseguir Golden Raid Tokens?</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			Você ganha <b>Golden Raid Tokens</b> (item ID 21399) vencendo os eventos automáticos ou concluindo a <b>Expedição Semanal</b>:<br><br>
			&bull; <a href="?subtopic=contracts"><b>Expedição Semanal (!contratos)</b></a> (4 biomas na semana = +1 Token garantido, máx. 1/semana por conta)<br>
			&bull; <a href="?subtopic=battlefield"><b>BattleField Event</b></a> (Sex, Sáb e Dom às 20:00)<br>
			&bull; <a href="?subtopic=capturetheflag"><b>Capture The Flag</b></a> (Qua às 20:00 | Sáb e Dom às 16:00)<br>
			&bull; <a href="?subtopic=zombie"><b>Zombie Event</b></a> (Todos os dias às 17:00)<br>
			&bull; <a href="?subtopic=laststandindevent"><b>Last Man Standing</b></a> (Sáb e Dom às 18:00)
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Como trocar seus Tokens dentro do jogo</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td>
			Não é necessário procurar NPC! Basta clicar com <b>Use</b> em um <b>Golden Raid Token</b> na sua backpack ou digitar o comando <b>!eventshop</b> em qualquer lugar para abrir a loja moderna (com ícone e saldo ao vivo em modo bot-safe) e escolher sua recompensa.
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="14%" align="center"><b>Imagem</b></td>
		<td class="white"><b>Item &amp; Descrição</b></td>
		<td class="white" width="20%" align="center"><b>Custo</b></td>
	</tr>';

foreach($shopItems as $idx => $item)
{
	$bg = ($idx % 2 === 0) ? $light : $dark;
	$main_content .= '
	<tr bgcolor="' . $bg . '">
		<td align="center"><img src="' . htmlspecialchars($item[0]) . '" alt="' . htmlspecialchars($item[1]) . '"></td>
		<td><b>' . htmlspecialchars($item[1]) . '</b><br>' . htmlspecialchars($item[2]) . '</td>
		<td align="center"><b>' . htmlspecialchars($item[3]) . '</b></td>
	</tr>';
}

$main_content .= '</table>';
?>
