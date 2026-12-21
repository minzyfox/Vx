# Tests of `Nat`, `Int`, arrays and strings

Each test is a Lean program. `../../diff_runner.py` builds it with Lean's C backend and with
`vxlc`, runs both programs, and compares what they print. `../m1_scalars/README.md` explains why
each function that a test checks is `@[noinline]`.

- The values are on each side of `2^63` and `2^64`. There a value of `lean_core` moves from
  `Small` to `Big`, or back.
- Lean computes a literal expression in `main`, such as `2 ^ 100`, while it compiles. So the Vx
  program gets it as a large literal. A test computes a value at run time in a function, such as
  `natPow`.
- The tests of arrays, `ByteArray`, strings and `panic!` are milestone M4B (#4515). Until vxlc
  reuses a value with one owner (#4512), each use of an array copies it, so the arrays are small.
