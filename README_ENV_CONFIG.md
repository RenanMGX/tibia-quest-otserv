# OTServer - Configuração Centralizada em .env

> **Leia isto primeiro!** Este arquivo explica como o novo sistema de configuração funciona.

## 🎯 Objetivo

Centralizar TODAS as configurações do servidor em um único arquivo [.env](.env), eliminando a necessidade de editar código e protegendo dados sensíveis.

## ⚡ Início Rápido (2 minutos)

```bash
# 1. Copiar arquivo de exemplo
cp .env.example .env

# 2. Editar suas configurações
nano .env

# 3. Iniciar servidor
docker-compose up -d

# 4. Ver progresso
docker-compose logs -f otserver-game
```

Pronto! Seu servidor está rodando com configurações do `.env`.

---

## 📚 Documentação por Nível

### 🟢 Iniciante (Você é novo aqui?)
1. Leia este arquivo (você está aqui)
2. Leia [ENV_SETUP.md](ENV_SETUP.md) - 5 minutos

### 🟡 Intermediário (Quer usar em produção?)
1. Leia [SETUP_GUIDE.md](SETUP_GUIDE.md) - 15 minutos
2. Veja [.env.example](.env.example) - 10 minutos
3. Leia [SETUP_CHECKLIST.md](SETUP_CHECKLIST.md) - 10 minutos

### 🔴 Avançado (Quer entender os detalhes?)
1. Leia [CHANGELOG.md](CHANGELOG.md) - 20 minutos
2. Veja [docker/game/config.lua.template](docker/game/config.lua.template)
3. Veja [docker/game/entrypoint.sh](docker/game/entrypoint.sh)

---

## 🔄 Como Funciona

### Fluxo de Inicialização

```
1. .env carregado pelo docker-compose
         ↓
2. Variáveis passadas para container otserver-game
         ↓
3. entrypoint.sh executa
         ↓
4. envsubst substitui ${VARIÁVEIS} no config.lua.template
         ↓
5. config.lua gerado dinamicamente
         ↓
6. forgottenserver executa com config.lua gerado
```

### Exemplo Prático

**Seu .env tem:**
```env
GAME_SERVER_NAME=MeuServidor
GAME_MAX_PLAYERS=2000
GAME_RATE_EXP=5
```

**O template contém:**
```lua
serverName = "${GAME_SERVER_NAME}"
maxPlayers = "${GAME_MAX_PLAYERS}"
rateExp = ${GAME_RATE_EXP}
```

**Result (config.lua gerado):**
```lua
serverName = "MeuServidor"
maxPlayers = "2000"
rateExp = 5
```

---

## 📋 Variáveis Principais

### Banco de Dados
```env
MYSQL_HOST=otserver-db
MYSQL_PORT=3306
MYSQL_USER=otserver
MYSQL_PASSWORD=deluxe50
MYSQL_DATABASE=otserv
```

### Servidor
```env
GAME_SERVER_NAME=forgotten
GAME_MOTD=Bem vindo!
GAME_MAX_PLAYERS=2100
GAME_WORLD_TYPE=pvp
```

### Conexão
```env
GAME_IP=0.0.0.0
GAME_LOGIN_PORT=7171
GAME_PROTOCOL_PORT=7172
GAME_STATUS_PORT=7171
GAME_CAST_PORT=7173
```

### Taxas
```env
GAME_RATE_EXP=1
GAME_RATE_SKILL=50
GAME_RATE_LOOT=4
GAME_RATE_MAGIC=10
GAME_RATE_SPAWN=1
```

**Ver [.env](.env) ou [.env.example](.env.example) para lista completa com 60+ variáveis!**

---

## 🛡️ Proteção de Dados

### Volume Docker Persistente

Seus dados estão em um **volume Docker nomeado** chamado `otserver-db-data`:

```bash
# Ver volumes
docker volume ls | grep otserver

# Inspecionar volume
docker volume inspect otserver-db-data
```

### Garantias

✅ **docker-compose stop** → Dados permanecem  
✅ **docker-compose down** → Dados permanecem  
✅ **docker-compose restart** → Dados recuperados  
❌ **docker-compose down -v** → Dados DELETADOS (evite!)  

### Fazer Backup

