--===- InitTable.lean - Vx Lean frontend -----------------------*- Lean -*-===--
--
-- Part of the Vx Project, under the Apache License v2.0 with LLVM Exceptions.
-- See LICENSE for license information.
-- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--
--===----------------------------------------------------------------------===--
/-
The functions that Lean writes in C (`@[extern "lean_..."]`), and the `lean_core` function that
vxlc calls for each one. vxlc finds a row by the C name, so `Nat.decEq` and `Nat.beq` share the
row of `lean_nat_dec_eq`. A C name without a row stops vxlc with an error.

The fixed-width operations that become a Vx operator or a `prim.vx` call are in
`Translate/Ops.lean`, not here.
-/
import Vxlc.IR.VxAST

namespace Vxlc.Extern
open Vxlc.IR

/-- How a value goes into a `lean_core` function, or comes out of it. -/
inductive Kind where
  /-- A `Nat`. It goes in as `&Nat`. -/
  | nat
  /-- An `Int`. It goes in as `&Int`. -/
  | int
  /-- A number of this Vx type. Lean holds an `Int8` as a `UInt8`, so vxlc casts the value. -/
  | num (t : IntTy)
  | bool
  /-- A value of another type, such as an array or a string, that goes in as `&T`. Lean marks
  such a parameter `@&`. -/
  | ref
  /-- A value of another type that goes in by value, or comes out. vxlc clones the argument when
  the code may use it again. -/
  | own
  deriving BEq

/-- One row of the table. -/
structure Row where
  /-- Lean's C name, such as `lean_nat_add`. -/
  cName : String
  /-- The `lean_core` module that has the function, such as `nat`. -/
  module : String
  /-- The `lean_core` function. Most rows use the C name. -/
  vxName : String
  params : List Kind
  result : Kind

private def row (module cName : String) (params : List Kind) (result : Kind)
    (vxName : String := cName) : Row :=
  { cName, module, vxName, params, result }

