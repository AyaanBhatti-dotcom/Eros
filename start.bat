@echo off
SET DIR=%~dp0
SET MODEL=%DIR%models\nous-hermes-2-mistral-7b-dpo.Q4_K_M.gguf
SET BINARY=%DIR%windows\llama-server.exe

echo ============================================
echo          CyberAssist - Local AI
echo ============================================
echo Starting server at http://127.0.0.1:8080
echo ============================================

START "" "%BINARY%" -m "%MODEL%" --host 127.0.0.1 --port 8080 -c 4096 -ngl 35 --temp 0.3

timeout /t 4 /nobreak
start http://127.0.0.1:8080
