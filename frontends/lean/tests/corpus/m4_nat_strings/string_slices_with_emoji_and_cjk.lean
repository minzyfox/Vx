--===- string_slices_with_emoji_and_cjk.lean - Vx Lean frontend *- Lean -*-===--
--
-- Part of the Vx Project, under the Apache License v2.0 with LLVM Exceptions.
-- See LICENSE for license information.
-- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--
--===----------------------------------------------------------------------===--
-- Strings with characters of 1 to 4 bytes: ASCII, `é`, `€`, emoji and CJK. `length` counts
-- characters and `utf8ByteSize` counts bytes. `drop`, `take` and `startsWith` work on slices,
-- whose positions count bytes. A position in the middle of a character gives Lean's answers:
-- `get` gives 'A', and `extract` gives "" when its start is not the start of a character.

@[noinline] def len (s : String) : Nat := s.length

@[noinline] def bytes (s : String) : Nat := s.utf8ByteSize

@[noinline] def dropTwo (s : String) : String := (s.drop 2).toString

@[noinline] def takeThree (s : String) : String := (s.take 3).toString

@[noinline] def starts (s p : String) : Bool := s.startsWith p

@[noinline] def joined (s t : String) : String := s ++ " | " ++ t

@[noinline] def shout (s : String) : String := s.push '!'

@[noinline] def charAt (s : String) (p : Nat) : UInt32 := (String.Pos.Raw.get s ⟨p⟩).val

@[noinline] def nextAt (s : String) (p : Nat) : Nat := (String.Pos.Raw.next s ⟨p⟩).byteIdx

@[noinline] def cut (s : String) (b e : Nat) : String := String.Pos.Raw.extract s ⟨b⟩ ⟨e⟩

@[noinline] def same (s t : String) : Bool := s == t

@[noinline] def before (s t : String) : Bool := decide (s < t)

@[noinline] def hashOf (s : String) : UInt64 := hash s

def main : IO Unit := do
  let s := "aé€😀中文"
  let t := "🎉日本語テキスト🎉"
  IO.println s
  IO.println (len s)
  IO.println (bytes s)
  IO.println (len t)
  IO.println (bytes t)
  IO.println (dropTwo s)
  IO.println (takeThree t)
  IO.println (starts t "🎉日")
  IO.println (starts t "日")
  IO.println (joined s t)
  IO.println (shout t)
  IO.println (charAt s 6)
  IO.println (charAt s 7)
  IO.println (nextAt s 6)
  IO.println (nextAt s 7)
  IO.println (cut s 3 10)
  IO.println (cut s 4 10)
  IO.println (cut t 4 13)
  IO.println (same s "aé€😀中文")
  IO.println (same s t)
  IO.println (before s t)
  IO.println (before "日" "本")
  IO.println (hashOf t)
