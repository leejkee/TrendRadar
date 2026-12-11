#!/usr/bin/env bash
set -euo pipefail

theme_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_dir=$(cd -- "$theme_dir/../.." && pwd)

compose=(docker compose -p trendradar-jandan --env-file "$theme_dir/default.env")
if [[ $# -gt 0 ]]; then
  if [[ ! -f "$1" || ! -r "$1" ]]; then
    printf '无法读取部署配置 %s\n' "$1" >&2
    exit 1
  fi
  compose+=(--env-file "$1")
fi
compose+=(-f "$repo_dir/docker/docker-compose-build.yml" -f "$theme_dir/compose.yaml")
"${compose[@]}" up -d --build trendradar trendradar-mcp
"${compose[@]}" ps
