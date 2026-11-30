# AxiomMath/erh-totally-real 构建与公理审计记录

- 日期：2026-11-30（Asia/Shanghai）
- 执行：lean-builder（Team 子代理，任务板 task-1）
- 目标仓库：`github.com/AxiomMath/erh-totally-real`，commit `c578e9b1b80b7d649bde82eb8f0ff02d176ae301`
- 本地路径：`/mnt/mldata/math/erh/erh-totally-real`
- 配套论文：hexagon:2611.01389v1《The Extended Riemann Hypothesis for Dedekind zeta functions of totally real fields》

> 断言分级：**已验证** = 有本机命令输出/退出码/哈希支持；**推断** = 仅源码阅读或外部材料支持，未由机器检查；**待验证** = 尚无证据。

---

## 0. 结论摘要

**已验证（本机实际构建 + 公理检查）**：

1. `lake build LiteratureInputs` 在 Lean 4.36.0 下**构建成功，退出码 0**：
   `Build completed successfully (34492 jobs).` / `BUILD_EXIT=0`。
   非 mathlib 的 8120 个 Lean 模块全部编译并通过内核检查（main 2612 + DedekindZetaZeroFree 3850 + class-field-theory vendor 1658）；mathlib 复用同 rev 的 8731 个预编译 olean。
2. 7 条主定理的 `#print axioms` **全部**为且仅为：
   `[propext, Classical.choice, External.averagedColmez, External.dasguptaKakde, External.dkswDyadicUnits, Quot.sound]`
   ——即 3 条 Lean 标准公理 + `external.lean` 中 3 条外部文献公理；**没有 `sorryAx`，没有其他公理**。与论文 Appendix A 自述一致。
3. 主仓库 2613 个 `.lean` 文件（1,332,471 行）中，`axiom` 声明**只有 `external.lean` 的 3 条**；`sorry`/`admit`/`native_decide`/`opaque`/`unsafe` 均 0 命中（去注释/字符串后）。
4. 依赖库 `DedekindZetaZeroFree` 的 `dedekindZeta_ne_zero` 与 `heckeL_ne_zero` 只依赖 `[propext, Classical.choice, Quot.sound]`。

**未验证/局限**：本机 62 GB 内存对单模块 `New.Derivatives.Vacuum.PhysicalSignedGraphBaseChange` 处于临界（该模块编译 8742 s=2h26m，观测峰值 RSS 54.7 GB、进程总足迹约 61 GB，系统可用内存一度降到 0–2 GB，swap 高水位约 59.5 GB）。构建最终成功，但耗时远高于正常（整轮 4h21m）。

---

## 1. 资产与版本核对（已核实）

| 资产 | 路径 | 版本/校验 |
|---|---|---|
| 主仓库 | `/mnt/mldata/math/erh/erh-totally-real` | `git rev-parse HEAD` = `c578e9b1b80b7d649bde82eb8f0ff02d176ae301`；构建前后 `git status --short` 均为空（**源码未改动**） |
| 依赖仓库 | 本地 `/mnt/mldata/math/erh/DedekindZetaZeroFree` → 复制为 `.lake/packages/dedekind_zeta` | HEAD = `15f9d0d31f2336fbc38f8c111e8d3b46e337bfe4`（与 manifest 一致） |
| mathlib（预编译复用） | `/mnt/create/math/pntfull/.lake/packages/` → `cp -a` 进 `.lake/packages/` | HEAD = `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`（与 manifest 一致）；8731 个 `.olean` |
| TauCeti | `.lake/packages/TauCeti`（blobless clone 后 checkout） | HEAD = `d91980bdc255e6e50506be147ad9bcb88eb9fcc0`（与 manifest 一致） |
| 工具链 | `leanprover/lean4:v4.36.0` | `Lean (version 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9)`；Lake 5.0.0-src+611c117 |

关键文件 SHA-256：

```
40d6aaf25e00d9954ff88e741a4f923e99b6d0f03400c6c8c7ed0746251a4f62  main.lean
9217015ace0016b58ef7944eed137b253d84ca015a179078e75e60a1930a6602  external.lean
582a63f8f9c5128067b688778c1051cf1464c3ca9d57b9325025c051c29b774a  lean-toolchain
85d7e10409663f92cc924983410f9abfbb6ad6be4d00616d9d465c4e4f61b9a5  lake-manifest.json
f45671c850a5dcb3909d16708036c052223ede5ed208097a0198618b37aaef27  lakefile.toml
```

