; ===== Common area for MK-61 emulator (v2) =====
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

; ---- bank-switching helpers at 0x40 (25 bytes) ----
do_call:
  ld d, 0x3F
  st a, 0x3F
  ld a, call_sp
  st d, a
  inc a
  st c, a
  inc a
  st a, call_sp
  jmp b
do_return:
  ld a, call_sp
  dec a
  dec a
  st a, call_sp
  ld b, a
  inc a
  ld c, a
  st b, 0x3F
  jmp c

; ---- common data chunk 2 ----
tmp db 0
data_addr db 0
data_value db 0
ptr1 db 0
ptr2 db 0
call_sp db call_stack
call_stack db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
spare db 0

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
n_count equ numY+3

; ---- status bit masks ----
ST_MODE equ 1
ST_LIFT equ 2
ST_ERROR equ 4
ST_ENTRY_ACTIVE equ 8
ST_ENTRY_PHASE equ 16
ST_ENTRY_NEG equ 32
ST_ENTRY_EXPNEG equ 64
ST_ENTRY_RESET_MASK equ 0x89
ST_FIN_CLEAR equ 0xE5
ENTRY_COUNT_MASK equ 0x0F
ENTRY_POINT_MASK equ 0xF0
ENTRY_POINT_NONE equ 0xF0
ENTRY_EXP_MASK equ 0xC0
ENTRY_EXP_INC equ 0x40
ST2_PREFIX_MASK equ 0x0C
ST2_PREFIX_CLEAR equ 0xF3
ST2_PENDING_MASK equ 0x30
ST2_PENDING_CLEAR equ 0xCF
ST2_ANGLE_MASK equ 0x03
PREFIX_F equ 0x04
PREFIX_K equ 0x08
PENDING_REG equ 0x10
PENDING_ADDR equ 0x20
CMD_MODE_PRG equ 0xFE
CMD_MODE_RUN equ 0xFD
CMD_CANCEL equ 0xFC
CMD_INVALID equ 0xFF
; ---- multiplication scratch aliases ----
mul_ma equ numX
mul_shift equ entry_exp
mul_rep equ entry_count_point
mul_carry equ pending_base
mul_digit equ data_addr
mul_p equ data_value
mul_i equ tmp
mul_count equ ptr1
mul_k equ ptr2
; ---- division scratch aliases ----
div_dvs equ prod
div_rem equ numX
div_borrow equ entry_exp
div_count equ entry_count_point
div_tmp equ pending_base
div_tmp2 equ tmp
div_q0 equ numY+3
div_ridx equ numY+4
div_step equ numY+5
.bank 1
main:
  ldi a, 1
  st a, 0x3F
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
.bank 3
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
.bank 6
lift_stack:
  ldi a, numZ
  st a, ptr1
  ldi a, numT
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, st_lift1
  jmp do_call
st_lift1:
  ldi a, numY
  st a, ptr1
  ldi a, numZ
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, st_lift2
  jmp do_call
st_lift2:
  ldi a, numX
  st a, ptr1
  ldi a, numY
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, st_lift3
  jmp do_call
st_lift3:
  jmp do_return
drop_stack:
  ldi a, numZ
  st a, ptr1
  ldi a, numY
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, st_drop1
  jmp do_call
st_drop1:
  ldi a, numT
  st a, ptr1
  ldi a, numZ
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, st_drop2
  jmp do_call
st_drop2:
  jmp do_return
swap_stack:
  ldi a, numX
  st a, ptr1
  ldi a, numY
  st a, ptr2
  ldi a, 7
  ldi b, swap6
  ldi c, st_swap1
  jmp do_call
st_swap1:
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
.bank 12
cmd_add:
  clr a
  st a, pending_base
  jmp cmd_common
cmd_sub:
  ldi a, 1
  st a, pending_base
  jmp cmd_common
cmd_common:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cc_ret1
  jmp do_call
cc_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cc_ret2
  jmp do_call
cc_ret2:
  ldi a, numY
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cc_ret3
  jmp do_call
cc_ret3:
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cc_ret4
  jmp do_call
cc_ret4:
  ld a, pending_base
  test a
  jz cc_no_flip
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
cc_no_flip:
  ldi a, 13
  ldi b, align
  ldi c, cc_ret5
  jmp do_call
cc_ret5:
  ldi a, 6
  ldi b, drop_stack
  ldi c, cc_ret6
  jmp do_call
cc_ret6:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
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
.bank 16
entry_begin:
  ld a, status
  ldi b, ST_ENTRY_ACTIVE
  and a, b
  jnz eb_done
  ld a, status
  ldi b, ST_LIFT
  and a, b
  jz eb_no_lift
  ldi a, 6
  ldi b, lift_stack
  ldi c, eb_ret_lift
  jmp do_call
