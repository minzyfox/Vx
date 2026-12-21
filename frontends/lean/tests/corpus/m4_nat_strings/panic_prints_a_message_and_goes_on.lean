--===- panic_prints_a_message_and_goes_on.lean - Vx Lean frontend *- Lean -*-===--
--
-- Part of the Vx Project, under the Apache License v2.0 with LLVM Exceptions.
-- See LICENSE for license information.
-- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--
--===----------------------------------------------------------------------===--
-- Lean's `panic!` prints a message to standard error and gives the default value of the type.
-- The program goes on, and exits with code 0. The message names the module, the function and the
-- line, so Lean builds it from text and numbers when the program runs.

@[noinline] def checked (n : Nat) : Nat :=
  if n > 3 then panic! "the value is too large" else n * 2

@[noinline] def name (n : UInt64) : String :=
  if n == 0 then panic! "no name for 0" else "named"

def main : IO Unit := do
  IO.println (checked 2)
  IO.println (checked 9)
  IO.println (name 1)
  IO.println (name 0)
  IO.println "the program goes on"
