#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
theme_pattern='^[a-z0-9]+(-[a-z0-9]+)*$'
shopt -s nullglob
themes=()
for script in "$repo_dir"/scripts/*/deploy.sh; do
  theme_dir=${script%/deploy.sh}
  theme=${theme_dir##*/}
  if [[ -f "$script" && "$theme" =~ $theme_pattern && "$theme" != all ]]; then
    themes+=("$theme")
  fi
done

usage() {
  printf '用法：%s <主题> [环境文件]\n      %s all [环境文件目录]\n' "$0" "$0"
  printf '可用主题：'
  printf ' %s' "${themes[@]}"
  printf '\n'
}

theme=${1:-}
if [[ "$theme" == --help && $# -eq 1 ]]; then
  usage
  exit 0
fi
if [[ ! "$theme" =~ $theme_pattern || $# -gt 2 ]]; then
  usage >&2
  exit 1
fi

if [[ "$theme" != all ]]; then
  script="$repo_dir/scripts/$theme/deploy.sh"
  if [[ ! -f "$script" ]]; then
    printf '找不到部署主题 %s\n' "$theme" >&2
    usage >&2
    exit 1
  fi

  exec bash "$script" "${@:2}"
fi

if [[ ${#themes[@]} -eq 0 ]]; then
  printf '没有可部署的主题\n' >&2
  exit 1
fi

env_dir=${2:-}
if [[ -n "$env_dir" ]]; then
  if [[ ! -d "$env_dir" ]]; then
    printf '找不到环境文件目录 %s\n' "$env_dir" >&2
    exit 1
  fi
  for theme in "${themes[@]}"; do
    env_file="$env_dir/$theme.env"
    if [[ ! -f "$env_file" || ! -r "$env_file" ]]; then
      printf '无法读取部署配置 %s\n' "$env_file" >&2
      exit 1
    fi
  done
fi

status=0
for theme in "${themes[@]}"; do
  printf '部署主题 %s\n' "$theme"
  args=()
  if [[ -n "$env_dir" ]]; then
    args=("$env_dir/$theme.env")
  fi
  if ! bash "$repo_dir/scripts/$theme/deploy.sh" "${args[@]}"; then
    printf '部署主题 %s 失败\n' "$theme" >&2
    status=1
  fi
done
exit "$status"
