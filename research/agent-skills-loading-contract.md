# SKILL.md 加载契约调研（wayfinder 票 001）

> 调研日 2026-12-11。证据分级：〔A〕官方规范/文档原文直接抓取核实；〔B〕官方页面经搜索摘要直引（直接抓取被区域拦截）；〔C〕第三方转述（未直接核实）。「官方规范原文」与「第三方转述」严格分开标注。

## ① frontmatter 字段全集

开放标准（agentskills.io/specification）定义六个字段〔A〕；Claude Code 在其上做扩展〔A〕：

| 字段 | 必填 | 约束 | 出处 |
|---|---|---|---|
| `name` | 是 | 1–64 字符；仅小写 `a-z`/`0-9`/连字符；不得连字符开头/结尾/连续 `--`；须与父目录名一致 | agentskills.io〔A〕 |
| `description` | 是 | 1–1024 字符；写清做什么+何时用（路由匹配依据） | agentskills.io〔A〕 |
| `license` | 否 | 许可证名或捆绑许可文件名，建议短 | agentskills.io〔A〕 |
| `compatibility` | 否 | 1–500 字符；环境要求（目标产品/系统包/网络） | agentskills.io〔A〕 |
| `metadata` | 否 | 任意 string→string 键值映射（自定义元数据的唯一规范位） | agentskills.io〔A〕 |
| `allowed-tools` | 否（实验性） | 空格分隔的预批准工具串；实现方支持度不一 | agentskills.io〔A〕 |

Claude Code 扩展字段（仅本地技能目录可用；全部可选，仅 description「推荐」）〔A：code.claude.com/docs/en/skills〕：
`when_to_use`、`argument-hint`、`arguments`、`disable-model-invocation`、`user-invocable`、`allowed-tools`、`disallowed-tools`、`model`、`effort`、`context`、`agent`、`background`、`hooks`、`paths`、`shell`。

校验规则：
- claude.ai 上传 / Skills API / `package_skill.py` 打包：封闭六字段集，出现额外字段硬报错（官方错误样例列出 Allowed properties 恰为上表六项）〔A：code.claude.com〕。
- Claude Code 本地：忽略不识别的字段且不报错；`---` 必须是文件首行，否则整文件当正文；YAML 解析失败则技能仍加载但零字段；description 缺省时取正文首个非空行〔A〕。
- OpenCode V2：运行时全部字段可选；无 description 的技能不向模型播报；不强制 name 模式/64 长度/目录名匹配/描述长度；接受 license/compatibility 但不解释〔A：opencode.ai/docs/skills〕。
- 规范校验工具：`skills-ref validate ./my-skill`〔A：agentskills.io〕。

## ② 加载与渐进披露机制

- 三级渐进披露为官方机制〔A：Anthropic 博客 2025-10-16 + agentskills.io〕：1) 元数据级——启动时把全部已安装技能的 name+description 预载进系统提示，仅凭此判断何时用哪个；2) 正文级——任务命中时模型把完整 SKILL.md 读入上下文（博客时序图示例：模型调 Bash 工具读 `pdf/SKILL.md`）；3) 资源级——正文引用的 references/scripts 按需再读。
- 谁匹配 description：模型自身（非外置检索器）；name+description 常驻即路由索引〔A：Anthropic 博客〕。
- Claude Code：技能被调用后，渲染内容作为单条消息进入会话并跨轮驻留；同内容重复调用只追加提示不重复注入；auto-compaction 后按预算重挂（见③）〔A〕。
- OpenCode：每个模型步重新列出「有 description 且未被 `opencode/autoinvoke:false` 屏蔽」的技能（仅 ID/name/description）；模型调 `skill` 工具按精确 ID 加载正文（剥离 frontmatter），并附技能基目录与至多 10 个支撑文件路径样本；支撑文件不自动加载〔A〕。
- Claude API（Skills API）：每请求最多 20 个技能（`container.skills`，官方页搜索摘要直引）；「载入 Skills 的请求需代码执行工具」为第三方转述〔B/C〕。

