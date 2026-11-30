# AxiomMath/erh-totally-real 陈述审计

- 审计对象：`/mnt/mldata/math/erh/erh-totally-real`，commit `c578e9b1b80b7d649bde82eb8f0ff02d176ae301`（与论文 certificate.tex 引用的 `c578e9b` 一致）。
- 论文：hexagon:2611.01389v1，LaTeX 源 `/tmp/hex/src/{introduction,certificate,scope,reduction,literature}.tex`。
- 审计类型：**source-level statement audit**。逐行读 Lean 定义、定理签名和论文 LaTeX；**没有重跑 `lake build`，也没有跑 `#print axioms`**——构建与公理检查是 task-1（lean-builder）的职责。因此本文中"定理可编译 / 公理集恰为 6 条 / 证明无误"一类断言只能标 `[待验证]`；本文的 `[已核实]` 指"源码/论文文本按行核对无误"。
- 只读审计：未修改任何 Lean 源码；唯一写入是本文件。

---

## 0. 一句话裁决

**忠实但范围较窄。**

- 就论文 `certificate.tex` 的 **7 行定理表**（certificate.tex:27–43）而言：7 条 Lean 定理**逐条语义对应**，核心断言 `1/2 < Re s → entireRayHeckeL … s ≠ 0` 没有被弱化、没有把结论写进定义或前提、前提也都是可满足的（见 §1–§4）。若只以这 7 行为基准，裁决是 **忠实**。
- 就论文引言的**完整断言**而言：形式化只覆盖"半平面非零"，**不含**论文定理第二句/推论中的"临界带零点落在 `Re s = 1/2`"、素数理想定理误差项、abelian 域命题 `prop:abelian-norm`、primitive 特征零点句。论文 `certificate.tex:57` 自己声明这些不在证书覆盖范围。因此按整篇论文衡量是 **忠实但范围较窄**，差集见 §5。
- 两处显式限制 `[NeZero q]`（q ≥ 1）与 `hm : m ≠ ⊥`（m 非零）**不是偷偷加弱条件**：它们分别对应论文的 q ≥ 1（reduction.tex:1496）与 m 非零（introduction.tex:39），并且**对命题为真必要**——若允许 m = ⊥（或 q = 0，它强制 m = span{0} = ⊥），会出现一个满足 `RayClassCharacter`、`IsPrincipal`、`IsUniformSign` 的 delta 特征，其 `entireRayHeckeL = s - 1`，在 ρ = 1 处为零（§3.3）。删掉这两条，定理在 ρ = 1 处为假。

---

## 1. 关键定义逐条核对

### 1.1 `entireRayHeckeL`：与论文 `\mathcal L_K(s,\xi)` 的对应

**Lean 定义**（`lean/Lib/Analytic/HeckeHalfPlane.lean:302–316`；节选，省略 `@[expose] public` 等修饰）：

```lean
def IsEntireRayHeckeL (k) [Field k] [NumberField k]
    {m} (χ : DedekindZetaZeroFree.RayClassCharacter k m) (L : ℂ → ℂ) : Prop :=
  Differentiable ℂ L ∧
  ∀ s : ℂ, 1 < s.re →
    L s = (if χ.IsPrincipal then s - 1 else 1) *
      ∑' I : Ideal (𝓞 k), χ I * (I.absNorm : ℂ) ^ (-s)

noncomputable def entireRayHeckeL (k) [Field k] [NumberField k]
    {m} (χ : RayClassCharacter k m) : ℂ → ℂ :=
  if h : ∃ L : ℂ → ℂ, IsEntireRayHeckeL k χ L then h.choose else 0
```

**论文定义**（`introduction.tex:39–48`）：对非零理想 m 的 narrow ray-class character ξ，`\mathcal L_K(s,ξ)` 是唯一整函数，在 `Re s > 1` 上等于
`(s−1)·Σ_{a≠0} ξ(a) N(a)^{−s}`（principal）或 `Σ_{a≠0} ξ(a) N(a)^{−s}`（非 principal）；principal 时它等于 `(s−1)ζ_K(s)∏_{p|m}(1−Np^{−s})`，在 s=1 的值为 ζ_K 留数的非零倍数；非 principal 时与 primitive L 相差有限个在 `Re s > 0` 不为零的 Euler 因子；**"No gamma factors are included."**

| 核对点 | 结论 | 证据 |
|---|---|---|
| principal 去 s=1 极点 | 一致：`if χ.IsPrincipal then s - 1 else 1` 乘以 Dirichlet 级数 | Lean `HeckeHalfPlane.lean:309`；论文 `introduction.tex:43,48`。`[已核实]` |
| 非 principal 不去极点 | 一致：乘 1 | 同上。`[已核实]` |
| 是否 gamma 完成 | **不是**；只用有限 Euler 积/Dirichlet 级数，无 Γ 因子 | Lean 同文件 302–304 的 docstring 与 `main.lean:12–13`；论文 `introduction.tex:48`。`[已核实]` |
| 量化域是否恰为 `1/2 < Re s` | 是：`{ρ : ℂ} (hρ : 1 / 2 < ρ.re)`，没有额外 `s ≠ 1` 或上界 | `main.lean:37,45,54,63,72,80,90`。`[已核实]` |
| 唯一性 | `IsEntireRayHeckeL.unique`（318–329）用恒等定理证明任意两个见证相等；故 `entireRayHeckeL` 与论文的"唯一整函数"逐点相同 | `[已核实]`（证明本身 `[待验证]` 由 task-1） |
| s=1（principal） | 定义只约束 `Re s > 1`；s=1 的值由整性/连续性确定。`exists_entire_rayHeckeL_ne_zero_of_re_gt` 的 principal 分支显式计算 `L 1 = ζ_K 留数 × 有限 Euler 修正` 并证明非零（`HeckeHalfPlane.lean:424–481`） | `[已核实]`（证明正确性 `[待验证]`） |
| 存在性/`else 0` 回退 | 谓词只含"可微 + Re>1 上等于 Dirichlet 级数"，**不含非零性**。若不存在整延拓，定义为 0，定理结论 `0 ≠ 0` 为假——所以这不是空真，而是定理真值蕴含整延拓存在。整延拓存在性由 `exists_entire_rayHeckeL_ne_zero_of_re_gt`（356–489）从 Cureton–Thorner 31/32 输入证明 | 定义 `[已核实]`；"不存在则定理为假" `[推断]`；存在性证明 `[待验证]` |
| 是否有循环（结论写进定义） | **没有**。`IsEntireRayHeckeL` 只要求可微与 `Re>1` 的 Dirichlet 级数恒等；这正是论文 L 的定义性质。非零性是定理要证的东西，不在定义里 | `[已核实]` |

