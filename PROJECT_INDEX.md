## Regras do projeto (`AGENTS.md`) — Leitura Obrigatória

# PROJECT_INDEX — OTServer (OTX 3.7 / Tibia 11.71)

> **USO OBRIGATÓRIO (ECONOMIA DE TOKENS):**
> 1. **Leia este índice antes** de rodar `grep`, `find` ou varreduras genéricas; abra direto os caminhos mapeados.
> 2. **Auto-atualização contínua:** Ao criar, mover, renomear, remover arquivo relevante ou alterar módulo/sistema, atualize este arquivo ao fim da tarefa mantendo o formato telegráfico (sem changelog/prosa).
> 3. **Encoding PT-BR (`server/data/` & `client/otclientv8/`):** Todo `.lua`/`.xml` em `server/data/` e todo `.lua`/`.otui`/`.otmod` em `client/otclientv8/` com acentos **DEVE** ser salvo em **ISO-8859-1 (Latin-1)** (a fonte do client é `cp1252`, nunca salve em UTF-8 nem perca acentos!). payloads JSON recebidos no client via `json.decode` devem passar por `utf8ToLatin1`. Site (`web_site/`) segue em UTF-8. Ver `docs/ENCODING_PORTUGUES.md`.
> 4. **Novidades no Site (`Julgamento IA`):** Ao fim de alterações de gameplay/sistema/balanceamento, julgue com rigor se o impacto é significativo para players (proibido postar ajustes menores/internos); se for significativo, registre entrada datada + imagens em `web_site/config/updates_changelog.php` (ver critérios em `AGENTS.md`).

## 1. Estrutura Top-Level
- `server/` -> Runtime OTServer (`config.lua`, binários Win `forgottenserver.exe`, `server/data/`).
- `sources/` -> Engine C++ OTX 3.7 (`src/`, `vc14/`, `cmake/`, `CMakeLists.txt`) + schemas SQL base.
- `web_site/` -> Site AAC em PHP + Painel Admin + endpoints/webhooks de pagamento e updater.
- `client/otclientv8/` -> Desktop Client OTClientV8 (`.exe`, `VERSION`, `init.lua`, módulos Lua/OTUI, auto-updater).
- `client/otclient-web/` -> WebClient WASM (`index.html`, `config.js`, `otclient.{js,wasm,data}`, `icons/`).
- `client/source/` -> Assets base Tibia 11 (`Tibia.dat`, `Tibia.spr`, `Tibia.pic`, `Tibia.exe`).
- `docker/` -> Dockerfiles, overlays Compose (`compose/`), configs/entrypoints por serviço e Guardian WAF/L4.
- `scripts/` -> Automação `.env`, wrapper Compose, deploy VPS, extração sprites/preços e gerador sazonal.
- `docs/` -> Guias arquiteturais (`SEASONAL_EVENTS.md`, `ENCODING_PORTUGUES.md`, `MERCADOPAGO_SETUP.md`, `SECURITY.md`, etc.).
- `data/mysql_1171/` -> Dados persistentes MySQL 8.0 (bind mount local, ignorado no Git).
- `.github/` -> CI PR checks (`.github/workflows/pr-checks.yml`: Gitleaks/.env/segredos, `detect-changes`, Servidor Lua 5.1/XML/ISO-8859-1/PT-BR/refs, Client LuaJIT/ISO-8859-1/`utf8ToLatin1`/`VERSION`, Web PHP 7.4/8.2/JS, Python/Shell/YAML/JSON/Compose matrix, Engine C++ CMake).

