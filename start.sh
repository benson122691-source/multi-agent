#!/bin/sh
# 容器啟動腳本
#
# 有兩種情況：
#   1. docker compose：SANDBOX_URL 指向另一個容器（http://sandbox:8001），這裡只啟動主程式
#   2. 單一容器的平台（Hugging Face Spaces 等）：沒設定 SANDBOX_URL，
#      就在同一個容器裡用背景程序跑隔離抓取服務，只聽 127.0.0.1，外面連不到
set -e

SANDBOX_URL="${SANDBOX_URL:-http://127.0.0.1:8001}"
export SANDBOX_URL

case "$SANDBOX_URL" in
  http://127.0.0.1:*|http://localhost:*)
    # 啟動抓取服務時拿掉 API 金鑰，維持「抓可疑網頁的程式拿不到金鑰」的設計
    env -u GEMINI_API_KEY -u ANTHROPIC_API_KEY \
      uvicorn sandbox.service:app --host 127.0.0.1 --port 8001 &
    ;;
esac

exec uvicorn api.main:app --host 0.0.0.0 --port "${PORT:-8000}"
