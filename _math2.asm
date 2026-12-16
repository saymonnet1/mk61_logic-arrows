; ===== Common area for MK-61 emulator (v2) =====
; 0x00: jump to main in bank 1
jmp main

; ---- common data chunk 1: exactly 56 bytes ----
numX db 0,0,0,0,0,0
numY db 0,0,0,0,0,0
numZ db 0,0,0,0,0,0
numT db 0,0,0,0,0,0
numX1 db 0,0,0,0,0,0
entry db 0,0,0,0,0,0
temp db 0,0,0,0,0,0
prod db 0,0,0,0,0,0,0,0
status db 0
status2 db 0
entry_count_point db 0xF0
entry_exp db 0
pc db 0
pending_base db 0
portpad db 0,0,0,0,0,0

; ---- bank-switching helpers at 0x40 ----
do_call:
  st a, call_bank_t
  st b, call_addr_t
  ld d, 0x3F
  ld a, call_sp
  ldi b, call_bank_stack
  add b, a
  st d, b
  ldi b, call_addr_stack
  add b, a
  st c, b
  inc a
  st a, call_sp
  ld a, call_bank_t
  st a, 0x3F
  ld b, call_addr_t
  jmp b
do_return:
  ld d, call_sp
  dec d
  st d, call_sp
  ldi b, call_bank_stack
  add b, d
  ld a, b
  ldi b, call_addr_stack
  add b, d
  ld c, b
  st a, 0x3F
  jmp c

; ---- common data chunk 2 ----
tmp db 0
data_addr db 0
data_value db 0
call_bank_t db 0
call_addr_t db 0
call_sp db 0
call_bank_stack db 0,0,0,0,0,0,0
call_addr_stack db 0,0,0,0,0,0,0
ptr1 db 0
ptr2 db 0

; ---- scratch aliases used by arithmetic routines ----
ar_ptrA equ entry_exp
ar_ptrB equ entry_count_point
ar_ptrR equ tmp
ar_loop equ pending_base
ar_byteA equ data_addr
ar_byteB equ data_value
ar_carry equ numY+5
ar_low equ numY+4
ar_inner equ ptr2

; ---- generic pointer helpers ----
n_ptr equ call_bank_t
n_count equ call_addr_t
n_carry equ ptr2
n_next equ ptr2
.bank 1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 1
  st a, 0x3E
  ; case 1: entry=50, temp=25
  clr a
  st a, entry
  ldi a, 1
  st a, entry+1
  ldi a, 0x50
  st a, entry+2
  clr a
  st a, entry+3
  st a, entry+4
  st a, entry+5
  clr a
  st a, temp
  ldi a, 1
  st a, temp+1
  ldi a, 0x25
  st a, temp+2
  clr a
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 13
  ldi b, align
  ldi c, ret1
  jmp do_call
ret1:
  ldi a, 2
  ldi b, print_result
  ldi c, ret2
  jmp do_call
ret2:
  ldi a, 10
  st a, 0x3C
  ; case 2: entry=50, temp=-25
  clr a
  st a, entry
  ldi a, 1
  st a, entry+1
  ldi a, 0x50
  st a, entry+2
  clr a
  st a, entry+3
  st a, entry+4
  st a, entry+5
  ldi a, 1
  st a, temp
  ldi a, 1
  st a, temp+1
  ldi a, 0x25
  st a, temp+2
  clr a
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 13
  ldi b, align
  ldi c, ret3
  jmp do_call
ret3:
  ldi a, 2
  ldi b, print_result
  ldi c, ret4
  jmp do_call
ret4:
  ldi a, 10
  st a, 0x3C
  ; case 3: entry=25, temp=-50
  clr a
  st a, entry
  ldi a, 1
  st a, entry+1
  ldi a, 0x25
  st a, entry+2
  clr a
  st a, entry+3
  st a, entry+4
  st a, entry+5
  ldi a, 1
  st a, temp
  ldi a, 1
  st a, temp+1
  ldi a, 0x50
  st a, temp+2
  clr a
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 13
  ldi b, align
  ldi c, ret5
  jmp do_call
ret5:
  ldi a, 2
  ldi b, print_result
  ldi c, ret6
  jmp do_call
ret6:
  hlt
