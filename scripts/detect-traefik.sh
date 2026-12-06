#!/usr/bin/env sh

set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
root_dir=$(CDPATH= cd -- "$script_dir/.." && pwd)
env_path="$root_dir/.env"

cd "$root_dir"

if [ ! -f "$env_path" ]; then
    echo "[ERRO] Arquivo .env nao encontrado. Execute 'make env-init' primeiro." >&2
    exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
    echo "[ERRO] Docker nao encontrado no PATH." >&2
    exit 1
fi

# Procura container Traefik em execucao (ignora o otserver-traefik proprio)
traefik_container=""
for line in $(docker ps --format '{{.Names}}|{{.Image}}' 2>/dev/null || true); do
    cname=${line%%|*}
    cimage=${line#*|}
    if [ "$cname" = "otserver-traefik" ]; then
        continue
    fi
    cname_lc=$(printf '%s' "$cname" | tr '[:upper:]' '[:lower:]')
    cimage_lc=$(printf '%s' "$cimage" | tr '[:upper:]' '[:lower:]')
    case "$cname_lc" in
        *traefik*)
            traefik_container="$cname"
            break
            ;;
    esac
    case "$cimage_lc" in
        *traefik*)
            traefik_container="$cname"
            break
            ;;
    esac
done

if [ -z "$traefik_container" ]; then
    echo "[ERRO] Nenhum container Traefik externo em execucao foi encontrado." >&2
    echo "       Verifique com 'docker ps' se o Traefik da VPS esta rodando." >&2
    exit 1
fi

echo "[INFO] Traefik encontrado: $traefik_container"

# 1. Descobrir rede Docker do Traefik
networks=$(docker inspect "$traefik_container" --format '{{range $k,$v := .NetworkSettings.Networks}}{{println $k}}{{end}}' 2>/dev/null | sed '/^[[:space:]]*$/d')
detected_network=""

# Prioriza redes com nomes tipicos de proxy reverso
for net in $networks; do
    net_lc=$(printf '%s' "$net" | tr '[:upper:]' '[:lower:]')
    case "$net_lc" in
        *traefik*|*proxy*|*web*|*public*|*dokploy*|*coolify*|*easypanel*)
            detected_network="$net"
            break
            ;;
    esac
done

# Fallback: primeira rede que nao seja bridge/host/none
if [ -z "$detected_network" ]; then
    for net in $networks; do
        case "$net" in
            bridge|host|none) ;;
            *)
                detected_network="$net"
                break
                ;;
        esac
    done
fi

# Ultimo fallback: primeira rede listada
if [ -z "$detected_network" ]; then
    detected_network=$(printf '%s\n' "$networks" | head -n 1)
fi

if [ -z "$detected_network" ]; then
    echo "[ERRO] Nao foi possivel identificar nenhuma rede Docker no container '$traefik_container'." >&2
    exit 1
fi

# 2. Coletar argumentos (Cmd + Args) e variaveis de ambiente do container
traefik_args=$(docker inspect "$traefik_container" --format '{{range .Config.Cmd}}{{println .}}{{end}}{{range .Args}}{{println .}}{{end}}' 2>/dev/null || true)
traefik_envs=$(docker inspect "$traefik_container" --format '{{range .Config.Env}}{{println .}}{{end}}' 2>/dev/null || true)

# 3. Detectar entrypoint HTTP (:80)
ep_http=$(printf '%s\n' "$traefik_args" \
    | sed -n 's/^--entrypoints\.\([^.=]*\)\.address=.*:80$/\1/Ip' \
    | head -n 1)

if [ -z "$ep_http" ]; then
    ep_http=$(printf '%s\n' "$traefik_envs" \
        | sed -n 's/^TRAEFIK_ENTRYPOINTS_\([^_=]*\)_ADDRESS=.*:80$/\1/Ip' \
        | head -n 1 \
        | tr '[:upper:]' '[:lower:]')
fi

# 4. Detectar entrypoint HTTPS (:443)
ep_https=$(printf '%s\n' "$traefik_args" \
    | sed -n 's/^--entrypoints\.\([^.=]*\)\.address=.*:443$/\1/Ip' \
    | head -n 1)

if [ -z "$ep_https" ]; then
    ep_https=$(printf '%s\n' "$traefik_envs" \
        | sed -n 's/^TRAEFIK_ENTRYPOINTS_\([^_=]*\)_ADDRESS=.*:443$/\1/Ip' \
        | head -n 1 \
        | tr '[:upper:]' '[:lower:]')
fi

# 5. Detectar certResolver (ACME / Let's Encrypt)
cert_resolver=$(printf '%s\n' "$traefik_args" \
    | sed -n 's/^--certificatesresolvers\.\([^.=]*\)\.acme\..*/\1/Ip' \
    | head -n 1)

if [ -z "$cert_resolver" ]; then
    cert_resolver=$(printf '%s\n' "$traefik_envs" \
        | sed -n 's/^TRAEFIK_CERTIFICATESRESOLVERS_\([^_=]*\)_ACME.*/\1/Ip' \
        | head -n 1 \
        | tr '[:upper:]' '[:lower:]')