**一个方法论说明**：`entireRayHeckeL` 用 `if ∃ L, IsEntireRayHeckeL … then h.choose else 0` 定义，是"存在性谓词 + 经典选择"的写法，不是 Hecke 的构造性定义。由唯一性引理，它与论文的 `\mathcal L_K(s,ξ)` 外延相同；但"该对象存在"本身依赖 31/32 输入，属于证明边界，不属于陈述弱化。`[已核实定义；推断外延等价]`

### 1.2 `normRayClassChar`：是否真的是 `χ ∘ N_{k/ℚ}`

**Lean 定义**（`HeckeHalfPlane.lean:223–277`；节选，字段证明省略）：

```lean
def normRayClassChar (k) [Field k] [NumberField k] {q : ℕ}
    (χ : DirichletCharacter ℂ q) :
    RayClassCharacter k (Ideal.span {(q : 𝓞 k)}) where
  toFun I := if I = ⊥ then 0 else χ I.absNorm
  map_mul' ...
  map_top' ...
  eq_zero_iff' : toFun I = 0 ↔ (I = ⊥ ∨ I ⊔ span{q} ≠ ⊤)
  map_span' : α ≠ 0 → α - 1 ∈ span{q} → (∀ φ : k →+* ℝ, 0 < φ α) → toFun (span{α}) = 1
```

| 核对点 | 结论 | 证据 |
|---|---|---|
| 模数 | `Ideal.span {(q : 𝓞 k)} = q·𝓞_k`，与论文"χ∘N modulo qO_K"一致 | 定义第 227 行；论文 `introduction.tex:50`。`[已核实]` |
| 值 | `χ(|𝓞_k/I|)`，即 `χ(N_{k/ℚ}(I))`（理想范数 = 绝对范数） | 定义第 228 行；`Ideal.absNorm`。`[已核实]` |
| 零集 | 零 iff `I = ⊥` 或 `I ⊔ qO_k ≠ ⊤`，即理想与 q 不互素；与"vanishes on ideals not coprime to m"一致 | `eq_zero_iff'` 237–262 行；论文 `introduction.tex:39`。`[已核实]` |
| narrow 条件 | 对全正 α ≡ 1 (mod qO_k)，值为 `χ(N α) = χ(1) = 1`；证明用 `algebra_norm_cast_zmod_eq_one`（263–272 行） | `[已核实]` |
| q = 1 | m = ⊤；`DirichletCharacter ℂ 1` 是平凡特征，`χ(n) = 1` 对所有 n；得到"非零理想上恒 1"的窄射线类特征，`IsPrincipal = True`，L = (s−1)ζ_k | 定义 + `normRayClassChar_isPrincipal_iff`（279–287 行）；玩具脚本已验证。`[已核实]` |
| q > 1，χ 主特征 | 互素理想上 1、非互素上 0；`IsPrincipal = True`；L = `(s−1)ζ_k∏_{p|q}(1−Np^{−s})`，与论文 principal 公式一致 | 同上；玩具脚本 m=(3) 已验证。`[已核实]` |
| q > 1，χ 非平凡 | 零集恰为"与 q 不互素的理想"；`IsPrincipal` 一般应为 False。Lean 的 `normRayClassChar_isPrincipal_iff` 把它化归为 `∀ I ≠ ⊥, q.Coprime (N I) → χ(N I) = 1`；对 `chiFour` 的具体非主性由 `not_isPrincipal_of_isOddRayChar` 证明（`UniformSign.lean:2577–2578`） | 定义 `[已核实]`；一般非平凡情形 `[推断]`（需要"存在一个完全分裂、Frobenius 落在 χ≠1 类的素数"，即 Chebotarev/Dirichlet；陈述本身不需要这一步，但 `entireRayHeckeL` 的 principal 分支选择依赖它） |
| q = 0 | 被 `[NeZero q]` 排除。若 q = 0，则 m = `span{0} = ⊥`；`ZMod 0 = ℤ` 的单位只有 ±1，而 `I.absNorm > 0`，故对任意 χ 都得到 delta 特征（见 §3.3），L = s−1，在 s=1 为零。**所以 `[NeZero q]` 是命题为真的必要条件，不只是"q ≥ 1"的书写习惯** | `[推断]` + 玩具脚本（`/tmp/erh_normchar_check2.py`） |
| 是否等价于 χ∘N | 是：理想 I 的范数 N(I)；principal I = (α) 时 N(I) = |N(α)|；全正 α ≡ 1 mod q 时 N(α) ≡ 1 mod q，故值为 1；非互素时 χ = 0 | `[已核实]` |

**玩具验证**（k = ℚ；完整脚本 `/tmp/erh_normchar_check2.py`，输出摘录）：

```text
=== q=1, trivial chi: identically 1 on nonzero ideals ===
[0, 1, 1, 1, 1, 1, 1, 1]        fields OK
=== q=3, trivial chi ===
[0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1]  fields OK
=== q=3, odd chi_{-3} ===
[0, 1, -1, 0, 1, -1, 0, 1, -1, 0, 1, -1]  fields OK
  all alpha != 0 with alpha = 1 mod 3 satisfy xi((alpha)) = sign(N alpha): OK
  IsEvenRayChar counterexamples (alpha=1 mod 3, xi != 1): [-20, -17, -14, -11, -8]
```