说明：
- mathlib 与各依赖包用 `cp -a` **真实复制**（未用硬链接），源目录 `/mnt/create/math/pntfull` 未被触碰；`DedekindZetaZeroFree` 整目录（含 `.git` 与 `vendor/class-field-theory`）复制为 `dedekind_zeta`。
- TauCeti 虽在 `lake-manifest.json` 中作为 dedekind_zeta 的传递依赖，但主仓库与 dedekind_zeta 中 `^import TauCeti` 均为 **0 处**（`grep -rn --include='*.lean' '^import TauCeti'` 计数为 0），其模块不进入构建闭包；保留真实 clone 仅满足 Lake 的 manifest rev 校验。

---

## 2. 构建过程

### 2.1 命令

```bash
cd /mnt/mldata/math/erh/erh-totally-real
export PATH="$HOME/.elan/bin:$HOME/.local/bin:$PATH"
taskset -c 0-15 lake build LiteratureInputs        # 首轮（Lead 启动）
lake build LiteratureInputs                        # 重跑（32 核，18:09:55 起）
```

- 本机 Lake 5.0.0 的 `lake build` **没有** `-j/--jobs` 选项（`-j` 会报 `error: unknown short option '-j'`），并发由 Lake/Lean 任务队列决定；首轮用 `taskset -c 0-15` 限核。
- 默认 facet 为 `irArts`（每个模块生成 `.olean/.ilean/.c`），Lean 以 `-j1` 逐模块调用。
- 工程设置：`maxHeartbeats = 4000000`，`moreLeanArgs = ["--tstack=400000"]`（`lakefile.toml`）。

### 2.2 时间线（已核实）

| 时间 | 事件 |
|---|---|
| 16:43–16:49 | 环境搭建：`cp -a` mathlib 及依赖（7.7 GB）、复制 dedekind_zeta、blobless clone TauCeti 并 checkout `d91980b` |
| 16:46 | 冒烟：`lake build Statements` → `Build completed successfully (18252 jobs)`，15 s |
| 16:49:41 | 首轮 `lake build LiteratureInputs` 启动（Lead，PID 2379802，日志 `build-literature.log`） |
| 16:49:44 | lean-builder 误启第二份重复构建（日志 `build-1796028585.log`）；16:53 已 kill 其进程组，保留 Lead 的构建 |
| 16:51 | 出现唯一一条 error：`ValuedFieldTheory.Ramification.HilbertRamification.GaloisStabilizer` 的 olean `no such file or directory`——重复构建竞争同一输出路径所致（**环境性，不是证明错误**） |
| 18:08 | 首轮结束：`Some required targets logged failures: - ...GaloisStabilizer` → `error: build failed`（失败模块的下游子图被剪枝；首轮实际编译 4129 模块） |
| 18:09:55 | 重跑 `lake build LiteratureInputs`（PID 2666514，日志 `build-rerun-1796033390.log`），重建失败模块并放行被剪枝模块 |
| 19:37:47–22:04 | 单模块 `New.Derivatives.Vacuum.PhysicalSignedGraphBaseChange` 编译，耗时 **8742 s（2 h 26 m）**；其余模块 22:04–22:31 收尾 |
| 22:31 | `Build completed successfully (34492 jobs).`，随后 `BUILD_EXIT=0` |
| 22:33 | `lake env lean /tmp/axcheck.lean` 公理审计完成（4.8 s） |

- 重跑耗时 **4 h 21 m**；从首轮启动计总耗时 **5 h 41 m**。
- 重跑日志 0 条 error；19594 条 warning 全部为良性类别（deprecated 提示、unused simp 参数、linter 建议、module-system import 提示、vendor 缺失 docstring 等），日志中 `sorry` 出现次数为 0。

### 2.3 唯一阻塞模块与资源数据（已核实）

`New.Derivatives.Vacuum.PhysicalSignedGraphBaseChange`（51 行，含 `set_option maxHeartbeats 400000 in` 的重定理）：

- 日志行：`✔ [34220/34492] Built New.Derivatives.Vacuum.PhysicalSignedGraphBaseChange (8742s)`；
- 进程起止：19:37:47 启动，22:04 完成；
- 观测峰值 RSS：**54.7 GB**（`VmRSS 54,678,304 kB`）；进程总足迹 RSS+swap 约 **61 GB**；
- 系统内存/swap：构建期间系统可用内存一度降至 0–2 GB，swap 使用高水位约 **59.5 GB**（swap 分区 192 GB，NVMe），majflt 累计约 5900 万次；
- 它是主定理包 `main` 的**证明依赖闭包内**模块，最短 import 路径（脚本 BFS 实算）：