eb_ret_lift:
eb_no_lift:
  ld a, status
  ldi b, ST_ENTRY_RESET_MASK
  and a, b
  ldi b, ST_ENTRY_ACTIVE
  or a, b
  st a, status
  ldi a, 0xF0
  st a, entry_count_point
  clr a
  st a, entry_exp
  ld a, status2
  ldi b, 0x3F
  and a, b
  st a, status2
  clr a
  st a, prod
  st a, prod+1
  st a, prod+2
  st a, prod+3
  st a, prod+4
  st a, prod+5
  st a, prod+6
  st a, prod+7
eb_done:
  jmp do_return

.bank 17
entry_digit:
  ldi a, 16
  ldi b, entry_begin
  ldi c, ed_ret_begin
  jmp do_call
ed_ret_begin:
  ld a, status
  ldi b, ST_ENTRY_PHASE
  and a, b
  jnz ed_exp
  ; mantissa digit
  ld a, entry_count_point
  ldi b, ENTRY_COUNT_MASK
  and a, b
  ldi b, 8
  cmp a, b
  jnc ed_done
  ldi c, prod
  add c, a
  ld a, data_value
  st a, c
  ld a, entry_count_point
  ldi b, ENTRY_COUNT_MASK
  and a, b
  inc a
  ld c, entry_count_point
  ldi d, ENTRY_POINT_MASK
  and c, d
  or a, c
  st a, entry_count_point
  jmp ed_done
ed_exp:
  ld a, status2
  ldi b, ENTRY_EXP_MASK
  and a, b
  ldi b, 0x80
  cmp a, b
  jz ed_done
  ld a, entry_exp
  mov c, a
  shl a
  shl a
  shl a
  add a, c
  add a, c
  ld b, data_value
  add a, b
  st a, entry_exp
  ld a, status2
  ldi b, ENTRY_EXP_INC
  add a, b
  st a, status2
ed_done:
  jmp do_return

.bank 18
entry_point:
  ldi a, 16
  ldi b, entry_begin
  ldi c, ep_ret_begin
  jmp do_call
ep_ret_begin:
  ld a, status
  ldi b, ST_ENTRY_PHASE
  and a, b
  jnz ep_done
  ld a, entry_count_point
  ldi b, ENTRY_POINT_MASK
  and a, b
  ldi b, ENTRY_POINT_NONE
  cmp a, b
  jnz ep_done
  ld a, entry_count_point
  ldi b, ENTRY_COUNT_MASK
  and a, b
  mov c, a
  shl c
  shl c
  shl c
  shl c
  or a, c
  st a, entry_count_point
ep_done:
  jmp do_return
.bank 19
entry_finalize:
  ld a, status
  ldi b, ST_ENTRY_ACTIVE
  and a, b
  jz ef_ret_finish
  ; p = digits before point, or count if no point
  ld a, entry_count_point
  ldi b, ENTRY_COUNT_MASK
  and a, b
  ld c, entry_count_point
  ldi d, ENTRY_POINT_MASK
  and c, d
  ldi b, ENTRY_POINT_NONE
  cmp c, b
  jz ef_point_none
  shr c
  shr c
  shr c
  shr c
  mov a, c
  jmp ef_base
ef_point_none:
ef_base:
  dec a
  st a, data_value
  ; sign
  ld a, status
  ldi b, ST_ENTRY_NEG
  and a, b
  jz ef_sign_pos
  ldi a, 1
  jmp ef_sign_store
ef_sign_pos:
  clr a
ef_sign_store:
  st a, entry
  ; exponent = base +/- entry_exp
  ld a, data_value
  ld b, entry_exp
  ld c, status
  ldi d, ST_ENTRY_EXPNEG
  and c, d
  jz ef_exp_add
  sub a, b
  jmp ef_exp_store
ef_exp_add:
  add a, b
ef_exp_store:
  st a, entry+1
  ; pack prod digits into entry mantissa
  ld a, prod
  shl a
  shl a
  shl a
  shl a
  ld b, prod+1
  or a, b
  st a, entry+2
  ld a, prod+2
  shl a
  shl a
  shl a
  shl a
  ld b, prod+3
  or a, b
  st a, entry+3
  ld a, prod+4
  shl a
  shl a
  shl a
  shl a
  ld b, prod+5
  or a, b
  st a, entry+4
  ld a, prod+6
  shl a
  shl a
  shl a
  shl a
  ld b, prod+7
  or a, b
  st a, entry+5
  ldi a, 20
  ldi b, entry_finish
  ldi c, ef_ret_finish
  jmp do_call
ef_ret_finish:
  jmp do_return
.bank 20
entry_finish:
  ; normalize via temp
  ldi a, entry
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ef_ret_copy1
  jmp do_call
ef_ret_copy1:
  ldi a, 10
  ldi b, normalize_temp
  ldi c, ef_ret_norm
  jmp do_call
ef_ret_norm:
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ef_ret_copy2
  jmp do_call
