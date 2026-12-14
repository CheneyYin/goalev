#!/usr/bin/env bash
# gen-skills-check.sh —— 四张 goalev SKILL.md 契约级自验门。
# 两级断言：①六字段封闭集结构；②契约锚点组（规格 §3 关键语义块，缺即红——防安全语义删除）。
set -u
cd "$(dirname "$0")/../.."
pass=0; fail=0
ok(){ echo "PASS: $1"; pass=$((pass+1)); }
bad(){ echo "FAIL: $1"; fail=$((fail+1)); }
EXPECT6="goalev-extract goalev-apply goalev-judge goalev-feedback goalev-setup goalev-publish"
# 集合比较用 sort 归一（上轮 FAIL 是顺序敏感：ls 字典序 ≠ 期望序）
found=$(ls skills/ 2>/dev/null | sort | tr '\n' ' ')
want=$(echo $EXPECT6 | tr ' ' '\n' | sort | tr '\n' ' ')
[ "$found" = "$want" ] && ok "六张齐且无多" || bad "skills/ 内容：${found:-空}（期望 $EXPECT6）"
for s in $EXPECT6; do
  f="skills/$s/SKILL.md"
  [ -f "$f" ] || { bad "$f 不存在"; continue; }
  awk '/^---$/{n++;next} n==1' "$f" > /tmp/opencode/fm.txt
  name=$(grep -E '^name:' /tmp/opencode/fm.txt | head -1 | sed 's/^name:[[:space:]]*//')
  [ "$name" = "$s" ] && ok "$s name=目录名" || bad "$s name($name)≠目录名"
  echo "$name" | grep -qE '^[a-z0-9]+(-[a-z0-9]+)*$' && : || bad "$s name 非 kebab-case"
  dlen=$(grep -E '^description:' "$f" | head -1 | sed 's/^description:[[:space:]]*//' | wc -m)
  [ "$dlen" -ge 2 ] && [ "$dlen" -le 1024 ] && ok "$s description ${dlen} 字符（1..1024）" || bad "$s description ${dlen} 越界"
  badfld=$(awk '!/^(name|description|license|compatibility|metadata|allowed-tools):/ && /:/' /tmp/opencode/fm.txt | head -1)
  [ -z "$badfld" ] && ok "$s 字段 ⊆ 六字段封闭集" || bad "$s 越界字段：$badfld"
  # 契约锚点组：规格 §3 关键语义块（强锚点，整段删除即红）
  case "$s" in
    goalev-extract) need='收尾 查重 近撞 待议 留痕 goal_version 反例 goalev-setup';;
    goalev-apply)    need='索引 封顶 100 反例 命中 formal 只读 双验 admission 两跳';;
    goalev-judge)    need='独立 subagent 严格盲评 三件 三态 高影响卡人审 holdout 配对 门禁四件 批量重评 复活即重准入 全程不删除 admission.log 物证 reason 索引行';;
    goalev-feedback) need='账本 时间戳 K=3 30 天 降级 日落 重准入 reason 索引行 同步';;
    goalev-setup)    need='grilling 判据卡 五字段 goal_version 人审 脚手架 goal.md';;
    goalev-publish)  need='formal 快照 独立发布仓 domain 分层 published_from 单向 只发 脱敏';;
  esac
  miss=0
  for kw in $need; do grep -q "$kw" "$f" || { bad "$s 缺契约锚点：$kw"; miss=1; }; done
  [ "$miss" = 0 ] && ok "$s 契约锚点组齐（$(echo $need | wc -w) 项）"
  grep -iE 'memexp' "$f" | grep -viE '零耦合|不做.*毕业桥|零桥' | grep -qi . && bad "$s 出现 memexp 依赖" || ok "$s 无 memexp 依赖"
done
echo "----"; echo "合计：PASS ${pass} / FAIL ${fail}"
[ "$fail" = 0 ]