```
main
→ New.Reduction.EndpointInputs
→ New.Derivatives.Vacuum.GlobalCMModelToTheta
→ New.Reduction.PhysicalMarkedThetaPowers
→ New.Reduction.PhysicalCMModel
→ New.Derivatives.Vacuum.PhysicalCMSignedClass
→ New.Derivatives.Vacuum.PhysicalSignedGraphBaseChange
```

即它不是可跳过的旁支，而是 7 条主定理证明项的一部分。作者环境大概率有更大内存；本机 62 GB 下该模块工作集略超物理内存，造成约 2.4 h 的 swap 抖动。

### 2.4 构建环境干预记录（透明披露）

- `cp -a` 复制预编译 mathlib 与依赖包（未重建 mathlib）；
- 未修改任何证明源码；`git status --short` 构建前后均为空；
- 未修改 `lakefile.toml` / `lake-manifest.json` / `lean-toolchain`；
- 曾临时尝试 `vm.swappiness=10`、`drop_caches`、zram 压缩 swap（均已回退/仅系统调参），对最终构建结果无影响；zram 已 `swapoff` 并 `modprobe -r`；
- 未使用 `-j` 类并发参数（Lake 5 不支持）。

---

## 3. 公理审计（已核实，核心证据）

### 3.1 检查文件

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

命令与退出码：

```bash
cd /mnt/mldata/math/erh/erh-totally-real
lake env lean /tmp/axcheck.lean      # EXIT=0, real 0m4.791s
```

原始输出（保存于 `/mnt/mldata/math/erh/logs/axcheck-1796049209.out`）：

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

### 3.2 判定

| 检查项 | 合格线 | 实际 | 判定 |
|---|---|---|---|
| 7 条主定理公理集合 | `{propext, Classical.choice, Quot.sound, averagedColmez, dasguptaKakde, dkswDyadicUnits}` | 恰为该 6 条（全限定名 `External.*`） | ✅ 通过 |
| `sorryAx` | 不得出现 | 0 次 | ✅ 通过 |
| 其他公理（`native_decide` 引入的 `Lean.ofReduceBool` 等） | 不得出现 | 无 | ✅ 通过 |
| 依赖库两条对照定理 | 仅 3 条标准公理 | `[propext, Classical.choice, Quot.sound]` | ✅ 通过 |

上述 3 条外部公理即 `external.lean` 中按论文逐条转录的 Yuan–Zhang 2018 Theorem 1.1、Dasgupta–Kakde 2023 Theorem 1.3（式 (6)）、DKSW 2023 arXiv:2310.16399v1 Theorem 1.1（式 (3)）；`#print axioms` 的输出证明 7 条定理的闭包中没有第四方假设。

---

## 4. 静态扫描（已核实）

方法：Python 脚本（`/tmp/scan_lean.py`）逐文件剥离嵌套块注释 `/- -/`、行注释 `--`、字符串/字符字面量后，用正则统计 token；对 `constant` 命中行人工核对上下文（均为结构体字段名或局部引理名，不是声明关键字）。

### 4.1 主仓库（2613 文件）

| 模式 | 命中数 | 说明 |
|---|---|---|
| `sorry` | **0** | — |
| `admit` | **0** | — |
| `native_decide` | **0** | — |
| `^axiom` | **3** | 全部在 `external.lean`：`averagedColmez`(L40)、`dkswDyadicUnits`(L60)、`dasguptaKakde`(L84) |
| `^constant` | 3（非声明） | `lean/New/Derivatives/Vacuum/IsogenyThetaSection.lean:297` 为局部引理名 `constant`；另两处为结构体字段 `constant : ∀ ...` |
| `^opaque` | **0** | — |
| `unsafe` / `implemented_by` / `extern` / `partial` / `declare_axiom` | **0** | — |

### 4.2 依赖仓库 DedekindZetaZeroFree（5528 文件，含 vendor）

