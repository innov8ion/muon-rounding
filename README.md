# Rounding failures and a norm safeguard for Muon’s Polar Express iteration

Can moving a scalar multiplication prevent a large rounding error?
Even a rule that tries both evaluation orders and keeps the smaller output
norm fails on the third input. Both norms exceed seven million after five
steps. In exact arithmetic both results have norm at most 3/2.

## Results

Each input is a symmetric matrix with rows (d,e) and (e,d). The table gives
(d,e), then the Euclidean operator norms for (cA)A and c(AA) respectively,
where A is the current row Gram matrix. The model uses fixed binary32 coefficients
and exact two-term dot sums. Each tensor operation rounds to binary32 and then
bfloat16, with ties to even at each rounding.

<!-- results-table:begin -->
| In the paper | Lean declaration | Status | Note |
|---|---|---|---|
| this formalization, reference-order example | `MuonRounding.reference_failure` | proved | For (160, 320)/512, normalization fixes the block. Step-five norms are 131 and 135/128. Both exact orders agree with norm at most 3/2. |
| this formalization, regrouped example | `MuonRounding.regrouped_failure` | proved | For (133, 334)/512, normalization fixes the block. Step-five norms are 289/256 and 7,766,016. Both exact orders agree with norm at most 3/2. |
| this formalization, common failure | `MuonRounding.shared_failure` | proved | For (138, 330)/512, normalization fixes the block. Step-five norms are 8,224,768 and 7,766,016. Both exact orders agree with norm at most 3/2. |
| this formalization, application of the classical Gram row-sum bound | `MuonRounding.guard_sound` | proved | For any rational 2×2 output, bounding both absolute Gram row sums by L bounds squared gain by L on every real vector. |
<!-- results-table:end -->

## Proofs

[Challenge.lean](Challenge.lean) states the claims. The [case proofs](MuonRounding/Lemmas/Cases.lean)
locate the squared Frobenius norm between squared rounding midpoints and check that the
rounded denominator equals one. Lean computes both exact and rounded recurrences
on rational matrices. It checks a Gram bound on each output and verifies a
nonzero vector attaining the bound for each rounded norm. All exact controls
start from the same input and use the same coefficients as their rounded runs.

The [guard proof](MuonRounding/Lemmas/Bounds.lean) expands the squared norm and
bounds the mixed term using two nonnegative squares. The test compares both
absolute row sums of the exact column Gram matrix with a squared cap.
A cap of 25/16 would limit the norm to 5/4.
This classical bound can reject a safe output and can accept zero. It does not
certify proximity to a polar factor. A practical implementation must check for
nonfinite values and avoid downward numerical errors in the test.

## Sources and scope

- Wang, Brunswic and Sengupta, [Muon can fail silently on small blocks](https://arxiv.org/abs/2612.08388v1),
  especially Section 3 and Appendix B. They identify the small-block mechanism and
  provide exact-arithmetic Lean results. This project studies different finite statements.
- Amsel, Persson, Musco and Gower, *The Polar Express*, and the
  [pinned implementation](https://github.com/NoahAmsel/PolarExpress/blob/f717e2c6b3ef6f67a5e00ab7f5371a85377e6fbe/polar_express.py).
  The schedule here consists of five fixed triples. It does not verify the fitting process.
- The reference function uses `torch.compile`. The formal model specifies unfused
  operations and restricts matrix stores to a conservative normal range and zero. Compiler fusion,
  hardware behavior, optimizer updates and training are outside these statements.

David I. Goldstick selected the scope. GPT-6.3-Astra High assisted with numerical
experiments, statement design, proofs and writing. Claude Opus 5.5 Extra High
independently audited the statements and the planned results table.
Based on [the TheoremRadar template](https://github.com/theoremradar/palomar-agent-template/commit/daa8723502c0df0dee2a4298ee47b64a0e305a11).

## Local checks

Use the pinned toolchain with the kernel replay tools installed.

```sh
lake exe cache get
lake build
python3 scripts/check-audit-pin.py --require
./scripts/check-lemma.sh Solution
./scripts/check-statements.sh
./scripts/kernels-local.sh
```

The deliberate placeholders belong to the Challenge. The corresponding
[Solution](Solution.lean) declarations supply proofs. Full sandboxed verification requires the Linux preflight.
