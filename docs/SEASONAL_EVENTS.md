# Guia de Eventos Sazonais (para IAs e Desenvolvedores)

> **Leia este arquivo antes de explorar o repositório.** Ele contém o mapa completo de arquivos, IDs verificados, coordenadas das cidades e o passo a passo para ajustar ou criar novos eventos sazonais **sem precisar reler `map1.otbm`, `items.xml` ou `items.otb`**.

---

## 1. Arquitetura e Mapa de Arquivos

Os eventos sazonais são sincronizados entre **Site (PHP)** e **Servidor (OTX 3.7 Lua)** pela tabela MySQL `seasonal_events`:

```sql
seasonal_events (
  event_key VARCHAR(32) PRIMARY KEY, -- ex: 'christmas', 'new_year'
  mode      VARCHAR(16),             -- 'auto' | 'forced_on' | 'forced_off'
  updated_by VARCHAR(64),
  updated_at TIMESTAMP
)
```

### Servidor de Jogo (`server/data/`)
- `server/data/lib/seasonal_layouts.lua` — **Arquivo gerado** com as coordenadas fixas por cidade (`items`, `emit`, `npcs`, `snow`). **Não editar manualmente.**
- `server/data/lib/seasonal_events.lua` — Lógica principal: datas, modos (`auto`/`forced_on`/`forced_off`), aplicação/remoção em lotes no mapa, bônus de XP, efeitos nas praças e presentes diários (`!natal`, `!anonovo`, login).
  - `DECOR_ACTION_ID = 50400` (bloqueia mover/pegar enfeites em `Player:onMoveItem`).
  - Storages usados: `50301` (`christmas` diário), `50302` (`new_year` diário).
- `server/data/lib/libs.lua` — Carrega `seasonal_layouts.lua` e `seasonal_events.lua`.
- `server/data/globalevents/scripts/others/system_control.lua` — Chama `SeasonalEvents.ensureSchema()` no `onStartup` e `SeasonalEvents.poll()` a cada **10 segundos** (`SystemControlPoll`).
- `server/data/globalevents/scripts/others/seasonal_atmosphere.lua` — Chama `SeasonalEvents.runAtmosphereTick()` a cada **2 segundos** (`SeasonalAtmosphere` em `globalevents.xml`) para efeitos fixos nas praças quando há jogadores próximos.
- `server/data/events/scripts/player.lua` — Multiplica XP em `Player:onGainExperience` (`SeasonalEvents.getExpMultiplier()`) e bloqueia mover enfeites em `Player:onMoveItem`.
- `server/data/creaturescripts/scripts/others/login.lua` — Chama `SeasonalEvents.onPlayerLogin(player)` para mensagem festiva e entrega automática da recompensa diária.
- `server/data/talkactions/scripts/seasonal_events.lua` e `server/data/talkactions/talkactions.xml` — Comandos `!natal` e `!anonovo`.
- NPCs sazonais em `server/data/npc/`: `Santa Claus.xml`, `Messenger of Santa.xml`, `New Year Herald.xml` (+ `scripts/New Year Herald.lua`).

### Website (`web_site/`)
- `web_site/classes/SeasonalEvents.php` — Catálogo de eventos, criação da tabela, resolução de data/modo e alteração de modo.
- `web_site/pages/admin_panel/seasonal_events.php` — Módulo **Eventos Sazonais** no AdminPanel (botões **Iniciar Agora (Teste)**, **Finalizar Agora**, **Modo Automático** e **Salvar, Avisar Players e Reiniciar Servidor**).
- `web_site/classes/AdminPanel.php` e `web_site/pages/admin_panel/dashboard.php` — Registro do módulo `seasonal_events`.
- `web_site/layouts/tibiacom/layout.php` — Aplica `body.seasonal-theme-<event_key>` e exibe o banner `.seasonal-banner`.
- `web_site/layouts/tibiacom/seasonal.css` e `web_site/layouts/tibiacom/seasonal.js` — Cores, banner e partículas do site.
- `web_site/pages/worldevents.php` — Lista pública dos eventos e status atual.