最后一行说明：奇 Dirichlet 特征 χ₋₃ 的 `χ₋₃∘N` 是 **totally odd**（不是 totally even）；这与论文的 uniform sign 定义一致（χ∘N 的无穷符号由 χ(−1) 决定）。`[已验证-脚本；论文定义已核实]`

### 1.3 `DedekindZetaZeroFree.RayClassCharacter`：是否忠实编码 narrow ray-class character

**定义**（`DedekindZetaZeroFree/Challenge/DedekindZetaChallenge.lean:14–20`；主仓库实际 import 的 solution 副本 `DedekindZetaZeroFree/Arithmetic/RayClasses/Character.lean:12–18` 逐字相同，已 `diff` 验证）：

```lean
structure RayClassCharacter (F) [Field F] [NumberField F] (𝔪 : Ideal (𝓞 F)) where
  toFun : Ideal (𝓞 F) → ℂ
  map_mul' : ∀ I J, toFun (I * J) = toFun I * toFun J
  map_top' : toFun ⊤ = 1
  eq_zero_iff' : ∀ I, toFun I = 0 ↔ (I = ⊥ ∨ I ⊔ 𝔪 ≠ ⊤)
  map_span' : ∀ α : 𝓞 F, α ≠ 0 → α - 1 ∈ 𝔪 →
    (∀ φ : F →+* ℝ, 0 < φ (α : F)) → toFun (Ideal.span {α}) = 1
```

对照论文 `introduction.tex:39` 的 narrow ray-class character 定义：

- "multiplicative function on the nonzero ideals" ↔ `map_mul'`（对全部理想，包括 ⊥；⊥ 上取 0 是无害约定）。`[已核实]`
- "vanishes on the ideals not coprime to m" + "restricts to a character of the group of ideals coprime to m" ↔ `eq_zero_iff'`（零 iff ⊥ 或与 m 不互素）。`[已核实]`
- "ξ((α)) = 1 whenever α ≠ 0, α ≡ 1 (mod m), σ(α) > 0 for every real embedding σ" ↔ `map_span'`（`∀ φ : F →+* ℝ, 0 < φ α` 就是所有实嵌入下为正）。`[已核实]`
- "Such a character has finite order" **不是结构字段**，但依赖库对 `m ≠ ⊥` 证明了 `rayCharacterFiniteOrder`（`FiniteOrderAndNormBounds.lean:11–26`）与 `rayCharacterNorm_le_one`（同文件 28–42），所以结构的居民自动是有限阶。[已核实源码；证明 [待验证]]
- `IsPrincipal`（`Challenge:26–28` / solution `Character.lean:29–31`）：`∀ I ≠ ⊥, I ⊔ m = ⊤ → η I = 1`，与论文"takes value 1 on every ideal coprime to m"逐字对应。`[已核实]`

**非空/退化风险**：

- 结构没有"没有实例"的风险：定理把 `χ` 作为显式参数；对任意 m ≠ ⊥，平凡的 narrow ray-class character
  `I ↦ if I = ⊥ ∨ I ⊔ m ≠ ⊤ then 0 else 1`
  满足四个字段（`map_mul'` 分情况、`map_span'` 用 α − (α−1) = 1 得 `span{α} ⊔ m = ⊤`）。m = ⊤ 时这就是依赖库的 `trivialRayCharacter`（`TrivialCharacter.lean:14–25`）。`[推断：手工验证]`；m = ⊤ `[已核实]`
- `eq_zero_iff'` 强制"互素处非零"，`map_top'` 强制 `ξ(⊤)=1`，排除了零函数这种退化居民。`[已核实]`
- **`hm : m ≠ ⊥` 排除了什么**：m = ⊥（零理想）时，唯一居民是 `δ(I) = if I = ⊤ then 1 else 0`。它满足 `IsPrincipal` 和 `IsEvenRayChar`，且 `IsEntireRayHeckeL δ (fun s => s - 1)` 成立（Re s > 1 时级数只有 I = ⊤ 一项，等于 1），故 `entireRayHeckeL k δ = s - 1`，在 s = 1 为零。**若定理允许 m = ⊥，它在 ρ = 1 处为假**。论文要求 m 非零（`introduction.tex:39`），所以 `hm` 是忠实的非退化条件，不是弱化。`[推断：手工验证 + 玩具脚本]`

### 1.4 Mathlib 的 `IsTotallyReal` 与 `IsCMField`

| 定义 | Lean 内容 | 与标准数学定义 | 状态 |
|---|---|---|---|
| `NumberField.IsTotallyReal K` | `∀ v : InfinitePlace K, v.IsReal`（`Mathlib/NumberTheory/NumberField/InfinitePlace/TotallyRealComplex.lean:47–48`） | 所有无穷位都是实位；标准 | `[已核实]` |
| `NumberField.IsTotallyComplex K` | `∀ v : InfinitePlace K, v.IsComplex`（同文件 209–211） | 所有无穷位都是复位；标准 | `[已核实]` |
| `NumberField.IsCMField K` | `[IsTotallyComplex K]` + `[IsQuadraticExtension (maximalRealSubfield K) K]`（`Mathlib/NumberTheory/NumberField/CMField.lean:69–71`）；`IsQuadraticExtension` = `finrank = 2`（`Mathlib/LinearAlgebra/Dimension/StrongRankCondition.lean:664–670`）；`maximalRealSubfield` 被 Mathlib 证明为 totally real | 全虚 + 对其最大全实子域二次；标准 CM 域定义。**不更宽也不更窄** | `[已核实]` |

