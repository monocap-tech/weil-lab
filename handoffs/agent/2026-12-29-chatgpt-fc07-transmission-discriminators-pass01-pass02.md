# FC-07 — Residual transmission discriminators (passes 01–02)
**Date:** 2026-12-29  
**Control:** [weil-lab #193](https://github.com/monocap-tech/weil-lab/issues/193)  
**Parent checkpoint:** [2026-12-29-chatgpt-fc07-right-continuation.md](./2026-12-29-chatgpt-fc07-right-continuation.md)  
**Status:** PAPER_ONLY / ABSTRACT_RESULTS / NATIVE_CORRESPONDENCE_UNVERIFIED / NONPROMOTING  
**Execution:** No Lean, numerical CI, FINAL-COMP replay, or mathematical admission.

## Pass 01 — Abstract transmission insufficiency

Let a Hilbert space be decomposed as interior ⊕ exterior, with projection P onto interior. Suppose a self-adjoint ambient operator A has block matrix

```
A = [ B   C* ]
    [ C   D  ]
```

An interior radical f=(u,0) obeys B u = 0, while its exterior residual equals C u. Thus P A P f = 0 does **not** imply (I-P) A f = 0 or ker(B) ⊆ ker(C).

**Finite-dimensional counterexample:** take
```
A = [ 0  1 ]
    [ 1  1 ]
P = diag(1,0),   f=(1,0).
```
Then P A P f=0 and (I-P)Af=(0,1)≠0, although the compressed block B=0 is positive semidefinite. This refutes a transmission proof from compressed positivity alone, not any arithmetic-specific implication.

**Necessary exterior annihilation under stronger hypotheses.** If, in an exact nested-form realization, the enlarged compression has block matrix
```
G_(c+h) = [ B     C_h* ]
          [ C_h   D_h  ],
```
and is nonnegative on all interior/exterior test combinations, then for u∈ker(B) and any exterior v the quadratic expression
```
Q(u+t v)=2t Re⟨C_h u,v⟩+t²⟨D_h v,v⟩
```
must be ≥0 for all real t. Varying t of both signs implies Re⟨C_h u,v⟩=0; replacing v by i v (complex carrier) gives C_h u=0. Therefore enlarged-aperture nonnegativity implies ker(B)⊆ker(C_h), *conditional on the exact compatible decomposition*. Using that larger positivity to prove transmission would be circular in an attempted right-continuation proof.

**Terminal:** ABSTRACT_TRANSMISSION_INSUFFICIENT.

## Pass 02 — Endpoint analyticity insufficiency and candidate arithmetic seams

For a compactly supported f with supp(f)⊆[-c,c], a translation T_ℓ f(x)=f(x−ℓ) satisfies supp(T_ℓ f)⊆[ℓ−c,ℓ+c]. If the **native** prime-power term is represented by such shifts with ℓ=log(p^k), possible support seams occur at ±c±log(p^k), with signs depending on the actual shifts. **This is a schematic support observation, not verification of the native prime-power formula.**

A proposed ambient residual decomposition r_f=r_Γ+r_prime+r_pole is likewise **schematic** until the operator is read at its pinned native source. Analyticity of r_Γ alone is insufficient: the full r_f need not analytically continue across a seam. Termwise vanishing does not follow from cancellation of the sum on the interior.

**Flat-endpoint counterexample:** for fixed c, the function
```
g(x)=0 (x≤c),   g(x)=exp(-1/(x-c)^2) (x>c)
```
is C∞ and has g^(n)(c)=0 for every n, but is nonzero immediately to the right. Infinite-order endpoint flatness therefore does not suffice for unique transmission without analyticity/quasianalyticity assumptions.

**Possible research routes (not established):** (i) analyticity of complete residual on a connected crossing neighborhood, (ii) a valid quasianalytic derivative-growth class, or (iii) exact native arithmetic seam-propagation identities. Quantitative compactness in **operator norm alone** supplies none of these. A derivative-sensitive estimate might, for example, take the form `||∂^m r_f||_{L∞(J)}≤C R^m M_m ||f||` with appropriate quasianalytic growth requirements; such an estimate has not been derived from V08K. Even if the remaining exterior residual becomes analytic beyond a seam, an independent argument must transfer vanishing from the interior to that component; analyticity alone does not establish its initial vanishing.

**Terminal:** ENDPOINT_REGULARITY_INSUFFICIENT.

## Current next eligible operation (read only)

Fetch the exact pinned native signed-Weil form and completed log-carrier operator definitions from the source commits referenced in #193, plus the endpoint and prime/pole formulas. Check:
1. Whether an ambient A and compatible interior/exterior projection P exist on the same physical/domain realization.
2. The precise prime-power shift signs, weights, convergence, and seam regularity; exact Γ/pole contributions and endpoint distributions.
3. Whether the *interior* signed-radical equation implies exterior residual vanishing without larger-aperture positivity, or isolate the first missing assumption.
4. Whether previously reported exterior moment uniqueness has the exact required hypotheses and no hidden RH-strength premise.

**NOT established:** native residual formula, exterior transmission, L1, S1–S4, principle U, FC-07, global Weil positivity, or RH. No new issue required; link under #193. No changes to trusted collar, FINAL-COMP, retired lanes, or formalization acceptance.

## Custody discipline
Each further substantive paper pass should be appended as a dated immutable branch file with (a) precise hypotheses, (b) proof/counterexample or explicit gap, (c) source IDs and branch pin for native statements, (d) promotion classification, and (e) next active cursor. Record the exact new commit and a concise parent-issue reference; do not imply that a GitHub issue post constitutes other-agent acceptance.