.bank 2
print_hex:
  ld a, tmp
  mov c, a
  shr a
  shr a
  shr a
  shr a
  ldi b, 10
  cmp a, b
  jc ph_digit
  ldi b, 55
  add a, b
  jmp ph_out
ph_digit:
  ldi b, 48
  add a, b
ph_out:
  st a, 0x3C
  mov a, c
  ldi b, 0x0F
  and a, b
  ldi b, 10
  cmp a, b
  jc ph_digit2
  ldi b, 55
  add a, b
  jmp ph_out2
ph_digit2:
  ldi b, 48
  add a, b
ph_out2:
  st a, 0x3C
  jmp do_return
print_digits:
  ldi d, numX+2
  ldi b, 4
pd_loop:
  ld c, d
  mov a, c
  shr a
  shr a
  shr a
  shr a
  ldi c, 48
  add a, c
  st a, 0x3C
  ld a, d
  ldi c, 0x0F
  and a, c
  ldi c, 48
  add a, c
  st a, 0x3C
  inc d
  dec b
  jnz pd_loop
  ldi a, 10
  st a, 0x3C
  jmp do_return

print_result:
  ld a, numX
  test a
  jz pr_positive
  ldi a, "-"
  st a, 0x3C
  jmp pr_sign_done
pr_positive:
  ldi a, " "
  st a, 0x3C
pr_sign_done:
  ld a, numX+1
  st a, tmp
  ldi a, 2
  ldi b, print_hex
  ldi c, pr_ret1
  jmp do_call
pr_ret1:
  ldi a, " "
  st a, 0x3C
  ldi a, 2
  ldi b, print_digits
  ldi c, pr_ret2
  jmp do_call
pr_ret2:
  jmp do_return
; ---- pointer helpers ----
.bank 7
copy6:
  ld a, ptr1
  ld b, ptr2
  ldi c, 6
cp_loop:
  ld d, a
  st d, b
  inc a
  inc b
  dec c
  jnz cp_loop
  jmp do_return
clear6:
  ld a, ptr1
  ldi b, 6
  clr c
cl_loop:
  st c, a
  inc a
  dec b
  jnz cl_loop
  jmp do_return
compare_mant:
  ldi a, 0
  st a, numY+5
  ldi a, 4
  st a, n_count
cm_loop:
  ld a, ptr1
  ld d, a
  ld a, ptr2
  ld a, a          ; load byte from ptr2 into A
  cmp d, a
  jz cm_equal
  jc cm_less
  ldi b, 1
  st b, numY+5
  jmp do_return
cm_less:
  ldi b, 0xFF
  st b, numY+5
  jmp do_return
cm_equal:
  ld a, ptr1
  inc a
  st a, ptr1
  ld a, ptr2
  inc a
  st a, ptr2
  ld a, n_count
  dec a
  st a, n_count
  jnz cm_loop
  jmp do_return

; ---- packed BCD shifts, ptr1 points at a mantissa byte ----
swap6:
  ld a, ptr1
  ld b, ptr2
  ldi c, 6
swap_loop:
  ld d, a
  st d, tmp
  ld d, b
  st d, a
  ld d, tmp
  st d, b
  inc a
  inc b
  dec c
  jnz swap_loop
  jmp do_return
.bank 8
add_mant:
  ldi a, entry+5
  st a, ar_ptrA
  ldi a, temp+5
  st a, ar_ptrB
  ldi a, prod+3
  st a, ar_ptrR
  clr a
  st a, ar_carry
add_byte_loop:
  ld a, ar_ptrA
  ld d, a
  st d, ar_byteA
  ld a, ar_ptrB
  ld d, a
  st d, ar_byteB
  ldi a, 2
  st a, ar_inner
add_digit_loop:
  ld a, ar_byteA
  ldi b, 0x0F
  and a, b
  mov c, a
  ld a, ar_byteB
  and a, b
  add a, c
  ld b, ar_carry
  add a, b
  clr b
  st b, ar_carry
  ldi b, 10
  cmp a, b
  jc add_after_carry
  sub a, b
  ldi b, 1
  st b, ar_carry
add_after_carry:
  ld b, ar_inner
  ldi d, 2
  cmp b, d
  jnz add_high_pass
  st a, ar_low
  jmp add_pass_done
