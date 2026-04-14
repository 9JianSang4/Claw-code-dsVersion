#!/bin/bash
cd "$(dirname "$0")"
./target/debug/claw.exe --model "openai/deepseek-chat" "$@"