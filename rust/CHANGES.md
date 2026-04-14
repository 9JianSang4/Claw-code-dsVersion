# Claw Code DeepSeek 版本修改说明

## 概述
此版本修改了原始的 Claw Code 项目，使其能够支持 DeepSeek API（OpenAI 兼容接口）。主要修改包括修复 max_tokens 限制问题和配置调整。

## 修改内容

### 1. 修复 max_tokens 限制问题
**文件**: `crates/api/src/providers/mod.rs` (第232-244行)

**问题**: DeepSeek API 限制 `max_tokens` 范围为 [1, 8192]，但原始代码默认使用 64,000。

**修改**:
```rust
pub fn max_tokens_for_model(model: &str) -> u32 {
    model_token_limit(model).map_or_else(
        || {
            let canonical = resolve_model_alias(model);
            if canonical.contains("opus") {
                32_000
            } else if canonical.contains("deepseek") {
                // DeepSeek API限制max_tokens范围为[1, 8192]
                8_192
            } else {
                64_000
            }
        },
        |limit| limit.max_output_tokens,
    )
}
```

### 2. 统一使用 API 层的 max_tokens_for_model 函数
**文件**: `crates/rusty-claude-cli/src/main.rs`

**修改**:
- 添加导入: `max_tokens_for_model` 到 `use api::{}` 语句中
- 删除 CLI 层的本地 `max_tokens_for_model` 函数定义（如果存在）

### 3. 环境配置示例
创建 `.env` 文件:
```
OPENAI_API_KEY=你的_deepseek_api密钥
OPENAI_BASE_URL=https://api.deepseek.com
ANTHROPIC_API_KEY=
```

## 使用方法

### 编译项目
```bash
cargo build
```

### 使用 DeepSeek API
```bash
# 命令行模式
./target/debug/claw.exe --model "openai/deepseek-chat" "你的问题"

# REPL 交互模式
./target/debug/claw.exe --model "openai/deepseek-chat"
```

### 便捷脚本
创建 `claw-deepseek.sh`:
```bash
#!/bin/bash
cd "$(dirname "$0")"
./target/debug/claw.exe --model "openai/deepseek-chat" "$@"
```

创建 `claw-deepseek.bat`:
```batch
@echo off
cd /d "%~dp0"
.\target\debug\claw.exe --model "openai/deepseek-chat" %*
```

## 注意事项

1. **必须使用 `--model` 参数**: 启动时必须指定 `--model "openai/deepseek-chat"`，否则会使用默认的 Anthropic 模型。

2. **API 密钥**: 需要从 https://platform.deepseek.com/api_keys 获取有效的 DeepSeek API 密钥。

3. **环境变量冲突**: 确保 `ANTHROPIC_API_KEY` 环境变量未设置或为空，否则 claw 可能优先使用 Anthropic provider。

4. **模型前缀**: 使用 `openai/` 前缀告诉 claw 使用 OpenAI 兼容的 provider。

## 验证

测试 API 连接:
```bash
curl https://api.deepseek.com/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -d '{"model": "deepseek-chat", "messages": [{"role": "user", "content": "Hello"}], "max_tokens": 10}'
```

测试 claw:
```bash
./target/debug/claw.exe --model "openai/deepseek-chat" "Hello"
```

## 故障排除

### 403 Forbidden 错误
- 检查 API 密钥是否正确
- 确保 `ANTHROPIC_API_KEY` 未设置
- 验证 `.env` 文件是否在正确位置

### 400 Bad Request - Invalid max_tokens
- 确认已正确修改 `max_tokens_for_model` 函数
- 重新编译项目: `cargo build`

### 使用默认 Anthropic 模型
- 启动时必须包含 `--model "openai/deepseek-chat"` 参数
- 检查环境变量配置

## 版本信息
- 基于原始 Claw Code 项目修改
- 适配 DeepSeek API (OpenAI 兼容)
- 修改日期: 2026-04-14