def rows : List Row := [
  -- `lean_core/nat.vx`
  row "nat" "lean_nat_add" [.nat, .nat] .nat,
  row "nat" "lean_nat_sub" [.nat, .nat] .nat,
  row "nat" "lean_nat_mul" [.nat, .nat] .nat,
  row "nat" "lean_nat_div" [.nat, .nat] .nat,
  row "nat" "lean_nat_div_exact" [.nat, .nat] .nat,
  row "nat" "lean_nat_mod" [.nat, .nat] .nat,
  row "nat" "lean_nat_pred" [.nat] .nat,
  row "nat" "lean_nat_dec_eq" [.nat, .nat] .bool,
  row "nat" "lean_nat_dec_lt" [.nat, .nat] .bool,
  row "nat" "lean_nat_dec_le" [.nat, .nat] .bool,
  row "nat" "lean_nat_land" [.nat, .nat] .nat,
  row "nat" "lean_nat_lor" [.nat, .nat] .nat,
  row "nat" "lean_nat_lxor" [.nat, .nat] .nat,
  row "nat" "lean_nat_shiftl" [.nat, .nat] .nat,
  row "nat" "lean_nat_shiftr" [.nat, .nat] .nat,
  row "nat" "lean_nat_pow" [.nat, .nat] .nat,
  row "nat" "lean_nat_powmod" [.nat, .nat, .nat] .nat,
  row "nat" "lean_nat_gcd" [.nat, .nat] .nat,
  row "nat" "lean_nat_log2" [.nat] .nat,
  row "nat" "lean_uint8_to_nat" [.num .u64] .nat (vxName := "lean_uint64_to_nat"),
  row "nat" "lean_uint16_to_nat" [.num .u64] .nat (vxName := "lean_uint64_to_nat"),
  row "nat" "lean_uint32_to_nat" [.num .u64] .nat (vxName := "lean_uint64_to_nat"),
  row "nat" "lean_uint64_to_nat" [.num .u64] .nat,
  row "nat" "lean_usize_to_nat" [.num .u64] .nat,
  row "nat" "lean_uint8_of_nat" [.nat] (.num .u8),
  row "nat" "lean_uint16_of_nat" [.nat] (.num .u16),
  row "nat" "lean_uint32_of_nat" [.nat] (.num .u32),
  row "nat" "lean_uint64_of_nat" [.nat] (.num .u64),
  row "nat" "lean_usize_of_nat" [.nat] (.num .u64),
  row "nat" "lean_int8_of_nat" [.nat] (.num .i8),
  row "nat" "lean_int16_of_nat" [.nat] (.num .i16),
  row "nat" "lean_int32_of_nat" [.nat] (.num .i32),
  row "nat" "lean_int64_of_nat" [.nat] (.num .i64),
  row "nat" "lean_isize_of_nat" [.nat] (.num .i64),
  -- `lean_core/int.vx`
  row "int" "lean_nat_to_int" [.nat] .int,
  row "int" "lean_int_neg_succ_of_nat" [.nat] .int,
  row "int" "lean_nat_abs" [.int] .nat,
  row "int" "lean_int_neg" [.int] .int,
  row "int" "lean_int_add" [.int, .int] .int,
  row "int" "lean_int_sub" [.int, .int] .int,
  row "int" "lean_int_mul" [.int, .int] .int,
  row "int" "lean_int_div" [.int, .int] .int,
  row "int" "lean_int_div_exact" [.int, .int] .int,
  row "int" "lean_int_mod" [.int, .int] .int,
  row "int" "lean_int_ediv" [.int, .int] .int,
  row "int" "lean_int_emod" [.int, .int] .int,
  row "int" "lean_int_dec_eq" [.int, .int] .bool,
  row "int" "lean_int_dec_lt" [.int, .int] .bool,
  row "int" "lean_int_dec_le" [.int, .int] .bool,
  row "int" "lean_int_dec_nonneg" [.int] .bool,
  row "int" "lean_int8_to_int" [.num .i8] .int,
  row "int" "lean_int16_to_int" [.num .i16] .int,
  row "int" "lean_int32_to_int" [.num .i32] .int,
  row "int" "lean_int64_to_int_sint" [.num .i64] .int,
  row "int" "lean_isize_to_int" [.num .i64] .int (vxName := "lean_int64_to_int_sint"),
  row "int" "lean_int8_of_int" [.int] (.num .i8),
  row "int" "lean_int16_of_int" [.int] (.num .i16),
  row "int" "lean_int32_of_int" [.int] (.num .i32),
  row "int" "lean_int64_of_int" [.int] (.num .i64),
  row "int" "lean_isize_of_int" [.int] (.num .i64),
  -- `lean_core/array.vx`. A `_borrowed` C function gives a reference. Its row gives a copy, as
  -- the function without `_borrowed` does.
  row "array" "lean_mk_empty_array_with_capacity" [.nat] .own,
  row "array" "lean_mk_array" [.nat, .own] .own,
  row "array" "lean_array_get_size" [.ref] .nat,
  row "array" "lean_array_size" [.ref] (.num .u64),
  row "array" "lean_array_get_borrowed" [.own, .ref, .nat] .own (vxName := "lean_array_get"),
  row "array" "lean_array_get" [.own, .ref, .nat] .own,
  row "array" "lean_array_fget_borrowed" [.ref, .nat] .own (vxName := "lean_array_fget"),
  row "array" "lean_array_fget" [.ref, .nat] .own,
  row "array" "lean_array_uget_borrowed" [.ref, .num .u64] .own (vxName := "lean_array_uget"),
  row "array" "lean_array_uget" [.ref, .num .u64] .own,
  row "array" "lean_array_set" [.own, .nat, .own] .own,
  row "array" "lean_array_fset" [.own, .nat, .own] .own,
  row "array" "lean_array_uset" [.own, .num .u64, .own] .own,
  row "array" "lean_array_push" [.own, .own] .own,
  row "array" "lean_array_pop" [.own] .own,
  row "array" "lean_array_swap" [.own, .nat, .nat] .own,
  row "array" "lean_array_fswap" [.own, .nat, .nat] .own,
  row "array" "lean_array_mark_linear" [.own] .own,
  row "array" "lean_array_propagate_mark" [.ref, .own] .own,
  -- `lean_core/sarray.vx`
  row "sarray" "lean_sarray_size" [.ref] (.num .u64),
  row "sarray" "lean_sarray_dec_eq" [.ref, .ref] .bool,
  row "sarray" "lean_sarray_mark_linear" [.own] .own,
  row "sarray" "lean_sarray_propagate_mark" [.ref, .own] .own,
  row "sarray" "lean_mk_empty_byte_array" [.nat] .own,
  row "sarray" "lean_byte_array_mk" [.own] .own,
  row "sarray" "lean_byte_array_data" [.own] .own,
  row "sarray" "lean_byte_array_size" [.ref] .nat,
  row "sarray" "lean_byte_array_uget" [.ref, .num .u64] (.num .u8),
  row "sarray" "lean_byte_array_fget" [.ref, .nat] (.num .u8),
  row "sarray" "lean_byte_array_get" [.ref, .nat] (.num .u8),
  row "sarray" "lean_byte_array_push" [.own, .num .u8] .own,
  row "sarray" "lean_byte_array_uset" [.own, .num .u64, .num .u8] .own,
  row "sarray" "lean_byte_array_fset" [.own, .nat, .num .u8] .own,
  row "sarray" "lean_byte_array_set" [.own, .nat, .num .u8] .own,
  row "sarray" "lean_byte_array_copy_slice" [.ref, .nat, .own, .nat, .nat, .bool] .own,
  row "sarray" "lean_byte_array_hash" [.ref] (.num .u64),
  row "sarray" "lean_mk_empty_float_array" [.nat] .own,
  row "sarray" "lean_float_array_mk" [.own] .own,
  row "sarray" "lean_float_array_data" [.own] .own,
  row "sarray" "lean_float_array_size" [.ref] .nat,
  row "sarray" "lean_float_array_uget" [.ref, .num .u64] .own,
  row "sarray" "lean_float_array_fget" [.ref, .nat] .own,
  row "sarray" "lean_float_array_get" [.ref, .nat] .own,
  row "sarray" "lean_float_array_push" [.own, .own] .own,
  row "sarray" "lean_float_array_uset" [.own, .num .u64, .own] .own,
  row "sarray" "lean_float_array_fset" [.own, .nat, .own] .own,
  row "sarray" "lean_float_array_set" [.own, .nat, .own] .own,
  -- `lean_core/string.vx`. A `Char` is a `u32`, and a position is a `Nat`.
  row "string" "lean_panic_fn" [.own, .ref] .own,
  row "string" "lean_panic_fn_borrowed" [.own, .ref] .own (vxName := "lean_panic_fn"),
  row "string" "lean_string_length" [.ref] .nat,
  row "string" "lean_string_utf8_byte_size" [.ref] .nat,
  row "string" "lean_string_push" [.own, .num .u32] .own,
  row "string" "lean_string_append" [.own, .ref] .own,
  row "string" "lean_string_dec_eq" [.ref, .ref] .bool,
  row "string" "lean_string_dec_lt" [.ref, .ref] .bool,
  row "string" "lean_string_hash" [.ref] (.num .u64),
  row "string" "lean_string_of_usize" [.num .u64] .own,
  row "string" "lean_string_to_utf8" [.ref] .own,
  row "string" "lean_string_from_utf8_unchecked" [.own] .own,
  row "string" "lean_string_validate_utf8" [.ref] .bool,
  row "string" "lean_string_is_valid_pos" [.ref, .nat] .bool,
  row "string" "lean_string_utf8_at_end" [.ref, .nat] .bool,
  row "string" "lean_string_utf8_get" [.ref, .nat] (.num .u32),
  row "string" "lean_string_utf8_get_fast" [.ref, .nat] (.num .u32),
  row "string" "lean_string_utf8_next" [.ref, .nat] .nat,
  row "string" "lean_string_utf8_next_fast" [.ref, .nat] .nat,
  row "string" "lean_string_utf8_prev" [.ref, .nat] .nat,
  row "string" "lean_string_utf8_set" [.own, .nat, .num .u32] .own,
  row "string" "lean_string_utf8_extract" [.ref, .nat, .nat] .own,
  row "string" "lean_string_utf8_extract_fast" [.ref, .nat, .nat] .own,
  row "string" "lean_string_get_byte_fast" [.ref, .nat] (.num .u8),
  row "string" "lean_string_uget_byte_fast" [.ref, .num .u64] (.num .u8),
  row "string" "lean_string_memcmp" [.ref, .ref, .nat, .nat, .nat] .bool,
  row "string" "lean_string_mark_linear" [.own] .own,
  row "string" "lean_string_propagate_mark" [.ref, .own] .own]

/-- The row of the C function `cName`. -/
def find? (cName : String) : Option Row :=
  rows.find? (·.cName == cName)

/-- The Lean functions that `lean_core` replaces, as an `implemented_by` target replaces a
function. Lean writes them in Lean, with types that vxlc cannot translate yet, such as
`List Char`. A row has the name of the `lean_core` function in place of a C name. -/
def replaced : List (Lean.Name × Row) := [
  (``Nat.repr, row "string" "lean_string_of_nat" [.nat] .own),
  (``Nat.reprFast, row "string" "lean_string_of_nat" [.nat] .own),
  (``Int.repr, row "string" "lean_string_of_int" [.int] .own)]

/-- The row of the Lean function `n`, when `lean_core` replaces it. -/
def findReplaced? (n : Lean.Name) : Option Row :=
  (replaced.find? (·.1 == n)).map (·.2)

end Vxlc.Extern
