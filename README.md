# Windows 远程科研开发排障手册
# Windows Remote Research Development Playbook

[鼠标撞上隐形边界？](docs/windows-pointer-lock.md) · [SSH 连不上？](docs/ssh-diagnosis.md) · [网页能开，桌面应用却超时？](docs/windows-flclash-routing.md)

[Cursor trapped?](docs/windows-pointer-lock.md) · [SSH failing?](docs/ssh-diagnosis.md) · [Browser works but desktop app times out?](docs/windows-flclash-routing.md)

[VPN 路由](docs/vpn-routing.md) · [Python 环境](docs/python-environments.md) · [GitHub 发布](docs/github-repository-publishing.md) · [安全脱敏](docs/security-redaction.md) · [个人主页](https://garry-tang-274.github.io)

[VPN routing](docs/vpn-routing.md) · [Python environments](docs/python-environments.md) · [GitHub publishing](docs/github-repository-publishing.md) · [Security redaction](docs/security-redaction.md) · [Portfolio](https://garry-tang-274.github.io)

先测量，再一次只改一个变量。保留能用的连接，记下每次改动前后的结果。

Measure first, then change one variable at a time. Preserve working connections and record the result before and after each change.

## 推荐排障顺序
## Recommended Troubleshooting Order

远程服务器问题应先确认本机网络和目标端口是否可达；第二步在 PowerShell 中直接运行 SSH；第三步检查 VS Code、Zed 或其他编辑器；最后处理 Python 环境和项目依赖。

For remote-server problems, first confirm local network and target-port reachability; second run SSH directly in PowerShell; third inspect VS Code, Zed, or another editor; finally address Python environments and project dependencies.

Windows 网络异常时，先记录还能用的连接。浏览器、桌面应用和 SSH 可能走不同路径。若当前远程会话依赖 TUN，先准备好本机恢复方式，再考虑切换。

Record what still works before changing Windows networking. Browsers, desktop apps and SSH may use different routes. If the remote session depends on TUN, arrange local recovery before switching it off.

GitHub 发布问题应先确认操作环境与权限，再区分少量文件写入、Git Tree 批量提交和本机 Git 推送；完成后重新读取关键文件，并检查临时恢复内容是否已经清理。

For GitHub publishing problems, first confirm the operating environment and permission scope, then distinguish small-file writes, Git Tree batch commits, and local Git pushes; afterward, reread key files and verify that temporary restoration content has been removed.

Android 代理问题应依次确认 VPN 会话、分应用路由、规则模式、节点、DNS 与后台存活，不要同时修改所有层级。

For Android proxy problems, verify the VPN session, per-app routing, rule mode, node, DNS, and background survival in sequence; do not change all layers simultaneously.

## 快速诊断
## Quick Diagnosis

检查目标端口与 SSH 连接：

Check target-port reachability and SSH connectivity:

```powershell
.\scripts\check_ssh_connection.ps1 -HostName example.edu -Port 22
```

Windows 上遇到“国内正常、GitHub / GPT 很慢”或“开 TUN 后全网更差”时，直接进入 FlClash / TUN 专项文档，并按 A/B/C 三组状态做对照。

On Windows, when domestic sites work but GitHub / GPT is very slow, or enabling TUN makes the whole network worse, go directly to the FlClash / TUN guide and compare the A/B/C states.

[`docs/windows-flclash-routing.md`](docs/windows-flclash-routing.md)

在 Windows 上生成本机环境摘要，无需管理员权限。默认会写入或覆盖当前目录的 `environment_summary.txt`；用 `-OutputPath` 指定新文件，分享前检查非标准安装路径，用完可删除该报告。

On Windows, collect an environment summary without elevation. This creates or replaces `environment_summary.txt` in the current directory. Use `-OutputPath` for a fresh filename, review custom installation paths before sharing and remove the report when done.

```powershell
.\scripts\collect_environment_info.ps1
```

检查 Python 解释器、虚拟环境和包管理器：

Inspect Python interpreters, virtual environments, and package managers:

```powershell
.\scripts\check_python_environment.ps1
```

检查 GitHub CLI 登录状态与仓库访问权限：

Check GitHub CLI authentication and repository access:

```powershell
gh auth status
gh repo view OWNER/REPOSITORY
```

## 最近补充的实战内容
## Recent Practical Additions

### Windows FlClash、TUN 与系统代理
### Windows FlClash, TUN, and System Proxy

[`docs/windows-flclash-routing.md`](docs/windows-flclash-routing.md) 新增了最近实际遇到的两类故障模式：系统代理开启、TUN 关闭时国内网站正常但 GitHub / ChatGPT 很慢；以及开启 TUN 后整个网络进一步变慢或不稳定。文档还覆盖网页正常但桌面应用 / Remote 异常、TUN 前后路由与 DNS 对照、DNS 缓存恢复和 SSH 独立测试。

[`docs/windows-flclash-routing.md`](docs/windows-flclash-routing.md) adds two recently observed failure patterns: domestic sites work with the system proxy enabled and TUN disabled while GitHub / ChatGPT is very slow, and enabling TUN makes the overall network even slower or unstable. It also covers web-versus-desktop / Remote differences, route and DNS comparisons before and after TUN, DNS-cache recovery, and separate SSH testing.

### GitHub 仓库发布与完整性验证
### GitHub Repository Publishing and Integrity Verification

[`docs/github-repository-publishing.md`](docs/github-repository-publishing.md) 说明网页端、连接器、本机 Git 与 GitHub CLI 的职责边界，并覆盖仓库创建权限、批量提交、Actions 未触发、完整性验证和临时文件清理。

[`docs/github-repository-publishing.md`](docs/github-repository-publishing.md) explains the boundaries between the website, connectors, local Git, and GitHub CLI, covering repository-creation permissions, batch commits, Actions not triggering, integrity verification, and temporary-file cleanup.

[正文已经更新，头图为什么没变？](docs/github-pages-stale.md) 从一个同名图片的例子，分开检查个人主页、Pages 发布和浏览器读到的资源。

[New text, old header image](docs/github-pages-stale.md) uses a replaced image to distinguish the GitHub profile, a Pages deployment and the asset the browser received.

### Android Clash 分流与后台存活
### Android Clash Split Tunneling and Background Survival

[`docs/android-clash-split-tunneling.md`](docs/android-clash-split-tunneling.md) 区分分应用路由与规则模式，解释允许列表、拒绝列表、系统组件、VPN 会话重启和后台限制。

[`docs/android-clash-split-tunneling.md`](docs/android-clash-split-tunneling.md) separates per-app routing from rule mode and explains allowlists, denylists, system components, VPN-session restarts, and background restrictions.

### 避免不完整提交与重复失败提醒
### Avoid Incomplete Commits and Repeated Failure Notifications

[完整发布检查](docs/complete-github-publications.md)补充了本地预检、并发更新、钩子的实际作用范围和公开源码包取舍，不依赖关闭故障检查。

The [complete-publication guide](docs/complete-github-publications.md) covers local preflight, concurrent updates, hook coverage and public-package selection without disabling failure checks.

## 文档导航
## Documentation Map

- [`docs/ssh-diagnosis.md`](docs/ssh-diagnosis.md)：从网络到认证的 SSH 排查顺序，并区分浏览器、系统代理、TUN 与 SSH 的网络路径。
- [`docs/ssh-diagnosis.md`](docs/ssh-diagnosis.md): SSH troubleshooting from network reachability to authentication, including browser, system-proxy, TUN, and SSH path differences.
- [`docs/windows-flclash-routing.md`](docs/windows-flclash-routing.md)：Windows FlClash、系统代理、TUN、桌面应用与 SSH 的专项排障。
- [`docs/windows-flclash-routing.md`](docs/windows-flclash-routing.md): Focused troubleshooting for Windows FlClash, the system proxy, TUN, desktop applications, and SSH.
- [`docs/vpn-routing.md`](docs/vpn-routing.md)：规则模式、全局模式、DNS、系统代理和路由冲突。
- [`docs/vpn-routing.md`](docs/vpn-routing.md): Rule mode, global mode, DNS, system-proxy, and routing conflicts.
- [`docs/python-environments.md`](docs/python-environments.md)：解释器、虚拟环境、路径与依赖问题。
- [`docs/python-environments.md`](docs/python-environments.md): Interpreters, virtual environments, paths, and dependency problems.
- [`docs/vscode-remote.md`](docs/vscode-remote.md)：VS Code Remote SSH 的分层排查。
- [`docs/vscode-remote.md`](docs/vscode-remote.md): Layered troubleshooting for VS Code Remote SSH.
- [`docs/zed-remote.md`](docs/zed-remote.md)：Zed 远程连接与终端差异。
- [`docs/zed-remote.md`](docs/zed-remote.md): Zed remote connections and terminal differences.
- [`docs/github-repository-publishing.md`](docs/github-repository-publishing.md)：GitHub 发布、批量提交与完整性验证。
- [`docs/github-repository-publishing.md`](docs/github-repository-publishing.md): GitHub publishing, batch commits, and integrity verification.
- [`docs/android-clash-split-tunneling.md`](docs/android-clash-split-tunneling.md)：Android 分应用路由、规则模式和后台存活。
- [`docs/android-clash-split-tunneling.md`](docs/android-clash-split-tunneling.md): Android per-app routing, rule mode, and background survival.
- [`docs/security-redaction.md`](docs/security-redaction.md)：日志与截图脱敏清单。
- [`docs/security-redaction.md`](docs/security-redaction.md): Redaction checklist for logs and screenshots.

## 使用边界
## Scope and Boundaries

本文档不提供绕过学校安全策略、管理员限制、仓库保护规则、地区限制或访问控制的方法。所有操作都应仅用于你有权使用的账号、网络、服务器和仓库。

These documents do not provide methods to bypass school security policies, administrator restrictions, repository protection rules, regional restrictions, or access controls. All operations should be performed only on accounts, networks, servers, and repositories you are authorized to use.

公开 Issue、日志或截图前，必须隐藏服务器地址、用户名、邮箱、目录、令牌、Cookie、VPN 域名、节点订阅、研究数据文件名和私有仓库信息。

Before posting an issue, log, or screenshot publicly, redact server addresses, usernames, email addresses, directories, tokens, cookies, VPN domains, proxy subscriptions, research-data filenames, and private-repository information.

## 贡献原则
## Contribution Principles

新增命令必须说明适用系统、是否修改状态、是否需要管理员权限，以及如何撤销。

Every new command must state the applicable system, whether it modifies state, whether administrator privileges are required, and how to undo it.

所有文档保持严格段落对应的中英双语；真实排障经验必须区分已确认根因、合理推测和仍未确定的现象。

All documents maintain strictly corresponding Chinese and English paragraphs; real troubleshooting experience must distinguish confirmed root causes, reasonable hypotheses, and unresolved observations.

## 许可
## License

本手册与脚本采用 MIT 许可证。执行命令前应理解其作用，并对自己的系统、仓库和数据负责。

This playbook and its scripts are licensed under the MIT License. Understand each command before running it and remain responsible for your own system, repositories, and data.