## 2. Servidor & Sistemas Customizados (`server/`)
- **Core & Bootstrap:** `server/config.lua` | `server/data/global.lua` | `server/data/lib/libs.lua`
- **Vocations & Spells:**
  - `server/data/XML/vocations.xml` -> Vocs `0..10` base/Rook + `11..19` Super Promoções (`Inferno/Void/Tempest Sorcerer`, `Terra/Frost Druid`, `Holy/Iron Paladin`, `Blood/Templar Knight`).
  - `server/data/spells/spells.xml` -> Registro geral (inclui 60 spells endgame 400+ `[198..250, 85, 96..101]` + 44 substitutas/conjures temáticas exclusivas `[34..74, 102..137, 180..190, 251..255]`, mais magias clássicas Lv 38–300 purgadas por tema).
  - `server/data/spells/scripts/super_promotions/` -> 104 scripts das 9 Super Classes (`blood_*`, `frost_*`, `holy_*`, `inferno_*`, `iron_*`, `templar_*`, `terra_*`, `void_*`, `tempest_*` + `*_sub_*`).
  - `server/data/lib/core/combat.lua` (`ClassicDebuffs`) -> Debuffs clássicos (`Expose Weakness`, `Sap Strength`).
  - `server/data/spells/scripts/custom/` -> Spells custom (`apocalypse`, `combustion`, `drunk`, `magic prison`, `polymorph`).
  - `server/data/spells/scripts/{attack,healing,support,party,summon,house,monster}/` -> Spells padrão agrupadas.
- **Super Promoções & Poderes Ocultos (Tier 1 & Tier 2):**
  - `server/data/lib/super_promotions.lua` -> Core Tier 1 & Poderes Ocultos (2 Tiers: `360` peças `< Lv 300` Tier 1 automático na ascensão + `74` peças `Lv 300+` Tier 2 bloqueado até Lv 800+ & Quest; `434` itens base / `753` ressonâncias), passivas, opcodes `54` e `55`.
  - `server/data/lib/super_promotions_tier2.lua` -> Quest de Despertar Tier 2 (`Lv 800+`, `storages 650040..650050`, Santuário Primordial solo em `28100,29600,7`, 30 abates 300+ e bosses `Eco Primordial de Pyre/Sylvan/Valkor/Ferron` + `Primordial Resonance` em `monster/customs/primordial_*.xml`).
  - `server/data/npc/Archon Aurelius.xml` + `server/data/npc/scripts/Archon Aurelius.lua` -> NPC da jornada Tier 1 e Despertar Primordial (`{primordial}`/`{despertar}`); Torre da Ascensão em Thais (`realmap.otbm` `32340..32347, 32263..32270, z=7..0`, dimensões preservadas, PZ integral) habitada por `npc/{Guardiao de Marmore,Cronista Lyra,Centelha Astral}.{xml,lua}` (spawn em `SuperPromotions.onStartup`).
  - `server/data/actions/scripts/super_promotion_crystal.lua` -> Cristal da Provação (`65001`), Selo da Ascensão (`65002`), Catalisador Primordial (`65003`) e Núcleo Primordial (`65004`).
  - `server/data/actions/scripts/quests/ascension_outfit_reward.lua` (`aid=55000`, `storages 55001..55009`, outfits `1229..1246`, Lv 400+) + `server/data/globalevents/scripts/ascension_aura.lua` (`AscensionAura` 1500ms, efeitos `204..211, 217`) -> Outfits exclusivas (desbloqueio automático na ascensão/login) e auras animadas únicas das 9 vocações ascendidas (`11..19`).
  - `server/data/creaturescripts/scripts/others/super_promotions.lua` -> Kill, modal, login, logout, death e opcode `54`.
  - `server/data/creaturescripts/scripts/others/hidden_powers_opcode.lua` -> Handler ExtendedOpcode `55` (HUD Poderes Ocultos).
  - `server/data/globalevents/scripts/others/super_promotions.lua` -> `SuperPromoStartup` e `SuperPromoTick` (2s).
  - `server/data/events/scripts/{creature,player}.lua` -> Hooks de combate, drain health, look e sync de afinidades/Super Promoções.
- **Poções:**
  - `server/data/actions/scripts/other/potions.lua` -> Poções padrão + Super Promoções (`36060..36063`), bloqueio em War Anti-Entrosa, hooks `SuperPromotions.onUsePotion` e `HuntAnalyser.recordSupply`.
  - `server/data/actions/scripts/other/strengthening_potions.lua` -> Poções de buff (`7439,7440,7443`).
