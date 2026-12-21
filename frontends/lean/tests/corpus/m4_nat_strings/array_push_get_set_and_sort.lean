--===- array_push_get_set_and_sort.lean - Vx Lean frontend ----*- Lean -*-===--
--
-- Part of the Vx Project, under the Apache License v2.0 with LLVM Exceptions.
-- See LICENSE for license information.
-- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--
--===----------------------------------------------------------------------===--
-- `Array UInt64` and `Array Nat`: `push`, `a[i]!`, `set!`, `pop`, `swapIfInBounds`, `foldl` and
-- `qsort`. A change of a shared array leaves the other array as it was. `a[i]!` and `set!` out of
-- range print Lean's message to standard error, and the program goes on. A sorted array prints as
-- one number, with one digit for each element.

@[noinline] def build (n : Nat) : Array UInt64 := Id.run do
  let mut a := #[]
  for i in [0:n] do
    a := a.push (i.toUInt64 * 3)
  return a

@[noinline] def total (a : Array UInt64) : UInt64 := a.foldl (· + ·) 0

@[noinline] def at! (a : Array UInt64) (i : Nat) : UInt64 := a[i]!

@[noinline] def setAt (a : Array UInt64) (i : Nat) (v : UInt64) : Array UInt64 := a.set! i v

@[noinline] def swapEnds (a : Array UInt64) : Array UInt64 := a.swapIfInBounds 0 (a.size - 1)

@[noinline] def digits (a : Array UInt64) : UInt64 := a.foldl (fun acc x => acc * 10 + x) 0

@[noinline] def sorted (a : Array UInt64) : Array UInt64 := a.qsort (· < ·)

@[noinline] def bigs (n : Nat) : Array Nat := Id.run do
  let mut a := #[]
  for i in [0:n] do
    a := a.push (2 ^ 70 + i)
  return a

@[noinline] def natAt! (a : Array Nat) (i : Nat) : Nat := a[i]!

def main : IO Unit := do
  let a := build 10
  IO.println a.size
  IO.println (total a)
  IO.println (at! a 3)
  IO.println (at! a 10)
  let b := setAt a 3 100
  IO.println (total b)
  IO.println (total a)
  IO.println (setAt a 99 1).size
  IO.println (digits (swapEnds #[1, 2, 3, 4]))
  IO.println (digits (swapEnds #[]))
  IO.println (digits a.pop.pop)
  IO.println (digits (sorted #[5, 3, 9, 1, 7, 3, 8]))
  IO.println (digits (sorted #[]))
  let n := bigs 3
  IO.println (natAt! n 2)
  IO.println (natAt! n 3)
