# OTServer - Guia de Configuração com Variáveis de Ambiente

## 📋 Visão Geral

Este servidor agora centraliza todas as configurações em um único arquivo `.env`, facilitando a customização e garantindo proteção dos dados do banco de dados.

## 🚀 Como Começar

### 1. Configurar o Arquivo `.env`

Todas as configurações do servidor estão no arquivo [.env](.env). Edite os valores conforme necessário:

```bash
# Exemplo de variáveis importantes
MYSQL_ROOT_PASSWORD=your_root_password
MYSQL_USER=your_db_user
MYSQL_PASSWORD=your_db_password
MYSQL_DATABASE=your_db_name
GAME_SERVER_NAME=seu_servidor
GAME_MOTD=Bem vindo!
```

### 2. Iniciar o Servidor

```bash
# Primeira vez - criar containers e volumes
docker-compose up -d

# Próximas vezes - apenas iniciar
docker-compose start
```

### 3. Parar o Servidor

```bash
# Apenas parar os containers (dados são preservados)
docker-compose stop

# Parar e remover containers (volumes permanecem intactos)
docker-compose down

# NUNCA use: docker-compose down -v (isso deletaria os dados!)
```

## 🔒 Proteção do Banco de Dados

### Como os Dados são Protegidos?

O banco de dados usa um **volume Docker nomeado** (`otserver-db-data`) que:
- ✅ Persiste dados mesmo quando containers são parados
- ✅ Persiste dados mesmo quando containers são removidos
- ✅ NÃO é deletado automaticamente ao usar `docker-compose down`
- ✅ Pode ser usado por múltiplos stacks/ambientes

### Listar Volumes

```bash
docker volume ls

# Deve retornar:
# otserver-db-data
# otserver-game-logs
# otserver-web-logs
```

### Fazer Backup do Banco de Dados

```bash
# Backup completo
docker exec otserver-db mysqldump -u${MYSQL_USER} -p${MYSQL_PASSWORD} ${MYSQL_DATABASE} > backup.sql

# Restaurar backup
docker exec -i otserver-db mysql -u${MYSQL_USER} -p${MYSQL_PASSWORD} ${MYSQL_DATABASE} < backup.sql
```

### Remover Volume (COM CUIDADO!)

**⚠️ AVISO: Isso deletará TODOS os dados permanentemente!**

```bash
# Primeiro parar o container
docker-compose down

# Depois remover o volume
docker volume rm otserver-db-data

# Confirmar remoção
docker volume ls
```

## ⚙️ Variáveis Disponíveis

### Configurações MySQL

```env
MYSQL_ROOT_PASSWORD=deluxe50
MYSQL_USER=otserver
MYSQL_PASSWORD=deluxe50
MYSQL_DATABASE=otserv
MYSQL_HOST=otserver-db
MYSQL_PORT=3306
```

### Configurações de Conexão

```env
GAME_IP=0.0.0.0
GAME_LOGIN_PORT=7171
GAME_PROTOCOL_PORT=7172
GAME_STATUS_PORT=7171
GAME_CAST_PORT=7173
GAME_MAX_PLAYERS=2100
GAME_SERVER_NAME=forgotten
GAME_WORLD_TYPE=pvp
GAME_MOTD=Bem vindo ao melhor global_forgotten!
```

### Configurações de Combat

```env
GAME_HOTKEY_AIMBOT_ENABLED=true
GAME_PROTECTION_LEVEL=100
GAME_KILLS_TO_RED_SKULL=5
GAME_KILLS_TO_BLACK_SKULL=10
GAME_EXPERIENCE_BY_KILLING_PLAYERS=false
```

### Configurações de Taxa

```env
GAME_RATE_EXP=1
GAME_RATE_SKILL=50
GAME_RATE_LOOT=4
GAME_RATE_MAGIC=10
GAME_RATE_SPAWN=1
```

**Ver [.env](.env) para a lista completa de variáveis**

## 🔧 Como Funciona

### 1. Arquivo Template

O arquivo [docker/game/config.lua.template](docker/game/config.lua.template) contém placeholders como `${GAME_SERVER_NAME}`.

### 2. Geração Dinâmica

No startup, o container:
1. Lê as variáveis do `.env`
2. Usa `envsubst` para substituir placeholders no template
3. Gera o `config.lua` final com suas configurações

### 3. Sem Hardcoding

Nunca mais edite `config.lua` manualmente! Apenas edite `.env` e reinicie:

```bash
# Editar .env
nano .env

# Reiniciar
docker-compose restart otserver-game
```

## 📊 Arquitetura de Volumes

```
Volumes Docker
├── otserver-db-data (Persistente)
│   └── Dados MySQL - NUNCA deletado
├── otserver-game-logs
│   └── Logs do game server
└── otserver-web-logs
    └── Logs do web server
```

## 🛡️ Boas Práticas

✅ **Faça backup regularmente**
```bash
docker exec otserver-db mysqldump -u${MYSQL_USER} -p${MYSQL_PASSWORD} ${MYSQL_DATABASE} > backup-$(date +%Y%m%d).sql
```

✅ **Use `.env` para diferentes ambientes**
```bash
# Desenvolvimento
docker-compose -f docker-compose.yml --env-file .env.development up -d

# Produção
docker-compose -f docker-compose.yml --env-file .env.production up -d
```

✅ **Nunca commite `.env` no Git**
Já está em `.gitignore` - mantenha assim!

✅ **Use `.env.example` como template**
Crie um arquivo com as variáveis sem valores sensíveis:
```bash
cp .env .env.example
# Editar .env.example e remover senhas
```

## ⚠️ IMPORTANTE: Nunca Use Estes Comandos

```bash
# ❌ NÃO FAÇA ISSO - DELETA DADOS!
docker-compose down -v

# ❌ NÃO FAÇA ISSO - DELETA DADOS!
docker volume prune

# ❌ NÃO FAÇA ISSO - SEM CONFIRMAÇÃO!
docker volume rm otserver-db-data
```

## 🆘 Troubleshooting

### "Não consigo encontrar meu banco de dados depois de um restart"

**Solução:** Docker preserva o volume automaticamente. Verifique:

```bash
docker volume ls | grep otserver-db-data

# Se existir, faça um inspect
docker volume inspect otserver-db-data
```

### "As variáveis do .env não estão sendo aplicadas"

**Solução:** Reconstruir a imagem:

```bash
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```

### "Erro ao conectar ao MySQL"

**Solução:** Aguarde o MySQL ficar pronto:

```bash
# Verificar logs
docker logs otserver-db

# Esperar healthcheck passar
docker-compose ps

# Reiniciar se necessário
docker-compose restart otserver-db
docker-compose restart otserver-game
```

## 📝 Resumo

| Tarefa | Comando |
|--------|---------|
| Iniciar | `docker-compose up -d` |
| Parar | `docker-compose stop` |
| Parar e remover containers | `docker-compose down` |
| Ver logs | `docker-compose logs -f otserver-game` |
| Executar comando | `docker-compose exec otserver-game bash` |
| Backup DB | `docker exec otserver-db mysqldump ...` |
| Ver volumes | `docker volume ls` |

## 🎯 Próximos Passos

1. ✅ Editar `.env` com suas configurações
2. ✅ Executar `docker-compose up -d`
3. ✅ Verificar logs: `docker-compose logs -f`
4. ✅ Testar conexão ao servidor
5. ✅ Fazer backup periódico dos dados

---

**Dúvidas ou problemas?** Consulte os logs ou verifique o arquivo [.env](.env) para validar variáveis.
