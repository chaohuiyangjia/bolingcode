# BolingCode 1.1 — 属于自己的 Agent 终端 CLI

能写代码、能干活的本地 AI 命令行工具。**内核是从 MIT 开源项目 Reasonix 源码全量改名后自行编译的独立产品**——二进制里搜不到任何 Reasonix 字样（含 UI、报错、帮助、模块名、甚至编译路径）。

## 内核来源与合法性

- 上游：`esengine/DeepSeek-Reasonix` 的 `main-v2`（1.x 稳定线），**MIT 许可，官方明确欢迎 fork**。因上游已于 2026-11-12 停止维护，本产品基于其最终稳定代码独立构建。
- 改造方式：源码级全量改名 `reasonix→bolingcode` / `Reasonix→BolingCode` / `REASONIX→BOLINGCODE`，覆盖 2.2 万+ 处（模块路径、目录名、配置键、环境变量、UI 字符串、帮助、报错、内嵌文档），再用 Go 1.26 重新编译。
- 保留：LICENSE 里的原作者版权声明（MIT 要求）。源码与构建工具在 `_build/bolingcode-src`（工作区），原始源码备份在 `_build/reasonix-src-pristine.tar.gz`。
- 结果：`bolingcode-cli.exe`（约 100MB，CGO_ENABLED=0 静态单文件）。品牌扫描：Reasonix / reasonix / REASONIX **均为 0**；BolingCode 1954 处、bolingcode 1678 处。

## 目录结构

```
BolingCode1.1/
├── 一键启动-BolingCode1.1.bat   ← 双击这个启动（主入口）
├── README.md
├── bin/
│   └── bolingcode-cli.exe        ← 自研内核（全量改名后重新编译）
├── home/                         ← 自包含配置（BOLINGCODE_HOME 指向这里）
│   ├── config.toml               ← provider 定义、BolingCode 身份、配色
│   └── .env                      ← 连接密钥（含大厂 API key 占位）
├── workspace/
│   └── bolingcode.toml           ← 工作区/权限配置（新内核认这个文件名）
└── 资料归档/
    └── 参考设计-Reasonix项目1.bat ← 条幅设计来源（仅参考）
```

## 使用方法