ef_ret_copy2:
  ld a, status
  ldi b, ST_FIN_CLEAR
  and a, b
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
.bank 21
entry_chs:
  ld a, status
  ldi b, ST_ENTRY_ACTIVE
  and a, b
  jz chs_not_active
  ld a, status
  ldi b, ST_ENTRY_PHASE
  and a, b
  jnz chs_exp
  ld a, status
  ldi b, ST_ENTRY_NEG
  xor a, b
  st a, status
  jmp do_return
chs_exp:
  ld a, status
  ldi b, ST_ENTRY_EXPNEG
  xor a, b
  st a, status
  jmp do_return
chs_not_active:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz chs_done
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, chs_ret1
  jmp do_call
chs_ret1:
  ld a, numX
  ldi b, 1
  xor a, b
  st a, numX
chs_done:
  jmp do_return

entry_eex:
  ldi a, 16
  ldi b, entry_begin
  ldi c, eex_ret
  jmp do_call
eex_ret:
  ld a, status
  ldi b, ST_ENTRY_PHASE
  or a, b
  st a, status
  jmp do_return
.bank 22
entry_cx:
  ld a, status
  ldi b, 0x81
  and a, b
  st a, status
  ld a, status2
  ldi b, 0x3F
  and a, b
  st a, status2
  ldi a, 0xF0
  st a, entry_count_point
  clr a
  st a, entry_exp
  ldi a, numX
  st a, ptr1
  ldi a, 7
  ldi b, clear6
  ldi c, cx_ret1
  jmp do_call
cx_ret1:
  ldi a, numX1
  st a, ptr1
  ldi a, 7
  ldi b, clear6
  ldi c, cx_ret2
  jmp do_call
cx_ret2:
  jmp do_return
.bank 23
entry_enter:
  ld a, status
  ldi b, ST_ENTRY_ACTIVE
  and a, b
  jz ent_push
  ldi a, 19
  ldi b, entry_finalize
  ldi c, enter_ret1
  jmp do_call
enter_ret1:
ent_push:
  ldi a, 6
  ldi b, lift_stack
  ldi c, enter_ret2
  jmp do_call
enter_ret2:
  ld a, status
  ldi b, ST_LIFT
  not b
  and a, b
  st a, status
  jmp do_return
.bank 24
pending_addr:
  ld a, data_value
  ldi b, 10
  cmp a, b
  jnc pa_done
  ld a, tmp
  ldi b, 0xFF
  cmp a, b
  jz pa_first
  ld a, tmp
  shl a
  shl a
  shl a
  shl a
  ld b, data_value
  or a, b
  st a, data_addr
  ld a, status2
  ldi b, ST2_PENDING_CLEAR
  and a, b
  st a, status2
pa_done:
  jmp do_return
pa_first:
  ld a, data_value
  st a, tmp
  jmp do_return
.bank 25
pending_reg:
  ld a, data_value
  ldi b, 10
  cmp a, b
  jc pr_valid
  ldi b, 10
  cmp a, b
  jz pr_reg10
  ldi b, 17
  cmp a, b
  jz pr_reg11
  ldi b, 16
  cmp a, b
  jz pr_reg12
  ldi b, 18
  cmp a, b
  jz pr_reg13
  ldi b, 15
  cmp a, b
  jz pr_reg14
  jmp do_return
pr_reg10:
  ldi a, 10
  jmp pr_valid
pr_reg11:
  ldi a, 11
  jmp pr_valid
pr_reg12:
  ldi a, 12
  jmp pr_valid
pr_reg13:
  ldi a, 13
  jmp pr_valid
pr_reg14:
  ldi a, 14
pr_valid:
  ld b, pending_base
  or a, b
  st a, data_value
  ld a, status2
  ldi b, ST2_PENDING_CLEAR
  and a, b
  st a, status2
  ldi a, 43
  ldi b, execute_command
  ldi c, pr_ret
  jmp do_call
pr_ret:
  jmp do_return
.bank 26
map_key:
  ld a, data_addr
  ldi b, 0x41
  cmp a, b
  jc mk_no_lower
  ldi b, 0x5B
  cmp a, b
  jnc mk_no_lower
  ldi b, 0x20
  add a, b
mk_no_lower:
  ldi b, key_table
mk_loop:
  ld c, b
  ldi d, 0xFF
  cmp c, d
  jz mk_not_found
  cmp a, c
  jz mk_found
  inc b
  inc b
  jmp mk_loop
mk_found:
  inc b
  ld a, b
  st a, data_value
  jmp do_return
mk_not_found:
  ldi a, 0xFF
  st a, data_value
  jmp do_return
