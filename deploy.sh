#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
env_file=${1:-"$repo_dir/docker/.env"}

if [[ ! -r "$env_file" ]]; then
  printf '无法读取部署配置 %s\n' "$env_file" >&2
  exit 1
fi

compose=(docker compose --env-file "$env_file" -f "$repo_dir/docker/docker-compose-build.yml")
"${compose[@]}" up -d --build trendradar
"${compose[@]}" ps trendradar