- **Instâncias, Guerras & Eventos PvP:**
  - Arena instanciada solo (Super Promoções): `server/data/lib/super_promotions.lua`.
  - War Anti-Entrosa (`/war`): `server/data/lib/miscellaneous/warPrivate_lib.lua` | `talkactions/scripts/warPrivate_talkactions.lua` | `creaturescripts/scripts/warPrivate_creaturescript.lua` | `movements/scripts/warPrivate_movements.lua` | checks UE/Runas em `spells/scripts/{attack,super_promotions}/`.
  - City War (`/citywar`): `server/data/lib/citywars.lua` | `talkactions/scripts/{wardarashia,waredron,warlb}.lua` | `creaturescripts/scripts/citywar.lua` | `actions/scripts/Novos/citywar.lua`.
  - Eventos Arena: Battlefield (`lib/battlefield.lua`, `globalevents/scripts/bf_start.lua`, `creaturescripts/scripts/others/battlefield.lua`), CTF (`lib/ctf.lua`, `globalevents/scripts/capture.lua`), LMS (`lib/lms.lua`, `globalevents/scripts/lms.lua`, `creaturescripts/scripts/others/lms.lua`), Zumbi (`lib/ZE_config.lua`, `globalevents/scripts/ZE_globalevents.lua`, `creaturescripts/scripts/ZE_creaturescript.lua`), Castelo/Eforest (`lib/events/{castelo,eforest,SnowBall_Configurations}.lua`).
