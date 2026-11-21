# 🚀 QUICK START - OTServer Docker Compose

## ⚡ Começar Agora (3 minutos)

```bash
# 1. Entre no diretório do projeto
cd C:\OTServer\OtServer

# 2. Build + Start + Initialize (tudo automático!)
make quickstart

# Pronto! O servidor está rodando!
```

## 🎮 Acessar o Servidor

### Game Server
- **Login Server**: `localhost:7171`
- **Game Protocol**: `localhost:7172`
- **Live Casting**: `localhost:7173`

### Website
- **URL**: `http://localhost`
- **Admin Panel**: Acesse pelo website

### Banco de Dados
- **Host**: `localhost:3306`
- **Usuário**: `root`
- **Senha**: `deluxe50`
- **Database**: `otserv`

---

## 📋 Comandos Mais Usados

```bash
# Ver status dos serviços
make status

# Ver logs de tudo
make logs

# Ver logs de um serviço específico
make logs-game      # Game server
make logs-web       # Website
make logs-db        # Database

# Parar tudo
make down

# Reiniciar tudo
make restart

# Acesso direto aos containers
make shell-game     # Bash do game server
make shell-web      # Shell do website
make shell-db       # MySQL shell
```

---

## 🔧 Customizar Configuração

### Mudar Senhas do Banco
1. Edite `.env`:
```bash
MYSQL_ROOT_PASSWORD=sua_nova_senha
MYSQL_PASSWORD=sua_nova_senha
```

2. Reinicie:
```bash
make down
make up
```

### Mudar Portas
1. Edite `.env`:
```bash
GAME_LOGIN_PORT=7271        # De 7171 para 7271
GAME_PROTOCOL_PORT=7272     # De 7172 para 7272
WEB_PORT=8080               # De 80 para 8080
```

2. Reinicie:
```bash
make restart
```

### Customizar Configuração do Game
1. Edite `docker/game/config.template.lua`
2. Mude apenas as variáveis `${VAR}`, não as remova
3. Reinicie:
```bash
make build-game
make restart
```

---

## 🆘 Problemas Comuns

### "Port already in use"
```bash
# Mude as portas em .env e reinicie
make down
make up
```

### "Cannot connect to MySQL"
```bash
# Aguarde mais tempo (MySQL leva ~15s para inicializar)
sleep 15
make test
```

### "Game server not starting"
```bash
# Veja logs detalhados
make logs-game

# Recompile se necessário
make build-game
make up
```

### "Website shows error 503"
```bash
# Teste conexão com banco
make shell-web
mysql -h otserver-db -u root -p deluxe50
```

---

## 📊 Verificar Saúde

```bash
# Health checks
make test

# Status de containers
make ps

# Recursos utilizados
docker stats

# Logs de erros
make logs | grep -i error
```

---

## 🛑 Parar Tudo

```bash
# Parar sem deletar dados
make stop

# Parar e remover containers
make down

# Remover tudo (⚠️ deleta dados!)
make destroy
```

---

## 📚 Documentação Completa

- **README.DOCKER** - Guia detalhado
- **DOCKER_EXTENSIONS.md** - Exemplos avançados
- **VALIDACAO_DOCKER.md** - Relatório de validação
- **Makefile** - Todos os comandos disponíveis

```bash
make help    # Lista todos os comandos
```

---

## ✅ Checklist

- [ ] Docker instalado e rodando
- [ ] Ports 7171-7173, 80, 443, 3306 disponíveis
- [ ] Mínimo 4GB RAM
- [ ] 10GB espaço em disco
- [ ] Rodou `make quickstart` com sucesso
- [ ] Game server respondendo em `localhost:7171`
- [ ] Website accessible em `http://localhost`
- [ ] Banco conectando em `localhost:3306`

---

## 🎯 Próximos Passos

1. **Configurar Admin Panel** - Acesse website e configure
2. **Customizar Game Config** - Edite `docker/game/config.template.lua`
3. **Adicionar Dados** - Importe dados personalizados no banco
4. **Fazer Backups** - `make db-backup` diariamente
5. **Deploy em Produção** - Use em servidor Linux com Docker

---

**Precisa de ajuda?** Consulte `README.DOCKER` ou execute `make help`

**Tudo pronto! Divirta-se! 🎮**
