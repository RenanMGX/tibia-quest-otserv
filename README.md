# OTServer - Open Tibia Server

Servidor Tibia Open Source com suporte a Docker, configuração fácil e gerenciamento via CLI.

## 📋 Índice

- [Instalação Rápida](#instalação-rápida)
- [Gerenciamento de Admin via Docker](#gerenciamento-de-admin-via-docker)
- [Comandos Docker](#comandos-docker)
- [Segurança](#segurança)
- [Configuração](#configuração)
- [Suporte e Contribuição](#suporte-e-contribuição)

---

## 🚀 Instalação Rápida

### Pré-requisitos

- Docker e Docker Compose instalados
- Git
- Bash (Linux/Mac) ou PowerShell (Windows)

### Setup Inicial

```bash
# 1. Clone o repositório
git clone https://github.com/RenanMGX/otserv_project.git
cd otserv_project

# 2. Configure as variáveis de ambiente
cp .env.example .env
# Edite o arquivo .env com suas preferências

# 3. Inicie os serviços
docker-compose up -d

# 4. Aguarde a inicialização (verifique com)
docker-compose logs -f otserver-db
```

Pronto! Seu servidor OTServer está rodando.

---

## 🔐 Gerenciamento de Admin via Docker

Gerencie contas de administrador usando comandos simples direto no terminal Docker.

### ⚡ Uso Rápido (MAIS SIMPLES!)

```bash
# Criar admin
docker exec otserver-game admin create godadmin "P@ssw0rd123!" admin@example.com

# Listar admins
docker exec otserver-game admin list

# Alterar senha
docker exec otserver-game admin change-password godadmin "NovaSenha456!"

# Deletar admin
docker exec otserver-game admin delete godadmin

# Ver informações
docker exec otserver-game admin info godadmin

# Ver ajuda
docker exec otserver-game admin help
```

### 🖥️ OU Entre no Container e Execute Direto

```bash
# Entrar no container
docker exec -it otserver-game bash

# Dentro do container, use os comandos simples:
admin create godadmin "P@ssw0rd123!" admin@example.com
admin list
admin change-password godadmin "NovaSenha456!"
admin delete godadmin
admin info godadmin
```

### ⚙️ Variáveis de Ambiente

As variáveis estão definidas em `.env`:

```bash
MYSQL_HOST=otserver-db              # Host do MySQL
MYSQL_PORT=3306                     # Porta (padrão)
MYSQL_USER=otserver                 # Usuário
MYSQL_PASSWORD=deluxe50             # Senha (ALTERE!)
MYSQL_DATABASE=otserv               # Banco de dados

ADMIN_TYPE=5                         # Tipo de admin (não altere)
MIN_PASSWORD_LENGTH=10               # Comprimento mínimo de senha
```

---

## 📌 Referência de Comandos Rápida

**Todos os comandos funcionam assim:**

```bash
docker exec otserver-game admin <comando> [argumentos]
```

### ⚡ Comandos Básicos

```bash
# Criar admin
docker exec otserver-game admin create godadmin "P@ssw0rd123!" admin@example.com

# Listar admins
docker exec otserver-game admin list

# Ver informações
docker exec otserver-game admin info godadmin

# Alterar senha
docker exec otserver-game admin change-password godadmin "NovaSenha456!"

# Deletar admin
docker exec otserver-game admin delete godadmin

# Ver ajuda
docker exec otserver-game admin help
```

### 🖥️ OU Entre no Container

Se quiser executar vários comandos:

```bash
docker exec -it otserver-game bash

# Dentro do container:
admin create godadmin "P@ssw0rd123!" admin@example.com
admin list
admin info godadmin
admin change-password godadmin "NovaSenha456!"
admin delete godadmin
exit
```

### 📋 Requisitos

- **Nome**: 3-32 caracteres (apenas letras, números, underscore)
- **Senha**: Mínimo 10 caracteres, não pode conter o nome
- **Email**: Opcional

---

## 🔧 Comandos Avançados (SQL Direto)

Se preferir usar SQL diretamente:

### Criar Admin via MySQL direto

```bash
docker exec -i otserver-db mysql \
  -h otserver-db \
  -u otserver \
  -p"deluxe50" \
  otserv \
  -e "INSERT INTO accounts (name, password, type, email, creation) 
      VALUES ('admin', SHA1('senha123'), 5, 'admin@example.com', UNIX_TIMESTAMP());"
```

### Listar Admins

```bash
docker exec -i otserver-db mysql \
  -h otserver-db \
  -u otserver \
  -p"deluxe50" \
  otserv \
  -e "SELECT id, name, type, email FROM accounts WHERE type=5;"
```

### Alterar Senha (via SQL)

```bash
docker exec -i otserver-db mysql \
  -h otserver-db \
  -u otserver \
  -p"deluxe50" \
  otserv \
  -e "UPDATE accounts SET password=SHA1('nova_senha') WHERE name='admin' AND type=5;"
```

### Deletar Admin

```bash
docker exec -i otserver-db mysql \
  -h otserver-db \
  -u otserver \
  -p"deluxe50" \
  otserv \
  -e "DELETE FROM accounts WHERE id=1 AND type=5;"
```

---

## 🔒 Segurança

### 🛡️ Medidas Implementadas

1. **Validação de Entrada**
   - Nomes: 3-32 caracteres, apenas alfanuméricos e underscore
   - Senhas: Mínimo 10 caracteres, não podem conter o nome
   - Validação SQL para evitar injeção

2. **Hash de Senha**
   - Usa SHA1 (compatível com banco atual)
   - Futuro: Implementar bcrypt para maior segurança

3. **Auditoria**
   - Tabela `account_audit_log` registra todas as alterações
   - Rastreia: Criação, deleção, mudança de senha
   - Timestamps automáticos

4. **Proteção contra Brute Force**
   - Tabela `failed_login_attempts` monitora tentativas
   - Bloqueio automático após X falhas
   - Desbloqueio automático após timeout

5. **Logs de Segurança**
   - Todas as operações de admin são registradas
   - Mantém histórico por X dias (configurável)
   - Inclui IP de origem, timestamp, usuário que fez

### ⚠️ Boas Práticas

```bash
# ✅ RECOMENDADO

# 1. Use senhas fortes
./docker/scripts/admin-manage.sh create godadmin "P@ssw0rd!2024#Secure" admin@example.com

# 2. Altere senha padrão IMEDIATAMENTE após instalação
./docker/scripts/admin-manage.sh change-password admin "MinhaSenh@Forte123"

# 3. Use diferentes admins para diferentes funções
./docker/scripts/admin-manage.sh create admin_game "P@ssw0rd!Game123" game@example.com
./docker/scripts/admin-manage.sh create admin_web "P@ssw0rd!Web456" web@example.com

# 4. Revise logs regularmente
docker exec otserver-db mysql -u otserver -p"deluxe50" otserv \
  -e "SELECT * FROM account_audit_log ORDER BY performed_at DESC LIMIT 20;"

# ❌ NÃO RECOMENDADO

# Não use senhas simples
./docker/scripts/admin-manage.sh create admin 123456 admin@example.com

# Não exponha senhas em scripts ou logs
echo "password123" | ./docker/scripts/admin-manage.sh create admin

# Não compartilhe credenciais de admin
# Não commit .env com senhas reais no git
```

### 📋 Auditoria

Ver histórico de alterações:

```bash
# Ver últimas alterações
docker exec otserver-db mysql -u otserver -p"deluxe50" otserv \
  -e "SELECT * FROM v_recent_admin_audit;"

# Ver todas as ações de um admin específico
docker exec otserver-db mysql -u otserver -p"deluxe50" otserv \
  -e "SELECT * FROM account_audit_log WHERE account_name='godadmin' ORDER BY performed_at DESC;"

# Limpar logs antigos (manter últimos 90 dias)
docker exec otserver-db mysql -u otserver -p"deluxe50" otserv \
  -e "CALL cleanup_old_audit_logs(90);"
```

---

## ⚙️ Configuração

### Variáveis do Banco de Dados

Edite o arquivo `.env`:

```bash
MYSQL_HOST=otserver-db              # Host do MySQL
MYSQL_PORT=3306                     # Porta (padrão 3306)
MYSQL_USER=otserver                 # Usuário do MySQL
MYSQL_PASSWORD=deluxe50             # Senha (ALTERE!)
MYSQL_DATABASE=otserv               # Nome do banco
COMPOSE_PROJECT_NAME=otserver       # Nome do projeto Docker
```

### Configurações de Servidor

```bash
# Acesso ao servidor
GAME_IP=0.0.0.0
GAME_LOGIN_PORT=7171
GAME_PROTOCOL_PORT=7172

# Informações do servidor
GAME_SERVER_NAME=forgotten
GAME_MOTD=Bem vindo!
GAME_WORLD_TYPE=pvp
```

### Restart dos Serviços

```bash
# Restart de tudo
docker-compose restart

# Restart apenas do servidor de jogo
docker-compose restart otserver-game

# Restart apenas do banco
docker-compose restart otserver-db
```

---

## 🎮 Usar o Servidor

### Conectar com Cliente

1. Configure o client OTClient/OpenTibia
2. Adicione servidor customizado:
   - **IP**: localhost (ou IP do servidor)
   - **Porta de Login**: 7171
   - **Porta de Protocolo**: 7172

3. Use credenciais criadas:
   - **Conta**: Nome da conta criada
   - **Senha**: Senha definida

### Website

Acesso em: `http://localhost` (ou o IP/domínio do servidor)

---

## 📊 Logs e Debugging

### Ver logs do servidor de jogo

```bash
docker-compose logs -f otserver-game
```

### Ver logs do MySQL

```bash
docker-compose logs -f otserver-db
```

### Ver logs do website

```bash
docker-compose logs -f otserver-web
```

### Ver apenas últimas 50 linhas

```bash
docker-compose logs --tail 50 otserver-game
```

---

## 🆘 Troubleshooting

### Erro: "Não foi possível conectar ao banco de dados"

```bash
# Verifique se o container está rodando
docker ps | grep otserver-db

# Se não estiver, inicie
docker-compose up -d otserver-db

# Aguarde alguns segundos e tente novamente
docker-compose logs otserver-db
```

### Erro: "Conta já existe"

A conta com esse nome já foi criada. Use outro nome ou delete a existente:

```bash
./docker/scripts/admin-manage.sh delete nome_existente
```

### Senha não funciona no login

Verifique se foi usado o nome correto e se a senha foi alterada recentemente:

```bash
# Listar admins
./docker/scripts/admin-manage.sh list

# Ver info específica
./docker/scripts/admin-manage.sh info godadmin
```

### Database não inicializa

```bash
# Remova volumes antigos (CUIDADO - deletará dados!)
docker-compose down -v

# Recrie tudo
docker-compose up -d
```

---

## 📚 Documentação Adicional

- [SECURITY.md](./SECURITY.md) - Guia completo de segurança
- [docker-compose.yml](./docker-compose.yml) - Configuração do Docker
- [.env](./.env) - Variáveis de ambiente
- [docker/security-config.sql](./docker/security-config.sql) - Script de segurança

---

## 🤝 Suporte e Contribuição

### Reportar Bugs

1. Abra uma issue no GitHub
2. Descreva o problema detalhadamente
3. Inclua logs relevantes

### Contribuir

```bash
# 1. Fork o repositório
# 2. Crie uma branch
git checkout -b feature/sua-feature

# 3. Faça suas mudanças
# 4. Commit e push
git commit -am "Descreva suas mudanças"
git push origin feature/sua-feature

# 5. Abra um Pull Request
```

---

## 📄 Licença

Veja o arquivo [LICENSE](./LICENSE) para detalhes.

---

## 🙏 Agradecimentos

Obrigado à comunidade Open Tibia por tornar isso possível!

---

**Última atualização**: 2024
**Versão**: 1.0