- **Sistemas Customizados & Sync Admin:**
  - Sync Painel Admin (10s): `server/data/lib/system_toggles.lua` + `globalevents/scripts/others/system_control.lua` (`SystemControlStartup`/`Poll`).
  - Cargos unificados (Jogo <-> Site <-> DB): `server/data/lib/staff_roles.lua`.
  - AutoLoot (`!autoloot`, opcode `52`): `server/data/lib/autoloot.lua` | `creaturescripts/scripts/others/{autoloot,autoloot_opcode}.lua` | `talkactions/scripts/autoloot.lua`.
  - HuntAnalyser (`!hunt`, opcode `53`): `server/data/lib/hunt_analyser.lua` | `lib/hunt_analyser_prices.lua` | `creaturescripts/scripts/others/hunt_analyser.lua` | `talkactions/scripts/hunt_analyser.lua`.
  - Character Mastery (`!points`, opcode `58`): `server/data/lib/sp.lua` | `creaturescripts/scripts/sp.lua` | `talkactions/scripts/sp.lua`.
  - Task System (`!task`, opcode `57`, 34 tasks Lv 8..400+; arena solo por classe com retorno/timeout): `server/data/lib/tasksystem.lua` | `creaturescripts/scripts/others/tasksystem.lua` | `talkactions/scripts/tasksystem.lua`.
  - Progressão Dinâmica (`!contratos`, opcode `59`, Diários + Expedição Semanal): `server/data/lib/progression.lua` | `creaturescripts/scripts/others/progression.lua` | `talkactions/scripts/progression.lua`.
  - Central de Modais (`!daily`, `!lfg`, `!eventshop`, `!tutorial`, `!comandos`, opcode `60`): `server/data/lib/server_modals.lua` | `creaturescripts/scripts/others/server_modals.lua` | libs (`dailyreward`, `partyfinder`, `eventshop`, `rookgaard_tutorial`, `help_commands`).
  - Eventos Sazonais (`!natal`, `!anonovo`): `server/data/lib/seasonal_events.lua` | `lib/seasonal_layouts.lua` | `globalevents/scripts/others/seasonal_atmosphere.lua` | `talkactions/scripts/seasonal_events.lua`.
  - Confirmação Anti-AFK (`!confirmar`, opcode `56`): `server/data/lib/reward_confirm.lua` | `creaturescripts/scripts/others/reward_confirm.lua` | `talkactions/scripts/reward_confirm.lua`.
  - Houses, QoL Players & Ferramentas Staff: `server/data/lib/house_helpers.lua` + `spells/scripts/house/{edit_guest_list,edit_subowner_list,edit_door_list,kick}.lua` + `talkactions/scripts/{buyhouse,sellhouse,leavehouse,house_commands,player_qol,staff_tools,tfs_player_commands,gmisle,broadcastcor,alladdons,allmounts,pz,deathlist,back,cliport,gc,remove_all,add_level,remove_level,set_level,add_coins,remove_coins,add_premium,remove_premium,set_vocation,set_sex,stamina,add_soul,set_cap,add_xpboost,add_outfit,remove_outfit,looktype,add_mount,remove_mount,add_bless,remove_bless,learn_spell,forget_spell,remove_skull,clear_frags,set_global,get_global,world_type,set_light,animationeffect,magiceffect,send_pos,game_state,mass_kick,towns,server_stats,ban_list,reports,check_ip,warn,check_house,bless_info,addml,add_skill,add_quest,attributes}.lua` (`/attr set <atributo> <valor>`, item/criatura/jogador à frente; `/gmisle` teleporta Staff para `(32324,32259,7)`) + `creaturescripts/scripts/others/cliport_opcode.lua` (`/cliport`, opcode `61`).
  - Armas de Treino Consumíveis (Gold NPCs base 1h + Loja Coins cat. 7; matriz por vocação e 8 Super Classes; Auto-Equip recursivo): `server/data/lib/training_weapons.lua` | `weapons/scripts/training_weapons.lua` | `movements/scripts/others/training_shield.lua` | `actions/scripts/tools/training_fishing.lua` | `items.{xml,otb}` (`32124..32129, 32384..32388, 36064..36077`) | `npc/{Lector,Frodo,Rookgaard Trainer}.xml`.
  - Auxiliares `lib/`: `opcode_json.lua` (JSON ISO-8859-1<->UTF-8 + chunking), `exp_rate.lua` (`ExpRate.getDynamicQuestExp`), `worldevents.lua` (+ `globalevents/scripts/others/{happyhour,lottery}.lua`), `trainer_portals.lua` (`50450..50453` + sala isolada Rookgaard `(29500,29500,7)`), `map_teleport_fixes.lua`, `crafting.lua` (+ `actions/scripts/crafting.lua`), `rewardboss.lua`, `boss_levers.lua` (alavancas 1..N players/cooldown/timeout HoD/Ferumbras/FK), `falcon_bastion.lua`.
  - Quests & Bosses Oficiais:
    - Order of the Falcon (`The Secret Library`, `storages 63100..63175`, `aid 57605/63100..63172`): `lib/falcon_bastion.lua` | `actions/scripts/quests/falcon/{edron_ritual,bastion_actions,oberon_lever}.lua` | `movements/scripts/quests/falcon/falcon_movements.lua` | `creaturescripts/scripts/falcon/falcon_events.lua` | `talkactions/scripts/oberon_debate.lua` | `npc/{Crowned Tree.{xml,lua},Oberon's {Bile,Hate,Spite,Ire}.xml}` + `npc/scripts/OberonEcho.lua` | `monster/Falcons/*.xml`.
    - Cobra Bastion & Lion Sanctum (`The Order of the Cobra`/`The Order of the Lion`, `storages 63200..63235`, `aid 59601..59632`): `lib/lote1_quests.lua` | `actions/scripts/quests/lote1/` | `movements/scripts/quests/lote1/` | `creaturescripts/scripts/lote1/` | `npc/{John (Bounac),Bounac Boat,Fugue}.{xml,lua}` | `monster/quests/{cobra_bastion,lion_sanctum}/*.xml` | Sets `Cobra` (`36078..`) & `Lion` (`36566..`).
    - Soul War (`storages 63240..63270`, `aid 59701..59726`, Zarganash/Goshnar/5 Taints): `lib/lote2_soul_war.lua` | `actions/scripts/quests/lote2/soul_war_actions.lua` | `movements/scripts/quests/lote2/soul_war_movements.lua` | `creaturescripts/scripts/lote2/soul_war_events.lua` | `talkactions/scripts/soul_war_taint.lua` (`!checktaint`) | `npc/Flickering Soul.{xml,lua}` | `monster/quests/soul_war/*.xml` | `Bag You Desire` (`37049`) + `Soul Set` (`37031..37048`, Lv 400).
    - Eldritch & Naga (`Too Hot to Handle` WZ7-9/Brainstealer + `Within the Tides` Marapur/Timira, `storages 63280..63292`, `aid 59801..59822`): `lib/lote3_eldritch_naga.lua` | `actions/scripts/quests/lote3/lote3_actions.lua` | `movements/scripts/quests/lote3/lote3_movements.lua` | `creaturescripts/scripts/lote3/lote3_events.lua` | `npc/{Ziyad,Giri,Haani,Sundara,Sessek,Amra,Nipuna,Isika,Asphota}.{xml,lua}` | `monster/quests/eldritch_naga/*.xml` | `Eldritch Casket` (`37481`), `Eldritch` (`37396..37415`), `Naga` (`38312..38324`), `Enchanted Turtle Amulet` (`38349`).
    - Rotten Blood & Primal Ordeal (`Bakragore` 4 Taints + `Gnomprona`/`Magma Bubble`/`Primal Menace`, `storages 63300..63325`, `aid 59901..59917`): `lib/lote4_rotten_primal.lua` | `actions/scripts/quests/lote4/lote4_actions.lua` | `movements/scripts/quests/lote4/lote4_movements.lua` | `creaturescripts/scripts/lote4/lote4_events.lua` | `npc/{Bloodshade Sacrifice,Bloodshade Rotten,Altar,Urks The Mute,Gnomadness,Gnomish Operative (*)}.{xml,lua}` (+ rota Gnomprona em `{Brodrosch,Gurbasch}.lua`) | `monster/quests/rotten_blood_primal/*.xml` | `Bag You Covet` (`39170`), `Sanguine`/`Grand Sanguine` (`39145..39168`, Lv 500–600), `Primal Bag` (`38768`), `Spiritthorn`/`Alicorn`/`Arcanomancer`/`Arboreal` (`38601..38625`, Lv 400).
    - Hunt Vaults & End-Game Access (Asura Mirror `aid 45101/45102` + rachaduras `45107` / escadas `45108` 4 andares z7..z10; The Dream Courts `storages 63330..63335` com `npc/{Myzzi,Vanys}.{xml,lua}`, portal Feyrist `45109/45116`, Summer Court `45103/45104` e 3 Ward Stones `45111` (`21713/21567`) + `Dream Talisman` `24665` + `Dream Warrior Outfit` `1146/1147`; Warzone 5 `45105/45106`; portais Zarganash `45112/45113`, Rotten Blood Vestibule `45114/45115` + Sacrificial Plate `39169` e barcos Marapur): `lib/hunt_vaults.lua` | `actions/scripts/quests/hunt_vaults/{asura_mirror,dream_talisman}.lua` | `movements/scripts/quests/hunt_vaults/hunt_vaults.lua` | `creaturescripts/scripts/quests/dream_courts_kill.lua` | `globalevents/scripts/others/hunt_vaults.lua` | `monster/DreamCourts/{,bosses/}*.xml` + WZ5 (`Lava Lurker Attendant`, `Ravenous Lava Lurker`, `The Hungry Baron From Below`) | spawns em `world/realmap-spawn.xml`.
    - End-Game Bosses (`HoD`, `Ferumbras`, `Forgotten Knowledge`, `Gray Island`): `actions/scripts/Novos/{novo1..5,alavanca*,devourer_core}.lua` | `actions/scripts/FerumbrasAscedantQuest/{FerumbrasAlavancaFinal,FerumbrasReward}.lua` | `actions/scripts/hallsofhope/{BAU1,fk_levers}.lua` | `creaturescripts/scripts/hallsofhope/dragonking.lua` | `creaturescripts/scripts/bosses/gray_island_bosses.lua`.
