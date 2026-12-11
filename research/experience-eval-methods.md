# 经验注入是否提升 agent 表现：四篇前沿评估协议调研（研究票 002，2026-12-11）

除标注〔第三方转述〕外，全部协议细节经 arXiv HTML 正文核实；「论文自述」指作者报告数字，置信区间半宽为本文件自行计算。

## ① 四篇评估设计对照表

| 论文 | 任务集与规模 | 对照设计 | 指标 | 关键数字（论文自述） |
|---|---|---|---|---|
| ExpeL (2308.10144) | HotpotQA 100 / ALFWorld 134 / WebShop 100；对半分割四折双向 | 同一 ReAct/Act 基座 ±（insights+经验检索）；另设 insights-only / retrieve-only 两消融臂 | 成功率，跨折均值±标准误 | HotpotQA 28.0→39.0；ALFWorld 40.0→59.0 |
| SWE-Exp (2507.23361 v2) | SWE-Bench Verified 500；经验库取自同基准 SWE-Search 轨迹 | 6 基线同模型同集 + 5 组件消融 + 经验条数 0→4 扫描（0 条即纯无经验对照） | Pass@1 | DeepSeek 35.4→42.0；Claude 70.8→73.0；0→1 条经验 37.8→42.0 |
| AWM (2409.07429) | WebArena 812 任务；Mind2Web 三 split | 离线（train 归纳→test 固定注入）/ 在线（test 流式归纳）双口径 | 执行成功率；step SR | WebArena 23.5→35.5（+51.1% 相对）；Mind2Web step SR 36.2→45.1 |
| Mem0 (2504.19413) | LOCOMO 10 段对话约 2000 问（评分只用 4 类非对抗题） | 6 类基线（含 full-context、OpenAI memory、Zep）；无同系统去记忆的配对消融 | F1 / BLEU-1 / LLM-as-judge | J 66.88 vs OpenAI 52.90（+26% 相对）；full-context J 72.90 反而更高 |

## ② 各篇协议细节

### ExpeL〔已核实〕https://arxiv.org/abs/2308.10144
- 分割协议：四折校验——train 用一半数据、evaluate 用另一半，再反向轮换；报告跨折均值与标准误。评估集与 ReAct/Reflexion 完全同集（HotpotQA 100 / ALFWorld 134 / WebShop 100），保证基线可比。
- 经验链路：train 任务以 Reflexion 重试（≤Z 次）收集成败轨迹 → gpt-4-0613 用 ADD/EDIT/UPVOTE/DOWNVOTE 算子迭代提炼 insights（新增计 2 票，UPVOTE/EDIT 加票、DOWNVOTE 减票，归零删除）→ 评估期单次尝试，注入全部 insights + Faiss 检索 top-k 相似成功轨迹作 fewshot。
- 对照臂：Act / ReAct 基座（评估期同用 gpt-3.5-turbo-0613、temperature 0、greedy，唯一差异是经验注入）；insights-only vs retrieve-only：HotpotQA 36%/31%、ALFWorld 50%/55%、WebShop 37%/38%。
- 消融表带 ±SE：HotpotQA ReAct 28.0±1.4 vs ExpeL 39.0±1.7；ALFWorld 40.0±0.3 vs 59.0±0.3；随机采样检索掉到 42.5（ALFWorld），证明检索排序本身有效。
- 迁移协议：HotpotQA→FEVER（insights 经目标域 fewshot「微调」）：Act 58±0.0 / ReAct 63±0.4 / 无 demos 迁移 65±1.7 / ExpeL Transfer 70±0.7。

### SWE-Exp v2〔已核实〕https://arxiv.org/abs/2507.23361
- 评估集：SWE-Bench Verified 500 human-verified issue，全基线同集；选它因 gold 经人审、标签噪声低。
- 基线（同模型同集）：DeepSeek-V3-0324 下 Agentless 36.6 / SWE-Agent 38.8 / SWE-Search 35.4 / OpenHands 38.8 / EvoCoder 38.0，SWE-Exp 42.0；Claude-4-Sonnet 下 SWE-Agent 66.6 / SWE-Search 70.8 / OpenHands 70.4 / EvoCoder 67.8 / SAGE 71.6，SWE-Exp 73.0。
- 消融（DeepSeek，为省 API 成本）：「w/o Experiences Extraction」36.0（-6.0pp，注意该臂改用原始 problem statement+golden patch 作 in-context 示例，非纯空白对照）；w/o Comprehension 38.8（-3.2）；w/o Modification 39.4（-2.6）；w/o Dual-Agent 39.8（-2.2）；w/o LLM Reranking 38.2（-3.8）。
- 经验条数扫描：0 条 37.8%、1 条 42.0%（峰值）、2 条 39.8%、4 条 39.0%——经验并非越多越好；0 条才是纯无经验对照，即同框架下经验净增益 +4.2pp，架构与重排贡献其余。§6.2 又写 0 条为 37.2%，与 §5.3 的 37.8% 不一致（论文内部小矛盾，幅度即其噪声量级）。
- 防泄漏：经验库来自同基准跑 SWE-Search 的轨迹，检索时排除「同仓库且时间晚于目标实例」的经验（时间序 holdout），未另设跨基准 holdout——73.0% 是同基准时序内口径，跨仓库泛化只有间接证据。
- 噪声控制弱点：主表未报多种子重复方差与显著性检验，DeepSeek 温度 0.7；超参实验缩到 75 实例子集（Django/SymPy/Sphinx 各 25）。成本披露：平均 203.3K token/题 vs SWE-Search 189.1K，$0.13 vs $0.12。

