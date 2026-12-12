<p align="center">
  <strong>BolingCode</strong>
</p>

<p align="center">
  终端里的 AI 编程 Agent。写代码、跑命令、管文件 —— 由任意 OpenAI 兼容模型驱动，本地或云端均可。
</p>

<p align="center">
  <a href="./README.md">English</a>
</p>

---

## 简介

BolingCode 是一个终端原生的 AI 编程 Agent：读写代码、执行 Shell 命令、搜索文件，
并进行具备完整上下文感知的多轮对话。类似 OpenCode / Claude Code，但完全开源、不绑定模型。

它使用 OpenAI Chat Completions 协议，因此可对接：

- **本地模型** —— llama.cpp、Ollama、vLLM、LM Studio，或任何暴露 `/v1/chat/completions` 的本地服务（无需密钥）
- **云端服务** —— OpenAI、DeepSeek 及任何兼容端点（需自备密钥）

> **本项目不含任何密钥。** 提供方由你自己配置，仓库里不会提交任何秘密。

## 特性

- **终端 TUI**，实时状态栏：`CTX`、`COMPACT`、`SPEED`（tok/s）、`CACHE` 命中率
- **上下文管理** —— 按可配置比例自动压缩，默认大上下文窗口
- **荧光绿 boling 主题** —— 高对比、护眼
- **Agent 循环** —— 文件编辑、Shell 执行、搜索、多步任务
- **模型无关** —— 通过 TOML 配置任意 OpenAI 兼容提供方
- **单文件静态二进制** —— 无运行时依赖

## 安装

### 方式一 —— `go install`（推荐，需 Go 1.26+）

```bash
go install github.com/chaohuiyangjia/bolingcode/cmd/bolingcode@latest
```

确保 `$(go env GOPATH)/bin` 在 `PATH` 中，然后运行：

```bash
bolingcode
```

### 方式二 —— 源码编译

```bash
git clone https://github.com/chaohuiyangjia/bolingcode.git
cd bolingcode
go build -o bolingcode ./cmd/bolingcode
./bolingcode
```

Windows 下产物为 `bolingcode.exe`。

## 零配置使用本地模型（`--endpoint`）

把 BolingCode 指向任意运行中的 OpenAI 兼容服务（llama.cpp、Ollama、vLLM、LM Studio），
无需编辑任何配置文件：

```bash
bolingcode --endpoint http://127.0.0.1:8080/v1 --model-id qwen2.5:7b
```

`--endpoint` 是服务的基础地址（以 `/v1` 结尾），`--model-id` 是服务提供的模型 id。
省略 `--model-id` 则使用服务默认模型。print 模式同样可用：
`bolingcode --endpoint ... -p "你的任务"`。

`examples/windows/` 里的 Windows 启动器会自动扫描常见本地端口，
列出你机器上**真实在运行**的模型供选择——端口不再写死。

## 配置提供方（本地模型无需密钥）

BolingCode 从项目目录读取 `bolingcode.toml`（也可通过 `BOLINGCODE_HOME` 指定）。
最小本地模型配置：

```toml
[providers.local]
type = "openai"
base_url = "http://127.0.0.1:8080/v1"
model = "your-local-model"
context_window = 65536
api_key_env = ""        # 本地服务通常无需密钥
```

付费提供方请把密钥放进环境变量（切勿写进仓库）：

```bash
export DEEPSEEK_API_KEY=sk-...     # Windows: setx DEEPSEEK_API_KEY sk-...
```

完整变量见 `.env.example`，详细配置见 `docs/` 目录。

## 状态栏字段

| 字段 | 含义 |
|-------|------|
| `CTX` | 当前上下文 token / 上下文窗口 |
| `COMPACT` | 自动压缩阈值（窗口百分比） |
| `SPEED` | token 生成速度（tokens/秒） |
| `CACHE` | 提示缓存命中率（本轮 / 会话均值） |

## 许可与致谢

MIT 许可，见 [LICENSE](./LICENSE) 与
[THIRD_PARTY_NOTICES.md](./THIRD_PARTY_NOTICES.md)。

本项目基于 MIT 许可的 [Reasonix](https://github.com/esengine/DeepSeek-Reasonix) 项目构建，
感谢 Reasonix 贡献者的工作；原始版权声明按 MIT 要求保留在 `LICENSE` 中。
