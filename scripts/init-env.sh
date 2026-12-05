#!/usr/bin/env sh

set -eu

force=false
for arg in "$@"; do
    case "$arg" in
        -f|--force)
            force=true
            ;;
        *)
            echo "Uso: scripts/init-env.sh [--force]" >&2
            exit 2
            ;;
    esac
done

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
root_dir=$(CDPATH= cd -- "$script_dir/.." && pwd)
template_path="$root_dir/.env.example"
env_path="$root_dir/.env"

if [ ! -f "$template_path" ]; then
    echo "[ERRO] Arquivo modelo nao encontrado: $template_path" >&2
    exit 1
fi

if [ -f "$env_path" ] && [ "$force" = false ]; then
    echo "[OK] .env ja existe; nenhum valor sera sobrescrito."
    exit 0
fi

generate_secret() {
    if command -v openssl >/dev/null 2>&1; then
        openssl rand -base64 32 | tr '+/' '-_' | tr -d '=\r\n'
    else
        head -c 32 /dev/urandom | base64 | tr '+/' '-_' | tr -d '=\r\n'
    fi
}

is_sensitive_key() {
    case "$1" in
        *PASSWORD|*PASS|*SECRET|*TOKEN|*API_KEY|*PRIVATE_KEY|*PRICE_KEY)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

tmp_path="${env_path}.tmp.$$"
trap 'rm -f "$tmp_path"' EXIT HUP INT TERM

: > "$tmp_path"
while IFS= read -r line || [ -n "$line" ]; do
    if printf '%s\n' "$line" | grep -Eq '^([A-Za-z_][A-Za-z0-9_]*)='; then
        key=${line%%=*}
        if is_sensitive_key "$key"; then
            existing_value=
            if [ "$force" = true ] && [ -f "$env_path" ]; then
                existing_value=$(sed -n "s/^${key}=//p" "$env_path" | head -n 1)
            fi

            if [ -n "$existing_value" ]; then
                printf '%s=%s\n' "$key" "$existing_value" >> "$tmp_path"
            else
                printf '%s=%s\n' "$key" "$(generate_secret)" >> "$tmp_path"
            fi
        else
            printf '%s\n' "$line" >> "$tmp_path"
        fi
    else
        printf '%s\n' "$line" >> "$tmp_path"
    fi
done < "$template_path"

mv "$tmp_path" "$env_path"
trap - EXIT HUP INT TERM
chmod 600 "$env_path"
echo "[OK] .env criado a partir de .env.example com senhas fortes aleatorias."
