# 维护：优化 SKILL

本文件只服务本仓库的作者：怎么把一次实战结算成 skill 的改动。它不是 skill 内容——安装器只发布 `skills/`，外部项目里的 agent 不需要读它。判据来源是 `.agents/skills/writing-for-agents/`（vendored，锁在 `skills-lock.json`）；本文件只把它落成这个仓库的流程。

维护对象：`skills/*/SKILL.md` 与其 `references/`。本文件自己也按这套流程维护。

## 输入

一次优化只结算**已发生的实战**：本次 session 的台账、plan、失败 / 观测输出、提交记录。没有实战文件就没有优化；放在 session 末尾写，是因为要先有经验可结算。

## 准入

1. **证据**：每条改动指到一次实战（项目 + fact id / 命令 / 输出 / 提交）。指不到的丢弃，不写成规则。
2. **no-op**：这条是否改变 agent 的默认行为？不改变就删句；判不了就标 `待证`。判定靠跑一次文档，不靠讨论。
3. **单一真相源**：先 grep 现有行，重复就合并，不追加第二份。

写规则用正向目标（「写成 X」）；禁令只留无法正向表达的硬护栏。

## 归位

| 归位 | 什么时候 | 形状 | 落点 |
|---|---|---|---|
| workflow | 每个 lane / 每次开工都要做；漏掉让整轮无效（假绿、漏预注册、判据错位）；或它是顺序约束（B 必须在 A 前） | 祈使句、有序、每条带完成判据 | SKILL.md 步骤区（所有分支）；分支流程的 reference（如 `references/loop.md`、`gate.md`、`progress.md`） |
| lesson | 只在特定症状 / 形态出现时才需要查；价值是诊断与区分 | 症状 → 机制 → 规则，一条 | `references/lessons/<区>.md` 或对应 reference 的表 / 节 |
| 只留指针 | 新分支，本次只有一两个点，还撑不起一节 | leading word + 一行指针 | SKILL.md 的约束列表 / 触发句 |
| 项目事实 | 只对这个项目 / 版本成立 | — | 项目的 `docs/facts.md`，不进 skill |
| 待证 | 有观察，没结算 | — | 提交信息的 `待证` 节 |

两道硬门：

- **lesson 门**：写不出「什么症状出现时该翻这一条」→ 不是 lesson。
- **workflow 门**：写不出「做完的判据」和「它在序列里的位置」→ 不是 workflow。

同一条经验可以两处：workflow 只放最小动作 + pointer，机制细节留 lesson；细节不复制进步骤。

## 晋升与降级

- lesson → workflow：同一触发在 ≥2 次实战里都是「事后才想起」，或每次都要查。
- workflow → lesson / 指针：只有部分分支用得上，每次运行都付 context load 不划算。
- 依据仍是 no-op 判据：改变默认行为才留。

## 修剪

每轮优化至少带一条删除 / 合并候选；这轮没有可删的，就在提交信息里写明为什么现有行仍成立。只加不删的默认结局是 sediment。

## 提示词（模板）

```text
在 <skill-repo> 根目录优化 skills/face-spaghetti，提交到 draft-<MM-DD>。
实战输入：<项目>/<facts>/<plan>/<失败或观测输出>。
按 MAINTENANCE.md 结算：每条经验给证据 → 过 no-op 判据 → 归位 → 带删除/合并候选；不确定的记 待证，不写成规则。
收口：python tools/validate_skills.py 绿；commit message 逐条写「证据 → 归位 → 删/合并」。
```

粘贴时把 `<skill-repo>`、`<项目>` 换成当前机器上的实际值；本文件不存这些路径。

## 收口

- `python tools/validate_skills.py` 通过（CI 同款）。
- 提交在 `draft-<MM-DD>` 分支；提交信息按仓库既有格式，`【<MM-DD>更新】` 开头，逐条写「证据 → 归位 → 删/合并」，未结算的进 `待证` 节。
- `SKILL.md` 净增行要说明理由；能下沉到 reference 的不放顶层。

## 边界

- 本文件是仓库维护流程，不写进 `skills/`：安装器只发布 `skills/`，外部项目里的 agent 不为它付 context load。
- 引用用仓库相对路径；外部项目用 `<项目>` 占位。路径只在粘贴提示词时实例化。