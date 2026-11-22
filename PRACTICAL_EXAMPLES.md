# 🎯 EXEMPLOS PRÁTICOS DE USO

## Cenário 1: Iniciar tudo pela primeira vez

```bash
# 1. Ir para pasta do projeto
cd C:\OTServer\OtServer

# 2. Verificar se .env está configurado
type .env | findstr "ALTERE"

# 3. Alterar senhas (abrir .env e editar)
# MYSQL_ROOT_PASSWORD=sua_senha_segura
# MYSQL_PASSWORD=sua_senha_segura

# 4. Iniciar servidor
docker-compose up -d

# 5. Esperar tudo ficar pronto (30-60 segundos)
docker ps
docker compose logs

# 6. Fazer backup logo após
backup-db.bat
```

**Resultado esperado:**
```
✓ Creating otserver-db ... done
✓ Creating otserver-game ... done
✓ Creating otserver-web ... done
✓ Database initialized
✓ Game server listening on port 7171
✓ Website accessible at http://localhost
✓ Backup created: backup-database_otserv_2024-01-15_10-30-45.sql
```

---

## Cenário 2: Parar servidor para manutenção

```bash
# 1. Parar tudo (dados PERMANECEM)
docker-compose down

# 2. Verificar que dados estão lá
dir data\mysql

# 3. Fazer manutenção...
# (atualizar configurações, fazer backup, etc)

# 4. Reiniciar
docker-compose up -d
```

**Dados GARANTIDAMENTE PROTEGIDOS! ✅**

---

## Cenário 3: Atualizar Game Server sem perder dados

```bash
# 1. Parar apenas o game (banco continua rodando)
docker-compose stop otserver-game

# 2. Fazer atualização do arquivo
# (editar ./server/game.lua ou outro arquivo)

# 3. Reconstruir imagem
docker-compose build otserver-game

# 4. Reiniciar game
docker-compose up -d otserver-game

# 5. Verificar
docker logs otserver-game -f
```

**Banco NUNCA foi interrompido! Jogadores online não são afetados (se possível)!**

---

## Cenário 4: Usar docker-compose separado (Recomendado)

```bash
# 1. Parar tudo se já estava rodando
docker-compose down

# 2. Iniciar apenas banco (separado e protegido)
docker-compose -f docker-compose.db.yml up -d

# 3. Aguardar banco ficar pronto
docker logs otserver-db -f
# Procure por: "ready for connections"

# 4. Iniciar game + web
docker-compose up -d otserver-game otserver-web

# 5. Verificar
docker ps
# Resultado:
# otserver-db      mysql:8.0     Up X seconds
# otserver-game    custom        Up X seconds
# otserver-web     custom        Up X seconds

# 6. Fazer backup
backup-db.bat
```

**Máxima proteção! Banco está em processo separado!**

---

## Cenário 5: Restaurar backup (após desastre)

```bash
# 1. PARAR TUDO
docker-compose down -v
docker-compose -f docker-compose.db.yml down -v

# 2. DELETAR dados corrompidos (CUIDADO!)
rmdir /s /q data\mysql

# 3. Iniciar banco (vai reconstruir vazio)
docker-compose -f docker-compose.db.yml up -d

# 4. Aguardar banco ficar COMPLETAMENTE pronto
docker logs otserver-db -f
# Procure por: "ready for connections" (pode levar 1-2 minutos)

# 5. RESTAURAR BACKUP
docker exec -i otserver-db mysql -u otserver -p deluxe50 otserv < backup-database_otserv_2024-01-15_10-30-45.sql

# 6. Aguardar restauração
# (pode levar alguns minutos dependendo do tamanho)

# 7. Verificar se foi restaurado
docker exec otserver-db mysql -u otserver -p deluxe50 otserv -e "SELECT COUNT(*) as total_tables FROM information_schema.tables WHERE table_schema='otserv';"

# 8. Iniciar game + web
docker-compose up -d otserver-game otserver-web

# 9. Verificar se tudo está funcionando
docker logs otserver-game -f
docker logs otserver-web -f
```

**Dados restaurados com sucesso!**

---

## Cenário 6: Fazer backup diário (Windows Task Scheduler)