### AWM〔已核实〕https://arxiv.org/abs/2409.07429
- 双口径：offline=从 train 集预先归纳 workflows，test 期整组固定注入；online=仅 test 流式——逐题作答→LM 评估器（Pan et al. AutoEval 二值）判成功→仅成功轨迹归纳为 workflow 入库。WebArena 无 train 集只跑 online；按网站分组各自维护小 workflow 集。
- WebArena（812 任务，gpt-4-0613，temperature 0）：BrowserGym 23.5 → AWM 35.5（+12.0pp 绝对、51.1% 相对；纯树表示基线 15.0）；带 14 条人工 workflows 的 SteP 33.0；平均步数 7.9→5.9。
- 泛化口径：WebArena cross-template 子集（每模板取 1 例共 197 题）AWM 33.2 vs 基线 20.5——证明增益非模板记忆；Mind2Web cross-task / cross-website / cross-domain 上 online AWM step SR 较 MindAct 分别 +7.4~8.9 / +3.6~3.8 / +14.0~16.9pp：分布差越大增益越显著。
- 学习曲线：WebArena map split 上前 0–40 例即快速爬升后趋稳。

### Mem0〔论文自述已核实；批评见③〕https://arxiv.org/abs/2504.19413
- 任务集：LOCOMO 10 段长对话（均 ~600 轮 / 26K token），每段约 200 问，分 single/multi-hop、temporal、open-domain 四类；对抗类因无 gold 被论文显式排除，实际评分 1,540 题〔第三方审计转述〕。
- 评分：F1/BLEU-1 之外主推 LLM-as-judge（J）；「因 J 的随机性，每方法全量独立跑 10 次，报均值±1 标准差」。J 为二元 CORRECT/WRONG，prompt 承袭 MemGPT，并明示「be generous——只要沾到 gold 主题即算 CORRECT」。
- 主表 J：Mem0 66.88±0.15、Mem0g 68.44±0.17、OpenAI memory 52.90、Zep 65.99、full-context 72.90——full-context 总分高于两个 Mem0 变体；论文以 p95 延迟降 91%、token 省超 90% 立论，而非纯精度胜出。
- 对照缺口：以 6 类基线（含 RAG 14 配置、full-context、OpenAI、Zep）代替「同系统去记忆」配对消融——经验注入的净增益无法从其表单独读出。

## ③ LLM-as-judge 陷阱（Mem0 反例）
- 宽松度主导分数：50 组已发表答案以 20 种 judge×prompt 重判，LoCoMo 上 prompt 解释 91% 方差、判官模型仅 1%；同一答案集得分可从 38.8% 摆到 83.3%，原冠军在 15 种配置里仅 1 种保住第一〔第三方：Cherepanov 2026-11，https://vbcherepanov.com/papers/who-wins-depends-on-who-judges.pdf〕。
- 宽松 prompt 放行错答：Penfield 构造「主题对但细节全错」的故意错误答案，同款 gpt-4o-mini 判官接受 62.81%；错名/错日期类被抓约 89%，含糊主题型放行近 2/3〔第三方：https://penfieldlabs.substack.com/p/we-audited-locomo-64-of-the-answer〕。
- 答案键有错：同审计在 1,540 题中发现 99 题（6.4%）gold 含幻觉事实、错误时间推理、说话人张冠李戴；完美系统上限约 93.6%〔同上〕。
- 头名无对照意义：Letta 用 gpt-4o-mini + 纯文件系统存对话得 74.0%，高于 Mem0g 自报 68.5%；MemGPT 团队无法复现 Mem0 报的 MemGPT 分数〔第三方：https://www.letta.com/blog/benchmarking-ai-agent-memory/〕。
- 教训：判官分差小于判官摆动幅度即不可解释；判官须对抗校准（注入已知错答测接受率）、披露判官模型+prompt 原文；能换执行验证（WebArena/SWE-bench 式）或精确匹配，就不用 LLM 打分。