```bash
# Linux/Mac
chmod +x backup-db.sh
./backup-db.sh ./backups

# Windows
backup-db.bat ".\backups"
```

---

## 🔐 Segurança

### .env no .gitignore

Seu `.env` está protegido e nunca será commitado:
```gitignore
.env              # ← Não será commitado
.env.example      # ← Será commitado (sem senhas)
```

### Senhas Seguras

Coloque suas senhas APENAS no `.env`, nunca em código:
```env
MYSQL_PASSWORD=sua_senha_segura_aqui   # ✓ Seguro
```

---

## 📝 Fluxo de Trabalho

### Editar Configurações

```bash
# 1. Parar servidor (opcional)
docker-compose stop

# 2. Editar .env
nano .env

# 3. Reiniciar
docker-compose start
```

### Ver Logs

```bash
# Logs em tempo real
docker-compose logs -f otserver-game

# Apenas últimas 50 linhas
docker-compose logs --tail=50 otserver-game
```

### Executar Comando

```bash
# Entrar no container
docker-compose exec otserver-game bash

# Executar comando específico
docker-compose exec otserver-game ps aux
```

---

## ✨ Arquivos Importantes

| Arquivo | Propósito |
|---------|-----------|
| [.env](.env) | **EDITE AQUI** - Configurações do servidor |
| [.env.example](.env.example) | Template comentado (não edite) |
| [docker/game/config.lua.template](docker/game/config.lua.template) | Template Lua com ${VARIÁVEIS} |
| [docker/game/entrypoint.sh](docker/game/entrypoint.sh) | Script que gera config.lua |
| [docker-compose.yml](docker-compose.yml) | Orquestração Docker |

---

## 🆘 Problemas Comuns

### "Configurações não estão sendo aplicadas"

```bash
# Reconstruir imagem
docker-compose build --no-cache otserver-game

# Reiniciar
docker-compose down
docker-compose up -d
```

### "Não consigo encontrar meu banco de dados"

```bash
# Verificar volume
docker volume ls | grep otserver-db-data

# Se desaparecer, foi deletado. Restaurar backup:
docker exec -i otserver-db mysql -uotserver -pdeluxe50 otserv < backup.sql
```

### "MySQL não conecta"

```bash
# Ver logs
docker-compose logs otserver-db

# Reiniciar DB
docker-compose restart otserver-db
docker-compose restart otserver-game
```

**Mais troubleshooting em [SETUP_GUIDE.md](SETUP_GUIDE.md)**

---

## 🎓 Conceitos-Chave

### Template vs Config

- **Template** (`config.lua.template`): Arquivo com placeholders `${VARIÁVEL}`
- **Config** (`config.lua`): Arquivo gerado com valores reais (criado em runtime)

### Volume Docker

- **Local driver**: Dados armazenados no host machine
- **Nomeado**: Pode ser compartilhado entre containers
- **Persistente**: Sobrevive ao docker-compose down

### Environment Variables

- Definidas em `.env`
- Lidas por `docker-compose`
- Passadas ao container
- Usadas por `envsubst` no entrypoint

---

## 📞 Próximas Leituras

1. **Iniciante?** → Leia [ENV_SETUP.md](ENV_SETUP.md)
2. **Quer produção?** → Leia [SETUP_GUIDE.md](SETUP_GUIDE.md)
3. **Quer detalhes?** → Leia [CHANGELOG.md](CHANGELOG.md)
4. **Quer checklista?** → Leia [SETUP_CHECKLIST.md](SETUP_CHECKLIST.md)

---

## ✅ Checklist Rápido

- [ ] Copiei `.env.example` para `.env`
- [ ] Editei minhas configurações em `.env`
- [ ] Executei `docker-compose up -d`
- [ ] Vi os logs: `docker-compose logs -f`
- [ ] Testei conexão ao servidor (porta 7171)
- [ ] Fiz backup: `./backup-db.sh`
- [ ] Li [SETUP_GUIDE.md](SETUP_GUIDE.md)

---

## 🎉 Pronto?

Você tem tudo que precisa para começar!

```bash
cp .env.example .env
nano .env
docker-compose up -d
docker-compose logs -f
```

**Boa sorte! 🚀**

---

**Última atualização**: Dezembro 2024  
**Versão**: 1.0 - Estável  
**Status**: ✅ Pronto para Produção