key_table db 0x30,0x00,0x31,0x01,0x32,0x02,0x33,0x03,0x34,0x04,0x35,0x05,0x36,0x06,0x37,0x07,0x38,0x08,0x39,0x09,0x2E,0x0A,0x2B,0x0B,0x2D,0x0C,0x2A,0x0D,0x2F,0x0E,0x0A,0x0F,0x0D,0x0F,0x65,0x10,0x6E,0x11,0x7E,0x11,0x63,0x12,0x66,0x13,0x6B,0x14,0x73,0x15,0x68,0x16,0x78,0x17,0x70,0x18,0x67,0x19,0x74,0x1A,0x79,0x1B,0x5B,0x1C,0x5D,0x1D,0x61,0x1E,0x08,0x12,0xFF
.bank 27
process_key:
  ld a, status2
  ldi b, ST2_PENDING_MASK
  and a, b
  jz pk_no_pending
  ldi b, PENDING_ADDR
  and a, b
  jnz pk_pending_addr
  ldi a, 25
  ldi b, pending_reg
  ldi c, pk_ret_pr
  jmp do_call
pk_ret_pr:
  jmp do_return
pk_pending_addr:
  ldi a, 24
  ldi b, pending_addr
  ldi c, pk_ret_pa
  jmp do_call
pk_ret_pa:
  jmp do_return
pk_no_pending:
  ld a, data_value
  ldi b, 19
  cmp a, b
  jz pk_setF
  ldi b, 20
  cmp a, b
  jz pk_setK
  ldi b, 30
  cmp a, b
  jz pk_angle
  ld a, status2
  ldi b, ST2_PREFIX_MASK
  and a, b
  jnz pk_prefix
  ldi a, 28
  ldi b, handle_normal
  ldi c, pk_ret_hn
  jmp do_call
pk_ret_hn:
  jmp do_return
pk_prefix:
  ldi a, 29
  ldi b, handle_prefix
  ldi c, pk_ret_hp
  jmp do_call
pk_ret_hp:
  jmp do_return
pk_setF:
  ld a, status2
  ldi b, ST2_PREFIX_CLEAR
  and a, b
  ldi b, PREFIX_F
  or a, b
  st a, status2
  jmp do_return
pk_setK:
  ld a, status2
  ldi b, ST2_PREFIX_CLEAR
  and a, b
  ldi b, PREFIX_K
  or a, b
  st a, status2
  jmp do_return
pk_angle:
  ldi a, 28
  ldi b, cycle_angle
  ldi c, pk_ret_angle
  jmp do_call
pk_ret_angle:
  jmp do_return
.bank 28
handle_normal:
  ld a, data_value
  ldi b, 28
  cmp a, b
  jz hn_done
  ldi b, 29
  cmp a, b
  jz hn_done
  ldi b, 22
  cmp a, b
  jz hn_done
  ldi b, 21
  cmp a, b
  jz hn_done
  ldi a, 31
  ldi b, get_command
  ldi c, hn_ret_gc
  jmp do_call
hn_ret_gc:
  ldi a, 30
  ldi b, dispatch_code
  ldi c, hn_ret_dc
  jmp do_call
hn_ret_dc:
hn_done:
  jmp do_return
cycle_angle:
  ld a, status2
  ldi b, ST2_ANGLE_MASK
  and a, b
  inc a
  ldi b, 3
  cmp a, b
  jc ca_ok
  clr a
ca_ok:
  ld b, status2
  ldi c, ST2_ANGLE_MASK
  not c
  and b, c
  or a, b
  st a, status2
  jmp do_return
.bank 29
handle_prefix:
  ldi a, 31
  ldi b, get_command
  ldi c, hp_ret_gc
  jmp do_call
hp_ret_gc:
  ld a, status2
  ldi b, ST2_PREFIX_CLEAR
  and a, b
  st a, status2
  ld a, data_value
  ldi b, CMD_CANCEL
  cmp a, b
  jz hp_done
  ldi b, CMD_MODE_RUN
  cmp a, b
  jz hp_mode_run
  ldi b, CMD_MODE_PRG
  cmp a, b
  jz hp_mode_prg
  ldi b, CMD_INVALID
  cmp a, b
  jz hp_done
  ldi a, 30
  ldi b, dispatch_code
  ldi c, hp_ret_dc
  jmp do_call
hp_ret_dc:
hp_done:
  jmp do_return
hp_mode_run:
  ld a, status
  ldi b, ST_MODE
  not b
  and a, b
  st a, status
  jmp do_return
hp_mode_prg:
  ld a, status
  ldi b, ST_MODE
  or a, b
  st a, status
  jmp do_return
.bank 30
dispatch_code:
  ldi a, 32
  ldi b, classify_command
  ldi c, dc_ret_cl
  jmp do_call
dc_ret_cl:
  ld a, data_addr
  test a
  jz dc_execute
  ldi b, 2
  cmp a, b
  jz dc_pending_addr
  ld a, status2
  ldi b, ST2_PENDING_CLEAR
  and a, b
  ldi b, PENDING_REG
  or a, b
  st a, status2
  ld a, data_value
  st a, pending_base
  jmp do_return
dc_pending_addr:
  ld a, status2
  ldi b, ST2_PENDING_CLEAR
  and a, b
  ldi b, PENDING_ADDR
  or a, b
  st a, status2
  ld a, data_value
  st a, pending_base
  ldi a, 0xFF
  st a, tmp
  jmp do_return
