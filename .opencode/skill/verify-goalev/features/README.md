# verify-goalev 特性地

每个文件对应五件套之一旅程。索引：

1. [setup.md](setup.md) —— goal.md 引导创建（grape-demo 已在，本旅程用于空仓/新仓首例）
2. [extract.md](extract.md) —— 会话收尾提取候选卡、两级查重、落盘 staging
3. [judge.md](judge.md) —— 独立会话盲评三态、准入写台账
4. [apply.md](apply.md) —— 双验载入、伪造拒载（攻击旅程）
5. [feedback.md](feedback.md) —— ISO 时间戳账本、K/N 计数与日落

共同 Gotcha：五件套无 API 面，驱动=读 SKILL.md 指令照做；产物断言一律用文件级命令（grep/[ -f ]），不用会话自报。目标仓 grape-demo 的 goal.md/判据卡永不被旅程改写（只读面），旅程产物在 experiences/ 与 .feedback/ 层，旅程后清理。
