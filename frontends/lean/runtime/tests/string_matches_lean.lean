--===- string_matches_lean.lean - Vx Lean frontend -------------*- Lean -*-===--
--
-- Part of the Vx Project, under the Apache License v2.0 with LLVM Exceptions.
-- See LICENSE for license information.
-- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--
--===----------------------------------------------------------------------===--
-- Lean's answers for the functions on `String`. string_matches_lean.vx prints the same lines with
-- lean_core/string.vx, and the runner compares the two outputs. Each function is `@[noinline]`,
-- so Lean runs it when the program runs.
--
-- `s` has characters of 1, 2, 3 and 4 bytes: "aé€😀中文" has 6 characters and 16 bytes. A line
-- such as `get` tries every byte position from 0 to 17, so it has positions in the middle of a
-- character and past the end. A character prints as its number.
set_option linter.deprecated false

@[noinline] def get (s : String) (p : Nat) : Char := String.Pos.Raw.get s ⟨p⟩
@[noinline] def next (s : String) (p : Nat) : Nat := (String.Pos.Raw.next s ⟨p⟩).byteIdx
@[noinline] def prev (s : String) (p : Nat) : Nat := (String.Pos.Raw.prev s ⟨p⟩).byteIdx
@[noinline] def atEnd (s : String) (p : Nat) : Bool := String.Pos.Raw.atEnd s ⟨p⟩
@[noinline] def valid (s : String) (p : Nat) : Bool := String.Pos.Raw.isValid s ⟨p⟩
@[noinline] def set (s : String) (p : Nat) (c : Char) : String := String.Pos.Raw.set s ⟨p⟩ c
@[noinline] def extract (s : String) (b e : Nat) : String := String.Pos.Raw.extract s ⟨b⟩ ⟨e⟩
@[noinline] def len (s : String) : Nat := s.length
@[noinline] def size (s : String) : Nat := s.utf8ByteSize
@[noinline] def push (s : String) (c : Char) : String := s.push c
@[noinline] def append (s t : String) : String := s ++ t
@[noinline] def eq (s t : String) : Bool := s == t
@[noinline] def lt (s t : String) : Bool := decide (s < t)
@[noinline] def hashOf (s : String) : UInt64 := hash s
@[noinline] def ofUSize (n : USize) : String := n.repr
@[noinline] def toBytes (s : String) : ByteArray := s.toUTF8
@[noinline] def validate (b : ByteArray) : Bool := b.validateUTF8

def positions : List Nat := List.range 18

def main : IO Unit := do
  let s := "aé€😀中文"
  IO.println s!"{s} length {len s} bytes {size s}"
  IO.println s!"get {positions.map (fun p => (get s p).toNat)}"
  IO.println s!"next {positions.map (next s)}"
  IO.println s!"prev {(List.range 19).map (prev s)}"
  IO.println s!"atEnd {[15, 16, 17].map (atEnd s)} {atEnd s (2 ^ 70)}"
  IO.println s!"valid {positions.map (valid s)}"
  IO.println s!"set {set s 0 'b'} {set s 1 'Z'} {set s 3 '😺'} {set s 2 'Z'} {set s 16 'Z'} {s}"
  IO.println s!"extract [{extract s 1 7}] [{extract s 2 7}] [{extract s 1 8}] [{extract s 7 1}]"
  IO.println s!"extract [{extract s 0 99}] [{extract s 10 16}] [{extract s 16 17}] [{extract s 3 3}]"
  IO.println s!"push {push s '!'} {push "" '中'} {len (push s '😀')} {s}"
  IO.println s!"top {(get (push "" (Char.ofNat 0x10FFFF)) 0).toNat} {size (push "" (Char.ofNat 0x10FFFF))}"
  IO.println s!"append {append s "ab"} {append "" s} {append s ""} {len (append s s)} {s}"
  IO.println s!"eq {eq s s} {eq s "aé"} {eq "" ""} {eq "ab" "ac"}"
  IO.println s!"lt {lt "ab" "ac"} {lt "ab" "a"} {lt "a" "ab"} {lt "é" "z"} {lt "z" "é"} {lt "" ""}"
  IO.println s!"hash {hashOf ""} {hashOf "a"} {hashOf s} {hashOf "a longer text of more than 16 bytes"}"
  IO.println s!"usize {ofUSize 0} {ofUSize 1234567} {ofUSize 18446744073709551615}"
  IO.println s!"bytes {(toBytes s).data} {(toBytes "").data}"
  let bad : List (List UInt8) :=
    [[], [0x41], [0xC3, 0xA9], [0xC0, 0x80], [0xC3], [0x80], [0xED, 0x9F, 0xBF],
     [0xED, 0xA0, 0x80], [0xE0, 0x9F, 0xBF], [0xF0, 0x9F, 0x98, 0x80], [0xF4, 0x8F, 0xBF, 0xBF],
     [0xF4, 0x90, 0x80, 0x80], [0xF0, 0x8F, 0xBF, 0xBF], [0xF5, 0x80, 0x80, 0x80], [0xFF]]
  IO.println s!"validate {bad.map (fun b => validate (ByteArray.mk b.toArray))}"
