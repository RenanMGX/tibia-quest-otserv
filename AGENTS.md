# Instruções para Agentes de IA (OTServer)

## Índice do Projeto (`PROJECT_INDEX.md`) — Leitura e Auto-Atualização Obrigatória

- **Leitura obrigatória antes de buscar:** No início de toda tarefa, leia **primeiro** [PROJECT_INDEX.md](PROJECT_INDEX.md) antes de executar `grep`, `find` ou varreduras genéricas no repositório, indo diretamente aos caminhos mapeados para economizar tokens.
- **Auto-atualização obrigatória contínua:** Sempre que você criar, mover, renomear ou remover arquivos relevantes, ou adicionar/alterar um sistema ou módulo, atualize [PROJECT_INDEX.md](PROJECT_INDEX.md) ao final da tarefa preservando o formato telegráfico e ultra-compacto (sem changelog, histórico ou prosa longa).

## Regras Arquiteturais e de Encoding

Antes de explorar o repositório ou ler arquivos grandes (como `map1.otbm`, `items.xml` ou `items.otb`), verifique os guias de arquitetura em `docs/`:

- **Eventos Sazonais (Natal, Ano Novo e criação de novos eventos):** leia primeiro [docs/SEASONAL_EVENTS.md](docs/SEASONAL_EVENTS.md). Ele já contém todas as coordenadas das 17 cidades válidas, IDs de itens/efeitos verificados para OTX 3.7, mapa de arquivos (Lua, PHP, CSS/JS, Python) e instruções para regenerar `server/data/lib/seasonal_layouts.lua` sem reler o mapa.
- **Sistemas do Servidor & Painel Admin:** a sincronização entre `web_site/` e `server/data/` usa `server_features`, `server_control_requests` (`server/data/lib/system_toggles.lua`) e `seasonal_events` (`server/data/lib/seasonal_events.lua`) via polling de 10s em `SystemControlPoll`.
- **Mensagens em Português no Servidor (`server/data/`):** TODOS os arquivos `.lua` e `.xml` dentro de `server/data/` **DEVEM** ser salvos em **ISO-8859-1 (Latin-1)**, nunca em UTF-8 (o cliente Tibia/OTX 3.7 não decodifica UTF-8 e exibe acentos quebrados no jogo). Ao editar ou criar textos acentuados, grave explicitamente em `iso-8859-1` e valide que não restou UTF-8 nem `U+FFFD` (`\xef\xbf\xbd`). Veja [docs/ENCODING_PORTUGUES.md](docs/ENCODING_PORTUGUES.md).
