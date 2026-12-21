--===- byte_array_operations.lean - Vx Lean frontend ----------*- Lean -*-===--
--
-- Part of the Vx Project, under the Apache License v2.0 with LLVM Exceptions.
-- See LICENSE for license information.
-- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--
--===----------------------------------------------------------------------===--
-- `ByteArray`: `push`, `get!`, `set!`, `extract`, `++`, `==` and `hash`, and the UTF-8 bytes of
-- a string. `get!` and `set!` out of range print nothing: `get!` gives 0, and `set!` gives the
-- array unchanged. A change of a shared array leaves the other array as it was.

@[noinline] def build (n : Nat) : ByteArray := Id.run do
  let mut b := ByteArray.empty
  for i in [0:n] do
    b := b.push (i.toUInt8 * 7)
  return b

@[noinline] def sum (b : ByteArray) : Nat := b.foldl (fun acc x => acc + x.toNat) 0

@[noinline] def at! (b : ByteArray) (i : Nat) : UInt8 := b.get! i

@[noinline] def setAt (b : ByteArray) (i : Nat) (v : UInt8) : ByteArray := b.set! i v

@[noinline] def middle (b : ByteArray) : ByteArray := b.extract 2 5

@[noinline] def both (a b : ByteArray) : ByteArray := a ++ b

@[noinline] def same (a b : ByteArray) : Bool := a == b

@[noinline] def hashOf (b : ByteArray) : UInt64 := hash b

@[noinline] def utf8 (s : String) : ByteArray := s.toUTF8

def main : IO Unit := do
  let b := build 8
  IO.println b.size
  IO.println (sum b)
  IO.println (at! b 3)
  IO.println (at! b 8)
  let c := setAt b 0 200
  IO.println (sum c)
  IO.println (sum b)
  IO.println (sum (setAt b 8 1))
  IO.println (sum (middle b))
  IO.println (middle b).size
  IO.println (both b c).size
  IO.println (sum (both b c))
  IO.println (same b b)
  IO.println (same b c)
  IO.println (same (middle b) (middle b))
  IO.println (hashOf b)
  IO.println (hashOf (middle b))
  IO.println (utf8 "é😀").size
  IO.println (sum (utf8 "é😀"))