| 模式 | 命中数 | 说明 |
|---|---|---|
| `sorry` | 2 | 仅在 `Challenge/DedekindZetaChallenge.lean:32,41`（挑战题 `by sorry`），**不在** `LiteratureInputs` 闭包内（未编译） |
| `^axiom` | **0** | — |
| `^opaque` | 7 | 全部在 `vendor/class-field-theory/.../LocalGlobalArtinCompatibility/{FinitePadicAuxiliaryField,Factorization}.lean`；均为**带定义**的 `opaque`（`:= by ...`），不是 axiom |
| `^constant` | 3（非声明） | `RightDifferentialHolomorphy.lean` 中数学记号 `constant * ∑ ...`（局部变量名） |
| `unsafe` / `native_decide` / `implemented_by` / `extern` / `partial` | 0 | — |

### 4.3 mathlib 对照扫描（Mathlib/ 8712 文件）

`axiom = 0`、`opaque = 0`；`sorry = 12` 但全部是 tactic 元编程代码中的 quoted `sorry` 语法或 `#check ... (sorry : ...)` 示例（如 `Tactic/TFAE.lean`、`Tactic/ITauto.lean`、`MeasureTheory/Function/ConditionalLExpectation.lean` 的 `#check`），不是证明漏洞；`unsafe = 165`（多为 `aesop unsafe` 属性与 `unsafe instance : Repr ℝ`）。构建只用其预编译 olean，最终公理输出亦未出现任何 mathlib 公理。

### 4.4 补充：`opaque` 语义核验（实测）

在本工程环境实测 `opaque testOpaqueNoBody : Nat` 合法（取 `default`）且 `#print axioms` 不算作公理；`opaque testFalse : False` 报 `failed to synthesize Inhabited/Nonempty`。因此 `opaque` 不是隐藏公理的后门；最终以第 3 节 `#print axioms` 为准。

---

## 5. 统计与论文自述对照

### 5.1 本机实测

| 项 | 数值 |
|---|---|
| 主仓库 `.lean` 文件数 / 行数 | **2613 / 1,332,471** |
| 主仓库中 `main` 的 import 闭包 | 2612 个模块（2613 个文件中唯一未被 reach 的是 `New.LiteratureInputs.Endpoints`） |
| dedekind_zeta `.lean` 文件数 / 行数 | 5528 / 1,289,793（库本体 3867 文件；vendor 1658 文件 / 532,254 行） |
| 实际编译的非 mathlib 模块 | **8120**：root 2612 + DedekindZetaZeroFree 3850 + vendor 1658 |
| 复用的 mathlib olean | 8731 |
| Lake 构建 job 总数 | **34492** |
| 构建日志 | `/mnt/mldata/math/erh/logs/build-rerun-1796033390.log`（7.5 MB） |
| 重跑耗时 / 总耗时 | **4 h 21 m** / 5 h 41 m（含首轮失败） |
| 峰值观测 | 单 lean 进程 RSS 54.7 GB；系统可用内存低至 0–2 GB；swap 高水位 ≈59.5 GB |
| `.lake` 体积 | 67 GB（含 IR/C 中间产物）；磁盘余量 105 GB |
| 错误数 | 重跑 0 条 error；首轮 1 条（重复构建竞争，已由重跑修复） |

### 5.2 与论文 Appendix A 自述对照

| 论文自述 | 本机核对 | 结论 |
|---|---|---|
| commit c578e9b | HEAD = `c578e9b1b80b7d649bde82eb8f0ff02d176ae301` | 一致 |
| 2,613 Lean files, ~1.33 million lines | 2613 文件 / 1,332,471 行 | 一致 |
| 仅 Mathlib + [14]（DedekindZetaZeroFree）两个依赖、标准构建工具 | manifest 另有 TauCeti（dedekind 的传递依赖），但 0 处 import；`lake build` 成功 | 基本一致（TauCeti 未使用，仅占位） |
| 唯一声明 axiom 的文件是 `external.lean` | 静态扫描仅 `external.lean` 3 条 | 一致 |
| 7 条定理各依赖 6 条公理（3 标准 + 3 外部） | `#print axioms` 恰为 6 条 | **一致** |
| no sorry, no other axiom | 主仓库 0 sorry；依赖库仅 Challenge 有 sorry（不在闭包）；无其他公理 | **一致** |

---

## 6. 陈述对齐（源码阅读 + `#check` 实机输出；语义比对标注推断）

`lake env lean /tmp/checks.lean` 实机输出（保存于 `/mnt/mldata/math/erh/logs/checks-statements.out`）：

