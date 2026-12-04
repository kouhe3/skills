# 项目适配与 as-built SPEC

入口在 `SKILL.md` §9–§10；硬依赖 setup 留在那里。

## 9. 项目适配与 mattpocock/skills 配套

每仓库配置统一落 `docs/agents/`，由两个 setup 分工写，谁也不重写对方的文件。

| 配置面 | 文件 | 依赖 | 谁写 |
|---|---|---|---|
| issue tracker（backlog 发布去处） | `docs/agents/issue-tracker.md` | 软：缺了退回 plan 目录 `backlog.md` | `/setup-matt-pocock-skills` |
| triage 标签词表 | `docs/agents/triage-labels.md` | 软 | 同上（仅装了 `triage` 时） |
| 领域文档（glossary / ADR 消费规则） | `docs/agents/domain.md` | 软：缺了静默继续 | 同上 |
| 本 skill 落点 | `docs/agents/face-spaghetti.md` | **硬**：缺了先跑 setup；用户拒绝时用默认落点并在 plan 记 `config=default` | 本 skill（`references/setup.md`） |

**四本账，各写各的**：账本清单、落点、作者与逐 skill 的接入位置（三种取证模式、两方向交接）见 `references/pairing.md`。fact 是唯一事实源：glossary 只收 `已证` 术语（或纯命名决定），ticket / spec 只引用 fact id。

**指令文件里只有指针**：两套 setup 共用 `CLAUDE.md`（其次 `AGENTS.md`）里的 `## Agent skills` 块；本 skill 在里面加 `### Face Spaghetti`，一行指到 `docs/agents/face-spaghetti.md`。块不存在时不替对方创建，文末追加一行独立指针。

**落点表**（`docs/agents/face-spaghetti.md` 记录）：台账路径 + `FACTS_FILE`、plan/todo 路径 + `PLAN_GLOBS`、一次性探测目录（`work/` / `probe/`）、仪器目录（`tools/`）与只读 oracle、判据定义域表路径、共享资源的隔离方式与恢复命令、门禁命令（`verify` / `append-only-check`）。本机事实（解释器 / SDK 绝对路径、服务名、账号）也写这里——换机器就失效的东西只进仓库，不进 skill；默认值只是约定，可用 `FACTS_FILE` / `PLAN_GLOBS` 覆盖。

**门禁按目录发现，不要逐条登记**：同形脚本（`tools/*_diff.py` 一类）全部自动入列、默认带 `--selftest`，少数例外写进脚本自己的 override 表；这样「加一条 lane 只加一个文件」，中心表不会再和实际数量打架。同时给单 lane 开关（`--only <name>`）——全量要几分钟时，迭代必须能缩到秒级。命令不在 PATH 上要记一条 FAIL（`exit_code=127` + 原始错误），而不是让门禁脚本自己抛异常崩掉。

**忽略规则锚定根目录**：`.gitignore` 的 `oracle/` 会匹配任意层级的同名目录，把 `tools/oracle/` 一起吞掉；只忽略仓库根时写 `/oracle/`。生成的 JSON/manifest 显式 `newline="\n"`，与 `.gitattributes` 的 `eol=lf` 对齐。

**首次使用的硬依赖**：仓库没有 `docs/agents/face-spaghetti.md` 时，先按 `references/setup.md` 跑一次 setup（读现状 → 逐节确认 → 写文件），再开工；用户明确拒绝时退回默认落点，并在 plan 头部记 `config=default`。setup 是 prompt 驱动的；想核验现状就说「只看不写，报漂移」，没有独立的 verify 模式。

**领域文档（软依赖）**：改机制前读该区域的 ADR，claim / plan 的术语用 `docs/agents/domain.md` 指向的 glossary（单上下文即根 `GLOSSARY.md`）定义；与 ADR 冲突时显式写出冲突，不静默覆盖。文件不存在就静默继续，不提议先补文档。术语进 glossary 前必须 `已证`（或它是纯命名决定）；`待证` 猜测不进 glossary / ADR。

## 10. 出口：as-built SPEC

屎山阶段要有**出口产物**，否则下一棒只能重考古。出口就是 as-built SPEC：把「这块地已经测绘过」交给 spec-driven 流程（mattpocock 式 to-build SPEC）当底图。

| 种类 | 谁写 | 里面放什么 | 用途 |
|---|---|---|---|
| **as-built SPEC** | 本 skill 的探测阶段产出 | 只放 `已证`：判据 + 命令 + 实测数字 + 不可判项与回流条件 | 交接底图，证明「这里已经可判」 |
| **to-build SPEC** | 接手方（正常流程） | 目标、验收、未实现部分 | 开工输入 |

**两份各写各的**：as-built 只放 `已证` 数字与不可判项，出现「应该/计划/大概」就是 to-build 漏进来了；to-build 只放目标与未实现部分，引用 `已证` 数字时回引 as-built 的 fact id。

- **位置**：`docs/SPEC-<base-hash>-<area>.md`，一域一份（按被判表面的边界分，不按轮次分）。`base-hash` = 判定基座 commit 的前 9 位（**不是日期**）：基座或 oracle 指纹漂移 ⇒ 按新 hash 另起一份、旧文件置「过期」，不原地改数字——SPEC 的有效范围由基座决定，日期只能说明谁先写。
- 建新文件前先 `grep` 同一被判面是不是已经有文件：一个域两份（哪怕两份内容都对）就已经是漂移，数字迟早对不上。
- **五段式**：定义域（源文件 + 行数 + oracle + 基座）→ 可复现现状（命令 + 数字）→ 判据（每条一行：lane / 判据形态 / 规模 / fact id）→ 不可判项 + 回流条件 → 失效条件（上游改哪些文件就作废）。缺第 4 段就等于谎称已经判全。
- **入料门槛**：只收台账里 `已证` 的行；`待证` 不收。每条判据都能指回 fact id，事实与规格不各说各话。
- **判据句必须是验收**：`<command> → <期望输出/数字>`，不能是方法猜想。反例（实测推翻）：预注册写「两次运行只在 salt/iv 上不同」，而 IV 是随机的 → 所有密文字节都变；正确写法是实测出来的「共享 33 字节前缀，分歧点落在 salt 内」。
- **不可判项比判据更值钱**：把「SQLite 字节跨版本不可比」「同一对象二次 init 会崩」「某删除顺序依赖哈希遍历」写进第 4 段，能直接挡住接手方的误判；这些往往只在探测阶段才看得见。
- **出口可以是一张表**：SPEC 的判据表没有**全量分母**；补一张「目标定义 → 是否已判 → 出处」的机械表（含未判清单），接手方才能看出「剩下多少」。表由脚本生成、`--check` 挡漂移，散文只写表里读不出来的东西。
- **维护**：SPEC 会随台账漂。能从台账机械生成的部分（判据表）就机械生成，判断性内容（陷阱、边界解释）手写；`grep -c` 计数、`--selftest` 数字这类会变的量写在 SPEC 里时同时写生成命令。
