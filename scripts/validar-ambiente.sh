#!/usr/bin/env bash
# Validação do ambiente para o kit RAGFlow v1.1.0 PT-BR.
# Uso:
#   bash scripts/validar-ambiente.sh
#   bash scripts/validar-ambiente.sh --ollama

set -euo pipefail

USAR_OLLAMA=0
if [[ "${1:-}" == "--ollama" ]]; then
  USAR_OLLAMA=1
fi

FALHAS=0
AVISOS=0

ok() { printf '  [OK]    %s\n' "$*"; }
aviso() { printf '  [AVISO] %s\n' "$*"; AVISOS=$((AVISOS + 1)); }
falha() { printf '  [FALHA] %s\n' "$*"; FALHAS=$((FALHAS + 1)); }

versao_maior_ou_igual() {
  # Compara versões no formato X.Y.Z
  local atual="$1"
  local minima="$2"
  local IFS=.
  local -a a m
  read -r -a a <<< "$atual"
  read -r -a m <<< "$minima"
  local i
  for i in 0 1 2; do
    local ai="${a[$i]:-0}"
    local mi="${m[$i]:-0}"
    ai="${ai%%[^0-9]*}"
    mi="${mi%%[^0-9]*}"
    ai="${ai:-0}"
    mi="${mi:-0}"
    if (( ai > mi )); then
      return 0
    fi
    if (( ai < mi )); then
      return 1
    fi
  done
  return 0
}

porta_em_uso() {
  local porta="$1"
  if command -v ss >/dev/null 2>&1; then
    ss -H -ltn "sport = :${porta}" 2>/dev/null | grep -q .
    return $?
  fi
  if command -v lsof >/dev/null 2>&1; then
    lsof -iTCP:"${porta}" -sTCP:LISTEN >/dev/null 2>&1
    return $?
  fi
  # Fallback: tentativa de conexão local
  if command -v bash >/dev/null 2>&1; then
    (echo >/dev/tcp/127.0.0.1/"${porta}") >/dev/null 2>&1
    return $?
  fi
  return 1
}

echo "=== Validação de ambiente — RAGFlow v1.1.0 PT-BR ==="
echo

echo "1) Sistema operacional e arquitetura"
SO="$(uname -s)"
ARQ="$(uname -m)"
if [[ "$SO" == "Darwin" ]]; then
  falha "macOS não é suportado pelo backend Go do RAGFlow v1.1.0. Use Linux x86-64 ou ARM64."
elif [[ "$SO" != "Linux" ]]; then
  falha "Sistema não suportado: ${SO}. O RAGFlow v1.1.0 em Docker exige Linux."
else
  ok "Sistema: Linux"
fi

case "$ARQ" in
  x86_64|amd64)
    ok "Arquitetura: ${ARQ} (x86-64)"
    ;;
  aarch64|arm64)
    ok "Arquitetura: ${ARQ} (ARM64)"
    ;;
  *)
    falha "Arquitetura não suportada: ${ARQ}. Use x86-64 ou ARM64."
    ;;
esac
echo

echo "2) Docker e Docker Compose"
if ! command -v docker >/dev/null 2>&1; then
  falha "Docker não encontrado. Instale Docker Engine >= 24.0.0."
else
  DOCKER_VER="$(docker version --format '{{.Server.Version}}' 2>/dev/null || true)"
  if [[ -z "$DOCKER_VER" ]]; then
    DOCKER_VER="$(docker --version 2>/dev/null | sed -n 's/.*[Vv]ersion[[:space:]]*\([0-9][0-9.]*\).*/\1/p')"
  fi
  DOCKER_VER="${DOCKER_VER%%[^0-9.]*}"
  if [[ -z "$DOCKER_VER" ]]; then
    falha "Não foi possível ler a versão do Docker."
  elif versao_maior_ou_igual "$DOCKER_VER" "24.0.0"; then
    ok "Docker ${DOCKER_VER} (>= 24.0.0)"
  else
    falha "Docker ${DOCKER_VER} é inferior a 24.0.0."
  fi
  if docker info >/dev/null 2>&1; then
    ok "Daemon do Docker está acessível"
  else
    falha "Não foi possível falar com o daemon do Docker. Verifique permissões e se o serviço está ativo."
  fi
fi

COMPOSE_VER=""
if docker compose version >/dev/null 2>&1; then
  COMPOSE_VER="$(docker compose version --short 2>/dev/null || true)"
  if [[ -z "$COMPOSE_VER" ]]; then
    COMPOSE_VER="$(docker compose version 2>/dev/null | sed -n 's/.*[Vv]ersion[[:space:]]*v*\([0-9][0-9.]*\).*/\1/p')"
  fi
elif command -v docker-compose >/dev/null 2>&1; then
  COMPOSE_VER="$(docker-compose version --short 2>/dev/null || true)"
fi
COMPOSE_VER="${COMPOSE_VER#v}"
COMPOSE_VER="${COMPOSE_VER%%[^0-9.]*}"
if [[ -z "$COMPOSE_VER" ]]; then
  falha "Docker Compose não encontrado. Instale Docker Compose >= 2.26.1."
elif versao_maior_ou_igual "$COMPOSE_VER" "2.26.1"; then
  ok "Docker Compose ${COMPOSE_VER} (>= 2.26.1)"
else
  falha "Docker Compose ${COMPOSE_VER} é inferior a 2.26.1."
fi
echo