1. **直接双击**：默认以 `workspace\` 为工作目录。
2. **拖拽文件夹到图标上**：以拖入的文件夹为工作目录（在哪个项目里干活，就把哪个文件夹拖上去）。
3. 启动后选模型：

**本地模型（动态自检）** — 启动时扫描常见端口 + `home\probe_ports.txt` 自定义端口的 `/v1/models`，只列出**当前真实在线**的模型。菜单显示的名字来自 `home\model_aliases.txt`（`端口=友好名`，未配置则显示 gguf 文件名）。请求仍使用服务返回的真实 model id，别名只影响显示。

**大厂 API**（需先在 `home\.env` 填对应 key）：
- DeepSeek Chat、OpenAI GPT-4o、通义千问 Plus、Kimi、智谱 GLM（每个大厂只出现一次，编号随本地端口数量自动顺延）

**其他**：`[c]` 手输 provider 名　`[0]` 默认模型

## 身份、配色与状态栏

- **模型身份**：`[agent] system_prompt` 设为 BolingCode，实测问它名字回答 `BolingCode`。
- **交互界面**：`◆ BolingCode`（原 `◆ Reasonix`）——已随源码改名彻底解决，不再是硬编码遗留。
- **会话顶部条幅**：进入 TUI 后顶部固定显示启动器同款 ASCII 条幅（绿框 + 粉色 `BOLINGCODE` + 绿色 `Boling Quant` + 白色署名），下方保留 `◆ bolingcode · 模型别名` 与提示行；终端宽度不足 94 列时自动切换为紧凑双色条幅。`/cls` 清屏后也会重新显示。
- **荧光绿主题（本次重编译）**：源码新增 `boling` 主题（accent `#39ff14` 荧光绿），并设为默认；`config.toml` 的 `[ui]` 段设 `theme = "dark"` + `theme_style = "boling"`。输入框上下的**双横线**、`❯` 提示符、spinner 全部变荧光绿。**注意**：`theme_style` 必须写在 `[ui]` 段内才生效，放顶层无效。可选值：`boling | graphite | aurora | slate | carbon | nocturne | amber`。环境变量 `BOLINGCODE_THEME_STYLE` 可临时覆盖。
- **状态栏指标（本次重编译）**：底部第二行新增 `SPEED`（本轮 token 生成速度，如 `23.5 tok/s`，绿色）与 `CACHE`（prompt 缓存命中率 `turn hit X%`，本地 llama.cpp 实测返回 `cached_tokens` 字段，第一轮 0%、之后随前缀缓存上升）。原有 `CTX` / `COMPACT` 保留。
- **模型名显示**：`MODEL` 行显示真实模型名 + 版本 + 量化（如 `Qwen4 35B A3B Q4_K_M`、`DeepSeek Chat - deepseek-chat`），不再显示完整 gguf 路径或内部 provider id。别名在 `home\model_aliases.txt` 维护：`5090=...` / `5091=...` 管本地端口，`bc-glm=...` 等管云端 API；内核 `--model-label` 只替换显示、不改实际请求 model id。
- **左右气泡对话**：用户提问右对齐洋红色气泡，助手回答左对齐绿色气泡；气泡只改背景色，不改变复制到剪贴板的文本。
- **工作模式（本次重编译）**：原 `YOLO`（全工具自动批准）在界面上统一显示为 `chaohuiyangjia`，`❯` 提示符改荧光绿（区别于原红色 YOLO）；`Plan` 标签改紫色；`Workspace` 保持荧光绿，`Read only` 为只读模式（不写文件）。`Shift+Tab` 循环 read-only → workspace → chaohuiyangjia → plan，`Ctrl+Y` 直接切换 chaohuiyangjia。
- **CTX / COMPACT 含义**：
  - `CTX 4.2K (1%)` = 当前对话已占用的上下文 token 数（4.2K）及占窗口的百分比。窗口大小由 provider 的 `context_window` 决定，**本次已按服务实际上限拉满**：5091=262144（256K）、5090=65536（64K）。
  - `COMPACT 80%` = `[agent] compact_ratio = 0.8`，即上下文用到 80% 时内核自动把早期历史压缩成摘要，腾出空间避免溢出。显示的数字是"距离触发压缩还剩多少百分点"（刚开始是 80%，越接近 0 越危险）。想更晚压缩可把 `compact_ratio` 调到 0.9。

## 可迁移 / 自包含原理

- `BOLINGCODE_HOME=<本目录>\home` 让内核读取项目内的 `config.toml` 和 `.env`，不碰全局配置。
- **整个 `BolingCode1.1` 文件夹可以整体拷走**，换机器双击即用，多开互不影响。
- 内核是静态单文件，不需要额外安装 Python / Go / 依赖。

## 大厂 API 配置方法

1. 编辑 `home\.env`，填对应行，例如 `BOLINGCODE_DEEPSEEK_KEY=sk-xxxxxxxx`。
2. 变量：DeepSeek=`BOLINGCODE_DEEPSEEK_KEY`、OpenAI=`BOLINGCODE_OPENAI_KEY`、通义=`BOLINGCODE_DASHSCOPE_KEY`、Kimi=`BOLINGCODE_MOONSHOT_KEY`、智谱=`BOLINGCODE_ZHIPU_KEY`。
3. 重新双击启动器选对应编号。未填 key 会提示，调用会因 401 失败。
4. 增删模型/服务商：编辑 `config.toml` 的 `[[providers]]` 块（`name` 即菜单传给 `--model` 的 provider 名）。

## 注意事项

- `--model` 只认 `config.toml` 里 `[[providers]].name` 定义的 **provider 名**；本地端口走 `--endpoint` + `--model-id`，不依赖 config 里的 provider。
- 本地端口通常是单模型 llama.cpp 服务，会忽略请求里的 model 名直接返回已加载模型；`--model-label` 只改状态栏显示，不影响请求。
- `config.toml` 与 `.env` 的密钥变量名已配套改成 `BOLINGCODE_*` 前缀，两边必须一致才能读到 key。
- 启动器正文保持纯 ASCII（除 `█` 方块），改动后另存为 UTF-8 + CRLF。
