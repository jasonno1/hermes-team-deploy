#!/bin/bash
# Hermes 团队运维脚本 — 批量管理 Profile Gateway 进程
# 从 README 提取 — 完整版见仓库文档 §7.7

HERMES_HOME="$HOME/.hermes"
declare -A PORTS=(
  ["alice"]=8642 ["bob"]=8643 ["carol"]=8644
)

case "${1:-status}" in
  status)
    for profile in "${!PORTS[@]}"; do
      port=${PORTS[$profile]}
      pid=$(lsof -Pi :$port -sTCP:LISTEN -t 2>/dev/null)
      if [ -n "$pid" ]; then
        echo "✅ $profile → port $port (PID $pid)"
      else
        echo "❌ $profile → port $port (未运行)"
      fi
    done
    ;;
  stop)
    target=${2:-all}
    [ "$target" = "all" ] && pkill -f "hermes gateway run" && echo "✅ all stopped" || \
      kill $(lsof -Pi :${PORTS[$target]} -sTCP:LISTEN -t 2>/dev/null) 2>/dev/null
    ;;
  check)
    for profile in "${!PORTS[@]}"; do
      dir="$HERMES_HOME/profiles/$profile"
      [ -f "$dir/config.yaml" ] && [ -f "$dir/.env" ] && echo "✅ $profile" || echo "❌ $profile"
    done
    ;;
esac
