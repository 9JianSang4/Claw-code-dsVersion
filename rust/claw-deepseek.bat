@echo off
cd /d "%~dp0"
.\target\debug\claw.exe --model "openai/deepseek-chat" %*