#!/usr/bin/env bash
set -Eeuo pipefail

readonly USERS_GROUP_ADM=(carlos maria joao)
readonly USERS_GROUP_VEN=(debora sebastiana roberto)
readonly USERS_GROUP_SEC=(josefina amanda rogerio)

log() {
  printf '[INFO] %s\n' "$*"
}

die() {
  printf '[ERRO] %s\n' "$*" >&2
  exit 1
}

require_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    die "Execute como root: sudo $0"
  fi
}

ensure_group() {
  local group="$1"
  if ! getent group "$group" >/dev/null; then
    groupadd "$group"
    log "Grupo criado: $group"
  else
    log "Grupo já existe: $group"
  fi
}

ensure_user() {
  local username="$1"
  local group="$2"

  if id "$username" >/dev/null 2>&1; then
    usermod -aG "$group" "$username"
    log "Usuário existente associado ao grupo $group: $username"
  else
    # Sem senha padrão embutida. Defina uma senha individual após a execução.
    useradd --create-home --shell /bin/bash --groups "$group" "$username"
    passwd --lock "$username" >/dev/null
    log "Usuário criado e senha bloqueada até configuração individual: $username"
  fi
}

configure_directory() {
  local path="$1"
  local group="$2"
  install -d -o root -g "$group" -m 2770 "$path"
  log "Diretório configurado: $path (root:$group, 2770)"
}

require_root

log "Criando diretórios..."
install -d -o root -g root -m 1777 /publico

log "Criando grupos..."
ensure_group GRP_ADM
ensure_group GRP_VEN
ensure_group GRP_SEC

log "Criando e associando usuários..."
for username in "${USERS_GROUP_ADM[@]}"; do
  ensure_user "$username" GRP_ADM
done
for username in "${USERS_GROUP_VEN[@]}"; do
  ensure_user "$username" GRP_VEN
done
for username in "${USERS_GROUP_SEC[@]}"; do
  ensure_user "$username" GRP_SEC
done

log "Configurando permissões dos diretórios..."
configure_directory /adm GRP_ADM
configure_directory /ven GRP_VEN
configure_directory /sec GRP_SEC

log "Provisionamento de usuários e diretórios concluído."
