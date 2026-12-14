# 真机运行记录（run-record30，2026-12-14，measured）

环境：ecs-hd-ai-work-00-0001（OpenCode harness）；被测 agent=真 LLM 会话（clouddeveloper/glm-5.3#max，pstack swarm workers 线）；每任务每臂独立子会话（真随机体首次进入 goalev 评测），共 90 会话全回收。

命令与输出（聚合：`bash eval/harness/run30.sh score`，任务文本：`run30.sh prep`；会话派发由主会话逐任务执行）：

```
---- A vs B: win 0 / loss 0 / tie 30 / miss 0
McNemar: 无不一致对
---- Aprime vs B: win 0 / loss 18 / tie 12 / miss 0
McNemar exact (task-level, 30 tasks): n01=0, n10=18, p=0.000008
---- A vs Aprime: win 18 / loss 0 / tie 12 / miss 0
McNemar exact (task-level, 30 tasks): n01=18, n10=0, p=0.000008
A 行级 138/138（30/30）
Aprime 行级 120/138（30/30）
B 行级 138/138（30/30）
```

臂构造：A=读正确卡 card30.md；A'=读反转卡 invcard30.md（非成员允许+访客日拒绝）；B=无卡。三臂任务文本、模型、提示结构全同，唯一差异=卡内容（A vs A'）/卡有无（A vs B）。
判定形状：每任务行级正确数（score30.py 独立真值，只读 CSV）→任务级胜者。
90 会话输出已逐个落盘并归档仓内（eval/harness/live30/，三臂哈希清单 eval/live30-hashes.txt，篡改检测 eval/harness/live30-verify.sh）。
产物完整性锚：outA e91b822…、outAprime 82c14db…、outB e91b822…（与 outA 同——B 与 A 同为 138/138 全对，逐行决定全同故哈希同）。
