# 贡献指南 / Contributing Guide

本文件同时提供中文与英文说明，两部分内容一致。

---

## 中文

### 你可以如何贡献

- 提交 Bug 报告：使用 [Bug 报告模板](.github/ISSUE_TEMPLATE/bug_report.yml)，附上环境版本与脱敏后的日志。
- 提出功能建议：使用 [功能建议模板](.github/ISSUE_TEMPLATE/feature_request.yml)。
- 提交 Pull Request：修复脚本问题、完善文档、补充测试用例或改进自动化配置。

### 贡献边界

- 本项目仅供个人学习与研究，贡献内容不得绕过软件许可校验，也不得收集或上传用户隐私数据。
- 默认保持脚本现有的调用方式与仓库根目录路径不变，以确保已有下载链接和定时任务可用。
- 涉及脚本行为变更时，请在 PR 中说明动机、影响范围与回滚方式，并先通过 Issue 讨论。

### 开发环境

- macOS（脚本依赖 `plutil`、`osascript`、`date -v`、`open` 等系统命令）。
- Bash 3.2+（macOS 自带版本即可）。
- 无需安装第三方依赖。

### 分支与提交规范

- 分支命名：`feat/<简短描述>`、`fix/<简短描述>`、`docs/<简短描述>`、`chore/<简短描述>`。
- 提交信息：`type(scope): subject`，例如 `docs(readme): add English version`。
- 常用 `type`：`feat`、`fix`、`docs`、`chore`、`refactor`、`test`。
- 一个 PR 尽量只做一件事；关联 Issue 请在描述中写明 `Closes #<编号>`。

### 提交前检查

```bash
bash -n crossover-trial-reset.sh
```

- 在可接受的环境中手工验证脚本行为；不要在生产机器上直接试错。
- 更新 `CHANGELOG.md` 与 `CHANGELOG.en.md` 的 `[Unreleased]` 段落。
- 若修改文档，同步更新中英文版本（`<name>.md` 与 `<name>.en.md`）。
- 确认脚本文件权限仍为可执行。

### 版本与 Tag 命名规则

版本遵循 [Semantic Versioning 2.0.0](https://semver.org/lang/zh-CN/)：

| 类型 | Tag 格式 | 触发条件 | 示例 |
| --- | --- | --- | --- |
| 正式版 | `vMAJOR.MINOR.PATCH` | 常规发布 | `v0.2.0` |
| 预发布 | `vMAJOR.MINOR.PATCH-rc.N` | 候选版本，N 从 1 递增 | `v0.3.0-rc.1` |
| 修订号 PATCH | `vX.Y.(Z+1)` | 向后兼容的缺陷修复、文档/配置修订 | `v0.2.1` |
| 次版本号 MINOR | `vX.(Y+1).0` | 向后兼容的新功能，重置修订号 | `v0.3.0` |
| 主版本号 MAJOR | `v(X+1).0.0` | 不兼容变更（调用方式或行为破坏），后续数字归零 | `v1.0.0` |

规则说明：

- Tag **必须**以小写 `v` 开头，后接三段数字；不得使用 `release-0.2.0`、`v0.2` 等变体。
- 预发布后缀仅使用 `-rc.N`；正式发布时去掉后缀，不重复打同名 tag。
- 不使用 `latest`、`stable` 等浮动 tag；GitHub Release 的“Latest”标记由发布流程自动决定。
- Tag 必须是 annotated tag，并包含简短中文与英文发布说明：

```bash
git tag -a v0.3.0 -m "v0.3.0: <中文摘要> / <English summary>"
git push origin v0.3.0
```

### 发布流程

1. 确认 `CHANGELOG.md` / `CHANGELOG.en.md` 已把 `[Unreleased]` 内容归入新版本，并更新双语 README 中的“当前版本”。
2. 执行 `bash -n crossover-trial-reset.sh` 与手工验证。
3. 创建 annotated tag 并推送。
4. 在 GitHub 上创建 Release，发布说明保持中英文一致。
5. 如发布后发现问题，发布新的 PATCH 版本，不要移动已发布的 tag。

---

## English

### Ways to contribute

- Report a bug with the [bug report template](.github/ISSUE_TEMPLATE/bug_report.yml), including environment versions and redacted logs.
- Suggest a feature with the [feature request template](.github/ISSUE_TEMPLATE/feature_request.yml).
- Open a pull request to fix the script, improve documentation, add tests, or refine automation config.

### Scope of contributions

- This project is for personal study and research. Contributions must not bypass software license checks or collect/upload private user data.
- Keep the script's invocation style and repository-root path unchanged by default so existing download links and scheduled jobs continue to work.
- For behavior changes, explain the motivation, impact, and rollback plan in the PR, and discuss it in an Issue first.

### Development environment

- macOS (the script relies on `plutil`, `osascript`, `date -v`, `open`, and other system commands).
- Bash 3.2+ (the macOS default is sufficient).
- No third-party dependencies.

### Branch and commit conventions

- Branch names: `feat/<short-description>`, `fix/<short-description>`, `docs/<short-description>`, `chore/<short-description>`.
- Commit messages: `type(scope): subject`, for example `docs(readme): add English version`.
- Common types: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`.
- Keep each PR focused on one change; reference issues with `Closes #<number>`.

### Before you submit

```bash
bash -n crossover-trial-reset.sh
```

- Manually verify behavior in an acceptable environment; do not experiment on a production machine.
- Update the `[Unreleased]` section of both `CHANGELOG.md` and `CHANGELOG.en.md`.
- When editing docs, update both language versions (`<name>.md` and `<name>.en.md`).
- Confirm the script is still executable.

### Versioning and tag rules

Versions follow [Semantic Versioning 2.0.0](https://semver.org/):

| Type | Tag format | When to use | Example |
| --- | --- | --- | --- |
| Stable | `vMAJOR.MINOR.PATCH` | Regular release | `v0.2.0` |
| Pre-release | `vMAJOR.MINOR.PATCH-rc.N` | Release candidate, N starts at 1 | `v0.3.0-rc.1` |
| PATCH | `vX.Y.(Z+1)` | Backward-compatible bug fixes, docs/config changes | `v0.2.1` |
| MINOR | `vX.(Y+1).0` | Backward-compatible features; reset patch | `v0.3.0` |
| MAJOR | `v(X+1).0.0` | Breaking changes; reset minor and patch | `v1.0.0` |

Notes:

- Tags **must** start with a lowercase `v` followed by three numeric parts. Variants such as `release-0.2.0` or `v0.2` are not allowed.
- The only pre-release suffix is `-rc.N`; drop it for the final release and never retag the same name.
- Do not use floating tags such as `latest` or `stable`; GitHub's "Latest" marker is determined by the release flow.
- Tags must be annotated and include a short bilingual release summary:

```bash
git tag -a v0.3.0 -m "v0.3.0: <Chinese summary> / <English summary>"
git push origin v0.3.0
```

### Release process

1. Move `[Unreleased]` entries into a new version in both changelogs and update the "current version" in both READMEs.
2. Run `bash -n crossover-trial-reset.sh` and perform a manual check.
3. Create and push the annotated tag.
4. Publish a GitHub Release with bilingual notes.
5. If a post-release issue is found, publish a new PATCH version; never move an existing tag.
