# 📚 OTServer Docker - Índice de Documentação

## 🚀 Comece Aqui

| Documento | Descrição | Leitura |
|-----------|-----------|---------|
| **[QUICK_START.md](./QUICK_START.md)** | Guia rápido para iniciar em 3 minutos | 5 min |
| **[README.DOCKER](./README.DOCKER)** | Documentação completa e detalhada | 20 min |

---

## 📖 Documentação por Tópico

### Instalação & Configuração
- [QUICK_START.md](./QUICK_START.md) - Quick start
- [README.DOCKER](./README.DOCKER#-pré-requisitos) - Pré-requisitos
- [README.DOCKER](./README.DOCKER#-configuração) - Configuração de ambiente
- [VALIDACAO_DOCKER.md](./VALIDACAO_DOCKER.md) - Relatório de validação

### Usar o Servidor
- [QUICK_START.md](./QUICK_START.md#-acessar-o-servidor) - Como acessar
- [README.DOCKER](./README.DOCKER#-comandos-do-makefile) - Comandos disponíveis
- [README.DOCKER](./README.DOCKER#-logs-e-status) - Monitoramento

### Troubleshooting
- [README.DOCKER](./README.DOCKER#-troubleshooting) - Problemas comuns
- [QUICK_START.md](./QUICK_START.md#-problemas-comuns) - Soluções rápidas
- [README.DOCKER](./README.DOCKER#-debug) - Debug avançado

### Manutenção
- [README.DOCKER](./README.DOCKER#-manutenção) - Backups e limpeza
- [README.DOCKER](./README.DOCKER#-segurança) - Segurança
- [README.DOCKER](./README.DOCKER#-performance) - Otimização

### Avançado
- [DOCKER_EXTENSIONS.md](./DOCKER_EXTENSIONS.md) - Adicionar Redis, PhpMyAdmin, ELK
- [README.DOCKER](./README.DOCKER#-deploy) - Deploy em produção
- [README.DOCKER](./README.DOCKER#-network) - Networking avançado

---

## 🎮 Quick Reference

### Comandos Essenciais
```bash
make quickstart   # Build + Start + Init
make up          # Iniciar
make down        # Parar
make logs        # Ver logs
make status      # Status
make help        # Listar todos os comandos
```

### Acessos
```
Game:    localhost:7171 (login)
Game:    localhost:7172 (protocol)
Web:     http://localhost
DB:      localhost:3306 (root/deluxe50)
```

### Troubleshooting Rápido
```bash
# Verificar saúde
make test

# Ver logs
make logs-game  # Game
make logs-web   # Web
make logs-db    # Banco

# Recompile
make build-game

# Reset
make down && make up
```

---

## 📁 Estrutura de Arquivos

```
OtServer/
├── QUICK_START.md              ← Comece aqui!
├── README.DOCKER               ← Documentação completa
├── DOCKER_EXTENSIONS.md        ← Exemplos avançados
├── VALIDACAO_DOCKER.md         ← Relatório técnico
├── INDEX.md                    ← Este arquivo
│
├── docker-compose.yml          ← Configuração Docker
├── .env                        ← Variáveis de ambiente
├── Makefile                    ← 40+ comandos
│
├── docker/
│   ├── Dockerfile.game         ← Build do servidor
│   ├── Dockerfile.web          ← Build do website
│   ├── game/
│   │   ├── entrypoint.sh
│   │   └── config.template.lua
│   ├── web/
│   │   ├── entrypoint.sh
│   │   ├── nginx.conf
│   │   ├── php.ini
│   │   └── config.php
│   └── mysql/
│       └── my.cnf
│
├── sources/                    ← Código-fonte C++
├── server/                     ← Dados & binários
└── web_site/                   ← Website PHP
```

---

## ✅ Checklist de Setup

- [ ] Leu [QUICK_START.md](./QUICK_START.md)
- [ ] Docker instalado e rodando
- [ ] Rodou `make validate`
- [ ] Rodou `make build`
- [ ] Rodou `make up`
- [ ] Verificou `make status`
- [ ] Game conectando em `localhost:7171`
- [ ] Website accessible em `http://localhost`

---

## 🔗 Referências Rápidas

### Makefile Commands
```bash
# Iniciar/Parar
make up              # Iniciar tudo
make down            # Parar tudo
make restart         # Reiniciar

# Build
make build           # Recompilar imagens
make build-game      # Apenas game
make build-web       # Apenas web

# Logs & Status
make logs            # Ver tudo
make logs-game       # Game
make logs-web        # Web
make logs-db         # DB
make status          # Status

# Utilitários
make shell-game      # Bash no game
make shell-web       # Shell na web
make shell-db        # MySQL shell
make validate        # Validar config
make test            # Health checks

# Banco
make init            # Inicializar
make db-backup       # Fazer backup
make db-restore      # Restaurar

# Limpeza
make clean           # Limpar
make destroy         # Remover tudo

make help            # Ver todos
```

### Variáveis de Ambiente (.env)
```bash
# MySQL
MYSQL_ROOT_PASSWORD=deluxe50
MYSQL_USER=root
MYSQL_PASSWORD=deluxe50
MYSQL_DATABASE=otserv
MYSQL_HOST=otserver-db
MYSQL_PORT=3306

# Game Server
GAME_IP=0.0.0.0
GAME_LOGIN_PORT=7171
GAME_PROTOCOL_PORT=7172
GAME_STATUS_PORT=7171
GAME_CAST_PORT=7173
GAME_MAX_PLAYERS=2100
GAME_MOTD=Bem vindo ao melhor global_forgotten!
GAME_SERVER_NAME=forgotten
GAME_WORLD_TYPE=pvp

# Website
WEB_PORT=80
WEB_PORT_SSL=443
```

---

## 🆘 Problemas Rápidos

| Problema | Solução |
|----------|---------|
| Port already in use | Mude portas em `.env` |
| Cannot connect to MySQL | Aguarde 15s, rode `make test` |
| Game not starting | `make logs-game`, depois `make build-game` |
| Website 503 error | Teste: `make shell-web` → `mysql -h otserver-db -u root -p` |
| Precisa de PhpMyAdmin | Veja [DOCKER_EXTENSIONS.md](./DOCKER_EXTENSIONS.md) |

---

## 📞 Encontrar Respostas

1. **Começar**: Leia [QUICK_START.md](./QUICK_START.md)
2. **Dúvidas gerais**: Consulte [README.DOCKER](./README.DOCKER)
3. **Problemas**: Veja [README.DOCKER#troubleshooting](./README.DOCKER#-troubleshooting)
4. **Avançado**: Leia [DOCKER_EXTENSIONS.md](./DOCKER_EXTENSIONS.md)
5. **Relatório técnico**: Consulte [VALIDACAO_DOCKER.md](./VALIDACAO_DOCKER.md)

---

## 📊 Componentes

| Serviço | Imagem | Porta | Volume | Health |
|---------|--------|-------|--------|--------|
| DB | mysql:8.0 | 3306 | db-data | ✅ |
| Game | Ubuntu 22.04 | 7171-7173 | game-logs | ✅ |
| Web | php:7.4-fpm | 80, 443 | web-logs | ✅ |

---

## 🎯 Próximos Passos

1. **Now**: Execute `make quickstart`
2. **Connect**: Acesse `localhost:7171`
3. **Configure**: Customize `docker/game/config.template.lua`
4. **Backup**: Execute `make db-backup` regularmente
5. **Deploy**: Use em servidor Linux com Docker

---

## 📝 Notas Importantes

- ✅ Código-fonte compila automaticamente em Linux
- ✅ Sem senhas hard-coded (tudo em .env)
- ✅ Dados persistem em volumes Docker
- ✅ Containers têm health checks
- ✅ Rede isolada para segurança
- ✅ Makefile facilita operações
- ✅ Documentação completa em 4 arquivos

---

## 🎓 Ordem de Leitura Recomendada

1. **QUICK_START.md** (5 min) - Começar agora
2. **README.DOCKER** (20 min) - Entender tudo
3. **Usar o servidor** - `make quickstart` + `make help`
4. **DOCKER_EXTENSIONS.md** (quando precisar) - Recursos extras
5. **VALIDACAO_DOCKER.md** (referência) - Detalhes técnicos

---

## 📌 Dicas Importantes

- 💡 Use `make help` para ver TODOS os comandos disponíveis
- 💡 Mude senhas em `.env` antes de usar em produção
- 💡 Faça backup regularmente: `make db-backup`
- 💡 Veja logs para debug: `make logs-game` ou `make logs`
- 💡 Docker precisa estar rodando: Inicie Docker Desktop/Engine
- 💡 Primeira inicialização leva ~5-10 minutos (compilação)

---

**Pronto? Comece com:** `make quickstart` 🚀

**Dúvidas? Consulte:** [README.DOCKER](./README.DOCKER)

**Avançado? Veja:** [DOCKER_EXTENSIONS.md](./DOCKER_EXTENSIONS.md)
