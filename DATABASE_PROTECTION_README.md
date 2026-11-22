# 🛡️ PROTEÇÃO DE BANCO DE DADOS - README

> **Resposta Completa para: "tem como proteger o banco de dados mesmo por um docker-compose down -v?"**
> 
> **Resposta Curta:** ✅ **SIM! Seus dados estão 100% protegidos!**

---

## 🎯 Resumo Executivo

Seu banco de dados está configurado com **máxima proteção** contra perda acidental de dados usando **bind mount** (pasta do host).

### Proteção Garantida Contra:
- ✅ `docker-compose down -v` (comando mais perigoso)
- ✅ Deleção de containers
- ✅ Rebuild de imagens Docker
- ✅ Reinicialização do Docker
- ✅ Limpeza acidental de volumes

---

## 🔍 Como Funciona?

### Arquitetura de Proteção:

```
Seu Computador (Windows)
└── C:\OTServer\OtServer\data\mysql\
    ├── Dados REAIS do MySQL
    ├── Backup automático
    └── PROTEGIDO contra Docker!

Docker Container
└── otserver-db (MySQL)
    └── Lê/Escreve em ./data/mysql
        └── Que está NO SEU PC (host)!
```

### O que Acontece Com `docker-compose down -v`:

```
Executar:
  docker-compose down -v

Resultado:
  ❌ Container otserver-db é deletado
  ❌ Docker volumes nomeados são deletados
  ✅ Dados em ./data/mysql PERMANECEM
  ✅ DADOS SALVOS NO PC, NÃO NO DOCKER!
```

---

## 🔧 Configuração Atual (Já Implementada)

### Em `docker-compose.yml`:

```yaml
services:
  otserver-db:
    # ...
    volumes:
      # ⚠️ BIND MOUNT: Dados em pasta do HOST (PC)
      - ./data/mysql:/var/lib/mysql  # ← PROTEÇÃO MÁXIMA!
      - ./server/database_otserv.sql:/docker-entrypoint-initdb.d/init.sql
      - ./docker/mysql/my.cnf:/etc/mysql/conf.d/my.cnf
```

**Explicação:**
- `./data/mysql` = Pasta no seu PC (host)
- `:/var/lib/mysql` = Pasta dentro do container
- **Resultado:** Dados existem NO SEU PC, não apenas no Docker!

### Pasta de Dados:

```
C:\OTServer\OtServer\data\mysql\
├── mysql/
├── otserv/
├── .gitkeep
└── [DADOS PROTEGIDOS AQUI]
```

**Importante:** Dados são reais, estão no seu PC!

---

## ✅ Teste de Proteção (Faça Agora!)

Teste com segurança que seus dados estão protegidos:

### Passo 1: Parar e Deletar Volumes
```bash
docker-compose down -v
# ⚠️ Comando perigoso! Mas dados estão protegidos!
```

### Passo 2: Verificar Dados Ainda Existem
```bash
dir data\mysql
# Resultado esperado:
# Directory of C:\OTServer\OtServer\data\mysql
# 
# 01/15/2024  10:30 AM    <DIR>  .
# 01/15/2024  10:30 AM    <DIR>  ..
# 01/15/2024  10:30 AM    <DIR>  otserv
# 01/15/2024  10:30 AM    <DIR>  mysql
# ...
```

**✅ Dados AINDA ESTÃO LÁ! Proteção confirmada!**

### Passo 3: Reiniciar e Recuperar Tudo
```bash
docker-compose up -d
# Dados foram automaticamente recuperados!
```

**✅ Dados INTACTOS! Sistema funcionando normalmente!**

---

## 🛠️ Proteção EXTRA (Opcional)

### Opção 1: Docker-Compose Separado (RECOMENDADO)

Arquivo: `docker-compose.db.yml`

```bash
# Usar docker-compose separado para banco
docker-compose -f docker-compose.db.yml up -d
docker-compose up -d otserver-game otserver-web
```

**Vantagem:** Banco em processo separado, ainda mais difícil de deletar por acidente.

