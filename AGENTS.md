# Instruções para Agentes de IA (OTServer)

## Índice do Projeto (`PROJECT_INDEX.md`) — Leitura e Auto-Atualização Obrigatória

- **Leitura obrigatória antes de buscar:** No início de toda tarefa, leia **primeiro** [PROJECT_INDEX.md](PROJECT_INDEX.md) antes de executar `grep`, `find` ou varreduras genéricas no repositório, indo diretamente aos caminhos mapeados para economizar tokens.
- **Auto-atualização obrigatória contínua:** Sempre que você criar, mover, renomear ou remover arquivos relevantes, ou adicionar/alterar um sistema ou módulo, atualize [PROJECT_INDEX.md](PROJECT_INDEX.md) ao final da tarefa preservando o formato telegráfico e ultra-compacto (sem changelog, histórico ou prosa longa).

## Regras Arquiteturais e de Encoding

Antes de explorar o repositório ou ler arquivos grandes (como `map1.otbm`, `items.xml` ou `items.otb`), verifique os guias de arquitetura em `docs/`:

- **Eventos Sazonais (Natal, Ano Novo e criação de novos eventos):** leia primeiro [docs/SEASONAL_EVENTS.md](docs/SEASONAL_EVENTS.md). Ele já contém todas as coordenadas das 17 cidades válidas, IDs de itens/efeitos verificados para OTX 3.7, mapa de arquivos (Lua, PHP, CSS/JS, Python) e instruções para regenerar `server/data/lib/seasonal_layouts.lua` sem reler o mapa.
- **Sistemas do Servidor & Painel Admin:** a sincronização entre `web_site/` e `server/data/` usa `server_features`, `server_control_requests` (`server/data/lib/system_toggles.lua`) e `seasonal_events` (`server/data/lib/seasonal_events.lua`) via polling de 10s em `SystemControlPoll`.
- **Mensagens em Português no Servidor (`server/data/`):** TODOS os arquivos `.lua` e `.xml` dentro de `server/data/` **DEVEM** ser salvos em **ISO-8859-1 (Latin-1)**, nunca em UTF-8 (o cliente Tibia/OTX 3.7 não decodifica UTF-8 e exibe acentos quebrados no jogo). Ao editar ou criar textos acentuados, grave explicitamente em `iso-8859-1` e valide que não restou UTF-8 nem `U+FFFD` (`\xef\xbf\xbd`). Veja [docs/ENCODING_PORTUGUES.md](docs/ENCODING_PORTUGUES.md).

## Padrão Obrigatório de UI / Janelas no Cliente (`client/otclientv8` & `client/otclient-web`)

Toda nova janela, painel ou modal criado no cliente **DEVE** seguir obrigatoriamente o **padrão visual moderno do AutoLoot** (`client/otclientv8/modules/game_autoloot/`) e já nascer com a **proteção contra interferência de cliques com o bot ativo** (padrão `game_rewardconfirm`):

1. **Padrão Visual AutoLoot:**
   - Paleta escura limpa (`#16181c`, `#1c1e22`, `#111317`, bordas `#2d3138` / `#334155`, destaque `#fbbf24`, sucesso `#6ee7b7` / `#34d399`, alerta `#fca5a5` / `#f87171`, info `#93c5fd`), fonte `verdana-11px-rounded`, barra superior `topInfoBar`, barra de feedback, abas horizontais (`TabButton` com `$on: color: #fbbf24`), listas em `ScrollablePanel` + `VerticalScrollBar` com `pixels-scroll: true` e barra inferior `bottomBar` limpa e responsiva.
2. **Proteção Obrigatória contra Interferência do Bot:**
   - Preferir comunicação via **ExtendedOpcode** (com chunking quando necessário e fallback `ModalWindow` apenas para compatibilidade), evitando que `Player::onCreatureMove` no servidor invalide janelas enquanto o bot caminha.
   - No `.otui`, o `MainWindow` raiz **DEVE** declarar `focusable: false`, `auto-focus: none` e `draggable: true`; todos os botões, painéis e labels (exceto campos `TextEdit` clicados pelo usuário) devem manter `focusable: false`.
   - No `.lua`, abrir usando `rootWidget or g_ui.getRootWidget()` com `win:show(); win:raise()` — **nunca** chamar `win:focus()` ao exibir a janela (evita roubar foco do jogo/bot e conflitos com macros/hotkeys); usar guardas/debounce em cliques de envio para evitar duplo disparo.
3. **Sincronização Web/Desktop:**
   - Todo novo módulo ou alteração em UI do cliente deve ser integrado simultaneamente em `client/otclientv8/modules/game_interface/interface.otmod`, `client/otclient-web/index.html`, `docker/Dockerfile.client` e ter a versão incrementada em `client/otclientv8/VERSION`.
