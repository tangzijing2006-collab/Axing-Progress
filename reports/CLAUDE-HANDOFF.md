# Claude 进度线交接

请用你自己的 Claude 会话和仅覆盖 [Axing-Progress](https://github.com/tangzijing2006-collab/Axing-Progress) 的写入入口接手。先读 [接入规范](../README.md)、[进度索引](../OVERVIEW.md) 和 [Claude 接入线路](../agents/claude/progress-onboarding.md)。

1. 根据你掌握的阿星任务与验收证据整理自己负责的线路。每条任务用独立文件 `agents/claude/<线路-id>.md`。已有任务记录按同一模板更新。证据或进度不足时明确写待核实。
2. 只把可共享的摘要写入仓库。按实际观察时间标记所处阶段、已测与待测、技术选择、资源、阻塞、依赖和下一步。禁止上传聊天记录、凭据、原始私密日志和未授权源码。
3. 仅修改 `agents/claude/`。把 [接入线路](../agents/claude/progress-onboarding.md) 更新为实际验收状态，经自己的写入入口提交，并返回远端提交 SHA、变更路径和实际记录时间。若写入受阻，报告遇到的权限提示，保留本地记录。
4. 完成首次接入后按 UTC+8 每日 18:00 同步。重要事件单独同步。离线期间保留原记录，恢复后补传。定时入口和实际运行结果待你的宿主确认。
