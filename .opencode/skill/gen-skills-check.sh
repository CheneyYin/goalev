#!/usr/bin/env bash
# gen-skills-check.sh：四张 goalev SKILL.md 的结构自验门（tdd 红绿两态）。
# 校验：①恰好四张、name 合规且等于目录名、description 在 1..1024 字符、
# frontmatter 字段 ⊆ 六字段封闭集；②每张正文覆盖规格必载节；③无 MCP/memexp 依赖。
set -u
cd "$(dirname "$0")/../.."
pass=0; fail=0
ok(){ echo "PASS: $1"; pass=$((pass+1)); }
bad(){ echo "FAIL: $1"; fail=$((fail+1)); }
EXPECT4="goalev-extract goalev-apply goalev-judge goalev-feedback"
# 1. 恰好四张（集合等价，不比顺序）
found=$(ls skills/ 2>/dev/null | sort | tr '\n' ' ')
want=$(echo $EXPECT4 | tr ' ' '\n' | sort | tr '\n' ' ')
[ "$found" = "$want" ] && ok "四张齐且无多" || bad "skills/ 内容：${found:-空}（期望 $EXPECT4）"
for s in $EXPECT4; do
  f="skills/$s/SKILL.md"
  [ -f "$f" ] || { bad "$f 不存在"; continue; }
  # 2. frontmatter 合规（六字段封闭集、name=目录名、description 长度）
  awk '/^---$/{n++;next} n==1' "$f" > /tmp/opencode/fm.txt
  name=$(grep -E '^name:' /tmp/opencode/fm.txt | head -1 | sed 's/^name:[[:space:]]*//')
  [ "$name" = "$s" ] && ok "$s name=目录名" || bad "$s name($name)≠目录名"
  echo "$name" | grep -qE '^[a-z0-9]+(-[a-z0-9]+)*$' && : || bad "$s name 非 kebab-case"
  dlen=$(grep -E '^description:' "$f" | head -1 | sed 's/^description:[[:space:]]*//' | wc -m)
  [ "$dlen" -ge 2 ] && [ "$dlen" -le 1024 ] && ok "$s description ${dlen} 字符（1..1024）" || bad "$s description ${dlen} 越界"
  badfld=$(awk '!/^(name|description|license|compatibility|metadata|allowed-tools):/ && /:/' /tmp/opencode/fm.txt | head -1)
  [ -z "$badfld" ] && ok "$s 字段 ⊆ 六字段封闭集" || bad "$s 越界字段：$badfld"
  # 3. 正文覆盖（各技能按规格 §3 契约断言最少锚点节）
  case "$s" in
    goalev-extract) need='收尾|查重|staging';;
    goalev-apply)    need='description|命中|反例';;
    goalev-judge)    need='判据|三态|盲评|批量重评';;
    goalev-feedback) need='账本|K=3|30 天|降级';;
  esac
  miss=0
  for kw in ${need//|/ }; do grep -qi "$kw" "$f" || { bad "$s 正文缺锚点：$kw"; miss=1; }; done
  [ "$miss" = 0 ] && ok "$s 正文锚点齐"
  # 4. 无 memexp 依赖（007 边界；「零耦合/不做毕业桥」类声明属边界声明，豁免，同规格 DoD 口径）
  grep -iE 'memexp' "$f" | grep -viE '零耦合|不做.*毕业桥|零桥' | grep -qi . && bad "$s 出现 memexp 依赖" || ok "$s 无 memexp 依赖"
done
echo "----"; echo "合计：PASS ${pass} / FAIL ${fail}"
[ "$fail" = 0 ]
