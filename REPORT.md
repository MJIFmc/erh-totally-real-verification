# 核查报告：AxiomMath 的「全实域 / CM 域上拓展黎曼猜想」论文与 Lean 形式化

日期：2026-11-30（Asia/Shanghai）
核查人：DSH 会话 lead（Team：lean-builder / statement-audit / literature-check）
证据分级：**[定理]**＝有证明且已核（模明确前提）；**[已验证]**＝本机命令/原文实测；**[推断]**＝由证据推出；**[待验证]**＝无独立复现。

---

## 0. 一句话结论

**确有此事，但必须精确表述。** 2026-11-29，Axiom Math 在 Hexagon 平台发布预印本 **hexagon:2611.01389v1**《The Extended Riemann Hypothesis for Dedekind zeta functions of totally real fields》，同时开源 Lean 4 仓库 **AxiomMath/erh-totally-real**（commit `c578e9b`，2,613 个 `.lean`，1,332,471 行）。它证明的是：

- 每个 **totally real** 数域 k：ζ_k(s) 在 Re s > 1/2 无零点；每个 Dirichlet 特征 χ 的 L_k(s, χ∘N) 同；
- 每个 totally real k 上**所有实位符号一致**（totally even 或 totally odd）的窄射线类 Hecke 特征；
- 每个 **CM 域** K：ζ_K(s) 与每个 Dirichlet norm twist L_K(s, χ∘N)。

**不是**全部数域上的 ERH，也**不是** CM 域上所有 Hecke 特征：mixed-sign 特征与一般数域仍只有 Cureton–Thorner 的 Re s > 31/32。

本机已完成**独立全量构建与公理审计**：`lake build LiteratureInputs` 以 `BUILD_EXIT=0` 完成（34,492 jobs，2,612 个 olean）；7 条主定理的 `#print axioms` **恰好**是 3 条标准公理 + 3 条外部文献公理，无 `sorryAx`、无其他公理；源码零改动。形式化部分 **[已验证]**。数学结论是**条件性定理**：模 Yuan–Zhang 2018、Dasgupta–Kakde 2023、DKSW 2023（arXiv 预印本）与 Cureton–Thorner 31/32 为真，且公理转写忠实。

---

## 1. 断言分级总表

| # | 断言 | 级别 | 证据 |
|---|---|---|---|
| 1 | 论文 hexagon:2611.01389v1 存在，Axiom Math，2026-11-29，73 页，CC BY 4.0，无 DOI，非同行评审 | **[已验证]** | Hexagon abs 页/PDF 元数据 |
| 2 | Lean 仓库与 commit `c578e9b` 存在，2,613 文件 / 1,332,471 行 | **[已验证]** | GitHub API + 本机 `git`/`wc` |
| 3 | 主仓库唯一声明 `axiom` 的文件是 `external.lean`（3 条）；`sorry`/`admit`/`native_decide`/`unsafe` = 0 | **[已验证]** | 去注释/字符串静态扫描 |
| 4 | `lake build LiteratureInputs` 全量通过（34,492 jobs，0 error） | **[已验证]** | 日志末行 `Build completed successfully` / `BUILD_EXIT=0` |
| 5 | 7 条主定理公理集 = `{propext, Classical.choice, Quot.sound, averagedColmez, dasguptaKakde, dkswDyadicUnits}` | **[已验证]** | `/mnt/mldata/math/erh/logs/axcheck-1796049209.out` |
| 6 | 依赖库 `DedekindZetaZeroFree` 两条主定理只用 3 条标准公理 | **[已验证]** | 同上（`dedekindZeta_ne_zero`, `heckeL_ne_zero`） |
| 7 | 7 条定理的陈述忠实表达论文 7 行定理表（半平面非零）；范围/差集见 §6 | **[已验证]** | statement-audit 逐行源码核对 |
| 8 | 三条公理与 YZ/DK/DKSW 原文对应（特化、不加强） | **[已验证]** | literature-check 原文逐项 |
| 9 | 论文/工程经独立第三方复核 | **没有找到**（截至核查；据我们检索，本机的构建/公理记录是首个公开可复现的独立复核） | 文献检索 |
| 10 | 数学结论（上述范围的 ERH）成立 | **条件性定理**：模 YZ Thm 1.1、DK Thm 1.3、DKSW Thm 1.1、CT 31/32 为真 + 公理转写忠实 | §7.2 信任链 |