dc_execute:
  ldi a, 43
  ldi b, execute_command
  ldi c, dc_ret_ex
  jmp do_call
dc_ret_ex:
  jmp do_return
.bank 31
get_command:
  ld a, status2
  ldi b, ST2_PREFIX_MASK
  and a, b
  shr a
  shr a
  ldi b, tab_bases
  add b, a
  ld a, b
  mov b, a
  ld a, data_value
  add b, a
  ld a, b
  st a, data_value
  jmp do_return
tab_bases db prim_tab, f_tab, k_tab
prim_tab db 0x00,0x01,0x02,0x03,0x04,0x05,0x06,0x07,0x08,0x09,0x0A,0x10,0x11,0x12,0x13,0x0E,0x0C,0x0B,0x0D,0xFF,0xFF,0x50,0x52,0x40,0x60,0x51,0x53,0x14,0xFF,0xFF,0xFF
f_tab db 0x15,0x16,0x17,0x18,0x19,0x1A,0x1B,0x1C,0x1D,0x1E,0x25,0x20,0x21,0x22,0x23,0x0F,0xFE,0xFD,0xFC,0xFF,0xFF,0x57,0x59,0x5B,0x5D,0x58,0x5A,0x24,0x5E,0x5C,0xFF
k_tab db 0x54,0x55,0x56,0x30,0x31,0x32,0x33,0x34,0x35,0x36,0x37,0x26,0x27,0x28,0x29,0x3B,0x39,0x38,0x3A,0xFF,0xFF,0x70,0x90,0xB0,0xD0,0x80,0xA0,0x2A,0xFF,0xFF,0xFF
.bank 32
classify_command:
  ldi b, addr_cmds
  ld a, data_value
cc_addr_loop:
  ld c, b
  ldi d, 0xFF
  cmp c, d
  jz cc_check_reg
  cmp a, c
  jz cc_is_addr
  inc b
  jmp cc_addr_loop
cc_is_addr:
  ldi a, 2
  st a, data_addr
  jmp do_return
cc_check_reg:
  ldi b, reg_cmds
  ld a, data_value
cc_reg_loop:
  ld c, b
  ldi d, 0xFF
  cmp c, d
  jz cc_normal
  cmp a, c
  jz cc_is_reg
  inc b
  jmp cc_reg_loop
cc_is_reg:
  ldi a, 1
  st a, data_addr
  jmp do_return
cc_normal:
  clr a
  st a, data_addr
  jmp do_return
addr_cmds db 0x51,0x53,0x57,0x58,0x59,0x5A,0x5B,0x5C,0x5D,0x5E,0xFF
reg_cmds db 0x40,0x60,0x70,0x80,0x90,0xA0,0xB0,0xC0,0xD0,0xE0,0xFF
.bank 34
display:
  ldi a, 0x0C
  st a, 0x3C
  ldi a, "X"
  st a, 0x3C
  ldi a, " "
  st a, 0x3C
  ld a, status
  ldi b, ST_ENTRY_ACTIVE
  and a, b
  jz disp_value
  ldi a, 35
  ldi b, print_entry
  ldi c, disp_ret1
  jmp do_call
disp_ret1:
  jmp do_return
disp_value:
  ldi a, 3
  ldi b, print_result
  ldi c, disp_ret2
  jmp do_call
disp_ret2:
  jmp do_return
print_2digit:
  ld a, data_value
  mov d, a
  ldi b, 0
  ldi c, 10
p2_loop:
  cmp d, c
  jc p2_done
  sub d, c
  inc b
  jmp p2_loop
p2_done:
  mov a, b
  ldi b, 48
  add a, b
  st a, 0x3C
  mov a, d
  ldi b, 48
  add a, b
  st a, 0x3C
  jmp do_return
.bank 35
print_entry:
  ld a, status
  ldi b, ST_ENTRY_NEG
  and a, b
  jz pe_sign_pos
  ldi a, "-"
  st a, 0x3C
  jmp pe_sign_done
pe_sign_pos:
  ldi a, " "
  st a, 0x3C
pe_sign_done:
  ld a, entry_count_point
  ldi b, ENTRY_COUNT_MASK
  and a, b
  mov c, a
  ld d, entry_count_point
  ldi b, ENTRY_POINT_MASK
  and d, b
  mov a, d
  ldi b, ENTRY_POINT_NONE
  cmp a, b
  jz pe_no_point
  shr d
  shr d
  shr d
  shr d
  jmp pe_point_ready
pe_no_point:
  ldi d, 0xFF
pe_point_ready:
  st d, tmp
  mov a, d
  test a
  jnz pe_no_lead_point
  ldi a, "."
  st a, 0x3C
  ldi d, 0xFF
  st d, tmp
pe_no_lead_point:
  ldi b, prod
  test c
  jz pe_digits_done