fi

# 6. Se algo nao foi encontrado nos args/envs, tenta inspecionar traefik.yml/yaml/toml dentro do container
if [ -z "$ep_http" ] || [ -z "$ep_https" ] || [ -z "$cert_resolver" ]; then
    cfg_file=$(printf '%s\n' "$traefik_args" | sed -n 's/^--configfile=\(.*\)$/\1/Ip' | head -n 1)
    for candidate in "$cfg_file" /etc/traefik/traefik.yml /etc/traefik/traefik.yaml /traefik.yml; do
        [ -n "$candidate" ] || continue
        cfg_content=$(docker exec "$traefik_container" cat "$candidate" 2>/dev/null || true)
        if [ -n "$cfg_content" ]; then
            if [ -z "$ep_http" ]; then
                ep_http=$(printf '%s\n' "$cfg_content" | awk '
                    /^[[:space:]]*entryPoints:/ { in_ep=1; next }
                    in_ep && /^[^[:space:]]/ { in_ep=0 }
                    in_ep && /^[[:space:]]+[A-Za-z0-9_-]+:[[:space:]]*$/ {
                        name=$1; sub(/:$/, "", name)
                    }
                    in_ep && /address:[[:space:]]*["'\'']?:80["'\'']?/ && name != "" {
                        print name; exit
                    }
                ')
            fi
            if [ -z "$ep_https" ]; then
                ep_https=$(printf '%s\n' "$cfg_content" | awk '
                    /^[[:space:]]*entryPoints:/ { in_ep=1; next }
                    in_ep && /^[^[:space:]]/ { in_ep=0 }
                    in_ep && /^[[:space:]]+[A-Za-z0-9_-]+:[[:space:]]*$/ {
                        name=$1; sub(/:$/, "", name)
                    }
                    in_ep && /address:[[:space:]]*["'\'']?:443["'\'']?/ && name != "" {
                        print name; exit
                    }
                ')
            fi
            if [ -z "$cert_resolver" ]; then
                cert_resolver=$(printf '%s\n' "$cfg_content" | awk '
                    /^[[:space:]]*certificatesResolvers:/ { in_cr=1; next }
                    in_cr && /^[^[:space:]]/ { in_cr=0 }
                    in_cr && /^[[:space:]]+[A-Za-z0-9_-]+:[[:space:]]*$/ {
                        name=$1; sub(/:$/, "", name); print name; exit
                    }
                ')
            fi
            break
        fi
    done
fi

# Funcao para atualizar ou adicionar variavel no .env sem mexer no restante
set_env_var() {
    key="$1"
    val="$2"
    tmp_file="${env_path}.traefik.$$"
    if grep -Eq "^[[:space:]]*${key}=" "$env_path"; then
        awk -v k="$key" -v v="$val" '
            BEGIN { replaced=0 }
            $0 ~ "^[[:space:]]*" k "=" && replaced == 0 {
                print k "=" v
                replaced=1
                next
            }
            { print }
        ' "$env_path" > "$tmp_file"
        mv "$tmp_file" "$env_path"
    else
        if [ -s "$env_path" ] && [ -n "$(tail -c 1 "$env_path")" ]; then
            printf '\n' >> "$env_path"
        fi
        printf '%s=%s\n' "$key" "$val" >> "$env_path"
    fi
}

set_env_var "TRAEFIK_MODE" "external"
set_env_var "TRAEFIK_EXTERNAL_NETWORK" "$detected_network"

if [ -n "$ep_http" ]; then
    set_env_var "TRAEFIK_ENTRYPOINT_HTTP" "$ep_http"
fi
if [ -n "$ep_https" ]; then
    set_env_var "TRAEFIK_ENTRYPOINT_HTTPS" "$ep_https"
fi
if [ -n "$cert_resolver" ]; then
    set_env_var "TRAEFIK_CERT_RESOLVER" "$cert_resolver"
fi

chmod 600 "$env_path" 2>/dev/null || true

echo ""
echo "[OK] .env atualizado para o Traefik externo '$traefik_container':"
echo "  TRAEFIK_MODE=external"
echo "  TRAEFIK_EXTERNAL_NETWORK=$detected_network"
if [ -n "$ep_http" ]; then
    echo "  TRAEFIK_ENTRYPOINT_HTTP=$ep_http"
else
    echo "  TRAEFIK_ENTRYPOINT_HTTP=(mantido valor atual do .env)"
fi
if [ -n "$ep_https" ]; then
    echo "  TRAEFIK_ENTRYPOINT_HTTPS=$ep_https"
else
    echo "  TRAEFIK_ENTRYPOINT_HTTPS=(mantido valor atual do .env)"
fi
if [ -n "$cert_resolver" ]; then
    echo "  TRAEFIK_CERT_RESOLVER=$cert_resolver"
else
    echo "  TRAEFIK_CERT_RESOLVER=(mantido valor atual do .env)"
fi
echo ""
echo "Agora execute: make build-up"