---

## 2. 这是哪个「拓展黎曼猜想」

中文「拓展黎曼猜想」在本语境对应 **Extended Riemann Hypothesis (ERH)**：Dedekind ζ 与 Hecke L 的零点分布。本次结果的范围被论文精确限定为：

| 域 | 覆盖 | 不覆盖 |
|---|---|---|
| totally real k | ζ_k；所有 Dirichlet χ 的 L_k(s, χ∘N)；所有 **uniform sign**（totally even/odd）的有限阶 Hecke 特征 | mixed-sign 特征（Remark 1.6 明确说方法达不到） |
| CM 域 K | ζ_K；所有 Dirichlet χ 的 L_K(s, χ∘N) | K 上任意 Hecke 特征（一般不是 norm twist） |
| 一般数域 | — | 仍只有 CT 的 Re s > 31/32 |

论文摘要与新闻标题若被读成「所有数域上的 ERH」是**过度概括**；论文自身在 Remark 1.6 与 §5.5 明确承认限制。

---

## 3. 文章：是否公布、在哪里、什么状态

| 项 | 事实 | 级别 |
|---|---|---|
| 平台/编号 | Hexagon（hexagonmath.org）`2611.01389`，v1（唯一版本） | [已验证] |
| 标题 | The Extended Riemann Hypothesis for Dedekind zeta functions of totally real fields（PDF 首页作 "Report: …"） | [已验证] |
| 署名 | Axiom Math（集体署名；平台 sponsor 栏 Ashvin Swaminathan；提交 commit 作者同） | [已验证] |
| 日期 | 2026-11-29（`publishedAt` 2026-11-29 21:16:10 UTC） | [已验证] |
| 篇幅 | 73 页；8 个 `.tex` 源；57 条参考文献 | [已验证] |
| 许可 / DOI / arXiv | CC BY 4.0；**无 DOI**；不在 arXiv | [已验证] |
| 同行评审 | **无**。Hexagon 是 moderated repository，其 About 明确：acceptance "is not a judgment about its correctness, quality, or novelty" | [已验证] |
| AI/来源声明 | "A mix of human-written and AI-generated text"；"Human understanding: some parts"；Provenance：proofs 与 Lean 由 **agent swarm 生成、in-house 数学家部分复核** | [已验证]（原文） |
| 正文角色 | §3–§5 是归约的人类可读 account；关键 deduction 由 Lean 证书承担；Appendix A 明确列出证书覆盖/不覆盖什么 | [已验证] |

**结论**：这是**预印本 + 形式化证书**，不是同行评审论文。准确的引用方式是「Axiom Math 的 Hexagon 预印本（2026-11-29），附 Lean 4 形式化」。

---

## 4. Lean 代码：仓库、规模、结构

| 项 | 事实 | 级别 |
|---|---|---|
| 仓库 | `github.com/AxiomMath/erh-totally-real`，public，Apache-2.0 | [已验证] |
| commit | `c578e9b1b80b7d649bde82eb8f0ff02d176ae301`（2026-11-29T18:43:43Z） | [已验证] |
| 规模 | 2,613 个 `.lean`，1,332,471 行，源码 83 MB | [已验证] |
| 结构 | `lean/Lib`（1,107 文件 / 474,852 行，解析数论、自守形式、CM 几何基础库）；`lean/New`（1,503 文件 / 857,419 行，ERH 归约主体）；`main.lean`（7 条主定理 + 2 条输入推导）；`external.lean`（3 条公理） | [已验证] |
| 依赖 | Mathlib（rev `fc4f59e5…`）+ `AxiomMath/DedekindZetaZeroFree`（rev `15f9d0d3…`，Cureton–Thorner 31/32 的形式化）+ TauCeti（manifest 占位，0 处 import） | [已验证] |
| 基线 | 建立在 Alpöge–Claude GRH 的「readable edition」（`lsernau/grh-lean`）之上：不是 Lake import，而是 fork/rewrite/vendored（803 个 `grh/src` 路径中 800 个同路径；`Statements.lean` 逐行相同；同名文件内容改写） | [已验证] |
| 主定理可达性 | 从 7 条定理出发可达 **2,612 / 2,613** 个模块（唯一未达 `New.LiteratureInputs.Endpoints`）；本机构建产出 **2,612 个 olean**，与论文 Appendix A 的 "2,612 modules" 完全一致 | [已验证] |

