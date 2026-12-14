#!/usr/bin/env bash
# doctor.sh —— goalev 目标仓实例体检（只读，exit 0=值得驱动）
# 断言两层：在场（文件/节头）+ 内容级（判据卡行数、技能卡内容锚、源哈希比对）。
# 哈希口径（2026-12-14 grounding）：lock 的 computedHash 是 skills.sh 安装时源仓库快照哈希，
# 与磁盘安装内容天然不等（上游 issue #806 同结论）——内容级比对走「磁盘复算哈希 vs
# goalev 仓源树同 commit 复算哈希」（磁盘 侧算法已实测稳定可复算），lock 只用作来源登记面。
set -u
GOALEV="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../.." && pwd)"   # J1：相对本技能定位本体仓
TARGET=${GOALEV_TARGET:-/home/yanchengyu/workspace/grape-demo}   # 首例目标仓在仓外（如实现状：公开仓自查不含 grape-demo，见 SKILL.md 声明）
pass=0; fail=0
ok(){ echo "PASS: $1"; pass=$((pass+1)); }
bad(){ echo "FAIL: $1"; fail=$((fail+1)); }

# 1. 目标仓 goal.md 在场+内容级
[ -f "$TARGET/goals/grape-ask/goal.md" ] && ok "目标仓 goal.md 在" || bad "goal.md 缺失"
grep -q 'goal_version' "$TARGET/goals/grape-ask/goal.md" 2>/dev/null && ok "goal_version 字段在" || bad "goal_version 缺失"
for f in 目标陈述 子目标拆解 判据卡区; do
  grep -q "## $f" "$TARGET/goals/grape-ask/goal.md" 2>/dev/null && ok "goal.md 三节含 $f" || bad "goal.md 缺节 $f"
done
# 内容级：判据卡行数（表行 | C<n> 须 ≥1；空表头=坏）
ncard=$(grep -cE '^\| C[0-9]' "$TARGET/goals/grape-ask/goal.md" 2>/dev/null)
[ "${ncard:-0}" -ge 1 ] && ok "判据卡 ${ncard} 行（内容级）" || bad "判据卡区空（内容级）"
# 内容级：每卡行五字段表头在（列名带括号变体，按词根判）
grep -qE '^\| # \|' "$TARGET/goals/grape-ask/goal.md" 2>/dev/null \
  && grep -q '情境条件' "$TARGET/goals/grape-ask/goal.md" \
  && grep -qE '观测指标|机器指标' "$TARGET/goals/grape-ask/goal.md" \
  && grep -q '反例' "$TARGET/goals/grape-ask/goal.md" \
  && grep -q '适用域' "$TARGET/goals/grape-ask/goal.md" \
  && ok "判据卡五字段表头在" || bad "判据卡五字段表头缺失"

# 2. 技能安装面：在场 + 内容级（frontmatter+正文锚，非 [ -f ] 而已）
for s in goalev-apply goalev-extract goalev-feedback goalev-judge; do
  f="$TARGET/.agents/skills/$s/SKILL.md"
  if [ -f "$f" ]; then
    ok "$s 安装在场"
    # frontmatter 段化判定（F2 修复：name/description 只认首 --- 对之间，防正文提及绕过）
    # H4 修复：先验闭合界（首尾 --- 配对），无闭合=畸形=fail-closed
    nbar=$(grep -c '^---$' "$f")
    if [ "$nbar" -lt 2 ]; then
      bad "$s frontmatter 无闭合界（畸形卡）"
    else
      fm=$(awk '/^---$/{n++;next} n==1' "$f")
      echo "$fm" | grep -q '^name:' && echo "$fm" | grep -q '^description:' && ok "$s frontmatter 齐（内容级，段化+闭合验）" || bad "$s frontmatter 缺（段内）"
    fi
    grep -q '^## ' "$f" && ok "$s 正文节在（内容级）" || bad "$s 正文空壳（内容级）"
  else
    bad "$s 未安装"
  fi
done
[ -f "$TARGET/skills-lock.json" ] && ok "skills-lock 来源登记在" || bad "skills-lock 缺失"

