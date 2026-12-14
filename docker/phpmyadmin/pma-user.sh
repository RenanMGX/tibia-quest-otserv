#!/bin/bash
################################################################################
# phpMyAdmin User CLI - Gerenciamento simples de usuarios do phpMyAdmin/MySQL
# Uso dentro do container: pma-user <comando>
# Uso pelo host:          docker exec -it otserver-1171-phpmyadmin pma-user <comando>
################################################################################

set -u

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

MYSQL_HOST="${MYSQL_HOST:-otserver-db}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
MYSQL_DATABASE="${MYSQL_DATABASE:-otserv}"
MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-}"

log_info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_error()   { echo -e "${RED}[ERRO]${NC} $1" >&2; }
log_warn()    { echo -e "${YELLOW}[AVISO]${NC} $1"; }

validate_username() {
    local user="$1"
    if ! [[ "$user" =~ ^[a-zA-Z0-9_.-]{1,32}$ ]]; then
        log_error "Nome de usuario invalido. Use apenas letras, numeros, _, . ou - (1 a 32 caracteres)."
        return 1
    fi
    return 0
}

check_env() {
    if [ -z "$MYSQL_ROOT_PASSWORD" ]; then
        log_error "MYSQL_ROOT_PASSWORD nao definido no ambiente do container."
        return 1
    fi
    return 0
}

run_php() {
    local code="$1"
    shift
    PMA_DB_HOST="$MYSQL_HOST" \
    PMA_DB_PORT="$MYSQL_PORT" \
    PMA_DB_NAME="$MYSQL_DATABASE" \
    PMA_ROOT_PASS="$MYSQL_ROOT_PASSWORD" \
    php -r "$code" -- "$@"
}

cmd_create() {
    local user="${1:-}"
    local pass="${2:-}"
    local role="${3:-otserv}"

    if [ -z "$user" ] || [ -z "$pass" ]; then
        log_error "Uso: pma-user create <usuario> <senha> [otserv|admin|readonly]"
        return 1
    fi

    validate_username "$user" || return 1
    check_env || return 1

    if [ ${#pass} -lt 6 ]; then
        log_error "Senha muito curta! Minimo de 6 caracteres."
        return 1
    fi

    case "$role" in
        otserv|admin|readonly) ;;
        *)
            log_error "Nivel invalido: '$role'. Use: otserv, admin ou readonly."
            return 1
            ;;
    esac

    run_php '
        $mysqli = @new mysqli(getenv("PMA_DB_HOST"), "root", getenv("PMA_ROOT_PASS"), "", (int)getenv("PMA_DB_PORT"));
        if ($mysqli->connect_errno) {
            fwrite(STDERR, "Falha ao conectar no MySQL: " . $mysqli->connect_error . "\n");
            exit(2);
        }
        $user = $argv[1];
        $pass = $argv[2];
        $role = $argv[3];
        $db   = $mysqli->real_escape_string(getenv("PMA_DB_NAME"));

        $stmt = $mysqli->prepare("SELECT COUNT(*) FROM mysql.user WHERE user = ? AND host = \"%\"");
        $stmt->bind_param("s", $user);
        $stmt->execute();
        $stmt->bind_result($count);
        $stmt->fetch();
        $stmt->close();

        if ($count > 0) {
            fwrite(STDERR, "EXISTS\n");
            exit(3);
        }

        $u = $mysqli->real_escape_string($user);
        $p = $mysqli->real_escape_string($pass);

        if (!$mysqli->query("CREATE USER \"$u\"@\"%\" IDENTIFIED BY \"$p\"")) {
            fwrite(STDERR, $mysqli->error . "\n");
            exit(4);
        }

        if ($role === "admin") {
            $grant = "GRANT ALL PRIVILEGES ON *.* TO \"$u\"@\"%\" WITH GRANT OPTION";
        } elseif ($role === "readonly") {
            $grant = "GRANT SELECT ON `$db`.* TO \"$u\"@\"%\"";
        } else {
            $grant = "GRANT ALL PRIVILEGES ON `$db`.* TO \"$u\"@\"%\"";
        }

        if (!$mysqli->query($grant)) {
            $mysqli->query("DROP USER IF EXISTS \"$u\"@\"%\"");
            fwrite(STDERR, $mysqli->error . "\n");
            exit(5);
        }
        $mysqli->query("FLUSH PRIVILEGES");
    ' "$user" "$pass" "$role"

    local rc=$?
    if [ $rc -eq 3 ]; then
        log_error "Usuario '$user' ja existe!"
        return 1
    elif [ $rc -ne 0 ]; then
        log_error "Falha ao criar usuario '$user'."
        return 1
    fi

    log_success "Usuario '$user' criado com permissao '$role'!"
    log_info "Agora voce pode fazer login no phpMyAdmin com usuario '$user'."
}