### 4.1 三条外部公理（信任边界）

| Lean 公理 | 文献来源 | 发表状态 |
|---|---|---|
| `External.averagedColmez` | Yuan–Zhang, *On the averaged Colmez conjecture*, Ann. of Math. 187 (2018) 533–638, Thm 1.1（+ 2023 erratum，仅修 Thm 2.7，Thm 1.1 陈述不变） | **正式发表（peer-reviewed）** |
| `External.dasguptaKakde` | Dasgupta–Kakde, *On the Brumer–Stark conjecture*, Ann. of Math. 197 (2023) 289–388, Thm 1.3 + eq.(6) | **正式发表（peer-reviewed）** |
| `External.dkswDyadicUnits` | Dasgupta–Kakde–Silliman–Wang, *The Brumer–Stark conjecture over Z*, arXiv:2310.16399v1, Thm 1.1 + eq.(3) | **预印本**（唯一版本；截至核查无 journal ref） |

每条公理在 `external.lean` 里附精确出处（定理号、页码、DOI），并在 `docs/averaged-colmez.md` 与论文 §2、Appendix A 中给出「论文对象 ↔ Lean 对象」字典。逐项核对结论：三条都是**按原文特化 + 对象字典改写**，**没有发现加强**；主要是弱化（固定 S/T、固定 layers、只取 unit 定理、加 `HasUnitSubStar`），属安全方向。**两条是 Annals 正式论文，一条是 arXiv 预印本**——因此 Lean README 的 "three published theorems" 对 DKSW 不准确；论文摘要 "three results from the literature" 才准确。

### 4.2 三条公理之外还有一条文献输入

Cureton–Thorner 的 Re s > 31/32（hexagon:2610.00200v2，**预印本**）不是公理，而是 Lean 的**依赖仓库** `DedekindZetaZeroFree`（同一构建闭包内）。所以完整信任链是：Lean 内核 + Mathlib + CT 形式化 + YZ/DK/DKSW 三条公理 + 公理转写 fidelity。

---

## 5. 本机独立构建与公理审计（核心证据）

### 5.1 环境与命令

```bash
# 资产
#   主仓库 clone: /mnt/mldata/math/erh/erh-totally-real @ c578e9b（git status 干净）
#   依赖 clone:   /mnt/mldata/math/erh/DedekindZetaZeroFree @ 15f9d0d
#   已编译 mathlib: /mnt/create/math/pntfull/.lake/packages/mathlib @ fc4f59e5（Lean v4.36.0）
cd /mnt/mldata/math/erh/erh-totally-real
cp -a /mnt/create/math/pntfull/.lake/packages/. .lake/packages/
cp -a /mnt/mldata/math/erh/DedekindZetaZeroFree .lake/packages/dedekind_zeta
git clone --filter=blob:none https://github.com/TauCetiProject/TauCeti.git .lake/packages/TauCeti
git -C .lake/packages/TauCeti checkout d91980bdc255e6e50506be147ad9bcb88eb9fcc0
lake build LiteratureInputs
```

- 工具链：Lean `v4.36.0`（commit `611c117b…`），Lake 5.0.0。**注意**：本机 Lake 5.0 的 `lake build` 没有 `-j/--jobs` 选项。
- 全程**未修改任何证明源码**；构建后 `git status --short` 为空。
- TauCeti 虽在 manifest 中，但主仓库与 dedekind_zeta 均 **0 处 `import TauCeti`**，不进构建闭包；保留真实 clone 只为满足 Lake 的 rev 校验。

