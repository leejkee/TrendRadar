#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
theme=${1:-}

if [[ ! "$theme" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ || $# -gt 2 ]]; then
  printf '用法：%s <主题> [环境文件]\n' "$0" >&2
  exit 1
fi

script="$repo_dir/scripts/$theme/deploy.sh"
if [[ ! -f "$script" ]]; then
  printf '找不到部署主题 %s\n' "$theme" >&2
  exit 1
fi

exec bash "$script" "${@:2}"