补充：`IsCMField` 只要求 `[Field K] [CharZero K]`，主定理另外有 `[NumberField K]`，所以是标准的"数域 CM"。`[已核实]`

### 1.5 `ERH.IsUniformSign`：是否恰为"所有实位符号一致"

**定义**（`lean/New/Reduction/UniformSign.lean:72–89`）：

```lean
def IsEvenRayChar (χ : RayClassCharacter k m) : Prop :=
  ∀ α : 𝓞 k, α ≠ 0 → α - 1 ∈ m → χ (Ideal.span {α}) = 1

def IsOddRayChar (χ : RayClassCharacter k m) : Prop :=
  ∀ α : 𝓞 k, α ≠ 0 → α - 1 ∈ m →
    χ (Ideal.span {α}) = if 0 < Algebra.norm ℤ α then 1 else -1

def IsUniformSign (χ : RayClassCharacter k m) : Prop :=
  IsEvenRayChar χ ∨ IsOddRayChar χ
```

论文（`introduction.tex:70`）：

> A narrow ray-class character ξ modulo m is *totally even* if ξ((α))=1 for every nonzero α≡1 (mod m) in O_k, and *totally odd* if ξ((α))=sgn N_{k/Q}(α) for every such α. In either case we say that ξ has *uniform sign*.

逐字对应：`α - 1 ∈ m` 就是 α ≡ 1 (mod m)；`Algebra.norm ℤ α` 就是 `N_{k/Q}(α)`；`if 0 < N α then 1 else -1` 就是 `sgn N(α)`（α ≠ 0 时范数非零）。`[已核实]`

- **mixed sign 被排除**：`IsUniformSign` 是 even ∨ odd 的析取，mixed 两个都不满足。论文 Theorem intro-uniform 只声称 uniform sign，并在 `Remark intro-mixed`（introduction.tex:84–86）明确说 mixed signature 不在方法范围内；Lean 与论文一致，没有"偷偷排除后仍宣称一般 ERH"。`[已核实]`
- **循环风险**：`IsUniformSign` 只约束 `ξ` 在主理想 `(α)`（α ≡ 1 mod m）上的符号，不含任何非零性/半平面内容。`[已核实]`
- **非空性**：even 分支总含平凡特征；odd 分支对某些 (k, m) 为空（例如 m = ⊤ 且 k 有范数 −1 的单位：取该单位 u，`span{u} = ⊤` 但 `sgn N(u) = −1`，与 `map_top'` 的 `ξ(⊤)=1` 矛盾），对另一些 (k, m) 非空（k = ℚ, m = 3ℤ, ξ = χ₋₃∘N；玩具脚本已验证）。这是论文 ideal-theoretic 定义的固有性质，不是 Lean 额外弱化。`[推断 + 玩具验证]`

---

## 2. 7 条主定理逐条对照

**先说明计数**：`main.lean` 实际有 **9 条 `theorem` 声明**：7 条 L-函数定理 + `dyadicInput`（22–27 行）+ `arithmeticInputs`（30–32 行）。论文 `certificate.tex:27` 说 "main.lean contains seven theorems"，这里的 "seven" 指的是表里的 7 条主结果，不是文件里的 theorem 声明总数。两条额外定理是关于 Brumer–Stark 输入谓词 `ERH.DKSWAtTwoInput` / `ERH.IntegralBrumerStarkInput` 的推导，不是 ERH 结论；它们也公开，但不在 7 行表里。`[已核实]`

下表中：
- **Hyp** = 定理签名里除 `k/K` 与 `ρ` 外的全部前提；Lean 签名没有隐藏的 typeclass 变量（`main.lean` 顶层没有 `variable` 块）。
- **Paper** = 对应论文陈述；行号指 `/tmp/hex/src` 下的 `.tex`。
- **差集** = Lean 覆盖相对论文的差；"更强"只在有实质内容时标注。

| # | Lean 定理（main.lean 行） | Hyp | 结论 | Paper | 差集 / 强度 | 状态 |
|---|---|---|---|---|---|---|
| 1 | `totallyReal_normTwist`（35–38） | k totally real；q ≠ 0；χ : DirichletCharacter ℂ q；`1/2 < ρ.re` | `entireRayHeckeL k (normRayClassChar k χ) ρ ≠ 0` | Theorem intro-main（introduction.tex:52–57）；technical endpoint（reduction.tex:1495–1501） | 一致；论文 technical endpoint 显式写 q ≥ 1，Lean `[NeZero q]` 对应。q = 0 必须排除（§3.3）。s=1 也覆盖（非主 L(1)≠0；主特征由去极点值处理）。无实质差集 | `[已核实]`（陈述）；证明/公理 `[待验证]` |
| 2 | `totallyReal_poleRemovedZeta`（43–47） | k totally real；`1/2 < ρ.re` | `entireRayHeckeL k (normRayClassChar k 1) ρ ≠ 0`，即 `(s−1)ζ_k(s) ≠ 0` | Corollary intro-dedekind（introduction.tex:61–66）第一句 | 覆盖 s ≠ 1 的 ζ_k 非零；在 ρ = 1 处给出去极点值 = ζ_k 留数 ≠ 0，而论文推论把 s=1 排除（ζ_k 有极点）。这是不同的对象，不是弱化。**不含**"临界带零点在 Re=1/2"与 PNT 误差项 | `[已核实]` |
| 3 | `totallyReal_uniformSign`（50–58） | k totally real；m ≠ ⊥；χ : RayClassCharacter k m；`IsUniformSign χ`；`1/2 < ρ.re` | `entireRayHeckeL k χ ρ ≠ 0` | Theorem intro-uniform（introduction.tex:72–74）第一句；Prop uniform-ray（scope.tex:26–28） | 一致（m ≠ 0 ↔ 论文"nonzero ideal"）。**差集**：不含第二句"primitive L 的临界带零点在 Re=1/2" | `[已核实]` |
| 4 | `cm_normTwist`（61–67） | K CM；q ≠ 0；χ；`1/2 < ρ.re` | `entireRayHeckeL K (normRayClassChar K χ) ρ ≠ 0` | Theorem intro-cm（introduction.tex:78–80）第一句；Prop central-ray（scope.tex:54–56） | 一致（q ≥ 1）。**差集**：不含"In particular every zero of ζ_K ... on the line" | `[已核实]` |
| 5 | `cm_poleRemovedZeta`（70–74） | K CM；`1/2 < ρ.re` | q=1 的 (s−1)ζ_K ≠ 0 | Theorem intro-cm 的 ζ_K 部分 | 同 #2 的 s=1 说明；不含零点在线 | `[已核实]` |
| 6 | `centralConj_normTwist`（77–84） | K number field；`hconj : ∀ x, ∃ y, ∀ φ : K →+* ℂ, φ y = star (φ x)`；q ≠ 0；χ；`1/2 < ρ.re` | 同上 | Theorem intro-cm "or more generally a number field with an automorphism that induces complex conjugation under every embedding" | `hconj` 与论文条件**等价**（见 §2.1）；论文的"more generally"= totally real ∪ CM，Lean 用单条定理覆盖该并集。无实质差集 | `[已核实]`（Lean 证明里 case split）；`hconj` 等价的完整论证 `[推断]` |
| 7 | `centralConj_poleRemovedZeta`（87–92） | K；hconj；`1/2 < ρ.re` | q=1 的 (s−1)ζ_K ≠ 0 | Theorem intro-cm 的 ζ_K 部分 | 同 #2 | `[已核实]` |