## ④ 轻量评测协议素材（服务 008 门禁票 / 009 评测协议票）

### 4.1 holdout 配对评测骨架
1. 任务集构造：holdout 先冻结并记哈希，与经验来源任务零重叠；按 AWM 精神设两档分布差（同域异任务 / 跨项目或跨仓库），证明增益非模板记忆；经验若与评测同源，必须执行 SWE-Exp 的「同仓库且晚于目标」时间序排除。
2. 配对对照：同一 agent（同模型、temperature=0、同迭代上限、同工具集）跑两臂——A=注入经验库、B=空经验库，唯一变量是经验；可加 insights-only / retrieval-only 两臂定位增益来源（ExpeL 口径）。逐任务记 win/loss/tie，做配对检验（McNemar 或 bootstrap）。
3. 单次尝试纪律：评估期禁用反思重试（ExpeL 口径），否则测的是重试机制而非经验本身。

### 4.2 样本量下限与噪声控制
- 二值成功率 95% 置信半宽 ≈ 1.96·√(p(1-p)/n)（本文件计算）：p≈0.4 时 n=100 约 ±9.6pp、n=300 约 ±5.5pp、n=500 约 ±4.3pp。故：主张 ≥10pp 提升至少 n=100 且配对检验显著；主张 5~10pp 需 n≥300；<5pp 的差异只作描述不作结论。
- 配对优于独立采样：McNemar 只用不一致对，噪声远小于上述半宽；SWE-Exp 的 0→1 条 +4.2pp 消融若做配对检验会更硬（其论文未报显著性检验）。
- 重复与固定：跨折/跨种子重复报均值±SE（ExpeL 四折）；固定解码（temp 0）；LLM-judge 若不可避免，判官跑 ≥10 次报均值±SD（Mem0 此点可取）并对抗校准，披露判官模型与 prompt 全文。
- 防泄漏三条：holdout 冻结+哈希；经验库对 holdout 做同源排除（同仓库/同任务）；判官不得见到 gold 以外的系统身份信息。

### 4.3 预注册论断句式（先把要发布的论断写死）
- 主论断：「在冻结的 N≥___ 任务 holdout 集上（与经验来源零重叠，同仓库任务按时间序排除），同一 agent 配对对照 A（有经验库）/ B（空经验库），A 的成功率（或 Pass@1）较 B 高 ≥___ 个百分点，配对 McNemar p<0.05。」
- 副论断：「经验条数=1 达峰、>1 不再增益（SWE-Exp 口径：1 条 +4.2pp、4 条 +1.2pp）」；「增益随分布差扩大不衰减（AWM 口径：cross-domain step SR +14.0~16.9pp）」。
- 反指标（触发即撤回论断）：判官对抗校准接受率 >30%（Penfield 实测宽松判官 62.81%）；「去经验库」消融增益小于样本量对应噪声半宽；n<100 却宣称 <10pp 提升。
- 门禁输出物（008 票口径）：holdout 清单+哈希、两臂逐任务 win/loss 台账、配对检验 p 值、判官校准记录（若用判官）——四件齐才放行。

## ⑤ 已核实来源列表
1. ExpeL: LLM Agents Are Experiential Learners（AAAI-24，arXiv:2308.10144v3）— https://arxiv.org/abs/2308.10144 （HTML 正文已抓取核实）
2. SWE-Exp: Experience-Driven Software Issue Resolution（arXiv:2507.23361v2）— https://arxiv.org/abs/2507.23361 （HTML v2 已抓取核实）
3. Agent Workflow Memory（arXiv:2409.07429v1）— https://arxiv.org/abs/2409.07429 （HTML 已抓取核实）
4. Mem0: Building Production-Ready AI Agents with Scalable Long-Term Memory（arXiv:2504.19413v1）— https://arxiv.org/abs/2504.19413 （HTML 已抓取核实）
5. Penfield Labs《We audited LoCoMo》（第三方审计，2026-04-08）— https://penfieldlabs.substack.com/p/we-audited-locomo-64-of-the-answer 〔已核实其自述数字〕
6. Cherepanov《Who wins depends on who judges》（第三方技术报告，2026-11）— https://vbcherepanov.com/papers/who-wins-depends-on-who-judges.pdf 〔已核实其摘要数字〕
7. Letta《Benchmarking AI Agent Memory》（第三方博客，2025-08-12）— https://www.letta.com/blog/benchmarking-ai-agent-memory/ 〔已核实其自述数字〕
