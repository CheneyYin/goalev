#!/usr/bin/env bash
# live30-verify.sh —— 真机 90 会话产物完整性验证（H2 修复）
# 每臂逐 .out sha256 → 拼接再 sha256 得臂级哈希，三臂对照 eval/live30-hashes.txt 清单。
# 用法：bash live30-verify.sh [live30目录]（默认仓内 eval/harness/live30）
set -u
D=${1:-/home/yanchengyu/workspace/goal/eval/harness/live30}
L=/home/yanchengyu/workspace/goal/eval/live30-hashes.txt
[ -f "$L" ] || { echo "FAIL: 哈希清单缺失"; exit 1; }
rc=0
while read -r arm want; do
  got=$(for f in "$D/$arm"/*.out; do sha256sum "$f" | cut -d' ' -f1; done | sha256sum | cut -d' ' -f1)
  [ "$got" = "$want" ] && echo "PASS: $arm 哈希一致" || { echo "FAIL: $arm 哈希漂移（$got ≠ $want）——产物被篡改或非真机批次"; rc=1; }
done < "$L"
exit $rc
