#!/bin/bash
################################################################################
# OTServer Admin CLI - Simple Administration Commands
# Execute from Docker: docker exec otserver-game admin <command>
# 
# Commands:
#   admin create <name> <password> [email]
#   admin promote <name>
#   admin delete <name>
#   admin change-password <name> <new_password>
#   admin list
#   admin info <name>
#   admin help
################################################################################

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Database config (from environment or defaults)
MYSQL_HOST="${MYSQL_HOST:-otserver-db}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
MYSQL_USER="${MYSQL_USER:-otserver}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:-}"
MYSQL_DATABASE="${MYSQL_DATABASE:-otserv}"
ACCOUNT_ENGINE_GOD=5
OWNER_PAGE_ACCESS=9999
MIN_PASSWORD_LENGTH="${MIN_PASSWORD_LENGTH:-10}"

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

log_error() {
    echo -e "${RED}[✗ ERROR]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

# SHA1 hash function
sha1_hash() {
    echo -n "$1" | sha1sum | awk '{print $1}'
}

# Validate password strength
validate_password() {
    local password="$1"
    local name="$2"
    
    if [ ${#password} -lt $MIN_PASSWORD_LENGTH ]; then
        log_error "Password too short! Minimum $MIN_PASSWORD_LENGTH characters"
        return 1
    fi
    
    if [[ "$password" == "$name" ]] || [[ "$password" == *"$name"* ]]; then
        log_error "Password cannot contain the account name"
        return 1
    fi
    
    return 0
}

# Validate account name
validate_name() {
    local name="$1"
    
    if ! [[ "$name" =~ ^[a-zA-Z0-9_]{3,32}$ ]]; then
        log_error "Invalid name! Use only letters, numbers, underscore (3-32 chars)"
        return 1
    fi
    
    return 0
}

# Execute MySQL query
execute_query() {
    local query="$1"
    MYSQL_PWD="$MYSQL_PASSWORD" mysql \
        -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        "$MYSQL_DATABASE" \
        -e "$query"
}

# Check database connection
check_db() {
    if ! MYSQL_PWD="$MYSQL_PASSWORD" mysqladmin -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" ping &>/dev/null; then
        log_error "Cannot connect to database"
        log_info "Check: host=$MYSQL_HOST port=$MYSQL_PORT user=$MYSQL_USER db=$MYSQL_DATABASE"
        return 1
    fi
    return 0
}

# CREATE ADMIN
cmd_create() {
    local name="$1"
    local password="$2"
    local email="${3:-}"
    
    if [ -z "$name" ] || [ -z "$password" ]; then
        log_error "Usage: admin create <name> <password> [email]"
        return 1
    fi
    
    validate_name "$name" || return 1
    validate_password "$password" "$name" || return 1
    check_db || return 1
    
    # Check if exists
    local count=$(execute_query "SELECT COUNT(*) FROM accounts WHERE name='$name';" | tail -1)
    if [ "$count" -gt 0 ]; then
        log_error "Account '$name' already exists"
        return 1
    fi
    
    local hash=$(sha1_hash "$password")
    local ts=$(date +%s)
    local safe_email="${email//\'/\\\'}"
    
    if execute_query "INSERT INTO accounts (name, password, type, email, creation, page_access, vote, vip_time, birth_date, gender, authToken) VALUES ('$name', '$hash', $ACCOUNT_ENGINE_GOD, '$safe_email', $ts, $OWNER_PAGE_ACCESS, 0, 0, '', '', '');"; then
        log_success "Owner account '$name' created (type=$ACCOUNT_ENGINE_GOD, page_access=$OWNER_PAGE_ACCESS)"
        [ -n "$email" ] && log_info "Email: $email"
        log_warning "Guard password in a safe place!"
        return 0
    else
        log_error "Failed to create admin"
        return 1
    fi
}

# PROMOTE EXISTING ACCOUNT TO SUPER ADMIN (9999)
cmd_promote() {
    local name="$1"

    if [ -z "$name" ]; then
        log_error "Usage: admin promote <name>"
        return 1
    fi

    validate_name "$name" || return 1
    check_db || return 1

    local row
    row=$(execute_query "SELECT id, page_access FROM accounts WHERE name='$name' LIMIT 1;" | tail -1)
    if [ -z "$row" ] || [ "$row" = "id	page_access" ]; then
        log_error "Account '$name' not found"
        return 1
    fi

    local id current_access
    id=$(echo "$row" | awk '{print $1}')
    current_access=$(echo "$row" | awk '{print $2}')

    if [ "$current_access" = "9999" ]; then
        log_info "Account '$name' (ID $id) is already Super Admin (page_access=9999)"
        return 0
    fi

    if execute_query "UPDATE accounts SET type=$ACCOUNT_ENGINE_GOD, page_access=$OWNER_PAGE_ACCESS WHERE id=$id;"; then
        log_success "Account '$name' (ID $id) promoted to Owner (type=$ACCOUNT_ENGINE_GOD, page_access: $current_access -> $OWNER_PAGE_ACCESS)"
        return 0
    else
        log_error "Failed to promote account '$name'"
        return 1
    fi
}

# DELETE ADMIN
cmd_delete() {
    local name="$1"
    
    [ -z "$name" ] && { log_error "Usage: admin delete <name>"; return 1; }
    check_db || return 1
    
    local id=$(execute_query "SELECT id FROM accounts WHERE name='$name' AND page_access >= 50;" | tail -1)
    if [ -z "$id" ] || [ "$id" = "id" ]; then
        log_error "Admin '$name' not found"
        return 1
    fi
    
    log_warning "About to delete admin: $name"
    read -p "Type 'YES' to confirm: " confirm
    
    if [ "$confirm" != "YES" ]; then
        log_info "Cancelled"
        return 0
    fi
    
    if execute_query "DELETE FROM accounts WHERE id=$id;"; then
        log_success "Admin '$name' deleted"
        return 0
    else
        log_error "Failed to delete admin"
        return 1
    fi
}

# CHANGE PASSWORD
cmd_change_password() {
    local name="$1"
    local newpass="$2"
    
    [ -z "$name" ] || [ -z "$newpass" ] && { log_error "Usage: admin change-password <name> <new_password>"; return 1; }
    
    validate_password "$newpass" "$name" || return 1
    check_db || return 1
    
    local id=$(execute_query "SELECT id FROM accounts WHERE name='$name' AND page_access >= 50;" | tail -1)
    if [ -z "$id" ] || [ "$id" = "id" ]; then
        log_error "Admin '$name' not found"
        return 1
    fi
    
    local hash=$(sha1_hash "$newpass")
    execute_query "UPDATE accounts SET password='$hash' WHERE id=$id;" > /dev/null || { log_error "Failed to change password"; return 1; }
    
    log_success "Password for '$name' changed"
    log_warning "Guard new password in a safe place!"
    return 0
}

# LIST ADMINS
cmd_list() {
    check_db || return 1
    
    log_info "Admin accounts:"
    echo ""
    execute_query "SELECT id, name, type, page_access, email, FROM_UNIXTIME(creation) as created FROM accounts WHERE page_access >= 50 OR type >= 4 ORDER BY page_access DESC, id ASC;" || return 1
    echo ""
}

# ADMIN INFO
cmd_info() {
    local name="$1"
    
    [ -z "$name" ] && { log_error "Usage: admin info <name>"; return 1; }
    check_db || return 1
    
    local result=$(execute_query "SELECT id, name, type, page_access, email, FROM_UNIXTIME(creation) as created FROM accounts WHERE name='$name' AND (page_access >= 50 OR type >= 4);" | tail -1)
    
    if [ -z "$result" ]; then
        log_error "Admin '$name' not found"
        return 1
    fi
    
    log_info "Admin info for '$name':"
    execute_query "SELECT id, name, type, page_access, email, FROM_UNIXTIME(creation) as created FROM accounts WHERE name='$name';"
}

# SHOW HELP
cmd_help() {
    cat << 'EOF'

╔════════════════════════════════════════════════════════╗
║   OTServer Admin CLI - v1.0                           ║
║   Simple administration commands                       ║
╚════════════════════════════════════════════════════════╝

USAGE:
  docker exec otserver-game admin <command> [args]

COMMANDS:

  create <name> <password> [email]
    Create new admin account
    Example: admin create godadmin MyPass123! admin@example.com

  promote <name>  (alias: superadmin)
    Promote an existing account to Super Admin (page_access = 9999)
    Example: admin promote minhanovaconta

  delete <name>
    Delete admin account
    Example: admin delete godadmin

  change-password <name> <new_password>
    Change admin password
    Example: admin change-password godadmin NewPass456!

  list
    List all admin accounts
    Example: admin list

  info <name>
    Show admin account information
    Example: admin info godadmin

  help
    Show this help message
    Example: admin help

PASSWORD REQUIREMENTS:
  • Minimum 10 characters
  • Cannot contain the account name
  • Example: P@ssw0rd123, Admin!Server2024

NAME REQUIREMENTS:
  • 3-32 characters
  • Only letters, numbers, underscore
  • Examples: admin_god, godadmin, admin123

ENVIRONMENT VARIABLES:
  MYSQL_HOST        (default: otserver-db)
  MYSQL_PORT        (default: 3306)
  MYSQL_USER        (default: otserver)
  MYSQL_PASSWORD    (default: empty)
  MYSQL_DATABASE    (default: otserv)
  ADMIN_TYPE        (default: 9999)
  MIN_PASSWORD_LENGTH (default: 10)

EXAMPLES:

  # Create admin
  docker exec otserver-game admin create godadmin "P@ssw0rd123!" admin@example.com

  # Promote existing account to Super Admin 9999
  docker exec otserver-game admin promote minhanovaconta

  # List admins
  docker exec otserver-game admin list

  # Change password
  docker exec otserver-game admin change-password godadmin "NewPass456!"

  # Delete admin
  docker exec otserver-game admin delete godadmin

  # Enter container and run commands
  docker exec -it otserver-game bash
  admin create godadmin "P@ssw0rd123!"
  admin list
  exit

EOF
}

# MAIN
command="${1:-help}"

case "$command" in
    create)
        cmd_create "$2" "$3" "$4"
        ;;
    promote|superadmin)
        cmd_promote "$2"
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
    help|-h|--help)
        cmd_help
        ;;
    *)
        log_error "Unknown command: $command"
        echo ""
        log_info "Use 'admin help' for available commands"
        exit 1
        ;;
esac
