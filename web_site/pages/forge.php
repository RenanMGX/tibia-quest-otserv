<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$main_content .= '
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Forge System (Aprimoramento de Itens &amp; Tier +1 a +5)</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			O sistema de <b>Forge</b> permite aprimorar armas, armaduras, elmos, calças, botas e escudos equipados até o <b>Tier +5</b>, ganhando bônus permanentes de atributos e chances especiais de combate (<b>Fatal / Onslaught</b> e <b>Esquiva / Ruse</b>).<br><br>
			Para usar, basta equipar o item desejado e digitar <b>!forge</b> dentro do jogo!
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="24%"><b>Tipo de Equipamento</b></td>
		<td class="white" width="32%"><b>Bônus de Atributo</b></td>
		<td class="white"><b>Efeito Especial em Combate</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Armas</b></td>
		<td><b>+1 Ataque</b> por Tier (até +5 Atk)</td>
		<td><b>Fatal (Onslaught):</b> +2% de chance por Tier (até 10% no +5) de causar <b>+50% de dano</b> em monstros!</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Armaduras, Elmos, Calças e Botas</b></td>
		<td><b>+1 Armadura</b> por Tier (até +5 Arm)</td>
		<td><b>Esquiva (Ruse):</b> +1,5% de chance por Tier de desviar completamente de ataques de monstros (teto global de 25%).</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Escudos / Spellbooks</b></td>
		<td><b>+1 Defesa</b> por Tier (até +5 Def)</td>
		<td><b>Esquiva (Ruse):</b> +1,5% de chance por Tier somada ao seu total de esquiva.</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" align="center"><b>Tier</b></td>
		<td class="white" align="center"><b>Forja com Ouro</b></td>
		<td class="white" align="center"><b>Chance (Ouro)</b></td>
		<td class="white" align="center"><b>Fusão (1 Item Igual + Ouro)</b></td>
		<td class="white" align="center"><b>Chance (Fusão)</b></td>
	</tr>
	<tr bgcolor="' . $light . '" align="center">
		<td><b>+0 &rarr; +1</b></td>
		<td>50k gp</td>
		<td>80%</td>
		<td>25k gp + 1 cópia</td>
		<td><b>100%</b></td>
	</tr>
	<tr bgcolor="' . $dark . '" align="center">
		<td><b>+1 &rarr; +2</b></td>
		<td>150k gp</td>
		<td>65%</td>
		<td>75k gp + 1 cópia</td>
		<td><b>85%</b></td>
	</tr>
	<tr bgcolor="' . $light . '" align="center">
		<td><b>+2 &rarr; +3</b></td>
		<td>400k gp</td>
		<td>50%</td>
		<td>200k gp + 1 cópia</td>
		<td><b>70%</b></td>
	</tr>
	<tr bgcolor="' . $dark . '" align="center">
		<td><b>+3 &rarr; +4</b></td>
		<td>1kk gp</td>
		<td>35%</td>
		<td>500k gp + 1 cópia</td>
		<td><b>55%</b></td>
	</tr>
	<tr bgcolor="' . $light . '" align="center">
		<td><b>+4 &rarr; +5</b></td>
		<td>2.5kk gp</td>
		<td>20%</td>
		<td>1.25kk gp + 1 cópia</td>
		<td><b>40%</b></td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Regras e Segurança</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			<ul style="margin: 6px 0 6px 18px; padding: 0;">
				<li><b>Seu item nunca quebra:</b> em caso de falha na forja, o ouro (e a cópia usada na fusão) são consumidos, mas o equipamento principal <b>permanece seguro</b> no Tier atual.</li>
				<li><b>Fusão de itens iguais:</b> tenha outra cópia (Tier 0) do mesmo item na backpack para pagar <b>metade do ouro</b> e ganhar <b>+20% de chance de sucesso</b>.</li>
				<li><b>Pagamento prático:</b> o ouro pode estar tanto na sua backpack quanto no seu saldo do banco.</li>
				<li><b>Comandos:</b> <code>!forge</code> (abre a janela de aprimoramento) e <code>!forge status</code> (mostra suas chances totais de Fatal e Esquiva).</li>
			</ul>
		</td>
	</tr>
</table>
';
?>
