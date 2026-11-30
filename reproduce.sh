#!/usr/bin/env bash
# Reproduction of the independent build + axiom audit of AxiomMath/erh-totally-real.
# Tested on 2026-11-30 with Lean v4.36.0 / Lake 5.0.0, 62 GB RAM, 32 cores.
# WARNING: the full build needs roughly 55-65 GB of RAM for one module
# (New/Derivatives/Vacuum/PhysicalSignedGraphBaseChange.lean, ~2.5 h alone).
set -euo pipefail

WORK=${WORK:-$HOME/erh-verify}
mkdir -p "$WORK"
cd "$WORK"

# 1) Sources at the audited commit
if [ ! -d erh-totally-real ]; then
  git clone https://github.com/AxiomMath/erh-totally-real
fi
git -C erh-totally-real checkout c578e9b1b80b7d649bde82eb8f0ff02d176ae301

if [ ! -d DedekindZetaZeroFree ]; then
  git clone https://github.com/AxiomMath/DedekindZetaZeroFree
fi
git -C DedekindZetaZeroFree checkout 15f9d0d31f2336fbc38f8c111e8d3b46e337bfe4

# 2) Dependencies: Mathlib at the pinned revision (fc4f59e5...), plus TauCeti.
#    If you already have a compiled Mathlib at that exact revision, copy its
#    .lake/packages directory instead of fetching/building it from scratch.
cd erh-totally-real
mkdir -p .lake/packages
if [ ! -d .lake/packages/mathlib ]; then
  lake update mathlib
  lake exe cache get          # downloads oleans for the pinned Mathlib revision
fi
if [ ! -d .lake/packages/dedekind_zeta ]; then
  cp -a ../DedekindZetaZeroFree .lake/packages/dedekind_zeta
fi
if [ ! -d .lake/packages/TauCeti ]; then
  git clone --filter=blob:none https://github.com/TauCetiProject/TauCeti.git .lake/packages/TauCeti
  git -C .lake/packages/TauCeti checkout d91980bdc255e6e50506be147ad9bcb88eb9fcc0
fi

# 3) Full build of the target that contains the seven public theorems.
#    Lake 5.0 has no -j/--jobs option; parallelism is automatic.
lake build LiteratureInputs 2>&1 | tee build.log
grep -F 'Build completed successfully' build.log

# 4) Axiom audit
cat > axcheck.lean <<'EOF'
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
EOF
lake env lean axcheck.lean | tee axcheck.out

# Expected: every LiteratureERH theorem depends on exactly
# [propext, Classical.choice, External.averagedColmez,
#  External.dasguptaKakde, External.dkswDyadicUnits, Quot.sound]
# and the two DedekindZetaZeroFree theorems only on
# [propext, Classical.choice, Quot.sound].