## ③ 常驻预算与规模上限

| 项 | 数值 | 出处/状态 |
|---|---|---|
| 每卡常驻（name+description） | ~100 tokens（规范示例值）；description ≤1024 字符 | agentskills.io〔A〕 |
| 正文预算 | <5000 tokens（推荐值）+ SKILL.md <500 行 | agentskills.io〔A〕 |
| Claude Code 列表截断 | description+when_to_use 合计在 1536 字符处截断 | code.claude.com〔A〕 |
| Claude Code 压缩重挂 | 每技能保前 5000 tokens；合计 25000 tokens；预算装满后最旧的技能可整卡丢弃 | code.claude.com〔A〕 |
| 本地技能数量上限 | 规范未设数字上限；博客称技能可捆绑上下文「effectively unbounded」（指外置资源不占常驻） | Anthropic 博客〔A〕 |
| API 侧 | 每请求 ≤20 个 Skills | platform.claude.com skills-guide〔B〕 |
| 「技能列表约占上下文窗口 1%」 | 第三方转述，官方文档未见 | lindbergtech〔C，未核实〕 |
| claude.ai 账户自定义技能数上限 | 未查到官方数字 | 〔未核实〕 |

「约 100 tokens 常驻、正文 <5k」说法核实结论：数字属实，但原始出处是 agentskills.io 规范（`~100 tokens`、`< 5000 tokens recommended`），Anthropic 博客原文只述机制不给数字；Claude Code 文档另有 500 行建议与压缩时每技能 5000 tokens 保留量〔A〕。

冲突行为：Claude Code 同名 enterprise > personal > project；技能优先于同名 `.claude/commands/` 文件；项目根卡与嵌套子目录卡并存（根卡占 `/name`，子卡得目录限定名）；插件技能以 `插件名:技能名` 命名空间并存；`--add-dir` 目录的同名卡加前缀并存〔A〕。OpenCode 同 ID 由后注册源覆盖（内置→`.claude`→`.agents`→全局→项目→显式配置逐级抬升）〔A〕。

## ④ 目录规范

标准〔A：agentskills.io〕：`skill-name/SKILL.md`（必需）+ 可选 `scripts/`（可执行代码）、`references/`（按需读文档）、`assets/`（模板/静态资源）；文件引用用相对路径且建议只深一层；三个子目录是推荐约定而非硬校验。

Claude Code〔A〕：企业/个人/项目/嵌套四层均 `.claude/skills/<name>/SKILL.md`；插件走 `<plugin>/skills/<name>/SKILL.md`；保留名 `synced`、`anthropic-skills`（用了不加载）；技能目录可 symlink；会话内热加载目录变更，`/reload-skills` 兜底。

OpenCode〔A〕：源根支持平铺 `*.md` 与嵌套 `SKILL.md` 两形态（`skills/teams/release/SKILL.md` 合法，ID=release）；含 SKILL.md 的目录不再向内搜更多技能；跳过隐藏文件与 node_modules；搜索深度至源根下 6 层目录；可加 HTTP catalog（`index.json`+`version` 变更刷缓存）；技能内路径相对 SKILL.md 所在目录解析。

## ⑤ 跨 harness 差异表（2025-12-18 转开放标准后）

背景核实：Anthropic 博客原文带 2025-12-18 更新注记「We've published Agent Skills as an open standard for cross-platform portability」并链接 agentskills.io〔A〕。Client Showcase 页面反复超时未直接抓取；「约 40 家客户端」为第三方转述〔C〕。