### 2.1 `centralConj` 条件与 CM 的关系

论文条件：存在 K 的自同构 σ，使对每个嵌入 φ : K ↪ ℂ 有 `φ∘σ = conj∘φ`。
Lean `hconj`：`∀ x : K, ∃ y : K, ∀ φ : K →+* ℂ, φ y = star (φ x)`。

- 给定 σ，取 y = σ(x)，得 hconj。`[已核实]`
- 反之，由嵌入分离点，y 唯一；`σ(x) := y` 是环自同构：`σ(x+z)=σx+σz`、`σ(xz)=σx·σz`、`σ(1)=1`（逐 embedding 验证后用分离性），且 `σ²=id`（因 `φ(σ(σx)) = conj(conj(φx)) = φx`），故 σ 是域自同构并固定 ℚ。因此 hconj 与论文条件等价。`[推断：标准论证]`
- 若 σ = id，则所有嵌入都是实嵌入，K totally real；若 σ ≠ id，则 K 是 `K^σ` 的二次扩张，`K^σ` totally real，且 K totally complex（否则实嵌入会被 σ 固定而与 σ ≠ id 矛盾），故 K 是 CM。**所以 hconj 等价于"totally real ∪ CM"**，不是 CM 的真超集。Lean 的证明正是这个 case split：`OneSidedBound.lean:1785–1811`（`by_cases hreal : ∀ x φ, star (φ x) = φ x`；否则证 `IsTotallyComplex K`，再用 `isCMField_of_forall_exists_conj`（`Lib/General/NumberTheory/CMFields.lean:38–41`））。`[已核实源码；数学等价性 [推断]]`

结论：`centralConj_normTwist` 不是比 `cm_normTwist` 更强的假设，而是论文"more generally"的精确形式；`cm_normTwist` 是它的 CM 特例。`[推断，基于上述]`

---

## 3. 边界情形

### 3.1 s = 1（principal 极点去除）

- 对 principal χ，`entireRayHeckeL` 的定义带 `(s−1)` 因子；`exists_entire_rayHeckeL_ne_zero_of_re_gt` 的 principal 分支（`HeckeHalfPlane.lean:424–481`）证明 `L 1 = ζ_K 留数 × 有限 Euler 修正 ≠ 0`。这不是把结论写进定义，而是真正计算。[已核实源码；证明正确性 [待验证]]
- 对非 principal χ，s=1 含在 `1/2 < Re s` 中；L(1) ≠ 0 是 Hecke 非零定理的一部分，由 `DedekindZetaZeroFree.heckeL_ne_zero` 覆盖（31/32 > 1）。[已核实接口；依赖库证明 [待验证]]
- 论文在 s=1 的处理：principal 时"value at s=1 is a nonzero multiple of the residue"（introduction.tex:48）；scope.tex:3 也明确"At s=1 the entire L-functions are nonzero by Hecke's nonvanishing theorem"。Lean 与之一致。`[已核实]`

### 3.2 q = 1（平凡 Dirichlet 特征，m = ⊤）

- `normRayClassChar k (1 : DirichletCharacter ℂ 1)` 在非零理想上恒为 1；`IsPrincipal = True`；L = `(s−1)ζ_k`。这正是 `totallyReal_poleRemovedZeta` / `cm_poleRemovedZeta`。`[已核实（定义 + 玩具脚本）]`
- q=1 时没有非平凡 Dirichlet 特征，所以 `totallyReal_normTwist` 在 q=1 的实例就是去极点 ζ。`[已核实]`

### 3.3 q = 0 与 m = ⊥：为什么这两个排除是必要的

**m = ⊥ 的 delta 反例（k = ℚ 即可）**：

```text
δ(I) = 1 if I = ⊤ else 0
```

