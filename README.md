# Rounding failures and a norm safeguard for Muon’s Polar Express iteration

Private Stage 2 draft. The independent statement audit and the four Solution proofs are pending.
See [Challenge.lean](Challenge.lean) for the proposed statements. Each input has diagonal d and
off-diagonal e. Here are the claimed Euclidean operator norms after five steps.

| (d,e) in units of 1/512 | (cA)A | c(AA) |
|---|---:|---:|
| (160,320) | 131 | 135/128 |
| (133,334) | 289/256 | 7,766,016 |
| (138,330) | 8,224,768 | 7,766,016 |

The third example tests the idea of choosing whichever evaluation order works better.
Both orders fail on the same block. The exact control uses the same dyadic coefficients
and input, with a target norm bound of 3/2. The normalization statement is restricted
to blocks for which the rounded denominator equals one.

The proposed output check compares both absolute row sums of the exact column Gram
matrix with a squared cap. A cap of 25/16 would limit the norm to 5/4.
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
- The project models exact two-term dot products followed by binary32 and bfloat16
  rounding, with separate stores at tensor-operation boundaries. Compiler fusion,
  hardware behavior, optimizer updates and training are outside these statements.

David I. Goldstick selected the scope. GPT-6.3-Astra High assisted with numerical
experiments, statement design, exploratory Lean work and writing.
Based on [the TheoremRadar template](https://github.com/theoremradar/palomar-agent-template/commit/daa8723502c0df0dee2a4298ee47b64a0e305a11).

## Local checks

Use the pinned Lean toolchain. Run `lake exe cache get`, `lake build` and
`./scripts/check-statements.sh`. Matching statement exports do not establish the proofs.
