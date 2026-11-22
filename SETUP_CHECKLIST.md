# Próximos Passos - Setup do OTServer com Variáveis de Ambiente

## ✅ O Que Foi Feito

### 1. Centralização de Configurações no `.env`
- **Arquivo**: [.env](.env)
- **Status**: Completo ✓
- Todas as configurações (IP, portas, senhas, MySQL, rates, MOTD) agora estão em um único lugar
- Fácil de customizar sem mexer em código

### 2. Sistema de Template para `config.lua`
- **Arquivo**: [docker/game/config.lua.template](docker/game/config.lua.template)
- **Status**: Completo ✓
- Usa placeholders `${VARIAVEL}` que são substituídos dinamicamente no startup
- Nenhuma configuração hardcoded

### 3. Atualização do Entrypoint
- **Arquivo**: [docker/game/entrypoint.sh](docker/game/entrypoint.sh)
- **Status**: Completo ✓
- Usa `envsubst` para substituir variáveis do `.env` no template
- Mais robusto e confiável que `sed`

### 4. Atualização do Dockerfile
- **Arquivo**: [docker/Dockerfile.game](docker/Dockerfile.game)
- **Status**: Completo ✓
- Copia o template e entrypoint corretamente
- Já tem `gettext-base` instalado (necessário para `envsubst`)

### 5. Proteção do Banco de Dados
- **Arquivo**: [docker-compose.yml](docker-compose.yml)
- **Status**: Completo ✓
- Volume `otserver-db-data` configurado como local
- Dados NUNCA são deletados ao derrubar containers
- Pode ser usado independentemente

### 6. Documentação Completa
- **Arquivo**: [SETUP_GUIDE.md](SETUP_GUIDE.md)
- **Status**: Completo ✓
- Guia completo com exemplos
- Troubleshooting e boas práticas

### 7. Scripts de Backup
- **Arquivos**: [backup-db.sh](backup-db.sh) e [backup-db.bat](backup-db.bat)
- **Status**: Completo ✓
- Scripts para Linux/Mac e Windows
- Backup automático do banco de dados

---

## 🚀 Como Usar Agora

### 1. Editar Configurações

```bash
# Abrir o arquivo .env
nano .env  # ou seu editor preferido
```

Edite conforme necessário. As principais variáveis são:

```env
# Banco de Dados
MYSQL_ROOT_PASSWORD=deluxe50
MYSQL_USER=otserver
MYSQL_PASSWORD=deluxe50
MYSQL_DATABASE=otserv

# Servidor de Jogo
GAME_SERVER_NAME=forgotten
GAME_MOTD=Bem vindo ao melhor servidor!
GAME_WORLD_TYPE=pvp
GAME_MAX_PLAYERS=2100

# Taxas
GAME_RATE_EXP=1
GAME_RATE_SKILL=50
GAME_RATE_LOOT=4
```

### 2. Iniciar o Servidor

```bash
# Primeira vez - criar containers e volumes
docker-compose up -d

# Ver progresso
docker-compose logs -f

# Parar e ver logs do game server
docker-compose logs -f otserver-game
```

### 3. Testar Conexão

Depois que o server está rodando:
```bash
# Ver containers
docker-compose ps

# Testar porta do game
nc -zv localhost 7171

# Ver logs em tempo real
docker-compose logs -f otserver-game
```

### 4. Fazer Backup

**Linux/Mac:**
```bash
chmod +x backup-db.sh
./backup-db.sh ./backups
```

**Windows:**
```bash
backup-db.bat ".\backups"
```

---

## 🔄 Fluxo de Trabalho Diário

### Editar Configuração
```bash
# 1. Parar o servidor
docker-compose stop

# 2. Editar .env
nano .env

# 3. Reiniciar
docker-compose start
```

### Manutenção
```bash
# Ver logs
docker-compose logs -f otserver-game

# Executar comando no container
docker-compose exec otserver-game bash

# Verificar saúde
docker-compose ps
```

### Parar Seguramente
```bash
# Apenas parar (preserva dados)
docker-compose stop

# Parar e remover containers (preserva dados em volumes)
docker-compose down

# Nunca use: docker-compose down -v (DELETA DADOS!)
```

---

## 🛡️ Proteção de Dados

### Como está protegido?

✅ **Volume Nomeado**: `otserver-db-data` persiste mesmo ao deletar containers
✅ **Local Storage**: Dados armazenados no host machine
✅ **Independente**: Pode ser usado por múltiplos stacks
✅ **Backup Scripts**: Facilita backup automático

