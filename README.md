# OTServer

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED)
![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1)

Servidor Open Tibia completo com servidor de jogo, website em PHP e banco MySQL, executados com Docker Compose.

## Componentes

| Componente | Porta padrão | Descrição |
|---|---:|---|
| Website | 80 / 443 | Interface web em PHP + Nginx |
| Login do jogo | 7171 | Entrada de contas e seleção de personagem |
| Protocolo do jogo | 7172 | Comunicação principal do cliente |
| Status / Live Cast | 7171 / 7173 | Status e transmissão ao vivo |
| MySQL | 3306 | Banco de dados e persistência |
| phpMyAdmin | 8080 | Interface web do MySQL (vinculada a `127.0.0.1`) |

## Requisitos

- Docker Desktop ou Docker Engine
- Docker Compose
- Git
- PowerShell no Windows, para inicializar o `.env` com o script do projeto

## Deploy em VPS (Primeira Vez - Ordem dos Comandos do Makefile)

Siga esta ordem exata ao subir o servidor em uma VPS Linux (Ubuntu/Debian) pela primeira vez usando o `Makefile`:

1. **Instalar Git, Make e Docker (se a VPS estiver limpa):**

```bash
sudo apt-get update && sudo apt-get install -y git make curl
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker $USER
newgrp docker
```

2. **Clonar o repositório na branch `otserv-11.71`:**

```bash
git clone -b otserv-11.71 https://github.com/RenanMGX/otserv_project.git
cd otserv_project
```

3. **Gerar o `.env` e configurar domínio/IP público e credenciais:**

```bash
make env-init
nano .env
```

Ajuste no `.env` pelo menos:
- `GAME_PUBLIC_HOST`: IP público ou domínio da VPS (usado também para gerar o cliente);
- `GAME_URL`: URL completa do site (ex: `https://seudominio.com`);
- `ADMIN_OWNER_ACCOUNT_NAME`, `ADMIN_TYPE`: credenciais do administrador;
- `COMPOSE_PROJECT_NAME=otserver-1171`.

4. **(Opcional) Detectar Traefik externo na VPS, se houver:**

```bash
make traefik-detect
```

5. **Garantir a pasta isolada do banco desta branch e validar o Compose:**

```bash
mkdir -p data/mysql_1171
make validate
```

6. **Abrir apenas as portas necessárias no firewall (nunca exponha `3306`):**

```bash
sudo ufw allow 22,80,443,7171,7172,7173/tcp
sudo ufw enable
```

7. **Compilar e subir os containers na ordem do Makefile:**

```bash
make deploy-vps
```

*(Ou use `make build-up` para compilar e subir todos os serviços diretamente, ou `make quickstart`.)*

8. **Verificar status, saúde e logs do servidor:**

```bash
make status
make test
make logs-game
```

9. **Criar a conta administrativa (GOD):**

```bash
docker compose exec otserver-game admin create godadmin "SenhaForteAqui" admin@seudominio.com
```

> **Alternando entre branches (`otserv-10.98` e `otserv-11.71`):** esta branch usa o projeto `otserver-1171` e salva o banco em `data/mysql_1171/` (não versionado no Git), sem conflitar com `data/mysql/` da branch `10.98`. Antes de trocar de branch com `git checkout`, execute `make down`.

## Inicio rapido (Local)

Windows:

```powershell
git clone https://github.com/RenanMGX/otserv_project.git
cd otserv_project
.\scripts\init-env.ps1
docker compose up --build -d
docker compose ps
```

Linux/macOS:

```bash
git clone https://github.com/RenanMGX/otserv_project.git
cd otserv_project
make env-init
docker compose up --build -d
docker compose ps
```

O script `scripts/init-env.ps1` cria o `.env` a partir do modelo e substitui os valores marcados para uso local por senhas aleatorias.

## Acessos

- Website: `http://localhost`
- Servidor de jogo: `localhost:7171`
- Protocolo do jogo: `localhost:7172`
- MySQL: `localhost:3306`
- phpMyAdmin: `http://localhost:8080/index.php` (ou `http://127.0.0.1:8080/index.php`)

Nunca exponha portas administrativas ou o banco diretamente na internet sem firewall, autenticação forte e revisão de segurança.

## Configuracao

Todas as configuracoes publicaveis ficam em `.env.example`. Copie esse modelo para `.env` e altere somente seus valores locais.

```powershell
Copy-Item .env.example .env
notepad .env
```

O arquivo `.env` contem credenciais e esta ignorado pelo Git. Nunca coloque senhas reais em `.env.example`, commits, logs ou issues.

Configuracoes principais:

- `MYSQL_*`: credenciais e nome do banco;
- `GAME_*`: nome, portas, rates, mundo e regras de jogo;
- `WEB_*`: portas e configuracoes HTTP/HTTPS;
- `PHPMYADMIN_PORT`: porta local do phpMyAdmin (padrao `8080`, vinculada a `127.0.0.1`);
- `SMTP_*`: envio de email;
- `MAIL_ADDRESS` e `GAME_OWNER_*`: dados publicos do servidor;
- `PAGSEGURO_*`, `PAYPAL_*`, `ZAYPAY_*` e `CONTEUDOPAGO_*`: integracoes de pagamento opcionais.