### Gerador de Layouts (`scripts/seasonal/`)
- `scripts/seasonal/extract_tiles.py` — Lê `server/data/world/map1.otbm` e gera `city_tiles.pkl`. **Só rodar se o mapa `.otbm` for alterado.**
- `scripts/seasonal/analyze.py` / `scripts/seasonal/otb_meta.py` — Geram `items_meta.pkl` e `otb_meta.pkl` a partir de `items.xml` e `items.otb`. **Só rodar se `items.xml`/`items.otb` mudarem.**
- `scripts/seasonal/generate_layouts.py` — Lê os `.pkl` existentes e gera `server/data/lib/seasonal_layouts.lua` em ~12 segundos!

---

## 2. Dados Já Extraídos do Mapa (`map1.otbm`)

### Cidades Válidas (17 cidades)
As 17 cidades reais já mapeadas em `generate_layouts.py` (`CFG`) e suas coordenadas de templo:

| Cidade | Templo `(x, y, z)` | Estilo (`CFG`) | Neve no chão (`christmas`) |
|---|---|---|---|
| `Thais` | `(32369, 32241, 7)` | `royal` | Sim |
| `Carlin` | `(32360, 31782, 7)` | `frost` | Sim |
| `AbDendriel` (`Ab'Dendriel`) | `(32732, 31634, 7)` | `forest` | Sim |
| `Rookgaard` | `(32097, 32219, 7)` | `frost` | Sim |
| `LibertyBay` (`Liberty Bay`) | `(32317, 32826, 7)` | `harbor` | Sim |
| `PortHope` (`Port Hope`) | `(32594, 32745, 7)` | `forest` | Não |
| `Ankrahmun` | `(33194, 32853, 8)` | `desert` | Não |
| `Darashia` | `(33213, 32454, 7)` | `desert` | Não |
| `Edron` | `(33217, 31814, 8)` | `royal` | Sim |
| `Svargrond` | `(32212, 31132, 7)` | `frost` | Não (já tem neve) |
| `Yalahar` | `(32787, 31276, 7)` | `harbor` | Sim |
| `Kazordoon` | `(32649, 31925, 11)` | `dwarven` | Não |
| `Rathleton` | `(33594, 31899, 6)` | `royal` | Não |
| `Farmine` | `(33023, 31521, 11)` | `dwarven` (`outpost`) | Não |
| `Krailos` | `(33657, 31665, 8)` | `desert` (`outpost`) | Não |
| `Roshamuul` | `(33513, 32363, 6)` | `dwarven` (`outpost`) | Não |
| `GrayBeach` (`Gray Beach`) | `(33447, 31323, 9)` | `harbor` (`outpost`) | Não |

*(Towns de teste/duplicadas no OTBM como `lb1`, `lb2`, `dara`, `dara1`, `dara2`, `edron1`, `edron2`, `Rookgaard Tutorial Island`, `Isle of Solitude`, `Island Of Destiny` são intencionalmente ignoradas.)*

---

## 3. IDs e Constantes Verificados (OTX 3.7)

### Itens de Decoração e Recompensa (`items.xml` / `items.otb`)
- **Natal:**
  - `2105`: Christmas Tree (`BLOCK_SOLID`)
  - `7171`, `7172`, `7173`: Snowman (`BLOCK_SOLID`)
  - `6506`, `6510`, `6511`: Christmas Present (container)
  - `6501`: Gingerbreadman
  - `2688`: Candy Cane
  - `2111`: Snowball
  - `486`: Snow Heap
  - `670`: Snow (ground `FULLTILE`, usado por `SeasonalEvents.SNOW_GROUND_ID`)
  - `6531`: Santa Hat (equipamento/prêmio)
- **Ano Novo:**
  - `8705`, `8706`: Balloons
  - `6576`: Fireworks Rocket
  - `6572`: Party Trumpet
  - `6578`: Party Hat
  - `6278`, `6279`: Cake
- **Recompensas Gerais do Servidor:**
  - `21399`: Golden Raid Token
  - `9074`: Mystery Box
  - `2160`: Crystal Coin

### Efeitos Mágicos (`CONST_ME_*`)
- `CONST_ME_GIFT_WRAPS` (28), `CONST_ME_FIREWORK_YELLOW` (29), `CONST_ME_FIREWORK_RED` (30), `CONST_ME_FIREWORK_BLUE` (31), `CONST_ME_ICEAREA` (42), `CONST_ME_ICETORNADO` (43), `CONST_ME_GIANTICE` (53).