echo "3) CPU, memória e disco"
CPUS="$(nproc 2>/dev/null || getconf _NPROCESSORS_ONLN 2>/dev/null || echo 0)"
if (( CPUS >= 4 )); then
  ok "vCPUs: ${CPUS} (mínimo oficial: 4)"
else
  falha "vCPUs: ${CPUS}. O mínimo oficial é 4 vCPUs."
fi

MEM_KB="$(awk '/MemTotal/ {print $2}' /proc/meminfo 2>/dev/null || echo 0)"
# Usa MiB para evitar truncar 15,9 GiB como 15 GB em hosts com 16 GB nominais.
MEM_MIB=$(( MEM_KB / 1024 ))
MEM_GB_TXT="$(awk -v kb="$MEM_KB" 'BEGIN { printf "%.1f", kb/1024/1024 }')"
# 16 GB nominais costumam aparecer como ~15 GiB após reserva do kernel/firmware.
MIN_RAM_MIB=15000
REC_RAM_MIB=32000
if (( USAR_OLLAMA == 1 )); then
  if (( MEM_MIB >= REC_RAM_MIB )); then
    ok "RAM: ${MEM_GB_TXT} GiB (recomendado com Ollama local: 32 GB)"
  elif (( MEM_MIB >= MIN_RAM_MIB )); then
    aviso "RAM: ${MEM_GB_TXT} GiB. O mínimo oficial é 16 GB; com Ollama local o recomendado é 32 GB."
  else
    falha "RAM: ${MEM_GB_TXT} GiB. O mínimo oficial é 16 GB."
  fi
else
  if (( MEM_MIB >= MIN_RAM_MIB )); then
    ok "RAM: ${MEM_GB_TXT} GiB (mínimo oficial: 16 GB)"
  else
    falha "RAM: ${MEM_GB_TXT} GiB. O mínimo oficial é 16 GB."
  fi
  if (( MEM_MIB < REC_RAM_MIB )); then
    aviso "Para Ollama local (qwen2.5:7b + bge-m3), o recomendado é 32 GB de RAM."
  fi
fi

DISCO_GB="$(df -BG --output=avail . 2>/dev/null | tail -1 | tr -dc '0-9')"
DISCO_GB="${DISCO_GB:-0}"
if (( USAR_OLLAMA == 1 )); then
  if (( DISCO_GB >= 80 )); then
    ok "Disco livre: ${DISCO_GB} GB (recomendado com Ollama local: 80 GB)"
  elif (( DISCO_GB >= 50 )); then
    aviso "Disco livre: ${DISCO_GB} GB. O mínimo oficial é 50 GB; com Ollama local o recomendado é 80 GB."
  else
    falha "Disco livre: ${DISCO_GB} GB. O mínimo oficial é 50 GB."
  fi
else
  if (( DISCO_GB >= 50 )); then
    ok "Disco livre: ${DISCO_GB} GB (mínimo oficial: 50 GB)"
  else
    falha "Disco livre: ${DISCO_GB} GB. O mínimo oficial é 50 GB."
  fi
  if (( DISCO_GB < 80 )); then
    aviso "Para Ollama local, o recomendado é 80 GB de disco livre."
  fi
fi
echo

echo "4) vm.max_map_count (Elasticsearch)"
MAP_COUNT="$(sysctl -n vm.max_map_count 2>/dev/null || echo 0)"
if (( MAP_COUNT >= 262144 )); then
  ok "vm.max_map_count=${MAP_COUNT} (>= 262144)"
else
  falha "vm.max_map_count=${MAP_COUNT}. Defina pelo menos 262144: sudo sysctl -w vm.max_map_count=262144"
fi
echo

echo "5) Disponibilidade de portas"
PORTAS=(80 443 9380 9381 1200 3306 9000 9001 6379 4222 8222)
if (( USAR_OLLAMA == 1 )); then
  PORTAS+=(11434)
fi
for porta in "${PORTAS[@]}"; do
  if porta_em_uso "$porta"; then
    falha "Porta ${porta} já está em uso."
  else
    ok "Porta ${porta} livre"
  fi
done
echo

echo "6) Arquivos do kit"
RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
for arquivo in docker-compose.yml docker/docker-compose.yml docker/docker-compose-base.yml .env.example; do
  if [[ -f "${RAIZ}/${arquivo}" ]]; then
    ok "Encontrado: ${arquivo}"
  else
    falha "Arquivo ausente: ${arquivo}"
  fi
done
if [[ -f "${RAIZ}/.env" ]]; then
  if grep -q '__SUBSTITUA_' "${RAIZ}/.env"; then
    falha ".env ainda contém marcadores __SUBSTITUA_*__. Substitua todos os segredos."
  else
    ok ".env presente e sem marcadores de substituição"
  fi
else
  aviso ".env ainda não existe. Copie de .env.example antes de subir os serviços."
fi
if [[ -f "${RAIZ}/docker/.env" ]]; then
  if grep -q '__SUBSTITUA_' "${RAIZ}/docker/.env"; then
    falha "docker/.env ainda contém marcadores __SUBSTITUA_*__."
  else
    ok "docker/.env presente e sem marcadores de substituição"
  fi
else
  aviso "docker/.env ainda não existe. Copie o .env da raiz para docker/.env."
fi
echo

echo "=== Resultado ==="
if (( FALHAS > 0 )); then
  echo "Falhas: ${FALHAS}. Avisos: ${AVISOS}."
  echo "Corrija as falhas antes de executar docker compose."
  exit 1
fi
echo "Ambiente apto para o RAGFlow v1.1.0. Avisos: ${AVISOS}."
exit 0
