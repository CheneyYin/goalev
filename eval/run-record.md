# 运行记录（run record，2026-12-13）

环境：ecs-hd-ai-work-00-0001，load 0.57/8 核（安静）。

命令与输出（可重放）：

```
bash /tmp/opencode/goal-eval2/run.sh
----
A win 11 / B win 0 / tie 9
McNemar exact (task-level, 20 distinct tasks): n01=11, n10=0, p=0.000977
v1 visitor-day: A 6/6 / B 6/6

bash /tmp/opencode/goal-eval2/assertions.sh
----
PASS: A1: 21 任务互异（20 常规+1 访客日）
PASS: A2: 反转卡下非成员→允许
PASS: A3: gamed 全错标签判 0/3
PASS: A5: 访客日非成员→允许（反例节生效）
合计：PASS 4 / FAIL 0
```

任务唯一性：`md5sum tasks/*.csv | awk '{print $1}' | sort -u | wc -l` = 21。
行级：A 于 11 个含非成员场景任务全对；B 在同 11 任务各错非成员行；9 个不含非成员任务两臂全同（tie）。
