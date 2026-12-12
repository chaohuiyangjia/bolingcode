<div align="center">

```
██████╗  ██████╗ ██╗     ██╗███╗   ███╗███████╗
██╔══██╗██╔═══██╗██║     ██║████╗ ████║██╔════╝
██████╔╝██║   ██║██║     ██║██╔████╔██║███████╗
██╔══██╗██║   ██║██║     ██║██║╚██╔╝██║╚════██║
██████╔╝╚██████╔╝███████╗██║██║ ╚═╝ ██║███████║
╚═════╝  ╚═════╝ ╚══════╝╚═╝╚═╝     ╚═╝╚══════╝
```

# BolingCode · 1.1

**能写代码、能干活的本地 AI Agent 终端 —— 双击即用，模型自选，密钥自持。**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-1.1-brightgreen.svg)](../../tree/main)
[![Platform](https://img.shields.io/badge/platform-Windows%20x64-blue.svg)](#-环境要求)
[![Built with Go](https://img.shields.io/badge/built%20with-Go-00ADD8.svg)](#-内核来源与合法性)

</div>

---

> **一句话介绍**：把一个大模型装进带状态的终端里 —— 记住上下文、自动压缩历史、实时显示生成速度与缓存命中，还能直接读写你的项目文件。整个程序是一个约 100 MB 的静态 exe，**不需要安装 Python / Go / Node 或任何依赖，解压双击就能用**。

## ✨ 为什么选择 BolingCode

| 特性 | 说明 |
|---|---|
| 🖱️ 双击即用 | 一个 exe + 一个启动器，解压到任意文件夹双击就跑，零环境配置 |
| 🧠 本地模型优先 | 启动即探测本机 `5090 / 8080 / 8000 / 11434` 等端口，只列出真实在线的模型，选中直接对话 |
| ☁️ 大厂 API 兜底 | DeepSeek / OpenAI / 通义千问 / Kimi / 智谱，填好 key 即用，每家只出现一次 |
| 💬 气泡式对话 | 用户洋红气泡右对齐、助手绿色气泡左对齐，多轮对话一眼看清 |
| 📊 状态栏全指标 | `CTX` 上下文占用 · `COMPACT` 压缩阈值 · `SPEED` 生成速度 · `CACHE` 命中率 |
| 🎨 荧光绿主题 | 自研 `boling` 主题，输入框双横线、提示符、spinner 统一荧光绿 |
| 🔒 密钥自持不外泄 | 配置全部自包含，真实密钥只在本地 `.env`，仓库仅提供空模板 |
| 📦 整体可迁移 | 整个文件夹拷走、拖走、换机器双击照用，多开互不影响 |

## 🚀 快速开始

### 1. 获取程序

从本仓库 `main` 分支下载整个文件夹（Code → Download ZIP），或用 Git：

```bash
git clone https://github.com/chaohuiyangjia/bolingcode.git
```

需要的只是 `BolingCode1.1` 这个文件夹，其余可忽略。

### 2. 启动

双击 `一键启动-BolingCode1.1.bat`：

- **直接双击** → 以 `workspace\` 为工作目录
- **把任意项目文件夹拖到 bat 图标上** → 以拖入的文件夹为工作目录（在哪个项目里干活，就拖哪个进来）

### 3. 选模型

启动后菜单分三类：

**本地模型（动态自检）** — 扫描常见端口 + `home\probe_ports.txt` 里自定义的端口，请求 `/v1/models`，只列出**当前真实在线**的模型。显示名取自 `home\model_aliases.txt`（`端口=友好名`，未配置则显示 gguf 文件名）；请求仍使用服务返回的真实 model id，别名只影响显示。

**大厂 API** — 需先在 `home\.env` 填对应 key（见下方配置）：DeepSeek Chat、OpenAI GPT-4o、通义千问 Plus、Kimi、智谱 GLM。

**其他** — `[c]` 手输 provider 名　`[0]` 默认模型。

## 🖥️ 界面预览

进入对话后顶部固定显示 ASCII 条幅（绿框 + 粉色 `BOLINGCODE` + 绿色副标题 + 白色署名），终端宽度不足 94 列时自动切换为紧凑双色条幅。

底部状态栏从左到右：

```
◆ bolingcode · Qwen4        ← 当前身份与模型别名
_CTX 4.2K (1%)  COMPACT 80%  SPEED 23.5 tok/s  CACHE 12%
❯ 输入你的问题...
```

| 指标 | 含义 |
|---|---|
| `CTX` | 当前对话已占用的上下文 token 数及窗口占比，窗口大小按 provider 实际上限拉满（本地最高 256K） |
| `COMPACT` | 上下文用到该比例时自动把早期历史压缩成摘要；显示数字是"距离触发压缩还剩多少百分点"，越接近 0 越危险 |
| `SPEED` | 本轮 token 生成速度（tok/s） |
| `CACHE` | prompt 缓存命中率，本地 llama.cpp 实测返回 `cached_tokens` 字段，首轮 0%、之后随前缀缓存上升 |

**身份与配色**：`[agent] system_prompt` 设为 BolingCode，实测问它名字会回答 `BolingCode`。默认 `boling` 荧光绿主题，输入框双横线、`❯` 提示符、spinner 全部荧光绿；用户气泡洋红、助手气泡绿色（气泡只改背景，不影响复制到剪贴板的文本）。

**工作模式**：`Shift+Tab` 循环 `read-only → workspace → chaohuiyangjia → plan`；`Ctrl+Y` 直接切换到 `chaohuiyangjia`（全工具自动批准，提示符荧光绿）；`Read only` 不写文件；`Plan` 标签紫色。

## ⚙️ 配置说明

### 大厂 API key

编辑 `home\.env`，填入对应行（仓库里只有空的 `.env.example`，真实 `.env` 不会上传）：

| 服务商 | 环境变量 |
|---|---|
| DeepSeek | `BOLINGCODE_DEEPSEEK_KEY` |
| OpenAI | `BOLINGCODE_OPENAI_KEY` |
| 通义千问 | `BOLINGCODE_DASHSCOPE_KEY` |
| Kimi | `BOLINGCODE_MOONSHOT_KEY` |
| 智谱 GLM | `BOLINGCODE_ZHIPU_KEY` |

填好后重新双击启动器选对应编号。未填 key 会提示，调用会因 401 失败。

### 本地端口与别名

- `home\probe_ports.txt`：一行一个端口或完整 URL，补充自动探测之外的端口。
- `home\model_aliases.txt`：`端口=显示名` 管本地端口，`provider名=显示名` 管云端 API。内核 `--model-label` 只替换显示，不改实际请求的 model id。

### 主题

`config.toml` 的 `[ui]` 段设 `theme = "dark"` + `theme_style = "boling"`。**注意** `theme_style` 必须写在 `[ui]` 段内才生效。可选值：`boling | graphite | aurora | slate | carbon | nocturne | amber`，环境变量 `BOLINGCODE_THEME_STYLE` 可临时覆盖。

## 📁 目录结构

```
BolingCode1.1/
├── 一键启动-BolingCode1.1.bat   ← 双击这个启动（主入口）
├── README.md
├── LICENSE                       ← MIT 许可（含上游署名）
├── bin/
│   ├── bolingcode-cli.exe        ← 自研内核（静态单文件）
│   └── bolingcode-cli-next.exe   ← 新版内核（启动时优先使用）
├── home/                         ← 自包含配置（BOLINGCODE_HOME 指向这里）
│   ├── config.toml               ← provider 定义、身份、配色
│   ├── .env.example              ← 密钥模板（空值，可安全公开）
│   ├── .env                      ← 真实密钥（本地自有，不随仓库分发）
│   ├── model_aliases.txt         ← 模型显示别名
│   └── probe_ports.txt           ← 自定义探测端口
├── workspace/
│   └── bolingcode.toml           ← 工作区/权限配置
└── 资料归档/
    └── 参考设计-Reasonix项目1.bat ← 条幅设计来源（仅参考）
```

## 📦 可迁移 / 自包含原理

- `BOLINGCODE_HOME=<本目录>\home` 让内核读取项目内的 `config.toml` 和 `.env`，不碰全局配置。
- 内核为静态单文件（`CGO_ENABLED=0`），无需额外运行时。
- 整个文件夹可以整体拷走，换机器双击即用；多开时各窗口用不同 `--dir` 即可互不干扰。
- 启动器全部使用相对路径（`%~dp0`），不含写死的绝对路径，搬到哪里都能跑。

## 🔧 环境要求

- **操作系统**：Windows x64
- **本地模型**（可选）：本机已运行的 OpenAI 兼容服务（llama.cpp / Ollama / vLLM 等），暴露 `/v1/models`
- **大厂 API**（可选）：对应服务商的 API key
- 无需 Python / Go / Node，无需联网安装依赖

## ⚖️ 内核来源与合法性

- 上游：`esengine/DeepSeek-Reasonix` 的 `main-v2`（1.x 稳定线），**MIT 许可，官方明确允许 fork**。因上游停止维护，本产品基于其最终稳定代码独立构建。
- 改造：源码级全量改名 `reasonix→bolingcode`（含模块路径、目录名、配置键、环境变量、UI 字符串、帮助、报错、内嵌文档），再用 Go 重新编译。二进制中不含任何 Reasonix 字样。
- 合规：保留上游版权声明（MIT 要求），见 [LICENSE](LICENSE)。本仓库为开源分发，不含任何真实密钥。

## 📝 注意事项

- `--model` 只认 `config.toml` 里 `[[providers]].name` 定义的 provider 名；本地端口走 `--endpoint` + `--model-id`，不依赖 config 里的 provider。
- 本地端口多为单模型服务，会忽略请求里的 model 名直接返回已加载模型；`--model-label` 只改状态栏显示，不影响请求。
- `config.toml` 与 `.env` 的密钥变量名统一为 `BOLINGCODE_*` 前缀，两边必须一致才能读到 key。
- 启动器正文保持纯 ASCII（除 `█` 方块），编码为 UTF-8 + CRLF，修改后请保持该格式。

---

<div align="center">

Made with ❤️ by BolingQuant · `chaohuiyangjia`

MIT License · 保留上游 Reasonix 版权声明

</div>