- **Registros & Conteúdo Base (agrupados):**
  - `server/data/actions/actions.xml` | `creaturescripts/creaturescripts.xml` | `globalevents/globalevents.xml` | `movements/movements.xml` | `talkactions/talkactions.xml` | `events/events.xml` | `modules/modules.xml` (`gamestore`, `imbuement`, `prey system`, `blessings`, `inspection`, `expertpvp`).
  - `server/data/XML/` -> `admin.xml`, `commands.xml`, `gamestore.xml`, `groups.xml`, `mounts.xml`, `outfits.xml`, `quests.xml`, `stages.xml`, `vocations.xml`.
  - `server/data/items/items.{xml,otb}` | `server/data/world/{realmap.otbm,realmap-house.xml,realmap-spawn.xml}` -> arquivos grandes, evitar leitura integral.
  - `server/data/{monster,npc,raids,chatchannels,weapons}/` -> definições massivas agrupadas.

## 3. Engine C++ & Extended Opcodes (`sources/`)
- `sources/CMakeLists.txt` + `sources/cmake/` + `sources/vc14/theforgottenserver.sln` -> Build Linux/Docker (CMake) e Windows (MSVC).
- `sources/src/` -> Engine OTX 3.7 C++. Hooks críticos:
  - Combate, Armas & Anti-Imunidade (`sources/src/{const.h,enums.h,combat.cpp,creature.{h,cpp},player.{h,cpp},game.cpp,monster.{h,cpp},weapons.h,luascript.cpp,tools.cpp}`): conversão de dano contra imunes para Super Classes `11..19`, `ORIGIN_REFLECT` com bloqueio universal de loops infinitos de reflexão/leech, soma elemental em `COMBAT_FORMULA_SKILL`, auras customizadas (`CONST_ME_AURA_* = 204..211, 217`), efeitos (`212..216, 218..226`) e projéteis (`63..67`).
  - Reward Corpse: `sources/src/actions.cpp` valida recompensa individual do participante; `server/data/creaturescripts/scripts/rewardChest/boss.lua` + `sources/src/monsters.cpp` compartilham o timestamp do corpo para admin/reward. Reward Chest físico em `server/data/globalevents/scripts/startup.lua` (33393,31473,14; 32345,32223,7; 32325,31785,7; 32913,32076,7), abre o baú virtual por jogador. `!clearreward` limpa todas as bolsas da Reward Chest.
  - Bot & Modal Safety + House Spells: `sources/src/player.cpp` (`onCreatureMove` preserva modals de script, aborta só offline training) | `sources/src/spells.cpp` (`alana sio` aceita nome composto sem aspas).
  - Version Gate (`clientAppVersion` / `CLIENT_APP_VERSION_MIN`): `sources/src/{configmanager,protocollogin,protocolgame}.cpp`.

