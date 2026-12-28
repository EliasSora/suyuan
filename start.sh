#!/usr/bin/env bash
# 溯源伴学 · 一键启动
#   ./start.sh                 建 .venv、装依赖、起服务（默认 0.0.0.0:8000）
#   PORT=9000 ./start.sh       换端口
#   SKIP_INSTALL=1 ./start.sh  已经装过依赖，跳过 pip
#   HOST=127.0.0.1 ./start.sh  只允许本机访问（默认 0.0.0.0 = 同 Wi-Fi 可访问）
#   跨公网访问（不在同一个网络）：见《跨网访问说明.md》
set -euo pipefail
cd "$(dirname "$0")"

PY="${PYTHON:-python3}"

# 1) 虚拟环境（有就复用，没有就建；建不了就退回当前解释器）
if [ ! -d ".venv" ] && [ "${USE_VENV:-1}" = "1" ]; then
  if "$PY" -m venv .venv 2>/dev/null; then
    echo "[start] 已创建 .venv"
  else
    echo "[start] 无法创建 .venv（缺少 python3-venv？），改用当前解释器"
  fi
fi
if [ -d ".venv" ]; then
  # shellcheck disable=SC1091
  source ".venv/bin/activate"
fi

# 2) 依赖
if [ "${SKIP_INSTALL:-0}" != "1" ]; then
  echo "[start] 安装依赖（首次较慢，可加 SKIP_INSTALL=1 跳过）"
  python -m pip install -q --upgrade pip
  python -m pip install -q -r requirements.txt
fi

# 3) 可选配置
if [ ! -f ".env" ]; then
  echo "[start] 未检测到 .env：全部走离线规则/检索引擎。"
  echo "[start] 需要 AI 引擎时：cp .env.example .env 后填入 LLM_API_KEY（可选 ASR / 搜索 / B站 SESSDATA）"
fi

# 4) 起服务（默认 0.0.0.0：本机 + 同 Wi-Fi 的手机/平板都能访问）
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8000}"
echo "[start] 溯源伴学启动中…（Ctrl+C 停止）"
HOST="$HOST" PORT="$PORT" python scripts/net_info.py "$PORT" || true
exec python -m uvicorn backend.main:app --host "$HOST" --port "$PORT"
