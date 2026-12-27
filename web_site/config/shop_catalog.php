<?php
// Catalogo oficial da loja do site (escala Mercado Pago: 100 TP$ = R$ 1,00)
// Formato: array(points, itemid1, count1, offer_type, offer_description, offer_name, offer_category, offer_new)

function getDefaultShopCatalogVersion() {
	return 'v14_monk_expansions_2026_12_27';
}

function getDefaultShopCatalogOffers() {
	return array(
		// === CATEGORIA 1: ITEMS VIPS (Balanceado para Knight, Paladin, Sorcerer, Druid e Monk) ===
		array(4500, 22400, 1, 'item', 'Espada de uma mao lendaria (+2 Sword, +1 Shielding). O apice para Knights.', 'Umbral Masterblade', 1, 1),
		array(5000, 22403, 1, 'item', 'Espada de duas maos devastadora (+3 Sword) para hunts de altissimo nivel e PvP.', 'Umbral Master Slayer', 1, 1),
		array(4500, 22406, 1, 'item', 'Machado de uma mao lendario (+2 Axe, +1 Shielding) com dano brutal.', 'Umbral Master Axe', 1, 1),
		array(5000, 22409, 1, 'item', 'Machado de duas maos lendario (+3 Axe) feito para destruir qualquer alvo.', 'Umbral Master Chopper', 1, 1),
		array(4500, 22412, 1, 'item', 'Clava de uma mao lendaria (+2 Club, +1 Shielding) para mestres de Club.', 'Umbral Master Mace', 1, 1),
		array(5000, 22415, 1, 'item', 'Martelo de duas maos lendario (+3 Club) de impacto esmagador.', 'Umbral Master Hammer', 1, 1),
		array(3800, 25174, 1, 'item', 'Armadura de elite para Knights (Arm 18, +4 Sword/Axe/Club e protecao Fire).', 'Fireheart Cuirass', 1, 1),
		array(3800, 25177, 1, 'item', 'Armadura de elite para Knights (Arm 18, +4 Sword/Axe/Club e protecao Earth).', 'Earthheart Cuirass', 1, 1),
		array(3800, 25180, 1, 'item', 'Armadura de elite para Knights (Arm 18, +4 Sword/Axe/Club e protecao Energy).', 'Thunderheart Cuirass', 1, 1),
		array(3800, 25183, 1, 'item', 'Armadura de elite para Knights (Arm 18, +4 Sword/Axe/Club e protecao Ice).', 'Frostheart Cuirass', 1, 1),
		array(6000, 2390, 1, 'item', 'A mitica Cyclopmania Sword. Reliquia lendaria de ataque colossal e prestigio supremo.', 'Magic Longsword', 1, 1),
		array(3500, 8925, 1, 'item', 'Machado raro de uma mao com ataque altissimo e prestigio lendario.', 'Solar Axe', 1, 0),
		array(3800, 8926, 1, 'item', 'Machado demoniaco de duas maos com poder ofensivo brutal.', 'Demonwing Axe', 1, 0),
		array(3500, 8927, 1, 'item', 'Clava rarissima de uma mao forjada para guerreiros de elite.', 'Dark Trinity Mace', 1, 0),
		array(2800, 12644, 1, 'item', 'Escudo lendario para Knights com +3 Sword Fighting e defesa de elite.', 'Shield of Corruption', 1, 0),
		array(3000, 8905, 1, 'item', 'Escudo rarissimo encantavel que se adapta a qualquer situacao de combate.', 'Rainbow Shield', 1, 0),
		array(5000, 22418, 1, 'item', 'Arco lendario (+3 Distance, +5% Hit, Alcance 7) com precisao absoluta para Paladins.', 'Umbral Master Bow', 1, 1),
		array(5000, 22421, 1, 'item', 'Besta lendaria (+3 Distance, +9 Atk) de impacto massivo para Paladins.', 'Umbral Master Crossbow', 1, 1),
		array(3800, 25186, 1, 'item', 'Tabardo de elite para Paladins (Arm 18, +4 Distance Fighting e protecao Fire).', 'Firesoul Tabard', 1, 1),
		array(3800, 25187, 1, 'item', 'Tabardo de elite para Paladins (Arm 18, +4 Distance Fighting e protecao Earth).', 'Earthsoul Tabard', 1, 1),
		array(3800, 25188, 1, 'item', 'Tabardo de elite para Paladins (Arm 18, +4 Distance Fighting e protecao Energy).', 'Thundersoul Tabard', 1, 1),
		array(3800, 25189, 1, 'item', 'Tabardo de elite para Paladins (Arm 18, +4 Distance Fighting e protecao Ice).', 'Frostsoul Tabard', 1, 1),
		array(3200, 8854, 1, 'item', 'Arco lendario de longo alcance (+5% Hit, +3 Atk, Alcance 7) para Paladins.', 'Warsinger Bow', 1, 0),
		array(3000, 16111, 1, 'item', 'Besta brutal (+9 Atk) de dano massivo para Paladins explodirem bosses.', 'Thorn Spitter', 1, 1),
		array(4500, 22424, 1, 'item', 'Livro arcano lendario (+4 Magic Level e protecoes elementais) para Sorcerers e Druids.', 'Umbral Master Spellbook', 1, 1),
		array(4500, 25422, 1, 'item', 'Cajado lendario do Ferumbras (+1 Magic Level, Alcance 4) para Mages de elite.', 'Ferumbras Staff', 1, 1),
		array(3800, 25190, 1, 'item', 'Manto arcano de elite para Mages (Arm 15, +4 Magic Level e protecao Fire).', 'Firemind Raiment', 1, 1),
		array(3800, 25191, 1, 'item', 'Manto arcano de elite para Mages (Arm 15, +4 Magic Level e protecao Earth).', 'Earthmind Raiment', 1, 1),
		array(3800, 25192, 1, 'item', 'Manto arcano de elite para Mages (Arm 15, +4 Magic Level e protecao Energy).', 'Thundermind Raiment', 1, 1),
		array(3800, 25193, 1, 'item', 'Manto arcano de elite para Mages (Arm 15, +4 Magic Level e protecao Ice).', 'Frostmind Raiment', 1, 1),
		array(2800, 16112, 1, 'item', 'Spellbook de elite com +4 Magic Level para explosoes de dano magico.', 'Spellbook of Ancient Arcana', 1, 0),
		array(2600, 12647, 1, 'item', 'Spellbook raro com +3 Magic Level e defesa solida para Sorcerers e Druids.', 'Snake Gods Wristguard', 1, 0),
		array(4800, 40358, 1, 'item', 'Katar lendario Lv 250 para Monks (Atk 43, Def 18, +3 Fist Fighting, 2 imbuements). Forjado por Eruaran.', 'Umbral Master Katar', 1, 1),
		array(5500, 5903, 1, 'item', 'O chapeu mais cobicado do Tibia! Desbloqueia o lendario Mage Addon completo.', 'Ferumbras Hat', 1, 1),
		array(3500, 2646, 1, 'item', 'Botas douradas rarissimas, simbolo maximo de poder, defesa e ostentacao.', 'Golden Boots', 1, 1),
		array(2000, 6132, 1, 'item', 'Regeneracao acelerada de vida e mana. Indispensavel para todas as vocacoes.', 'Pair of Soft Boots', 1, 1),
		array(1800, 9932, 1, 'item', 'Protecao contra fogo e visual marcante para hunts perigosas.', 'Firewalker Boots', 1, 0),

		// --- Bags Lendarias End-Game (Abrem 1 equipamento aleatorio oficial da expansao) ---
		array(3500, 37481, 1, 'item', 'Bau misterioso das Warzones 7-9. Ao usar, entrega 1 equipamento Eldritch oficial aleatorio.', 'Eldritch Casket', 1, 1),
		array(5800, 37049, 1, 'item', 'Bag rara da Soul War. Ao usar, entrega 1 equipamento Soul oficial aleatorio (Lv 400).', 'Bag You Desire', 1, 1),
		array(6200, 38768, 1, 'item', 'Bag rara de Gnomprona. Ao usar, entrega 1 equipamento Primal oficial aleatorio (Lv 400).', 'Primal Bag', 1, 1),
		array(9500, 39170, 1, 'item', 'Bag maxima de Rotten Blood. Ao usar, entrega 1 equipamento Sanguine oficial aleatorio (Lv 500-600).', 'Bag You Covet', 1, 1),
		array(4800, 40390, 1, 'item', 'Cofre demonico Inferniarch. Ao usar, entrega 1 equipamento aleatorio Inferniarch, Amber, Merudri ou Candia.', 'Coffret of the Inferniarch', 1, 1),
		array(6400, 40392, 1, 'item', 'Bau da Tumba Graveborn. Ao usar, entrega 1 equipamento aleatorio Crypt (Lv 450), Stag (Lv 400+) ou Norcferatu.', 'Graveborn Vault Chest', 1, 1),
		array(9200, 40391, 1, 'item', 'Cofre lunar Moonsilver. Ao usar, entrega 1 item aleatorio Moonsilver (Lv 1000) ou Corrupted Moonsilver.', 'Moonsilver Coffer', 1, 1),

		// --- Set Soul War (Lv 400) ---
		array(7600, 37031, 1, 'item', 'Espada 1 mao Lv 400 para Knights (Atk 7 +45 Death, Def 32 +3, +5 Sword, Life/Mana Leech, 2 imbuements).', 'Soulcutter', 1, 1),
		array(8200, 37032, 1, 'item', 'Espada 2 maos Lv 400 para Knights (Atk 10 +47 Ice, Def 35, +5 Sword, Crit 10%/10%, 3 imbuements).', 'Soulshredder', 1, 1),
		array(7600, 37033, 1, 'item', 'Machado 1 mao Lv 400 para Knights (Atk 7 +45 Death, Def 32 +3, +5 Axe, Life/Mana Leech, 2 imbuements).', 'Soulbiter', 1, 1),
		array(8200, 37034, 1, 'item', 'Machado 2 maos Lv 400 para Knights (Atk 10 +47 Ice, Def 34, +5 Axe, Crit 10%/10%, 3 imbuements).', 'Souleater', 1, 1),
		array(7600, 37035, 1, 'item', 'Clava 1 mao Lv 400 para Knights (Atk 6 +46 Ice, Def 33 +3, +5 Club, Life/Mana Leech, 2 imbuements).', 'Soulcrusher', 1, 1),
		array(8200, 37036, 1, 'item', 'Clava 2 maos Lv 400 para Knights (Atk 10 +47 Energy, Def 35, +5 Club, Crit 10%/10%, 3 imbuements).', 'Soulmaimer', 1, 1),
		array(8500, 37037, 1, 'item', 'Arco Lv 400 para Paladins (Atk +8, Hit +5%, Range 6, +4 Dist, +7% Holy, Crit 10%/10%, 3 imbuements).', 'Soulbleeder', 1, 1),
		array(8200, 37038, 1, 'item', 'Besta Lv 400 para Paladins (Atk +9, Hit +6%, Range 6, +4 Dist, +7% Death, Crit 10%/10%, 3 imbuements).', 'Soulpiercer', 1, 1),
		array(8000, 37039, 1, 'item', 'Wand Lv 400 para Sorcerers (ML +5, +12% Death, +10% Crit Dmg, 2 imbuements).', 'Soultainter', 1, 1),
		array(8000, 37040, 1, 'item', 'Rod Lv 400 para Druids (ML +5, +12% Ice, Life/Mana Leech, 2 imbuements).', 'Soulhexer', 1, 1),
		array(7600, 37041, 1, 'item', 'Calca Lv 400 para Sorcerers (Arm 10, +3 ML, +10% protecao Death).', 'Soulshanks', 1, 1),
		array(7600, 37042, 1, 'item', 'Calca Lv 400 para Druids (Arm 10, +3 ML, +10% protecao Fire).', 'Soulstrider', 1, 1),
		array(8000, 37043, 1, 'item', 'Armadura Lv 400 para Paladins (Arm 18, +4 Dist, +3% Phys, +15% Fire, 2 imbuements).', 'Soulshell', 1, 1),
		array(7800, 37044, 1, 'item', 'Robe Lv 400 para Sorcerers (Arm 17, +4 ML, +4% protecao Phys, 2 imbuements).', 'Soulmantle', 1, 1),
		array(7800, 37045, 1, 'item', 'Robe Lv 400 para Druids (Arm 17, +4 ML, +10% protecao Death, 2 imbuements).', 'Soulshroud', 1, 1),
		array(7400, 37046, 1, 'item', 'Botas Lv 400 para Knights (Arm 4, +30 Speed, +1 Sword/Axe/Club, +7% Phys, +5% Fire, 1 imbuement).', 'Pair of Soulwalkers', 1, 1),
		array(7400, 37047, 1, 'item', 'Botas Lv 400 para Paladins (Arm 3, +40 Speed, +1 Dist, +5% protecao Phys, 1 imbuement).', 'Pair of Soulstalkers', 1, 1),
		array(7800, 37048, 1, 'item', 'Escudo Lv 400 para Knights (Def 55, +10% Phys, +10% Death, 1 imbuement).', 'Soulbastion', 1, 1),
		array(8200, 40354, 1, 'item', 'Armas duplas Lv 400 para Monks (Atk 12 +34 Energy, Def 21, +5 Fist, +1 ML, Crit 10%/10%, 3 imbuements).', 'Soulkamas', 1, 1),
		array(7800, 40191, 1, 'item', 'Tunica Soul War para Monks (Arm 11, +4 Fist, +2 ML, +8% Ice, +5% Magic, +4% Phys, 2 imbuements).', 'Soulgarb', 1, 1),
		array(7400, 40219, 1, 'item', 'Botas Soul War para Monks (Arm 2, +3 Fist, +6% Ice, +3% Phys, 1 imbuement).', 'Soulsoles', 1, 1),

		// --- Set Primal Ordeal — Gnomprona (Lv 400) ---
		array(9200, 38601, 1, 'item', 'Armadura Primal Lv 400 para Knights (Arm 20, +13% Phys, +4 Sword/Axe/Club, 2 imbuements).', 'Spiritthorn Armor', 1, 1),
		array(8800, 38602, 1, 'item', 'Elmo Primal Lv 400 para Knights (Arm 12, +6% Phys, +10% Energy, +3 Melee, 2 imbuements).', 'Spiritthorn Helmet', 1, 1),
		array(8800, 38603, 1, 'item', 'Elmo Primal Lv 400 para Paladins (Arm 11, +5% todas protecoes elementais/fisica, +3 Dist, 2 imbuements).', 'Alicorn Headguard', 1, 1),
		array(7600, 38604, 1, 'item', 'Aljava Primal Lv 400 para Paladins (12 slots, +1 Magic Level).', 'Alicorn Quiver', 1, 1),
		array(8500, 38605, 1, 'item', 'Coroa Primal Lv 400 para Sorcerers (Arm 9, +3% Phys, +7% Earth, +3 ML, 2 imbuements).', 'Arcanomancer Regalia', 1, 1),
		array(8500, 38606, 1, 'item', 'Spellbook Primal Lv 400 para Sorcerers (Def 36, +3% Phys, +8% Fire, +5 ML, 1 imbuement).', 'Arcanomancer Folio', 1, 1),
		array(8500, 38607, 1, 'item', 'Coroa Primal Lv 400 para Druids (Arm 9, +2% Phys, +9% Ice, +3 ML, 2 imbuements).', 'Arboreal Crown', 1, 1),
		array(8500, 38608, 1, 'item', 'Spellbook Primal Lv 400 para Druids (Def 36, +4% Phys, +6% Energy, +5 ML, 1 imbuement).', 'Arboreal Tome', 1, 1),
		array(5500, 38614, 1, 'item', 'Anel Primal carregado Lv 400 para Knights (Arm 2, +8% Phys, +4% Elem, +3 Melee; 3h de carga).', 'Charged Spiritthorn Ring', 1, 1),
		array(5500, 38617, 1, 'item', 'Anel Primal carregado Lv 400 para Paladins (+4% Elem/Holy/Death, +1 ML, +3 Dist; 3h de carga).', 'Charged Alicorn Ring', 1, 1),
		array(5500, 38620, 1, 'item', 'Anel Primal carregado Lv 400 para Sorcerers (+4% Elem, +2 ML, +1% Mana Leech; 3h de carga).', 'Charged Arcanomancer Sigil', 1, 1),
		array(5500, 38623, 1, 'item', 'Anel Primal carregado Lv 400 para Druids (+4% Elem, +2 ML, +1% Mana Leech; 3h de carga).', 'Charged Arboreal Ring', 1, 1),
		array(8000, 40262, 1, 'item', 'Chapeu mitico de Magma Bubble para Monks (Arm 7, +3 Fist, +2 ML, +8% Fire, +2% Magic, +4% Phys, 2 imbuements).', 'Ethereal Coned Hat', 1, 1),

		// --- Set Sanguine & Grand Sanguine — Rotten Blood (Lv 500-600) ---
		array(10800, 39157, 1, 'item', 'Calca Sanguine Lv 500 para Knights (Arm 12, +9% Phys, +6% Death, +4 Sword/Club/Axe).', 'Sanguine Legs', 1, 1),
		array(10800, 39162, 1, 'item', 'Calca Sanguine Lv 500 para Paladins (Arm 11, +7% Phys, +9% Energy, +4 Dist, +1 ML).', 'Sanguine Greaves', 1, 1),
		array(9600, 39165, 1, 'item', 'Botas Sanguine Lv 500 para Sorcerers (Arm 3, +20 Speed, +2% Phys, +8% Ice, +2 ML, 1 imbuement).', 'Sanguine Boots', 1, 1),
		array(9600, 39168, 1, 'item', 'Botas Sanguine Lv 500 para Druids (Arm 3, +20 Speed, +2% Phys, +8% Fire, +2 ML, 1 imbuement).', 'Sanguine Galoshes', 1, 1),
		array(11500, 39145, 1, 'item', 'Espada 1 mao Sanguine Lv 600 para Knights (Atk 8 +46 Fire, Def 32 +3, +5 Sword, Leech, 2 imbuements).', 'Sanguine Blade', 1, 1),
		array(14200, 39146, 1, 'item', 'Espada 1 mao Grand Sanguine Lv 600 para Knights (Sanguine Blade aprimorada com Crit 10%/12%).', 'Grand Sanguine Blade', 1, 1),
		array(11500, 39147, 1, 'item', 'Clava 1 mao Sanguine Lv 600 para Knights (Atk 8 +46 Death, Def 32 +3, +5 Club, Leech, 2 imbuements).', 'Sanguine Cudgel', 1, 1),
		array(14200, 39148, 1, 'item', 'Clava 1 mao Grand Sanguine Lv 600 para Knights (Sanguine Cudgel aprimorada com Crit 10%/12%).', 'Grand Sanguine Cudgel', 1, 1),
		array(11500, 39149, 1, 'item', 'Machado 1 mao Sanguine Lv 600 para Knights (Atk 8 +46 Fire, Def 32 +3, +5 Axe, Leech, 2 imbuements).', 'Sanguine Hatchet', 1, 1),
		array(14200, 39150, 1, 'item', 'Machado 1 mao Grand Sanguine Lv 600 para Knights (Sanguine Hatchet aprimorada com Crit 10%/12%).', 'Grand Sanguine Hatchet', 1, 1),
		array(12200, 39151, 1, 'item', 'Espada 2 maos Sanguine Lv 600 para Knights (Atk 8 +50 Energy, Def 35, +5 Sword, Crit 10%/12%, 3 imbuements).', 'Sanguine Razor', 1, 1),
		array(14800, 39152, 1, 'item', 'Espada 2 maos Grand Sanguine Lv 600 para Knights (+6 Sword, Crit 10%/15%, 3 imbuements).', 'Grand Sanguine Razor', 1, 1),
		array(12200, 39153, 1, 'item', 'Clava 2 maos Sanguine Lv 600 para Knights (Atk 8 +50 Earth, Def 35, +5 Club, Crit 10%/12%, 3 imbuements).', 'Sanguine Bludgeon', 1, 1),
		array(14800, 39154, 1, 'item', 'Clava 2 maos Grand Sanguine Lv 600 para Knights (+6 Club, Crit 10%/15%, 3 imbuements).', 'Grand Sanguine Bludgeon', 1, 1),
		array(12200, 39155, 1, 'item', 'Machado 2 maos Sanguine Lv 600 para Knights (Atk 8 +50 Death, Def 35, +5 Axe, Crit 10%/12%, 3 imbuements).', 'Sanguine Battleaxe', 1, 1),
		array(14800, 39156, 1, 'item', 'Machado 2 maos Grand Sanguine Lv 600 para Knights (+6 Axe, Crit 10%/15%, 3 imbuements).', 'Grand Sanguine Battleaxe', 1, 1),
		array(12500, 39158, 1, 'item', 'Arco Sanguine Lv 600 para Paladins (Atk +9, Hit +6%, +4 Dist, +6% Earth, Crit 10%/12%, 3 imbuements).', 'Sanguine Bow', 1, 1),
		array(15000, 39159, 1, 'item', 'Arco Grand Sanguine Lv 600 para Paladins (Atk +9, Hit +6%, +5 Dist, +6% Earth, Crit 10%/15%, 3 imbuements).', 'Grand Sanguine Bow', 1, 1),
		array(12000, 39160, 1, 'item', 'Besta Sanguine Lv 600 para Paladins (Atk +10, Hit +7%, +4 Dist, +6% Fire, Crit 10%/12%, 3 imbuements).', 'Sanguine Crossbow', 1, 1),
		array(14600, 39161, 1, 'item', 'Besta Grand Sanguine Lv 600 para Paladins (Atk +10, Hit +7%, +5 Dist, +6% Fire, Crit 10%/15%, 3 imbuements).', 'Grand Sanguine Crossbow', 1, 1),
		array(12000, 39163, 1, 'item', 'Wand Sanguine Lv 600 para Sorcerers (ML +5, +7% Earth, Leech, Crit 10%/12%, 2 imbuements).', 'Sanguine Coil', 1, 1),
		array(14600, 39164, 1, 'item', 'Wand Grand Sanguine Lv 600 para Sorcerers (ML +6, +7% Earth, Leech, Crit 10%/15%, 2 imbuements).', 'Grand Sanguine Coil', 1, 1),
		array(12000, 39166, 1, 'item', 'Rod Sanguine Lv 600 para Druids (ML +5, +7% Death, Leech, Crit 10%/5%, 2 imbuements).', 'Sanguine Rod', 1, 1),
		array(14600, 39167, 1, 'item', 'Rod Grand Sanguine Lv 600 para Druids (ML +6, +7% Death, Leech, Crit 10%/10%, 2 imbuements).', 'Grand Sanguine Rod', 1, 1),
		array(10800, 40247, 1, 'item', 'Calca Sanguine de Rotten Blood para Monks (Arm 6, +4 Fist, +2 ML, +8% Energy, +2% Magic, +4% Phys).', 'Sanguine Trousers', 1, 1),
		array(12200, 40351, 1, 'item', 'Garras Sanguine Lv 600 para Monks (Atk 12 +35 Earth, Def 21, +5 Fist, +2 ML, Crit 10%/12%, 3 imbuements).', 'Sanguine Claws', 1, 1),
		array(14800, 40337, 1, 'item', 'Garras Grand Sanguine Lv 600 para Monks (+6 Fist, +2 ML, Crit 10%/15%, Atk 12 +35 Earth, 3 imbuements).', 'Grand Sanguine Claws', 1, 1),

		// --- Arsenal Graveborn & Inferniarch (Expansoes Recentes) ---
		array(9200, 40330, 1, 'item', 'Arma 2 maos Crypt Lv 450 para Monks (Atk 45, Def 33, +4 Fist, +2 ML, +12% Magic, 3 imbuements).', 'Crypt Strike', 1, 1),
		array(9200, 40074, 1, 'item', 'Arco Crypt Lv 450 para Paladins (Atk +8, Hit +5%, Alcance 6, +3 Dist, +5% Ice, 3 imbuements).', 'Crypt Spine', 1, 1),
		array(9200, 40096, 1, 'item', 'Espada 2 maos Crypt Lv 450 para Knights (Atk 58, Def 33, +4 Sword, 3 imbuements).', 'Crypt Slicer', 1, 1),
		array(9200, 40117, 1, 'item', 'Machado 2 maos Crypt Lv 450 para Knights (Atk 58, Def 33, +4 Axe, 3 imbuements).', 'Crypt Splitter', 1, 1),
		array(9200, 40052, 1, 'item', 'Clava 2 maos Crypt Lv 450 para Knights (Atk 58, Def 33, +4 Club, 3 imbuements).', 'Crypt Breaker', 1, 1),
		array(9000, 40143, 1, 'item', 'Wand Crypt Lv 450 para Sorcerers (ML +4, +6% Fire, Alcance 5, 2 imbuements).', 'Crypt Bile', 1, 1),
		array(9000, 40134, 1, 'item', 'Rod Crypt Lv 450 para Druids (ML +4, +6% Energy, Alcance 5, 2 imbuements).', 'Crypt Jaw', 1, 1),
		array(6800, 40349, 1, 'item', 'Garras Inferniarch forjadas Lv 330 para Monks (Atk 11 +34 Energy, Def 21, +4 Fist, Crit 10%/35%, 1 imbuement).', 'Rending Inferniarch Claws', 1, 1),
		array(6800, 40085, 1, 'item', 'Arco Inferniarch forjado Lv 300 para Paladins (Atk +7, +2 Dist, +5% Earth, Crit 10%/35%, 2 imbuements).', 'Rending Inferniarch Bow', 1, 1),
		array(6600, 40098, 1, 'item', 'Espada 2 maos Inferniarch Lv 300 para Knights (Atk 8 +48 Energy, +4 Sword, Life Leech, 1 imbuement).', 'Draining Inferniarch Slayer', 1, 1),
		array(6600, 40148, 1, 'item', 'Wand Inferniarch forjada Lv 300 para Sorcerers (ML +4, +5% Earth, Crit 10%/35%, 1 imbuement).', 'Rending Inferniarch Wand', 1, 1),
		array(6600, 40139, 1, 'item', 'Rod Inferniarch forjada Lv 300 para Druids (ML +4, +5% Death, Crit 10%/35%, 1 imbuement).', 'Rending Inferniarch Rod', 1, 1),

		// === CATEGORIA 2: ITENS (Sets Endgame e Armas Top-Tier para todas as 5 vocacoes) ===
		array(2200, 15406, 1, 'item', 'Armadura top-tier para Knights com protecao fisica superior.', 'Ornate Chestplate', 2, 1),
		array(1600, 15412, 1, 'item', 'Calca de elite para Knights com excelente reducao de dano fisico.', 'Ornate Legs', 2, 0),
		array(1500, 15413, 1, 'item', 'Escudo pesado de elite com protecao fisica para tanques de linha de frente.', 'Ornate Shield', 2, 0),
		array(1400, 15410, 1, 'item', 'Botas pesadas de elite com protecao fisica para Knights.', 'Depth Calcei', 2, 0),
		array(1800, 12642, 1, 'item', 'Armadura pesada com bonus de Shielding e forte protecao fisica.', 'Royal Draken Mail', 2, 0),
		array(2000, 18465, 1, 'item', 'Espada de uma mao top-tier com bonus de Sword Fighting.', 'Shiny Blade', 2, 1),
		array(2000, 18451, 1, 'item', 'Machado cristalino de altissimo ataque e bonus de Axe Fighting.', 'Crystalline Axe', 2, 1),
		array(2000, 18452, 1, 'item', 'Clava poderosa de uma mao com bonus de Club Fighting.', 'Mycological Mace', 2, 1),
		array(1600, 15414, 1, 'item', 'Clava de elite de uma mao para Knights especialistas em Club.', 'Ornate Mace', 2, 0),
		array(1500, 2503, 1, 'item', 'Armadura rara e leve com excelente protecao fisica.', 'Dwarven Armor', 2, 0),
		array(1000, 2504, 1, 'item', 'Calca classica com reducao de dano fisico para qualquer vocacao.', 'Dwarven Legs', 2, 0),
		array(2000, 15407, 1, 'item', 'Armadura top-tier para Paladins com bonus de Distance e protecao Death.', 'Depth Lorica', 2, 1),
		array(1800, 8888, 1, 'item', 'Armadura classica de elite para Paladins com +3 Distance Fighting.', 'Master Archers Armor', 2, 1),
		array(1600, 12607, 1, 'item', 'Armadura leve e resistente para Paladins de alto nivel.', 'Elite Draken Mail', 2, 0),
		array(1400, 12645, 1, 'item', 'Elmo de elite para Paladins com bonus de Distance Fighting.', 'Elite Draken Helmet', 2, 1),
		array(1300, 18403, 1, 'item', 'Elmo prismatico com protecao fisica para hunts intensas.', 'Prismatic Helmet', 2, 0),
		array(1500, 18404, 1, 'item', 'Armadura prismatica agil com velocidade e protecao fisica.', 'Prismatic Armor', 2, 0),
		array(1400, 18405, 1, 'item', 'Calca prismatica de alto nivel com Distance Fighting e protecao fisica.', 'Prismatic Legs', 2, 0),
		array(1200, 18406, 1, 'item', 'Botas velozes com protecao fisica para sobreviver a qualquer lure.', 'Prismatic Boots', 2, 0),
		array(1400, 18410, 1, 'item', 'Escudo prismatico com bonus de Shielding e reducao de dano fisico.', 'Prismatic Shield', 2, 0),
		array(1100, 9777, 1, 'item', 'Calca de Paladins com Distance Fighting e protecao contra Death.', 'Yalahari Leg Piece', 2, 0),
		array(1300, 12646, 1, 'item', 'Botas ageis com +15 de velocidade para Paladins e Knights.', 'Draken Boots', 2, 0),
		array(1900, 18454, 1, 'item', 'Arco preciso de alto nivel com excelente bonus de ataque para Paladins.', 'Mycological Bow', 2, 1),
		array(1900, 18453, 1, 'item', 'Besta cristalina de alto nivel (+4 Atk, +3% Hit) para Paladins.', 'Crystal Crossbow', 2, 1),
		array(1500, 15643, 1, 'item', 'Arco veloz e preciso ideal para hunts em grupo e solo.', 'Hive Bow', 2, 0),
		array(1500, 15644, 1, 'item', 'Besta ornamentada de alto alcance para Paladins.', 'Ornate Crossbow', 2, 0),
		array(1400, 18398, 1, 'item', 'Elmo de elite para Sorcerers e Druids com +2 Magic Level e protecao Earth.', 'Gill Gugel', 2, 1),
		array(1700, 18399, 1, 'item', 'Manto arcano de elite com Magic Level para maximizar seu dano magico.', 'Gill Coat', 2, 1),
		array(1500, 18400, 1, 'item', 'Calca arcana de elite com bonus de Magic Level para Mages.', 'Gill Legs', 2, 1),
		array(1200, 9778, 1, 'item', 'Mascara classica de Mages com +2 Magic Level.', 'Yalahari Mask', 2, 0),
		array(1800, 12643, 1, 'item', 'Manto lendario para Mages com +2 Magic Level e protecao contra Fire.', 'Royal Scale Robe', 2, 1),
		array(1700, 21725, 1, 'item', 'Manto flamejante de elite (+2 Magic Level e protecao Fire) para Mages.', 'Furious Frock', 2, 1),
		array(1400, 21700, 1, 'item', 'Calca arcana gelida com protecao elemental para Sorcerers e Druids.', 'Icy Culottes', 2, 0),
		array(1300, 15409, 1, 'item', 'Calca resistente com protecao contra Energy para Mages.', 'Depth Ocrea', 2, 0),
		array(1300, 15411, 1, 'item', 'Escudo magico leve com protecao elemental para Mages.', 'Depth Scutum', 2, 0),
		array(1600, 8918, 1, 'item', 'Spellbook classico de alto nivel com +3 Magic Level.', 'Spellbook of Dark Mysteries', 2, 0),
		array(1200, 8903, 1, 'item', 'Spellbook equilibrado com +2 Magic Level para hunts diarias.', 'Spellbook of Lost Souls', 2, 0),
		array(1400, 18390, 1, 'item', 'Varinha de energia de alto nivel com +1 Magic Level para Sorcerers.', 'Wand of Defiance', 2, 1),
		array(1400, 18409, 1, 'item', 'Varinha de fogo de alto nivel com +1 Magic Level para Sorcerers.', 'Wand of Everblazing', 2, 1),
		array(1400, 18412, 1, 'item', 'Cajado de gelo de alto nivel com +1 Magic Level para Druids.', 'Glacial Rod', 2, 1),
		array(1400, 18411, 1, 'item', 'Cajado de terra de alto nivel com +1 Magic Level para Druids.', 'Muck Rod', 2, 1),
		array(1000, 8922, 1, 'item', 'Varinha classica de Death para Sorcerers.', 'Wand of Voodoo', 2, 0),
		array(1000, 8920, 1, 'item', 'Varinha classica de Energy para Sorcerers.', 'Wand of Starstorm', 2, 0),
		array(1000, 8912, 1, 'item', 'Cajado classico de Earth para Druids.', 'Springsprout Rod', 2, 0),
		array(1000, 8910, 1, 'item', 'Cajado classico de Death para Druids.', 'Underworld Rod', 2, 0),

		// --- Set Cobra Bastion (Lv 220-270) ---
		array(2600, 36136, 1, 'item', 'Amuleto Cobra Lv 250 para todas as vocacoes (Arm 4, +9% protecao Death).', 'Cobra Amulet', 2, 1),
		array(3200, 36454, 1, 'item', 'Elmo Cobra Lv 270 para Knights (Arm 9, +1 Sword/Club/Axe, +5% Phys, 2 imbuements).', 'Cobra Hood', 2, 1),
		array(2600, 36451, 1, 'item', 'Botas Cobra Lv 220 para Knights (Arm 3, +20 Speed, +6% Phys, 1 imbuement).', 'Cobra Boots', 2, 1),
		array(3000, 36455, 1, 'item', 'Espada 1 mao Cobra Lv 220 para Knights (Atk 52, Def 31 +2, +3 Sword, 2 imbuements).', 'Cobra Sword', 2, 1),
		array(3000, 36453, 1, 'item', 'Machado 1 mao Cobra Lv 220 para Knights (Atk 8 +44 Ice, Def 29 +2, +2 Axe, 2 imbuements).', 'Cobra Axe', 2, 1),
		array(3000, 36452, 1, 'item', 'Clava 1 mao Cobra Lv 220 para Knights (Atk 8 +44 Fire, Def 29 +2, +2 Club, 2 imbuements).', 'Cobra Club', 2, 1),
		array(3200, 36450, 1, 'item', 'Besta Cobra Lv 220 para Paladins (Atk +7, Hit +6%, Range 6, +1 Dist, 2 imbuements).', 'Cobra Crossbow', 2, 1),
		array(3400, 36456, 1, 'item', 'Wand Cobra Lv 270 para Sorcerers (ML +2, Crit +5% / +25% Dmg, 2 imbuements).', 'Cobra Wand', 2, 1),
		array(3100, 36457, 1, 'item', 'Rod Cobra Lv 220 para Druids (ML +2, Life Leech 18%, 2 imbuements).', 'Cobra Rod', 2, 1),

		// --- Set Lion Sanctum (Lv 220-270) ---
		array(2800, 36369, 1, 'item', 'Amuleto Lion Lv 230 para todas as vocacoes (Arm 3, +3% Phys, +7% Ice).', 'Lion Amulet', 2, 1),
		array(3400, 36367, 1, 'item', 'Elmo Lion Lv 230 para Paladins (Arm 7, +2 Dist, +3% Phys, +5% Earth, 2 imbuements).', 'Lion Spangenhelm', 2, 1),
		array(4200, 36368, 1, 'item', 'Armadura Lion Lv 270 para Knights (Arm 17, +3 Sword/Club/Axe, +6% Phys, 2 imbuements).', 'Lion Plate', 2, 1),
		array(3800, 36365, 1, 'item', 'Escudo Lion Lv 250 para Knights (Def 51, +7% Phys, +10% Earth, 1 imbuement).', 'Lion Shield', 2, 1),
		array(3600, 36364, 1, 'item', 'Spellbook Lion Lv 220 para Mages (Def 32, ML +4, +3% Phys, +7% Ice, 1 imbuement).', 'Lion Spellbook', 2, 1),
		array(3600, 36366, 1, 'item', 'Espada 1 mao Lion Lv 270 para Knights (Atk 8 +44 Earth, Def 31 +2, +3 Sword, 2 imbuements).', 'Lion Longsword', 2, 1),
		array(3600, 36390, 1, 'item', 'Machado 1 mao Lion Lv 270 para Knights (Atk 8 +44 Earth, Def 31 +2, +3 Axe, 2 imbuements).', 'Lion Axe', 2, 1),
		array(3600, 36391, 1, 'item', 'Clava 1 mao Lion Lv 270 para Knights (Atk 8 +44 Earth, Def 31 +2, +3 Club, 2 imbuements).', 'Lion Hammer', 2, 1),
		array(3900, 36361, 1, 'item', 'Arco Lion Lv 270 para Paladins (Atk +6, Hit +6%, +1 Dist, +5% Ice, 3 imbuements).', 'Lion Longbow', 2, 1),
		array(3700, 36362, 1, 'item', 'Rod Lion Lv 270 para Druids (ML +2, Crit +5% / +25% Dmg, 2 imbuements).', 'Lion Rod', 2, 1),
		array(3400, 36363, 1, 'item', 'Wand Lion Lv 220 para Sorcerers (ML +2, Life Leech 18%, 2 imbuements).', 'Lion Wand', 2, 1),

		// --- Set Eldritch & Gilded Eldritch (Lv 250-300) ---
		array(4600, 37403, 1, 'item', 'Armadura Eldritch Lv 250 para Knights (Arm 16, +10% Phys, 2 imbuements).', 'Eldritch Cuirass', 2, 1),
		array(3800, 37396, 1, 'item', 'Escudo Eldritch Lv 270 para Knights (Def 39, +4% Phys, 1 imbuement).', 'Eldritch Shield', 2, 1),
		array(4200, 37397, 1, 'item', 'Espada 2 maos Eldritch Lv 270 para Knights (Atk 6 +50 Fire, Def 33, +3 Sword, 2 imbuements).', 'Eldritch Claymore', 2, 1),
		array(5400, 37398, 1, 'item', 'Versao dourada refinada por Gnomaurum da Eldritch Claymore (Lv 270, 2H Fire, 2 imbuements).', 'Gilded Eldritch Claymore', 2, 1),
		array(4200, 37399, 1, 'item', 'Clava 2 maos Eldritch Lv 270 para Knights (Atk 6 +50 Fire, Def 33, +3 Club, 2 imbuements).', 'Eldritch Warmace', 2, 1),
		array(5400, 37400, 1, 'item', 'Versao dourada refinada por Gnomaurum da Eldritch Warmace (Lv 270, 2H Fire, 2 imbuements).', 'Gilded Eldritch Warmace', 2, 1),
		array(4200, 37401, 1, 'item', 'Machado 2 maos Eldritch Lv 270 para Knights (Atk 56, Def 33, +3 Axe, 2 imbuements).', 'Eldritch Greataxe', 2, 1),
		array(5400, 37402, 1, 'item', 'Versao dourada refinada por Gnomaurum do Eldritch Greataxe (Lv 270, 2H, 2 imbuements).', 'Gilded Eldritch Greataxe', 2, 1),
		array(4400, 37404, 1, 'item', 'Arco Eldritch Lv 250 para Paladins (Atk +6, Hit +6%, +2 Dist, +1 ML, 3 imbuements).', 'Eldritch Bow', 2, 1),
		array(5600, 37405, 1, 'item', 'Versao dourada refinada por Gnomaurum do Eldritch Bow (Lv 250, 3 imbuements).', 'Gilded Eldritch Bow', 2, 1),
		array(3400, 37406, 1, 'item', 'Aljava Eldritch Lv 250 para Paladins (8 slots de capacidade).', 'Eldritch Quiver', 2, 1),
		array(4000, 37407, 1, 'item', 'Calca Eldritch Lv 250 para Paladins (Arm 9, +2 Dist, +2% Phys, +7% Holy).', 'Eldritch Breeches', 2, 1),
		array(4100, 37410, 1, 'item', 'Elmo Eldritch Lv 250 para Sorcerers (Arm 7, +2 ML, +7% Ice, 2 imbuements).', 'Eldritch Cowl', 2, 1),
		array(4100, 37411, 1, 'item', 'Capuz Eldritch Lv 250 para Druids (Arm 7, +2 ML, +7% Earth, 2 imbuements).', 'Eldritch Hood', 2, 1),
		array(4600, 37412, 1, 'item', 'Spellbook Eldritch Lv 300 para Sorcerers (Def 21, +4 ML, +6% Earth, 1 imbuement).', 'Eldritch Folio', 2, 1),
		array(4600, 37413, 1, 'item', 'Spellbook Eldritch Lv 300 para Druids (Def 21, +4 ML, +6% Fire, 1 imbuement).', 'Eldritch Tome', 2, 1),
		array(4100, 37408, 1, 'item', 'Wand Eldritch Lv 250 para Sorcerers (ML +2, +4% Energy, 2 imbuements).', 'Eldritch Wand', 2, 1),
		array(5300, 37409, 1, 'item', 'Versao dourada refinada por Gnomaurum da Eldritch Wand (Lv 250, 2 imbuements).', 'Gilded Eldritch Wand', 2, 1),
		array(4100, 37414, 1, 'item', 'Rod Eldritch Lv 250 para Druids (ML +2, +4% Earth, 2 imbuements).', 'Eldritch Rod', 2, 1),
		array(5300, 37415, 1, 'item', 'Versao dourada refinada por Gnomaurum da Eldritch Rod (Lv 250, 2 imbuements).', 'Gilded Eldritch Rod', 2, 1),

		// --- Set Naga / Marapur (Lv 200-300) ---
		array(3200, 38349, 1, 'item', 'Amuleto Naga Lv 200 para Knights (+3 Sword/Axe/Club, +7% Phys, +15% Ice, 2h carregado).', 'Enchanted Turtle Amulet', 2, 1),
		array(4400, 38312, 1, 'item', 'Espada 1 mao Naga Lv 300 para Knights (Atk 8 +44 Ice, Def 31 +3, +3 Sword, 2 imbuements).', 'Naga Sword', 2, 1),
		array(4400, 38313, 1, 'item', 'Machado 1 mao Naga Lv 300 para Knights (Atk 8 +44 Energy, Def 31 +3, +3 Axe, 2 imbuements).', 'Naga Axe', 2, 1),
		array(4400, 38314, 1, 'item', 'Clava 1 mao Naga Lv 300 para Knights (Atk 52, Def 31 +3, +3 Club, 2 imbuements).', 'Naga Club', 2, 1),
		array(3900, 38315, 1, 'item', 'Botas Naga Lv 270 para Knights (Arm 3, +5% Phys, +5% Ice, 1 imbuement).', 'Frostflower Boots', 2, 1),
		array(4600, 38316, 1, 'item', 'Besta Naga Lv 300 para Paladins (Atk +8, Hit +6%, +2 Dist, +4% Earth, 3 imbuements).', 'Naga Crossbow', 2, 1),
		array(3600, 38317, 1, 'item', 'Aljava Naga Lv 250 para Paladins (8 slots, +2% protecao Ice).', 'Naga Quiver', 2, 1),
		array(4000, 38318, 1, 'item', 'Botas Naga Lv 270 para Paladins (Arm 2, +30 Speed, +1 Dist, +7% Ice, 1 imbuement).', 'Feverbloom Boots', 2, 1),
		array(4200, 38319, 1, 'item', 'Wand Naga Lv 250 para Sorcerers (ML +2, +4% Ice, 2 imbuements).', 'Naga Wand', 2, 1),
		array(4200, 38320, 1, 'item', 'Rod Naga Lv 250 para Druids (ML +2, +4% Fire, 2 imbuements).', 'Naga Rod', 2, 1),
		array(4800, 38321, 1, 'item', 'Armadura Naga Lv 270 para Sorcerers (Arm 16, +4 ML, +10% Fire, -2% Earth, 1 imbuement).', 'Dawnfire Sherwani', 2, 1),
		array(4900, 38322, 1, 'item', 'Tunica Naga Lv 300 para Druids (Arm 16, +4 ML, +3% Phys, 1 imbuement).', 'Midnight Tunic', 2, 1),
		array(4500, 38323, 1, 'item', 'Calca Naga Lv 300 para Sorcerers (Arm 8, +2 ML, +3% Phys).', 'Dawnfire Pantaloons', 2, 1),
		array(4400, 38324, 1, 'item', 'Calca Naga Lv 250 para Druids (Arm 8, +2 ML, +7% Ice).', 'Midnight Sarong', 2, 1),

		// --- Arsenal & Sets do Monk (Progressao Oficial) ---
		array(1800, 40331, 1, 'item', 'Garras Deepling Lv 135 para Monks (Atk 10 +32 Energy, Def 18, +2 Fist, +1 ML, 2 imbuements).', 'Depth Claws', 2, 1),
		array(2000, 40227, 1, 'item', 'Botas classicas para Monks (Arm 1, +2 Fist, +6% Ice, +3% Phys, 1 imbuement).', 'Yalahari Footwraps', 2, 1),
		array(2400, 40327, 1, 'item', 'Bastao Bambus Jo Lv 150 para Monks (Atk 10 +32 Earth, Def 19, +2 Fist, 2 imbuements).', 'Bambus Jo', 2, 1),
		array(3200, 40328, 1, 'item', 'Bastao Cobra Lv 250 para Monks (Atk 11 +33 Earth, Def 20, +4 Fist, Life Leech, 2 imbuements).', 'Cobra Bo', 2, 1),
		array(3400, 40334, 1, 'item', 'Sai Falcon Lv 300 para Monks (Atk 45, Def 20, +4 Fist, Life Leech, 2 imbuements).', 'Falcon Sai', 2, 1),
		array(3600, 40341, 1, 'item', 'Garras Lion Lv 270 para Monks (Atk 11 +34 Energy, Def 19, +4 Fist, Crit 10%/29%, 2 imbuements).', 'Lion Claws', 2, 1),
		array(3600, 40345, 1, 'item', 'Nunchaku of Destruction Lv 200 para Monks (Atk 42, Def 17, 3 imbuements).', 'Nunchaku of Destruction', 2, 1),
		array(4400, 40333, 1, 'item', 'Arma Eldritch Lv 250 para Monks (Atk 11 +33 Energy, Def 20, +2 Fist, +2 ML, 2 imbuements).', 'Eldritch Crescent Moon Spade', 2, 1),
		array(5400, 40336, 1, 'item', 'Versao dourada refinada da Eldritch Crescent Moon Spade (Lv 250, 2 imbuements).', 'Gilded Eldritch Crescent Moon Spade', 2, 1),
		array(3800, 40209, 1, 'item', 'Botas Eldritch para Monks (Arm 2, +2 Fist, +1 ML, +5% Energy, 1 imbuement).', 'Eldritch Monk Boots', 2, 1),
		array(4400, 40343, 1, 'item', 'Katar Naga Lv 300 para Monks (Atk 11 +33 Earth, Def 21, +3 Fist, +1 ML, 2 imbuements).', 'Naga Katar', 2, 1),
		array(4800, 40184, 1, 'item', 'Armadura Naga para Monks (Arm 10, +3 Fist, +2 ML, +6% Fire, +4% Magic, +2% Phys, 2 imbuements).', 'Naga Tanko', 2, 1),
		array(4600, 40326, 1, 'item', 'Kusarigama Amber Lv 330 para Monks (Atk 46, Def 20, +5 Fist, +1 ML, 2 imbuements).', 'Amber Kusarigama', 2, 1),
		array(3800, 40178, 1, 'item', 'Armadura Merudri para Monks (Arm 10, +4 Fist, +1 ML, +10% Earth, +4% Magic, 2 imbuements).', 'Merudri Battle Mail', 2, 1),
		array(3500, 40170, 1, 'item', 'Tunica elemental de Energia para Monks (Arm 9, +4 Fist, +1 ML, +8% Energy, +4% Magic).', 'Energy Robe', 2, 1),
		array(3500, 40175, 1, 'item', 'Tunica elemental de Gelo para Monks (Arm 9, +4 Fist, +1 ML, +8% Ice, +4% Magic).', 'Ice Robe', 2, 1),
		array(3500, 40176, 1, 'item', 'Tunica elemental de Terra para Monks (Arm 9, +4 Fist, +1 ML, +8% Earth, +4% Magic).', 'Leaf Robe', 2, 1),
		array(3500, 40177, 1, 'item', 'Tunica elemental de Fogo para Monks (Arm 9, +4 Fist, +1 ML, +8% Fire, +4% Magic).', 'Magma Robe', 2, 1),

		// --- Sets Inferniarch, Stag & Norcferatu (Todas as Vocacoes) ---
		array(4200, 40259, 1, 'item', 'Mascara Inferniarch para Monks (Arm 6, +2 Fist, +1 ML, +6% Death, +2% Magic, 2 imbuements).', 'Demon Mengu', 2, 1),
		array(4400, 40273, 1, 'item', 'Elmo Inferniarch para Knights (Arm 10, +2 Sword/Axe/Club, +6% Death, +3% Phys, 2 imbuements).', 'Maliceforged Helmet', 2, 1),
		array(4400, 40269, 1, 'item', 'Visor Inferniarch para Paladins (Arm 10, +2 Dist, +6% Death, +3% Phys, 2 imbuements).', 'Hellstalker Visor', 2, 1),
		array(4400, 40261, 1, 'item', 'Elmo Inferniarch para Mages (Arm 8, +2 ML, +6% Death, +2% Phys, 2 imbuements).', 'Dreadfire Headpiece', 2, 1),
		array(4600, 40260, 1, 'item', 'Mascara Demonfang para Mages (Arm 8, +3 ML, +5% Death, +2% Phys, 2 imbuements).', 'Demonfang Mask', 2, 1),
		array(5200, 40193, 1, 'item', 'Armadura Stag para Paladins (Arm 17, +3 Dist, +3 Shield, +6% Phys, 2 imbuements).', 'Stag Plate', 2, 1),
		array(5000, 40194, 1, 'item', 'Tunica Stag para Monks (Arm 10, +4 Fist, +4% Magic, +4% Phys, 2 imbuements).', 'Stag Robe', 2, 1),
		array(5400, 40368, 1, 'item', 'Escudo Stag refinado para Knights (Def 54, +2 Sword/Axe/Club, +12% Ice, +5% Phys, 1 imbuement).', 'Refined Stag Shield', 2, 1),
		array(5000, 40378, 1, 'item', 'Spellbook Stag para Mages (Def 34, +5 ML, +6% Energy, +2% Phys, 1 imbuement).', 'Stag Spellbook', 2, 1),
		array(4800, 40187, 1, 'item', 'Armadura Norcferatu para Knights (Arm 22, +3 Sword/Axe/Club, +4% Phys).', 'Norcferatu Tuskplate', 2, 1),
		array(4800, 40185, 1, 'item', 'Manto Norcferatu para Mages (Arm 16, +4 ML, +8% Earth, 1 imbuement).', 'Norcferatu Bloodhide', 2, 1),
		array(4800, 40186, 1, 'item', 'Manto Norcferatu de gelo para Mages (Arm 16, +4 ML, +8% Ice, 1 imbuement).', 'Norcferatu Bonecloak', 2, 1),

		// === CATEGORIA 3: UTILITARIOS (Boosts, Conforto, Rings, Runas, Municoes e Kits) ===
		array(500, 8981, 1, 'item', 'Ativa +30% de Experiencia por 12 horas! Acumula com stamina verde e outros cards.', 'Experience Card (+30% XP / 12h)', 3, 1),
		array(600, 12544, 1, 'item', 'Restaura sua Stamina instantaneamente para 42 horas completas! Volte a upar com bonus agora.', 'Stamina Refiller (42h Full)', 3, 1),
		array(1200, 11144, 1, 'item', 'Remove Red Skull ou Black Skull imediatamente e limpa seus frags injustificados!', 'Frag & Skull Remover', 3, 1),
		array(350, 2173, 1, 'bless', 'Ativa todas as Blessings instantaneamente no seu personagem sem precisar viajar pelo mapa!', 'Pacote Full Blessings', 3, 1),
		array(250, 2173, 1, 'item', 'Amuleto fisico que protege sua backpack e equipamentos em caso de morte.', 'Amulet of Loss', 3, 0),
		array(900, 2365, 1, 'item', 'Mochila rarissima de 24 espacos e peso leve. Carregue muito mais loot e suprimentos!', 'Backpack of Holding', 3, 1),
		array(550, 15645, 1, 'item', 'Mochila rara de 22 espacos com visual Deepling exclusivo.', 'Deepling Backpack', 3, 1),
		array(450, 5801, 1, 'item', 'Mochila rara de 22 espacos para organizacao e hunts longas.', 'Jewelled Backpack', 3, 0),
		array(450, 18394, 1, 'item', 'Mochila cristalina de 20 espacos de Gnomebase.', 'Crystal Backpack', 3, 0),
		array(450, 16007, 1, 'item', 'Mochila comemorativa rara de 20 espacos.', 'Anniversary Backpack', 3, 0),
		array(400, 10518, 1, 'item', 'Mochila estilosa de 20 espacos para aventureiros de elite.', 'Demon Backpack', 3, 0),
		array(450, 18408, 1, 'item', 'Anel prismatico com protecao fisica e energia para sobreviver a combos pesados.', 'Prismatic Ring', 3, 0),
		array(400, 18407, 1, 'item', 'Colar prismatico com protecao fisica e energia para bosses e guerras.', 'Prismatic Necklace', 3, 0),
		array(350, 2197, 5, 'item', 'Kit com 5 Stone Skin Amulets completos (80% de protecao fisica e death) para PvP e bosses.', 'Kit 5x Stone Skin Amulet', 3, 0),
		array(300, 2164, 5, 'item', 'Kit com 5 Might Rings completos (20% de protecao contra todos os danos).', 'Kit 5x Might Ring', 3, 0),
		array(250, 2169, 5, 'item', 'Kit com 5 Time Rings (+30 de velocidade) para fugas, quests e hunts rapidas.', 'Kit 5x Time Ring', 3, 1),
		array(250, 2167, 5, 'item', 'Kit com 5 Energy Rings (Mana Shield instantaneo) para Mages e Paladins em bosses.', 'Kit 5x Energy Ring', 3, 1),
		array(250, 2214, 5, 'item', 'Kit com 5 Rings of Healing para regeneracao acelerada de vida e mana.', 'Kit 5x Ring of Healing', 3, 0),
		array(200, 2213, 1, 'item', 'Anel essencial para evitar embriaguez em hunts e bosses.', 'Dwarven Ring', 3, 0),
		array(250, 2268, 200, 'item', 'Pacote de guerra com 200 Sudden Death Runes entregue no seu Depot.', 'Pacote 200x Sudden Death', 3, 0),
		array(250, 2293, 200, 'item', 'Pacote de PvP com 200 Magic Wall Runes para controlar qualquer batalha.', 'Pacote 200x Magic Wall', 3, 0),
		array(250, 2269, 200, 'item', 'Pacote tatico com 200 Wild Growth Runes para Druids em hunts e guerras.', 'Pacote 200x Wild Growth', 3, 1),
		array(300, 2278, 100, 'item', 'Pacote de PvP com 100 Paralyze Runes para Druids.', 'Pacote 100x Paralyze Rune', 3, 1),
		array(220, 2274, 200, 'item', 'Pacote de hunt em area com 200 Avalanche Runes (Ice) para Mages.', 'Pacote 200x Avalanche Rune', 3, 1),
		array(220, 2304, 200, 'item', 'Pacote de hunt em area com 200 Great Fireball Runes (Fire) para Mages.', 'Pacote 200x Great Fireball', 3, 1),
		array(220, 2315, 200, 'item', 'Pacote de hunt em area com 200 Thunderstorm Runes (Energy) para Mages.', 'Pacote 200x Thunderstorm Rune', 3, 0),
		array(250, 8473, 200, 'item', 'Pacote de sobrevivencia com 200 Ultimate Health Potions para Knights.', 'Pacote 200x Ultimate Health Potion', 3, 0),
		array(250, 7590, 200, 'item', 'Pacote de hunt com 200 Great Mana Potions para Mages.', 'Pacote 200x Great Mana Potion', 3, 0),
		array(250, 8472, 200, 'item', 'Pacote de hunt com 200 Great Spirit Potions para Paladins.', 'Pacote 200x Great Spirit Potion', 3, 0),
		array(250, 18304, 500, 'item', 'Pacote com 500 Crystalline Arrows de alto dano para Paladins.', 'Pacote 500x Crystalline Arrow', 3, 1),
		array(250, 18435, 500, 'item', 'Pacote com 500 Prismatic Bolts de alto dano para Paladins.', 'Pacote 500x Prismatic Bolt', 3, 1),
		array(300, 6529, 200, 'item', 'Pacote com 200 Infernal Bolts de dano massivo para Paladins.', 'Pacote 200x Infernal Bolt', 3, 1),
		array(300, 7368, 100, 'item', 'Pacote com 100 Assassin Stars para Paladins usarem com shield.', 'Pacote 100x Assassin Star', 3, 0),
		array(320, 40321, 500, 'item', 'Pacote com 500 Firestorm Arrows AoE em diamante (Lv 125, Fire) para Paladins.', 'Pacote 500x Firestorm Arrow', 3, 1),
		array(320, 40322, 500, 'item', 'Pacote com 500 Froststorm Arrows AoE em diamante (Lv 125, Ice) para Paladins.', 'Pacote 500x Froststorm Arrow', 3, 1),
		array(320, 40324, 500, 'item', 'Pacote com 500 Terrastorm Arrows AoE em diamante (Lv 125, Earth) para Paladins.', 'Pacote 500x Terrastorm Arrow', 3, 1),
		array(320, 40325, 500, 'item', 'Pacote com 500 Thunderstorm Arrows AoE em diamante (Lv 125, Energy) para Paladins.', 'Pacote 500x Thunderstorm Arrow', 3, 1),
		array(380, 40323, 500, 'item', 'Pacote com 500 Shatterstorm Arrows AoE de impacto fisico (Lv 150) para Paladins.', 'Pacote 500x Shatterstorm Arrow', 3, 1),
		array(300, 7440, 20, 'item', 'Kit com 20 Mastermind Potions (+3 Magic Level temporario) para Sorcerers e Druids.', 'Kit 20x Mastermind Potion', 3, 1),
		array(300, 7439, 20, 'item', 'Kit com 20 Berserk Potions (+5 Melee Skill temporario) para Knights.', 'Kit 20x Berserk Potion', 3, 1),

		// === CATEGORIA 4: MONTARIAS (99 montarias com sprite verificado no cliente, +12 a +56 Velocidade) ===
		array(1600, 1, 1, 'mount', 'Montaria exclusiva Widow Queen (+22 velocidade permanente).', 'Widow Queen', 4, 0),
		array(1600, 2, 1, 'mount', 'Montaria exclusiva Racing Bird (+32 velocidade permanente).', 'Racing Bird', 4, 0),
		array(1600, 3, 1, 'mount', 'Montaria exclusiva War Bear (+18 velocidade permanente).', 'War Bear', 4, 0),
		array(1600, 4, 1, 'mount', 'Montaria exclusiva Black Sheep (+12 velocidade permanente).', 'Black Sheep', 4, 0),
		array(1600, 5, 1, 'mount', 'Montaria exclusiva Midnight Panther (+36 velocidade permanente).', 'Midnight Panther', 4, 0),
		array(1600, 6, 1, 'mount', 'Montaria exclusiva Draptor (+36 velocidade permanente).', 'Draptor', 4, 0),
		array(1600, 7, 1, 'mount', 'Montaria exclusiva Titanica (+18 velocidade permanente).', 'Titanica', 4, 0),
		array(1600, 8, 1, 'mount', 'Montaria exclusiva Tin Lizzard (+28 velocidade permanente).', 'Tin Lizzard', 4, 0),
		array(1600, 9, 1, 'mount', 'Montaria exclusiva Blazebringer (+32 velocidade permanente).', 'Blazebringer', 4, 0),
		array(1600, 10, 1, 'mount', 'Montaria exclusiva Rapid Boar (+26 velocidade permanente).', 'Rapid Boar', 4, 0),
		array(1600, 11, 1, 'mount', 'Montaria exclusiva Stampor (+20 velocidade permanente).', 'Stampor', 4, 0),
		array(1600, 12, 1, 'mount', 'Montaria exclusiva Undead Cavebear (+18 velocidade permanente).', 'Undead Cavebear', 4, 0),
		array(1600, 13, 1, 'mount', 'Montaria exclusiva Donkey (+14 velocidade permanente).', 'Donkey', 4, 0),
		array(1600, 14, 1, 'mount', 'Montaria exclusiva Tiger Slug (+16 velocidade permanente).', 'Tiger Slug', 4, 0),
		array(1600, 15, 1, 'mount', 'Montaria exclusiva Uniwheel (+32 velocidade permanente).', 'Uniwheel', 4, 0),
		array(1600, 16, 1, 'mount', 'Montaria exclusiva Crystal Wolf (+30 velocidade permanente).', 'Crystal Wolf', 4, 0),
		array(1600, 17, 1, 'mount', 'Montaria exclusiva War Horse (+26 velocidade permanente).', 'War Horse', 4, 0),
		array(1600, 18, 1, 'mount', 'Montaria exclusiva Kingly Deer (+26 velocidade permanente).', 'Kingly Deer', 4, 0),
		array(1600, 19, 1, 'mount', 'Montaria exclusiva Tamed Panda (+14 velocidade permanente).', 'Tamed Panda', 4, 0),
		array(1600, 20, 1, 'mount', 'Montaria exclusiva Dromedary (+16 velocidade permanente).', 'Dromedary', 4, 0),
		array(1600, 21, 1, 'mount', 'Montaria exclusiva Scorpion King (+22 velocidade permanente).', 'Scorpion King', 4, 0),
		array(1600, 23, 1, 'mount', 'Montaria exclusiva Armoured War Horse (+28 velocidade permanente).', 'Armoured War Horse', 4, 0),
		array(1600, 24, 1, 'mount', 'Montaria exclusiva Shadow Draptor (+38 velocidade permanente).', 'Shadow Draptor', 4, 0),
		array(1600, 26, 1, 'mount', 'Montaria exclusiva Rented Horse (+16 velocidade permanente).', 'Rented Horse', 4, 0),
		array(1600, 27, 1, 'mount', 'Montaria exclusiva Lady Bug (+18 velocidade permanente).', 'Lady Bug', 4, 0),
		array(1600, 28, 1, 'mount', 'Montaria exclusiva Manta Ray (+24 velocidade permanente).', 'Manta Ray', 4, 0),
		array(1600, 29, 1, 'mount', 'Montaria exclusiva Ironblight (+20 velocidade permanente).', 'Ironblight', 4, 0),
		array(1600, 30, 1, 'mount', 'Montaria exclusiva Magma Crawler (+22 velocidade permanente).', 'Magma Crawler', 4, 0),
		array(1600, 31, 1, 'mount', 'Montaria exclusiva Dragonling (+30 velocidade permanente).', 'Dragonling', 4, 0),
		array(1600, 35, 1, 'mount', 'Montaria exclusiva Water Buffalo (+18 velocidade permanente).', 'Water Buffalo', 4, 0),
		array(1600, 37, 1, 'mount', 'Montaria exclusiva Platesaurian (+22 velocidade permanente).', 'Platesaurian', 4, 0),
		array(1600, 38, 1, 'mount', 'Montaria exclusiva Ursagrodon (+22 velocidade permanente).', 'Ursagrodon', 4, 0),
		array(1600, 39, 1, 'mount', 'Montaria exclusiva The Hellgrip (+24 velocidade permanente).', 'The Hellgrip', 4, 0),
		array(1600, 40, 1, 'mount', 'Montaria exclusiva Noble Lion (+28 velocidade permanente).', 'Noble Lion', 4, 0),
		array(1600, 41, 1, 'mount', 'Montaria exclusiva Desert King (+28 velocidade permanente).', 'Desert King', 4, 0),
		array(1600, 42, 1, 'mount', 'Montaria exclusiva Shock Head (+24 velocidade permanente).', 'Shock Head', 4, 0),
		array(1600, 43, 1, 'mount', 'Montaria exclusiva Walker (+20 velocidade permanente).', 'Walker', 4, 0),
		array(1600, 44, 1, 'mount', 'Montaria exclusiva Azudocus (+22 velocidade permanente).', 'Azudocus', 4, 0),
		array(1600, 46, 1, 'mount', 'Montaria exclusiva Death Crawler (+22 velocidade permanente).', 'Death Crawler', 4, 0),
		array(1600, 47, 1, 'mount', 'Montaria exclusiva Flamesteed (+40 velocidade permanente).', 'Flamesteed', 4, 0),
		array(1600, 48, 1, 'mount', 'Montaria exclusiva Jade Lion (+28 velocidade permanente).', 'Jade Lion', 4, 0),
		array(1600, 49, 1, 'mount', 'Montaria exclusiva Jade Pincer (+22 velocidade permanente).', 'Jade Pincer', 4, 0),
		array(2000, 50, 1, 'mount', 'Montaria exclusiva Nethersteed (+42 velocidade permanente).', 'Nethersteed', 4, 0),
		array(2000, 51, 1, 'mount', 'Montaria exclusiva Tempest (+42 velocidade permanente).', 'Tempest', 4, 0),
		array(2000, 52, 1, 'mount', 'Montaria exclusiva Winter King (+40 velocidade permanente).', 'Winter King', 4, 0),
		array(2000, 53, 1, 'mount', 'Montaria exclusiva Doombringer (+28 velocidade permanente).', 'Doombringer', 4, 0),
		array(2000, 54, 1, 'mount', 'Montaria exclusiva Woodland Prince (+26 velocidade permanente).', 'Woodland Prince', 4, 0),
		array(2000, 55, 1, 'mount', 'Montaria exclusiva Hailtorm Fury (+28 velocidade permanente).', 'Hailtorm Fury', 4, 0),
		array(2000, 59, 1, 'mount', 'Montaria exclusiva Golden Dragonfly (+30 velocidade permanente).', 'Golden Dragonfly', 4, 0),
		array(2000, 60, 1, 'mount', 'Montaria exclusiva Steel Bee (+28 velocidade permanente).', 'Steel Bee', 4, 0),
		array(2000, 61, 1, 'mount', 'Montaria exclusiva Copper Fly (+28 velocidade permanente).', 'Copper Fly', 4, 0),
		array(2000, 62, 1, 'mount', 'Montaria exclusiva Tundra Rambler (+20 velocidade permanente).', 'Tundra Rambler', 4, 0),
		array(2000, 63, 1, 'mount', 'Montaria exclusiva Highland Yak (+18 velocidade permanente).', 'Highland Yak', 4, 0),
		array(2000, 64, 1, 'mount', 'Montaria exclusiva Glacier Vagabond (+20 velocidade permanente).', 'Glacier Vagabond', 4, 0),
		array(2000, 65, 1, 'mount', 'Montaria exclusiva Flying Divan (+44 velocidade permanente).', 'Flying Divan', 4, 0),
		array(2000, 66, 1, 'mount', 'Montaria exclusiva Magic Carpet (+44 velocidade permanente).', 'Magic Carpet', 4, 0),
		array(2000, 67, 1, 'mount', 'Montaria exclusiva Floating Kashmir (+44 velocidade permanente).', 'Floating Kashmir', 4, 0),
		array(2000, 68, 1, 'mount', 'Montaria exclusiva Ringtail Waccoon (+20 velocidade permanente).', 'Ringtail Waccoon', 4, 0),
		array(2000, 69, 1, 'mount', 'Montaria exclusiva Night Waccoon (+20 velocidade permanente).', 'Night Waccoon', 4, 0),
		array(2000, 70, 1, 'mount', 'Montaria exclusiva Emerald Waccoon (+20 velocidade permanente).', 'Emerald Waccoon', 4, 0),
		array(2000, 71, 1, 'mount', 'Montaria exclusiva Glooth Glider (+34 velocidade permanente).', 'Glooth Glider', 4, 0),
		array(2000, 72, 1, 'mount', 'Montaria exclusiva Shadow Hart (+26 velocidade permanente).', 'Shadow Hart', 4, 0),
		array(2000, 73, 1, 'mount', 'Montaria exclusiva Black Stag (+26 velocidade permanente).', 'Black Stag', 4, 0),
		array(2000, 74, 1, 'mount', 'Montaria exclusiva Emperor Deer (+28 velocidade permanente).', 'Emperor Deer', 4, 0),
		array(2000, 75, 1, 'mount', 'Montaria exclusiva Flitterkatzen (+28 velocidade permanente).', 'Flitterkatzen', 4, 0),
		array(2000, 76, 1, 'mount', 'Montaria exclusiva Venompaw (+28 velocidade permanente).', 'Venompaw', 4, 0),
		array(2000, 77, 1, 'mount', 'Montaria exclusiva Batcat (+28 velocidade permanente).', 'Batcat', 4, 0),
		array(2000, 79, 1, 'mount', 'Montaria exclusiva Coralripper (+24 velocidade permanente).', 'Coralripper', 4, 0),
		array(2000, 80, 1, 'mount', 'Montaria exclusiva Plumfish (+22 velocidade permanente).', 'Plumfish', 4, 0),
		array(2200, 87, 1, 'mount', 'Montaria exclusiva Rift Runner (+52 velocidade permanente).', 'Rift Runner', 4, 1),
		array(2200, 88, 1, 'mount', 'Montaria exclusiva Nightdweller (+40 velocidade permanente).', 'Nightdweller', 4, 1),
		array(2200, 89, 1, 'mount', 'Montaria exclusiva Frostflare (+40 velocidade permanente).', 'Frostflare', 4, 1),
		array(2200, 90, 1, 'mount', 'Montaria exclusiva Cinderhoof (+40 velocidade permanente).', 'Cinderhoof', 4, 1),
		array(2200, 93, 1, 'mount', 'Montaria exclusiva Leafscuttler (+16 velocidade permanente).', 'Leafscuttler', 4, 1),
		array(2200, 94, 1, 'mount', 'Montaria exclusiva Sparkion (+56 velocidade permanente).', 'Sparkion', 4, 1),
		array(2200, 95, 1, 'mount', 'Montaria exclusiva Swamp Snapper (+14 velocidade permanente).', 'Swamp Snapper', 4, 1),
		array(2200, 96, 1, 'mount', 'Montaria exclusiva Mould Shell (+14 velocidade permanente).', 'Mould Shell', 4, 1),
		array(2200, 100, 1, 'mount', 'Montaria exclusiva Ivory Fang (+30 velocidade permanente).', 'Ivory Fang', 4, 1),
		array(2200, 101, 1, 'mount', 'Montaria exclusiva Shadow Claw (+30 velocidade permanente).', 'Shadow Claw', 4, 1),
		array(2200, 102, 1, 'mount', 'Montaria exclusiva Snow Pelt (+30 velocidade permanente).', 'Snow Pelt', 4, 1),
		array(2200, 103, 1, 'mount', 'Montaria exclusiva Jackalope (+24 velocidade permanente).', 'Jackalope', 4, 1),
		array(2200, 104, 1, 'mount', 'Montaria exclusiva Dreadhare (+24 velocidade permanente).', 'Dreadhare', 4, 1),
		array(2200, 105, 1, 'mount', 'Montaria exclusiva Wolpertinger (+26 velocidade permanente).', 'Wolpertinger', 4, 1),
		array(2200, 106, 1, 'mount', 'Montaria exclusiva Stone Rhino (+20 velocidade permanente).', 'Stone Rhino', 4, 1),
		array(2200, 109, 1, 'mount', 'Montaria exclusiva Shadow Sphinx (+38 velocidade permanente).', 'Shadow Sphinx', 4, 1),
		array(2500, 110, 1, 'mount', 'Montaria exclusiva Jungle Saurian (+26 velocidade permanente).', 'Jungle Saurian', 4, 1),
		array(2500, 111, 1, 'mount', 'Montaria exclusiva Ember Saurian (+26 velocidade permanente).', 'Ember Saurian', 4, 1),
		array(2500, 112, 1, 'mount', 'Montaria exclusiva Lagoon Saurian (+26 velocidade permanente).', 'Lagoon Saurian', 4, 1),
		array(2500, 113, 1, 'mount', 'Montaria exclusiva Blazing Unicorn (+48 velocidade permanente).', 'Blazing Unicorn', 4, 1),
		array(2500, 114, 1, 'mount', 'Montaria exclusiva Artic Unicorn (+48 velocidade permanente).', 'Artic Unicorn', 4, 1),
		array(2500, 117, 1, 'mount', 'Montaria exclusiva Cave Spider (+22 velocidade permanente).', 'Cave Spider', 4, 1),
		array(2500, 118, 1, 'mount', 'Montaria exclusiva Gloom Widow (+22 velocidade permanente).', 'Gloom Widow', 4, 1),
		array(2500, 119, 1, 'mount', 'Montaria exclusiva Mole (+14 velocidade permanente).', 'Mole', 4, 1),
		array(2500, 120, 1, 'mount', 'Montaria exclusiva Marsh Toad (+16 velocidade permanente).', 'Marsh Toad', 4, 1),
		array(2500, 121, 1, 'mount', 'Montaria exclusiva Sanguine Frog (+16 velocidade permanente).', 'Sanguine Frog', 4, 1),
		array(2500, 122, 1, 'mount', 'Montaria exclusiva Toxic Toad (+16 velocidade permanente).', 'Toxic Toad', 4, 1),
		array(2500, 123, 1, 'mount', 'Montaria exclusiva Ebony Tiger (+34 velocidade permanente).', 'Ebony Tiger', 4, 1),
		array(2500, 124, 1, 'mount', 'Montaria exclusiva Feral Tiger (+34 velocidade permanente).', 'Feral Tiger', 4, 1),
		array(2500, 126, 1, 'mount', 'Montaria exclusiva Flying Book (+44 velocidade permanente).', 'Flying Book', 4, 1),

		// === CATEGORIA 5: OUTFITS (60 outfits com sprite verificado no cliente - Full Addons 1 e 2) ===
		// itemid1 = lookType Masculino, count1 = lookType Feminino
		array(1800, 128, 136, 'addon', 'Outfit Citizen completo (Full Addons 1 e 2, Masculino e Feminino).', 'Citizen Full', 5, 0),
		array(1800, 129, 137, 'addon', 'Outfit Hunter completo (Full Addons 1 e 2, Masculino e Feminino).', 'Hunter Full', 5, 0),
		array(1800, 130, 138, 'addon', 'Outfit Mage completo (Full Addons 1 e 2, Masculino e Feminino).', 'Mage Full', 5, 0),
		array(1800, 131, 139, 'addon', 'Outfit Knight completo (Full Addons 1 e 2, Masculino e Feminino).', 'Knight Full', 5, 0),
		array(1800, 133, 141, 'addon', 'Outfit Summoner completo (Full Addons 1 e 2, Masculino e Feminino).', 'Summoner Full', 5, 0),
		array(1800, 134, 142, 'addon', 'Outfit Warrior completo (Full Addons 1 e 2, Masculino e Feminino).', 'Warrior Full', 5, 0),
		array(1800, 143, 147, 'addon', 'Outfit Barbarian completo (Full Addons 1 e 2, Masculino e Feminino).', 'Barbarian Full', 5, 0),
		array(1800, 144, 148, 'addon', 'Outfit Druid completo (Full Addons 1 e 2, Masculino e Feminino).', 'Druid Full', 5, 0),
		array(1800, 145, 149, 'addon', 'Outfit Wizard completo (Full Addons 1 e 2, Masculino e Feminino).', 'Wizard Full', 5, 0),
		array(1800, 146, 150, 'addon', 'Outfit Oriental completo (Full Addons 1 e 2, Masculino e Feminino).', 'Oriental Full', 5, 0),
		array(1800, 151, 155, 'addon', 'Outfit Pirate completo (Full Addons 1 e 2, Masculino e Feminino).', 'Pirate Full', 5, 0),
		array(1800, 152, 156, 'addon', 'Outfit Assassin completo (Full Addons 1 e 2, Masculino e Feminino).', 'Assassin Full', 5, 0),
		array(1800, 153, 157, 'addon', 'Outfit Beggar completo (Full Addons 1 e 2, Masculino e Feminino).', 'Beggar Full', 5, 0),
		array(1800, 251, 252, 'addon', 'Outfit Norseman completo (Full Addons 1 e 2, Masculino e Feminino).', 'Norseman Full', 5, 0),
		array(1800, 268, 269, 'addon', 'Outfit Nightmare completo (Full Addons 1 e 2, Masculino e Feminino).', 'Nightmare Full', 5, 0),
		array(1800, 273, 270, 'addon', 'Outfit Jester completo (Full Addons 1 e 2, Masculino e Feminino).', 'Jester Full', 5, 0),
		array(1800, 278, 279, 'addon', 'Outfit Brotherhood completo (Full Addons 1 e 2, Masculino e Feminino).', 'Brotherhood Full', 5, 0),
		array(1800, 325, 324, 'addon', 'Outfit Yalaharian completo (Full Addons 1 e 2, Masculino e Feminino).', 'Yalaharian Full', 5, 0),
		array(1800, 328, 329, 'addon', 'Outfit Newly Wed completo (Full Addons 1 e 2, Masculino e Feminino).', 'Newly Wed Full', 5, 0),
		array(1800, 335, 336, 'addon', 'Outfit Warmaster completo (Full Addons 1 e 2, Masculino e Feminino).', 'Warmaster Full', 5, 0),
		array(1800, 367, 366, 'addon', 'Outfit Wayfarer completo (Full Addons 1 e 2, Masculino e Feminino).', 'Wayfarer Full', 5, 0),
		array(1800, 430, 431, 'addon', 'Outfit Afflicted completo (Full Addons 1 e 2, Masculino e Feminino).', 'Afflicted Full', 5, 0),
		array(1800, 432, 433, 'addon', 'Outfit Elementalist completo (Full Addons 1 e 2, Masculino e Feminino).', 'Elementalist Full', 5, 0),
		array(1800, 463, 464, 'addon', 'Outfit Deepling completo (Full Addons 1 e 2, Masculino e Feminino).', 'Deepling Full', 5, 0),
		array(1800, 512, 513, 'addon', 'Outfit Crystal Warlord completo (Full Addons 1 e 2, Masculino e Feminino).', 'Crystal Warlord Full', 5, 0),
		array(1800, 541, 542, 'addon', 'Outfit Demon Outfit completo (Full Addons 1 e 2, Masculino e Feminino).', 'Demon Outfit', 5, 0),
		array(1800, 574, 575, 'addon', 'Outfit Cave Explorer completo (Full Addons 1 e 2, Masculino e Feminino).', 'Cave Explorer Full', 5, 0),
		array(1800, 610, 618, 'addon', 'Outfit Glooth Engineer completo (Full Addons 1 e 2, Masculino e Feminino).', 'Glooth Engineer Full', 5, 0),
		array(2200, 633, 632, 'addon', 'Outfit Champion completo (Full Addons 1 e 2, Masculino e Feminino).', 'Champion Full', 5, 0),
		array(2200, 667, 666, 'addon', 'Outfit Death Herald completo (Full Addons 1 e 2, Masculino e Feminino).', 'Death Herald Full', 5, 0),
		array(2200, 684, 683, 'addon', 'Outfit Ranger completo (Full Addons 1 e 2, Masculino e Feminino).', 'Ranger Full', 5, 0),
		array(2200, 695, 694, 'addon', 'Outfit Ceremonial Garb completo (Full Addons 1 e 2, Masculino e Feminino).', 'Ceremonial Garb Full', 5, 0),
		array(2200, 725, 724, 'addon', 'Outfit Evoker completo (Full Addons 1 e 2, Masculino e Feminino).', 'Evoker Full', 5, 0),
		array(2200, 733, 732, 'addon', 'Outfit Seaweaver completo (Full Addons 1 e 2, Masculino e Feminino).', 'Seaweaver Full', 5, 0),
		array(2200, 760, 759, 'addon', 'Outfit Royal Pumpkin completo (Full Addons 1 e 2, Masculino e Feminino).', 'Royal Pumpkin Full', 5, 0),
		array(2200, 846, 845, 'addon', 'Outfit Rift Warrior completo (Full Addons 1 e 2, Masculino e Feminino).', 'Rift Warrior Full', 5, 1),
		array(2200, 853, 852, 'addon', 'Outfit Winter Warden completo (Full Addons 1 e 2, Masculino e Feminino).', 'Winter Warden Full', 5, 1),
		array(2200, 873, 874, 'addon', 'Outfit Rookgaard Apprentice completo (Full Addons 1 e 2, Masculino e Feminino).', 'Rookgaard Apprentice Full', 5, 1),
		array(2200, 884, 885, 'addon', 'Outfit Arena Champion completo (Full Addons 1 e 2, Masculino e Feminino).', 'Arena Champion Full', 5, 1),
		array(2200, 899, 900, 'addon', 'Outfit Lupine Warden completo (Full Addons 1 e 2, Masculino e Feminino).', 'Lupine Warden Full', 5, 1),
		array(2200, 908, 909, 'addon', 'Outfit Grove Keeper completo (Full Addons 1 e 2, Masculino e Feminino).', 'Grove Keeper Full', 5, 1),
		array(2200, 931, 929, 'addon', 'Outfit Festive Outfit completo (Full Addons 1 e 2, Masculino e Feminino).', 'Festive Outfit', 5, 1),
		array(2500, 955, 956, 'addon', 'Outfit Pharaoh completo (Full Addons 1 e 2, Masculino e Feminino).', 'Pharaoh Full', 5, 1),
		array(2500, 957, 958, 'addon', 'Outfit Trophy Hunter completo (Full Addons 1 e 2, Masculino e Feminino).', 'Trophy Hunter Full', 5, 1),
		array(2500, 962, 963, 'addon', 'Outfit Retro Warrior completo (Full Addons 1 e 2, Masculino e Feminino).', 'Retro Warrior Full', 5, 1),
		array(2500, 964, 965, 'addon', 'Outfit Retro Summoner completo (Full Addons 1 e 2, Masculino e Feminino).', 'Retro Summoner Full', 5, 1),
		array(2500, 966, 967, 'addon', 'Outfit Retro Nobleman completo (Full Addons 1 e 2, Masculino e Feminino).', 'Retro Nobleman Full', 5, 1),
		array(2500, 968, 969, 'addon', 'Outfit Retro Wizard completo (Full Addons 1 e 2, Masculino e Feminino).', 'Retro Wizard Full', 5, 1),
		array(2500, 970, 971, 'addon', 'Outfit Retro Knight completo (Full Addons 1 e 2, Masculino e Feminino).', 'Retro Knight Full', 5, 1),
		array(2500, 972, 973, 'addon', 'Outfit Retro Hunter completo (Full Addons 1 e 2, Masculino e Feminino).', 'Retro Hunter Full', 5, 1),
		array(2500, 974, 975, 'addon', 'Outfit Retro Citizen completo (Full Addons 1 e 2, Masculino e Feminino).', 'Retro Citizen Full', 5, 1),
		array(2500, 1021, 1020, 'addon', 'Outfit Herbalist completo (Full Addons 1 e 2, Masculino e Feminino).', 'Herbalist Full', 5, 1),
		array(2500, 1023, 1024, 'addon', 'Outfit Sun Priest completo (Full Addons 1 e 2, Masculino e Feminino).', 'Sun Priest Full', 5, 1),
		array(2500, 1042, 1043, 'addon', 'Outfit Makeshift Warrior completo (Full Addons 1 e 2, Masculino e Feminino).', 'Makeshift Warrior Full', 5, 1),
		array(2500, 1051, 1050, 'addon', 'Outfit Siege Master completo (Full Addons 1 e 2, Masculino e Feminino).', 'Siege Master Full', 5, 1),
		array(2500, 1069, 1070, 'addon', 'Outfit Battle Mage completo (Full Addons 1 e 2, Masculino e Feminino).', 'Battle Mage Full', 5, 1),
		array(2500, 1102, 1103, 'addon', 'Outfit Sinister Archer completo (Full Addons 1 e 2, Masculino e Feminino).', 'Sinister Archer Full', 5, 1),

		// === CATEGORIA 6: ITENS DE QUEST (Chaves, acessos e requisitos de quests) ===
		array(2500, 10305, 1, 'item', 'Recompensa rara da task de 6666 Demons. Necessario para iniciar e entrar na Demon Oak Quest.', 'Holy Icon', 6, 1),
		array(1200, 2361, 1, 'item', 'Recompensa da Pits of Inferno. Necessario para invocar a boss Yakchal na Ice Islands Quest.', 'Frozen Starlight', 6, 1),
		array(900, 5461, 1, 'item', 'Elmo indispensavel para acessar Calassa, Seacrest Grounds e a Sunken Quarter (Yalahar Quest).', 'Helmet of the Deep', 6, 1),
		array(700, 4847, 1, 'item', 'Item chave obtido em quest e exigido para avancar na Explorer Society Quest.', 'Spectral Dress', 6, 1),
		array(600, 4845, 1, 'item', 'Broche necessario para iniciar o acesso a Isle of the Kings e quests ligadas a Banshee.', 'Family Brooch', 6, 0),
		array(600, 4874, 1, 'item', 'Picareta especial exigida para completar missoes da Explorer Society Quest.', 'Dwarven Pickaxe', 6, 0),
		array(700, 2321, 1, 'item', 'Recompensa da Behemoth Quest usada como item chave em entregas e acessos.', 'Giant Smithhammer', 6, 0),
		array(650, 7731, 1, 'item', 'Corda rara de recompensa de quest, utilizada em acessos e travessias especiais.', 'Elvenhair Rope', 6, 0),
		array(400, 2798, 1, 'item', 'Erva rara exigida em quests de troca e rituais (Dreamers Challenge / Witches Cap).', 'Blood Herb', 6, 0),
		array(350, 2159, 5, 'item', 'Kit com 5 Scarab Coins necessarias para entrar nas Tumbas de Ankrahmun e na HOTA Quest.', 'Kit 5x Scarab Coin', 6, 0),
		array(450, 2194, 1, 'item', 'Amuleto raro usado em acessos de quests antigas e trocas de itens.', 'Mysterious Fetish', 6, 0),
		array(800, 5942, 1, 'item', 'Estaca abencoada obtida por quest, necessaria para coletar Vampire/Demon Dust em Addon Quests.', 'Blessed Wooden Stake', 6, 1),
		array(800, 5908, 1, 'item', 'Faca especial obtida por quest, necessaria para coletar couros e itens de Addon Quests.', 'Obsidian Knife', 6, 1),
		array(1200, 5804, 1, 'item', 'Trofeu raro do The Horned Fox, exigido para iniciar/completar o Assassin Addon.', 'Nose Ring', 6, 1),
		array(1300, 5809, 1, 'item', 'Pedra rara do Necropharus, exigida para completar o Mage / Summoner Addon.', 'Soul Stone', 6, 1),
		array(1200, 5015, 1, 'item', 'Raiz rara da Tiquandas Revenge, exigida para completar o Shaman Addon.', 'Mandrake', 6, 1),
		array(1500, 5919, 1, 'item', 'Garra rara do Demodras, exigida para completar o Warrior Addon.', 'Dragon Claw', 6, 1),
		array(800, 5884, 1, 'item', 'Recipiente especial obtido por troca para forjar itens de Addon Quests.', 'Spirit Container', 6, 0),
		array(800, 5885, 1, 'item', 'Pocao especial do Djinn/Cyclops exigida em Addon Quests de alto nivel.', 'Flask of Warriors Sweat', 6, 0),
		array(800, 5887, 1, 'item', 'Aco real forjado pelo Sweaty Cyclops para completar Addon Quests.', 'Piece of Royal Steel', 6, 0),
		array(800, 5888, 1, 'item', 'Aco infernal forjado pelo Sweaty Cyclops para completar Addon Quests.', 'Piece of Hell Steel', 6, 0),
		array(800, 5889, 1, 'item', 'Aco draconiano forjado pelo Sweaty Cyclops para completar Addon Quests.', 'Piece of Draconian Steel', 6, 0),
		array(700, 5891, 1, 'item', 'Item magico obtido por troca com Djinn para completar Addon Quests.', 'Enchanted Chicken Wing', 6, 0),
		array(1100, 10512, 1, 'item', 'Multiferramenta final da Secret Service Quest (substitui rope, shovel, pick, machete e scythe).', 'Sneaky Stabber of Eliteness', 6, 1),
		array(1100, 10513, 1, 'item', 'Multiferramenta final da Secret Service Quest (substitui rope, shovel, pick, machete e scythe).', 'Squeezing Gear of Girlpower', 6, 1),
		array(1100, 10516, 1, 'item', 'Multiferramenta final da Secret Service Quest (substitui rope, shovel, pick, machete e scythe).', 'Whacking Driller of Fate', 6, 1),
		array(750, 18422, 10, 'item', 'Pacote com 10 Minor Crystalline Tokens das Warzones para trocar por itens e acessos.', 'Kit 10x Minor Crystalline Token', 6, 0),
		array(1200, 18423, 5, 'item', 'Pacote com 5 Major Crystalline Tokens das Warzones para liberar itens e acessos Gnomicos.', 'Kit 5x Major Crystalline Token', 6, 1),
		array(1100, 8266, 1, 'item', 'Amuleto raro da Koshei the Deathless Quest, necessario para concluir a missao da Blue Legs.', 'Kosheis Ancient Amulet', 6, 1),
		array(900, 2354, 1, 'item', 'Ankh ornamentado raro obtido em quests antigas e exigido em rituais e acessos.', 'Ornamented Ankh', 6, 0),
		array(700, 2346, 1, 'item', 'Reliquia da Helmet of the Ancients Quest usada nas etapas finais do farao.', 'Tear of Daraman', 6, 0),
		array(600, 2139, 1, 'item', 'Tiara antiga exigida em entregas e acessos da Helmet of the Ancients Quest.', 'Ancient Tiara', 6, 0),
		array(600, 2140, 1, 'item', 'Escaravelho sagrado da Helmet of the Ancients Quest.', 'Holy Scarab', 6, 0),
		array(600, 2141, 1, 'item', 'Falcao sagrado da Helmet of the Ancients Quest.', 'Holy Falcon', 6, 0),
		array(650, 2351, 1, 'item', 'Adaga rara dos faraos usada como item chave na Helmet of the Ancients Quest.', 'Cobrafang Dagger', 6, 0),
		array(750, 2353, 1, 'item', 'Coracao em chamas obtido nos faraos para forjar o Helmet of the Ancients.', 'Burning Heart', 6, 0),
		array(1200, 6099, 1, 'item', 'Trofeu do boss Brutus Bloodbeard, necessario para completar o Pirate Addon Full.', 'Brutus Bloodbeards Hat', 6, 1),
		array(1200, 6100, 1, 'item', 'Trofeu da boss Lethal Lissy, necessario para completar o Pirate Addon Full.', 'The Lethal Lissys Shirt', 6, 1),
		array(1200, 6101, 1, 'item', 'Trofeu do boss Ron the Ripper, necessario para completar o Pirate Addon Full.', 'Ron the Rippers Sabre', 6, 1),
		array(1200, 6102, 1, 'item', 'Trofeu do boss Deadeye Devious, necessario para completar o Pirate Addon Full.', 'Deadeye Devious Eye Patch', 6, 1),
		array(550, 4856, 1, 'item', 'Picareta de gelo exigida em missoes da Explorer Society / Ice Islands Quest.', 'Ice Pick', 6, 0),
		array(600, 4851, 1, 'item', 'Pedra espectral obtida em quest e usada para avancar na Explorer Society.', 'Spectral Stone', 6, 0),
		array(550, 4850, 1, 'item', 'Ovo raro de Hydra exigido em missoes e entregas de quests.', 'Hydra Egg', 6, 0),
		array(800, 5875, 1, 'item', 'Luvas raras obtidas por quest/boss, necessarias para o Hunter Addon.', 'Sniper Gloves', 6, 0),
		array(750, 5938, 1, 'item', 'Cantil especial de Ceiron necessario para completar o Druid Addon.', 'Ceirons Waterskin', 6, 0),
		array(700, 5892, 1, 'item', 'Bloco bruto de ferro forjado usado pelo Sweaty Cyclops em Addon Quests.', 'Huge Chunk of Crude Iron', 6, 0),
		array(700, 5904, 1, 'item', 'Enxofre magico forjado pelo Sweaty Cyclops para Addon Quests.', 'Magic Sulphur', 6, 0),
		array(600, 5905, 10, 'item', 'Kit com 10 Vampire Dusts necessarios para diversas Addon Quests.', 'Kit 10x Vampire Dust', 6, 0),
		array(750, 5906, 10, 'item', 'Kit com 10 Demon Dusts necessarios para Addon Quests de alto nivel.', 'Kit 10x Demon Dust', 6, 0),
		array(900, 6500, 20, 'item', 'Kit com 20 Demonic Essences exigidas para Nightmare/Brotherhood e quests demoniacas.', 'Kit 20x Demonic Essence', 6, 1),
		array(650, 5944, 10, 'item', 'Kit com 10 Soul Orbs usados para forjar Infernal Bolts e entregas.', 'Kit 10x Soul Orb', 6, 0),
		array(500, 22598, 1, 'item', 'Sonho nao realizado de Roshamuul. Ao usar, entrega 1 item aleatorio (Prison Keys, Cluster of Solace, Dream Warden Claw e outros itens).', 'Unrealized Dream', 6, 1),

		// === CATEGORIA 7: TREINAMENTO (Armas, Escudos e Varas Duraveis e Epicas exclusivas do Site) ===
		array(350, 32384, 1, 'item', 'Arma de treinamento Duravel para Sword Fighting (21.600 cargas, ~6h ativas, velocidade 2.2x). Uso exclusivo em Training Monks.', 'Durable Exercise Sword', 7, 1),
		array(350, 32385, 1, 'item', 'Arma de treinamento Duravel para Axe Fighting (21.600 cargas, ~6h ativas, velocidade 2.2x). Uso exclusivo em Training Monks.', 'Durable Exercise Axe', 7, 1),
		array(350, 32386, 1, 'item', 'Arma de treinamento Duravel para Club Fighting (21.600 cargas, ~6h ativas, velocidade 2.2x). Uso exclusivo em Training Monks.', 'Durable Exercise Club', 7, 1),
		array(350, 32387, 1, 'item', 'Arma de treinamento Duravel para Distance Fighting (21.600 cargas, ~6h ativas, velocidade 2.2x). Uso exclusivo em Training Monks.', 'Durable Exercise Bow', 7, 1),
		array(350, 32388, 1, 'item', 'Arma de treinamento Duravel para Magic Level (21.600 cargas, ~6h ativas, +85 mana/hit ~2.4x c/ regen, 0 mana gasta). Uso exclusivo em Training Monks.', 'Durable Exercise Wand', 7, 1),
		array(350, 36065, 1, 'item', 'Arma de treinamento Duravel para Fist Fighting (21.600 cargas, ~6h ativas, velocidade 2.2x). Uso exclusivo em Training Monks.', 'Durable Exercise Knuckles', 7, 1),
		array(350, 36073, 1, 'item', 'Escudo de treinamento Duravel para Shielding (21.600 cargas, ~6h ativas, velocidade 2.2x). Uso exclusivo em Training Monks.', 'Durable Exercise Shield', 7, 1),
		array(350, 36076, 1, 'item', 'Vara de treinamento Duravel para Fishing (21.600 cargas, ~6h ativas, velocidade 2.2x). Uso exclusivo em Training Monks.', 'Durable Exercise Fishing Rod', 7, 1),
		array(750, 36066, 1, 'item', 'Arma de treinamento Epica para Sword Fighting (57.600 cargas, ~16h ativas, velocidade 2.8x). Uso exclusivo em Training Monks.', 'Epic Exercise Sword', 7, 1),
		array(750, 36067, 1, 'item', 'Arma de treinamento Epica para Axe Fighting (57.600 cargas, ~16h ativas, velocidade 2.8x). Uso exclusivo em Training Monks.', 'Epic Exercise Axe', 7, 1),
		array(750, 36068, 1, 'item', 'Arma de treinamento Epica para Club Fighting (57.600 cargas, ~16h ativas, velocidade 2.8x). Uso exclusivo em Training Monks.', 'Epic Exercise Club', 7, 1),
		array(750, 36069, 1, 'item', 'Arma de treinamento Epica para Distance Fighting (57.600 cargas, ~16h ativas, velocidade 2.8x). Uso exclusivo em Training Monks.', 'Epic Exercise Bow', 7, 1),
		array(750, 36070, 1, 'item', 'Arma de treinamento Epica para Magic Level (57.600 cargas, ~16h ativas, +130 mana/hit ~3.1x c/ regen, 0 mana gasta). Uso exclusivo em Training Monks.', 'Epic Exercise Wand', 7, 1),
		array(750, 36071, 1, 'item', 'Arma de treinamento Epica para Fist Fighting (57.600 cargas, ~16h ativas, velocidade 2.8x). Uso exclusivo em Training Monks.', 'Epic Exercise Knuckles', 7, 1),
		array(750, 36074, 1, 'item', 'Escudo de treinamento Epico para Shielding (57.600 cargas, ~16h ativas, velocidade 2.8x). Uso exclusivo em Training Monks.', 'Epic Exercise Shield', 7, 1),
		array(750, 36077, 1, 'item', 'Vara de treinamento Epica para Fishing (57.600 cargas, ~16h ativas, velocidade 2.8x). Uso exclusivo em Training Monks.', 'Epic Exercise Fishing Rod', 7, 1),
	);
}

