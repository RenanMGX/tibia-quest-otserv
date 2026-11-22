# OTServer - Configuração Centralizada em .env

## 🚀 Início Rápido

### 1. Configurar Ambiente

```bash
# Copiar arquivo de exemplo
cp .env.example .env

# Editar com suas configurações
nano .env
```

### 2. Iniciar Servidor

```bash
# Primeira vez
docker-compose up -d

# Ver logs
docker-compose logs -f otserver-game

# Parar
docker-compose stop
```

### 3. Fazer Backup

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

## 📚 Documentação Completa

- **[SETUP_GUIDE.md](SETUP_GUIDE.md)** - Guia detalhado de setup e uso
- **[SETUP_CHECKLIST.md](SETUP_CHECKLIST.md)** - Checklist e próximos passos
- **[.env.example](.env.example)** - Template de variáveis com exemplos

---

## ✨ O Que Mudou

✅ **Configurações centralizadas** no `.env`  
✅ **Sem hardcoding** de senhas e IPs  
✅ **Banco de dados protegido** com volume persistente  
✅ **Scripts de backup** inclusos  
✅ **Fácil de customizar** sem editar código  

---

## 🛡️ Proteção de Dados

Seus dados estão seguros:
- Volume Docker nomeado persiste dados
- Mesmo ao derrubar containers, dados permanecem
- Use `backup-db.sh` para fazer backups regulares
- **NUNCA** use `docker-compose down -v`

---

## ⚙️ Variáveis Importantes

```env
# Banco de Dados
MYSQL_USER=otserver
MYSQL_PASSWORD=deluxe50

# Servidor
GAME_SERVER_NAME=forgotten
GAME_MOTD=Bem vindo!
GAME_MAX_PLAYERS=2100

# Taxas
GAME_RATE_EXP=1
GAME_RATE_SKILL=50
GAME_RATE_LOOT=4
```

Ver [.env](.env) para lista completa de 60+ variáveis.

---

## 🆘 Problemas?

Consulte [SETUP_GUIDE.md](SETUP_GUIDE.md) seção "Troubleshooting" para soluções.

---

## 📋 Fluxo de Trabalho

| Ação | Comando |
|------|---------|
| Iniciar | `docker-compose up -d` |
| Parar | `docker-compose stop` |
| Logs | `docker-compose logs -f otserver-game` |
| Backup | `./backup-db.sh ./backups` |
| Verificar | `docker-compose ps` |

---

**Pronto para começar?** Leia [SETUP_GUIDE.md](SETUP_GUIDE.md)! 🎯