# 3. 源哈希比对（内容级，抗改写）：磁盘复算哈希 vs goalev 仓 lock 同 commit 源树复算哈希
node -e '
const {createHash}=require("crypto");const fs=require("fs");const path=require("path");
const lock=JSON.parse(fs.readFileSync(process.argv[1],"utf8"));
function walk(dir,base,out){for(const e of fs.readdirSync(dir,{withFileTypes:true})){
  if(e.isDirectory()){if(e.name===".git"||e.name==="node_modules")continue;walk(path.join(dir,e.name),base,out);}
  else if(e.isFile()){out.push({rel:path.relative(base,path.join(dir,e.name)).split("\\\\").join("/"),content:fs.readFileSync(path.join(dir,e.name))});}}}
function fh(dir){const files=[];walk(dir,dir,files);files.sort((a,b)=>a.rel.localeCompare(b.rel));
  const h=createHash("sha256");for(const f of files){h.update(f.rel);h.update(f.content);}return h.digest("hex");}
const target=process.argv[2];
let bad=0;
for(const [name,entry] of Object.entries(lock.skills)){
  const disk=fs.readdirSync(path.join(target,".agents/skills",name)).length>=0
    ? fh(path.join(target,".agents/skills",name)) : "";
  console.log("HASH " + name + " " + disk);
}
' "$TARGET/skills-lock.json" "$TARGET" > /tmp/opencode/disk-hashes.$$
# 源树复算（按 lock.commit 经 git show 取 skillPath 单文件，磁盘侧同口径；相对路径名按安装面=SKILL.md）
node -e '
const {createHash}=require("crypto");const fs=require("fs");const {execSync}=require("child_process");
const lock=JSON.parse(fs.readFileSync(process.argv[1],"utf8"));
const goalev="/home/yanchengyu/workspace/goal";
const commit=Object.values(lock.skills)[0].commit;
for(const [name,entry] of Object.entries(lock.skills)){
  // F1 修复：源侧按安装面全文件口径——git ls-tree -r 递归取 skillPath 目录下全部文件
  const dir=entry.skillPath.replace(/\/[^\/]*$/,"");
  const out=execSync("git ls-tree -r --name-only "+commit+" -- "+dir,{cwd:goalev,maxBuffer:1e8}).toString().trim().split("\n");
  const h=createHash("sha256");
  for(const fp of out){
    const content=execSync("git show "+commit+":"+fp,{cwd:goalev,maxBuffer:1e8});
    h.update(fp.replace(dir+"/",""));h.update(content);
  }
  console.log("HASH "+name+" "+h.digest("hex"));
}
' "$TARGET/skills-lock.json" > /tmp/opencode/src-hashes.$$
if diff -q /tmp/opencode/disk-hashes.$$ /tmp/opencode/src-hashes.$$ >/dev/null 2>&1; then
  ok "四技能磁盘哈希=源树哈希（内容级，抗改写）"
else
  bad "技能内容被改写（磁盘≠源树哈希）"; diff /tmp/opencode/disk-hashes.$$ /tmp/opencode/src-hashes.$$ | head -4
fi
rm -f /tmp/opencode/disk-hashes.$$ /tmp/opencode/src-hashes.$$   # H3 修复：私有中继+用后即删

# 4. goalev 本体仓门禁（防递归：doctor 内嵌套时跳过；check.sh 侧调 doctor 恒带 GUARD）
# H1/H3 修复：GUARD 语义=设了（任意值）即跳过本段；doctor 独立运行时未设→真跑。
# 外泄面如实声明：外部预置该变量可静默跳过本段——独立跑 doctor 时的信任前提是环境未被预置。
if [ -z "${VERIFY_DOCTOR_NESTED:-}" ]; then
  out=$(VERIFY_DOCTOR_NESTED=1 bash "$GOALEV/.opencode/skill/verify-goalev-repo/check.sh" 2>&1 | tail -1)
  echo "$out" | grep -q 'FAIL 0' && ok "goalev 本体仓门禁全绿" || bad "本体门禁：$out"
else
  ok "本体门禁（嵌套跳过防递归）"
fi

echo "----"; echo "PASS ${pass} / FAIL ${fail}"
[ "$fail" = 0 ]
