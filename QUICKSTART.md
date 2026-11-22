# ⚡ QUICK START - 5 MINUTOS

## Passo 1️⃣: Alterar Senhas (1 minuto)

Abra `.env` e altere:

```env
MYSQL_ROOT_PASSWORD=sua_senha_segura_aqui
MYSQL_PASSWORD=sua_senha_segura_aqui
GAME_OWNER_EMAIL=seu_email@exemplo.com
GAME_OWNER_NAME=Seu Nome
```

**⚠️ NÃO use senhas fracas em produção!**

---

## Passo 2️⃣: Iniciar Servidor (2 minutos)

Abra PowerShell e execute:

```bash
cd C:\OTServer\OtServer
docker-compose up -d
```

Aguarde ~30-60 segundos para tudo ficar pronto.

Verifique:
```bash
docker ps
# Deve mostrar 3 containers: otserver-db, otserver-game, otserver-web
```

---

## Passo 3️⃣: Fazer Backup (1 minuto)

```bash
./backup-db.bat
```

Pronto! Arquivo criado: `backup-database_otserv_YYYY-MM-DD_HH-MM-SS.sql`

---

## Passo 4️⃣: Testar Proteção (1 minuto)

```bash
# Parar sem deletar dados
docker-compose down

# Verificar que dados estão lá
dir data\mysql
# Deve aparecer arquivos/pastas

# Reiniciar
docker-compose up -d
```

**Dados GARANTIDAMENTE PROTEGIDOS! ✅**

---

## ✅ Pronto! Seus dados estão protegidos!

### Próximas leituras recomendadas:

1. **[DOCUMENTATION_INDEX.md](./DOCUMENTATION_INDEX.md)** - Índice completo
2. **[DB_PROTECTION_SUMMARY.md](./DB_PROTECTION_SUMMARY.md)** - Resumo executivo
3. **[DOCKER_COMPOSE_USAGE.md](./DOCKER_COMPOSE_USAGE.md)** - Como usar
4. **[PRACTICAL_EXAMPLES.md](./PRACTICAL_EXAMPLES.md)** - Exemplos práticos

### Comandos do dia a dia:

```bash
# Parar servidor (dados protegidos)
docker-compose down

# Iniciar servidor
docker-compose up -d

# Fazer backup
./backup-db.bat

# Ver status
docker ps

# Ver logs
docker logs otserver-game -f
```

---

## 🎯 Próximas Ações

**HOJE:**
- [x] Alterar senhas
- [x] Iniciar servidor
- [x] Fazer backup

**ESTA SEMANA:**
- [ ] Ler [DB_PROTECTION.md](./DB_PROTECTION.md)
- [ ] Configurar backups automáticos
- [ ] Testar restauração de backup

---

**🛡️ Seus dados estão seguros contra perda acidental!**

Para mais detalhes, leia [DOCUMENTATION_INDEX.md](./DOCUMENTATION_INDEX.md)