### Verificar Volume

```bash
# Listar todos os volumes
docker volume ls | grep otserver

# Inspecionar volume específico
docker volume inspect otserver-db-data
```

### Backup Automático (Cron - Linux/Mac)

```bash
# Adicionar ao crontab
crontab -e

# Adicionar linha (backup diário às 2AM)
0 2 * * * /path/to/otserver/backup-db.sh /path/to/otserver/backups
```

### Restaurar Backup

```bash
# Verificar qual backup restaurar
ls -lh backups/

# Restaurar específico
docker exec -i otserver-db mysql -uotserver -pdeluxe50 otserv < backups/otserver_backup_20240101_020000.sql
```

---

## ⚙️ Variáveis Importantes

### Banco de Dados
| Variável | Padrão | Descrição |
|----------|--------|-----------|
| `MYSQL_ROOT_PASSWORD` | deluxe50 | Senha root do MySQL |
| `MYSQL_USER` | otserver | Usuário do banco |
| `MYSQL_PASSWORD` | deluxe50 | Senha do usuário |
| `MYSQL_DATABASE` | otserv | Nome do banco |

### Conexão
| Variável | Padrão | Descrição |
|----------|--------|-----------|
| `GAME_IP` | 0.0.0.0 | IP do servidor (0.0.0.0 = todas as interfaces) |
| `GAME_LOGIN_PORT` | 7171 | Porta de login |
| `GAME_PROTOCOL_PORT` | 7172 | Porta de protocolo |
| `GAME_MAX_PLAYERS` | 2100 | Máximo de jogadores |

### Jogo
| Variável | Padrão | Descrição |
|----------|--------|-----------|
| `GAME_SERVER_NAME` | forgotten | Nome do servidor |
| `GAME_MOTD` | Bem vindo! | Mensagem ao logar |
| `GAME_WORLD_TYPE` | pvp | Tipo de mundo |

**Ver [.env](.env) para lista completa!**

---

## 🆘 Troubleshooting Rápido

### "Docker não encontra meus dados"
```bash
# Verificar volume
docker volume ls | grep otserver-db-data

# Se desaparecer, foi deletado. Restaurar backup:
docker exec -i otserver-db mysql -u$USER -p$PASS $DB < backup.sql
```

### "config.lua não está sendo gerado"
```bash
# Verificar logs
docker-compose logs otserver-game

# Reconstruir imagem
docker-compose build --no-cache otserver-game
docker-compose up -d
```

### "MySQL não conecta"
```bash
# Ver logs do DB
docker-compose logs otserver-db

# Aguardar healthcheck passar
docker-compose ps

# Se ainda falhar, reiniciar
docker-compose restart otserver-db
```

---

## 📝 Resumo do Que Mudou

| Antes | Depois |
|-------|--------|
| Configurações em `config.lua` | Configurações centralizadas em `.env` |
| Hardcoded em código | Dinâmico via variáveis |
| Risco de perder dados | Dados em volume protegido |
| Sem backup automático | Scripts de backup disponíveis |
| Sed para substituições | Envsubst (mais robusto) |
| Complexo de customizar | Simples - edite `.env` |

---

## ✨ Próximas Melhorias (Opcional)

1. **Docker Compose Separado para DB**
   - Criar `docker-compose.db.yml` para subir DB independentemente
   - Mais segurança ao não deletar DB por acidente

2. **Backup Automático em Cron**
   - Script já existe, apenas adicionar ao crontab
   - Backup diário ou horário

3. **Variáveis de Ambiente Diferentes por Ambiente**
   - `.env.development`, `.env.production`
   - Usar flags no docker-compose

4. **Monitoramento de Volume**
   - Script para alertar quando volume está cheio

---

## 🎯 Checklist Final

- [ ] Editar `.env` com suas configurações
- [ ] Executar `docker-compose up -d`
- [ ] Verificar logs: `docker-compose logs -f`
- [ ] Testar conexão ao servidor (porta 7171)
- [ ] Fazer primeiro backup: `./backup-db.sh`
- [ ] Configurar backup automático em cron (opcional)
- [ ] Testar parar e reiniciar server
- [ ] Verificar que dados persistem

---

Depois de completar esses passos, seu servidor estará **totalmente protegido** e **fácil de gerenciar**! 🎉