Reinicie os containers depois de alterar variaveis:

```bash
docker compose up -d --build
```

## Comandos uteis

O projeto inclui um `Makefile` para ambientes com `make`:

```bash
make env-init
make validate
make up
make status
make logs
make db-backup
make db-restore BACKUP=otserver-backup.sql
make down
```

No Linux, o Makefile detecta automaticamente Docker Compose V2 (`docker compose`) ou
Docker Compose V1 (`docker-compose`). Execute `make env-init` antes dos demais comandos
para criar o arquivo `.env` usado pelo Docker Compose.

Equivalentes diretos com Docker Compose:

```bash
docker compose config
docker compose ps
docker compose logs -f
docker compose logs -f otserver-game
docker compose logs -f otserver-web
docker compose logs -f otserver-db
docker compose restart otserver-game
docker compose exec otserver-db mysql -u root -p otserv
```

## Administracao

Use o CLI administrativo do container em vez de editar o banco manualmente:

```bash
docker compose exec otserver-game admin create godadmin "SenhaForte..." admin@example.com
docker compose exec otserver-game admin list
docker compose exec otserver-game admin info godadmin
docker compose exec otserver-game admin change-password godadmin "NovaSenhaForte..."
docker compose exec otserver-game admin delete godadmin
docker compose exec otserver-game admin help
```

O grupo de super administrador usa `ADMIN_TYPE=9999`. Altere a senha imediatamente e nao compartilhe credenciais de producao.

### Usuarios do phpMyAdmin (`pma-user`)

Para criar, alterar senha ou apagar usuarios que acessam o phpMyAdmin, use o comando `pma-user` no terminal Linux do container `otserver-1171-phpmyadmin` (ou via `docker compose exec`):

```bash
# Entrar no terminal do container do phpMyAdmin
docker compose exec otserver-phpmyadmin bash

# Dentro do container (ou prefixando com: docker compose exec otserver-phpmyadmin ...)
pma-user create novo_user "SenhaForte123"          # acesso ao banco otserv (padrao)
pma-user create admin_pma "SenhaForte123" admin     # acesso total a todos os bancos
pma-user create leitor "SenhaForte123" readonly     # somente leitura no banco otserv
pma-user change-password novo_user "NovaSenha456"   # alterar senha
pma-user delete novo_user                           # apagar usuario
pma-user list                                       # listar usuarios
pma-user info novo_user                             # ver permissoes
pma-user help                                       # ajuda
```

## Backup e restauracao

O banco MySQL desta branch (`otserv-11.71`) usa uma pasta bind-mounted isolada em `data/mysql_1171`. Scripts de backup para Windows e Linux/macOS tambem estao incluidos:

```bash
# Linux/macOS
./backup-db.sh

# Windows
.\backup-db.bat
```

Os arquivos gerados ficam no diretório `backups/`, que nao deve ser commitado.

O Makefile oferece uma restauracao basica:

```bash
make db-restore BACKUP=otserver-backup.sql
```

Sempre confirme o arquivo de backup e mantenha uma copia externa antes de restaurar ou executar qualquer reset.

## Desenvolvimento

Website:

- Codigo PHP: `web_site/`
- Configuracao do Nginx: `docker/web/nginx.conf`
- Configuracao PHP: `docker/web/php.ini`

Servidor de jogo:

- Codigo C++: `sources/src/`
- Dados e scripts: `server/data/`
- Template gerado: `docker/game/config.lua.template`

Atualize somente arquivos-fonte e variaveis de ambiente. Nao commite bancos, logs, cache, executaveis, certificados ou backups locais.

## Troubleshooting

### Banco nao inicializa

```bash
docker compose logs otserver-db
docker compose restart otserver-db
docker compose ps
```

Nao use `docker compose down -v` ou remova `data/mysql_1171` sem confirmar um backup. Esses comandos podem apagar dados persistentes.

### Game server nao responde

```bash
docker compose logs -f otserver-game
docker compose restart otserver-game
docker compose exec otserver-game nc -zv localhost 7171
```

### Website nao responde

```bash
docker compose logs -f otserver-web
docker compose restart otserver-web
```

## Seguranca

Consulte [SECURITY.md](docs/SECURITY.md) antes de divulgar vulnerabilidades. Nunca publique senhas, tokens, dump do banco ou dados pessoais em issues publicas.

## Contribuindo

Relatos e contribuicoes sao bem-vindos. Leia [CONTRIBUTING.md](docs/CONTRIBUTING.md), siga [CODE_OF_CONDUCT.md](docs/CODE_OF_CONDUCT.md) e use [SUPPORT.md](docs/SUPPORT.md) para solicitar ajuda.

## Licenca

Este projeto esta licenciado sob a licenca [MIT](LICENSE).

O projeto incorpora ou depende de componentes de terceiros que podem possuir licencas diferentes. Consulte os respectivos autores e avisos antes da redistribuicao.

teste do block