## 4. Client Desktop & Web (`client/`)
- **Desktop OTClientV8 (`client/otclientv8/`):**
  - Binários & versão: `otclient_dx.exe`, `otclient_gl.exe`, `VERSION` (`1.3.5`), `init.lua` (`APP_VERSION = 10305`, `Services`, boot + updater), `data/things/1100/Tibia.{dat,spr}` (outfits `1229..1246`, auras `204..211, 217`, FX `212..216, 218..226`, mísseis `63..67`), `data/images/superpromotion/class_{11..19}.png` e `data/images/game/spells/defaultspells.png` (`384x640`, ícones `161..216`).
  - Auto-Updater: `client/otclientv8/modules/updater/{updater.lua,updater.otmod,updater.otui}` <-> `web_site/updater_api.php` <-> `manifest.json` + `data.zip` gerados por `docker/client/patch_client.py`.
  - `!hotbar` / `!resethotbar`: interceptado no console client em `client/otclientv8/modules/game_actionbar/actionbar.lua` (+ `*.otui`); reconexão e refresh de perfil destrói/recria a Hotbar para evitar painéis duplicados.
  - Módulos customizados (Extended Opcodes, padrão visual AutoLoot + bot-safe): `game_autoloot/` (`52`), `game_huntanalyser/` (`53`, integrado ao AutoLoot), `game_superpromotion/` (`54`), `game_hiddenpowers/` (`55`), `game_rewardconfirm/` (`56`), `game_tasksystem/` (`57`), `game_mastery/` (`58`), `game_progression/` (`59`), `game_servermodals/` (`60`), `game_layout_saver/` (persistência por personagem de layout, janelas e bags abertas), `game_worldmap/` (botão `Expandir` no minimapa / TopMenu, mapa fullscreen interativo com ~1.002 marcadores de NPCs, busca em tempo real e Rashid/Yasir), `game_minimap/` (minimapa do canto com ícones automáticos de NPCs por andar, toggles `NPC` e `Expandir`).
  - Bot & Conversor IDs: `game_bot/` (`bot.{lua,otui}`, `executor.lua`, `functions/{closed_bags,otserver_tools,player}.lua`, `panels/{healing,waypoints}.lua`, `default_configs/{vBot_4.8,vBot_4.7,cavebot_1.3}`) + `game_itemselector/` (`itemselector.{lua,otui}`, `items_id_map.tsv` Server<->Client ID).
  - Protocolo/Features/Hotkeys: `modules/game_features/features.lua` (`GameExtendedOpcode`), `modules/gamelib/{protocolgame,protocollogin,const,spells}.lua`, `modules/game_hotkeys/{hotkeys_manager,hotkeys_extra}.lua`.
  - `client/otclientv8/{data,layouts,mods,modules/*}/` -> Assets/UI/módulos padrão OTClientV8 agrupados.