### 5.2 结果

| 项 | 数值 |
|---|---|
| 构建命令 | `lake build LiteratureInputs` |
| 最终日志 | `Build completed successfully (34492 jobs).` / `BUILD_EXIT=0` |
| 构建耗时 | 成功轮 18:09:55 → 22:31（**4 h 21 min**）；从首轮启动计总耗时 **5 h 41 min** |
| 编译模块 | 非 mathlib **8,120 个**全部编译：主仓库 root **2,612**（产 2,612 个 olean = 论文自述的 2,612 modules）+ DedekindZetaZeroFree 3,850 + vendor 1,658；mathlib 复用 8,731 个预编译 olean |
| 错误数 | 成功轮 **0**（首轮唯一 error 是**我们自己**启动了两份并发构建、竞争同一输出路径所致的环境性错误；重跑后消失） |
| 最慢单模块 | `New/Derivatives/Vacuum/PhysicalSignedGraphBaseChange`（51 行）**8,742 s ≈ 2 h 26 min**，观测峰值 RSS **54.7 GB**、进程总足迹约 61 GB、swap 高水位约 59.5 GB，系统可用内存一度降到 0–2 GB；这是资源极限，不是证明错误 |
| `.lake` 体积 | 67 GB（含复用 mathlib） |

### 5.3 公理审计（原始输出）

`/tmp/axcheck.lean`：
```lean
import main
#print axioms LiteratureERH.totallyReal_normTwist
#print axioms LiteratureERH.totallyReal_poleRemovedZeta
#print axioms LiteratureERH.totallyReal_uniformSign
#print axioms LiteratureERH.cm_normTwist
#print axioms LiteratureERH.cm_poleRemovedZeta
#print axioms LiteratureERH.centralConj_normTwist
#print axioms LiteratureERH.centralConj_poleRemovedZeta
#print axioms DedekindZetaZeroFree.dedekindZeta_ne_zero
#print axioms DedekindZetaZeroFree.heckeL_ne_zero
```

`lake env lean /tmp/axcheck.lean` 退出码 0，原始输出（`/mnt/mldata/math/erh/logs/axcheck-1796049209.out`）：

```
'LiteratureERH.totallyReal_normTwist' depends on axioms: [propext,
 Classical.choice,
 External.averagedColmez,
 External.dasguptaKakde,
 External.dkswDyadicUnits,
 Quot.sound]
'LiteratureERH.totallyReal_poleRemovedZeta' depends on axioms: [propext,
 Classical.choice,
 External.averagedColmez,
 External.dasguptaKakde,
 External.dkswDyadicUnits,
 Quot.sound]
'LiteratureERH.totallyReal_uniformSign' depends on axioms: [propext,
 Classical.choice,
 External.averagedColmez,
 External.dasguptaKakde,
 External.dkswDyadicUnits,
 Quot.sound]
'LiteratureERH.cm_normTwist' depends on axioms: [propext,
 Classical.choice,
 External.averagedColmez,
 External.dasguptaKakde,
 External.dkswDyadicUnits,
 Quot.sound]
'LiteratureERH.cm_poleRemovedZeta' depends on axioms: [propext,
 Classical.choice,
 External.averagedColmez,
 External.dasguptaKakde,
 External.dkswDyadicUnits,
 Quot.sound]
'LiteratureERH.centralConj_normTwist' depends on axioms: [propext,
 Classical.choice,
 External.averagedColmez,
 External.dasguptaKakde,
 External.dkswDyadicUnits,
 Quot.sound]
'LiteratureERH.centralConj_poleRemovedZeta' depends on axioms: [propext,
 Classical.choice,
 External.averagedColmez,
 External.dasguptaKakde,
 External.dkswDyadicUnits,
 Quot.sound]
'DedekindZetaZeroFree.dedekindZeta_ne_zero' depends on axioms: [propext, Classical.choice, Quot.sound]
'DedekindZetaZeroFree.heckeL_ne_zero' depends on axioms: [propext, Classical.choice, Quot.sound]
```