### Opção A: Usar batch file existente
```bash
# Já existe: backup-db.bat
# Execute manualmente:
backup-db.bat

# Resultado:
# backup-database_otserv_2024-01-15_10-30-45.sql (criado)
```

### Opção B: Criar Task Scheduler automatizado

**1. Abrir Task Scheduler (Windows)**
   - Pressione `Win + R`
   - Digite: `taskschd.msc`
   - Pressione Enter

**2. Criar nova tarefa**
   - Clique em "Create Basic Task"
   - Nome: "OTServer Database Backup"
   - Descrição: "Backup automático do banco de dados OTServer"
   - Trigger: Daily at 03:00 AM
   - Action: Start a program
   - Program: `C:\OTServer\OtServer\backup-db.bat`

**3. Pronto!**
   - Backup automático diariamente!

---

## Cenário 7: Verificar se dados estão protegidos

```bash
# 1. Fazer teste de proteção
docker-compose down -v

# 2. Verificar que dados PERMANECEM
dir data\mysql

# Resultado esperado:
# Directory of C:\OTServer\OtServer\data\mysql
# 
# 01/15/2024  10:30 AM    <DIR>  .
# 01/15/2024  10:30 AM    <DIR>  ..
# 01/15/2024  10:30 AM    <DIR>  otserv
# 01/15/2024  10:30 AM        128  .gitkeep
# 01/15/2024  10:30 AM     1,024  mysql (pasta)
# ...

# 3. Dados INTACTOS! ✅
# 4. Reiniciar servidor
docker-compose up -d

# 5. Verificar se dados foram recuperados
docker exec otserver-db mysql -u otserver -p deluxe50 otserv -e "SELECT COUNT(*) as total_tables FROM information_schema.tables WHERE table_schema='otserv';"
```

**Proteção confirmada! Seus dados são indestrutíveis!**

---

## Cenário 8: Ver configurações do banco

```bash
# 1. Conectar ao banco diretamente
docker exec -it otserver-db mysql -u otserver -p deluxe50 otserv

# 2. Ver tabelas
SHOW TABLES;

# 3. Ver tamanho do banco
SELECT table_name, ROUND(((data_length + index_length) / 1024 / 1024), 2) as size_mb
FROM information_schema.tables
WHERE table_schema = 'otserv'
ORDER BY size_mb DESC;

# 4. Sair
exit
```

---

## Cenário 9: Troubleshooting - Banco não conecta

```bash
# 1. Ver logs do banco
docker logs otserver-db

# 2. Ver se banco está rodando
docker ps | findstr otserver-db

# 3. Reiniciar banco
docker-compose restart otserver-db

# 4. Verificar conectividade
docker exec otserver-db mysql -u root -p deluxe50 -e "SELECT 1;"

# 5. Se não conectar, ver permissões
docker exec otserver-db ls -la /var/lib/mysql

# 6. Verificar pasta host
dir data\mysql
```

---

## Cenário 10: Limpar logs (sem deletar dados)

```bash
# 1. Parar tudo
docker-compose down

# 2. Deletar APENAS volumes de log (dados PERMANECEM)
docker volume rm otserver_otserver-game-logs
docker volume rm otserver_otserver-web-logs

# 3. OU usar:
docker-compose down -v

# 4. Reiniciar
docker-compose up -d

# 5. Verificar dados ainda existem
dir data\mysql

# Dados GARANTIDAMENTE PROTEGIDOS! ✅
```

---

## 🎓 Dicas Importantes

**1. Sempre faça backup ANTES de mudanças grandes:**
```bash
backup-db.bat
```

**2. Sempre aguarde o banco ficar pronto:**
```bash
docker logs otserver-db -f
# Procure por: "ready for connections"
```

**3. Teste sua restauração de backup:**
```bash
# Veja Cenário 5: Restaurar backup
```

**4. Use docker-compose separado para máxima proteção:**
```bash
docker-compose -f docker-compose.db.yml up -d
docker-compose up -d otserver-game otserver-web
```

**5. Automatize backups:**
```bash
# Task Scheduler (Windows) - Veja Cenário 6
```

---

**🛡️ Seus dados estão seguros!**
**📖 Consulte DB_PROTECTION.md para mais detalhes**
**📞 Dúvidas? Consulte DOCKER_COMPOSE_USAGE.md**
