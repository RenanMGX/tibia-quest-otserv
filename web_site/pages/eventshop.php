<img id="ContentBoxHeadline" class="Title" src="layouts/tibiacom/images/header/headline-eventshop.png" alt="Contentbox headline">
<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$shopItems = array(
	array('/images/items/2268.gif', '100x Sudden Death Rune', 'Pacote com 100 runas SD para hunts solo e PvP.', '1 Token'),
	array('/images/items/2274.gif', '150x Avalanche Rune', 'Pacote com 150 runas AoE de gelo para hunts em massa.', '1 Token'),
	array('/images/items/2798.gif', '3x Blood Herb', 'Conjunto com 3 Blood Herbs clássicas para decoração ou troca.', '1 Token'),
	array('/images/items/9074.gif', 'Mystery Box (Sorte)', 'Caixa surpresa com chance de Tokens, Armas de Treino Duráveis, Soft Boots, Equips Raros e Mounts!', '2 Tokens'),
	array('/images/items/2160.gif', '10x Crystal Coin (100k)', 'Dinheiro extra para financiar suas hunts, bênçãos ou imbuements.', '2 Tokens'),
	array('/images/items/25172.gif', '5x Silver Token', 'Pacote com 5 Silver Tokens para trocas e progressão.', '2 Tokens'),
	array('/images/items/2173.gif', 'Amulet of Loss', 'Protege seus itens equipados ao morrer.', '2 Tokens'),
	array('/images/items/5908.gif', 'Obsidian Knife', 'Ferramenta essencial para extrair couros e itens raros de monstros.', '2 Tokens'),
	array('/images/items/5942.gif', 'Blessed Wooden Stake', 'Ferramenta para coletar Vampire Dusts e Demon Dusts.', '2 Tokens'),
	array('/images/items/25377.gif', '3x Gold Token', '3x Gold Tokens valiosos para imbuements e progressão.', '3 Tokens'),
	array('/images/items/12544.gif', 'Stamina Refill (42h)', 'Restaura toda a sua Stamina para 42 horas ao usar.', '3 Tokens'),
	array('/images/items/8981.gif', 'Experience Card (12h)', 'Ativa bônus de experiência por 12 horas (acumula tempo com outros cards).', '4 Tokens'),
	array('/images/items/18408.gif', 'Prismatic Ring', 'Anel defensivo de alta utilidade para hunts avançadas.', '4 Tokens'),
	array('/images/items/21475.gif', 'Pannier Backpack', 'Backpack exclusiva (Vol: 20).', '4 Tokens'),
	array('/images/items/23666.gif', 'Glooth Backpack', 'Backpack moderna de alta capacidade (Vol: 20).', '5 Tokens'),
	array('/images/items/26200.gif', 'Collar of Red Plasma', 'Colar de combate (+Skill Sword/Axe/Club +Resistência Física).', '5 Tokens'),
	array('/images/items/26198.gif', 'Collar of Blue Plasma', 'Colar arcano (+Magic Level +Proteção).', '5 Tokens'),
	array('/images/items/26199.gif', 'Collar of Green Plasma', 'Colar de precisão (+Distance +Proteção).', '5 Tokens'),
	array('/images/items/32384.gif', 'Durable Exercise Sword', '21.600 cargas (6h) de treino de Sword Fighting.', '5 Tokens'),
	array('/images/items/32385.gif', 'Durable Exercise Axe', '21.600 cargas (6h) de treino de Axe Fighting.', '5 Tokens'),
	array('/images/items/32386.gif', 'Durable Exercise Club', '21.600 cargas (6h) de treino de Club Fighting.', '5 Tokens'),
	array('/images/items/32387.gif', 'Durable Exercise Bow', '21.600 cargas (6h) de treino de Distance Fighting.', '5 Tokens'),
	array('/images/items/32388.gif', 'Durable Exercise Wand', '21.600 cargas (6h) de treino de Magic Level.', '5 Tokens'),
	array('/images/items/36065.gif', 'Durable Exercise Knuckles', '21.600 cargas (6h) de treino de Fist Fighting (Monk).', '5 Tokens'),
	array('/images/items/36073.gif', 'Durable Exercise Shield', '21.600 cargas (6h) de treino de Shielding.', '5 Tokens'),
	array('/images/items/2365.gif', 'Backpack of Holding', 'Backpack leve de alto valor com 24 slots (Vol: 24).', '6 Tokens'),
	array('/images/items/33318.gif', 'Book Backpack', 'Backpack temática (Vol: 22).', '6 Tokens'),
	array('/images/items/20620.gif', 'Zaoan Chess Box', 'Caixa especial de colecionador feita de jade e obsidiana (Vol: 32).', '8 Tokens'),
	array('/images/items/6132.gif', 'Pair of Soft Boots', 'Bota clássica com regeneração contínua de vida e mana.', '10 Tokens'),
	array('/images/items/11302.gif', 'Zaoan Helmet', 'Elmo clássico de resistência física (Arm 9 +5% Physical).', '10 Tokens'),
	array('/images/items/9778.gif', 'Yalahari Mask', 'Máscara arcana para Mages (+2 Magic Level).', '10 Tokens'),
	array('/images/items/40209.gif', 'Eldritch Monk Boots', 'Botas raras de Monk (+Fist Fighting e proteções).', '11 Tokens'),
	array('/images/items/12643.gif', 'Royal Scale Robe', 'Armadura para Mages (+2 Magic Level e proteção Fire).', '12 Tokens'),
	array('/images/items/8888.gif', "Master Archer's Armor", 'Armadura clássica para Paladins (+3 Distance Fighting).', '12 Tokens'),
	array('/images/items/12642.gif', 'Royal Draken Mail', 'Armadura para Knights (Arm 16 +3 Shielding +5% Physical).', '12 Tokens'),
	array('/images/items/40201.gif', 'Zaoan Monk Robe', 'Manto marcial raro para Monks (+Fist Fighting e defesa).', '12 Tokens'),
	array('/images/items/23588.gif', 'Green Light', 'Item luminoso decorativo raro para houses.', '5 Tokens'),
	array('/images/items/3954.gif', 'Bear Doll', 'Boneco colecionável clássico.', '5 Tokens'),
	array('/images/items/24763.gif', 'Rift Runner Mount Doll', 'Item exclusivo que desbloqueia a montaria Rift Runner ao usar.', '14 Tokens'),
	array('/images/items/26194.gif', 'Vibrant Egg (Mount)', 'Ovo raro que desbloqueia uma montaria exclusiva de evento ao usar.', '16 Tokens')
);

