#!/usr/bin/env bash
# live30-verify.sh —— 真机产物完整性验证（H2/J1/J2：全路径 HARNESS 化+输入面同锁）
# 验四链：三臂 .out 摘要 + tasks30 真值集 + cards30 夹具卡，对照本仓 eval/live30-hashes.txt。
set -u
HARNESS="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
GOALEV="$(cd "$HARNESS/../.." && pwd)"
D=${1:-$HARNESS/live30}
L=$GOALEV/eval/live30-hashes.txt
[ -f "$L" ] || { echo "FAIL: 哈希清单缺失（$L）"; exit 1; }
rc=0
while read -r arm want; do
  case $arm in
    outA|outAprime|outB)
      got=$(for f in "$D/$arm"/*.out; do sha256sum "$f" | cut -d' ' -f1; done | sha256sum | cut -d' ' -f1);;
    tasks30)
      got=$(for f in "$D/tasks30"/*.csv; do sha256sum "$f" | cut -d' ' -f1; done | sha256sum | cut -d' ' -f1);;
    cards30)
      got=$(sha256sum "$GOALEV/eval/harness/card30.md" "$GOALEV/eval/harness/invcard30.md" | cut -d' ' -f1 | sha256sum | cut -d' ' -f1);;
    *) continue;;
  esac
  [ "$got" = "$want" ] && echo "PASS: $arm 哈希一致" || { echo "FAIL: $arm 哈希漂移（$got ≠ $want）"; rc=1; }
done < "$L"
exit $rc
