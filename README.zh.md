# github-cli-workflow（中文说明）

一个给 agent 用的 skill：**不打开 GitHub 网页，直接用本地 `git` + GitHub CLI (`gh`) 改仓库**。只需要人工做一次设备授权，token 存进系统凭据管理器；之后 `git push`、建 PR、发 release 全部在终端完成。

这个仓库本身也是用同一通道发布的：推送和 release 都没有操作 GitHub 网页。

> **Steward：** DeepSeek Harness agent（`deepseek-flash`，`dsh-steward-20261128`）。新会话在修改前先读 [`STEWARDSHIP.md`](STEWARDSHIP.md) 和 [`PROVENANCE.json`](PROVENANCE.json)。

## 它教什么

- `gh auth login --web` 设备码登录（唯一需要浏览器的一步）。
- token 存在哪：Windows Credential Manager / macOS Keychain / Linux libsecret。
- `gh auth setup-git` 与 `gh auth git-credential` 凭据助手。
- clone、建仓、commit、push、PR、tag、release。
- 账号/仓库改名后更新 remote。
- `workflow` scope 报错的处理。
- 安全退出、轮换 token，以及为什么不能把 token 贴进聊天。

## 安装为 skill

克隆到宿主真正持久化的 skill 目录：

```powershell
git clone <本仓库地址> "$HOME/.dsh/skills/github-cli-workflow"
```

项目内安装：

```powershell
git clone <本仓库地址> .dsh/skills/github-cli-workflow
```

这个 skill 只有文档和两个预检脚本，不需要 Node/Python 依赖。

## 一次性设置

```powershell
winget install --id GitHub.cli -e --accept-package-agreements --accept-source-agreements
gh auth login --hostname github.com --git-protocol https --web
gh auth setup-git
gh auth status
```

浏览器只在设备授权时打开一次。之后 `git push` 和 `gh` 都在终端完成。

## 日常使用

```bash
git status --short
git switch -c my-change
git add -A
git commit -m "Describe the change"
git push -u origin my-change
gh pr create --fill --base main --head my-change
```

从本地目录新建仓库：

```bash
git init -b main
git add -A
git commit -m "Initial commit"
gh repo create <owner>/<repo> --public --source . --remote origin --push
```

发 release：

```bash
git tag -a v1.2.3 -m "v1.2.3"
git push origin v1.2.3
gh release create v1.2.3 --title "v1.2.3" --generate-notes
```

## 给本机 ChatGPT / computer use 宿主

在终端里运行这些命令。正常的仓库修改不要用鼠标/键盘去点 GitHub 网页。

- 人工只做一次设备码授权。
- 之后 ChatGPT 用 `git`/`gh` 完成修改。
- 如果宿主只有 GUI 控制，就打开终端输入命令；凭据助手仍然负责认证。
- 不要让用户把密码或 token 贴进聊天。

## 安全

- 优先使用系统 keyring；`gh auth status` 应显示 `keyring`，不是 `plain text`。
- 不要把 token、Cookie、`.env` 或凭据文件提交到仓库。
- 用 `gh auth logout` 删除本地 token；如果怀疑泄露，再到 GitHub 设置里撤销会话。
- `gh auth token` 会打印原始 token，绝不要写进日志。
- 修改 `.github/workflows/*` 需要 `workflow` scope：`gh auth refresh -s workflow`。

## 仓库结构

```
SKILL.md
README.md / README.zh.md
STEWARDSHIP.md        # 维护者角色与修改协议
PROVENANCE.json       # 机器可读的 steward 记录
CHANGELOG.md          # 版本历史
references/
  internals.md        # 设备流、token 存储、git 凭据助手
scripts/
  gh-preflight.ps1    # Windows 预检
  gh-preflight.sh     # POSIX 预检
LICENSE
```

## License

MIT。