add_high_pass:
  shl a
  shl a
  shl a
  shl a
  mov c, a
  ld a, ar_low
  or a, c
  ld b, ar_ptrR
  st a, b
add_pass_done:
  ld a, ar_byteA
  shr a
  shr a
  shr a
  shr a
  st a, ar_byteA
  ld a, ar_byteB
  shr a
  shr a
  shr a
  shr a
  st a, ar_byteB
  ld a, ar_inner
  dec a
  st a, ar_inner
  jnz add_digit_loop
  ld a, ar_ptrA
  dec a
  st a, ar_ptrA
  ld a, ar_ptrB
  dec a
  st a, ar_ptrB
  ld a, ar_ptrR
  dec a
  st a, ar_ptrR
  ld a, ar_ptrA
  ldi b, entry+1
  cmp a, b
  jnz add_byte_loop
  jmp do_return
.bank 9
shift_right:
  ld b, ptr1
  ldi c, 4
  clr d
sr_loop:
  ld a, b
  st a, tmp
  mov a, d
  shl a
  shl a
  shl a
  shl a
  st a, ptr2
  ld d, ptr2
  ld a, tmp
  shr a
  shr a
  shr a
  shr a
  or a, d
  st a, b
  ld a, tmp
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
  mov d, a
  inc b
  dec c
  jnz sr_loop
  jmp do_return

; ---- normalize temp ----
.bank 10
normalize_temp:
  ld a, temp+2
  ld b, temp+3
  or a, b
  ld b, temp+4
  or a, b
  ld b, temp+5
  or a, b
  jnz nz
  jmp n_zero
nz:
  ld a, temp+2
  ldi b, 0xF0
  and a, b
  jnz n_done
  ; inline shift-left of temp mantissa by one digit
  ldi b, temp+5
  ldi c, 4
  clr d
n_shift:
  ld a, b
  st a, tmp
  shl a
  shl a
  shl a
  shl a
  st a, b
  ld a, tmp
  shr a
  shr a
  shr a
  shr a
  st a, ptr2
  ld a, b
  or a, d
  st a, b
  ld d, ptr2
  dec b
  dec c
  jnz n_shift
  ld a, temp+1
  dec a
  st a, temp+1
  jmp nz
n_done:
  ld a, temp+1
  test a
  js n_neg
  ldi b, 100
  cmp a, b
  jc n_ok
  jmp n_over
n_neg:
  ldi b, 0x9D
  cmp a, b
  jc n_zero
n_ok:
  jmp do_return
n_over:
  ld a, status
  ldi b, 4
  or a, b
  st a, status
  jmp do_return
n_zero:
  clr a
  st a, temp
  st a, temp+1
  st a, temp+2
  st a, temp+3
  st a, temp+4
  st a, temp+5
  jmp do_return
.bank 11
sub_mant:
  ldi a, entry+5
  st a, ar_ptrA
  ldi a, temp+5
  st a, ar_ptrB
  ldi a, prod+3
  st a, ar_ptrR
  clr a
  st a, ar_carry
sub_byte_loop:
  ld a, ar_ptrA
  ld d, a
  st d, ar_byteA
  ld a, ar_ptrB
  ld d, a
  st d, ar_byteB
  ldi a, 2
  st a, ar_inner
sub_digit_loop:
  ; A = digitA + 10
  ld a, ar_byteA
  ldi b, 0x0F
  and a, b
  ldi d, 10
  add a, d
  ; C = digitB
  ld c, ar_byteB
  and c, b
  sub a, c
  ; subtract borrow
  ld d, ar_carry
  sub a, d
  ; A is in 0..19
  clr b
  st b, ar_carry
  ldi d, 10
  cmp a, d
  jnc sub_no_borrow
  inc b
  st b, ar_carry
  jmp sub_after_borrow
sub_no_borrow:
  sub a, d
sub_after_borrow:
  ld b, ar_inner
  ldi d, 2
  cmp b, d
  jnz sub_high_pass
  st a, ar_low
  jmp sub_pass_done
sub_high_pass:
  shl a
  shl a
  shl a
  shl a
  mov c, a
  ld a, ar_low
  or a, c
  ld b, ar_ptrR
  st a, b
