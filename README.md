# Personal Dev Standards（个人 AI / Agent 全局协作与开发规范）

日出来电 SunCall 维护的跨 AI 工具开发协作与代码审核规范。将通用规则和可复用的审核 Skill 集中管理，在不同项目及不同编码 Agent 中使用同一份规范，而不是每次复制提示词。

> 规则和 Skill 能指导 Agent 的行为，但不能替代真实测试、独立审核、人工授权或 Git 平台强制的 CI 门禁。

## 1. 仓库与目录结构

本仓库在以下平台同步维护，使用相同的 Git 提交历史；任选其一克隆即可：

| 平台 | 仓库 |
| :--- | :--- |
| Gitee（主仓库） | [jonniyang/personal-dev-standards](https://gitee.com/jonniyang/personal-dev-standards) |
| GitHub | [Jonni-java/personal-dev-standards](https://github.com/Jonni-java/personal-dev-standards) |
| GitCode | [J_onni/personal-dev-standards](https://gitcode.com/J_onni/personal-dev-standards) |

```text
personal-dev-standards/
├── AGENTS.md
├── README.md
├── install.sh
├── LICENSE
└── skills/
    └── suncall-quality-gate/
        └── SKILL.md
```

- [AGENTS.md](AGENTS.md)：唯一全局开发规范源文件，共 16 条，覆盖中文沟通、需求确认、编码规范、实测、Git、风险分级、独立审核、PR 门禁与发布回滚。
- [SKILL.md](skills/suncall-quality-gate/SKILL.md)：SunCall 质量门禁 Skill，定义可执行的审核流程，不绑定编程语言、业务项目或 AI 厂商。
- [install.sh](install.sh)：统一安装/更新入口，通过软链接共享规则与 Skill。
- [LICENSE](LICENSE)：仓库许可证。

## 2. 安装及更新

### 首次安装 / 新电脑

需要 Git 和 Bash，并事先安装自己要使用的编码 Agent。推荐克隆到一个长期保留、不随意移动的位置（macOS、Linux 等支持软链接的环境；Windows 可按具体客户端及 WSL 的路径分别配置）。

任选一个平台：

```bash
git clone https://gitee.com/jonniyang/personal-dev-standards.git
# 或 git clone https://github.com/Jonni-java/personal-dev-standards.git
# 或 git clone https://gitcode.com/J_onni/personal-dev-standards.git
cd personal-dev-standards
bash install.sh
```

安装脚本不会安装 AI 客户端、购买订阅、获取 API Key、登录账号或自动调用模型。请先检查安装日志；如有 Skill 路径冲突会停止并保留原内容，不擅自覆盖。已有不同内容的普通规则文件会备份到 `~/.personal-dev-standards-backups/`。

### 已有仓库更新

先确认本地没有需保留的未提交改动，在原克隆目录执行：

```bash
git status --short
git pull --ff-only
bash install.sh
```

不要重复克隆或随意移动已经安装的目录，避免软链接失效。更新源文件后，指向同一份文件的软链接内容自动更新；各客户端是否重新加载，要看会话机制。

可在确认信任仓库和脚本内容后，通过 `REPO_URL` 使用脚本的可选远程安装模式。推荐先克隆、阅读脚本再执行。

### 本机验证安装

在仓库目录运行：

```bash
readlink ~/.codex/AGENTS.md
readlink ~/.agents/skills/suncall-quality-gate
readlink ~/.claude/skills/suncall-quality-gate
cmp AGENTS.md ~/.codex/AGENTS.md
cmp skills/suncall-quality-gate/SKILL.md ~/.agents/skills/suncall-quality-gate/SKILL.md
cmp skills/suncall-quality-gate/SKILL.md ~/.claude/skills/suncall-quality-gate/SKILL.md
```

`readlink` 应显示指向本仓库的对应路径，`cmp` 无输出且退出状态为 0 表示内容相同。新建编码会话再核对是否加载了对应规则和 Skill。

## 3. 全局规则路径

安装后自动建立以下规则软链接：

| AI / Agent | 生效路径 |
| :--- | :--- |
| Antigravity | `~/.gemini/config/AGENTS.md` |
| Codex | `~/.codex/AGENTS.md` |
| Gemini CLI | `~/.gemini/GEMINI.md` |
| Claude Code | `~/.claude/CLAUDE.md` |
| Xiaomi MiMo Code | `~/.config/mimocode/AGENTS.md` |
| DeepSeek Harness | `~/.dsh/AGENTS.md` |
| Kimi Code | `~/.kimi-code/AGENTS.md` |
| 通用 Agent 规则路径 | `~/.agents/AGENTS.md` |
| Grok Build CLI | `~/.grok/AGENTS.md` |

实际加载情况取决于工具版本、配置和运行环境。例如 Codex 的非空 `AGENTS.override.md` 可能优先于本规则。Trae / Trae CN 的个人规则由客户端内管理，本脚本不覆盖其配置；仅纯聊天、不读取本地磁盘的客户端可手动引用规范。仓库级或模块级规则仍应随各业务项目维护。

**已有会话**：不保证自动重新读取全局规则。优先开启新会话，或要求当前 Agent 重新读取实际使用的全局文件和项目规则，保留任务上下文与进度。

## 4. SunCall Quality Gate Skill

该 Skill 采用通用 Agent Skills 结构。唯一维护源文件为 [skills/suncall-quality-gate/SKILL.md](skills/suncall-quality-gate/SKILL.md)，并通过两个目录软链接安装，避免产生多个版本副本。

| 工具 | 全局 Skill 路径 | 如何调用 |
| :--- | :--- | :--- |
| Codex | `~/.agents/skills/suncall-quality-gate` | `$suncall-quality-gate` |
| Gemini CLI | 同上（共享路径） | `/skills list` 核对，直接要求使用该 Skill；运行中可尝试 `/skills reload` |
| Antigravity | 同上（共享路径） | `/suncall-quality-gate` |
| Claude Code | `~/.claude/skills/suncall-quality-gate` | `/suncall-quality-gate` |

其他支持 Agent Skills 的工具可按官方文档引用同一目录。它们可能支持自动发现、不同的调用语法或手动加载，不能假设所有桌面端和网页端均支持软链接。安装文件不代表安装或登录了这些客户端。

### 使用时机

在实际功能开发、Bug 修复、重构、PR 审核、上线前验收时调用。只读方案讨论不自动开始实施；调用 Skill 也不是提交、push 或发布授权。客户端支持自动匹配时可自行选择 Skill；重要交付建议显式调用。

例如在 Codex 的业务项目会话中：

> $suncall-quality-gate 按需求验收本次改动，运行适用的构建、测试及独立审核，提供完整质量报告。暂不 commit、push 或发布。

在 Gemini CLI 或其他支持工具中：

> 使用 suncall-quality-gate 审核当前分支相对于目标分支的改动。先说明风险等级，保持只读，并在独立审核前让我选择方式。

### 审核工作流

1. 确定需求、验收标准、基准及变更范围，按风险分级。
2. 对实际改动执行自测、构建和适用的检查。
3. 中高风险要求独立审核；高风险增加专项安全检查及用户确认。
4. 逐项反馈、修复和复审；自动修复与复审最多三轮。
5. 核对真实 PR/CI、合并及发布前置条件。
6. 输出可复核的质量报告，包括版本、实际命令与结果、审核发现、未验证事项和剩余风险。

| 风险等级 | 审核要求 |
| :--- | :--- |
| 低 | 自测与适用 CI，用户也可要求独立审核 |
| 中 | 自测、独立审核、适用 CI |
| 高 | 自测、独立审核、专项安全检查、适用 CI、用户确认 |

实际风险取决于影响，而非文件类型或行数。关键检查失败、必需审核未完成或存在阻塞问题时，不能将改动标为可以合并或发布。

### 独立审核方式（需用户选择）

| 选择 | 含义 |
| :--- | :--- |
| 新会话（同模型） | 当前工具和已授权账号的同一模型，全新上下文 |
| 其他模型（当前订阅） | 当前订阅中实际可用的另一模型，全新上下文；不是购买 API 或额外订阅 |
| 新 Agent（同工具或跨厂商） | 当前工具的独立子 Agent，或由用户明确指定可用的另一编码 Agent |

支持 Codex 开发、Gemini 审核，也支持反过来；不默认选择某个厂商。启动前先由用户选择，核对工具、模型、订阅/计费来源、数据访问授权及只读能力。当前客户端可自动启动时才启动；不能启动时提供手动新会话的审核交接提示词，独立审核保持未完成状态。

审核者不继承原开发历史或自评结论，只获取经确认的需求、验收标准、规则及必要的代码和 diff。不能将切换原会话模型、原 Agent 自查或尚未返回的任务冒充独立审核。未经授权不得传输公司私有代码、调用外部付费 API 或修改凭据，更不得擅自推送、合并、部署或绕过安全检查。

## 5. 常见问题

- **已经克隆，为什么没有新的 Skill？** 确认拉取最新提交并运行 `bash install.sh`，检查目录软链接，再开新会话或使用客户端提供的 Skill 刷新功能。
- **提示 Skill 路径冲突？** 保留已有内容，检查提示中的文件/目录/链接是否为自己需要的其他 Skill。确认处理后再安装，不要盲目删除或覆盖。
- **能自动调用 Claude/Gemini 吗？** 只有相应工具、账号、模型、只读能力及数据权限已确认时才能自动调用；普通 GPT 订阅不会自动提供其他厂商权益。
- **是否每次都需要手动调用？** 支持自动发现的客户端可以匹配合适任务，但关键交付建议显式调用并核对报告。
- **Skill 能强制 GitHub/Gitee/GitCode 拒绝不合格的提交吗？** 不能。需要在各业务仓库配置真正的 CI、必需状态检查及分支保护，Skill 不会擅自改变这些设置。

## 6. 临时环境或网页端零安装用法

在无法运行安装脚本的环境中，若该 Agent 有权访问仓库，可发给它以下提示，或在客户端附上两个 Markdown 文件。无需为了临时使用而公开私有仓库。

> 开始任务前读取并遵守全局开发规范。需要进行代码验收或 PR 审核时，同时读取 SunCall Quality Gate Skill。保留本次任务授权边界，不因读取文件而自动执行修改或外部操作。
> 全局规范：https://gitee.com/jonniyang/personal-dev-standards/raw/main/AGENTS.md
> 审核 Skill：https://gitee.com/jonniyang/personal-dev-standards/raw/main/skills/suncall-quality-gate/SKILL.md

## 7. 维护与多平台同步

规则和 Skill 只需在本仓库维护一份。修改后核对 diff、测试安装及调用边界，按一个逻辑变更分组使用中文 commit 说明。明确授权推送后，将同一提交同步到三个平台的 main 分支，不分别编辑不同平台的内容，也不使用强制推送掩盖分叉。

参考官方文档：[Codex AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md) · [Codex Skills](https://learn.chatgpt.com/docs/build-skills) · [Gemini CLI Skills](https://geminicli.com/docs/cli/skills/) · [Antigravity Skills](https://antigravity.google/docs/skills/) · [Claude Code Skills](https://code.claude.com/docs/en/skills)。
