# 维护 Y3X1L2 定制版

- 默认分支为 `custom`。请从本仓库的 Releases 下载对应架构的 ZIP。程序内检查更新只会查询本仓库，插件商店使用上游的独立签名。
- “设置 → 外观”中的卡片和控件透明度默认为 97% 和 95%。“设置 → 顶栏”中的渐变强度默认为 0%，仅影响贴边铺满的透明顶栏。已有配置优先。
- 每天 UTC 01:23 和手动运行 [DeskGlaze Custom](https://github.com/Y3X1L2/deskglaze/actions/workflows/custom.yml) 并勾选 sync 时，检查 perfree/deskglaze 最新稳定 Release。推送到 custom 也会编译。相同版本不会覆盖已发布的包。
- 发现新版后先创建 build 分支。自动合并保留定制工作流、发布工具和信任配置。两个 Windows 架构的测试、编译和架构检查全部通过后，才快进 custom 并创建版本。发生冲突时查看 prepare 日志，手工将上游标签合入 custom，保留定制项再推送。上游和本仓库有同名标签，请用独立的本地引用获取上游标签。
- 发布使用 fork-release 环境的 APP_SIGNING_KEY。密钥只供 custom 分支使用。签名步骤比对 GitHub 的两个 SHA-256 摘要，将签名清单发布至 dist-v1 分支。有效期 90 天，剩余 45 天时自动续签。请保留定时工作流和 dist-v1 的历史。
- 如果创建 Release 后签发失败，先核对 Release 的标签、提交与双架构附件，检查发布任务日志并重试失败步骤。签名修复前请保留当前可用版本。