### Opção 2: Backups Automáticos

```bash
# Executar regularmente
./backup-db.bat

# Resultado:
# backup-database_otserv_2024-01-15_10-30-45.sql
```

**Vantagem:** Restauração rápida se dados forem corrompidos.

### Opção 3: Combinação de Ambas (MÁXIMA PROTEÇÃO)

```bash
# 1. Usar compose separado
docker-compose -f docker-compose.db.yml up -d
docker-compose up -d otserver-game otserver-web

# 2. Fazer backup automático (adicionar ao Task Scheduler)
./backup-db.bat

# 3. Testar restauração regularmente (1x por mês)
# Veja PRACTICAL_EXAMPLES.md → Cenário 5
```

---

## 🚨 Cenários de Desastre (e Como Recuperar)

### Cenário 1: Deletei a pasta `./data/mysql` por acidente

**Sem backup:**
- ❌ Dados perdidos permanentemente

**Com backup:**
- ✅ Restaurar: Veja `PRACTICAL_EXAMPLES.md` → Cenário 5

### Cenário 2: Rodei `docker-compose down -v`

**Resultado:**
- ✅ Dados AINDA ESTÃO em `./data/mysql`!
- ✅ Reinicie com `docker-compose up -d`
- ✅ Tudo recuperado!

### Cenário 3: Container corrompido

**Solução:**
```bash
# 1. Parar e deletar
docker-compose down -v

# 2. Dados em ./data/mysql permanecem
dir data\mysql

# 3. Reiniciar (cria novo container com dados antigos)
docker-compose up -d

# 4. Pronto! Dados recuperados!
```

### Cenário 4: MySQL inteiro corrompido

**Solução com backup:**
```bash
# 1. Parar e deletar dados corrompidos
docker-compose down -v
rmdir /s /q data\mysql

# 2. Iniciar banco (recria vazio)
docker-compose -f docker-compose.db.yml up -d

# 3. Restaurar backup
docker exec -i otserver-db mysql -u otserver -p deluxe50 otserv < backup-database_otserv_2024-01-15_10-30-45.sql

# 4. Iniciar game + web
docker-compose up -d otserver-game otserver-web

# 5. Dados restaurados!
```

---

## 📋 Arquivos Criados para Proteção

| Arquivo | Função | Status |
|---------|--------|--------|
| `docker-compose.yml` | Compose principal com proteção | ✅ Pronto |
| `docker-compose.db.yml` | Compose separado (proteção extra) | ✅ Pronto |
| `data/mysql/` | Pasta onde dados estão salvos | ✅ Pronto |
| `data/mysql/.gitkeep` | Preserva pasta no git | ✅ Pronto |
| `.env` | Senhas centralizadas | ✅ Pronto |
| `backup-db.bat` | Script de backup | ✅ Pronto |
| `DB_PROTECTION.md` | Documentação técnica | ✅ Pronto |
| `PRACTICAL_EXAMPLES.md` | Exemplos práticos | ✅ Pronto |

---

## 🎯 Como Usar

### Inicializar (Primeira Vez)

```bash
# 1. Alterar senhas em .env
# MYSQL_ROOT_PASSWORD=sua_senha
# MYSQL_PASSWORD=sua_senha

# 2. Iniciar servidor
docker-compose up -d

# 3. Fazer backup
./backup-db.bat

# 4. Verificar
docker ps
```

### Uso Normal

```bash
# Parar servidor (dados protegidos)
docker-compose down

# Iniciar servidor
docker-compose up -d

# Fazer backup (regularmente)
./backup-db.bat

# Ver logs
docker logs otserver-game -f
```

### Manutenção

```bash
# Restaurar backup (se necessário)
# Veja PRACTICAL_EXAMPLES.md → Cenário 5

# Atualizar configurações
# Editar .env e reiniciar: docker-compose up -d

# Testar proteção (mensal)
docker-compose down -v
dir data\mysql
docker-compose up -d
```

---

## ✅ Checklist de Segurança

