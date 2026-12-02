; RUN: llc -mtriple=mips64-unknown-elf -mcpu=mips3 -target-abi=o64 < %s | FileCheck %s
; RUN: llc -mtriple=mips64-unknown-elf -mcpu=mips3 -target-abi=n64 < %s | FileCheck %s
; RUN: llc -mtriple=mips64el -mcpu=mips4 < %s | FileCheck %s
; RUN: llc -mtriple=mips64 -mcpu=mips64 < %s | FileCheck %s

; A truncating store of an fp_to_sint result writes only the memory type's
; bytes. lowerFP_TO_SINT_STORE used to store the whole TruncIntFP register,
; which wrote 8 bytes into a 4-byte slot.

; CHECK-LABEL: double_to_i64_store_i32:
; CHECK: trunc.l.d $f[[F:[0-9]+]], $f12
; CHECK: dmfc1 $[[R:[0-9]+]], $f[[F]]
; CHECK-NOT: sdl
; CHECK-NOT: sdr
; CHECK-NOT: sdc1
; CHECK: sw $[[R]], 0($5)
define void @double_to_i64_store_i32(double %a, ptr %p) {
  %c = fptosi double %a to i64
  %t = trunc i64 %c to i32
  store i32 %t, ptr %p, align 4
  ret void
}

; CHECK-LABEL: float_to_i64_store_i32:
; CHECK: trunc.l.s $f[[F:[0-9]+]], $f12
; CHECK: dmfc1 $[[R:[0-9]+]], $f[[F]]
; CHECK-NOT: sdl
; CHECK-NOT: sdr
; CHECK-NOT: sdc1
; CHECK: sw $[[R]], 0($5)
define void @float_to_i64_store_i32(float %a, ptr %p) {
  %c = fptosi float %a to i64
  %t = trunc i64 %c to i32
  store i32 %t, ptr %p, align 4
  ret void
}

; CHECK-LABEL: double_to_i64_store_i32_next_to_i32:
; CHECK-NOT: sdl
; CHECK-NOT: sdr
; CHECK-NOT: sdc1
; CHECK-DAG: sw $6, 4($5)
; CHECK-DAG: trunc.l.d $f[[F:[0-9]+]], $f12
; CHECK-DAG: dmfc1 $[[R:[0-9]+]], $f[[F]]
; CHECK-DAG: sw $[[R]], 0($5)
; CHECK-NOT: sdl
; CHECK-NOT: sdr
; CHECK-NOT: sdc1
define void @double_to_i64_store_i32_next_to_i32(double %a, ptr %p, i32 %b) {
  %c = fptosi double %a to i64
  %t = trunc i64 %c to i32
  store i32 %t, ptr %p, align 8
  %q = getelementptr i8, ptr %p, i64 4
  store i32 %b, ptr %q, align 4
  ret void
}

; The cases below never reached the bad rewrite. They guard the stores around it.

; CHECK-LABEL: double_to_i64_store_i32_align1:
; CHECK: trunc.l.d $f[[F:[0-9]+]], $f12
; CHECK: dmfc1 $[[R:[0-9]+]], $f[[F]]
; CHECK-NOT: sdl
; CHECK-NOT: sdr
; CHECK-DAG: swl $[[R]], {{[03]}}($5)
; CHECK-DAG: swr $[[R]], {{[03]}}($5)
define void @double_to_i64_store_i32_align1(double %a, ptr %p) {
  %c = fptosi double %a to i64
  %t = trunc i64 %c to i32
  store i32 %t, ptr %p, align 1
  ret void
}

; CHECK-LABEL: double_to_u64_store_i32:
; CHECK-NOT: sdl
; CHECK-NOT: sdr
; CHECK-NOT: sdc1
; CHECK: sw ${{[0-9]+}}, 0($5)
; CHECK-NOT: sdl
; CHECK-NOT: sdr
; CHECK-NOT: sdc1
define void @double_to_u64_store_i32(double %a, ptr %p) {
  %c = fptoui double %a to i64
  %t = trunc i64 %c to i32
  store i32 %t, ptr %p, align 4
  ret void
}

; CHECK-LABEL: double_to_i64_store_i16:
; CHECK: trunc.l.d $f[[F:[0-9]+]], $f12
; CHECK: dmfc1 $[[R:[0-9]+]], $f[[F]]
; CHECK: sh $[[R]], 0($5)
define void @double_to_i64_store_i16(double %a, ptr %p) {
  %c = fptosi double %a to i64
  %t = trunc i64 %c to i16
  store i16 %t, ptr %p, align 2
  ret void
}

; CHECK-LABEL: double_to_i64_store_i64:
; CHECK: trunc.l.d $f[[F:[0-9]+]], $f12
; CHECK: sdc1 $f[[F]], 0($5)
define void @double_to_i64_store_i64(double %a, ptr %p) {
  %c = fptosi double %a to i64
  store i64 %c, ptr %p, align 8
  ret void
}

; CHECK-LABEL: double_to_i32_store_i32:
; CHECK: trunc.w.d $f[[F:[0-9]+]], $f12
; CHECK: swc1 $f[[F]], 0($5)
define void @double_to_i32_store_i32(double %a, ptr %p) {
  %c = fptosi double %a to i32
  store i32 %c, ptr %p, align 4
  ret void
}
