---
name: goalev-publish
description: goalev 经验发布出口。把目标仓 formal 区经验卡发布成标准 skills 分发形态（独立发布仓、domain 分层），单向快照、只发 formal。用于「发布经验」「把经验分享出去」「发布到 skills 仓」。
---

# goalev-publish

## 何时用

用户要把 goalev 进化出的经验对外分发时调用。发布是运营动作不是评判动作——judge 准入归准入，发布归发布。

## 前提

目标仓有 `experiences/formal/<agent>/` 且至少一张 status=formal 的卡。staging/demoted/sunset/superseded 一律不发布（闭环状态语义不外泄，未过门卡不得借发布绕 judge）。

## 流程

1. 定位目标仓与发布仓：发布仓独立于目标仓（如 `grape-ask-experiences`），用户指定或按 `<agent>-experiences` 约定。
2. 收集 formal 全集：扫 `experiences/formal/<agent>/<域>-<规则>/SKILL.md`，过滤条件=frontmatter status 为 formal（在首个 `---` 对内取段判定）；superseded 卡连带不发（发布快照=当时 formal 全集）。
3. **索引卡不发**：`index.md` 是 goalev 内部路由面，不在发布物内——发布后各卡靠自身 description 渐进披露（原生 skills 机制）。
4. 组装发布树：**Hermes 式 `<domain>/` 分层**——按卡 frontmatter `metadata.domain` 字段映射目录（grape-credentials→`grape-credentials/`），每卡一目录 `<domain>/<卡名>/SKILL.md`。
5. 溯源戳：每张发布卡追加 `metadata.published_from: <目标仓路径>@<commit>`（发布时刻源 commit）。
6. 提交发布仓并推送。发布仓自带 skills-lock.json/computedHash（skills.sh 生态原生信任根）；接收方 `npx skills add <发布仓>` 直装（实测通过）。

## 单向快照语义

发布后源仓变更不影响已发布——下次 publish 才更新。发布卡内 status 保留发布时刻的 formal 快照值；源里后来降级/日落不追溯改已发布物。重发布=新快照覆盖。

## 边界

- 只读源仓（发布不写目标仓任何文件）。
- 发布仓是独立 git 仓，不由 goalev 目标仓追踪。
- 高影响卡发布前按 005-Q4 人审语义：用户确认发布范围（尤其含安全/凭据/审批类卡的发布需人工过目——凭据类卡正文须确认已脱敏）。