```lean
LiteratureERH.totallyReal_normTwist :
  ∀ (k) [Field k] [NumberField k] [NumberField.IsTotallyReal k]
    (q : ℕ) [NeZero q] (χ : DirichletCharacter ℂ q) {ρ : ℂ},
    1/2 < ρ.re → New.entireRayHeckeL k (New.normRayClassChar k χ) ρ ≠ 0

LiteratureERH.totallyReal_poleRemovedZeta :
  ∀ (k) [Field k] [NumberField k] [NumberField.IsTotallyReal k] {ρ : ℂ},
    1/2 < ρ.re → New.entireRayHeckeL k (New.normRayClassChar k 1) ρ ≠ 0

LiteratureERH.totallyReal_uniformSign :
  ∀ (k) [Field k] [NumberField k] [NumberField.IsTotallyReal k]
    {m : Ideal (RingOfIntegers k)}, m ≠ ⊥ →
    ∀ (χ : DedekindZetaZeroFree.RayClassCharacter k m), ERH.IsUniformSign χ →
    ∀ {ρ : ℂ}, 1/2 < ρ.re → New.entireRayHeckeL k χ ρ ≠ 0

LiteratureERH.cm_normTwist :
  ∀ (K) [Field K] [NumberField K] [NumberField.IsCMField K]
    (q : ℕ) [NeZero q] (χ : DirichletCharacter ℂ q) {ρ : ℂ},
    1/2 < ρ.re → New.entireRayHeckeL K (New.normRayClassChar K χ) ρ ≠ 0

LiteratureERH.cm_poleRemovedZeta :
  ∀ (K) [Field K] [NumberField K] [NumberField.IsCMField K] {ρ : ℂ},
    1/2 < ρ.re → New.entireRayHeckeL K (New.normRayClassChar K 1) ρ ≠ 0

LiteratureERH.centralConj_normTwist :
  ∀ (K) [Field K] [NumberField K],
    (∀ x : K, ∃ y, ∀ φ : K →+* ℂ, φ y = star (φ x)) →
    ∀ (q : ℕ) [NeZero q] (χ : DirichletCharacter ℂ q) {ρ : ℂ},
    1/2 < ρ.re → New.entireRayHeckeL K (New.normRayClassChar K χ) ρ ≠ 0

LiteratureERH.centralConj_poleRemovedZeta :
  ∀ (K) [Field K] [NumberField K],
    (∀ x : K, ∃ y, ∀ φ : K →+* ℂ, φ y = star (φ x)) →
    ∀ {ρ : ℂ}, 1/2 < ρ.re → New.entireRayHeckeL K (New.normRayClassChar K 1) ρ ≠ 0
```

关键定义（源码）：

- `normRayClassChar k χ`：`I ↦ χ I.absNorm`（即 `χ ∘ Nm_{k/ℚ}`），定义在 `lean/Lib/Analytic/HeckeHalfPlane.lean:225`。
- `entireRayHeckeL`：Hecke L 的**整函数完成**；`IsEntireRayHeckeL` 要求 `L` 在 `Re s > 1` 等于 `(if χ.IsPrincipal then s-1 else 1) * Σ' I, χ I * (I.absNorm)^(-s)`（同文件 L300、L314）。因此 principal 字符时它就是 `(s-1)ζ_k(s)` 的整函数版本——与论文 Corollary 1.2、Appendix A 表格一致；`entireRayHeckeL` 用 `if h : ∃ L, IsEntireRayHeckeL k χ L then h.choose else 0` 定义，故定理 `≠ 0` 同时断言整延拓存在且非零，不是空真。
- `ERH.IsUniformSign χ := IsEvenRayChar χ ∨ IsOddRayChar χ`（`lean/New/Reduction/UniformSign.lean:87`），与论文 Theorem 1.3 的 "totally even or totally odd" 一致。
- `NumberField.IsCMField`：mathlib `Mathlib/NumberTheory/NumberField/CMField.lean:69`，即 "totally complex quadratic extension of its maximal real subfield"，与论文 Theorem 1.4 的 CM 情形一致。
- `centralConj_*` 的假设 `∀ x, ∃ y, ∀ φ, φ y = star (φ x)`：由嵌入分离元素可推出 `x ↦ y` 是唯一的环自同构且在每个嵌入下实现复共轭（加性/乘性由「所有嵌入下相等 ⇒ 元素相等」逐点得到）——对应论文 Theorem 1.4 的 "more generally ... with an automorphism that induces complex conjugation under every embedding"（此等价性为**推断**，未在 Lean 中另证）。