**判定**：7 条主定理的公理集**恰好**是 `{propext, Classical.choice, Quot.sound, averagedColmez, dasguptaKakde, dkswDyadicUnits}`；**无 `sorryAx`、无其他公理**。依赖库 CT 31/32 的两条主定理只依赖 3 条标准公理。与论文 Appendix A 自述完全一致。

### 5.4 静态扫描

| 模式 | 主仓库（2,613 文件） | 依赖仓库（5,528 文件，含 vendor） |
|---|---|---|
| `sorry` | **0** | 2，仅在 `Challenge/DedekindZetaChallenge.lean`（挑战题占位，**不在**主定理依赖闭包） |
| `axiom` | **3**，全部在 `external.lean` | 0 |
| `admit` / `native_decide` / `unsafe` / `implemented_by` / `extern` / `partial` | 0 | 0 |
| `opaque` | 0 | 7，均为**带定义**的 `opaque`（不是 axiom，`#print axioms` 不把它们算作公理） |

结论：**形式化部分已由本机独立复现并通过**；公理边界与作者声明一致。

---

## 6. 形式化陈述审计

**裁决：忠实，但范围较窄。**

- 7 条主定理与论文 `certificate.tex` 的 7 行表**逐条语义对应**；核心断言 `1/2 < Re s → entireRayHeckeL … ≠ 0` 没有弱化、没有把结论写进定义/前提、前提可满足。 [已验证-源码级]
- `entireRayHeckeL` = 论文的去 s=1 极点、**无 Γ 因子**的 Hecke L（唯一整延拓；principal 在 s=1 的值由留数计算，不是定义出来的）。 [已验证-源码级]
- `normRayClassChar` = χ∘N，模 qO_k；`IsUniformSign` = totally even ∨ totally odd；`IsCMField`/`IsTotallyReal` 是 Mathlib 标准定义；`centralConj` 的 `hconj` 等价于论文"诱导复共轭的自同构"条件。 [已验证/推断]
- **差集**（Lean 未覆盖、论文文字声称）：临界带零点落在 Re=1/2、素数理想定理误差项、abelian 域命题、primitive 特征零点句。论文 Appendix A 自己声明这些不在证书范围；它们由函数方程等标准论证从半平面非零推出，但本仓库未形式化。 [已验证]
- 两个显式条件 `[NeZero q]`、`hm : m ≠ ⊥` 是论文 q≥1 / m≠0 的显式化，且**对命题为真必要**（m=⊥ 的 delta 特征给出 L=s−1，在 s=1 为零）。 [已验证-源码+玩具脚本]
- `main.lean` 实际有 9 条 theorem（7 条主结果 + `dyadicInput`/`arithmeticInputs` 两条输入推导）；证书说 "seven theorems" 指 7 条主结果，属文档措辞而非数学差异。 [已验证]

详见 [statement-audit.md](statement-audit.md)。

---

## 7. 文献与信任链

### 7.1 三条公理与原文

