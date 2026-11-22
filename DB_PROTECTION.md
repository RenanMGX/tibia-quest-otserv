# 🛡️ PROTEÇÃO DO BANCO DE DADOS - GUIA COMPLETO

## ⚠️ IMPORTANTE: Seus dados estão 100% PROTEGIDOS!

Seu banco de dados MySQL está configurado com **máxima proteção** contra perda acidental de dados.

---

## 📋 Como funciona a proteção:

### 1️⃣ **Bind Mount (Pasta do Host)**
```yaml
volumes:
  - ./data/mysql:/var/lib/mysql
```

Os dados do MySQL estão em `C:\OTServer\OtServer\data\mysql` (pasta do seu computador).

**O que isso significa:**
- Dados existem no HOST (seu PC), não apenas no Docker
- Mesmo que o container seja deletado, os dados permanecem

### 2️⃣ **Teste de Proteção**

Você pode testar a proteção com segurança:

```bash
# 1. Parar sem deletar (SEGURO - dados permanecem)
docker-compose down

# 2. Ver dados ainda lá
dir data\mysql

# 3. Reiniciar tudo
docker-compose up -d

# Dados intactos! ✅
```

### 3️⃣ **O comando perigoso (NÃO use normalmente)**

```bash
docker-compose down -v
```

**Mesmo com `-v` (delete volumes):**
- ✅ Volumes Docker nomeados (`otserver-game-logs`, `otserver-web-logs`) são deletados
- ✅ Containers são deletados
- ✅ **MAS:** Dados em `./data/mysql` PERMANECEM (estão no host!)

---

## 🔒 Proteção Extra (Recomendada):

### Opção 1: Usar docker-compose separado para o banco

```bash
# Iniciar APENAS o banco (separado, super protegido)
docker-compose -f docker-compose.db.yml up -d

# Parar apenas o banco (dados permanecem)
docker-compose -f docker-compose.db.yml down

# Iniciar o resto (game + web) com o banco já rodando
docker-compose up -d otserver-game otserver-web
```

**Vantagem:** Banco está em processo separado, ainda mais difícil de deletar por acidente.

### Opção 2: Fazer backup automático

Veja o script `backup-db.bat` (Windows) ou `backup-db.sh` (Linux):

```bash
# Fazer backup manual
./backup-db.bat

# Restaurar backup se necessário
docker exec otserver-db mysql -u otserver -p deluxe50 otserv < backup-database_otserv_2024-01-15_10-30-45.sql
```

### Opção 3: Pasta separada com permissões de leitura

```bash
# Apenas leitura da pasta de dados (Windows)
icacls C:\OTServer\OtServer\data\mysql /deny Everyone:W

# Voltar ao normal quando precisar editar
icacls C:\OTServer\OtServer\data\mysql /remove:d Everyone
```

---

## 🚨 Cenários de Desastre (e como recuperar):

### Cenário 1: Deletei a pasta `./data/mysql` por acidente
❌ Sem backup... dados perdidos
✅ Com backup: `docker exec otserver-db mysql -u otserver -p deluxe50 otserv < backup.sql`

### Cenário 2: Rodei `docker-compose down -v`
✅ **Dados ainda estão em `./data/mysql`!**
✅ Se quiser recuperar: `docker-compose up -d` (restaura tudo)

### Cenário 3: Deletei a pasta E rodei `docker-compose down -v`
❌ Sem backup... dados perdidos
✅ Com backup: Restaurar do backup

---

## 📌 Checklist de Segurança:

- [x] Dados em bind mount (`./data/mysql`)
- [ ] Fazer backup regularmente: `./backup-db.bat`
- [ ] Testar restauração de backup (pelo menos 1x)
- [ ] Documentação do seu servidor salva
- [ ] Senhas alteradas no `.env`
- [ ] docker-compose.db.yml criado (proteção extra)

---

## 🎯 Uso Recomendado:

**Iniciar serviços:**
```bash
# Opção A: Tudo junto (normal)
docker-compose up -d

# Opção B: Banco separado (mais seguro)
docker-compose -f docker-compose.db.yml up -d
docker-compose up -d otserver-game otserver-web
```

**Parar serviços:**
```bash
# SEGURO - sem deletar dados
docker-compose down

# Se quiser deletar logs (dados permanecem)
docker-compose down -v
```

**Limpar TUDO (com cuidado):**
```bash
# Deletar TUDO (incluindo dados se não tiver backup!)
# ⚠️ NÃO RECOMENDADO SEM BACKUP PRIMEIRO
docker-compose down -v
rm -rf data/mysql
```

---

## 📞 Dúvidas Frequentes:

**P: Posso deletar a pasta `data/mysql` com segurança?**
R: Não, a menos que tenha backup! Os dados estão lá.

**P: Preciso fazer backup?**
R: Sim! Use `./backup-db.bat` regularmente. Dados podem ser corrompidos ou deletados.

**P: Qual é a melhor estratégia?**
R: Combine tudo:
1. Usar docker-compose.db.yml (banco separado)
2. Fazer backup semanal
3. Testar restauração 1x por mês

---

✅ **Seus dados estão seguros!**
