#!/usr/bin/env sh

set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
root_dir=$(CDPATH= cd -- "$script_dir/.." && pwd)
template_path="$root_dir/.env.example"
env_path="$root_dir/.env"

if [ ! -f "$template_path" ]; then
    echo "[ERRO] Arquivo modelo nao encontrado: $template_path" >&2
    exit 1
fi

if [ ! -f "$env_path" ]; then
    echo "[INFO] .env nao encontrado. Criando a partir de .env.example..."
    exec sh "$script_dir/init-env.sh"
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

key_exists_in_env() {
    grep -Eq "^[[:space:]]*${1}=" "$env_path"
}

tmp_add="${env_path}.add.$$"
tmp_comments="${env_path}.comments.$$"
trap 'rm -f "$tmp_add" "$tmp_comments"' EXIT HUP INT TERM

: > "$tmp_add"
: > "$tmp_comments"
added_count=0

while IFS= read -r raw_line || [ -n "$raw_line" ]; do
    line=$(printf '%s' "$raw_line" | tr -d '\r')
    case "$line" in
        "")
            : > "$tmp_comments"
            ;;
        \#*)
            printf '%s\n' "$line" >> "$tmp_comments"
            ;;
        *)
            if printf '%s\n' "$line" | grep -Eq '^[A-Za-z_][A-Za-z0-9_]*='; then
                key=${line%%=*}
                if ! key_exists_in_env "$key"; then
                    if [ -s "$tmp_comments" ]; then
                        cat "$tmp_comments" >> "$tmp_add"
                    fi
                    if is_sensitive_key "$key"; then
                        printf '%s=%s\n' "$key" "$(generate_secret)" >> "$tmp_add"
                    else
                        printf '%s\n' "$line" >> "$tmp_add"
                    fi
                    echo "  + $key"
                    added_count=$((added_count + 1))
                fi
            fi
            : > "$tmp_comments"
            ;;
    esac
done < "$template_path"

if [ "$added_count" -eq 0 ]; then
    echo "[OK] .env ja esta atualizado; nenhuma variavel nova encontrada em .env.example."
    exit 0
fi

# Garante quebra de linha ao final do .env antes de anexar
if [ -s "$env_path" ] && [ -n "$(tail -c 1 "$env_path")" ]; then
    printf '\n' >> "$env_path"
fi

{
    printf '\n# ============================================\n'
    printf '# Novas variaveis adicionadas de .env.example\n'
    printf '# ============================================\n'
    cat "$tmp_add"
} >> "$env_path"

chmod 600 "$env_path" 2>/dev/null || true
echo "[OK] $added_count variavel(is) nova(s) adicionada(s) ao .env sem alterar valores existentes."