cmd_change_password() {
    local user="${1:-}"
    local pass="${2:-}"

    if [ -z "$user" ] || [ -z "$pass" ]; then
        log_error "Uso: pma-user change-password <usuario> <nova_senha>"
        return 1
    fi

    validate_username "$user" || return 1
    check_env || return 1

    if [ ${#pass} -lt 6 ]; then
        log_error "Senha muito curta! Minimo de 6 caracteres."
        return 1
    fi

    run_php '
        $mysqli = @new mysqli(getenv("PMA_DB_HOST"), "root", getenv("PMA_ROOT_PASS"), "", (int)getenv("PMA_DB_PORT"));
        if ($mysqli->connect_errno) {
            fwrite(STDERR, "Falha ao conectar no MySQL: " . $mysqli->connect_error . "\n");
            exit(2);
        }
        $user = $argv[1];
        $pass = $argv[2];

        $stmt = $mysqli->prepare("SELECT COUNT(*) FROM mysql.user WHERE user = ? AND host = \"%\"");
        $stmt->bind_param("s", $user);
        $stmt->execute();
        $stmt->bind_result($count);
        $stmt->fetch();
        $stmt->close();

        if ($count === 0) {
            exit(3);
        }

        $u = $mysqli->real_escape_string($user);
        $p = $mysqli->real_escape_string($pass);

        if (!$mysqli->query("ALTER USER \"$u\"@\"%\" IDENTIFIED BY \"$p\"")) {
            fwrite(STDERR, $mysqli->error . "\n");
            exit(4);
        }
        $mysqli->query("FLUSH PRIVILEGES");
    ' "$user" "$pass"

    local rc=$?
    if [ $rc -eq 3 ]; then
        log_error "Usuario '$user' (host '%') nao encontrado!"
        return 1
    elif [ $rc -ne 0 ]; then
        log_error "Falha ao alterar senha de '$user'."
        return 1
    fi

    log_success "Senha do usuario '$user' alterada com sucesso!"
}

cmd_delete() {
    local user="${1:-}"

    if [ -z "$user" ]; then
        log_error "Uso: pma-user delete <usuario>"
        return 1
    fi

    validate_username "$user" || return 1
    check_env || return 1

    if [ "$user" = "root" ]; then
        log_error "Nao e permitido apagar o usuario 'root'!"
        return 1
    fi

    run_php '
        $mysqli = @new mysqli(getenv("PMA_DB_HOST"), "root", getenv("PMA_ROOT_PASS"), "", (int)getenv("PMA_DB_PORT"));
        if ($mysqli->connect_errno) {
            fwrite(STDERR, "Falha ao conectar no MySQL: " . $mysqli->connect_error . "\n");
            exit(2);
        }
        $user = $argv[1];

        $stmt = $mysqli->prepare("SELECT COUNT(*) FROM mysql.user WHERE user = ? AND host = \"%\"");
        $stmt->bind_param("s", $user);
        $stmt->execute();
        $stmt->bind_result($count);
        $stmt->fetch();
        $stmt->close();

        if ($count === 0) {
            exit(3);
        }

        $u = $mysqli->real_escape_string($user);
        if (!$mysqli->query("DROP USER \"$u\"@\"%\"")) {
            fwrite(STDERR, $mysqli->error . "\n");
            exit(4);
        }
        $mysqli->query("FLUSH PRIVILEGES");
    ' "$user"

    local rc=$?
    if [ $rc -eq 3 ]; then
        log_error "Usuario '$user' (host '%') nao encontrado!"
        return 1
    elif [ $rc -ne 0 ]; then
        log_error "Falha ao apagar usuario '$user'."
        return 1
    fi

    log_success "Usuario '$user' apagado com sucesso!"
}

cmd_list() {
    check_env || return 1
    run_php '
        $mysqli = @new mysqli(getenv("PMA_DB_HOST"), "root", getenv("PMA_ROOT_PASS"), "", (int)getenv("PMA_DB_PORT"));
        if ($mysqli->connect_errno) {
            fwrite(STDERR, "Falha ao conectar no MySQL: " . $mysqli->connect_error . "\n");
            exit(2);
        }
        $res = $mysqli->query("SELECT user, host, account_locked FROM mysql.user WHERE user NOT LIKE \"mysql.%\" ORDER BY user");
        printf("%-24s %-15s %-10s\n", "USUARIO", "HOST", "BLOQUEADO");
        printf("%-24s %-15s %-10s\n", str_repeat("-", 24), str_repeat("-", 15), str_repeat("-", 10));
        while ($row = $res->fetch_assoc()) {
            printf("%-24s %-15s %-10s\n", $row["user"], $row["host"], $row["account_locked"]);
        }
    '
}

cmd_info() {
    local user="${1:-}"
    if [ -z "$user" ]; then
        log_error "Uso: pma-user info <usuario>"
        return 1
    fi
    validate_username "$user" || return 1
    check_env || return 1

    run_php '
        $mysqli = @new mysqli(getenv("PMA_DB_HOST"), "root", getenv("PMA_ROOT_PASS"), "", (int)getenv("PMA_DB_PORT"));
        if ($mysqli->connect_errno) {
            fwrite(STDERR, "Falha ao conectar no MySQL: " . $mysqli->connect_error . "\n");
            exit(2);
        }
        $u = $mysqli->real_escape_string($argv[1]);
        $res = @$mysqli->query("SHOW GRANTS FOR \"$u\"@\"%\"");
        if (!$res) {
            fwrite(STDERR, "Usuario nao encontrado (host \"%\").\n");
            exit(3);
        }
        while ($row = $res->fetch_row()) {
            echo $row[0] . "\n";
        }
    ' "$user"
}

cmd_help() {
    cat <<EOF
phpMyAdmin User CLI (pma-user)

Comandos disponiveis:
  pma-user create <usuario> <senha> [otserv|admin|readonly]
      Cria um usuario para acessar o phpMyAdmin.
      Niveis:
        otserv   - Acesso total apenas ao banco '$MYSQL_DATABASE' (padrao)
        admin    - Acesso total a todos os bancos
        readonly - Apenas leitura no banco '$MYSQL_DATABASE'

  pma-user change-password <usuario> <nova_senha>
      Altera a senha de um usuario existente.

  pma-user delete <usuario>
      Apaga um usuario existente.

  pma-user list
      Lista todos os usuarios do banco.

  pma-user info <usuario>
      Mostra as permissoes de um usuario.

  pma-user help
      Exibe esta ajuda.
EOF
}

case "${1:-help}" in
    create)          shift; cmd_create "$@" ;;
    change-password) shift; cmd_change_password "$@" ;;
    delete)          shift; cmd_delete "$@" ;;
    list)            cmd_list ;;
    info)            shift; cmd_info "$@" ;;
    help|-h|--help)  cmd_help ;;
    *)
        log_error "Comando desconhecido: '$1'"
        cmd_help
        exit 1
        ;;
esac
