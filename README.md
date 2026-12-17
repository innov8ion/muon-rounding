# Rounding failures and a norm safeguard for Muon’s Polar Express iteration

Can moving a scalar multiplication prevent a large rounding error?
We model five Polar Express steps with fixed binary32 coefficients and exact
two-term dot sums. Each tensor operation rounds to binary32 and then bfloat16,
with ties to even. The model checks that each value entering a matrix store is
zero or has magnitude in [2⁻¹²⁶, 2¹²⁷). On the third input below, even the
smaller of the two resulting operator norms exceeds seven million. In exact
arithmetic both orders give the same matrix with operator norm at most 3/2.

## Results

At each step A is the row Gram matrix of the current iterate. The reference
order scales A by c before multiplying by A again. The alternative computes
the square of A before applying c.

<!-- results-table:begin -->
| In the paper | Lean declaration | Status | Note |
|---|---|---|---|
| this formalization, reference-order example | `MuonRounding.reference_failure` | proved | The modeled normalization leaves the block with rows (160, 320)/512 and (320, 160)/512 unchanged. With fixed binary32 coefficients, exact two-term dot sums and rounding to binary32 then bfloat16 after each tensor operation, the operator norm after five steps is 131 for (cA)A and 135/128 for c(AA). In exact arithmetic both orders give the same matrix with operator norm at most 3/2. |
| this formalization, regrouped example | `MuonRounding.regrouped_failure` | proved | The modeled normalization leaves the block with rows (133, 334)/512 and (334, 133)/512 unchanged. With fixed binary32 coefficients, exact two-term dot sums and rounding to binary32 then bfloat16 after each tensor operation, the operator norm after five steps is 289/256 for (cA)A and 7,766,016 for c(AA). In exact arithmetic both orders give the same matrix with operator norm at most 3/2. |
| this formalization, common failure | `MuonRounding.shared_failure` | proved | The modeled normalization leaves the block with rows (138, 330)/512 and (330, 138)/512 unchanged. With fixed binary32 coefficients, exact two-term dot sums and rounding to binary32 then bfloat16 after each tensor operation, the operator norm after five steps is 8,224,768 for (cA)A and 7,766,016 for c(AA). In exact arithmetic both orders give the same matrix with operator norm at most 3/2. |
| this formalization, application of the classical Gram row-sum bound | `MuonRounding.guard_sound` | proved | For any rational 2-by-2 output Y, if each absolute row sum of the column Gram matrix Y^T Y is at most L, then the squared Euclidean norm of Yv is at most L times the squared Euclidean norm of v for every real two-vector v. |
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
independently audited the statements and reviewed the publication record.
Based on [the TheoremRadar template](https://github.com/theoremradar/palomar-agent-template/commit/daa8723502c0df0dee2a4298ee47b64a0e305a11).

## Local checks

Use the pinned toolchain with the kernel replay tools installed.

```sh
lake exe cache get
lake build
python3 scripts/check-audit-pin.py --require
./scripts/check-lemma.sh Solution \
  MuonRounding.reference_failure MuonRounding.regrouped_failure \
  MuonRounding.shared_failure MuonRounding.guard_sound
./scripts/check-statements.sh
./scripts/kernels-local.sh
```

The deliberate placeholders belong to the Challenge. The corresponding
[Solution](Solution.lean) declarations supply proofs. Full sandboxed verification requires the Linux preflight.
