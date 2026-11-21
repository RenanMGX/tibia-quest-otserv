# ✅ PRÉ-INICIALIZAÇÃO - CHECKLIST FINAL

Execute este checklist antes de iniciar o servidor.

## 🔍 Verificação de Ambiente

- [ ] **Docker instalado**
  ```bash
  docker --version
  # Esperado: Docker version 20.10+
  ```

- [ ] **Docker Compose instalado**
  ```bash
  docker-compose --version
  # Esperado: Docker Compose version 1.29+
  ```

- [ ] **Docker daemon rodando**
  ```bash
  docker ps
  # Não deve dar erro de conexão
  ```

- [ ] **RAM disponível**
  - Mínimo: 4GB
  - Recomendado: 8GB+
  - Verifique em: Configurações do Docker

- [ ] **Espaço em disco**
  ```bash
  df -h C:\
  # Necessário: 10GB mínimo
  ```

---

## 📁 Verificação de Arquivos

- [ ] **Arquivo docker-compose.yml existe**
  ```bash
  Test-Path "C:\OTServer\OtServer\docker-compose.yml"
  ```

- [ ] **.env configurado**
  ```bash
  Test-Path "C:\OTServer\OtServer\.env"
  cat C:\OTServer\OtServer\.env
  ```

- [ ] **Diretórios necessários existem**
  ```bash
  Test-Path "C:\OTServer\OtServer\sources"
  Test-Path "C:\OTServer\OtServer\server"
  Test-Path "C:\OTServer\OtServer\web_site"
  ```

- [ ] **Scripts de inicialização existem**
  ```bash
  Test-Path "C:\OTServer\OtServer\docker\game\entrypoint.sh"
  Test-Path "C:\OTServer\OtServer\docker\web\entrypoint.sh"
  ```

---

## 🔧 Verificação de Configuração

- [ ] **Validar docker-compose.yml**
  ```bash
  cd C:\OTServer\OtServer
  docker-compose config
  # Não deve dar erros de YAML
  ```

- [ ] **Verificar variáveis .env**
  ```bash
  # Verificar conteúdo:
  MYSQL_ROOT_PASSWORD=deluxe50
  MYSQL_USER=root
  MYSQL_DATABASE=otserv
  GAME_LOGIN_PORT=7171
  WEB_PORT=80
  ```

- [ ] **Portas disponíveis**
  ```powershell
  netstat -ano | findstr ":7171"
  netstat -ano | findstr ":7172"
  netstat -ano | findstr ":3306"
  netstat -ano | findstr ":80"
  # Não deve retornar resultados se estão livres
  ```

---

## 🏗️ Verificação de Compilação

- [ ] **Código-fonte C++ presente**
  ```bash
  dir C:\OTServer\OtServer\sources\src\*.cpp | wc -l
  # Esperado: ~81 arquivos
  ```

- [ ] **CMakeLists.txt válido**
  ```bash
  Test-Path "C:\OTServer\OtServer\sources\CMakeLists.txt"
  ```

- [ ] **Schema SQL presente**
  ```bash
  Test-Path "C:\OTServer\OtServer\server\database_otserv.sql"
  Test-Path "C:\OTServer\OtServer\sources\schema.sql"
  ```

---

## 🗄️ Verificação de Banco de Dados

- [ ] **Script de inicialização do banco**
  ```bash
  Test-Path "C:\OTServer\OtServer\server\database_otserv.sql"
  # Arquivo deve ter ~489KB
  ```

- [ ] **Configuração MySQL (my.cnf)**
  ```bash
  Test-Path "C:\OTServer\OtServer\docker\mysql\my.cnf"
  ```

---

## 🌐 Verificação de Website

- [ ] **Arquivos do website existem**
  ```bash
  dir C:\OTServer\OtServer\web_site\*.php | wc -l
  # Esperado: > 10 arquivos
  ```

- [ ] **Config PHP customizado**
  ```bash
  Test-Path "C:\OTServer\OtServer\docker\web\config.php"
  ```

- [ ] **Nginx configurado**
  ```bash
  Test-Path "C:\OTServer\OtServer\docker\web\nginx.conf"
  ```

---

## 📋 Verificação Final

- [ ] **Executar validação pré-voo**
  ```bash
  cd C:\OTServer\OtServer
  bash check-setup.sh
  # Esperado: Todos os testes passarem
  ```

- [ ] **Validar com make**
  ```bash
  make validate
  # Esperado: "✓ Configuration is valid"
  ```

- [ ] **Verificar permissões**
  ```bash
  # Arquivos não devem estar protegidos/read-only
  dir -Attributes C:\OTServer\OtServer\*.yml
  dir -Attributes C:\OTServer\OtServer\.env
  ```

---

## 🚀 Pronto para Iniciar

Depois de completar o checklist acima, execute:

```bash
cd C:\OTServer\OtServer
make quickstart
```

Este comando:
1. ✅ Valida configuração
2. ✅ Build de imagens
3. ✅ Inicia containers
4. ✅ Inicializa banco de dados
5. ✅ Exibe status final

---

## ⏱️ Tempos Esperados

| Etapa | Tempo |
|-------|-------|
| Validação | <1s |
| Build game server | 5-10 min |
| Build website | 1-2 min |
| Build DB | <1s |
| Inicialização containers | 5-15s |
| DB pronto | 10-15s |
| Website pronto | 5s |
| **Total** | **15-30 min** |

---

## 🆘 Se Algo Falhar

### Erro: "Cannot connect to Docker"
```bash
# Certifique-se que Docker está rodando
# Windows: Inicie Docker Desktop
# Linux: sudo systemctl start docker
```

### Erro: "Port already in use"
```bash
# Mude as portas em .env e reinicie
# GAME_LOGIN_PORT=7271
# GAME_PROTOCOL_PORT=7272
# WEB_PORT=8080
```

### Erro: "Validation failed"
```bash
# Verifique docker-compose.yml
docker-compose config

# Verifique .env
cat .env
```

### Erro: "Build failed"
```bash
# Veja logs detalhados
docker-compose build --no-cache

# Se persistir, limpe e recomeça
make destroy
make quickstart
```

---

## 📞 Suporte

Se encontrar problemas:

1. Verifique os logs: `make logs`
2. Teste saúde: `make test`
3. Consulte README.DOCKER
4. Veja troubleshooting: `make help | grep -i trouble`

---

## ✨ Próximo Passo

```bash
make quickstart
```

Depois acesse:
- 🎮 Game: `localhost:7171`
- 🌐 Web: `http://localhost`
- 🗄️ DB: `localhost:3306`

---

**Checklist Completo?** 
👉 Execute: `make quickstart`

**Alguma dúvida?** 
👉 Leia: `README.DOCKER`