### Cuidados com a API do OTX 3.7
- **Não existe** `tile:getTeleportItem()` em `Tile`. Use `TILESTATE_TELEPORT and tile:hasFlag(TILESTATE_TELEPORT)`.
- O ground é substituído com `Game.createItem(groundId, 1, pos)` (em `tile.cpp`, criar item `isGroundTile()` substitui o piso preservando o resto do tile).

---

## 4. Como Ajustar Eventos Existentes

- **Alterar datas, % de XP, mensagens ou itens de recompensa:**
  - Edite `SeasonalEvents.events` em `server/data/lib/seasonal_events.lua` **e** `SeasonalEvents::getCatalog()` em `web_site/classes/SeasonalEvents.php` para manter site e jogo sincronizados.
- **Alterar estilo/itens de uma cidade ou quais cidades têm neve:**
  - Edite `CFG`, `plaza_items` ou `flank_items` em `scripts/seasonal/generate_layouts.py` e rode **apenas**:
    ```powershell
    python c:\OTServer\OtServer\scripts\seasonal\generate_layouts.py
    ```
    *(Não precisa rodar `extract_tiles.py` novamente se os `.pkl` já estiverem em `scripts/seasonal/`.)*
- **Alterar visual do site (cores, banner, partículas):**
  - Edite `web_site/layouts/tibiacom/seasonal.css` e `web_site/layouts/tibiacom/seasonal.js` (e incremente `?v=...` em `layout.php` para quebrar cache do navegador).

---

## 5. Como Adicionar um Novo Evento Sazonal (ex.: Páscoa / Halloween)

1. **`scripts/seasonal/generate_layouts.py`**:
   - Adicione a nova chave (ex.: `'easter'`) no loop `for event in ("christmas", "new_year", "easter"):` e defina os itens em `plaza_items()` e `flank_items()`.
   - Rode `python c:\OTServer\OtServer\scripts\seasonal\generate_layouts.py` para atualizar `seasonal_layouts.lua`.
2. **`server/data/lib/seasonal_events.lua`**:
   - Adicione a entrada em `SeasonalEvents.events` com novo `storageDaily` (use `50303+` para não colidir com `50301`/`50302`), datas, `xpBonusPercent`, mensagens e `rewards`.
   - Se quiser efeito próprio em `runAtmosphereTick()`, adicione o `elseif key == "easter"`.
3. **Talkaction (`server/data/talkactions/`)**:
   - Adicione o comando (ex.: `!pascoa`) em `talkactions.xml` e mapeie em `talkactions/scripts/seasonal_events.lua`.
4. **Website (`web_site/classes/SeasonalEvents.php`)**:
   - Adicione a chave em `SeasonalEvents::getCatalog()` com as mesmas datas, XP e descrição.
5. **Tema do Site (`web_site/layouts/tibiacom/seasonal.css` e `seasonal.js`)**:
   - Adicione `body.seasonal-theme-<event_key>` no CSS e o comportamento de partículas correspondente no JS.

---

## 6. Sincronização, Exclusividade e Reinício (`otserver-game`)

- **Apenas 1 evento ativo por vez:** tanto no Lua (`SeasonalEvents.isEventActive(key)` valida `getActiveEventKey() == key`) quanto no PHP (`SeasonalEvents::getStates()` e `SeasonalEvents::setEventMode()`), apenas 1 evento sazonal pode estar ativo simultaneamente. Ao iniciar um evento manualmente (`forced_on`) no AdminPanel, qualquer outro evento ativo é encerrado automaticamente.
- Alterar modo pelo **AdminPanel → Eventos Sazonais** (sem mexer em arquivos Lua/XML) sincroniza **instantaneamente no site** e em até **10 segundos no jogo** via `SystemControlPoll`.
- Sempre que **arquivos `.lua` ou `.xml` de `server/data/` forem editados**, é necessário reiniciar o container `otserver-game` uma vez (via botão **Salvar, Avisar Players e Reiniciar Servidor** no AdminPanel ou `docker compose restart otserver-game`). O volume `./server/data:/opt/otserver/data` é montado diretamente, então **não precisa rebuildar a imagem Docker**.
