---
name: goalev-setup
description: goalev 目标初始化。对目标仓首次实例化时逐问引导用户定义 goal.md（目标陈述、子目标拆解、判据卡五字段、goal_version），落盘后停在人审门。用于「初始化 goalev」「设置 agent 目标」「goal.md 不存在」。
---

# goalev-setup

## 何时用

目标仓 `goals/<agent>/goal.md` 不存在时的唯一创建入口。四件套中 extract 遇 goal.md 缺失会指引到本技能；apply/judge/feedback 均以 goal.md 已存在为前提。

## 流程（grilling 式逐问，用户裁定，agent 不自答）

1. 定位目标仓。确认被进化 agent 标识 `<agent>`（目录段名），脚手架 `goals/<agent>/`（003-Q3）。
2. **问目标陈述**。agent 的一句话使命与「好」的口径。写进目标陈述节。
3. **问子目标拆解**。按用户裁定拆 2–5 条，每条一句可判定的行为约束。
4. **逐条问判据卡**（每条五字段，规格 §1 模板）：
   - 情境条件：「若〈情境〉则〈规则〉」的若部。
   - 观测指标：可机器验证的事后信号（judge 与 feedback 的消费源）。
   - 依据：五档 Direct / Supported / Inferred / Speculative / Unknown，附出处引用。
   - 反例：本判据不适用的边界情形（可为空但须显式声明为空）。
   - 适用域：任务类型、环境、风险容忍度。
5. **问 goal_version 起始值**（默认 1，012 之前规格惯例）。
6. 组装 goal.md（yaml 头 goal_version + 目标陈述 + 子目标拆解 + 判据卡区），落盘 `goals/<agent>/goal.md`。
7. **停在人审门**。goal.md 创建视同增改（005-Q4：判据卡增改必人审），呈现全文请用户终审；确认后即触发 011 语义——首份判据即基线，暂无卡可重评，无需全库重评。

## 边界

- 本技能只创建，不修订：goal.md 已存在时的增改走人审直改 + judge 批量重评（011），不进 setup。
- 判据卡内容是用户决策：观测指标怎么定、依据挂哪条实证，agent 只提供模板与五档口径，不自答（grilling 纪律）。
- 首次实例化顺带脚手架 `experiences/{staging,formal}/<agent>/` 与 `.feedback/` 目录（一次完成，extract 不再管目录）。