| 公理 | 原文核对 | 转写关系 |
|---|---|---|
| `averagedColmez` | YZ Ann. of Math. 187 (2018) Thm 1.1，printed pp. 534–535：$\frac1{2^g}\sum_\Phi h(\Phi)=-\frac12\frac{L_f'(0,\eta)}{L_f(0,\eta)}-\frac14\log(d_{E/F}d_F)$；高度归一化 $(2\pi)^{-g}$ metric，$h=\widehat{\deg}/[K:\mathbb Q]$；2023 erratum 只修 Thm 2.7 | 特化到构造的 CM 扩张 $P.F/k$；$|disc F|/|disc k|=d_{E/F}d_F$；无加强（公理只对 `P.F`，比"任意 CM 扩张"弱） |
| `dasguptaKakde` | DK Ann. of Math. 197 (2023) Thm 1.3 eq.(6)：$\Theta_{S,T}^{\#}\in\mathrm{Fitt}_{\mathbb Z[G]^-}(\mathrm{Cl}^T(H)^{\vee,-})$ | 特化到 cyclotomic layers、固定 S/T、odd ℓ、full dual；加 `HasUnitSubStar`；弱化（安全方向） |
| `dkswDyadicUnits` | DKSW arXiv:2310.16399v1 Thm 1.1 eq.(3)：完全分裂素数上的 unit，三条性质（$|u|_w=1$、$\sum\chi(\sigma)\mathrm{ord}_{\sigma^{-1}\mathfrak P}(u)=L_{S,T}(\chi,0)$、$u\equiv1\bmod T$） | 特化到 dyadic layers、固定 S/T、只取 unit 定理；弱化（安全方向） |

**注意**：DKSW 仍是 arXiv 预印本（v1，2023-10-25，56 页，无 journal ref）；Lean README 的 "three published theorems" 对 DKSW 不准确。YZ 与 DK 是正式发表的 Annals 论文。

### 7.2 完整信任链

要得到"这些 ERH 命题为真"这一数学结论，需要同时接受：

1. **YZ Thm 1.1**（Annals 2018，peer-reviewed；erratum 2023 不影响 Thm 1.1 陈述）；
2. **DK Thm 1.3 eq.(6)**（Annals 2023，peer-reviewed）；
3. **DKSW Thm 1.1 eq.(3)**（**预印本**）；
4. **Cureton–Thorner 31/32**（hexagon:2610.00200v2，**预印本**；其 Lean 形式化 `DedekindZetaZeroFree` 经本机构建，公理只有 3 条标准公理）；
5. **Lean 内核 + Mathlib + 上述形式化**（本机 `BUILD_EXIT=0` + 公理审计通过）；
6. **三条公理与印刷定理的 fidelity**（高度/L 函数/Θ/Fitting/ord 归一化等对象字典）——这是**人读**的核对，论文 Appendix A 明确说 "the proof assistant cannot check that a formal statement says what a paper says"；
7. **论文正文 §3–§5 的数学叙述**——未经同行评审；其 deduction 由 Lean 证书承担。

**"条件性"的准确含义**：Lean 开发证明的是 `A ∧ B ∧ C ⟹ 七个主定理`。数学上，若 A、B、C 三条命题为真且公理转写忠实，则结论是**无条件定理**；"conditional" 只是说形式化没有证明 A/B/C 本身，而不是说 ERH 的真假未知。

---

## 8. 第三方复核与同行评审

**截至 2026-11-30，没有找到针对本 ERH 工程的独立构建、独立公理审计或技术审稿；本报告 §5 是本机独立复现的记录。**

- 唯一独立技术性检查是 [GitHub issue #1](https://github.com/AxiomMath/erh-totally-real/issues/1)（2026-11-29）：指出 `docs/averaged-colmez.md` 与 `external.lean` 的文档不一致；同时独立核对了三条引用的页码/公式号（arXiv:2310.16399v1 Thm 1.1 p.4 eq.(3)；DK Thm 1.3 eq.(6) p.6；`AveragedColmez.lean` 公式与 YZ Thm 1.1 含 \(d_{E/F}d_F\) 项一致）。未运行代码。
- MIT Andrew Sutherland 的复核（2026-11-27）与 Naskręcki 的 dashboard 只覆盖 **Alpöge GRH**；Sutherland 页面明确写 "Dedekind zeta functions, Hecke L-functions … are not among the statements that were checked."
- AI News 的二次分析明说 "neither build was independently reproduced"；HN 仅 2 条无技术内容评论；Lifeboat 等为新闻摘要。
- Hexagon 不是同行评审；论文无 DOI；Lean 代码不随论文存档（Hexagon 明确不收 Lean 代码，只接受链接）。
- 与 Alpöge GRH 的关系：**不是** Lake import（manifest 只有 mathlib + DedekindZetaZeroFree）；是 fork/rewrite/vendored，GRH 不是数学假设，只是方法与代码基础。仓库里另有一条 `theorem grh : DirichletLNonvanishingRightOfHalf`（k=ℚ 回归），不是 ERH 主定理的假设。

---

## 9. 范围限制（不要被标题/新闻过度概括）

- **totally real**：覆盖 ζ_k、所有 Dirichlet norm twists、所有 **uniform sign** 的有限阶 Hecke 特征；**mixed signature 不覆盖**（Remark 1.6；§5.5）。
- **CM**：覆盖 ζ_K 与 **Dirichlet norm twists**；**不覆盖** CM 域上任意 Hecke 特征。
- **一般数域**：不覆盖；仍只有 CT 的 Re s > 31/32。
- **"零点在线上"**：论文由函数方程从半平面非零推出；**Lean 证书只证半平面非零**，没有形式化函数方程反射。论文 Appendix A 明确列出这一点。
- **素数理想定理误差项**：论文 Corollary 1.2 写出 \(O(x^{1/2}\log(D_kx^{[k:\mathbb Q]}))\)；Lean 未形式化。

---

## 10. 如何自行复核（可复现命令）

```bash
# 1) 取仓库与依赖
git clone https://github.com/AxiomMath/erh-totally-real
git clone https://github.com/AxiomMath/DedekindZetaZeroFree
# 2) 需要 Lean v4.36.0 + mathlib rev fc4f59e5（可用 lake exe cache get 或复用已编译 mathlib）
cd erh-totally-real
mkdir -p .lake/packages
cp -a <mathlib-build>/.lake/packages/. .lake/packages/
cp -a ../DedekindZetaZeroFree .lake/packages/dedekind_zeta
git clone --filter=blob:none https://github.com/TauCetiProject/TauCeti.git .lake/packages/TauCeti
git -C .lake/packages/TauCeti checkout d91980bdc255e6e50506be147ad9bcb88eb9fcc0
# 3) 构建（本机 Lake 5.0 无 -j 选项；内存建议 ≥64 GB）
lake build LiteratureInputs
# 4) 公理审计
cat > /tmp/axcheck.lean <<'EOF'
import main
#print axioms LiteratureERH.totallyReal_normTwist
#print axioms LiteratureERH.totallyReal_poleRemovedZeta
#print axioms LiteratureERH.totallyReal_uniformSign
#print axioms LiteratureERH.cm_normTwist
#print axioms LiteratureERH.cm_poleRemovedZeta
#print axioms LiteratureERH.centralConj_normTwist
#print axioms LiteratureERH.centralConj_poleRemovedZeta
EOF
lake env lean /tmp/axcheck.lean
```

合格线：`Build completed successfully` / `BUILD_EXIT=0`；每条定理只依赖 `propext, Classical.choice, Quot.sound` + 三条外部公理。

**资源提示**：`New/Derivatives/Vacuum/PhysicalSignedGraphBaseChange.lean`（51 行）单模块峰值工作集约 60 GB、耗时 2 h 26 min（本机 62 GB RAM + NVMe swap）；内存不足会极慢甚至 OOM。这是本工程复现的主要门槛。

---

## 11. 参考

- 论文：https://hexagonmath.org/2611.01389
- Lean：https://github.com/AxiomMath/erh-totally-real
- 依赖：https://github.com/AxiomMath/DedekindZetaZeroFree
- Yuan–Zhang：https://doi.org/10.4007/annals.2018.187.2.4 ；erratum https://doi.org/10.4007/annals.2023.198.2.8
- Dasgupta–Kakde：https://doi.org/10.4007/annals.2023.197.1.5
- DKSW：https://arxiv.org/abs/2310.16399
- Cureton–Thorner：https://hexagonmath.org/2610.00200
- Alpöge GRH（readable edition）：https://github.com/lsernau/grh-lean
- Hexagon About（moderation 语义）：https://hexagonmath.org/about

### 本仓库文档

- [statement-audit.md](statement-audit.md)：陈述逐条核对、差集、边界情形、循环性检查
- [literature.md](literature.md)：三公理原文对照、第三方复核清单、条件性辨析
- [lean-build.md](lean-build.md)：构建与公理审计完整记录
- 构建日志：`/mnt/mldata/math/erh/logs/build-rerun-1796033390.log`
- 公理输出：`/mnt/mldata/math/erh/logs/axcheck-1796049209.out`