$main_content .= '
<center><h2><b><font color="red">EVENT SHOP</font></b></h2></center>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Como conseguir Golden Raid Tokens?</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			Você ganha <b>Golden Raid Tokens</b> (item ID 21399) participando da <b>Loteria Online</b>, do <b>Daily Reward (!daily)</b>, dos eventos automáticos ou concluindo a <b>Expedição Semanal</b>:<br><br>
			&bull; <a href="?subtopic=contracts"><b>Expedição Semanal (!contratos)</b></a> (4 biomas na semana = +1 Token garantido, máx. 1/semana por conta)<br>
			&bull; <a href="?subtopic=worldevents"><b>Loteria Online &amp; Daily Reward</b></a> (sorteios a cada 2h + Dia 5/Dia 7 do !daily)<br>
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
	$imgSrc = function_exists('ot_asset_url') ? ot_asset_url($item[0]) : $item[0];
	$main_content .= '
	<tr bgcolor="' . $bg . '">
		<td align="center"><img src="' . htmlspecialchars($imgSrc) . '" alt="' . htmlspecialchars($item[1]) . '"></td>
		<td><b>' . htmlspecialchars($item[1]) . '</b><br>' . htmlspecialchars($item[2]) . '</td>
		<td align="center"><b>' . htmlspecialchars($item[3]) . '</b></td>
	</tr>';
}

$main_content .= '</table>';
?>