| harness | 技能目录 | 关键差异 |
|---|---|---|
| Claude Code | `.claude/skills/` | 扩展字段最多；1536 截断；压缩 5k/25k 预算；`/name` 显式调用 |
| OpenCode | `.opencode/skills/`（兼容读 `.claude`、`.agents`） | name 仅显示名，ID 取自路径且大小写敏感；每步重新播报；平铺 .md 也算技能；`skill` 动作可 allow/ask/deny |
| OpenAI Codex | `.agents/skills/`（个人 `~/.agents/skills/`） | `$skill-name` / `/skills` 调用〔C〕 |
| Gemini CLI | `.gemini/skills/` 或 `.agents/skills/` | 模型激活前有确认提示〔C〕 |
| Cursor | `.agents/`、`.cursor/`（兼读 `.claude/`、`.codex/`） | Agent 聊天 `/` 菜单〔C〕 |
| VS Code/Copilot | `.github/skills/`（兼读 `.claude/`、`.agents/`） | 聊天 `/` 菜单〔C〕 |
| Claude API | 每请求 ≤20 个，容器+代码执行工具 | 仅六标准字段〔A/B〕 |

可移植性结论：`.agents/skills/` 正成为跨 harness 共享路径（Codex 原生、Gemini CLI 视为优先别名、Cursor/VS Code/OpenCode 兼读）〔C：多源交叉一致，未逐一官方核实〕；Claude Code 的 body 特性（`!` 动态注入、参数替换）与其扩展字段在其他 harness 不生效——官方明确「仅六标准字段可跨产品打包」〔A〕。

## ⑥ 对 004 票（经验卡形态与路由机制裁定）的启示

1. 采 SKILL.md 形态即获得「索引常驻+正文按需」的模型自主路由，无需自建检索层；代价是每卡 ~100 token 常驻，数百卡时仅索引即数万 token——004 需显式裁定挂载范围（如仅 production 区入 skills 源，candidates 区不入）。
2. 封闭六字段是跨 harness 硬边界：经验卡自定义状态/溯源字段只能进 `metadata`（string→string）或正文；已锁裁决「卡上不放 confidence」与此一致；Claude Code 本地对未知字段的宽容不可作设计依据。
3. `name` 必须等于目录名：candidates→production 的 `git mv` 晋升不破约束（目录名不变）；但 `agents/<agent_type>/` 与 `team/` 两区同名卡会触发 harness 覆盖语义（Claude Code 只剩一份生效、OpenCode 后源覆盖）——路由键须全局唯一 kebab-case。
4. description 是唯一路由入口（1024 字符；Claude Code 列表 1536 截断）：经验卡 description 必须写「何时用」触发词，否则模型永不选卡。
5. 若走 API 侧（≤20/请求）：经验卡不能全量挂载，路由需两段式（先选子集再装载）。
6. 证据外置（大二进制+仓内指针）与第三级披露（references/assets 按需读）同构，两套设计不冲突。
7. 跨 harness 目标下可把 production 区 symlink 到 `.agents/skills/`（Codex 原生、多 harness 兼读）〔C〕。

## ⑦ 来源列表

〔A〕官方原文直接抓取核实：
1. https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills（2025-10-16；含 2025-12-18 开放标准更新注记）
2. https://agentskills.io/specification（开放标准规范全文：字段约束、目录结构、三级披露、~100 token / <5000 token / 500 行、skills-ref 校验）
3. https://code.claude.com/docs/en/skills（Claude Code：扩展字段全表、1536 截断、压缩 5k/25k 预算、同名冲突矩阵、封闭六字段错误样例、热加载、保留名）
4. https://opencode.ai/docs/skills/（OpenCode：发现源与优先级、每步播报、skill 工具、权限、HTTP catalog、不强制规范约束）
〔B〕官方页经搜索摘要直引（直接抓取被区域拦截）：https://platform.claude.com/docs/en/build-with-claude/skills-guide（「You can include up to 20 Skills for each request」）
〔C〕第三方转述（未直接核实，仅供线索）：aiagentslab.com（harness 目录差异表）、beri.net/shiplight/hyperfx（客户端名单）、lindbergtech.com（1% 窗口说法）、developersdigest/aiengineerinsights（API 侧容器装载细节）
