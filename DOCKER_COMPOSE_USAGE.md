# 🐳 GUIA DE USO DO DOCKER COMPOSE SEPARADO

## 📌 Resumo Rápido

Você tem **2 opções** para rodar o servidor:

### Opção A: Tudo junto (Original)
```bash
docker-compose up -d          # Inicia TUDO
docker-compose down           # Para TUDO
docker-compose down -v        # Para TUDO e deleta logs
```

### Opção B: Banco separado (Mais seguro) ⭐ RECOMENDADO
```bash
docker-compose -f docker-compose.db.yml up -d    # Inicia apenas DB
docker-compose up -d                              # Inicia Game + Web
```

---

## ✅ Passo a Passo: Opção B (Recomendada)

### 1. Parar tudo (se já estava rodando)
```bash
docker-compose down
```

### 2. Iniciar apenas o banco de dados
```bash
docker-compose -f docker-compose.db.yml up -d
```

**Resultado esperado:**
```
✓ Creating network "otserver_otserver-net" if necessary
✓ Creating otserver-db ... done
```

### 3. Verificar se banco está rodando
```bash
docker ps

# Resultado esperado:
# CONTAINER ID   IMAGE      COMMAND   CREATED      STATUS
# xxx            mysql:8.0  ...       x minutes ago Up x seconds
```

### 4. Esperar banco ficar pronto
```bash
docker logs otserver-db

# Aguarde ver: "ready for connections" (pode levar 10-30 segundos)
```

### 5. Iniciar o Game Server e Website
```bash
docker-compose up -d otserver-game otserver-web
```

**Resultado esperado:**
```
✓ Creating otserver-game ... done
✓ Creating otserver-web ... done
```

### 6. Verificar se tudo está rodando
```bash
docker-compose ps

# Resultado esperado:
# NAME            COMMAND     STATE
# otserver-db     ...         Up
# otserver-game   ...         Up
# otserver-web    ...         Up
```

---

## 🔄 Operações Comuns

### Parar apenas o Game Server (banco continua rodando)
```bash
docker-compose stop otserver-game
```

### Parar apenas o Website (banco continua rodando)
```bash
docker-compose stop otserver-web
```

### Parar tudo mas MANTER dados
```bash
docker-compose down
docker-compose -f docker-compose.db.yml down
# Dados em ./data/mysql permanecem ✅
```

### Deletar logs mas MANTER dados
```bash
docker-compose down -v
docker-compose -f docker-compose.db.yml down
# Dados em ./data/mysql permanecem ✅
# Apenas logs (otserver-game-logs, otserver-web-logs) são deletados
```

### Reiniciar apenas o banco
```bash
docker-compose -f docker-compose.db.yml restart
```

### Ver logs do banco
```bash
docker logs otserver-db -f
```

### Ver logs do game
```bash
docker logs otserver-game -f
```

### Ver logs do website
```bash
docker logs otserver-web -f
```

---

## 🛡️ Proteção de Dados

### Fazer backup do banco
```bash
./backup-db.bat
# Cria arquivo: backup-database_otserv_YYYY-MM-DD_HH-MM-SS.sql
```

### Restaurar backup (se necessário)
```bash
# 1. Parar tudo
docker-compose down -v

# 2. Deletar pasta de dados
rmdir /s /q data\mysql

# 3. Iniciar banco (vai reconstruir com banco vazio)
docker-compose -f docker-compose.db.yml up -d

# 4. Aguardar banco ficar pronto
docker logs otserver-db -f
# Procure por: "ready for connections"

# 5. Restaurar backup
docker exec -i otserver-db mysql -u otserver -p deluxe50 otserv < backup-database_otserv_YYYY-MM-DD_HH-MM-SS.sql

# 6. Iniciar game + web
docker-compose up -d otserver-game otserver-web
```

---

## ⚠️ Cuidados Importantes

**❌ NÃO DELETE a pasta `./data/mysql` sem backup!**
```bash
# Seus dados estão lá!
dir data\mysql
```

**❌ NÃO rodar `docker-compose down -v` sem ter backup se tiver dados críticos!**
- Com `-v`: Volumes Docker nomeados são deletados (mas `./data/mysql` PERMANECE)
- Sem `-v`: Apenas para o container

**✅ SEMPRE fazer backup antes de mudanças grandes**
```bash
./backup-db.bat
```

---

## 🎯 Comparação: Opção A vs Opção B

| Operação | Opção A (Junto) | Opção B (Separado) |
|----------|-----------------|-------------------|
| Iniciar tudo | `docker-compose up -d` | `docker-compose -f docker-compose.db.yml up -d` + `docker-compose up -d otserver-game otserver-web` |
| Parar game sem banco | ❌ Impossível | ✅ `docker-compose stop otserver-game` |
| Atualizar game | ❌ Precisa parar banco | ✅ Banco continua rodando |
| Risco de deletar dados | ⚠️ Mesmo (mas dados em ./data/mysql protegidos) | ⚠️ Mesmo (mas dados em ./data/mysql protegidos) |
| Complexidade | Simples | Um pouco mais complexo |

---

## 📊 Qual opção escolher?

**Opção A é melhor se:**
- Você prefere simplicidade
- Não precisa atualizar componentes individuais
- Quer comando único: `docker-compose up -d`

**Opção B é melhor se:**
- Você quer máxima estabilidade do banco
- Precisa atualizar game/web sem parar o banco
- Quer máxima proteção contra acidentes

---

## 🚀 Próximos Passos

1. ✅ Escolha Opção A ou B
2. ✅ Configure `.env` com suas senhas
3. ✅ Rode `docker-compose up -d`
4. ✅ Faça backup: `./backup-db.bat`
5. ✅ Teste restauração de backup (opcional, mas recomendado)

---

**Dúvida? Consulte `DB_PROTECTION.md` para mais detalhes!**
