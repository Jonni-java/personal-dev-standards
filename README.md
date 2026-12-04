# Personal Dev Standards（个人 AI / Agent 全局协作与开发规范）

一份纯 Markdown 编写的通用开发协作规范（无特定工具专有语法），可直接被 **Antigravity、Codex、Claude Code、Gemini CLI、Cursor** 等所有 AI / Agent 读取并严格执行。

## 目录结构

- `AGENTS.md`：全局开发与协作规范正文（唯一维护源文件）
- `install.sh`：一键安装与同步脚本，通过软链接同步到各 Agent 全局配置目录

## 1. 推送到你的 Gitee 仓库

在 Gitee 上新建一个空仓库（例如 `personal-dev-standards`）后，在本目录执行：

```bash
git remote add origin https://gitee.com/<你的Gitee用户名>/personal-dev-standards.git
git branch -M main
git push -u origin main
```

## 2. 本机安装或更新（或在新机器克隆后安装）

```bash
git clone https://gitee.com/<你的Gitee用户名>/personal-dev-standards.git
cd personal-dev-standards
chmod +x install.sh
./install.sh
```

也可以在任意联网机器通过环境变量直接一行命令安装或更新：

```bash
REPO_URL=https://gitee.com/<你的Gitee用户名>/personal-dev-standards.git \
  bash -c "$(curl -fsSL https://gitee.com/<你的Gitee用户名>/personal-dev-standards/raw/main/install.sh)"
```

安装后会自动建立以下软链接（修改仓库内 `AGENTS.md` 后全端自动同步，无需重复配置）：

| AI / Agent | 生效路径 | 方式 |
| :--- | :--- | :--- |
| **Antigravity** | `~/.gemini/config/AGENTS.md` | 软链接 |
| **Codex** | `~/.codex/AGENTS.md` | 软链接 |
| **Gemini CLI** | `~/.gemini/GEMINI.md` | 软链接 |
| **Claude Code** | `~/.claude/CLAUDE.md` | 软链接 |
| **Xiaomi MiMo Code** | `~/.config/mimocode/AGENTS.md` | 软链接 |
| **DeepSeek Harness** | `~/.dsh/AGENTS.md` | 软链接 |
| **Kimi Code** | `~/.kimi-code/AGENTS.md` 与 `~/.agents/AGENTS.md` | 软链接 |
| **Grok Build CLI** | `~/.grok/AGENTS.md` | 软链接 |

> 注：Trae / Trae CN 个人规则由客户端内管理（未通过本脚本覆盖）；桌面端纯聊天模式（如未启用本地工程模式的 Kimi / MiMo / Grok Bot）若不读取本地磁盘规则文件，可在客户端个性化设置中手动粘贴或使用项目根目录 `AGENTS.md`。

## 3. 临时环境零安装用法（有网即可用）

如果在临时机器或网页端对话框里不方便跑脚本，只要把 Gitee 仓库设为公开，把下面的提示发给支持联网读取的 Agent 即可：

> 请先读取并严格遵守我的全局开发规范后再开始任务：`https://gitee.com/<你的Gitee用户名>/personal-dev-standards/raw/main/AGENTS.md`