论文对应关系（论文 Appendix A 表格）：`totallyReal_normTwist`→Theorem 1.1；`totallyReal_poleRemovedZeta`→Corollary 1.2；`totallyReal_uniformSign`→Theorem 1.3；`cm_normTwist`/`cm_poleRemovedZeta`/`centralConj_normTwist`/`centralConj_poleRemovedZeta`→Theorem 1.4。

---

## 7. 复现清单

```bash
# 0) 工具链
export PATH="$HOME/.elan/bin:$HOME/.local/bin:$PATH"   # Lean 4.36.0 / Lake 5.0.0

# 1) 环境（不重建 mathlib）
cd /mnt/mldata/math/erh/erh-totally-real
mkdir -p .lake/packages
cp -a /mnt/create/math/pntfull/.lake/packages/. .lake/packages/
cp -a /mnt/mldata/math/erh/DedekindZetaZeroFree .lake/packages/dedekind_zeta
git clone --filter=blob:none https://github.com/TauCetiProject/TauCeti.git .lake/packages/TauCeti
git -C .lake/packages/TauCeti checkout d91980bdc255e6e50506be147ad9bcb88eb9fcc0
git -C .lake/packages/mathlib rev-parse HEAD            # fc4f59e5...
git -C .lake/packages/dedekind_zeta rev-parse HEAD      # 15f9d0d3...

# 2) 冒烟
lake build Statements                                    # Build completed successfully (18252 jobs)

# 3) 全量构建（Exit 0；注意单模块峰值内存 >54 GB）
lake build LiteratureInputs

# 4) 公理审计
lake env lean /tmp/axcheck.lean
```

---

## 8. 失败/异常记录（供复核）

1. **重复构建竞争**（16:49–16:53）：lean-builder 与 Lead 各启动一份 `lake build LiteratureInputs`，两进程并发写同一 `.lake/build`，导致 `ValuedFieldTheory.Ramification.HilbertRamification.GaloisStabilizer` 的 olean 缺失错误；kill 重复构建后，重跑自动修复。该错误与源码无关；重跑 0 error。
2. **单模块内存临界**：`New.Derivatives.Vacuum.PhysicalSignedGraphBaseChange` 编译 8742 s、峰值 RSS 54.7 GB、系统可用内存 0–2 GB、swap 高水位 ≈59.5 GB。这是本机 62 GB 内存的资源限制，不是源码/证明错误；作者环境内存更大时该模块应显著更快。
3. **Lake 5 无 `-j`**：首条构建尝试 `lake build ... -j12` 报 `error: unknown short option '-j'`；改用 `taskset` 限核（首轮）/不限核（重跑）。
4. **TauCeti blobless checkout**：首次 checkout 约 3 分钟（fetch 50k objects + 检查 33923 个文件），成功；该包不被 import，不参与编译。

**结论**：论文声称的构建可复现性在本机成立（exit 0）；公理审计与论文自述一致；未发现 `sorry` 或额外公理。

---

## 附录 A：证据文件

| 文件 | 说明 |
|---|---|
| `/mnt/mldata/math/erh/logs/build-rerun-1796033390.log` | 成功构建日志（34492 jobs，末行 `BUILD_EXIT=0`） |
| `/mnt/mldata/math/erh/logs/build-literature.log` | 首轮失败日志（含 GaloisStabilizer error 与 `error: build failed`） |
| `/mnt/mldata/math/erh/logs/build-1796028585.log` | 被 kill 的重复构建日志 |
| `/mnt/mldata/math/erh/logs/build-1796028441.log` | `-j12` 不被支持的尝试记录 |
| `/mnt/mldata/math/erh/logs/axcheck-1796049209.out` | 7 条主定理 + 2 条依赖库定理的 `#print axioms` 原始输出 |
| `/mnt/mldata/math/erh/logs/checks-statements.out` | 7 条定理的 `#check` 输出 |
| `/mnt/mldata/math/erh/logs/copy-packages.log`、`clone-tauceti.log` | 环境搭建日志 |
| `/tmp/scan_lean.py` | 静态扫描脚本（可复跑） |
| `/tmp/axcheck.lean`、`/tmp/checks.lean` | 公理检查/陈述检查输入文件 |
