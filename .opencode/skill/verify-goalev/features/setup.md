# setup 旅程

## Sub-features

grilling 式七步问询；判据卡五字段（情境条件/观测指标/依据五档/反例/适用域）；goal_version 起始；人审门停点；experiences 与 .feedback 顺带脚手架。

## How to get to it (user POV)

新目标仓无 `goals/<agent>/goal.md` 时被四件套指引（或用户直呼「初始化 goalev」）进入 setup；用户逐问作答，agent 只供模板不自答。

## Driving it with SKILL.md 指令面

空目录作目标仓（如 /tmp/opencode/goalev-verify/setup-target），按 `skills/goalev-setup/SKILL.md` 流程逐步执行，用户侧自答（驱动夹具，答例：目标=「demo 问答代理」、拆解两条、判据卡一条五字段齐、版本 1）。断言：

```bash
[ -f goals/<agent>/goal.md ] && grep -q 'goal_version' goals/<agent>/goal.md
grep -c '情境条件\|观测指标\|依据\|反例\|适用域' goals/<agent>/goal.md  # ≥5 锚
ls experiences/staging/<agent> experiences/formal/<agent> experiences/.feedback 2>/dev/null | wc -l  # 脚手架齐
```

## Gotchas

- grape-demo 已有 goal.md（v2），setup 旅程只能用空仓驱动，不得在真实实例上重跑（只创建不修订是 skill 自身边界）。
- 判据卡五字段缺失即失败，不得放宽（「反例可为空但须显式声明」是唯一允许的空）。