- `δ` 满足 `RayClassCharacter k ⊥` 的四个字段（`map_mul'`：只有 ⊤·⊤=⊤；`map_top'`：δ(⊤)=1；`eq_zero_iff'`：m=⊥ 时 I ⊔ ⊥ = I，故零 iff I=⊥ 或 I≠⊤；`map_span'`：m=⊥ 时 α−1∈⊥ 强制 α=1，δ(span{1})=δ(⊤)=1）。`[推断：手算；玩具脚本 `triv m=(0)` 四个字段 OK]`
- `δ.IsPrincipal`：若 I ≠ ⊥ 且 I ⊔ ⊥ = ⊤，则 I = ⊤，δ(I)=1。`[推断；脚本 OK]`
- `δ` 满足 `IsEvenRayChar`：α ≠ 0 且 α−1 ∈ ⊥ ⇒ α=1，δ(span{1})=1。`[推断；脚本 OK]`
- `IsEntireRayHeckeL k δ (fun s => s - 1)`：可微；Re s > 1 时 `Σ_I δ(I)|N I|^{−s} = 1`（只有 I=⊤ 贡献，δ=1），故 RHS = `(s−1)·1`。由唯一性，`entireRayHeckeL k δ = s − 1`。`[推断；脚本确认级数 = 1]`
- 在 ρ = 1：`entireRayHeckeL k δ 1 = 0`，结论 `≠ 0` 为假。

所以**若 `totallyReal_uniformSign` 允许 m = ⊥，它在 (k, m, χ, ρ) = (ℚ, ⊥, δ, 1) 处为假**。论文的 m 是非零理想，`hm` 正是这个条件。`[推断，但证据链完整]`

**q = 0 的反例**：`DirichletCharacter ℂ 0 = MulChar ℤ ℂ` 是合法的（单位 ±1）。`ZMod 0 = ℤ`，所以对任意 χ 和任意 I ≠ ⊥，`I.absNorm ≥ 1` 是正整数；χ(n)=0 除非 n=1（正单位只有 1）。因此 `normRayClassChar k χ`（q=0）恒等于上面的 δ（m = `span{0} = ⊥`），L = s−1，在 s=1 为零。**所以 `[NeZero q]` 也是命题为真的必要条件**；论文的 q ≥ 1 正是这个排除。`[推断；玩具脚本 q=0 分支 OK]`

**结论**：`[NeZero q]` 和 `hm : m ≠ ⊥` 不是"为了省事"的额外假设，而是论文隐含的 q ≥ 1 / m ≠ 0；它们保证命题在 s=1 处不为假。`[已核实（论文文本）；推断（必要性）]`

### 3.4 其它边界

| 情形 | 行为 | 状态 |
|---|---|---|
| m = ⊤ 且 q=1 | 允许；平凡特征；L=(s−1)ζ | `[已核实]` |
| m ≠ ⊥ 但 ray class group 平凡 | 只有主特征，L=(s−1)ζ∏ ≠0；定理为真但内容退化为 ζ | `[推断]` |
| χ principal 且 q > 1 | L=(s−1)ζ∏_{p|q}(1−Np^{−s})；在 s=1 非零 | `[已核实]` |
| χ 非 principal，但 χ∘N 作为理想函数是 principal | 可能（若 χ 在 norm 像上平凡）；此时 `IsPrincipal=True`，L=(s−1)ζ∏，仍非零；定理仍真 | `[推断]` |
| 奇 χ（χ(−1)=−1）的 χ∘N | 是 totally odd（不是 even）；属于 `IsUniformSign`；玩具脚本 χ₋₃ 已验证 | `[已验证-脚本]` |
| odd 分支为空 | 某些 (k,m)（如 m=⊤ 且有范数 −1 单位）没有 totally odd 特征；even 分支总有平凡特征，故定理整体非空 | `[推断]` |
| ρ 在 Re ≥ 1 | 包含在 `1/2 < Re` 中；Re>1 由 Euler 积无零点，Re=1 由非主 L(1)≠0 / 主特征去极点值处理 | `[推断/标准]` |

### 3.5 非空性总检查

- `k = ℚ`：`NumberField ℚ`、`IsTotallyReal ℚ` 都有 Mathlib 实例。`[已核实]`
- `q = 1`：`[NeZero 1]` 有实例。`[已核实]`
- `χ = 1`：`DirichletCharacter ℂ 1` 的幺元。`[已核实]`
- `ρ = 2`：`1/2 < 2`。`[已核实]`
- `m = ⊤`：`⊤ ≠ ⊥`。`[已核实]`
- `χ = trivialRayCharacter`：`IsUniformSign` 的 even 分支。`[已核实]`
- `K = ℚ(ζ_3)`（或 ℚ(i)）：Mathlib 有 `IsCMField` 实例（`CMField.lean:563,578`）。`[已核实]`
- `hconj`：K = ℚ 取 y = x 即成立。`[已核实]`

所以 7 条定理的前提都可满足，没有"前提为空导致空真"的问题。`[已核实/推断]`

---

## 4. 循环性 / "结论写进定义"专项检查

| 可疑点 | 检查结果 | 状态 |
|---|---|---|
| `IsUniformSign` 是否蕴含非零性 | 否。它只约束 `χ(span{α})` 的值为 1 或 ±1（α ≡ 1 mod m），不涉及 `entireRayHeckeL` 或半平面 | `[已核实]` |
| `entireRayHeckeL` 的定义是否蕴含非零性 | 否。`IsEntireRayHeckeL` 只含 `Differentiable` 与 `Re>1` 的 Dirichlet 级数恒等；没有零点/非零性条件 | `[已核实]` |
| `entireRayHeckeL` 的 `else 0` 回退是否让定理空真 | 不会。若不存在整延拓，函数恒 0，结论 `0 ≠ 0` 为**假**；定理若被证明，就蕴含整延拓存在。不是空真 | `[已核实定义；推断逻辑]` |
| principal s=1 是否被定义成非零 | 否。定义只给 `Re>1` 的 `(s−1)Σ`；s=1 的值由证明计算（留数 × 有限 Euler 积） | `[已核实源码]` |
| `normRayClassChar` 是否把"χ∘N"写成"已知非零" | 否。它是显式函数 `χ(I.absNorm)`，没有非零性假设 | `[已核实]` |
| `RayClassCharacter` 是否把"有限阶/单位模"写进结构从而排除困难情形 | 结构没有显式有限阶字段；但 `m ≠ ⊥` 时依赖库证明有限阶/模 ≤1。这是结构的**推论**，不是假设；论文也说"Such a character has finite order" | `[已核实]` |
| `hAvg` / `hBS` 输入是否就是 ERH 结论 | 否。`hAvg` 是 Yuan–Zhang averaged Colmez 公式（高度平均）；`hBS` 是 Brumer–Stark 输入（`IntegralBrumerStarkInput = DKSWAtTwoInput ∧ DasguptaKakdeOddInput`，关于 Selmer/理想类群），不是 `entireRayHeckeL ≠ 0` | `[已核实定义位置；输入谓词的具体内容由 task-3 审]` |
| 7 条定理是否把 `entireRayHeckeL ≠ 0` 作为参数传入 | 否。7 条定理的签名里只有 k/K、q、χ、m、hχ、hconj、ρ、hρ，没有非零性前提 | `[已核实 main.lean:35–92]` |