- **WebClient WASM (`client/otclient-web/`):**
  - `client/otclient-web/{index.html,config.js,otclient.js,otclient.wasm,otclient.data}` -> Shell HTML + telemetria JS + runtime Emscripten.
  - `docker/Dockerfile.client` injeta no build os módulos custom (`game_autoloot`, `game_huntanalyser`, `game_superpromotion`, `game_hiddenpowers`, `game_rewardconfirm`, `game_tasksystem`, `game_mastery`, `game_progression`, `game_servermodals`, `game_layout_saver`, `game_worldmap`), `mods/{game_itemselector,game_bot overlays}`, `Tibia.{dat,spr}`, `minimap.otmm`, gera `config.js` e pré-comprime `.gz`.
  - Proxy WS->TCP & HTTP: `docker/client/{ws_proxy.py,nginx.conf,entrypoint.sh}`.

## 5. Website AAC & Painel Admin (`web_site/`)
- **Core & Roteamento:** `web_site/index.php` -> `system/load.{loadCheck,init,database,login,compat,page,layout}.php` -> `pages/<subtopic>.php`.
- **Config & Catálogo:** `web_site/config/{config.php,admin_panel_config.php,shop_catalog.php,updates_changelog.php}` (Docker monta `docker/web/config.php` sobre `config/config.php`).
- **Imagens de Itens:** `web_site/images/items/{24665,34770}.gif` (Dream Talisman: Server IDs `24665`/`34770`).
- **Classes Core (`web_site/classes/`):** `AdminPanel.php` (RBAC, audit, CSRF, migrações dinâmicas), `AdminAccount.php`, `AdminCharacter.php`, `AdminAudit.php`, `SeasonalEvents.php`, `database*.php`, `account.php`, `player.php`, `vocation.php`, `vocations.php`, `website.php`.
- **Páginas Principais & Sistemas (`web_site/pages/`):**
  - Guias/Sistemas: `updates.php` (histórico datado com imagens), `super_promotions.php` (9 Super Classes, tutorial Tier 1 Lv 400+ & tutorial Quest Tier 2 Lv 800+ com artes `web_site/images/super_promotions/{archon_*,tier2_*}.{png,jpg}` e previews animados `web_site/images/superpromotions/`), `hidden_affinities.php` (Codex Tier 1 `<300` & Tier 2 `300+`), `huntanalyser.php`, `autoloot.php`, `mastery.php`, `tasks.php`, `contracts.php`, `dailyreward.php`, `eventshop.php`, `partyfinder.php`, `worldevents.php`, `warantientrosa.php`, `help_commands.php`, `rookgaard.php`, `preysystem.php`, `umbral.php`.
  - AAC & Loja: `latestnews.php`, `accountmanagement.php`, `createaccount.php`, `characters.php`, `highscores.php`, `guilds.php`, `guildwar.php`, `houses.php`, `downloads.php`, `donate.php`, `buypoints.php`, `store*.php`, `shopsystem.php`, `mercadopago.php`.
  - Painel Admin (`web_site/pages/admin_panel.php` + `admin_panel/`): `dashboard.php`, `server_systems.php`, `seasonal_events.php`, `server_commands.php`, `accounts.php`, `character_management.php`, `player_inventory.php`, `item_search.php`, `staff_management.php`, `tutors.php`, `permissions.php`, `news.php`, `audit_logs.php`.
- **Endpoints Standalone & Webhooks (`web_site/`):** `updater_api.php`, `server_status.php`, `login.php`, `mercadopago_webhook.php`, `paypal_report.php`, `retpagseguro.php`, `zaypay_report.php`, `contenidopago_report.php`, `custom_scripts/{mercadopago,paypal,zaypay,contenidopago}/`.
- **Layout:** `web_site/layouts/tibiacom/{layout.php,basic.css,mobile.css,seasonal.css,seasonal.js,initialize.js,shop.css,shop.js,admin_style.css,admin_script.js}` + assets 14.12 (`images/header/background-artwork-1412.jpg`, `images/boss-pedestal-1412.png`).