pe_loop:
  ld a, b
  ldi d, 48
  add a, d
  st a, 0x3C
  inc b
  dec c
  ld d, tmp
  ldi a, 0xFF
  cmp d, a
  jz pe_no_point_update
  dec d
  mov a, d
  test a
  jnz pe_store_point
  ldi a, "."
  st a, 0x3C
  ldi d, 0xFF
pe_store_point:
  st d, tmp
pe_no_point_update:
  test c
  jnz pe_loop
pe_digits_done:
  ldi a, 36
  ldi b, print_entry_exp
  ldi c, pe_ret_exp
  jmp do_call
pe_ret_exp:
  jmp do_return
.bank 36
print_entry_exp:
  ld a, status
  ldi b, ST_ENTRY_PHASE
  and a, b
  jnz pe_exp
  ld a, status2
  ldi b, ENTRY_EXP_MASK
  and a, b
  jz pe_done
pe_exp:
  ldi a, "^"
  st a, 0x3C
  ld a, status
  ldi b, ST_ENTRY_EXPNEG
  and a, b
  jz pe_exp_pos
  ldi a, "-"
  st a, 0x3C
  jmp pe_exp_sign_done
pe_exp_pos:
  ldi a, " "
  st a, 0x3C
pe_exp_sign_done:
  ld a, entry_exp
  st a, data_value
  ldi a, 34
  ldi b, print_2digit
  ldi c, pe_ret_2d
  jmp do_call
pe_ret_2d:
pe_done:
  jmp do_return
.bank 37
mul_main:
  ldi a, entry+2
  st a, ptr1
  ldi a, mul_ma
  st a, ptr2
  ldi a, 40
  ldi b, mul_unpack
  ldi c, mm_ret_unpack
  jmp do_call
mm_ret_unpack:
  clr a
  st a, prod
  st a, prod+1
  st a, prod+2
  st a, prod+3
  st a, prod+4
  st a, prod+5
  st a, prod+6
  st a, prod+7
  ldi a, 8
  st a, mul_shift
mm_loop:
  ld a, mul_shift
  dec a
  st a, mul_k
  ld a, mul_k
  shr a
  ldi b, temp+2
  add b, a
  ld a, mul_k
  ldi c, 1
  and a, c
  jnz mm_odd
  ld a, b
  shr a
  shr a
  shr a
  shr a
  jmp mm_digit_ready
mm_odd:
  ld a, b
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
mm_digit_ready:
  st a, mul_rep
  test a
  jz mm_skip_add
mm_add_loop:
  ldi a, 38
  ldi b, mul_add_packed
  ldi c, mm_ret_add
  jmp do_call
mm_ret_add:
  ld a, mul_rep
  dec a
  st a, mul_rep
  test a
  jnz mm_add_loop
mm_skip_add:
  ld a, mul_shift
  dec a
  st a, mul_shift
  test a
  jnz mm_loop
  ldi a, 41
  ldi b, mul_finish
  ldi c, mm_ret_finish
  jmp do_call
mm_ret_finish:
  jmp do_return
.bank 38
mul_add_packed:
  clr a
  st a, mul_carry
  ldi a, 7
  st a, mul_i
  ldi a, 8
  st a, mul_count
  ld a, mul_shift
  ldi b, 7
  add a, b
  st a, mul_p
map_loop:
  ldi a, 39
  ldi b, get_prod_digit
  ldi c, map_ret_get
  jmp do_call
map_ret_get:
  ld a, mul_i
  ldi b, mul_ma
  add b, a
  ld a, b
  ld b, mul_digit
  add a, b
  ld b, mul_carry
  add a, b
  ldi b, 10
  cmp a, b
  jc map_no_carry
  sub a, b
  ldi b, 1
  st b, mul_carry
  jmp map_store
map_no_carry:
  ldi b, 0
  st b, mul_carry
map_store:
  st a, mul_digit
  ldi a, 39
  ldi b, set_prod_digit
  ldi c, map_ret_set
  jmp do_call
map_ret_set:
  ld a, mul_p
  dec a
  st a, mul_p
  ld a, mul_i
  dec a
  st a, mul_i
  ld a, mul_count
  dec a
  st a, mul_count
  test a
  jnz map_loop
  ld a, mul_carry
  test a
  jz map_done
  ldi a, 40
  ldi b, mul_propagate
  ldi c, map_ret_prop
  jmp do_call
map_ret_prop:
map_done:
  jmp do_return
.bank 39
get_prod_digit:
  ld a, mul_p
  shr a
  ldi b, prod
  add b, a
  ld a, mul_p
  ldi c, 1
  and a, c
  jnz gpd_odd
  ld a, b
  shr a
  shr a
  shr a
  shr a
  jmp gpd_store
gpd_odd:
  ld a, b
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
gpd_store:
  st a, mul_digit
  jmp do_return