**结论**：没有发现"把结论写进定义/前提"的循环。`[已核实]`

---

## 5. Lean 覆盖 vs 论文声称：差集

### 5.1 Lean 覆盖 ⊂ 论文声称（形式化未覆盖的论文内容）

| 论文内容 | 位置 | Lean 是否覆盖 | 证据 |
|---|---|---|---|
| "临界带 `0 < Re s < 1` 的零点都在 `Re s = 1/2`"（ζ_k） | Corollary intro-dedekind，introduction.tex:62 | **否**。Lean 只有半平面非零；由函数方程反射零点的步骤未形式化 | certificate.tex:57 明说 |
| 同上（uniform sign 的 primitive L） | Theorem intro-uniform 第二句，introduction.tex:73 | **否** | certificate.tex:57 |
| 同上（CM 的 ζ_K） | Theorem intro-cm 最后一句，introduction.tex:79 | **否** | certificate.tex:57 |
| 素数理想定理误差项 `O(x^{1/2} log(D_k x^{[k:Q]}))` | Corollary intro-dedekind，introduction.tex:64 | **否** | certificate.tex:57 |
| abelian 域命题 `prop:abelian-norm`（K/ℚ 有限 abel 时 χ∘N 的 L 非零） | scope.tex:9–11 | **否**（certificate 说"not among the seven theorems"） | certificate.tex:57 |
| primitive 特征诱导的 L 的零点句 | Theorem intro-uniform 第二句 | **否** | certificate.tex:57 |
| "χ∘N 是 narrow ray-class character" 的构造 | introduction.tex:50 | **是**，`normRayClassChar` | `[已核实]` |
| 有限阶 Hecke 特征的"有限阶" | introduction.tex:39 | 结构不显式含，但 `m ≠ ⊥` 时由依赖库 `rayCharacterFiniteOrder` 推出 | `[已核实源码]` |

**注意**：这些"未覆盖"不是把主定理弱化——论文的 7 条主定理本身就是半平面形式；零点在线/PNT 是论文自己说的"elementary consequences"，而 abelian 命题是另一个推论。相对 7 行表，Lean 是忠实的。`[已核实]`

### 5.2 Lean 更强 / 不同强度的地方

| 点 | 说明 | 状态 |
|---|---|---|
| `totallyReal_poleRemovedZeta` / `cm_poleRemovedZeta` 在 ρ=1 | Lean 断言去极点值非零（= ζ 留数 ≠ 0），论文 Corollary 把 s=1 排除（ζ 有极点）。这是**不同的对象**，不是实质更强；对 s≠1 二者等价 | `[已核实]` |
| `totallyReal_normTwist` 在 s=1（非主 χ） | Lean 含 s=1；论文 L 在 s=1 整且非零，二者一致 | `[已核实]` |
| `centralConj_normTwist` 覆盖 totally real | 论文的"more generally"本来就含 totally real（σ=id）；Lean 单条定理覆盖并集，不是额外加强 | `[推断]` |
| `q ≥ 1` / `m ≠ 0` | Lean 显式写出；排除退化情形，不缩小论文的数学范围（论文本来就要求） | `[已核实]` |

**没有发现 Lean 在核心半平面断言上比论文弱的情形**。`[已核实/推断]`

### 5.3 论文侧的一个语义细节（不是 Lean 的错）

论文摘要（abs.html / paper.tex abstract）用 "for every finite-order Hecke character of k with the same sign at all real places"（idele 语言），而 Theorem intro-uniform 的精确对象是 **ideal-theoretic narrow ray-class character**（introduction.tex:39,70）。Lean 严格按后者（`RayClassCharacter` + `IsUniformSign`）陈述，因此对 Theorem intro-uniform 忠实。若要把摘要的 "finite-order Hecke character" 逐字翻成 Lean 对象，需要额外核对 idele-语言与 ideal-语言在边角情形（尤其单位符号、导子）的字典；这不是本文能仅凭陈述断定的，也不影响 Lean 对论文 7 条定理表的忠实度。`[推断/待澄清]`

---

## 6. 仅凭陈述无法判断、需要读证明的遗留点

以下问题**不是**陈述审计能定论的，需要构建/证明审计或数学阅读：