sub_pass_done:
  ld a, ar_byteA
  shr a
  shr a
  shr a
  shr a
  st a, ar_byteA
  ld a, ar_byteB
  shr a
  shr a
  shr a
  shr a
  st a, ar_byteB
  ld a, ar_inner
  dec a
  st a, ar_inner
  jnz sub_digit_loop
  ld a, ar_ptrA
  dec a
  st a, ar_ptrA
  ld a, ar_ptrB
  dec a
  st a, ar_ptrB
  ld a, ar_ptrR
  dec a
  st a, ar_ptrR
  ld a, ar_ptrA
  ldi b, entry+1
  cmp a, b
  jnz sub_byte_loop
  jmp do_return
.bank 13
align:
  ld a, entry+1
  ld b, temp+1
  cmp a, b
  jz as_exps_eq
  js as_temp_bigger
  ; entry exponent bigger
  ld a, entry+1
  st a, numY+1
  ld a, entry+1
  ld b, temp+1
  sub a, b
  st a, numY
  ldi a, temp+2
  st a, numY+2
  jmp as_clamp
as_temp_bigger:
  ld a, temp+1
  st a, numY+1
  ld a, temp+1
  ld b, entry+1
  sub a, b
  st a, numY
  ldi a, entry+2
  st a, numY+2
  jmp as_clamp
as_exps_eq:
  ld a, entry+1
  st a, numY+1
  clr a
  st a, numY
  jmp as_signs
as_clamp:
  ld a, numY
  ldi b, 8
  cmp a, b
  jc as_shift_loop
  ldi a, 8
  st a, numY
as_shift_loop:
  ld a, numY
  test a
  jz as_signs
  ld a, numY+2
  st a, ptr1
  ldi a, 9
  ldi b, shift_right
  ldi c, as_ret_shift
  jmp do_call
as_ret_shift:
  ld a, numY
  dec a
  st a, numY
  jmp as_shift_loop
as_signs:
  ldi a, 14
  ldi b, signop
  ldi c, as_ret_signop
  jmp do_call
as_ret_signop:
  jmp do_return
.bank 14
signop:
  ld a, entry
  ld b, temp
  cmp a, b
  jnz sop_diff_sign
  ldi a, 8
  ldi b, add_mant
  ldi c, sop_ret_add
  jmp do_call
sop_ret_add:
  jmp sop_finish
sop_diff_sign:
  ldi a, entry+2
  st a, ptr1
  ldi a, temp+2
  st a, ptr2
  ldi a, 7
  ldi b, compare_mant
  ldi c, sop_ret_cmp
  jmp do_call
sop_ret_cmp:
  ld a, numY+5
  test a
  jz sop_call_sub
  ldi b, 1
  cmp a, b
  jz sop_call_sub
  ldi a, entry
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, swap6
  ldi c, sop_ret_swap
  jmp do_call
sop_ret_swap:
sop_call_sub:
  ldi a, 11
  ldi b, sub_mant
  ldi c, sop_ret_sub
  jmp do_call
sop_ret_sub:
  clr a
  st a, numY+5
sop_finish:
  ldi a, 15
  ldi b, finish_result
  ldi c, sop_ret_finish
  jmp do_call
sop_ret_finish:
  jmp do_return
.bank 15
finish_result:
  ld a, entry
  st a, temp
  ld a, numY+1
  st a, temp+1
  ld a, prod
  st a, temp+2
  ld a, prod+1
  st a, temp+3
  ld a, prod+2
  st a, temp+4
  ld a, prod+3
  st a, temp+5
  ld a, numY+5
  test a
  jz fr_no_carry
  ldi a, temp+2
  st a, ptr1
  ldi a, 9
  ldi b, shift_right
  ldi c, fr_ret_shift
  jmp do_call
fr_ret_shift:
  ld a, temp+1
  inc a
  st a, temp+1
  ld a, temp+2
  ldi b, 0x0F
  and a, b
  ldi b, 0x10
  or a, b
  st a, temp+2
fr_no_carry:
  ldi a, 10
  ldi b, normalize_temp
  ldi c, fr_ret_norm
  jmp do_call
fr_ret_norm:
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, fr_ret_copy
  jmp do_call
fr_ret_copy:
  jmp do_return
