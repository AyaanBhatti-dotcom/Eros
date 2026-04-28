#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OS="$(uname)"

if [ "$OS" = "Darwin" ]; then
    BINARY="$SCRIPT_DIR/mac/llama-cli"
    export DYLD_LIBRARY_PATH="$SCRIPT_DIR/mac"
else
    BINARY="$SCRIPT_DIR/linux/llama-cli"
    export LD_LIBRARY_PATH="$SCRIPT_DIR/linux"
fi

chmod +x "$BINARY"

TOTAL_RAM=$(free -m 2>/dev/null | awk '/Mem:/{print $2}' || sysctl -n hw.memsize | awk '{print int($1/1024/1024)}')
if [ "$TOTAL_RAM" -lt 12000 ]; then
    CTX=4096
    GPU_LAYERS=20
else
    CTX=8192
    GPU_LAYERS=35
fi

SYSTEM_PROMPT=$(cat "$SCRIPT_DIR/system_prompt.txt")

clear

awk 'NR%2==0' "$SCRIPT_DIR/angel.txt"

echo ""
echo "  ╔═══════════════════════════════════════╗"
echo "  ║             E R O S  v1.0             ║"
echo "  ║     Everything goes in. Nothing out.  ║"
echo "  ╠═══════════════════════════════════════╣"
echo "  ║  OS     : $OS"
echo "  ║  RAM    : ${TOTAL_RAM}MB"
echo "  ║  CTX    : $CTX tokens"
echo "  ║  GPU    : $GPU_LAYERS layers offloaded"
echo "  ║  Model  : Nous-Hermes-2 Mistral 7B"
echo "  ╠═══════════════════════════════════════╣"
echo "  ║  Type your message and press Enter    ║"
echo "  ║  Ctrl+C to exit — session collapses   ║"
echo "  ╚═══════════════════════════════════════╝"
echo ""

trap "
  clear
  echo ''
  echo '  ╔═══════════════════════════════════════╗'
  echo '  ║         SESSION COLLAPSED             ║'
  echo '  ║    All data lost beyond the horizon   ║'
  echo '  ╚═══════════════════════════════════════╝'
  echo ''
  rm -rf /tmp/llama* /tmp/eros.gguf 2>/dev/null
  kill 0 2>/dev/null
  exit 0
" INT TERM EXIT

"$BINARY" \
  -m "$SCRIPT_DIR/models/Nous-Hermes-2-Mistral-7B-DPO.Q4_K_M.gguf" \
  -c $CTX \
  -ngl $GPU_LAYERS \
  --temp 0.3 \
  --system-prompt "$SYSTEM_PROMPT" \
  --conversation \
  --no-display-prompt \
  -p "You are Eros, an expert cybersecurity AI. You are direct, technical, and thorough. Ready." \
  2>/dev/null