set_prod_digit:
  ld a, mul_p
  shr a
  ldi b, prod
  add b, a
  ld a, mul_p
  ldi c, 1
  and a, c
  jnz spd_odd
  ld a, b
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
  ld c, mul_digit
  shl c
  shl c
  shl c
  shl c
  or a, c
  st a, b
  jmp do_return
spd_odd:
  ld a, b
  shr a
  shr a
  shr a
  shr a
  shl a
  shl a
  shl a
  shl a
  ld c, mul_digit
  or a, c
  st a, b
  jmp do_return
.bank 40
mul_propagate:
  ld a, mul_p
  ldi b, 0xFF
  cmp a, b
  jz mp_done
  ldi a, 39
  ldi b, get_prod_digit
  ldi c, mp_ret_get
  jmp do_call
mp_ret_get:
  ld a, mul_digit
  inc a
  ldi b, 10
  cmp a, b
  jc mp_store
  sub a, b
  st a, mul_digit
  ldi a, 39
  ldi b, set_prod_digit
  ldi c, mp_ret_set
  jmp do_call
mp_ret_set:
  ld a, mul_p
  dec a
  st a, mul_p
  jmp mul_propagate
mp_store:
  st a, mul_digit
  ldi a, 39
  ldi b, set_prod_digit
  ldi c, mp_ret_set2
  jmp do_call
mp_ret_set2:
  clr a
  st a, mul_carry
  jmp do_return
mp_done:
  jmp do_return
mul_unpack:
  ld b, ptr1
  ld c, ptr2
  ldi d, 4
mu_loop:
  ld a, b
  shr a
  shr a
  shr a
  shr a
  st a, c
  inc c
  ld a, b
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
  st a, c
  inc c
  inc b
  dec d
  mov a, d
  test a
  jnz mu_loop
  jmp do_return
.bank 41
mul_finish:
  ld a, entry
  ld b, temp
  xor a, b
  st a, mul_carry
  ld a, entry+1
  ld b, temp+1
  add a, b
  inc a
  st a, mul_rep
  ld a, prod
  st a, temp+2
  ld a, prod+1
  st a, temp+3
  ld a, prod+2
  st a, temp+4
  ld a, prod+3
  st a, temp+5
  ld a, mul_carry
  st a, temp
  ld a, mul_rep
  st a, temp+1
  ldi a, 10
  ldi b, normalize_temp
  ldi c, mf_ret_norm
  jmp do_call
mf_ret_norm:
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, mf_ret_copy
  jmp do_call
mf_ret_copy:
  jmp do_return
.bank 42
cmd_mul:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cm_ret1
  jmp do_call
cm_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cm_ret2
  jmp do_call
cm_ret2:
  ldi a, numY
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cm_ret3
  jmp do_call
cm_ret3:
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cm_ret4
  jmp do_call
cm_ret4:
  ld a, entry+2
  ld b, entry+3
  or a, b
  ld b, entry+4
  or a, b
  ld b, entry+5
  or a, b
  jz cm_zero
  ld a, temp+2
  ld b, temp+3
  or a, b
  ld b, temp+4
  or a, b
  ld b, temp+5
  or a, b
  jz cm_zero
  ldi a, 37
  ldi b, mul_main
  ldi c, cm_ret_mul
  jmp do_call
cm_ret_mul:
  jmp cm_drop
cm_zero:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
cm_drop:
  ldi a, 6
  ldi b, drop_stack
  ldi c, cm_ret_drop
  jmp do_call
cm_ret_drop:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
.bank 43
execute_command:
  ld a, data_value
  ldi b, 10
  cmp a, b
  jc ex_digit
  ldi b, 0x0A
  cmp a, b
  jz ex_point
  ldi b, 0x0B
  cmp a, b
  jz ex_chs
  ldi b, 0x0C
  cmp a, b
  jz ex_eex
  ldi b, 0x0D
  cmp a, b
  jz ex_cx
  ldi b, 0x0E
  cmp a, b
  jz ex_enter
  ldi a, 44
  ldi b, execute_high
  ldi c, ex_ret_high
  jmp do_call
ex_ret_high:
  jmp do_return
ex_digit:
  ldi a, 17
  ldi b, entry_digit
  ldi c, ex_ret_digit
  jmp do_call
ex_ret_digit:
  jmp do_return
ex_point:
  ldi a, 18
  ldi b, entry_point
  ldi c, ex_ret_point
  jmp do_call
ex_ret_point:
  jmp do_return
ex_chs:
  ldi a, 21
  ldi b, entry_chs
  ldi c, ex_ret_chs
  jmp do_call
ex_ret_chs:
  jmp do_return
ex_eex:
  ldi a, 21
  ldi b, entry_eex
  ldi c, ex_ret_eex
  jmp do_call
ex_ret_eex:
  jmp do_return
ex_cx:
  ldi a, 22
  ldi b, entry_cx
  ldi c, ex_ret_cx
  jmp do_call
ex_ret_cx:
  jmp do_return
