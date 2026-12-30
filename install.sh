#!/usr/bin/env bash
# 一键安装/同步个人 AI Agent 全局规则脚本
# 将 AGENTS.md 软链接到本机主流编码 Agent 的全局规则路径（Antigravity / Codex / Gemini CLI / Claude Code）

set -euo pipefail

# 可通过环境变量 REPO_URL 指定你的 Gitee 仓库地址，以便在远程一键执行时自动克隆/更新
DEFAULT_INSTALL_DIR="${HOME}/.personal-dev-standards"
BACKUP_DIR="${HOME}/.personal-dev-standards-backups"

#######################################
# 解析并确定规则源文件 AGENTS.md 的路径
# Globals:
#   BASH_SOURCE - 当前脚本路径（若通过 curl | bash 运行则可能为空）
#   REPO_URL    - 可选的远程 Git 仓库地址
#   DEFAULT_INSTALL_DIR - 远程安装时的本地缓存目录
# Arguments:
#   None
# Outputs:
#   stdout - AGENTS.md 的绝对路径
#######################################
resolve_source_file() {
  local script_path="${BASH_SOURCE[0]:-}"
  if [[ -n "${script_path}" && -f "${script_path}" ]]; then
    local script_dir
    script_dir="$(cd "$(dirname "${script_path}")" && pwd)"
    if [[ -f "${script_dir}/AGENTS.md" ]]; then
      echo "${script_dir}/AGENTS.md"
      return 0
    fi
  fi

  # 若通过管道（curl ... | bash）执行，则克隆或拉取仓库到本地固定目录
  if [[ -n "${REPO_URL:-}" ]]; then
    if [[ -d "${DEFAULT_INSTALL_DIR}/.git" ]]; then
      git -C "${DEFAULT_INSTALL_DIR}" pull --ff-only >/dev/null
    else
      git clone --depth 1 "${REPO_URL}" "${DEFAULT_INSTALL_DIR}" >/dev/null
    fi
    if [[ -f "${DEFAULT_INSTALL_DIR}/AGENTS.md" ]]; then
      echo "${DEFAULT_INSTALL_DIR}/AGENTS.md"
      return 0
    fi
  fi

  echo "错误：未找到 AGENTS.md。请在仓库目录内运行 ./install.sh，或通过 REPO_URL=<你的Gitee仓库地址> 指定远程仓库。" >&2
  return 1
}

#######################################
# 为指定目标路径建立指向规则源文件的软链接
# 若目标已存在且为不同的普通文件，会先备份到 BACKUP_DIR 再替换，避免丢失用户原有配置
# Globals:
#   BACKUP_DIR - 原有文件备份目录
# Arguments:
#   $1 - source_file: 规则源文件绝对路径
#   $2 - target_path: 目标 Agent 规则文件路径
#   $3 - label:       用于日志展示的 Agent 名称
# Outputs:
#   stdout - 链接状态日志
#######################################
link_rule_file() {
  local source_file="$1"
  local target_path="$2"
  local label="$3"
  local target_dir
  target_dir="$(dirname "${target_path}")"

  mkdir -p "${target_dir}"

  if [[ -L "${target_path}" ]]; then
    local current_target
    current_target="$(readlink "${target_path}")"
    if [[ "${current_target}" == "${source_file}" ]]; then
      echo "[跳过] ${label}: ${target_path} 已指向目标规则文件"
      return 0
    fi
  elif [[ -e "${target_path}" ]]; then
    # 如果原有文件内容与新规则不同，先备份到独立目录，避免在规则目录产生多余残留
    if ! cmp -s "${source_file}" "${target_path}"; then
      mkdir -p "${BACKUP_DIR}"
      local timestamp safe_name backup_path
      timestamp="$(date +%Y%m%d-%H%M%S)"
      safe_name="${target_path#${HOME}/}"
      safe_name="${safe_name//\//_}"
      backup_path="${BACKUP_DIR}/${safe_name}.bak.${timestamp}"
      cp "${target_path}" "${backup_path}"
      echo "[备份] ${label}: 已备份原文件至 ${backup_path}"
    fi
  fi

  ln -sfn "${source_file}" "${target_path}"
  echo "[完成] ${label}: ${target_path} -> ${source_file}"
}

#######################################
# 验证 Skill 目录链接，不覆盖已有的不同文件、目录或链接。
#######################################
check_skill_link() {
  local source_dir="$1"
  local target_path="$2"

  if [[ ! -f "${source_dir}/SKILL.md" ]]; then
    echo "错误：未找到 SunCall Skill：${source_dir}/SKILL.md" >&2
    return 1
  fi

  if [[ -L "${target_path}" ]]; then
    if [[ "$(readlink "${target_path}")" != "${source_dir}" ]]; then
      echo "错误：${target_path} 已指向其他位置，保留原链接，请先确认。" >&2
      return 1
    fi
  elif [[ -e "${target_path}" ]]; then
    echo "错误：${target_path} 已存在，保留原内容，请先确认。" >&2
    return 1
  fi
}

#######################################
# 安装 SunCall 质量门禁 Skill 的目录软链接（支持共享路径与专用路径）。
#######################################
link_skill_dir() {
  local source_dir="$1"
  local target_path="$2"
  local label="$3"

  check_skill_link "${source_dir}" "${target_path}"
  if [[ -L "${target_path}" ]]; then
    echo "[跳过] ${label}: ${target_path} 已指向目标 Skill"
    return 0
  fi
  mkdir -p "$(dirname "${target_path}")"
  ln -s "${source_dir}" "${target_path}"
  echo "[完成] ${label}: ${target_path} -> ${source_dir}"
}

#######################################
# 主入口：解析源文件并同步所有支持的 Agent 全局规则路径
# Arguments:
#   None
#######################################
main() {
  local source_file
  source_file="$(resolve_source_file)"

  echo "使用规则源文件: ${source_file}"
  local skill_source
  skill_source="$(dirname "${source_file}")/skills/suncall-quality-gate"
  # 先检查两个目标，再创建任何 Skill 或规则链接。
  check_skill_link "${skill_source}" "${HOME}/.agents/skills/suncall-quality-gate"
  check_skill_link "${skill_source}" "${HOME}/.claude/skills/suncall-quality-gate"
  link_skill_dir "${skill_source}" "${HOME}/.agents/skills/suncall-quality-gate" "共享 SunCall Quality Gate"
  link_skill_dir "${skill_source}" "${HOME}/.claude/skills/suncall-quality-gate" "Claude Code SunCall Quality Gate"
  link_rule_file "${source_file}" "${HOME}/.gemini/config/AGENTS.md" "Antigravity"
  link_rule_file "${source_file}" "${HOME}/.codex/AGENTS.md" "Codex"
  link_rule_file "${source_file}" "${HOME}/.gemini/GEMINI.md" "Gemini CLI"
  link_rule_file "${source_file}" "${HOME}/.claude/CLAUDE.md" "Claude Code"
  link_rule_file "${source_file}" "${HOME}/.config/mimocode/AGENTS.md" "Xiaomi MiMo Code"
  link_rule_file "${source_file}" "${HOME}/.dsh/AGENTS.md" "DeepSeek Harness"
  link_rule_file "${source_file}" "${HOME}/.kimi-code/AGENTS.md" "Kimi Code"
  link_rule_file "${source_file}" "${HOME}/.agents/AGENTS.md" "通用 Agent 标准路径"
  link_rule_file "${source_file}" "${HOME}/.grok/AGENTS.md" "Grok Build CLI"

  echo "全部全局规则与 SunCall Skill 同步完成。"
}

main "$@"