1. **7 条定理是否真的编译、公理集是否恰为 `{propext, Classical.choice, Quot.sound, averagedColmez, dasguptaKakde, dkswDyadicUnits}`**——由 task-1（lean-builder）的 `lake build` + `#print axioms` 定；本文未跑。`[待验证]`
2. **`entireRayHeckeL` 的存在性/整延拓证明是否正确**——尤其 principal 分支在 s=1 的留数计算、非主分支的 Hecke 解析延拓；依赖 `DedekindZetaZeroFree.heckeL_ne_zero`（Cureton–Thorner 31/32 形式化）。`[待验证：需读证明 + 构建]`
3. **三条外部公理是否忠实于文献原定理**（Yuan–Zhang Thm 1.1；Dasgupta–Kakde Thm 1.3 eq.(6)；DKSW Thm 1.1）——`external.lean` 的 `ERHLiteratureInputs.AveragedColmez` 等是项目定义的谓词/特化，不是逐字文献语句；`certificate.tex:51–55` 自己说"fidelity ... is a matter of reading"。由 task-3（literature-check）审。`[待验证]`
4. **`RayClassCharacter` 对任意 m ≠ ⊥ 的非空性在 Lean 里是否有现成构造**——数学上平凡特征存在（本文手算 + 玩具脚本验证字段）；但 Lean 源码里我只找到 m = ⊤ 的 `trivialRayCharacter`，一般 m 需要现场构造。因为 `χ` 是显式参数，这不影响定理真值/非空性；只影响"是否存在一个可调用的实例"。`[推断/待验证]`
5. **`hconj` 与论文"automorphism inducing complex conjugation under every embedding"的完全等价**——本文给了标准论证（嵌入分离点 ⇒ σ 是自同构），Lean 的 `isCMField_of_forall_exists_conj` 覆盖了非全实情形；完整的形式化等价（包括 σ 的乘法性/加法性）没有单独 lemma，但证明中用到。[推断；源码已核实]
6. **odd 分支的非空性/论文摘要的 idele-vs-ideal 语义**（§5.3）——需要作者澄清摘要的 "finite-order Hecke character" 是否就是 Theorem intro-uniform 的 ideal-theoretic 对象。`[推断/待澄清]`
7. **半平面非零 ⇒ 临界带零点在线上**的推导——需要函数方程（ζ 与 Hecke L 的 completed 函数方程）与"Re>1 无零点"；论文把它作为 elementary consequence，Lean 未形式化。若要把 Lean 结果翻译成通常的 "ERH" 陈述，这一步需要额外形式化。`[待验证/待形式化]`
8. **`main.lean` 的 9 条 theorem vs 证书 "seven theorems" 的文档不一致**——不影响数学，但若严格按"main.lean 有 7 条定理"引用会数出 9 条；建议论文/README 注明"7 条主结果 + 2 条输入推导"。`[已核实]`

---

## 7. 复现命令与证据

- 关键定义/定理的源码位置（本次审计实际读过的行）：
  - `main.lean:19–94`（7 条 + 2 条输入定理）
  - `lean/Lib/Analytic/HeckeHalfPlane.lean:223–336, 352–499`（`normRayClassChar`、`IsEntireRayHeckeL`、`entireRayHeckeL`、唯一性、31/32 存在性、principal s=1）
  - `lean/New/Reduction/UniformSign.lean:72–89, 2849–2862, 2988–2999`（`IsEvenRayChar`/`IsOddRayChar`/`IsUniformSign`、`uniformSign_of_field`、`uniformSign`）
  - `lean/New/Reduction/EndpointInputs.lean:339–348`（`main_of_thetaModel_cubicalSections`）
  - `lean/New/Reduction/OneSidedBound.lean:571–581, 629–650, 1269–1274, 1778–1811`（`ERH.main`、`grh`、CM/centralConj 归约）
  - `lean/New/Reduction/BlockOddClasses.lean:3440–3452`（`main_of_brumerStark`）
  - `lean/New/Reduction/Zeros/PrimeError.lean:841–847`（`entireRayHeckeL_norm_rat`，k=ℚ 与 Mathlib Dirichlet L 的桥）
  - `DedekindZetaZeroFree/Challenge/DedekindZetaChallenge.lean:14–28`；`DedekindZetaZeroFree/Arithmetic/RayClasses/Character.lean:12–18, 29–31`（结构逐字相同）
  - `DedekindZetaZeroFree/Arithmetic/RayClasses/Characters/FiniteOrderAndNormBounds.lean:11–42`（有限阶/模 ≤1）
  - Mathlib `NumberTheory/NumberField/InfinitePlace/TotallyRealComplex.lean:47–48`；`NumberTheory/NumberField/CMField.lean:69–71`
  - 论文：`introduction.tex:39–48, 50–57, 61–66, 70–74, 76–80, 84–86`；`certificate.tex:25–45, 49–59`；`scope.tex:3, 9–11, 26–28, 54–56`；`reduction.tex:1495–1501`
- 玩具验证脚本：`/tmp/erh_normchar_check2.py`（k=ℚ；验证 `normRayClassChar` 在 q=1/3、主/奇特征下的字段、q=0 的 delta 退化、m=⊥ 的 delta 反例、m=(q) 的平凡特征）。运行：`python3 /tmp/erh_normchar_check2.py`。
- **未执行**：`lake build`、`#print axioms`、`sorry` 全仓扫描（这些是 task-1 的输出；本审计不重复）。

---

## 8. 结论摘要（给 lead 的 5 行以内版本）

1. 7 条主定理与 certificate.tex 的定理表逐条语义对应；核心半平面非零陈述**忠实**，未发现结论写进定义/前提或空前提。
2. `entireRayHeckeL` = 论文的去极点、无 Γ 因子的 Hecke L（唯一整延拓，`s=1` 的 principal 值由留数计算）；`normRayClassChar` = χ∘N；`IsUniformSign` = 论文的 totally even ∨ totally odd；`IsCMField`/`IsTotallyReal` 是标准定义。
3. 差集：不含"临界带零点在 Re=1/2"、PNT 误差项、abelian 命题、primitive 零点句——论文 certificate.tex:57 自己声明不覆盖；相对 7 行表是忠实的，相对整篇论文是"忠实但范围较窄"。
4. `q ≥ 1` 与 `m ≠ 0` 是论文的隐含条件，且对命题为真必要（m=⊥/q=0 的 delta 特征给出 L=s−1，在 s=1 为零）；不是偷偷弱化。
5. 待验证：`lake build`/公理集（task-1）、三条公理与文献的逐字对应（task-3）、整延拓/留数证明的正确性（需读证明）。