ex_enter:
  ldi a, 23
  ldi b, entry_enter
  ldi c, ex_ret_enter
  jmp do_call
ex_ret_enter:
  jmp do_return
.bank 44
execute_high:
  ld a, data_value
  ldi b, 0x10
  cmp a, b
  jz eh_plus
  ldi b, 0x11
  cmp a, b
  jz eh_minus
  ldi b, 0x12
  cmp a, b
  jz eh_mul
  ldi b, 0x13
  cmp a, b
  jz eh_div
  jmp do_return
eh_plus:
  ldi a, 12
  ldi b, cmd_add
  ldi c, eh_ret1
  jmp do_call
eh_ret1:
  jmp do_return
eh_minus:
  ldi a, 12
  ldi b, cmd_sub
  ldi c, eh_ret2
  jmp do_call
eh_ret2:
  jmp do_return
eh_mul:
  ldi a, 42
  ldi b, cmd_mul
  ldi c, eh_ret3
  jmp do_call
eh_ret3:
  jmp do_return
eh_div:
  ldi a, 49
  ldi b, cmd_div
  ldi c, eh_ret4
  jmp do_call
eh_ret4:
  jmp do_return
.bank 45
div_main:
  ld a, temp+2
  ld b, temp+3
  or a, b
  ld b, temp+4
  or a, b
  ld b, temp+5
  or a, b
  jz dm_divzero
  ld a, entry+2
  ld b, entry+3
  or a, b
  ld b, entry+4
  or a, b
  ld b, entry+5
  or a, b
  jz dm_zeroresult
  ldi a, temp+2
  st a, ptr1
  ldi a, div_dvs
  st a, ptr2
  ldi a, 40
  ldi b, mul_unpack
  ldi c, dm_ret_unpack1
  jmp do_call
dm_ret_unpack1:
  ldi a, entry+2
  st a, ptr1
  ldi a, div_rem+1
  st a, ptr2
  ldi a, 40
  ldi b, mul_unpack
  ldi c, dm_ret_unpack2
  jmp do_call
dm_ret_unpack2:
  clr a
  st a, div_rem
  st a, temp+2
  st a, temp+3
  st a, temp+4
  st a, temp+5
  st a, div_step
  st a, div_q0
  st a, div_ridx
dm_step_loop:
  ld a, div_step
  test a
  jz dm_no_shift
  ldi b, div_rem
  ldi c, div_rem+1
  ldi d, 8
dm_shift_loop:
  ld a, c
  st a, b
  inc b
  inc c
  dec d
  mov a, d
  test a
  jnz dm_shift_loop
  clr a
  st a, div_rem+8
dm_no_shift:
  clr a
  st a, data_addr
dm_sub_loop:
  ldi a, 46
  ldi b, div_cmp
  ldi c, dm_ret_cmp
  jmp do_call
dm_ret_cmp:
  ld a, data_value
  test a
  jz dm_sub_done
  ldi a, 47
  ldi b, div_sub
  ldi c, dm_ret_sub
  jmp do_call
dm_ret_sub:
  ld a, data_addr
  inc a
  st a, data_addr
  jmp dm_sub_loop
dm_sub_done:
  ld a, div_step
  test a
  jnz dm_store_q
  ld a, data_addr
  st a, div_q0
  test a
  jz dm_step_done
  ld a, data_addr
  st a, div_tmp
  clr a
  st a, div_ridx
  ldi a, 48
  ldi b, div_put_digit
  ldi c, dm_ret_put0
  jmp do_call
dm_ret_put0:
  ldi a, 1
  st a, div_ridx
  jmp dm_step_done
dm_store_q:
  ld a, div_ridx
  ldi b, 8
  cmp a, b
  jnc dm_step_done
  ld a, data_addr
  st a, div_tmp
  ldi a, 48
  ldi b, div_put_digit
  ldi c, dm_ret_put
  jmp do_call
dm_ret_put:
  ld a, div_ridx
  inc a
  st a, div_ridx
dm_step_done:
  ld a, div_step
  inc a
  st a, div_step
  ldi b, 9
  cmp a, b
  jc dm_step_loop
  ld a, entry
  ld b, temp
  xor a, b
  st a, data_addr
  ld a, entry+1
  ld b, temp+1
  sub a, b
  ld b, div_q0
  test b
  jnz dm_exp_ok
  dec a
dm_exp_ok:
  st a, data_value
  ld a, data_addr
  st a, temp
  ld a, data_value
  st a, temp+1
  ldi a, 10
  ldi b, normalize_temp
  ldi c, dm_ret_norm
  jmp do_call
dm_ret_norm:
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, dm_ret_copy
  jmp do_call
dm_ret_copy:
  jmp do_return
dm_divzero:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp dm_zeroresult
dm_zeroresult:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
  jmp do_return
div_cmp:
  hlt
div_sub:
  hlt
div_put_digit:
  hlt
cmd_div:
  hlt