## 6. Banco de Dados & Migrations
- `sources/schema.sql` -> Schema base OTServ + `super_promo_discoveries`, `account_client_builds`.
- `sources/schema_website.sql` -> Tabelas AAC (`mercadopago_orders`, `z_shop_*`, `z_ots_comunication`, `z_staff_web_visibility`, `z_news_tickers`, `z_forum`, `super_promo_discoveries`).
- `sources/sample_characters.sql` -> Templates iniciais de personagens.
- `server/data/migrations/0.lua` .. `31.lua` -> Migrações incrementais executadas pela engine TFS/OTX (`30.lua` amplia `players.manaspent` para `BIGINT UNSIGNED`).
- `docker/security-config.sql` -> Auditoria/login (`account_audit_log`, `failed_login_attempts`, `admin_sessions`, `security_config`).
- **Tabelas auto-criadas em runtime:** `server_features` & `server_control_requests` (`system_toggles.lua`), `seasonal_events` (`seasonal_events.lua`), `super_promo_discoveries` (`super_promotions.lua`), `player_progression_claims` (`progression.lua`), `z_admin_audit_log` / `z_admin_tutor_history` / `z_schema_migrations` (`AdminPanel.php`).

## 7. Docker, Segurança, Scripts & Comandos
- **Compose & Dockerfiles:** `docker-compose.yml` (`otserver-db`, `otserver-game`, `otserver-client`, `otserver-web`, `otserver-payment-worker`, `otserver-phpmyadmin`) + `docker-compose.override.yml` + `docker/compose/*.yml` (overlays `traefik.*`, `security.*`, `db`, `game-ports`) + `docker/Dockerfile.{game,web,client,payment-worker,security}`.
- **Serviços Docker:** `docker/game/{entrypoint.sh,config.lua.template,admin-cli.sh}` | `docker/web/{entrypoint.sh,nginx.conf,php.ini,config.php}` | `docker/client/{patch_client.py,ws_proxy.py,nginx.conf,entrypoint.sh}` | `docker/payment-worker/worker.php` | `docker/security/{guardian.py,waf.conf,entrypoint.sh}` | `docker/mysql/{entrypoint.sh,my.cnf}` | `docker/phpmyadmin/pma-user.sh`.
- **Scripts (`scripts/`):** `docker-compose.sh` (seleciona overlays), `deploy-vps.sh` (pull + LFS + valida mapa + deploy), `init-env.{sh,ps1}`, `update-env.{sh,ps1}`, `detect-traefik.{sh,ps1}`, `generate_minimap.py` (OTMM 100% revelado de `realmap.otbm`), `generate_worldmap_npcs.py` (extrator automático de NPCs e categorias para `game_worldmap`), `generate_hunt_prices.py`, `generate_item_id_map.py`, `extract_item_sprites.py`, `merge_gmisle.py` (mescla a região da Isle of Solitude em `realmap.otbm`, reatribui UIDs duplicados e corrige IDs/orientações de portas), `merge_events.py` (restaura Event Room, entrada no templo de Thais e arenas BF/CTF/LMS/Zumbi em `realmap.otbm`), `seasonal/{extract_tiles.py,generate_layouts.py,otb_meta.py}`.
- **Comandos Essenciais:**
  - Init `.env`: `make env-init` | `.\scripts\init-env.ps1` | `.\make.ps1 env-init`
  - Validar Compose: `make validate` | `sh ./scripts/docker-compose.sh config > /dev/null`
  - Build / Subir / Parar: `make build-up` | `make up` | `make down` | `make status`
  - Rebuild por serviço: `make build-game` | `make reload-webclient` | `make build-web-fast` | `make build-security`
  - Deploy VPS (LFS): `make deploy-vps`
  - Banco / Backup: `make db-migrate` | `make db-backup` | `make db-restore BACKUP=arquivo.sql`
  - Health & Logs: `make test` | `make logs-game` | `make logs-web` | `make logs-webclient` | `make security-status`
  - Admin Game CLI: `docker compose exec otserver-game admin create <user> "<senha>" <email>`
  - Regenerar Sazonal: `python scripts/seasonal/generate_layouts.py`
  - Lint local: `luac5.1 -p <arq.lua>` | `php -l <arq.php>` | `python3 -m py_compile <arq.py>`
