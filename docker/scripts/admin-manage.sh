#!/bin/bash

##############################################################################
# OTServer Admin Management Script
# Gerencia contas de admin via Docker
# 
# Uso:
#   ./admin-manage.sh create <name> <password> [email]
#   ./admin-manage.sh delete <name>
#   ./admin-manage.sh change-password <name> <new_password>
#   ./admin-manage.sh list
#   ./admin-manage.sh info <name>
##############################################################################

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Carrega variáveis do .env
if [ -f .env ]; then
    export $(cat .env | grep -E "^MYSQL|^COMPOSE_PROJECT" | xargs)
fi

# Valores padrão
MYSQL_HOST="${MYSQL_HOST:-otserver-db}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
MYSQL_USER="${MYSQL_USER:-otserver}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:-}"
MYSQL_DATABASE="${MYSQL_DATABASE:-otserv}"
ADMIN_TYPE="${ADMIN_TYPE:-9999}"
MIN_PASSWORD_LENGTH="${MIN_PASSWORD_LENGTH:-10}"

# ============================================================================
# Funções Auxiliares
# ============================================================================

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

log_error() {
    echo -e "${RED}[✗ ERRO]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

# Calcula SHA1 hash (compatível com banco de dados)
sha1_hash() {
    echo -n "$1" | sha1sum | awk '{print $1}'
}

# Valida força da senha
validate_password() {
    local password="$1"
    local name="$2"
    
    # Verifica comprimento mínimo
    if [ ${#password} -lt $MIN_PASSWORD_LENGTH ]; then
        log_error "Senha muito curta! Mínimo $MIN_PASSWORD_LENGTH caracteres"
        return 1
    fi
    
    # Verifica se a senha é igual ao nome (evita senhas óbvias)
    if [[ "$password" == "$name" ]] || [[ "$password" == *"$name"* ]]; then
        log_error "Senha não pode conter o nome da conta"
        return 1
    fi
    
    return 0
}

# Valida nome da conta
validate_account_name() {
    local name="$1"
    
    # Apenas alfanuméricos e underline
    if ! [[ "$name" =~ ^[a-zA-Z0-9_]{3,32}$ ]]; then
        log_error "Nome inválido! Use apenas letras, números e underscore (3-32 caracteres)"
        return 1
    fi
    
    return 0
}

# Executa comando MySQL
execute_mysql() {
    local query="$1"
    docker exec -i ${COMPOSE_PROJECT_NAME:-otserver}-db mysql \
        -h "$MYSQL_HOST" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASSWORD" \
        "$MYSQL_DATABASE" \
        -e "$query"
}

# Verifica conexão com BD
check_connection() {
    if ! docker exec ${COMPOSE_PROJECT_NAME:-otserver}-db mysqladmin \
        -h "$MYSQL_HOST" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASSWORD" ping &>/dev/null; then
        log_error "Não foi possível conectar ao banco de dados!"
        log_info "Verifique se o container está rodando: docker ps | grep otserver-db"
        return 1
    fi
    return 0
}

# ============================================================================
# Comandos Disponíveis
# ============================================================================

# CREATE - Cria nova conta de admin
cmd_create() {
    local name="$1"
    local password="$2"
    local email="${3:-}"
    
    if [ -z "$name" ] || [ -z "$password" ]; then
        log_error "Uso: admin-manage create <name> <password> [email]"
        return 1
    fi
    
    # Validações
    if ! validate_account_name "$name"; then
        return 1
    fi
    
    if ! validate_password "$password" "$name"; then
        return 1
    fi
    
    # Verifica conexão
    if ! check_connection; then
        return 1
    fi
    
    # Verifica se conta já existe
    local exists=$(execute_mysql "SELECT COUNT(*) as count FROM accounts WHERE name='$name';" | tail -1)
    if [ "$exists" -gt 0 ]; then
        log_error "Conta '$name' já existe!"
        return 1
    fi
    
    # Calcula hash da senha
    local password_hash=$(sha1_hash "$password")
    local timestamp=$(date +%s)
    local safe_email="${email//\'/\\\'}"
    
    # Cria conta
    local query="INSERT INTO accounts (name, password, type, email, creation, page_access) 
                 VALUES ('$name', '$password_hash', $ADMIN_TYPE, '$safe_email', $timestamp, $ADMIN_TYPE);"
    
    if execute_mysql "$query"; then
        log_success "Admin '$name' criado com sucesso!"
        log_info "Email: $email"
        log_warning "⚠️  Guarde a senha em local seguro!"
        return 0
    else
        log_error "Erro ao criar admin!"
        return 1
    fi
}

# DELETE - Deleta conta de admin
cmd_delete() {
    local name="$1"
    
    if [ -z "$name" ]; then
        log_error "Uso: admin-manage delete <name>"
        return 1
    fi
    
    # Verifica conexão
    if ! check_connection; then
        return 1
    fi
    
    # Verifica se conta existe
    local account_id=$(execute_mysql "SELECT id FROM accounts WHERE name='$name' AND type=$ADMIN_TYPE;" | tail -1)
    if [ -z "$account_id" ] || [ "$account_id" = "id" ]; then
        log_error "Admin '$name' não encontrado!"
        return 1
    fi
    
    # Confirmação de segurança
    echo -e "${YELLOW}⚠️  CUIDADO: Você está prestes a deletar a conta admin '$name'${NC}"
    echo -n "Digite 'SIM' para confirmar: "
    read confirmation
    
    if [ "$confirmation" != "SIM" ]; then
        log_info "Operação cancelada"
        return 0
    fi
    
    # Deleta também personagens associados (opcional)
    echo -n "Deletar personagens associados também? (s/n): "
    read delete_chars
    
    local query="DELETE FROM accounts WHERE id=$account_id AND type=$ADMIN_TYPE;"
    if [ "$delete_chars" = "s" ] || [ "$delete_chars" = "S" ]; then
        query="DELETE FROM players WHERE account_id=$account_id; DELETE FROM accounts WHERE id=$account_id AND type=$ADMIN_TYPE;"
    fi
    
    if execute_mysql "$query"; then
        log_success "Admin '$name' deletado com sucesso!"
        return 0
    else
        log_error "Erro ao deletar admin!"
        return 1
    fi
}

# CHANGE-PASSWORD - Altera senha de admin
cmd_change_password() {
    local name="$1"
    local new_password="$2"
    
    if [ -z "$name" ] || [ -z "$new_password" ]; then
        log_error "Uso: admin-manage change-password <name> <new_password>"
        return 1
    fi
    
    # Validações
    if ! validate_password "$new_password" "$name"; then
        return 1
    fi
    
    # Verifica conexão
    if ! check_connection; then
        return 1
    fi
    
    # Verifica se conta existe
    local account_id=$(execute_mysql "SELECT id FROM accounts WHERE name='$name' AND type=$ADMIN_TYPE;" | tail -1)
    if [ -z "$account_id" ] || [ "$account_id" = "id" ]; then
        log_error "Admin '$name' não encontrado!"
        return 1
    fi
    
    # Calcula novo hash
    local password_hash=$(sha1_hash "$new_password")
    local timestamp=$(date +%s)
    
    # Atualiza senha
    local query="UPDATE accounts SET password='$password_hash' WHERE id=$account_id AND type=$ADMIN_TYPE;"
    
    if execute_mysql "$query"; then
        log_success "Senha de '$name' alterada com sucesso!"
        log_warning "⚠️  Nova senha: Não esqueça de guardar em local seguro!"
        return 0
    else
        log_error "Erro ao alterar senha!"
        return 1
    fi
}

# LIST - Lista todos os admins
cmd_list() {
    # Verifica conexão
    if ! check_connection; then
        return 1
    fi
    
    log_info "Admins registrados:"
    echo ""
    
    execute_mysql "SELECT id, name, type, email, creation FROM accounts WHERE type=$ADMIN_TYPE ORDER BY id;" || return 1
    
    echo ""
}

# INFO - Mostra informações de um admin
cmd_info() {
    local name="$1"
    
    if [ -z "$name" ]; then
        log_error "Uso: admin-manage info <name>"
        return 1
    fi
    
    # Verifica conexão
    if ! check_connection; then
        return 1
    fi
    
    local query="SELECT id, name, type, email, creation FROM accounts WHERE name='$name' AND type=$ADMIN_TYPE;"
    local result=$(execute_mysql "$query" | tail -1)
    
    if [ -z "$result" ] || [ "$result" = "id" ]; then
        log_error "Admin '$name' não encontrado!"
        return 1
    fi
    
    log_info "Informações de '$name':"
    execute_mysql "$query"
}

# ============================================================================
# Main
# ============================================================================

main() {
    local command="${1:-help}"
    
    case "$command" in
        create)
            cmd_create "$2" "$3" "$4"
            ;;
        delete)
            cmd_delete "$2"
            ;;
        change-password)
            cmd_change_password "$2" "$3"
            ;;
        list)
            cmd_list
            ;;
        info)
            cmd_info "$2"
            ;;
        help|--help|-h)
            echo ""
            echo "╔═════════════════════════════════════════════════════════╗"
            echo "║   OTServer Admin Management - v1.0                      ║"
            echo "╚═════════════════════════════════════════════════════════╝"
            echo ""
            echo "COMANDOS DISPONÍVEIS:"
            echo ""
            echo "  ${GREEN}create${NC} <name> <password> [email]"
            echo "    Cria nova conta de admin"
            echo "    Exemplo: ./admin-manage.sh create godadmin MinhaSenh@123 admin@example.com"
            echo ""
            echo "  ${GREEN}delete${NC} <name>"
            echo "    Deleta uma conta de admin"
            echo "    Exemplo: ./admin-manage.sh delete godadmin"
            echo ""
            echo "  ${GREEN}change-password${NC} <name> <new_password>"
            echo "    Altera senha de um admin"
            echo "    Exemplo: ./admin-manage.sh change-password godadmin NovaSenh@456"
            echo ""
            echo "  ${GREEN}list${NC}"
            echo "    Lista todos os admins"
            echo "    Exemplo: ./admin-manage.sh list"
            echo ""
            echo "  ${GREEN}info${NC} <name>"
            echo "    Mostra informações de um admin"
            echo "    Exemplo: ./admin-manage.sh info godadmin"
            echo ""
            echo "REQUISITOS DE SENHA:"
            echo "  • Mínimo $MIN_PASSWORD_LENGTH caracteres"
            echo "  • Não pode conter o nome da conta"
            echo ""
            echo "REQUISITOS DE NOME:"
            echo "  • 3-32 caracteres"
            echo "  • Apenas letras, números e underscore"
            echo ""
            echo "VARIÁVEIS DE AMBIENTE (.env):"
            echo "  MYSQL_HOST=$MYSQL_HOST"
            echo "  MYSQL_DATABASE=$MYSQL_DATABASE"
            echo "  MYSQL_USER=$MYSQL_USER"
            echo "  ADMIN_TYPE=$ADMIN_TYPE"
            echo "  MIN_PASSWORD_LENGTH=$MIN_PASSWORD_LENGTH"
            echo ""
            ;;
        *)
            log_error "Comando desconhecido: $command"
            echo ""
            echo "Use './admin-manage.sh help' para ver os comandos disponíveis"
            return 1
            ;;
    esac
}

main "$@"
