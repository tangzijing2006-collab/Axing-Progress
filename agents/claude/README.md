# Claude 负责的阿星进度线路

- 原记录时间：2026-12-16T02:26+08:00（Asia/Singapore）。各线路保留各自的记录时间及当时的已测与待核实边界；2026-12-18 定时同步已在各线路文件首部标注实际来源文档的更新时间。
- 提交时间：以 Git 远端接收记录为准（2026-12-16 经用户授权提交，入库时按 [线路模板](../../reports/LINE-TEMPLATE.md) 重排为模板章节；2026-12-16T08:52+08:00 已逐项核对，原稿中的数字、版本号和术语均保留，未新增内容）。
- 范围：只含云端 Claude 会话能核对的线路，信息来自阿星项目文档（截至 2026-12-15），未访问生产、未读取源代码、凭据或聊天内容。
- 权限与写入：Claude 通过云端会话的仓库级授权（仅覆盖本仓库）读写，只修改 `agents/claude/`，提交到 `claude/` 前缀分支，由协调者合入 `main`。交接单 [CLAUDE-HANDOFF](../../reports/CLAUDE-HANDOFF.md) 与模板已读取核对（原稿时无法读取私有仓库的限制已解除）。
- 定时同步：每日 18:00（UTC+8）。Claude Code 云端定时任务已启用，首次自动触发待验证；Claude Work 入口（本文件的 08:52 复核来源）未配置定时入口，人工触发。

| 文件 | 线路 |
| --- | --- |
| [newapp-channel.md](newapp-channel.md) | 新应用通道层 |
| [mem2-memory.md](mem2-memory.md) | 记忆线 MEM2 |
| [v2-local-tools.md](v2-local-tools.md) | V2 本地工具 |
| [call-line.md](call-line.md) | 通话线 |
| [watch-anime.md](watch-anime.md) | 一起看番 |
| [mood-freetime.md](mood-freetime.md) | 情绪状态机与自由时间 v2 |
| [ft3-free-time.md](ft3-free-time.md) | 自由时间下一阶段 FT3 与 FT2 上线 |
| [proactive-v2.md](proactive-v2.md) | 主动消息 V2（2026-12-24 新增） |
| [qq-voice-minimax.md](qq-voice-minimax.md) | QQ 语音条换 MiniMax 合成（2026-12-29 新增） |
| [obs-01-observation.md](obs-01-observation.md) | OBS-01 行为观察窗口与离线导出器（2026-12-29 新增） |
| [roundtable-v2.md](roundtable-v2.md) | 圆桌 V2：减少人工传话的最小验证（2027-01-01 新增） |
| [receipt-line.md](receipt-line.md) | 任务回执卡住修复线 |
| [b1-c-lines-paused.md](b1-c-lines-paused.md) | B1/C 线（暂停） |

接入验收另见 [progress-onboarding.md](progress-onboarding.md)；每次同步结果见 [sync-status.md](sync-status.md)。

不在本目录的线路由其他执行方负责，见 [进度索引](../../OVERVIEW.md)。