function ensureShopCatalogSeeded($SQL) {
	if (!$SQL) {
		return;
	}

	$version = getDefaultShopCatalogVersion();
	$offers = getDefaultShopCatalogOffers();
	$expectedCount = count($offers);

	try {
		$SQL->query(
			'CREATE TABLE IF NOT EXISTS `z_shop_catalog_version` (
				`version` varchar(64) NOT NULL,
				`applied_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
				PRIMARY KEY (`version`)
			) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4'
		);

		$check = $SQL->query('SELECT `version` FROM `z_shop_catalog_version` WHERE `version` = ' . $SQL->quote($version) . ' LIMIT 1');
		$hasVersion = ($check && $check->fetch());

		if ($hasVersion) {
			return;
		}

		$countStmt = $SQL->query('SELECT COUNT(*) AS total FROM `z_shop_offer`');
		$countRow = $countStmt ? $countStmt->fetch() : false;
		$existingCount = $countRow ? (int) $countRow['total'] : 0;

		if ($existingCount > 0) {
			$updatedOk = true;
			foreach ($offers as $offer) {
				if ($offer[3] === 'mount') {
					$res = $SQL->query(
						'UPDATE `z_shop_offer` SET `offer_description` = ' . $SQL->quote($offer[4])
						. ' WHERE `offer_type` = \'mount\' AND `itemid1` = ' . (int) $offer[1]
					);
					if ($res === false) {
						$updatedOk = false;
						break;
					}
				} elseif ((int) $offer[6] === 7 || (int) $offer[1] >= 36136 || (int) $offer[1] === 22598) {
					$existsStmt = $SQL->query(
						'SELECT `id` FROM `z_shop_offer` WHERE `offer_type` = ' . $SQL->quote($offer[3])
						. ' AND `itemid1` = ' . (int) $offer[1] . ' LIMIT 1'
					);
					$existsRow = $existsStmt ? $existsStmt->fetch() : false;
					if ($existsRow) {
						$res = $SQL->query(
							'UPDATE `z_shop_offer` SET '
							. '`points` = ' . (int) $offer[0] . ', '
							. '`count1` = ' . (int) $offer[2] . ', '
							. '`offer_description` = ' . $SQL->quote($offer[4]) . ', '
							. '`offer_name` = ' . $SQL->quote($offer[5]) . ', '
							. '`offer_category` = ' . (int) $offer[6] . ', '
							. '`offer_new` = ' . (int) $offer[7]
							. ' WHERE `id` = ' . (int) $existsRow['id']
						);
						if ($res === false) {
							$updatedOk = false;
							break;
						}
					} else {
						$res = $SQL->query(
							'INSERT INTO `z_shop_offer` (`points`, `itemid1`, `count1`, `itemid2`, `count2`, `offer_type`, `offer_description`, `offer_name`, `offer_category`, `offer_new`, `pid`) VALUES ('
							. (int) $offer[0] . ', '
							. (int) $offer[1] . ', '
							. (int) $offer[2] . ', '
							. '0, 0, '
							. $SQL->quote($offer[3]) . ', '
							. $SQL->quote($offer[4]) . ', '
							. $SQL->quote($offer[5]) . ', '
							. (int) $offer[6] . ', '
							. (int) $offer[7] . ', 0)'
						);
						if ($res === false) {
							$updatedOk = false;
							break;
						}
					}
				}
			}
			if ($updatedOk) {
				$SQL->query('INSERT IGNORE INTO `z_shop_catalog_version` (`version`) VALUES (' . $SQL->quote($version) . ')');
			}
			return;
		}

		$SQL->query('DELETE FROM `z_shop_offer`');
		$SQL->query('ALTER TABLE `z_shop_offer` AUTO_INCREMENT = 1');

		$values = array();
		foreach ($offers as $offer) {
			$values[] = '('
				. (int) $offer[0] . ', '
				. (int) $offer[1] . ', '
				. (int) $offer[2] . ', '
				. '0, 0, '
				. $SQL->quote($offer[3]) . ', '
				. $SQL->quote($offer[4]) . ', '
				. $SQL->quote($offer[5]) . ', '
				. (int) $offer[6] . ', '
				. (int) $offer[7] . ', 0)';
		}

		$insertedOk = true;
		foreach (array_chunk($values, 50) as $chunk) {
			$res = $SQL->query(
				'INSERT INTO `z_shop_offer` (`points`, `itemid1`, `count1`, `itemid2`, `count2`, `offer_type`, `offer_description`, `offer_name`, `offer_category`, `offer_new`, `pid`) VALUES '
				. implode(', ', $chunk)
			);
			if ($res === false) {
				$insertedOk = false;
				break;
			}
		}

		if ($insertedOk) {
			$SQL->query('INSERT IGNORE INTO `z_shop_catalog_version` (`version`) VALUES (' . $SQL->quote($version) . ')');
		}
	} catch (Exception $e) {
		// Nao interrompe a pagina caso haja problema pontual de permissao no banco
	}
}
