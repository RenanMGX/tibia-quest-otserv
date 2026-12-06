<?php
if(!defined('INITIALIZED'))
	exit;

$vdark = $config['site']['vdarkborder'];
$dark = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

$main_content .= '
<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Reward Chest System (Baú de Recompensas em Bosses)</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			O <b>Reward Chest</b> garante que <b>cada jogador</b> que participar da batalha contra um boss especial receba sua própria recompensa proporcional à sua participação — sem disputa caótica pelo corpo e sem depender de divisão manual de loot.<br><br>
			Ao derrotar o boss, o sistema calcula automaticamente a pontuação de cada participante e gera uma bolsa de recompensa individual.
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" width="24%"><b>Fator de Participação</b></td>
		<td class="white"><b>Como conta na sua pontuação</b></td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Dano Causado (DPS)</b></td>
		<td>Todo dano direto causado ao boss aumenta sua participação na batalha.</td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td><b>Dano Recebido (Tank)</b></td>
		<td>Bloquear o boss e absorver os ataques dele também conta pontos equivalentes para knights e blockers.</td>
	</tr>
	<tr bgcolor="' . $light . '">
		<td><b>Cura em Aliados (Healer)</b></td>
		<td>Curar jogadores que estão enfrentando o boss conta pontos de suporte para druids e healers.</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white"><b>Onde resgatar sua recompensa</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td>
			<ul style="margin: 6px 0 6px 18px; padding: 0;">
				<li><b>Direto no corpo do boss:</b> ao abrir o corpo do boss logo após a morte, cada participante vê apenas a <b>sua própria bolsa de recompensa</b>.</li>
				<li><b>No Reward Chest (Depot):</b> caso não consiga abrir o corpo ou saia da sala, sua recompensa fica salva automaticamente no <b>Baú de Recompensas (Reward Chest)</b> dentro do Depot Locker de qualquer cidade.</li>
				<li><b>Segurança contra desconexão:</b> mesmo se você cair ou sair antes da morte do boss, se participou da luta sua recompensa é salva automaticamente no seu Reward Chest.</li>
				<li><b>Itens únicos:</b> itens marcados como únicos do boss são concedidos ao jogador com maior pontuação geral da luta.</li>
			</ul>
		</td>
	</tr>
</table>
<br>

<table border="0" cellspacing="1" cellpadding="4" width="100%">
	<tr bgcolor="' . $vdark . '">
		<td class="white" colspan="5"><b>Principais Bosses com Reward Chest Ativo</b></td>
	</tr>
	<tr bgcolor="' . $light . '" align="center">
		<td width="20%"><img src="/images/originals/Ferumbras.gif" alt="Ferumbras"><br><b>Ferumbras</b></td>
		<td width="20%"><img src="/images/originals/Orshabaal.gif" alt="Orshabaal"><br><b>Orshabaal</b></td>
		<td width="20%"><img src="/images/originals/Morgaroth.gif" alt="Morgaroth"><br><b>Morgaroth</b></td>
		<td width="20%"><img src="/images/originals/Ghazbaran.gif" alt="Ghazbaran"><br><b>Ghazbaran</b></td>
		<td width="20%"><img src="/images/originals/Gaz%27Haragoth.gif" alt="Gaz\'haragoth"><br><b>Gaz\'haragoth</b></td>
	</tr>
	<tr bgcolor="' . $dark . '">
		<td colspan="5">
			<b>Outros bosses compatíveis no servidor:</b> Jaul, Obujos, Tanjis, Mad Mage, Raging Mage, Mawhawk, Omrafir, Prince Drazzak, Chayenne, Chizzoron the Distorter, Furyosa, Hirintror, The Pale Count, The Welter, Tyrn, White Pale, Zulazza the Corruptor, Zushuka, Bibby Bloodbath, Weakened Shlorg, The Mutated Pumpkin e Ocyakao.
		</td>
	</tr>
</table>
';
?>