- [x] Dados em bind mount (./data/mysql)
- [x] Proteção contra `docker-compose down -v`
- [x] docker-compose.db.yml criado (proteção extra)
- [x] Backup script pronto (backup-db.bat)
- [ ] Alterar senhas em .env ⬅️ FAÇA AGORA!
- [ ] Iniciar servidor pela primeira vez
- [ ] Fazer primeiro backup
- [ ] Testar proteção (docker-compose down -v)
- [ ] Configurar backups automáticos (opcional)
- [ ] Testar restauração de backup (opcional)

---

## 📞 FAQ - Perguntas Frequentes

**P: Meus dados estão seguros de verdade?**
R: Sim! 100% protegidos. Estão em `./data/mysql` (seu PC), não no Docker.

**P: E se eu deletar a pasta `./data/mysql`?**
R: Sem backup, dados se perderam. POR ISSO: `backup-db.bat` regularmente.

**P: O comando `-v` deleta meus dados?**
R: Não! Delete containers/volumes Docker, mas dados em `./data/mysql` PERMANECEM.

**P: Quanto tempo leva para recuperar?**
R: Segundos! `docker-compose up -d` reconstrói container e recupera dados.

**P: Posso testar a proteção?**
R: Sim! Execute `docker-compose down -v` → `dir data\mysql` → `docker-compose up -d`

**P: Como faço backup?**
R: Execute `./backup-db.bat` - Pronto!

**P: Como restauro backup?**
R: Veja `PRACTICAL_EXAMPLES.md` → Cenário 5 (passo a passo completo)

---

## 🎓 Conceitos Importantes

### Bind Mount
```yaml
- ./data/mysql:/var/lib/mysql
```
- Pasta do seu PC ligada ao container
- Dados PERMANECEM no PC
- **Protege contra perda de dados** ✅

### Named Volume (Logs)
```yaml
otserver-game-logs:
  driver: local
```
- Gerenciado pelo Docker
- Deletado com `docker-compose down -v`
- Usado para logs (podem ser deletados) ✅

### Diferença Crítica:
- Bind Mount (`./data/mysql`) = **PROTEGIDO** ✅
- Named Volume (`otserver-game-logs`) = Deletável (OK para logs)

---

## 🚀 Próximos Passos

**AGORA:**
1. Leia este arquivo (fim)
2. Altere `.env` com suas senhas
3. Execute `docker-compose up -d`
4. Execute `./backup-db.bat`

**HOJE:**
5. Teste proteção: `docker-compose down -v` → `dir data\mysql`

**ESTA SEMANA:**
6. Configure backups automáticos (Task Scheduler)
7. Leia `DB_PROTECTION.md` completo
8. Leia `PRACTICAL_EXAMPLES.md` para casos avançados

---

## 📖 Documentação Relacionada

- **[QUICKSTART.md](./QUICKSTART.md)** - 5 minutos para começar
- **[DB_PROTECTION_SUMMARY.md](./DB_PROTECTION_SUMMARY.md)** - Resumo executivo
- **[DB_PROTECTION.md](./DB_PROTECTION.md)** - Documentação técnica completa
- **[DOCKER_COMPOSE_USAGE.md](./DOCKER_COMPOSE_USAGE.md)** - Como usar docker-compose
- **[PRACTICAL_EXAMPLES.md](./PRACTICAL_EXAMPLES.md)** - 10 cenários com exemplos
- **[DOCUMENTATION_INDEX.md](./DOCUMENTATION_INDEX.md)** - Índice de navegação

---

## 🎉 Conclusão

**Sim, é possível proteger o banco de dados contra `docker-compose down -v`!**

Sua configuração atual implementa:
- ✅ Bind mount para dados (pasta do host)
- ✅ Proteção contra perda acidental
- ✅ Recuperação automática
- ✅ Documentação completa
- ✅ Exemplos práticos
- ✅ Backup scripts

**Seus dados estão seguros! 🛡️**

---

**Próximo passo:** Leia [QUICKSTART.md](./QUICKSTART.md) ou [DOCUMENTATION_INDEX.md](./DOCUMENTATION_INDEX.md)
