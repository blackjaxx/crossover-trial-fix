## 变更类型 / Change type

- [ ] 缺陷修复 / Bug fix (`fix`)
- [ ] 新功能 / New feature (`feat`)
- [ ] 文档 / Documentation (`docs`)
- [ ] 配置或自动化 / Configuration or automation (`chore`)
- [ ] 其他 / Other

## 描述 / Description

<!-- 请用中文或英文说明改了什么、为什么改。Describe what changed and why, in Chinese or English. -->

## 关联 Issue / Related issue

Closes #<!-- 编号 / number -->

## 验证 / Verification

- [ ] `bash -n crossover-trial-reset.sh` 通过 / passed
- [ ] 已在可接受环境中手工验证 / Manually verified in an acceptable environment
- [ ] 脚本仍位于仓库根目录且保持可执行 / Script remains at the repository root and executable
- [ ] 未引入绕过许可校验或收集隐私数据的行为 / No license-check bypass or private data collection introduced

## 文档同步 / Documentation

- [ ] 已同步更新中英文文档（如适用）/ Updated both language versions where applicable
- [ ] 已在 `CHANGELOG.md` 和 `CHANGELOG.en.md` 的 `[Unreleased]` 中记录 / Added entries to `[Unreleased]` in both changelogs

## 兼容性 / Compatibility

<!-- 是否改变脚本调用方式、输出或文件路径？Does this change invocation, output, or file paths? -->

## 检查清单 / Checklist

- [ ] 提交信息符合 `type(scope): subject` / Commits follow `type(scope): subject`
- [ ] 变更聚焦单一主题 / The PR is focused on one topic
- [ ] 日志与示例中已移除敏感信息 / Sensitive information removed from logs and examples
