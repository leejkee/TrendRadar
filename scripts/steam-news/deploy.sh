#!/usr/bin/env bash
set -euo pipefail

theme_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_dir=$(cd -- "$theme_dir/../.." && pwd)
env_file=${1:-"$repo_dir/docker/.env"}

if [[ ! -r "$env_file" ]]; then
  printf '无法读取部署配置 %s\n' "$env_file" >&2
  exit 1
fi

compose=(docker compose -p trendradar-steam-news --env-file "$env_file"
  -f "$repo_dir/docker/docker-compose-build.yml" -f "$theme_dir/compose.yaml")
"${compose[@]}" up -d --build steam-rss trendradar trendradar-mcp
"${compose[@]}" ps
