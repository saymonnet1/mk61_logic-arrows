; МК-61 для Logic Arrows v2: 12×4-вариант для онлайн-компилятора

; Input: Assembly · Chubrik v2; Output: Diskette · Chubrik v2 · 32 KB

; Отличия от mk61_online.asm: вывод X/Y/Z/T на терминал 12×4 (без X=).

; ===== Common area for MK-61 emulator (v2) =====
jmp main
STACK_BANK equ 146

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

; ---- bank-switching helpers with a bank-based call stack ----
do_call:
  ld d, 0x3F
  st a, call_tmp
  ldi a, STACK_BANK
  st a, 0x3F
  ld a, call_sp
  st d, a
  inc a
  st c, a
  inc a
  st a, call_sp
  ld a, call_tmp
  st a, 0x3F
  jmp b
do_return:
  ld a, call_sp
  dec a
  dec a
  st a, call_sp
  ldi b, STACK_BANK
  st b, 0x3F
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
call_sp db 128
call_tmp db 0
spare db 0
pow_xsave db 0,0,0,0,0,0
k_save db 0,0,0,0,0,0
k_tmp db 0,0,0,0,0,0
const_ptr db 0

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
ST_FIN_CLEAR equ 0x85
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
; ---- register-operation scratch aliases ----
reg_idx equ entry_count_point
reg_count equ entry_exp
prog_addr equ entry_exp
addr_first equ spare
ST_ADDR100 equ 0x80
sqrt_n equ numZ
sqrt_s equ numT+2
gl_param equ spare

.bank MK61_BANK_1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 1
  st a, 0x3E
  ldi a, 34
  ldi b, display
  ldi c, main_ret_disp0
  jmp do_call
main_ret_disp0:
main_loop:
  ld a, 0x3E
  test a
  jz main_loop
  st a, data_addr
  ldi a, 63
  ldi b, map_key
  ldi c, main_ret_map
  jmp do_call
main_ret_map:
  ld a, data_value
  ldi b, 0xFF
  cmp a, b
  jz main_loop
  ldi a, 27
  ldi b, process_key
  ldi c, main_ret_proc
  jmp do_call
main_ret_proc:
  ldi a, 34
  ldi b, display
  ldi c, main_ret_disp
  jmp do_call
main_ret_disp:
  jmp main_loop

.bank MK61_BANK_2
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

.bank MK61_BANK_3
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

.bank MK61_BANK_4
MK61_DUMMY_4 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank MK61_BANK_5
MK61_DUMMY_5 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank MK61_BANK_6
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
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jnz st_drop_abort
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
st_drop_abort:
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
.bank MK61_BANK_7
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
  ld a, a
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

.bank MK61_BANK_8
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

.bank MK61_BANK_9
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

.bank MK61_BANK_10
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

.bank MK61_BANK_11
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

.bank MK61_BANK_12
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

.bank MK61_BANK_13
align:
  ld a, entry+2
  test a
  jnz as_entry_nz
  ld a, temp+1
  st a, entry+1
as_entry_nz:
  ld a, temp+2
  test a
  jnz as_both_nz
  ld a, entry+1
  st a, temp+1
as_both_nz:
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

.bank MK61_BANK_14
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

.bank MK61_BANK_15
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

.bank MK61_BANK_16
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
  ldi a, numX
  st a, ptr1
  ldi a, 7
  ldi b, clear6
  ldi c, eb_ret_clear
  jmp do_call
eb_ret_clear:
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


.bank MK61_BANK_17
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
  ldi a, 97
  ldi b, entry_update_x
  ldi c, ed_ret_update
  jmp do_call
ed_ret_update:
  jmp do_return


.bank MK61_BANK_18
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
  ldi a, 97
  ldi b, entry_update_x
  ldi c, ep_ret_update
  jmp do_call
ep_ret_update:
  jmp do_return

.bank MK61_BANK_19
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

.bank MK61_BANK_20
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

.bank MK61_BANK_21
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
  jmp chs_active_update
chs_exp:
  ld a, status
  ldi b, ST_ENTRY_EXPNEG
  xor a, b
  st a, status
  jmp chs_active_update
chs_active_update:
  ldi a, 97
  ldi b, entry_update_x
  ldi c, chs_ret_update
  jmp do_call
chs_ret_update:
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

.bank MK61_BANK_22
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

.bank MK61_BANK_23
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

.bank MK61_BANK_24
pending_addr:
  ld a, data_value
  ldi b, 10
  cmp a, b
  jc pa_digit
  ldi b, 17
  cmp a, b
  jnz pa_done
  ld a, status
  ldi b, ST_ADDR100
  or a, b
  st a, status
  jmp do_return
pa_digit:
  ld a, status
  ldi b, ST_ADDR100
  and a, b
  jnz pa_100
  ld a, addr_first
  ldi b, 0xFF
  cmp a, b
  jz pa_first
  ld a, addr_first
  shl a
  shl a
  shl a
  shl a
  ld b, data_value
  or a, b
  st a, data_addr
  jmp pa_complete
pa_100:
  ld a, data_value
  ldi b, 0xF0
  or a, b
  st a, data_addr
pa_complete:
  ld a, status2
  ldi b, ST2_PENDING_CLEAR
  and a, b
  st a, status2
  ld a, status
  ldi b, ST_ADDR100
  not b
  and a, b
  st a, status
  ldi a, 72
  ldi b, complete_addr
  ldi c, pa_ret_complete
  jmp do_call
pa_ret_complete:
pa_done:
  jmp do_return
pa_first:
  ld a, data_value
  st a, addr_first
  jmp do_return

.bank MK61_BANK_25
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
  ld a, status
  ldi b, ST_MODE
  and a, b
  jz pr_exec
  ldi a, 69
  ldi b, program_store_command
  ldi c, pr_ret
  jmp do_call
pr_exec:
  ldi a, 43
  ldi b, execute_command
  ldi c, pr_ret
  jmp do_call
pr_ret:
  jmp do_return

.bank MK61_BANK_26
MK61_DUMMY_26 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank MK61_BANK_27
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

.bank MK61_BANK_28
handle_normal:
  ld a, data_value
  ldi b, 28
  cmp a, b
  jz hn_special
  ldi b, 29
  cmp a, b
  jz hn_special
  ldi b, 22
  cmp a, b
  jz hn_special
  ldi b, 21
  cmp a, b
  jz hn_special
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
  jmp do_return
hn_special:
  ldi a, 71
  ldi b, handle_special_key
  ldi c, hn_ret_special
  jmp do_call
hn_ret_special:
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

.bank MK61_BANK_29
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

.bank MK61_BANK_30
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
  ld a, status
  ldi b, ST_ADDR100
  not b
  and a, b
  st a, status
  ld a, status2
  ldi b, ST2_PENDING_CLEAR
  and a, b
  ldi b, PENDING_ADDR
  or a, b
  st a, status2
  ld a, data_value
  st a, pending_base
  ld a, status
  ldi b, ST_MODE
  and a, b
  jz dc_pending_no_store
  ldi a, 69
  ldi b, program_store_command
  ldi c, dc_pending_store_ret
  jmp do_call
dc_pending_store_ret:
dc_pending_no_store:
  ldi a, 0xFF
  st a, addr_first
  jmp do_return
dc_execute:
  ld a, status
  ldi b, ST_MODE
  and a, b
  jz dc_exec_run
  ldi a, 69
  ldi b, program_store_command
  ldi c, dc_ret_store
  jmp do_call
dc_ret_store:
  jmp do_return
dc_exec_run:
  ldi a, 43
  ldi b, execute_command
  ldi c, dc_ret_ex
  jmp do_call
dc_ret_ex:
  jmp do_return

.bank MK61_BANK_31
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
k_tab db 0x54,0x55,0x56,0x30,0x31,0x32,0x33,0x34,0x35,0x36,0x37,0x26,0x27,0x28,0x29,0x3B,0x39,0x38,0x3A,0xFF,0xFF,0x70,0x90,0xB0,0xD0,0x80,0xA0,0x2A,0xE0,0xC0,0xFF

.bank MK61_BANK_32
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

.bank MK61_BANK_33
MK61_DUMMY_33 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank MK61_BANK_34
display:
  ldi a, 194
  ldi b, display4
  ldi c, disp12_ret
  jmp do_call
disp12_ret:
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

.bank MK61_BANK_35
print_entry:
  ld a, status
  ldi b, ST_ENTRY_PHASE
  and a, b
  jnz pe12_compact
  ld a, status2
  ldi b, ENTRY_EXP_MASK
  and a, b
  jnz pe12_compact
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

pe12_compact:
  ldi a, 197
  ldi b, print_entry_compact
  ldi c, pe12_ret
  jmp do_call
pe12_ret:
  jmp do_return

.bank MK61_BANK_36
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

.bank MK61_BANK_37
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
  ldi a, 83
  ldi b, mul_finish
  ldi c, mm_ret_finish
  jmp do_call
mm_ret_finish:
  jmp do_return

.bank MK61_BANK_38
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

.bank MK61_BANK_39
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

.bank MK61_BANK_40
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

.bank MK61_BANK_41
MK61_DUMMY_41 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank MK61_BANK_42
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

.bank MK61_BANK_43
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
  ldi b, 0x15
  cmp a, b
  jc ex_go_high
  ldi b, 0x40
  cmp a, b
  jc ex_go_math
ex_go_high:
  ldi a, 44
  ldi b, execute_high
  ldi c, ex_ret_high
  jmp do_call
ex_ret_high:
  jmp do_return
ex_go_math:
  ldi a, 100
  ldi b, execute_math
  ldi c, ex_ret_math
  jmp do_call
ex_ret_math:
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

.bank MK61_BANK_44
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
  ldi a, 62
  ldi b, execute_high2
  ldi c, eh_ret_high2
  jmp do_call
eh_ret_high2:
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
  ldi a, 52
  ldi b, cmd_div
  ldi c, eh_ret4
  jmp do_call
eh_ret4:
  jmp do_return

.bank MK61_BANK_45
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
dm_loop:
  ldi a, 46
  ldi b, div_do_step
  ldi c, dm_ret_step
  jmp do_call
dm_ret_step:
  ld a, div_step
  ldi b, 9
  cmp a, b
  jc dm_loop
  ldi a, 51
  ldi b, div_finish
  ldi c, dm_ret_finish
  jmp do_call
dm_ret_finish:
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

.bank MK61_BANK_46
div_do_step:
  ld a, div_step
  test a
  jz ds_no_shift
  ldi b, div_rem
  ldi c, div_rem+1
  ldi d, 8
ds_shift_loop:
  ld a, c
  st a, b
  inc b
  inc c
  dec d
  mov a, d
  test a
  jnz ds_shift_loop
  clr a
  st a, div_rem+8
ds_no_shift:
  clr a
  st a, data_addr
ds_sub_loop:
  ldi a, 48
  ldi b, div_cmp
  ldi c, ds_ret_cmp
  jmp do_call
ds_ret_cmp:
  ld a, data_value
  test a
  jz ds_sub_done
  ldi a, 49
  ldi b, div_sub
  ldi c, ds_ret_sub
  jmp do_call
ds_ret_sub:
  ld a, data_addr
  inc a
  st a, data_addr
  jmp ds_sub_loop
ds_sub_done:
  ldi a, 47
  ldi b, div_store_q
  ldi c, ds_ret_store
  jmp do_call
ds_ret_store:
  ld a, div_step
  inc a
  st a, div_step
  jmp do_return

.bank MK61_BANK_47
div_store_q:
  ld a, div_step
  test a
  jnz dsq_nonzero_step
  ld a, data_addr
  st a, div_q0
  test a
  jz dsq_done
  ld a, data_addr
  st a, div_tmp
  clr a
  st a, div_ridx
  ldi a, 50
  ldi b, div_put_digit
  ldi c, dsq_ret_put0
  jmp do_call
dsq_ret_put0:
  ldi a, 1
  st a, div_ridx
  jmp dsq_done
dsq_nonzero_step:
  ld a, div_ridx
  ldi b, 8
  cmp a, b
  jnc dsq_done
  ld a, data_addr
  st a, div_tmp
  ldi a, 50
  ldi b, div_put_digit
  ldi c, dsq_ret_put
  jmp do_call
dsq_ret_put:
  ld a, div_ridx
  inc a
  st a, div_ridx
dsq_done:
  jmp do_return

.bank MK61_BANK_48
div_cmp:
  ld a, div_rem
  test a
  jnz dc_yes
  ldi b, div_rem+1
  ldi c, div_dvs
  ldi a, 8
  st a, div_count
dc_loop:
  ld a, b
  ld d, c
  cmp a, d
  jz dc_equal
  cmp a, d
  jc dc_less
  jmp dc_greater
dc_equal:
  inc b
  inc c
  ld a, div_count
  dec a
  st a, div_count
  test a
  jnz dc_loop
  jmp dc_yes
dc_less:
  clr a
  st a, data_value
  jmp do_return
dc_greater:
  ldi a, 1
  st a, data_value
  jmp do_return
dc_yes:
  ldi a, 1
  st a, data_value
  jmp do_return

.bank MK61_BANK_49
div_sub:
  clr a
  st a, div_borrow
  ldi b, div_rem+8
  ldi c, div_dvs+7
  ldi a, 8
  st a, div_count
ds_loop:
  ld a, b
  st a, div_tmp
  ld d, c
  ld a, div_borrow
  add a, d
  mov d, a
  ld a, div_tmp
  cmp a, d
  jc ds_underflow
  sub a, d
  st a, b
  clr a
  st a, div_borrow
  jmp ds_next
ds_underflow:
  st d, div_tmp2
  ld a, div_tmp
  ldi d, 10
  add a, d
  ld d, div_tmp2
  sub a, d
  st a, b
  ldi a, 1
  st a, div_borrow
ds_next:
  dec b
  dec c
  ld a, div_count
  dec a
  st a, div_count
  test a
  jnz ds_loop
  ld a, div_borrow
  test a
  jz ds_done
  ld a, div_rem
  dec a
  st a, div_rem
ds_done:
  jmp do_return

.bank MK61_BANK_50
div_put_digit:
  ld a, div_ridx
  shr a
  ldi b, temp+2
  add b, a
  ld a, div_ridx
  ldi c, 1
  and a, c
  jnz dpd_odd
  ld a, b
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
  ld c, div_tmp
  shl c
  shl c
  shl c
  shl c
  or a, c
  st a, b
  jmp do_return
dpd_odd:
  ld a, b
  shr a
  shr a
  shr a
  shr a
  shl a
  shl a
  shl a
  shl a
  ld c, div_tmp
  or a, c
  st a, b
  jmp do_return

.bank MK61_BANK_51
div_finish:
  ld a, entry
  ld b, temp
  xor a, b
  st a, data_addr
  ld a, entry+1
  ld b, temp+1
  sub a, b
  ld b, div_q0
  test b
  jnz df_exp_ok
  dec a
df_exp_ok:
  st a, data_value
  ld a, data_addr
  st a, temp
  ld a, data_value
  st a, temp+1
  ldi a, 10
  ldi b, normalize_temp
  ldi c, df_ret_norm
  jmp do_call
df_ret_norm:
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, df_ret_copy
  jmp do_call
df_ret_copy:
  jmp do_return

.bank MK61_BANK_52
cmd_div:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cd_ret1
  jmp do_call
cd_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cd_ret2
  jmp do_call
cd_ret2:
  ldi a, numY
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cd_ret3
  jmp do_call
cd_ret3:
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cd_ret4
  jmp do_call
cd_ret4:
  ldi a, 45
  ldi b, div_main
  ldi c, cd_ret5
  jmp do_call
cd_ret5:
  ldi a, 6
  ldi b, drop_stack
  ldi c, cd_ret6
  jmp do_call
cd_ret6:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_53
print_number:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jz pn_no_error
  ldi a, 0xC5
  st a, 0x3C
  ldi a, 0xC3
  st a, 0x3C
  st a, 0x3C
  ldi a, 0xCE
  st a, 0x3C
  ldi a, 0xC3
  st a, 0x3C
  jmp do_return
pn_no_error:
  ld a, numX
  test a
  jz pn_sign_pos
  ldi a, "-"
  st a, 0x3C
  jmp pn_sign_done
pn_sign_pos:
  ldi a, " "
  st a, 0x3C
pn_sign_done:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz pn_zero
  ldi a, 56
  ldi b, find_last_x
  ldi c, pn_ret_find
  jmp do_call
pn_ret_find:
  ld a, numX+1
  test a
  js pn_scientific
  ldi b, 8
  cmp a, b
  jc pn_natural
pn_scientific:
  ldi a, 196
  ldi b, print_scientific12
  ldi c, pn_ret_sci
  jmp do_call
pn_ret_sci:
  jmp do_return
pn_natural:
  ldi a, 54
  ldi b, print_natural
  ldi c, pn_ret_nat
  jmp do_call
pn_ret_nat:
  jmp do_return
pn_zero:
  ldi a, "0"
  st a, 0x3C
  ldi a, "."
  st a, 0x3C
  jmp do_return

.bank MK61_BANK_54
print_natural:
  ld a, data_addr
  ld b, numX+1
  cmp a, b
  jnc pnat_ok
  mov a, b
  st a, data_addr
pnat_ok:
  ld a, data_addr
  inc a
  st a, tmp
  clr a
  st a, data_value
pnat_loop:
  ldi a, 56
  ldi b, print_x_digit
  ldi c, pnat_ret_digit
  jmp do_call
pnat_ret_digit:
  ld a, data_value
  ld b, numX+1
  cmp a, b
  jnz pnat_no_point
  ldi a, "."
  st a, 0x3C
pnat_no_point:
  ld a, data_value
  inc a
  st a, data_value
  ld a, tmp
  dec a
  st a, tmp
  test a
  jnz pnat_loop
  jmp do_return

.bank MK61_BANK_55
print_scientific:
  clr a
  st a, data_value
  ldi a, 56
  ldi b, print_x_digit
  ldi c, psci_ret_lead
  jmp do_call
psci_ret_lead:
  ld a, data_addr
  test a
  jz psci_no_frac
  ldi a, "."
  st a, 0x3C
  ld a, data_addr
  st a, tmp
  ldi a, 1
  st a, data_value
psci_frac_loop:
  ldi a, 56
  ldi b, print_x_digit
  ldi c, psci_ret_digit
  jmp do_call
psci_ret_digit:
  ld a, data_value
  inc a
  st a, data_value
  ld a, tmp
  dec a
  st a, tmp
  test a
  jnz psci_frac_loop
psci_no_frac:
  ldi a, "e"
  st a, 0x3C
  ld a, numX+1
  test a
  js psci_neg_exp
  ldi a, "+"
  st a, 0x3C
  ld a, numX+1
  jmp psci_exp_value
psci_neg_exp:
  ldi a, "-"
  st a, 0x3C
  ld a, numX+1
  not a
  inc a
psci_exp_value:
  st a, data_value
  ldi a, 34
  ldi b, print_2digit
  ldi c, psci_ret_exp
  jmp do_call
psci_ret_exp:
  jmp do_return

.bank MK61_BANK_56
find_last_x:
  ldi b, numX+5
  ldi c, 7
  ldi d, 4
fl_loop:
  ld a, b
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
  test a
  jnz fl_found
  dec c
  ld a, b
  shr a
  shr a
  shr a
  shr a
  test a
  jnz fl_found
  dec c
  dec b
  dec d
  mov a, d
  test a
  jnz fl_loop
  clr a
  st a, data_addr
  jmp do_return
fl_found:
  mov a, c
  st a, data_addr
  jmp do_return
print_x_digit:
  ld a, data_value
  shr a
  ldi b, numX+2
  add b, a
  ld a, data_value
  ldi c, 1
  and a, c
  jnz pxd_odd
  ld a, b
  shr a
  shr a
  shr a
  shr a
  jmp pxd_ready
pxd_odd:
  ld a, b
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
pxd_ready:
  ldi b, 48
  add a, b
  st a, 0x3C
  jmp do_return

.bank MK61_BANK_57
cmd_swap:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cs_ret1
  jmp do_call
cs_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cs_ret2
  jmp do_call
cs_ret2:
  ldi a, 6
  ldi b, swap_stack
  ldi c, cs_ret3
  jmp do_call
cs_ret3:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

cmd_rotate:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cr_ret1
  jmp do_call
cr_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cr_ret2
  jmp do_call
cr_ret2:
  ldi a, 6
  ldi b, swap_stack
  ldi c, cr_ret3
  jmp do_call
cr_ret3:
  ldi a, numY
  st a, ptr1
  ldi a, numZ
  st a, ptr2
  ldi a, 7
  ldi b, swap6
  ldi c, cr_ret4
  jmp do_call
cr_ret4:
  ldi a, numZ
  st a, ptr1
  ldi a, numT
  st a, ptr2
  ldi a, 7
  ldi b, swap6
  ldi c, cr_ret5
  jmp do_call
cr_ret5:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_58
cmd_lstx:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cl_ret1
  jmp do_call
cl_ret1:
  ld a, status
  ldi b, ST_LIFT
  and a, b
  jz cl_no_lift
  ldi a, 6
  ldi b, lift_stack
  ldi c, cl_ret2
  jmp do_call
cl_ret2:
cl_no_lift:
  ldi a, numX1
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cl_ret3
  jmp do_call
cl_ret3:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

cmd_pi:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cp_ret1
  jmp do_call
cp_ret1:
  ld a, status
  ldi b, ST_LIFT
  and a, b
  jz cp_no_lift
  ldi a, 6
  ldi b, lift_stack
  ldi c, cp_ret2
  jmp do_call
cp_ret2:
cp_no_lift:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cp_ret3
  jmp do_call
cp_ret3:
  clr a
  st a, numX
  st a, numX+1
  ldi a, 0x31
  st a, numX+2
  ldi a, 0x41
  st a, numX+3
  ldi a, 0x59
  st a, numX+4
  ldi a, 0x26
  st a, numX+5
  ld a, status
  ldi b, ST_LIFT
  not b
  and a, b
  st a, status
  jmp do_return

.bank MK61_BANK_59
cmd_square:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cq_ret1
  jmp do_call
cq_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cq_ret2
  jmp do_call
cq_ret2:
  ldi a, 60
  ldi b, save_y
  ldi c, cq_ret3
  jmp do_call
cq_ret3:
  ldi a, numX
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cq_ret4
  jmp do_call
cq_ret4:
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cq_ret5
  jmp do_call
cq_ret5:
  ldi a, 37
  ldi b, mul_main
  ldi c, cq_ret6
  jmp do_call
cq_ret6:
  ldi a, 60
  ldi b, restore_y
  ldi c, cq_ret7
  jmp do_call
cq_ret7:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_60
save_y:
  ld a, numY
  st a, tempY
  ld a, numY+1
  st a, tempY+1
  ld a, numY+2
  st a, tempY+2
  ld a, numY+3
  st a, tempY+3
  ld a, numY+4
  st a, tempY+4
  ld a, numY+5
  st a, tempY+5
  jmp do_return
restore_y:
  ld a, tempY
  st a, numY
  ld a, tempY+1
  st a, numY+1
  ld a, tempY+2
  st a, numY+2
  ld a, tempY+3
  st a, numY+3
  ld a, tempY+4
  st a, numY+4
  ld a, tempY+5
  st a, numY+5
  jmp do_return
tempY db 0,0,0,0,0,0
save_x:
  ld a, numX
  st a, tempX
  ld a, numX+1
  st a, tempX+1
  ld a, numX+2
  st a, tempX+2
  ld a, numX+3
  st a, tempX+3
  ld a, numX+4
  st a, tempX+4
  ld a, numX+5
  st a, tempX+5
  jmp do_return
restore_x:
  ld a, tempX
  st a, numX
  ld a, tempX+1
  st a, numX+1
  ld a, tempX+2
  st a, numX+2
  ld a, tempX+3
  st a, numX+3
  ld a, tempX+4
  st a, numX+4
  ld a, tempX+5
  st a, numX+5
  jmp do_return
tempX db 0,0,0,0,0,0

.bank MK61_BANK_61
cmd_inv:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, ci_ret1
  jmp do_call
ci_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ci_ret2
  jmp do_call
ci_ret2:
  ldi a, 60
  ldi b, save_y
  ldi c, ci_ret3
  jmp do_call
ci_ret3:
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ci_ret4
  jmp do_call
ci_ret4:
  clr a
  st a, entry
  st a, entry+1
  ldi a, 0x10
  st a, entry+2
  clr a
  st a, entry+3
  st a, entry+4
  st a, entry+5
  ldi a, 45
  ldi b, div_main
  ldi c, ci_ret5
  jmp do_call
ci_ret5:
  ldi a, 60
  ldi b, restore_y
  ldi c, ci_ret6
  jmp do_call
ci_ret6:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_62
execute_high2:
  ld a, data_value
  ldi b, 0x0F
  cmp a, b
  jz eh2_lstx
  ldi b, 0x14
  cmp a, b
  jz eh2_swap
  ldi b, 0x20
  cmp a, b
  jz eh2_pi
  ldi b, 0x22
  cmp a, b
  jz eh2_square
  ldi b, 0x23
  cmp a, b
  jz eh2_inv
  ldi b, 0x25
  cmp a, b
  jz eh2_rotate
  ldi a, 68
  ldi b, execute_high3
  ldi c, eh2_ret_high3
  jmp do_call
eh2_ret_high3:
  jmp do_return
eh2_lstx:
  ldi a, 58
  ldi b, cmd_lstx
  ldi c, eh2_ret1
  jmp do_call
eh2_ret1:
  jmp do_return
eh2_swap:
  ldi a, 57
  ldi b, cmd_swap
  ldi c, eh2_ret2
  jmp do_call
eh2_ret2:
  jmp do_return
eh2_pi:
  ldi a, 58
  ldi b, cmd_pi
  ldi c, eh2_ret3
  jmp do_call
eh2_ret3:
  jmp do_return
eh2_square:
  ldi a, 59
  ldi b, cmd_square
  ldi c, eh2_ret4
  jmp do_call
eh2_ret4:
  jmp do_return
eh2_inv:
  ldi a, 61
  ldi b, cmd_inv
  ldi c, eh2_ret5
  jmp do_call
eh2_ret5:
  jmp do_return
eh2_rotate:
  ldi a, 57
  ldi b, cmd_rotate
  ldi c, eh2_ret6
  jmp do_call
eh2_ret6:
  jmp do_return

.bank MK61_BANK_63
map_key:
  ld a, data_addr
  ldi b, 0x41
  cmp a, b
  jc mk_no_lat_upper
  ldi b, 0x5B
  cmp a, b
  jnc mk_no_lat_upper
  ldi b, 0x20
  add a, b
mk_no_lat_upper:
  ldi b, 0xC0
  cmp a, b
  jnc mk_cyr
  ldi b, key_table_ascii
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
mk_cyr:
  ldi a, 64
  ldi b, map_key_cyr
  ldi c, mk_ret_cyr
  jmp do_call
mk_ret_cyr:
  jmp do_return
key_table_ascii db 0x30,0x00,0x31,0x01,0x32,0x02,0x33,0x03,0x34,0x04,0x35,0x05,0x36,0x06,0x37,0x07,0x38,0x08,0x39,0x09,0x2E,0x0A,0x2C,0x0A,0x2B,0x0B,0x2D,0x0C,0x2A,0x0D,0x2F,0x0E,0x0A,0x0F,0x0D,0x0F,0x08,0x12,0x65,0x10,0x6E,0x11,0x7E,0x11,0x63,0x12,0x66,0x13,0x6B,0x14,0x73,0x15,0x68,0x16,0x78,0x17,0x70,0x18,0x67,0x19,0x74,0x1A,0x79,0x1B,0x5B,0x1C,0x5D,0x1D,0x61,0x1E,0xFF

.bank MK61_BANK_64
map_key_cyr:
  ld a, data_addr
  ldi b, key_table_cyr
mkc_loop:
  ld c, b
  ldi d, 0xFF
  cmp c, d
  jz mkc_not_found
  cmp a, c
  jz mkc_found
  inc b
  inc b
  jmp mkc_loop
mkc_found:
  inc b
  ld a, b
  st a, data_value
  jmp do_return
mkc_not_found:
  ldi a, 0xFF
  st a, data_value
  jmp do_return
key_table_cyr db 0xD3,0x10,0xF3,0x10,0xD2,0x11,0xF2,0x11,0xD1,0x12,0xF1,0x12,0xC0,0x13,0xE0,0x13,0xCB,0x14,0xEB,0x14,0xDB,0x15,0xFB,0x15,0xD0,0x16,0xF0,0x16,0xD7,0x17,0xF7,0x17,0xC7,0x18,0xE7,0x18,0xCF,0x19,0xEF,0x19,0xC5,0x1A,0xE5,0x1A,0xCD,0x1B,0xED,0x1B,0xD5,0x1C,0xF5,0x1C,0xDA,0x1D,0xFA,0x1D,0xD4,0x1E,0xF4,0x1E,0xFF

.bank MK61_BANK_65
reg_set_addr:
  ld a, reg_idx
  mov b, a
  shl b
  shl a
  shl a
  add a, b
  ldi b, regmem
  add a, b
  st a, data_addr
  jmp do_return

reg_read6:
  ldi a, 6
  st a, reg_count
rr_loop:
  ldi a, 110
  ldi b, reg_read_stub
  ldi c, rr_ret
  jmp do_call
rr_ret:
  ld a, data_value
  ld b, ptr1
  st a, b
  ld a, ptr1
  inc a
  st a, ptr1
  ld a, data_addr
  inc a
  st a, data_addr
  ld a, reg_count
  dec a
  st a, reg_count
  test a
  jnz rr_loop
  jmp do_return

reg_write6:
  ldi a, 6
  st a, reg_count
rw_loop:
  ld b, ptr1
  ld a, b
  st a, data_value
  ld a, ptr1
  inc a
  st a, ptr1
  ldi a, 110
  ldi b, reg_write_stub
  ldi c, rw_ret
  jmp do_call
rw_ret:
  ld a, data_addr
  inc a
  st a, data_addr
  ld a, reg_count
  dec a
  st a, reg_count
  test a
  jnz rw_loop
  jmp do_return

.bank MK61_BANK_66
cmd_store:
  ld a, data_value
  ldi b, 0x0F
  and a, b
  st a, pending_base
  ldi a, 19
  ldi b, entry_finalize
  ldi c, regs_ret1
  jmp do_call
regs_ret1:
  ld a, pending_base
  st a, reg_idx
  ldi a, 65
  ldi b, reg_set_addr
  ldi c, regs_ret2
  jmp do_call
regs_ret2:
  ldi a, numX
  st a, ptr1
  ldi a, 65
  ldi b, reg_write6
  ldi c, regs_ret3
  jmp do_call
regs_ret3:
  jmp do_return


.bank MK61_BANK_67
cmd_recall:
  ld a, data_value
  ldi b, 0x0F
  and a, b
  st a, pending_base
  ldi a, 19
  ldi b, entry_finalize
  ldi c, regr_ret1
  jmp do_call
regr_ret1:
  ld a, status
  ldi b, ST_LIFT
  and a, b
  jz cr_no_lift
  ldi a, 6
  ldi b, lift_stack
  ldi c, regr_ret2
  jmp do_call
regr_ret2:
cr_no_lift:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, regr_ret3
  jmp do_call
regr_ret3:
  ld a, pending_base
  st a, reg_idx
  ldi a, 65
  ldi b, reg_set_addr
  ldi c, regr_ret4
  jmp do_call
regr_ret4:
  ldi a, numX
  st a, ptr1
  ldi a, 65
  ldi b, reg_read6
  ldi c, regr_ret5
  jmp do_call
regr_ret5:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_68
execute_high3:
  ld a, data_value
  ldi b, 0x40
  cmp a, b
  jc eh3_none
  ldi b, 0x4F
  cmp a, b
  jc eh3_store
  ldi b, 0x60
  cmp a, b
  jc eh3_none
  ldi b, 0x6F
  cmp a, b
  jc eh3_recall
  ldi b, 0x70
  cmp a, b
  jc eh3_none
  ldi b, 0xF0
  cmp a, b
  jc eh3_indirect
eh3_none:
  jmp do_return
eh3_store:
  ldi a, 66
  ldi b, cmd_store
  ldi c, eh3_ret1
  jmp do_call
eh3_ret1:
  jmp do_return
eh3_recall:
  ldi a, 67
  ldi b, cmd_recall
  ldi c, eh3_ret2
  jmp do_call
eh3_ret2:
  jmp do_return
eh3_indirect:
  ldi a, 90
  ldi b, execute_indirect
  ldi c, eh3_ret3
  jmp do_call
eh3_ret3:
  jmp do_return

.bank MK61_BANK_69
prog_read_pc:
  ld a, pc
  ldi b, progmem
  add a, b
  st a, data_addr
  ldi a, 111
  ldi b, prog_read_stub
  ldi c, prp_ret
  jmp do_call
prp_ret:
  jmp do_return

prog_write_pc:
  ld a, pc
  ldi b, progmem
  add a, b
  st a, data_addr
  ldi a, 111
  ldi b, prog_write_stub
  ldi c, pwp_ret
  jmp do_call
pwp_ret:
  jmp do_return

program_store_command:
  ld a, pc
  ldi b, 104
  cmp a, b
  jnc psc_ret
  inc a
  st a, pc
  ldi a, 69
  ldi b, prog_write_pc
  ldi c, psc_ret
  jmp do_call
psc_ret:
  jmp do_return

program_store_address:
  ld a, pc
  ldi b, 104
  cmp a, b
  jnc psa_ret
  inc a
  st a, pc
  ld a, prog_addr
  st a, data_value
  ldi a, 69
  ldi b, prog_write_pc
  ldi c, psa_ret
  jmp do_call
psa_ret:
  jmp do_return

prog_read_next:
  ld a, pc
  inc a
  ldi b, progmem
  add a, b
  st a, data_addr
  ldi a, 111
  ldi b, prog_read_stub
  ldi c, prn_ret
  jmp do_call
prn_ret:
  jmp do_return

.bank MK61_BANK_70
program_advance2:
  ld a, pc
  ldi b, 104
  cmp a, b
  jc pa2_inc2
  jmp do_return
pa2_inc2:
  inc a
  inc a
  ldi b, 104
  cmp a, b
  jc pa2_store
  ldi a, 104
pa2_store:
  st a, pc
  jmp do_return

decode_addr:
  ld a, data_value
  mov b, a
  shr a
  shr a
  shr a
  shr a
  ldi c, 0x0F
  cmp a, c
  jz da_100
  mov c, a
  shl a
  shl a
  shl a
  add a, c
  add a, c
  mov c, b
  ldi d, 0x0F
  and c, d
  add a, c
  st a, data_value
  jmp do_return
da_100:
  mov a, b
  ldi c, 0x0F
  and a, c
  ldi c, 100
  add a, c
  st a, data_value
  jmp do_return

.bank MK61_BANK_71
handle_special_key:
  ld a, data_value
  ldi b, 21
  cmp a, b
  jz hsk_run
  ldi b, 22
  cmp a, b
  jz hsk_home
  ldi b, 28
  cmp a, b
  jz hsk_stepleft
  ldi b, 29
  cmp a, b
  jz hsk_stepright
  jmp do_return
hsk_run:
  ld a, status
  ldi b, ST_MODE
  and a, b
  jz hsk_run_runmode
  ldi a, 0x50
  st a, data_value
  ldi a, 69
  ldi b, program_store_command
  ldi c, hsk_ret1
  jmp do_call
hsk_ret1:
  jmp do_return
hsk_run_runmode:
  ldi a, 74
  ldi b, run_program
  ldi c, hsk_ret_run
  jmp do_call
hsk_ret_run:
  jmp do_return
hsk_home:
  ld a, status
  ldi b, ST_MODE
  and a, b
  jz hsk_home_runmode
  ldi a, 0x52
  st a, data_value
  ldi a, 69
  ldi b, program_store_command
  ldi c, hsk_ret2
  jmp do_call
hsk_ret2:
  jmp do_return
hsk_home_runmode:
  clr a
  st a, pc
  jmp do_return
hsk_stepleft:
  ld a, pc
  test a
  jz hsk_done
  dec a
  st a, pc
  jmp do_return
hsk_stepright:
  ld a, status
  ldi b, ST_MODE
  and a, b
  jz hsk_stepright_runmode
  ld a, pc
  ldi b, 104
  cmp a, b
  jnc hsk_done
  inc a
  st a, pc
  jmp do_return
hsk_stepright_runmode:
  ldi a, 74
  ldi b, single_step
  ldi c, hsk_ret_step
  jmp do_call
hsk_ret_step:
  jmp do_return
hsk_done:
  jmp do_return

.bank MK61_BANK_72
complete_addr:
  ld a, status
  ldi b, ST_MODE
  and a, b
  jz ca_run
  ld a, data_addr
  st a, prog_addr
  ldi a, 69
  ldi b, program_store_address
  ldi c, ca_ret1
  jmp do_call
ca_ret1:
  jmp do_return
ca_run:
  ld a, data_addr
  st a, data_value
  ldi a, 70
  ldi b, decode_addr
  ldi c, ca_ret_dec
  jmp do_call
ca_ret_dec:
  ld a, data_value
  st a, addr_first
  ldi a, 94
  ldi b, interactive_flow
  ldi c, ca_ret_flow
  jmp do_call
ca_ret_flow:
  jmp do_return

.bank MK61_BANK_73
display_prg:
  ldi a, "P"
  st a, 0x3C
  ldi a, "R"
  st a, 0x3C
  ldi a, "G"
  st a, 0x3C
  ldi a, " "
  st a, 0x3C
  ld a, pc
  ldi b, 100
  cmp a, b
  jc dp_pc_small
  ldi a, "1"
  st a, 0x3C
  ld a, pc
  ldi b, 100
  sub a, b
  st a, data_value
  jmp dp_pc_print
dp_pc_small:
  ld a, pc
  st a, data_value
dp_pc_print:
  ldi a, 34
  ldi b, print_2digit
  ldi c, dp_ret1
  jmp do_call
dp_ret1:
  ldi a, " "
  st a, 0x3C
  ld a, pc
  ldi b, 105
  cmp a, b
  jc dp_read_code
  clr a
  st a, data_value
  jmp dp_code_ready
dp_read_code:
  ldi a, 69
  ldi b, prog_read_pc
  ldi c, dp_ret2
  jmp do_call
dp_ret2:
dp_code_ready:
  ld a, data_value
  st a, tmp
  ldi a, 2
  ldi b, print_hex
  ldi c, dp_ret3
  jmp do_call
dp_ret3:
  jmp do_return

.bank MK61_BANK_74
run_program:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jz rp_start
  ld a, status
  ldi b, ST_ERROR
  not b
  and a, b
  st a, status
  jmp do_return
rp_start:
  ldi a, 75
  ldi b, init_steps
  ldi c, rp_ret_init
  jmp do_call
rp_ret_init:
rp_loop:
  ldi a, 75
  ldi b, run_next
  ldi c, rp_ret_next
  jmp do_call
rp_ret_next:
  ld a, data_addr
  test a
  jnz rp_done
  ldi a, 93
  ldi b, dispatch_command
  ldi c, rp_ret_dispatch
  jmp do_call
rp_ret_dispatch:
  ld a, data_value
  test a
  jnz rp_done
  jmp rp_loop
rp_done:
  jmp do_return

single_step:
  ldi a, 75
  ldi b, init_steps
  ldi c, ss_ret_init
  jmp do_call
ss_ret_init:
  ldi a, 75
  ldi b, run_next
  ldi c, ss_ret_next
  jmp do_call
ss_ret_next:
  ld a, data_addr
  test a
  jnz ss_done
  ldi a, 93
  ldi b, dispatch_command
  ldi c, ss_ret_dispatch
  jmp do_call
ss_ret_dispatch:
ss_done:
  jmp do_return

.bank MK61_BANK_75
init_steps:
  ldi a, 0xFF
  st a, steps_lo
  st a, steps_hi
  jmp do_return
run_next:
  ld a, pc
  test a
  jnz rn_pc_nonzero
  ldi a, 1
  st a, pc
rn_pc_nonzero:
  ld a, pc
  ldi b, 105
  cmp a, b
  jc rn_pc_ok
  jmp rn_stop
rn_pc_ok:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jnz rn_stop
  ld a, steps_lo
  dec a
  st a, steps_lo
  test a
  jnz rn_step_ok
  ld a, steps_hi
  dec a
  st a, steps_hi
  test a
  jz rn_limit
rn_step_ok:
  ldi a, 69
  ldi b, prog_read_pc
  ldi c, rn_ret_fetch
  jmp do_call
rn_ret_fetch:
  ld a, data_value
  st a, pending_base
  ldi b, 0x0E
  cmp a, b
  jc rn_no_fin
  ld a, status
  ldi b, ST_ENTRY_ACTIVE
  and a, b
  jz rn_no_fin
  ldi a, 19
  ldi b, entry_finalize
  ldi c, rn_ret_fin
  jmp do_call
rn_ret_fin:
  ld a, pending_base
  st a, data_value
rn_no_fin:
  clr a
  st a, data_addr
  jmp do_return
rn_limit:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
rn_stop:
  ldi a, 1
  st a, data_addr
  jmp do_return
steps_lo db 0xFF
steps_hi db 0xFF

.bank MK61_BANK_76
flow_handler:
  ld a, data_value
  st a, pending_base
  ldi b, 0x50
  cmp a, b
  jz fh_rs
  ldi b, 0x52
  cmp a, b
  jz fh_ret
  ldi b, 0x54
  cmp a, b
  jz fh_nop
  ldi b, 0x55
  cmp a, b
  jz fh_nop
  ldi b, 0x56
  cmp a, b
  jz fh_nop
  ldi b, 0x5F
  cmp a, b
  jz fh_nop
  ldi a, 77
  ldi b, flow_two_byte
  ldi c, fh_ret_two
  jmp do_call
fh_ret_two:
  clr a
  st a, data_value
  jmp do_return
fh_rs:
  ld a, pc
  inc a
  st a, pc
  ldi a, 1
  st a, data_value
  jmp do_return
fh_ret:
  ldi a, 82
  ldi b, pop_return
  ldi c, fh_ret_pop
  jmp do_call
fh_ret_pop:
  ld a, data_value
  st a, pc
  clr a
  st a, data_value
  jmp do_return
fh_nop:
  ld a, pc
  inc a
  st a, pc
  clr a
  st a, data_value
  jmp do_return

.bank MK61_BANK_77
flow_two_byte:
  ld a, pc
  ldi b, 104
  cmp a, b
  jc ftb_read
  clr a
  st a, data_value
  jmp ftb_decode
ftb_read:
  ldi a, 69
  ldi b, prog_read_next
  ldi c, ftb_ret_read
  jmp do_call
ftb_ret_read:
ftb_decode:
  ldi a, 70
  ldi b, decode_addr
  ldi c, ftb_ret_decode
  jmp do_call
ftb_ret_decode:
  ld a, data_value
  st a, addr_first
  ld a, pc
  inc a
  inc a
  st a, pc
  ldi a, 78
  ldi b, flow_dispatch
  ldi c, ftb_ret_dispatch
  jmp do_call
ftb_ret_dispatch:
  jmp do_return

.bank MK61_BANK_78
flow_dispatch:
  ld a, pending_base
  ldi b, 0x51
  sub a, b
  ldi b, 14
  cmp a, b
  jnc fd_done
  ldi b, flow_table
  add a, b
  ld b, a
  jmp b
fd_done:
  jmp do_return
fd_goto:
  ld a, addr_first
  st a, pc
  jmp do_return
fd_pp:
  ld a, pc
  st a, data_value
  ldi a, 82
  ldi b, push_return
  ldi c, fd_ret_push
  jmp do_call
fd_ret_push:
  ld a, addr_first
  st a, pc
  jmp do_return
fd_cond:
  ldi a, 79
  ldi b, cond_dispatch
  ldi c, fd_ret_cond
  jmp do_call
fd_ret_cond:
  jmp do_return
fd_loop:
  ld a, pending_base
  ldi b, 0x58
  sub a, b
  ldi b, 6
  cmp a, b
  jnc fd_done
  ldi b, loop_map
  add b, a
  ld a, b
  st a, data_value
  ldi a, 80
  ldi b, decrement_reg_first
  ldi c, fd_ret_loop
  jmp do_call
fd_ret_loop:
  ld a, data_value
  test a
  jz fd_done
  ld a, addr_first
  st a, pc
  jmp do_return
flow_table db fd_goto, fd_done, fd_pp, fd_done, fd_done, fd_done, fd_cond, fd_loop, fd_cond, fd_loop, fd_loop, fd_cond, fd_loop, fd_cond
loop_map db 2,0,3,1,0,0

.bank MK61_BANK_79
cond_dispatch:
  ld a, pending_base
  ldi b, 0x57
  cmp a, b
  jz cond_xneq0
  ldi b, 0x59
  cmp a, b
  jz cond_xge0
  ldi b, 0x5C
  cmp a, b
  jz cond_xlt0
  ldi b, 0x5E
  cmp a, b
  jz cond_xeq0
  jmp do_return
cond_xneq0:
  ldi a, 79
  ldi b, x_zero
  ldi c, cx1_ret
  jmp do_call
cx1_ret:
  ld a, data_value
  test a
  jnz cx_done
  jmp cx_take
cond_xeq0:
  ldi a, 79
  ldi b, x_zero
  ldi c, cx2_ret
  jmp do_call
cx2_ret:
  ld a, data_value
  test a
  jz cx_done
  jmp cx_take
cond_xge0:
  ldi a, 79
  ldi b, x_zero
  ldi c, cx3_ret
  jmp do_call
cx3_ret:
  ld a, data_value
  test a
  jnz cx_take
  ld a, numX
  test a
  jz cx_take
  jmp cx_done
cond_xlt0:
  ldi a, 79
  ldi b, x_zero
  ldi c, cx4_ret
  jmp do_call
cx4_ret:
  ld a, data_value
  test a
  jnz cx_done
  ld a, numX
  test a
  jnz cx_take
  jmp cx_done
x_zero:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz xz_zero
  clr a
  st a, data_value
  jmp do_return
xz_zero:
  ldi a, 1
  st a, data_value
  jmp do_return
cx_take:
  ld a, addr_first
  st a, pc
cx_done:
  jmp do_return

.bank MK61_BANK_80
decrement_reg_first:
  ld a, data_value
  st a, dec_reg
  ldi a, 60
  ldi b, save_x
  ldi c, drf_ret1
  jmp do_call
drf_ret1:
  ldi a, 60
  ldi b, save_y
  ldi c, drf_ret2
  jmp do_call
drf_ret2:
  ld a, dec_reg
  st a, reg_idx
  ldi a, 65
  ldi b, reg_set_addr
  ldi c, drf_ret3
  jmp do_call
drf_ret3:
  ldi a, entry
  st a, ptr1
  ldi a, 65
  ldi b, reg_read6
  ldi c, drf_ret4
  jmp do_call
drf_ret4:
  ldi a, 1
  st a, temp
  clr a
  st a, temp+1
  ldi a, 0x10
  st a, temp+2
  clr a
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 13
  ldi b, align
  ldi c, drf_ret5
  jmp do_call
drf_ret5:
  ld a, dec_reg
  st a, pending_base
  ldi a, 81
  ldi b, decrement_reg_second
  ldi c, drf_ret6
  jmp do_call
drf_ret6:
  jmp do_return
dec_reg db 0

.bank MK61_BANK_81
decrement_reg_second:
  ld a, pending_base
  st a, reg_idx
  ldi a, 65
  ldi b, reg_set_addr
  ldi c, drs_ret1
  jmp do_call
drs_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, 65
  ldi b, reg_write6
  ldi c, drs_ret2
  jmp do_call
drs_ret2:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz drs_zero
  ldi a, 1
  st a, drs_nz
  jmp drs_restore
drs_zero:
  clr a
  st a, drs_nz
drs_restore:
  ldi a, 60
  ldi b, restore_y
  ldi c, drs_ret3
  jmp do_call
drs_ret3:
  ldi a, 60
  ldi b, restore_x
  ldi c, drs_ret4
  jmp do_call
drs_ret4:
  ld a, drs_nz
  st a, data_value
  jmp do_return
drs_nz db 0

.bank MK61_BANK_82
push_return:
  ld a, ret_sp
  ldi b, 5
  cmp a, b
  jc pr_push_append
  ld a, ret_stack+1
  st a, ret_stack
  ld a, ret_stack+2
  st a, ret_stack+1
  ld a, ret_stack+3
  st a, ret_stack+2
  ld a, ret_stack+4
  st a, ret_stack+3
  ld a, data_value
  st a, ret_stack+4
  jmp do_return
pr_push_append:
  ldi b, ret_stack
  ld a, ret_sp
  add b, a
  ld a, data_value
  st a, b
  ld a, ret_sp
  inc a
  st a, ret_sp
  jmp do_return
pop_return:
  ld a, ret_sp
  test a
  jz pop_empty
  dec a
  st a, ret_sp
  ldi b, ret_stack
  add b, a
  ld a, b
  st a, data_value
  jmp do_return
pop_empty:
  clr a
  st a, data_value
  jmp do_return
ret_sp db 0
ret_stack db 0,0,0,0,0

.bank MK61_BANK_83
mul_finish:
  ld a, entry
  ld b, temp
  xor a, b
  st a, mul_carry
  ld a, entry+1
  ld b, temp+1
  add a, b
  inc a
  ld b, prod
  ldi c, 0xF0
  and b, c
  jnz mf2_exp_ok
  dec a
mf2_exp_ok:
  st a, mul_rep
  ldi a, 84
  ldi b, mul_build_mant
  ldi c, mf2_ret_mant
  jmp do_call
mf2_ret_mant:
  ld a, mul_carry
  st a, temp
  ld a, mul_rep
  st a, temp+1
  ldi a, 10
  ldi b, normalize_temp
  ldi c, mf2_ret_norm
  jmp do_call
mf2_ret_norm:
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, mf2_ret_copy
  jmp do_call
mf2_ret_copy:
  jmp do_return

.bank MK61_BANK_84
mul_build_mant:
  ld a, prod
  ldi b, 0xF0
  and a, b
  jz mbm_shift
  ld a, prod
  st a, temp+2
  ld a, prod+1
  st a, temp+3
  ld a, prod+2
  st a, temp+4
  ld a, prod+3
  st a, temp+5
  jmp do_return
mbm_shift:
  ld a, prod
  shl a
  shl a
  shl a
  shl a
  ld b, prod+1
  shr b
  shr b
  shr b
  shr b
  or a, b
  st a, temp+2
  ld a, prod+1
  shl a
  shl a
  shl a
  shl a
  ld b, prod+2
  shr b
  shr b
  shr b
  shr b
  or a, b
  st a, temp+3
  ld a, prod+2
  shl a
  shl a
  shl a
  shl a
  ld b, prod+3
  shr b
  shr b
  shr b
  shr b
  or a, b
  st a, temp+4
  ld a, prod+3
  shl a
  shl a
  shl a
  shl a
  ld b, prod+4
  shr b
  shr b
  shr b
  shr b
  or a, b
  st a, temp+5
  jmp do_return

.bank MK61_BANK_85
number_to_index:
  ; input: 6-byte number in temp
  ; output: data_value = index 0..14, or ST_ERROR
  ld a, temp+2
  ld b, temp+3
  or a, b
  ld b, temp+4
  or a, b
  ld b, temp+5
  or a, b
  jnz nti_nonzero
  clr a
  st a, data_value
  jmp do_return
nti_nonzero:
  ld a, temp+1
  ldi b, 0x80
  and a, b
  jnz nti_small
  ld a, temp+1
  test a
  jz nti_e0
  ldi b, 1
  cmp a, b
  jz nti_e1
  jmp nti_error
nti_small:
  clr a
  st a, data_value
  jmp do_return
nti_e0:
  ld a, temp+2
  shr a
  shr a
  shr a
  shr a
  ld b, temp
  test b
  jz nti_store
  test a
  jz nti_store
  jmp nti_error
nti_store:
  st a, data_value
  jmp do_return
nti_e1:
  ld a, temp
  test a
  jnz nti_error
  ld a, temp+2
  shr a
  shr a
  shr a
  shr a
  mov b, a
  shl a
  shl a
  shl a
  add a, b
  add a, b
  ld b, temp+2
  ldi c, 0x0F
  and b, c
  add a, b
  ldi b, 14
  cmp a, b
  jc nti_store
  jz nti_store
  jmp nti_error
nti_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_86
small_int_to_temp:
  ; input data_value = value 0..14; writes 6-byte number to temp
  clr a
  st a, temp
  st a, temp+1
  st a, temp+2
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ld a, data_value
  test a
  jz sit_done
  ldi b, 10
  cmp a, b
  jc sit_one_digit
  ldi a, 1
  st a, temp+1
  ld a, data_value
  ldi b, 10
  sub a, b
  ldi b, 0x10
  add a, b
  st a, temp+2
  jmp sit_done
sit_one_digit:
  ld a, data_value
  shl a
  shl a
  shl a
  shl a
  st a, temp+2
sit_done:
  jmp do_return

write_reg_small:
  ; input pending_base = n, data_value = value
  ldi a, 86
  ldi b, small_int_to_temp
  ldi c, wrs_ret1
  jmp do_call
wrs_ret1:
  ld a, pending_base
  st a, reg_idx
  ldi a, 65
  ldi b, reg_set_addr
  ldi c, wrs_ret2
  jmp do_call
wrs_ret2:
  ldi a, temp
  st a, ptr1
  ldi a, 65
  ldi b, reg_write6
  ldi c, wrs_ret3
  jmp do_call
wrs_ret3:
  jmp do_return

.bank MK61_BANK_87
pointer_read:
  ; input data_value = n; output data_value = index or ST_ERROR
  ld a, data_value
  st a, reg_idx
  ldi a, 65
  ldi b, reg_set_addr
  ldi c, prd_ret1
  jmp do_call
prd_ret1:
  ldi a, temp
  st a, ptr1
  ldi a, 65
  ldi b, reg_read6
  ldi c, prd_ret2
  jmp do_call
prd_ret2:
  ldi a, 85
  ldi b, number_to_index
  ldi c, prd_ret3
  jmp do_call
prd_ret3:
  jmp do_return

.bank MK61_BANK_88
indirect_ptr:
  clr a
  st a, ptr_mode
  jmp ptr_common
branch_ptr:
  ldi a, 1
  st a, ptr_mode
ptr_common:
  ld a, data_value
  st a, ptr_n
  ldi a, 87
  ldi b, pointer_read
  ldi c, ptr_ret1
  jmp do_call
ptr_ret1:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jnz ptr_error
  ld a, data_value
  st a, ptr_v
  ld a, ptr_n
  ldi b, 4
  cmp a, b
  jc ptr_dec
  ldi b, 7
  cmp a, b
  jc ptr_inc
  ld a, ptr_mode
  test a
  jz ptr_ge7_simple
  ld a, ptr_v
  inc a
  st a, data_value
  jmp do_return
ptr_ge7_simple:
  ld a, ptr_v
  st a, data_value
  jmp do_return
ptr_dec:
  ld a, ptr_v
  test a
  jz ptr_dec_wrap
  dec a
  jmp ptr_dec_done
ptr_dec_wrap:
  ldi a, 14
ptr_dec_done:
  mov b, a
  ld c, ptr_mode
  test c
  jz ptr_setup_write
  ld b, ptr_v
  jmp ptr_setup_write
ptr_inc:
  ld a, ptr_v
  ldi b, 14
  cmp a, b
  jz ptr_inc_wrap
  inc a
  jmp ptr_inc_done
ptr_inc_wrap:
  clr a
ptr_inc_done:
  mov b, a
ptr_setup_write:
  st a, data_value
  mov a, b
  st a, ptr_target
  ld a, ptr_n
  st a, pending_base
  ldi a, 86
  ldi b, write_reg_small
  ldi c, ptr_ret2
  jmp do_call
ptr_ret2:
  ld a, ptr_target
  st a, data_value
  jmp do_return
ptr_error:
  jmp do_return
ptr_mode db 0
ptr_n db 0
ptr_v db 0
ptr_target db 0

.bank MK61_BANK_89
indirect_store_cmd:
  ld a, data_value
  ldi b, 0x0F
  and a, b
  st a, ind_n
  ldi a, 19
  ldi b, entry_finalize
  ldi c, isc_ret1
  jmp do_call
isc_ret1:
  ld a, ind_n
  st a, data_value
  ldi a, 88
  ldi b, indirect_ptr
  ldi c, isc_ret2
  jmp do_call
isc_ret2:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jnz isc_error
  ld a, data_value
  ldi b, 0x40
  or a, b
  st a, data_value
  ldi a, 66
  ldi b, cmd_store
  ldi c, isc_ret3
  jmp do_call
isc_ret3:
  jmp do_return
isc_error:
  jmp do_return
ind_n db 0

indirect_recall_cmd:
  ld a, data_value
  ldi b, 0x0F
  and a, b
  st a, irc_n
  ldi a, 19
  ldi b, entry_finalize
  ldi c, irc_ret1
  jmp do_call
irc_ret1:
  ld a, irc_n
  st a, data_value
  ldi a, 88
  ldi b, indirect_ptr
  ldi c, irc_ret2
  jmp do_call
irc_ret2:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jnz irc_error
  ld a, data_value
  ldi b, 0x60
  or a, b
  st a, data_value
  ldi a, 67
  ldi b, cmd_recall
  ldi c, irc_ret3
  jmp do_call
irc_ret3:
  jmp do_return
irc_error:
  jmp do_return
irc_n db 0

.bank MK61_BANK_90
execute_indirect:
  ld a, data_value
  st a, ei_cmd
  ldi b, 0xF0
  and a, b
  ldi b, 0xB0
  cmp a, b
  jz ei_store
  ldi b, 0xD0
  cmp a, b
  jz ei_recall
  ldi b, 0x70
  cmp a, b
  jz ei_flow
  ldi b, 0x80
  cmp a, b
  jz ei_flow
  ldi b, 0x90
  cmp a, b
  jz ei_flow
  ldi b, 0xA0
  cmp a, b
  jz ei_flow
  ldi b, 0xC0
  cmp a, b
  jz ei_flow
  ldi b, 0xE0
  cmp a, b
  jz ei_flow
  jmp do_return
ei_store:
  ld a, ei_cmd
  st a, data_value
  ldi a, 89
  ldi b, indirect_store_cmd
  ldi c, ei_ret1
  jmp do_call
ei_ret1:
  jmp do_return
ei_recall:
  ld a, ei_cmd
  st a, data_value
  ldi a, 89
  ldi b, indirect_recall_cmd
  ldi c, ei_ret2
  jmp do_call
ei_ret2:
  jmp do_return
ei_flow:
  ld a, ei_cmd
  st a, data_value
  ldi a, 91
  ldi b, indirect_flow_interactive
  ldi c, ei_ret3
  jmp do_call
ei_ret3:
  jmp do_return
ei_cmd db 0

.bank MK61_BANK_91
indirect_flow_program:
indirect_flow_interactive:
  ld a, data_value
  st a, if_cmd
  ldi b, 0xF0
  and a, b
  st a, if_base
  ld a, if_cmd
  ldi b, 0x0F
  and a, b
  st a, if_reg
  ld a, pc
  st a, if_pc
  ld a, if_base
  ldi b, 0xA0
  cmp a, b
  jz if_call
  ldi b, 0x80
  cmp a, b
  jz if_goto
  ld a, if_base
  st a, pending_base
  ldi a, 92
  ldi b, if_cond_eval
  ldi c, if_ret_cond
  jmp do_call
if_ret_cond:
  ld a, data_value
  test a
  jnz if_branch_common
  ld a, if_pc
  inc a
  st a, pc
  jmp do_return
if_call:
  ld a, if_pc
  inc a
  st a, data_value
  ldi a, 82
  ldi b, push_return
  ldi c, if_ret_push
  jmp do_call
if_ret_push:
if_goto:
if_branch_common:
  ld a, if_reg
  st a, data_value
  ldi a, 88
  ldi b, branch_ptr
  ldi c, if_ret_branch
  jmp do_call
if_ret_branch:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jnz if_done
  ld a, data_value
  st a, pc
if_done:
  jmp do_return
if_cmd db 0
if_base db 0
if_reg db 0
if_pc db 0

.bank MK61_BANK_92
if_cond_eval:
  ; input pending_base = base; output data_value = 0/1
  ldi a, 79
  ldi b, x_zero
  ldi c, ice_ret1
  jmp do_call
ice_ret1:
  ld a, data_value
  st a, ice_zero
  ld a, pending_base
  ldi b, 0x70
  cmp a, b
  jz ice_neq0
  ldi b, 0x90
  cmp a, b
  jz ice_ge0
  ldi b, 0xC0
  cmp a, b
  jz ice_lt0
  ldi b, 0xE0
  cmp a, b
  jz ice_eq0
  clr a
  st a, data_value
  jmp do_return
ice_neq0:
  ld a, ice_zero
  test a
  jnz ice_false
  jmp ice_true
ice_eq0:
  ld a, ice_zero
  test a
  jz ice_false
  jmp ice_true
ice_ge0:
  ld a, ice_zero
  test a
  jnz ice_true
  ld a, numX
  test a
  jz ice_true
  jmp ice_false
ice_lt0:
  ld a, ice_zero
  test a
  jnz ice_false
  ld a, numX
  test a
  jnz ice_true
  jmp ice_false
ice_true:
  ldi a, 1
  st a, data_value
  jmp do_return
ice_false:
  clr a
  st a, data_value
  jmp do_return
ice_zero db 0

.bank MK61_BANK_93
dispatch_command:
  ; input data_value = command; returns stop flag in data_value
  ld a, data_value
  st a, disp_cmd
  ldi b, 0xF0
  and a, b
  ldi b, 0x50
  cmp a, b
  jz disp_direct_flow
  ldi b, 0x70
  cmp a, b
  jc disp_normal
  ldi b, 0xB0
  cmp a, b
  jc disp_indirect_flow
  ldi b, 0xC0
  cmp a, b
  jz disp_indirect_flow
  ldi b, 0xE0
  cmp a, b
  jz disp_indirect_flow
  jmp disp_normal
disp_direct_flow:
  ld a, disp_cmd
  st a, data_value
  ldi a, 76
  ldi b, flow_handler
  ldi c, disp_ret_flow
  jmp do_call
disp_ret_flow:
  jmp do_return
disp_indirect_flow:
  ld a, disp_cmd
  st a, data_value
  ldi a, 91
  ldi b, indirect_flow_program
  ldi c, disp_ret_ind
  jmp do_call
disp_ret_ind:
  clr a
  st a, data_value
  jmp do_return
disp_normal:
  ld a, disp_cmd
  st a, data_value
  ldi a, 43
  ldi b, execute_command
  ldi c, disp_ret_norm
  jmp do_call
disp_ret_norm:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jnz disp_norm_done
  ld a, pc
  inc a
  st a, pc
disp_norm_done:
  clr a
  st a, data_value
  jmp do_return
disp_cmd db 0

.bank MK61_BANK_94
interactive_flow:
  ld a, pending_base
  ldi b, 0x51
  sub a, b
  ldi b, 14
  cmp a, b
  jnc ifl_done
  ldi b, ifl_table
  add a, b
  ld b, a
  jmp b
ifl_done:
  jmp do_return
ifl_goto:
  ld a, addr_first
  st a, pc
  jmp do_return
ifl_pp:
  ld a, pc
  inc a
  st a, data_value
  ldi a, 82
  ldi b, push_return
  ldi c, ifl_ret_push
  jmp do_call
ifl_ret_push:
  ld a, addr_first
  st a, pc
  jmp do_return
ifl_cond:
  ldi a, 79
  ldi b, cond_dispatch
  ldi c, ifl_ret_cond
  jmp do_call
ifl_ret_cond:
  jmp do_return
ifl_loop:
  ldi a, 95
  ldi b, interactive_loop
  ldi c, ifl_ret_loop
  jmp do_call
ifl_ret_loop:
  jmp do_return
ifl_table db ifl_goto, ifl_done, ifl_pp, ifl_done, ifl_done, ifl_done, ifl_cond, ifl_loop, ifl_cond, ifl_loop, ifl_loop, ifl_cond, ifl_loop, ifl_cond

.bank MK61_BANK_95
interactive_loop:
  ldi a, 96
  ldi b, save_entry_state
  ldi c, il_ret1
  jmp do_call
il_ret1:
  ld a, pending_base
  ldi b, 0x58
  sub a, b
  ldi b, 6
  cmp a, b
  jnc il_restore
  ldi b, if_loop_map
  add b, a
  ld a, b
  st a, data_value
  ldi a, 80
  ldi b, decrement_reg_first
  ldi c, il_ret2
  jmp do_call
il_ret2:
  ld a, data_value
  test a
  jz il_restore
  ld a, addr_first
  st a, pc
il_restore:
  ldi a, 96
  ldi b, restore_entry_state
  ldi c, il_ret3
  jmp do_call
il_ret3:
  jmp do_return
if_loop_map db 2,0,3,1,0,0

.bank MK61_BANK_96
save_entry_state:
  ld a, prod
  st a, ps0
  ld a, prod+1
  st a, ps1
  ld a, prod+2
  st a, ps2
  ld a, prod+3
  st a, ps3
  ld a, prod+4
  st a, ps4
  ld a, prod+5
  st a, ps5
  ld a, prod+6
  st a, ps6
  ld a, prod+7
  st a, ps7
  ld a, entry_exp
  st a, ps_exp
  ld a, entry_count_point
  st a, ps_cnt
  ld a, status
  ldi b, 0x7A
  and a, b
  st a, ps_st
  jmp do_return
restore_entry_state:
  ld a, ps0
  st a, prod
  ld a, ps1
  st a, prod+1
  ld a, ps2
  st a, prod+2
  ld a, ps3
  st a, prod+3
  ld a, ps4
  st a, prod+4
  ld a, ps5
  st a, prod+5
  ld a, ps6
  st a, prod+6
  ld a, ps7
  st a, prod+7
  ld a, ps_exp
  st a, entry_exp
  ld a, ps_cnt
  st a, entry_count_point
  ld a, status
  ldi b, 0x7A
  not b
  and a, b
  ld b, ps_st
  or a, b
  st a, status
  jmp do_return
ps0 db 0
ps1 db 0
ps2 db 0
ps3 db 0
ps4 db 0
ps5 db 0
ps6 db 0
ps7 db 0
ps_exp db 0
ps_cnt db 0
ps_st db 0

.bank MK61_BANK_97
entry_update_x:
  ld a, status
  st a, eu_saved
  ldi a, 19
  ldi b, entry_finalize
  ldi c, eu_ret1
  jmp do_call
eu_ret1:
  ld a, status
  ldi b, 0x7A
  not b
  and a, b
  st a, eu_work
  ld a, eu_saved
  ldi b, 0x7A
  and a, b
  ld b, eu_work
  or a, b
  st a, status
  jmp do_return
eu_saved db 0
eu_work db 0

.bank MK61_BANK_98
execute_scientific:
  ld a, data_value
  ldi b, 0x31
  cmp a, b
  jz es_abs
  ldi b, 0x32
  cmp a, b
  jz es_sign
  ldi b, 0x34
  cmp a, b
  jz es_int
  ldi b, 0x35
  cmp a, b
  jz es_frac
  ldi b, 0x36
  cmp a, b
  jz es_max
  ldi b, 0x27
  cmp a, b
  jz es_error
  ldi b, 0x28
  cmp a, b
  jz es_error
  ldi b, 0x29
  cmp a, b
  jz es_error
  ldi a, 149
  ldi b, execute_k_extra
  ldi c, es_ret6
  jmp do_call
es_ret6:
  jmp do_return
es_abs:
  ldi a, 99
  ldi b, k_abs
  ldi c, es_ret1
  jmp do_call
es_ret1:
  jmp do_return
es_sign:
  ldi a, 99
  ldi b, k_sign
  ldi c, es_ret2
  jmp do_call
es_ret2:
  jmp do_return
es_int:
  ldi a, 102
  ldi b, k_int
  ldi c, es_ret3
  jmp do_call
es_ret3:
  jmp do_return
es_frac:
  ldi a, 103
  ldi b, k_frac
  ldi c, es_ret4
  jmp do_call
es_ret4:
  jmp do_return
es_max:
  ldi a, 105
  ldi b, kmax
  ldi c, es_ret5
  jmp do_call
es_ret5:
  jmp do_return
es_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_99
unary_prologue:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, up_ret1
  jmp do_call
up_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, up_ret2
  jmp do_call
up_ret2:
  jmp do_return

k_abs:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, ka_ret1
  jmp do_call
ka_ret1:
  clr a
  st a, numX
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

k_sign:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, ks_ret1
  jmp do_call
ks_ret1:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz ks_nonzero
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
  jmp ks_finish
ks_nonzero:
  ld b, numX
  clr a
  st a, numX
  st a, numX+1
  ldi a, 0x10
  st a, numX+2
  clr a
  st a, numX+3
  st a, numX+4
  st a, numX+5
  test b
  jz ks_finish
  ldi a, 1
  st a, numX
ks_finish:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_100
execute_math:
  ld a, data_value
  ldi b, 0x20
  cmp a, b
  jz em_pi
  ldi b, 0x22
  cmp a, b
  jz em_square
  ldi b, 0x23
  cmp a, b
  jz em_inv
  ldi b, 0x25
  cmp a, b
  jz em_rotate
  ldi b, 0x21
  cmp a, b
  jz em_sqrt
  ld a, data_value
  ldi b, 0x15
  cmp a, b
  jc em_default_sci
  ldi b, 0x1F
  cmp a, b
  jc em_go_sci
  ldi b, 0x24
  cmp a, b
  jz em_go_sci
em_default_sci:
  ldi a, 98
  ldi b, execute_scientific
  ldi c, em_ret_sci
  jmp do_call
em_ret_sci:
  jmp do_return
em_go_sci:
  ldi a, 145
  ldi b, execute_sci
  ldi c, em_ret_sci2
  jmp do_call
em_ret_sci2:
  jmp do_return
em_pi:
  ldi a, 58
  ldi b, cmd_pi
  ldi c, em_ret1
  jmp do_call
em_ret1:
  jmp do_return
em_square:
  ldi a, 59
  ldi b, cmd_square
  ldi c, em_ret2
  jmp do_call
em_ret2:
  jmp do_return
em_inv:
  ldi a, 61
  ldi b, cmd_inv
  ldi c, em_ret3
  jmp do_call
em_ret3:
  jmp do_return
em_rotate:
  ldi a, 57
  ldi b, cmd_rotate
  ldi c, em_ret4
  jmp do_call
em_ret4:
  jmp do_return
em_sqrt:
  ldi a, 101
  ldi b, sqrt_main
  ldi c, em_ret5
  jmp do_call
em_ret5:
  jmp do_return

.bank MK61_BANK_101
sqrt_main:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, sqm_ret1
  jmp do_call
sqm_ret1:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz sqm_nonzero
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, sqm_ret_zero
  jmp do_call
sqm_ret_zero:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
sqm_nonzero:
  ld a, numX
  test a
  jnz sqm_negative
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, sqm_ret_copy
  jmp do_call
sqm_ret_copy:
  ldi a, 107
  ldi b, sqrt_compute
  ldi c, sqm_ret_comp
  jmp do_call
sqm_ret_comp:
  jmp do_return
sqm_negative:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_102
k_int:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, ki_ret1
  jmp do_call
ki_ret1:
  ld a, numX+1
  test a
  js ki_zero
  ldi b, 7
  cmp a, b
  jnc ki_keep
  ldi a, 7
  ld b, numX+1
  sub a, b
  st a, ki_f
  ldi a, numX+5
  st a, ki_ptr
ki_mask_loop:
  ld a, ki_f
  test a
  jz ki_keep
  ldi b, 2
  cmp a, b
  jc ki_mask_one
  ld a, ki_ptr
  mov b, a
  clr a
  st a, b
  ld a, ki_ptr
  dec a
  st a, ki_ptr
  ld a, ki_f
  dec a
  dec a
  st a, ki_f
  jmp ki_mask_loop
ki_mask_one:
  ld a, ki_ptr
  mov b, a
  ld a, b
  ldi c, 0xF0
  and a, c
  st a, b
  clr a
  st a, ki_f
  jmp ki_mask_loop
ki_zero:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
ki_keep:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
ki_f db 0
ki_ptr db 0

.bank MK61_BANK_103
k_frac:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, kf_ret1
  jmp do_call
kf_ret1:
  ld a, numX+1
  test a
  js kf_keep
  ldi b, 7
  cmp a, b
  jnc kf_zero
  inc a
  st a, kf_count
  ldi a, numX+2
  st a, ptr1
kf_shift_loop:
  ld a, kf_count
  test a
  jz kf_after_shift
  ldi a, 106
  ldi b, shift_left_nibble
  ldi c, kf_ret2
  jmp do_call
kf_ret2:
  ld a, kf_count
  dec a
  st a, kf_count
  jmp kf_shift_loop
kf_after_shift:
  ldi a, 0xFF
  st a, numX+1
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kf_ret3
  jmp do_call
kf_ret3:
  ldi a, 10
  ldi b, normalize_temp
  ldi c, kf_ret4
  jmp do_call
kf_ret4:
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kf_ret5
  jmp do_call
kf_ret5:
  jmp kf_keep
kf_zero:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
kf_keep:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
kf_count db 0

.bank MK61_BANK_104
compare_xy:
  ldi a, 60
  ldi b, save_x
  ldi c, kcp_ret1
  jmp do_call
kcp_ret1:
  ldi a, 60
  ldi b, save_y
  ldi c, kcp_ret2
  jmp do_call
kcp_ret2:
  ldi a, numY
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kcp_ret3
  jmp do_call
kcp_ret3:
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kcp_ret4
  jmp do_call
kcp_ret4:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, kcp_ret5
  jmp do_call
kcp_ret5:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz kcp_nz
  clr a
  st a, kcp_result
  jmp kcp_restore
kcp_nz:
  ld a, numX
  test a
  jnz kcp_x_greater
  ldi a, 0xFF
  st a, kcp_result
  jmp kcp_restore
kcp_x_greater:
  ldi a, 1
  st a, kcp_result
kcp_restore:
  ldi a, 60
  ldi b, restore_y
  ldi c, kcp_ret6
  jmp do_call
kcp_ret6:
  ldi a, 60
  ldi b, restore_x
  ldi c, kcp_ret7
  jmp do_call
kcp_ret7:
  ld a, kcp_result
  st a, data_value
  jmp do_return
kcp_result db 0

.bank MK61_BANK_105
kmax:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, kmx_ret1
  jmp do_call
kmx_ret1:
  ldi a, 104
  ldi b, compare_xy
  ldi c, kmx_ret2
  jmp do_call
kmx_ret2:
  ld a, data_value
  ldi b, 0xFF
  cmp a, b
  jnz kmx_keep
  ldi a, numY
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kmx_ret3
  jmp do_call
kmx_ret3:
kmx_keep:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_106
shift_left_nibble:
  ld a, ptr1
  ldi b, 3
  add a, b
  mov b, a
  clr d
  ldi c, 4
sln_loop:
  ld a, b
  st a, tmp
  shl a
  shl a
  shl a
  shl a
  or a, d
  st a, b
  ld a, tmp
  shr a
  shr a
  shr a
  shr a
  mov d, a
  dec b
  dec c
  jnz sln_loop
  jmp do_return

.bank MK61_BANK_107
sqrt_compute:
  ldi a, 60
  ldi b, save_y
  ldi c, sqc_ret1
  jmp do_call
sqc_ret1:
  ldi a, 113
  ldi b, save_z
  ldi c, sqc_ret2
  jmp do_call
sqc_ret2:
  ldi a, 113
  ldi b, save_t
  ldi c, sqc_ret3
  jmp do_call
sqc_ret3:
  ldi a, 108
  ldi b, sqrt_init
  ldi c, sqc_ret4
  jmp do_call
sqc_ret4:
  ldi a, 3
  st a, sqc_count
sqc_loop:
  ldi a, 109
  ldi b, sqrt_newton
  ldi c, sqc_ret5
  jmp do_call
sqc_ret5:
  ld a, sqc_count
  dec a
  st a, sqc_count
  jnz sqc_loop
  ldi a, 112
  ldi b, sqrt_correct
  ldi c, sqc_ret6
  jmp do_call
sqc_ret6:
  ldi a, 113
  ldi b, restore_t
  ldi c, sqc_ret7
  jmp do_call
sqc_ret7:
  ldi a, 113
  ldi b, restore_z
  ldi c, sqc_ret8
  jmp do_call
sqc_ret8:
  ldi a, 60
  ldi b, restore_y
  ldi c, sqc_ret9
  jmp do_call
sqc_ret9:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
sqc_count db 0

.bank MK61_BANK_108
sqrt_init:
  ld a, numX1+1
  ldi b, 1
  and a, b
  jnz sqi_odd
  ld a, numX1+1
  sar a
  st a, numX+1
  ld a, numX1+2
  shr a
  shr a
  shr a
  shr a
  dec a
  ldi b, sqrt_even_tab
  jmp sqi_lookup
sqi_odd:
  ld a, numX1+1
  dec a
  sar a
  st a, numX+1
  ld a, numX1+2
  shr a
  shr a
  shr a
  shr a
  dec a
  ldi b, sqrt_odd_tab
sqi_lookup:
  add b, a
  ld a, b
  st a, numX+2
  clr a
  st a, numX
  st a, numX+3
  st a, numX+4
  st a, numX+5
  jmp do_return
sqrt_even_tab db 0x10,0x14,0x17,0x20,0x22,0x24,0x26,0x28,0x30
sqrt_odd_tab db 0x31,0x44,0x54,0x63,0x70,0x77,0x83,0x89,0x94

.bank MK61_BANK_109
sqrt_newton:
  ldi a, numX
  st a, ptr1
  ldi a, sqn_ny
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, sqn_ret1
  jmp do_call
sqn_ret1:
  ldi a, 117
  ldi b, copy_x1_entry
  ldi c, sqn_ret2
  jmp do_call
sqn_ret2:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, sqn_ret3
  jmp do_call
sqn_ret3:
  ldi a, 45
  ldi b, div_main
  ldi c, sqn_ret4
  jmp do_call
sqn_ret4:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, sqn_ret5
  jmp do_call
sqn_ret5:
  ldi a, sqn_ny
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, sqn_ret6
  jmp do_call
sqn_ret6:
  ldi a, 13
  ldi b, align
  ldi c, sqn_ret7
  jmp do_call
sqn_ret7:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, sqn_ret8
  jmp do_call
sqn_ret8:
  clr a
  st a, temp
  st a, temp+1
  ldi a, 0x20
  st a, temp+2
  clr a
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 45
  ldi b, div_main
  ldi c, sqn_ret9
  jmp do_call
sqn_ret9:
  jmp do_return
sqn_ny db 0,0,0,0,0,0

.bank MK61_BANK_110
reg_read_stub:
  ld a, data_addr
  ld b, a
  st b, data_value
  jmp do_return
reg_write_stub:
  ld a, data_addr
  ld b, data_value
  st b, a
  jmp do_return
regmem db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

.bank MK61_BANK_111
prog_read_stub:
  ld a, data_addr
  ld b, a
  st b, data_value
  jmp do_return
prog_write_stub:
  ld a, data_addr
  ld b, data_value
  st b, a
  jmp do_return
progmem db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

.bank MK61_BANK_112
sqrt_correct:
  ldi a, 117
  ldi b, copy_numx_s
  ldi c, sqr_ret1
  jmp do_call
sqr_ret1:
  ldi a, 120
  ldi b, sqrt_adjust_s
  ldi c, sqr_ret1b
  jmp do_call
sqr_ret1b:
  ldi a, 114
  ldi b, sqrt_build_n
  ldi c, sqr_ret2
  jmp do_call
sqr_ret2:
sqr_down:
  ldi a, 118
  ldi b, sqrt_check
  ldi c, sqr_ret3
  jmp do_call
sqr_ret3:
  ld a, data_value
  ldi b, 1
  cmp a, b
  jnz sqr_up
  ldi a, 119
  ldi b, sqrt_dec_s
  ldi c, sqr_ret4
  jmp do_call
sqr_ret4:
  jmp sqr_down
sqr_up:
  ld a, sqrt_s
  ldi b, 0x99
  cmp a, b
  jnz sqr_do_inc
  ld a, sqrt_s+1
  cmp a, b
  jnz sqr_do_inc
  ld a, sqrt_s+2
  cmp a, b
  jnz sqr_do_inc
  ld a, sqrt_s+3
  cmp a, b
  jnz sqr_do_inc
  jmp sqr_finish
sqr_do_inc:
  ldi a, 119
  ldi b, sqrt_inc_s
  ldi c, sqr_ret5
  jmp do_call
sqr_ret5:
  ldi a, 118
  ldi b, sqrt_check
  ldi c, sqr_ret6
  jmp do_call
sqr_ret6:
  ld a, data_value
  ldi b, 1
  cmp a, b
  jnz sqr_up
  ldi a, 119
  ldi b, sqrt_dec_s
  ldi c, sqr_ret7
  jmp do_call
sqr_ret7:
sqr_finish:
  ldi a, 118
  ldi b, sqrt_finish
  ldi c, sqr_ret8
  jmp do_call
sqr_ret8:
  jmp do_return

.bank MK61_BANK_113
save_z:
  ld a, numZ
  st a, szt_z0
  ld a, numZ+1
  st a, szt_z1
  ld a, numZ+2
  st a, szt_z2
  ld a, numZ+3
  st a, szt_z3
  ld a, numZ+4
  st a, szt_z4
  ld a, numZ+5
  st a, szt_z5
  jmp do_return
restore_z:
  ld a, szt_z0
  st a, numZ
  ld a, szt_z1
  st a, numZ+1
  ld a, szt_z2
  st a, numZ+2
  ld a, szt_z3
  st a, numZ+3
  ld a, szt_z4
  st a, numZ+4
  ld a, szt_z5
  st a, numZ+5
  jmp do_return
save_t:
  ld a, numT
  st a, szt_t0
  ld a, numT+1
  st a, szt_t1
  ld a, numT+2
  st a, szt_t2
  ld a, numT+3
  st a, szt_t3
  ld a, numT+4
  st a, szt_t4
  ld a, numT+5
  st a, szt_t5
  jmp do_return
restore_t:
  ld a, szt_t0
  st a, numT
  ld a, szt_t1
  st a, numT+1
  ld a, szt_t2
  st a, numT+2
  ld a, szt_t3
  st a, numT+3
  ld a, szt_t4
  st a, numT+4
  ld a, szt_t5
  st a, numT+5
  jmp do_return
szt_z0 db 0
szt_z1 db 0
szt_z2 db 0
szt_z3 db 0
szt_z4 db 0
szt_z5 db 0
szt_t0 db 0
szt_t1 db 0
szt_t2 db 0
szt_t3 db 0
szt_t4 db 0
szt_t5 db 0

.bank MK61_BANK_114
sqrt_build_n:
  ld a, numX1+1
  ldi b, 1
  and a, b
  jnz sbn_odd
  ld a, numX1+2
  shr a
  shr a
  shr a
  shr a
  st a, sqrt_n
  ld a, numX1+2
  shl a
  shl a
  shl a
  shl a
  ld b, numX1+3
  shr b
  shr b
  shr b
  shr b
  or a, b
  st a, sqrt_n+1
  ld a, numX1+3
  shl a
  shl a
  shl a
  shl a
  ld b, numX1+4
  shr b
  shr b
  shr b
  shr b
  or a, b
  st a, sqrt_n+2
  ld a, numX1+4
  shl a
  shl a
  shl a
  shl a
  ld b, numX1+5
  shr b
  shr b
  shr b
  shr b
  or a, b
  st a, sqrt_n+3
  ld a, numX1+5
  shl a
  shl a
  shl a
  shl a
  st a, sqrt_n+4
  clr a
  st a, sqrt_n+5
  st a, sqrt_n+6
  st a, sqrt_n+7
  jmp do_return
sbn_odd:
  ld a, numX1+2
  st a, sqrt_n
  ld a, numX1+3
  st a, sqrt_n+1
  ld a, numX1+4
  st a, sqrt_n+2
  ld a, numX1+5
  st a, sqrt_n+3
  clr a
  st a, sqrt_n+4
  st a, sqrt_n+5
  st a, sqrt_n+6
  st a, sqrt_n+7
  jmp do_return

.bank MK61_BANK_115
sqrt_square:
  clr a
  st a, entry
  st a, entry+1
  ldi a, sqrt_s
  st a, ptr1
  ldi a, entry+2
  st a, ptr2
  ldi a, 117
  ldi b, copy4
  ldi c, sqs_ret1
  jmp do_call
sqs_ret1:
  clr a
  st a, temp
  st a, temp+1
  ldi a, sqrt_s
  st a, ptr1
  ldi a, temp+2
  st a, ptr2
  ldi a, 117
  ldi b, copy4
  ldi c, sqs_ret2
  jmp do_call
sqs_ret2:
  ldi a, 37
  ldi b, mul_main
  ldi c, sqs_ret3
  jmp do_call
sqs_ret3:
  jmp do_return

.bank MK61_BANK_116
sqrt_compare:
  ldi b, prod
  ldi c, sqrt_n
  ldi a, 8
  st a, scm_count
scm_loop:
  ld a, b
  mov d, a
  ld a, c
  cmp d, a
  jz scm_equal
  jc scm_less
  ldi a, 1
  st a, data_value
  jmp do_return
scm_less:
  clr a
  st a, data_value
  jmp do_return
scm_equal:
  inc b
  inc c
  ld a, scm_count
  dec a
  st a, scm_count
  test a
  jnz scm_loop
  ldi a, 2
  st a, data_value
  jmp do_return
scm_count db 0

.bank MK61_BANK_117
copy_x1_entry:
  ldi a, numX1
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ch_ret1
  jmp do_call
ch_ret1:
  jmp do_return
copy_numx_temp:
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ch_ret2
  jmp do_call
ch_ret2:
  jmp do_return
copy_numx_entry:
  ldi a, numX
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ch_ret3
  jmp do_call
ch_ret3:
  jmp do_return
copy_numx_x1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ch_ret4
  jmp do_call
ch_ret4:
  jmp do_return
copy4:
  ld a, ptr1
  ld b, ptr2
  ldi c, 4
ch_c4_loop:
  ld d, a
  st d, b
  inc a
  inc b
  dec c
  jnz ch_c4_loop
  jmp do_return
copy_numx_s:
  ldi a, numX+2
  st a, ptr1
  ldi a, sqrt_s
  st a, ptr2
  ldi a, 117
  ldi b, copy4
  ldi c, ch_ret5
  jmp do_call
ch_ret5:
  jmp do_return
copy_s_numx:
  ldi a, sqrt_s
  st a, ptr1
  ldi a, numX+2
  st a, ptr2
  ldi a, 117
  ldi b, copy4
  ldi c, ch_ret6
  jmp do_call
ch_ret6:
  jmp do_return

.bank MK61_BANK_118
sqrt_check:
  ldi a, 115
  ldi b, sqrt_square
  ldi c, sh2_ret1
  jmp do_call
sh2_ret1:
  ldi a, 116
  ldi b, sqrt_compare
  ldi c, sh2_ret2
  jmp do_call
sh2_ret2:
  jmp do_return
sqrt_finish:
  ldi a, 117
  ldi b, copy_s_numx
  ldi c, sh2_ret3
  jmp do_call
sh2_ret3:
  clr a
  st a, numX
  ld a, numX1+1
  ldi b, 1
  and a, b
  jnz sh2_odd
  ld a, numX1+1
  sar a
  st a, numX+1
  jmp do_return
sh2_odd:
  ld a, numX1+1
  dec a
  sar a
  st a, numX+1
  jmp do_return

.bank MK61_BANK_119
sqrt_load_s_entry:
  clr a
  st a, entry
  ldi a, 7
  st a, entry+1
  ldi a, sqrt_s
  st a, ptr1
  ldi a, entry+2
  st a, ptr2
  ldi a, 117
  ldi b, copy4
  ldi c, sid_ret0
  jmp do_call
sid_ret0:
  jmp do_return

sqrt_inc_s:
  ldi a, 119
  ldi b, sqrt_load_s_entry
  ldi c, sid_ret1
  jmp do_call
sid_ret1:
  clr a
  st a, temp
  st a, temp+1
  ldi a, 0x10
  st a, temp+2
  clr a
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 13
  ldi b, align
  ldi c, sid_ret2
  jmp do_call
sid_ret2:
  ldi a, 117
  ldi b, copy_numx_s
  ldi c, sid_ret3
  jmp do_call
sid_ret3:
  jmp do_return

sqrt_dec_s:
  ldi a, 119
  ldi b, sqrt_load_s_entry
  ldi c, sid_ret4
  jmp do_call
sid_ret4:
  ldi a, 1
  st a, temp
  clr a
  st a, temp+1
  ldi a, 0x10
  st a, temp+2
  clr a
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 13
  ldi b, align
  ldi c, sid_ret5
  jmp do_call
sid_ret5:
  ldi a, 117
  ldi b, copy_numx_s
  ldi c, sid_ret6
  jmp do_call
sid_ret6:
  jmp do_return

.bank MK61_BANK_120
sqrt_adjust_s:
  ld a, numX1+1
  ldi b, 1
  and a, b
  jnz saj_odd
  ld a, numX1+1
  sar a
  jmp saj_compare
saj_odd:
  ld a, numX1+1
  dec a
  sar a
saj_compare:
  st a, saj_er
  ld a, numX+1
  ld b, saj_er
  cmp a, b
  jz saj_done
  js saj_min
  ldi a, 0x99
  st a, sqrt_s
  st a, sqrt_s+1
  st a, sqrt_s+2
  st a, sqrt_s+3
  jmp saj_done
saj_min:
  ldi a, 0x10
  st a, sqrt_s
  clr a
  st a, sqrt_s+1
  st a, sqrt_s+2
  st a, sqrt_s+3
saj_done:
  jmp do_return
saj_er db 0

.bank MK61_BANK_121
copy_numz_entry:
  ldi a, numZ
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c2_ret1
  jmp do_call
c2_ret1:
  jmp do_return
copy_numt_temp:
  ldi a, numT
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c2_ret2
  jmp do_call
c2_ret2:
  jmp do_return
copy_x1_temp:
  ldi a, numX1
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c2_ret3
  jmp do_call
c2_ret3:
  jmp do_return
copy_numx_numz:
  ldi a, numX
  st a, ptr1
  ldi a, numZ
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c2_ret4
  jmp do_call
c2_ret4:
  jmp do_return

.bank MK61_BANK_122
copy_numx_numt:
  ldi a, numX
  st a, ptr1
  ldi a, numT
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c3_ret1
  jmp do_call
c3_ret1:
  jmp do_return
copy_numt_entry:
  ldi a, numT
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c3_ret2
  jmp do_call
c3_ret2:
  jmp do_return
copy_numz_numx:
  ldi a, numZ
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c3_ret3
  jmp do_call
c3_ret3:
  jmp do_return
copy_x1_numx:
  ldi a, numX1
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c3_ret4
  jmp do_call
c3_ret4:
  jmp do_return

.bank MK61_BANK_123
load_one_entry:
  ldi b, cn_one
  ldi c, entry
  jmp cn_copy
load_one_temp:
  ldi b, cn_one
  ldi c, temp
  jmp cn_copy
load_two_entry:
  ldi b, cn_two
  ldi c, entry
  jmp cn_copy
load_two_temp:
  ldi b, cn_two
  ldi c, temp
  jmp cn_copy
load_ln10_entry:
  ldi b, cn_ln10
  ldi c, entry
  jmp cn_copy
load_ln10_temp:
  ldi b, cn_ln10
  ldi c, temp
  jmp cn_copy
load_const_entry:
  ld b, const_ptr
  ldi c, entry
  jmp cn_copy
load_const_temp:
  ld b, const_ptr
  ldi c, temp
  jmp cn_copy
cn_copy:
  ldi d, 6
cn_copy_loop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz cn_copy_loop
  jmp do_return
cn_one db 0,0,0x10,0,0,0
cn_two db 0,0,0x20,0,0,0
cn_ln10 db 0,0,0x23,0x02,0x58,0x51
cn_three db 0,0,0x30,0,0,0
cn_forty db 0,1,0x40,0,0,0
cn_sixty db 0,1,0x60,0,0,0
cn_hundred db 0,2,0x10,0,0,0
cn_ten db 0,1,0x10,0,0,0
cn_rnd db 0,0xFF,0x40,0x40,0x67,0x00

.bank MK61_BANK_124
gl_eval:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, gse_ret1
  jmp do_call
gse_ret1:
  ldi a, 125
  ldi b, gl_make_dy
  ldi c, gse_ret2
  jmp do_call
gse_ret2:
  ldi a, 125
  ldi b, gl_make_y0
  ldi c, gse_ret3
  jmp do_call
gse_ret3:
  ldi a, 124
  ldi b, gl_init_y
  ldi c, gse_ret4
  jmp do_call
gse_ret4:
  ldi a, 126
  ldi b, gl_driver
  ldi c, gse_ret5
  jmp do_call
gse_ret5:
  jmp do_return
gl_init_y:
  ldi a, 122
  ldi b, copy_numz_numx
  ldi c, gse_ret6
  jmp do_call
gse_ret6:
  ld a, numX+1
  inc a
  st a, numX+1
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, gse_ret7
  jmp do_call
gse_ret7:
  ldi a, 121
  ldi b, copy_numt_temp
  ldi c, gse_ret8
  jmp do_call
gse_ret8:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, gse_ret9
  jmp do_call
gse_ret9:
  jmp do_return

.bank MK61_BANK_125
gl_make_dy:
  ldi a, 123
  ldi b, load_two_entry
  ldi c, gdv_ret1
  jmp do_call
gdv_ret1:
  ldi a, 121
  ldi b, copy_x1_temp
  ldi c, gdv_ret2
  jmp do_call
gdv_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, gdv_ret3
  jmp do_call
gdv_ret3:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, gdv_ret4
  jmp do_call
gdv_ret4:
  jmp do_return
gl_make_y0:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, gdv_ret5
  jmp do_call
gdv_ret5:
  ldi a, 121
  ldi b, copy_x1_temp
  ldi c, gdv_ret6
  jmp do_call
gdv_ret6:
  ldi a, 45
  ldi b, div_main
  ldi c, gdv_ret7
  jmp do_call
gdv_ret7:
  ldi a, 122
  ldi b, copy_numx_numt
  ldi c, gdv_ret8
  jmp do_call
gdv_ret8:
  jmp do_return

.bank MK61_BANK_126
gl_driver:
  ldi a, 9
  st a, gdr_k
gdr_loop:
  ld a, gdr_k
  st a, data_value
  ldi a, 127
  ldi b, gl_stage_a
  ldi c, gdr_ret1
  jmp do_call
gdr_ret1:
  ld a, gdr_k
  st a, data_value
  ldi a, 128
  ldi b, gl_stage_b
  ldi c, gdr_ret2
  jmp do_call
gdr_ret2:
  ldi a, 129
  ldi b, gl_stage_c
  ldi c, gdr_ret3
  jmp do_call
gdr_ret3:
  ld a, gdr_k
  dec a
  st a, gdr_k
  jnz gdr_loop
  jmp do_return
gdr_k db 0

.bank MK61_BANK_127
gl_stage_a:
  ld a, gl_param
  ldi b, 0x10
  and a, b
  jnz gsa_p1
  clr a
  st a, entry
  st a, entry+1
  ldi a, 0x10
  st a, entry+2
  clr a
  st a, entry+3
  st a, entry+4
  st a, entry+5
  jmp gsa_div
gsa_p1:
  ldi b, 9
  ld a, data_value
  sub b, a
  shl b
  ldi a, gsa_sq_tab
  add b, a
  ld a, b
  st a, entry+2
  inc b
  ld a, b
  st a, entry+1
  clr a
  st a, entry
  st a, entry+3
  st a, entry+4
  st a, entry+5
gsa_div:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, gsa_ret1
  jmp do_call
gsa_ret1:
  ldi a, 45
  ldi b, div_main
  ldi c, gsa_ret2
  jmp do_call
gsa_ret2:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, gsa_ret3
  jmp do_call
gsa_ret3:
  jmp do_return
gsa_sq_tab db 0x81,1, 0x64,1, 0x49,1, 0x36,1, 0x25,1, 0x16,1, 0x90,0, 0x40,0, 0x10,0

.bank MK61_BANK_128
gl_stage_b:
  ld a, data_value
  shl a
  shl a
  shl a
  shl a
  st a, temp+2
  clr a
  st a, temp
  st a, temp+1
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, gsb_ret1
  jmp do_call
gsb_ret1:
  ldi a, 37
  ldi b, mul_main
  ldi c, gsb_ret2
  jmp do_call
gsb_ret2:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, gsb_ret3
  jmp do_call
gsb_ret3:
  ldi a, 121
  ldi b, copy_numt_temp
  ldi c, gsb_ret4
  jmp do_call
gsb_ret4:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, gsb_ret5
  jmp do_call
gsb_ret5:
  jmp do_return

.bank MK61_BANK_129
gl_stage_c:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, gsc_ret1
  jmp do_call
gsc_ret1:
  ldi a, 121
  ldi b, copy_x1_temp
  ldi c, gsc_ret2
  jmp do_call
gsc_ret2:
  ld a, gl_param
  ldi b, 0x20
  and a, b
  jz gsc_noflip
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
gsc_noflip:
  ldi a, 13
  ldi b, align
  ldi c, gsc_ret3
  jmp do_call
gsc_ret3:
  jmp do_return

.bank MK61_BANK_130
sci_begin:
  ld a, spare
  st a, sb_spare
  ldi a, 60
  ldi b, save_y
  ldi c, sb_ret1
  jmp do_call
sb_ret1:
  ldi a, 113
  ldi b, save_z
  ldi c, sb_ret2
  jmp do_call
sb_ret2:
  ldi a, 113
  ldi b, save_t
  ldi c, sb_ret3
  jmp do_call
sb_ret3:
  ldi b, numX
  ldi c, sb_xsave
  ldi d, 6
sb_xloop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz sb_xloop
  jmp do_return
sci_end:
  ldi b, sb_xsave
  ldi c, numX1
  ldi d, 6
sb_eloop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz sb_eloop
  ldi a, 113
  ldi b, restore_t
  ldi c, sb_ret4
  jmp do_call
sb_ret4:
  ldi a, 113
  ldi b, restore_z
  ldi c, sb_ret5
  jmp do_call
sb_ret5:
  ldi a, 60
  ldi b, restore_y
  ldi c, sb_ret6
  jmp do_call
sb_ret6:
  ld a, sb_spare
  st a, spare
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
sb_xsave db 0,0,0,0,0,0
sb_spare db 0

.bank MK61_BANK_131
sci_make_int_temp:
  ld a, data_value
  test a
  jz smi_zero
  clr b
  test a
  jns smi_pos
  ldi b, 1
  neg a
smi_pos:
  st b, smi_sign
  ldi b, 0
smi_loop:
  ldi c, 10
  cmp a, c
  jc smi_done
  sub a, c
  inc b
  jmp smi_loop
smi_done:
  mov c, a
  test b
  jz smi_single
  shl b
  shl b
  shl b
  shl b
  or b, c
  ldi a, 1
  jmp smi_store
smi_single:
  shl c
  shl c
  shl c
  shl c
  mov b, c
  clr a
smi_store:
  mov d, a
  clr a
  st a, temp
  st a, temp+1
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ld a, smi_sign
  st a, temp
  mov a, d
  st a, temp+1
  mov a, b
  st a, temp+2
  jmp do_return
smi_zero:
  clr a
  st a, temp
  st a, temp+1
  st a, temp+2
  st a, temp+3
  st a, temp+4
  st a, temp+5
  jmp do_return
smi_sign db 0

.bank MK61_BANK_132
sci_floor:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz sfl_nonzero
  clr a
  st a, data_value
  jmp do_return
sfl_nonzero:
  ld a, numX+1
  test a
  js sfl_neg_exp
  test a
  jz sfl_e0
  ldi b, 1
  cmp a, b
  jz sfl_e1
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  clr a
  st a, data_value
  jmp do_return
sfl_neg_exp:
  ldi b, 0
  ldi a, 1
  jmp sfl_apply
sfl_e0:
  ld a, numX+2
  mov b, a
  shr b
  shr b
  shr b
  shr b
  ld a, numX+2
  ldi c, 0x0F
  and a, c
  ld c, numX+3
  or a, c
  ld c, numX+4
  or a, c
  ld c, numX+5
  or a, c
  jmp sfl_apply
sfl_e1:
  ld a, numX+2
  mov b, a
  shr b
  shr b
  shr b
  shr b
  ldi c, 0x0F
  and a, c
  mov c, b
  shl c
  shl c
  shl c
  shl b
  add b, c
  add b, a
  ld a, numX+3
  ld c, numX+4
  or a, c
  ld c, numX+5
  or a, c
sfl_apply:
  ld c, numX
  test c
  jz sfl_positive
  test a
  jz sfl_neg_noinc
  inc b
sfl_neg_noinc:
  mov a, b
  neg a
  st a, data_value
  jmp do_return
sfl_positive:
  mov a, b
  st a, data_value
  jmp do_return

.bank MK61_BANK_133
sci_scale_check:
  ld a, numX+1
  ld b, data_value
  add a, b
  st a, numX+1
  test a
  js ssc_neg
  ldi b, 100
  cmp a, b
  jc ssc_ok
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return
ssc_neg:
  ldi b, 0x9D
  cmp a, b
  jc ssc_zero
  jmp do_return
ssc_zero:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
ssc_ok:
  jmp do_return

.bank MK61_BANK_134
sci_m_minus_one:
  ldi a, 123
  ldi b, load_one_temp
  ldi c, so1_ret1
  jmp do_call
so1_ret1:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, so1_ret2
  jmp do_call
so1_ret2:
  ldi a, 13
  ldi b, align
  ldi c, so1_ret3
  jmp do_call
so1_ret3:
  jmp do_return
sci_m_plus_one:
  ldi a, 123
  ldi b, load_one_temp
  ldi c, so1_ret4
  jmp do_call
so1_ret4:
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, so1_ret5
  jmp do_call
so1_ret5:
  ldi a, 13
  ldi b, align
  ldi c, so1_ret6
  jmp do_call
so1_ret6:
  jmp do_return

.bank MK61_BANK_135
sci_div_x1_by_numx:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, so2_ret1
  jmp do_call
so2_ret1:
  ldi a, 117
  ldi b, copy_x1_entry
  ldi c, so2_ret2
  jmp do_call
so2_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, so2_ret3
  jmp do_call
so2_ret3:
  jmp do_return
sci_div_two_by_numx:
  ldi a, 123
  ldi b, load_two_entry
  ldi c, so2_ret4
  jmp do_call
so2_ret4:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, so2_ret5
  jmp do_call
so2_ret5:
  ldi a, 45
  ldi b, div_main
  ldi c, so2_ret6
  jmp do_call
so2_ret6:
  jmp do_return
sci_add_x1_to_numx:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, so2_ret7
  jmp do_call
so2_ret7:
  ldi a, 121
  ldi b, copy_x1_temp
  ldi c, so2_ret8
  jmp do_call
so2_ret8:
  ldi a, 13
  ldi b, align
  ldi c, so2_ret9
  jmp do_call
so2_ret9:
  jmp do_return

.bank MK61_BANK_136
ln_flow:
  ld a, numX+1
  st a, lnf_e
  ldi a, 142
  ldi b, sci_ln_compute
  ldi c, lnf_ret1
  jmp do_call
lnf_ret1:
  ld a, lnf_e
  st a, data_value
  ldi a, 137
  ldi b, ln_final
  ldi c, lnf_ret2
  jmp do_call
lnf_ret2:
  jmp do_return
lnf_e db 0

.bank MK61_BANK_137
ln_final:
  ld a, data_value
  test a
  jnz lnf_e_nonzero
  ld a, spare
  ldi b, 0x40
  and a, b
  jnz lnf_done
  ldi a, 122
  ldi b, copy_x1_numx
  ldi c, lnf_done
  jmp do_call
lnf_e_nonzero:
  ldi a, 131
  ldi b, sci_make_int_temp
  ldi c, lnf_ret3
  jmp do_call
lnf_ret3:
  ldi a, 123
  ldi b, load_ln10_entry
  ldi c, lnf_ret4
  jmp do_call
lnf_ret4:
  ldi a, 37
  ldi b, mul_main
  ldi c, lnf_ret5
  jmp do_call
lnf_ret5:
  ld a, spare
  ldi b, 0x40
  and a, b
  jnz lnf_done
  ldi a, 135
  ldi b, sci_add_x1_to_numx
  ldi c, lnf_ret6
  jmp do_call
lnf_ret6:
lnf_done:
  jmp do_return

.bank MK61_BANK_138
ln_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, lne_ret1
  jmp do_call
lne_ret1:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz lne_error
  ld a, numX
  test a
  jnz lne_error
  ldi a, 130
  ldi b, sci_begin
  ldi c, lne_ret2
  jmp do_call
lne_ret2:
  ldi a, 136
  ldi b, ln_flow
  ldi c, lne_ret3
  jmp do_call
lne_ret3:
  ldi a, 130
  ldi b, sci_end
  ldi c, lne_ret4
  jmp do_call
lne_ret4:
  jmp do_return
lne_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return
.bank MK61_BANK_139
lg_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, lge_ret1
  jmp do_call
lge_ret1:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz lge_error
  ld a, numX
  test a
  jnz lge_error
  ldi a, 130
  ldi b, sci_begin
  ldi c, lge_ret2
  jmp do_call
lge_ret2:
  ldi a, 136
  ldi b, ln_flow
  ldi c, lge_ret3
  jmp do_call
lge_ret3:
  ldi a, 123
  ldi b, load_ln10_temp
  ldi c, lge_ret4
  jmp do_call
lge_ret4:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, lge_ret5
  jmp do_call
lge_ret5:
  ldi a, 45
  ldi b, div_main
  ldi c, lge_ret6
  jmp do_call
lge_ret6:
  ldi a, 130
  ldi b, sci_end
  ldi c, lge_ret7
  jmp do_call
lge_ret7:
  jmp do_return
lge_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_140
sci_exp_reduce:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, etf_ret1
  jmp do_call
etf_ret1:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, etf_ret2
  jmp do_call
etf_ret2:
  ldi a, 123
  ldi b, load_ln10_temp
  ldi c, etf_ret3
  jmp do_call
etf_ret3:
  ldi a, 45
  ldi b, div_main
  ldi c, etf_ret4
  jmp do_call
etf_ret4:
  ldi a, 132
  ldi b, sci_floor
  ldi c, etf_ret5
  jmp do_call
etf_ret5:
  ld a, data_value
  st a, etf_n
  ldi a, 131
  ldi b, sci_make_int_temp
  ldi c, etf_ret6
  jmp do_call
etf_ret6:
  ldi a, 123
  ldi b, load_ln10_entry
  ldi c, etf_ret7
  jmp do_call
etf_ret7:
  ldi a, 37
  ldi b, mul_main
  ldi c, etf_ret8
  jmp do_call
etf_ret8:
  ldi a, 117
  ldi b, copy_x1_entry
  ldi c, etf_ret9
  jmp do_call
etf_ret9:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, etf_ret10
  jmp do_call
etf_ret10:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, etf_ret11
  jmp do_call
etf_ret11:
  ld a, etf_n
  st a, data_value
  jmp do_return
etf_n db 0

.bank MK61_BANK_141
sci_exp_post:
  ldi a, 123
  ldi b, load_one_temp
  ldi c, exp_ret1
  jmp do_call
exp_ret1:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, exp_ret2
  jmp do_call
exp_ret2:
  ldi a, 13
  ldi b, align
  ldi c, exp_ret3
  jmp do_call
exp_ret3:
  ldi a, 123
  ldi b, load_two_entry
  ldi c, exp_ret4
  jmp do_call
exp_ret4:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, exp_ret5
  jmp do_call
exp_ret5:
  ldi a, 45
  ldi b, div_main
  ldi c, exp_ret6
  jmp do_call
exp_ret6:
  ldi a, 123
  ldi b, load_one_temp
  ldi c, exp_ret7
  jmp do_call
exp_ret7:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, exp_ret8
  jmp do_call
exp_ret8:
  ldi a, 13
  ldi b, align
  ldi c, exp_ret9
  jmp do_call
exp_ret9:
  jmp do_return

.bank MK61_BANK_142
sci_ln_compute:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, slc_ret1
  jmp do_call
slc_ret1:
  clr a
  st a, numZ
  st a, numZ+1
  ldi a, 134
  ldi b, sci_m_minus_one
  ldi c, slc_ret2
  jmp do_call
slc_ret2:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, slc_ret3
  jmp do_call
slc_ret3:
  ldi a, 134
  ldi b, sci_m_plus_one
  ldi c, slc_ret4
  jmp do_call
slc_ret4:
  ldi a, 135
  ldi b, sci_div_x1_by_numx
  ldi c, slc_ret5
  jmp do_call
slc_ret5:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz slc_nonzero
  ldi a, 0x40
  st a, spare
  jmp do_return
slc_nonzero:
  ldi a, 0x30
  st a, spare
  ldi a, 124
  ldi b, gl_eval
  ldi c, slc_ret6
  jmp do_call
slc_ret6:
  ldi a, 135
  ldi b, sci_div_two_by_numx
  ldi c, slc_ret7
  jmp do_call
slc_ret7:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, slc_ret8
  jmp do_call
slc_ret8:
  clr a
  st a, spare
  jmp do_return

.bank MK61_BANK_143
sci_exp_compute:
  ldi a, 140
  ldi b, sci_exp_reduce
  ldi c, ecm_ret1
  jmp do_call
ecm_ret1:
  ld a, data_value
  st a, ecm_n
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz ecm_zero
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, ecm_ret2
  jmp do_call
ecm_ret2:
  ldi a, 123
  ldi b, load_two_temp
  ldi c, ecm_ret3
  jmp do_call
ecm_ret3:
  ldi a, 45
  ldi b, div_main
  ldi c, ecm_ret4
  jmp do_call
ecm_ret4:
  clr a
  st a, spare
  ldi a, 124
  ldi b, gl_eval
  ldi c, ecm_ret5
  jmp do_call
ecm_ret5:
  ldi a, 141
  ldi b, sci_exp_post
  ldi c, ecm_ret6
  jmp do_call
ecm_ret6:
  jmp ecm_scale
ecm_zero:
  clr a
  st a, numX
  st a, numX+1
  ldi a, 0x10
  st a, numX+2
  clr a
  st a, numX+3
  st a, numX+4
  st a, numX+5
ecm_scale:
  ld a, ecm_n
  st a, data_value
  ldi a, 133
  ldi b, sci_scale_check
  ldi c, ecm_ret7
  jmp do_call
ecm_ret7:
  jmp do_return
ecm_n db 0

.bank MK61_BANK_144
exp_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, exe_ret1
  jmp do_call
exe_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, exe_ret2
  jmp do_call
exe_ret2:
  ldi a, 143
  ldi b, sci_exp_compute
  ldi c, exe_ret3
  jmp do_call
exe_ret3:
  ldi a, 130
  ldi b, sci_end
  ldi c, exe_ret4
  jmp do_call
exe_ret4:
  jmp do_return
tenpow_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, tpe_ret1
  jmp do_call
tpe_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, tpe_ret2
  jmp do_call
tpe_ret2:
  ldi a, 123
  ldi b, load_ln10_temp
  ldi c, tpe_ret3
  jmp do_call
tpe_ret3:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, tpe_ret4
  jmp do_call
tpe_ret4:
  ldi a, 37
  ldi b, mul_main
  ldi c, tpe_ret5
  jmp do_call
tpe_ret5:
  ldi a, 143
  ldi b, sci_exp_compute
  ldi c, tpe_ret6
  jmp do_call
tpe_ret6:
  ldi a, 130
  ldi b, sci_end
  ldi c, tpe_ret7
  jmp do_call
tpe_ret7:
  jmp do_return

.bank MK61_BANK_145
execute_sci:
  ld a, data_value
  ldi b, 0x15
  cmp a, b
  jc exs_noop
  ldi b, 0x1F
  cmp a, b
  jc exs_in_range
  ldi b, 0x24
  cmp a, b
  jnz exs_noop
  ldi a, 10
  jmp exs_lookup
exs_in_range:
  ld a, data_value
  ldi b, 0x15
  sub a, b
exs_lookup:
  ldi b, exs_table
  add b, a
  ld a, b
  jmp a
exs_noop:
  jmp do_return
exs_tenpow:
  ldi a, 144
  ldi b, tenpow_entry
  ldi c, exs_ret1
  jmp do_call
exs_ret1:
  jmp do_return
exs_exp:
  ldi a, 144
  ldi b, exp_entry
  ldi c, exs_ret2
  jmp do_call
exs_ret2:
  jmp do_return
exs_lg:
  ldi a, 139
  ldi b, lg_entry
  ldi c, exs_ret3
  jmp do_call
exs_ret3:
  jmp do_return
exs_ln:
  ldi a, 138
  ldi b, ln_entry
  ldi c, exs_ret4
  jmp do_call
exs_ret4:
  jmp do_return
exs_pow:
  ldi a, 147
  ldi b, pow_entry
  ldi c, exs_ret5
  jmp do_call
exs_ret5:
  jmp do_return
exs_trig:
  ldi a, 172
  ldi b, trig_dispatch
  ldi c, exs_ret6
  jmp do_call
exs_ret6:
  jmp do_return
exs_table db exs_tenpow, exs_exp, exs_lg, exs_ln, exs_trig, exs_trig, exs_trig, exs_trig, exs_trig, exs_trig, exs_pow

.bank MK61_BANK_146
; call stack: 64 entries of 2 bytes (caller bank, return address)
stack_mem db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

.bank MK61_BANK_147
pow_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, pw_ret1
  jmp do_call
pw_ret1:
  ; X1 = old X (exponent), as for other binary operations
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, pw_ret2
  jmp do_call
pw_ret2:
  ; check base Y > 0: positive and non-zero
  ld a, numY+2
  ld b, numY+3
  or a, b
  ld b, numY+4
  or a, b
  ld b, numY+5
  or a, b
  jz pw_error
  ld a, numY
  test a
  jnz pw_error
  ; save exponent X in pow_xsave
  ldi a, numX
  st a, ptr1
  ldi a, pow_xsave
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, pw_ret3
  jmp do_call
pw_ret3:
  ldi a, 130
  ldi b, sci_begin
  ldi c, pw_ret4
  jmp do_call
pw_ret4:
  ; base Y -> numX
  ldi a, numY
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, pw_ret5
  jmp do_call
pw_ret5:
  ldi a, 136
  ldi b, ln_flow
  ldi c, pw_ret6
  jmp do_call
pw_ret6:
  ldi a, 148
  ldi b, pow_cont
  ldi c, pw_ret7
  jmp do_call
pw_ret7:
  jmp do_return
pw_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_148
pow_cont:
  ; exponent -> temp
  ldi a, pow_xsave
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, pc_ret1
  jmp do_call
pc_ret1:
  ; ln(Y) -> entry
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, pc_ret2
  jmp do_call
pc_ret2:
  ldi a, 37
  ldi b, mul_main
  ldi c, pc_ret3
  jmp do_call
pc_ret3:
  ldi a, 143
  ldi b, sci_exp_compute
  ldi c, pc_ret4
  jmp do_call
pc_ret4:
  ldi a, 130
  ldi b, sci_end
  ldi c, pc_ret5
  jmp do_call
pc_ret5:
  ldi a, 6
  ldi b, drop_stack
  ldi c, pc_ret6
  jmp do_call
pc_ret6:
  jmp do_return

.bank MK61_BANK_149
execute_k_extra:
  ld a, data_value
  ldi b, 0x26
  cmp a, b
  jc kx_done
  ldi b, 0x3C
  cmp a, b
  jnc kx_done
  ldi b, 0x26
  sub a, b
  st a, kx_idx
  ldi b, kx_banks
  add b, a
  ld a, b
  test a
  jz kx_done
  st a, kx_bank
  ld a, kx_idx
  ldi b, kx_addrs
  add b, a
  ld a, b
  st a, kx_addr
  ld a, kx_bank
  ld b, kx_addr
  ldi c, kx_ret
  jmp do_call
kx_ret:
  jmp do_return
kx_done:
  jmp do_return
kx_idx db 0
kx_bank db 0
kx_addr db 0
; index = code - 0x26, codes 0x26..0x3B
kx_banks db 151,0,0,0,157,0,0,0,0,0,153,0,0,152,0,0,0,161,162,163,164,166
kx_addrs db km_to_g,0,0,0,km_to_ch,0,0,0,0,0,kch_to_m,0,0,kg_to_m,0,0,0,kand,kor,kxor,knot,rnd_entry

.bank MK61_BANK_150
ks_save_x:
  ldi a, numX
  st a, ptr1
  ldi a, k_save
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ksx_ret
  jmp do_call
ksx_ret:
  jmp do_return

ks_load_x_entry:
  ldi a, k_save
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ksle_ret
  jmp do_call
ksle_ret:
  jmp do_return

ks_load_x_temp:
  ldi a, k_save
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kslt_ret
  jmp do_call
kslt_ret:
  jmp do_return

ks_restore_x1:
  ldi a, k_save
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ksrx_ret
  jmp do_call
ksrx_ret:
  jmp do_return

ks_frac_to_temp:
  ldi a, 103
  ldi b, k_frac
  ldi c, ksft_ret1
  jmp do_call
ksft_ret1:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, ksft_ret2
  jmp do_call
ksft_ret2:
  jmp do_return

ks_frac_to_ktmp:
  ldi a, 103
  ldi b, k_frac
  ldi c, ksfk_ret1
  jmp do_call
ksfk_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, k_tmp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ksfk_ret2
  jmp do_call
ksfk_ret2:
  jmp do_return

.bank MK61_BANK_151
; H.M -> H (0x26): result = X + 2*frac(X)/3
km_to_g:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, kmg_ret1
  jmp do_call
kmg_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, kmg_ret2
  jmp do_call
kmg_ret2:
  ldi a, 150
  ldi b, ks_save_x
  ldi c, kmg_ret3
  jmp do_call
kmg_ret3:
  ldi a, 150
  ldi b, ks_frac_to_temp
  ldi c, kmg_ret4
  jmp do_call
kmg_ret4:
  ldi a, 123
  ldi b, load_two_entry
  ldi c, kmg_ret5
  jmp do_call
kmg_ret5:
  ldi a, 37
  ldi b, mul_main
  ldi c, kmg_ret6
  jmp do_call
kmg_ret6:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, kmg_ret7
  jmp do_call
kmg_ret7:
  ldi a, cn_three
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, kmg_ret8
  jmp do_call
kmg_ret8:
  ldi a, 45
  ldi b, div_main
  ldi c, kmg_ret9
  jmp do_call
kmg_ret9:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, kmg_ret10
  jmp do_call
kmg_ret10:
  ldi a, 150
  ldi b, ks_load_x_entry
  ldi c, kmg_ret11
  jmp do_call
kmg_ret11:
  ldi a, 13
  ldi b, align
  ldi c, kmg_ret12
  jmp do_call
kmg_ret12:
  ldi a, 130
  ldi b, sci_end
  ldi c, kmg_ret13
  jmp do_call
kmg_ret13:
  jmp do_return

.bank MK61_BANK_152
; H -> H.M (0x33): result = X - 0.4*frac(X)
kg_to_m:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, kgh_ret1
  jmp do_call
kgh_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, kgh_ret2
  jmp do_call
kgh_ret2:
  ldi a, 150
  ldi b, ks_save_x
  ldi c, kgh_ret3
  jmp do_call
kgh_ret3:
  ldi a, 150
  ldi b, ks_frac_to_temp
  ldi c, kgh_ret4
  jmp do_call
kgh_ret4:
  ldi a, cn_forty
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_entry
  ldi c, kgh_ret5
  jmp do_call
kgh_ret5:
  ldi a, 37
  ldi b, mul_main
  ldi c, kgh_ret6
  jmp do_call
kgh_ret6:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, kgh_ret7
  jmp do_call
kgh_ret7:
  ldi a, cn_hundred
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, kgh_ret8
  jmp do_call
kgh_ret8:
  ldi a, 45
  ldi b, div_main
  ldi c, kgh_ret9
  jmp do_call
kgh_ret9:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, kgh_ret10
  jmp do_call
kgh_ret10:
  ldi a, 150
  ldi b, ks_load_x_entry
  ldi c, kgh_ret11
  jmp do_call
kgh_ret11:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, kgh_ret12
  jmp do_call
kgh_ret12:
  ldi a, 130
  ldi b, sci_end
  ldi c, kgh_ret13
  jmp do_call
kgh_ret13:
  jmp do_return

.bank MK61_BANK_153
; H -> H.M.S (0x30), part 1
kch_to_m:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, kcm_ret1
  jmp do_call
kcm_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, kcm_ret2
  jmp do_call
kcm_ret2:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, kcm_ret3
  jmp do_call
kcm_ret3:
  ldi a, 103
  ldi b, k_frac
  ldi c, kcm_ret4
  jmp do_call
kcm_ret4:
  ldi a, 122
  ldi b, copy_numx_numt
  ldi c, kcm_ret5
  jmp do_call
kcm_ret5:
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, kcm_ret6
  jmp do_call
kcm_ret6:
  ldi a, 121
  ldi b, copy_numt_temp
  ldi c, kcm_ret7
  jmp do_call
kcm_ret7:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, kcm_ret8
  jmp do_call
kcm_ret8:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, kcm_ret9
  jmp do_call
kcm_ret9:
  ldi a, 121
  ldi b, copy_numt_temp
  ldi c, kcm_ret10
  jmp do_call
kcm_ret10:
  ldi a, cn_sixty
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_entry
  ldi c, kcm_ret11
  jmp do_call
kcm_ret11:
  ldi a, 37
  ldi b, mul_main
  ldi c, kcm_ret12
  jmp do_call
kcm_ret12:
  ldi a, 122
  ldi b, copy_numx_numt
  ldi c, kcm_ret13
  jmp do_call
kcm_ret13:
  ldi a, 154
  ldi b, kch_part2
  ldi c, kcm_ret14
  jmp do_call
kcm_ret14:
  jmp do_return

.bank MK61_BANK_154
kch_part2:
  ldi a, 102
  ldi b, k_int
  ldi c, kcm2_ret1
  jmp do_call
kcm2_ret1:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, kcm2_ret2
  jmp do_call
kcm2_ret2:
  ldi a, 122
  ldi b, copy_numt_entry
  ldi c, kcm2_ret3
  jmp do_call
kcm2_ret3:
  ldi a, 121
  ldi b, copy_x1_temp
  ldi c, kcm2_ret4
  jmp do_call
kcm2_ret4:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, kcm2_ret5
  jmp do_call
kcm2_ret5:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, kcm2_ret6
  jmp do_call
kcm2_ret6:
  ldi a, cn_sixty
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_entry
  ldi c, kcm2_ret7
  jmp do_call
kcm2_ret7:
  ldi a, 37
  ldi b, mul_main
  ldi c, kcm2_ret8
  jmp do_call
kcm2_ret8:
  ldi a, 122
  ldi b, copy_numx_numt
  ldi c, kcm2_ret9
  jmp do_call
kcm2_ret9:
  ldi a, 155
  ldi b, kch_part3
  ldi c, kcm2_ret10
  jmp do_call
kcm2_ret10:
  jmp do_return

.bank MK61_BANK_155
kch_part3:
  ldi a, 117
  ldi b, copy_x1_entry
  ldi c, kcm3_ret1
  jmp do_call
kcm3_ret1:
  ldi a, cn_hundred
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, kcm3_ret2
  jmp do_call
kcm3_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, kcm3_ret3
  jmp do_call
kcm3_ret3:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, kcm3_ret4
  jmp do_call
kcm3_ret4:
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, kcm3_ret5
  jmp do_call
kcm3_ret5:
  ldi a, 13
  ldi b, align
  ldi c, kcm3_ret6
  jmp do_call
kcm3_ret6:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, kcm3_ret7
  jmp do_call
kcm3_ret7:
  ldi a, 156
  ldi b, kch_part4
  ldi c, kcm3_ret8
  jmp do_call
kcm3_ret8:
  jmp do_return

.bank MK61_BANK_156
kch_part4:
  ldi a, 122
  ldi b, copy_numt_entry
  ldi c, kcm4_ret1
  jmp do_call
kcm4_ret1:
  ldi a, cn_hundred
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, kcm4_ret2
  jmp do_call
kcm4_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, kcm4_ret3
  jmp do_call
kcm4_ret3:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, kcm4_ret4
  jmp do_call
kcm4_ret4:
  ldi a, cn_hundred
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, kcm4_ret5
  jmp do_call
kcm4_ret5:
  ldi a, 45
  ldi b, div_main
  ldi c, kcm4_ret6
  jmp do_call
kcm4_ret6:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, kcm4_ret7
  jmp do_call
kcm4_ret7:
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, kcm4_ret8
  jmp do_call
kcm4_ret8:
  ldi a, 13
  ldi b, align
  ldi c, kcm4_ret9
  jmp do_call
kcm4_ret9:
  ldi a, 130
  ldi b, sci_end
  ldi c, kcm4_ret10
  jmp do_call
kcm4_ret10:
  jmp do_return

.bank MK61_BANK_157
; H.M.S -> H (0x2A), part A
km_to_ch:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, kmc_ret1
  jmp do_call
kmc_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, kmc_ret2
  jmp do_call
kmc_ret2:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, kmc_ret3
  jmp do_call
kmc_ret3:
  ldi a, 103
  ldi b, k_frac
  ldi c, kmc_ret4
  jmp do_call
kmc_ret4:
  ldi a, 122
  ldi b, copy_numx_numt
  ldi c, kmc_ret5
  jmp do_call
kmc_ret5:
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, kmc_ret6
  jmp do_call
kmc_ret6:
  ldi a, 121
  ldi b, copy_numt_temp
  ldi c, kmc_ret7
  jmp do_call
kmc_ret7:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, kmc_ret8
  jmp do_call
kmc_ret8:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, kmc_ret9
  jmp do_call
kmc_ret9:
  ldi a, 121
  ldi b, copy_numt_temp
  ldi c, kmc_ret10
  jmp do_call
kmc_ret10:
  ldi a, cn_hundred
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_entry
  ldi c, kmc_ret11
  jmp do_call
kmc_ret11:
  ldi a, 37
  ldi b, mul_main
  ldi c, kmc_ret12
  jmp do_call
kmc_ret12:
  ldi a, 122
  ldi b, copy_numx_numt
  ldi c, kmc_ret13
  jmp do_call
kmc_ret13:
  ldi a, 158
  ldi b, kmc_part_b1
  ldi c, kmc_ret14
  jmp do_call
kmc_ret14:
  jmp do_return

.bank MK61_BANK_158
kmc_part_b1:
  ldi a, 102
  ldi b, k_int
  ldi c, kmcb1_ret1
  jmp do_call
kmcb1_ret1:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, kmcb1_ret2
  jmp do_call
kmcb1_ret2:
  ldi a, 122
  ldi b, copy_numt_entry
  ldi c, kmcb1_ret3
  jmp do_call
kmcb1_ret3:
  ldi a, 121
  ldi b, copy_x1_temp
  ldi c, kmcb1_ret4
  jmp do_call
kmcb1_ret4:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, kmcb1_ret5
  jmp do_call
kmcb1_ret5:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, kmcb1_ret6
  jmp do_call
kmcb1_ret6:
  ldi a, cn_hundred
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_entry
  ldi c, kmcb1_ret7
  jmp do_call
kmcb1_ret7:
  ldi a, 37
  ldi b, mul_main
  ldi c, kmcb1_ret8
  jmp do_call
kmcb1_ret8:
  ldi a, 122
  ldi b, copy_numx_numt
  ldi c, kmcb1_ret9
  jmp do_call
kmcb1_ret9:
  ldi a, 159
  ldi b, kmc_part_b2
  ldi c, kmcb1_ret10
  jmp do_call
kmcb1_ret10:
  jmp do_return

.bank MK61_BANK_159
kmc_part_b2:
  ldi a, 117
  ldi b, copy_x1_entry
  ldi c, kmcb2_ret1
  jmp do_call
kmcb2_ret1:
  ldi a, cn_sixty
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, kmcb2_ret2
  jmp do_call
kmcb2_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, kmcb2_ret3
  jmp do_call
kmcb2_ret3:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, kmcb2_ret4
  jmp do_call
kmcb2_ret4:
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, kmcb2_ret5
  jmp do_call
kmcb2_ret5:
  ldi a, 13
  ldi b, align
  ldi c, kmcb2_ret6
  jmp do_call
kmcb2_ret6:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, kmcb2_ret7
  jmp do_call
kmcb2_ret7:
  ldi a, 160
  ldi b, kmc_part_c
  ldi c, kmcb2_ret8
  jmp do_call
kmcb2_ret8:
  jmp do_return

.bank MK61_BANK_160
kmc_part_c:
  ldi a, 122
  ldi b, copy_numt_entry
  ldi c, kmcc_ret1
  jmp do_call
kmcc_ret1:
  ldi a, cn_sixty
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, kmcc_ret2
  jmp do_call
kmcc_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, kmcc_ret3
  jmp do_call
kmcc_ret3:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, kmcc_ret4
  jmp do_call
kmcc_ret4:
  ldi a, cn_sixty
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, kmcc_ret5
  jmp do_call
kmcc_ret5:
  ldi a, 45
  ldi b, div_main
  ldi c, kmcc_ret6
  jmp do_call
kmcc_ret6:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, kmcc_ret7
  jmp do_call
kmcc_ret7:
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, kmcc_ret8
  jmp do_call
kmcc_ret8:
  ldi a, 13
  ldi b, align
  ldi c, kmcc_ret9
  jmp do_call
kmcc_ret9:
  ldi a, 130
  ldi b, sci_end
  ldi c, kmcc_ret10
  jmp do_call
kmcc_ret10:
  jmp do_return

.bank MK61_BANK_161
kand:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, kand_ret1
  jmp do_call
kand_ret1:
  clr a
  st a, temp
  st a, temp+1
  ld a, numY+2
  ld b, numX+2
  and a, b
  ldi b, 0x0F
  and a, b
  ldi b, 0x80
  or a, b
  st a, temp+2
  ld a, numY+3
  ld b, numX+3
  and a, b
  st a, temp+3
  ld a, numY+4
  ld b, numX+4
  and a, b
  st a, temp+4
  ld a, numY+5
  ld b, numX+5
  and a, b
  st a, temp+5
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kand_ret2
  jmp do_call
kand_ret2:
  ldi a, 6
  ldi b, drop_stack
  ldi c, kand_ret3
  jmp do_call
kand_ret3:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_162
kor:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, kor_ret1
  jmp do_call
kor_ret1:
  clr a
  st a, temp
  st a, temp+1
  ld a, numY+2
  ld b, numX+2
  or a, b
  ldi b, 0x0F
  and a, b
  ldi b, 0x80
  or a, b
  st a, temp+2
  ld a, numY+3
  ld b, numX+3
  or a, b
  st a, temp+3
  ld a, numY+4
  ld b, numX+4
  or a, b
  st a, temp+4
  ld a, numY+5
  ld b, numX+5
  or a, b
  st a, temp+5
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kor_ret2
  jmp do_call
kor_ret2:
  ldi a, 6
  ldi b, drop_stack
  ldi c, kor_ret3
  jmp do_call
kor_ret3:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_163
kxor:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, kxor_ret1
  jmp do_call
kxor_ret1:
  clr a
  st a, temp
  st a, temp+1
  ld a, numY+2
  ld b, numX+2
  xor a, b
  ldi b, 0x0F
  and a, b
  ldi b, 0x80
  or a, b
  st a, temp+2
  ld a, numY+3
  ld b, numX+3
  xor a, b
  st a, temp+3
  ld a, numY+4
  ld b, numX+4
  xor a, b
  st a, temp+4
  ld a, numY+5
  ld b, numX+5
  xor a, b
  st a, temp+5
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kxor_ret2
  jmp do_call
kxor_ret2:
  ldi a, 6
  ldi b, drop_stack
  ldi c, kxor_ret3
  jmp do_call
kxor_ret3:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_164
knot:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, knot_ret1
  jmp do_call
knot_ret1:
  clr a
  st a, temp
  st a, temp+1
  ld a, numX+2
  not a
  ldi b, 0x0F
  and a, b
  ldi b, 0x80
  or a, b
  st a, temp+2
  ld a, numX+3
  not a
  st a, temp+3
  ld a, numX+4
  not a
  st a, temp+4
  ld a, numX+5
  not a
  st a, temp+5
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, knot_ret2
  jmp do_call
knot_ret2:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_165
rnd_state db 0,0,0,0,0,0
rnd_load_entry:
  ldi b, rnd_state
  ldi c, entry
  ldi d, 6
rnd_le_loop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz rnd_le_loop
  jmp do_return
rnd_save_x:
  ldi b, numX
  ldi c, rnd_state
  ldi d, 6
rnd_sx_loop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz rnd_sx_loop
  jmp do_return
rnd_copy_y_temp:
  ldi b, numY
  ldi c, temp
  ldi d, 6
rnd_cy_loop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz rnd_cy_loop
  jmp do_return

.bank MK61_BANK_166
rnd_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, rnd_ret1
  jmp do_call
rnd_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, rnd_ret2
  jmp do_call
rnd_ret2:
  ld a, numX+5
  shr a
  shr a
  shr a
  shr a
  st a, rnd_x7
  ldi a, 165
  ldi b, rnd_load_entry
  ldi c, rnd_ret3
  jmp do_call
rnd_ret3:
  ldi a, 165
  ldi b, rnd_copy_y_temp
  ldi c, rnd_ret4
  jmp do_call
rnd_ret4:
  ldi a, 13
  ldi b, align
  ldi c, rnd_ret5
  jmp do_call
rnd_ret5:
  ld a, rnd_x7
  st a, data_value
  ldi a, 131
  ldi b, sci_make_int_temp
  ldi c, rnd_ret6
  jmp do_call
rnd_ret6:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, rnd_ret7
  jmp do_call
rnd_ret7:
  ldi a, 13
  ldi b, align
  ldi c, rnd_ret8
  jmp do_call
rnd_ret8:
  ldi a, 167
  ldi b, rnd_part2
  ldi c, rnd_ret9
  jmp do_call
rnd_ret9:
  jmp do_return
rnd_x7 db 0

.bank MK61_BANK_167
rnd_part2:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, rnd2_ret1
  jmp do_call
rnd2_ret1:
  ldi a, cn_ten
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_entry
  ldi c, rnd2_ret2
  jmp do_call
rnd2_ret2:
  ldi a, 37
  ldi b, mul_main
  ldi c, rnd2_ret3
  jmp do_call
rnd2_ret3:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, rnd2_ret4
  jmp do_call
rnd2_ret4:
  ldi a, cn_three
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, rnd2_ret5
  jmp do_call
rnd2_ret5:
  ldi a, 45
  ldi b, div_main
  ldi c, rnd2_ret6
  jmp do_call
rnd2_ret6:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, rnd2_ret7
  jmp do_call
rnd2_ret7:
  ldi a, cn_rnd
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, rnd2_ret8
  jmp do_call
rnd2_ret8:
  ldi a, 13
  ldi b, align
  ldi c, rnd2_ret9
  jmp do_call
rnd2_ret9:
  ldi a, 103
  ldi b, k_frac
  ldi c, rnd2_ret10
  jmp do_call
rnd2_ret10:
  clr a
  st a, numX
  ldi a, 165
  ldi b, rnd_save_x
  ldi c, rnd2_ret11
  jmp do_call
rnd2_ret11:
  ldi a, 130
  ldi b, sci_end
  ldi c, rnd2_ret12
  jmp do_call
rnd2_ret12:
  jmp do_return

.bank MK61_BANK_168
t_load_entry:
  ld b, const_ptr
  ldi c, entry
  ldi d, 6
t_le_loop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz t_le_loop
  jmp do_return
t_load_temp:
  ld b, const_ptr
  ldi c, temp
  ldi d, 6
t_lt_loop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz t_lt_loop
  jmp do_return
t_pi db 0,0,0x31,0x41,0x59,0x26
t_halfpi db 0,0,0x15,0x70,0x79,0x63
t_180 db 0,2,0x18,0,0,0
t_200 db 0,2,0x20,0,0,0
t_half db 0,0xFF,0x50,0,0,0
t_90 db 0,1,0x90,0,0,0
t_100 db 0,2,0x10,0,0,0
t_one db 0,0,0x10,0,0,0
t_load_numx:
  ld b, const_ptr
  ldi c, numX
  ldi d, 6
t_ln_loop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz t_ln_loop
  jmp do_return

.bank MK61_BANK_169
from_rad:
  ld a, status2
  ldi b, 3
  and a, b
  jz fr_done
  ldi b, 1
  cmp a, b
  jz fr_grad
  ldi a, t_180
  jmp fr_set
fr_grad:
  ldi a, t_200
fr_set:
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_entry
  ldi c, fr_ret1
  jmp do_call
fr_ret1:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, fr_ret2
  jmp do_call
fr_ret2:
  ldi a, 37
  ldi b, mul_main
  ldi c, fr_ret3
  jmp do_call
fr_ret3:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, fr_ret4
  jmp do_call
fr_ret4:
  ldi a, t_pi
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_temp
  ldi c, fr_ret5
  jmp do_call
fr_ret5:
  ldi a, 45
  ldi b, div_main
  ldi c, fr_ret6
  jmp do_call
fr_ret6:
fr_done:
  jmp do_return

.bank MK61_BANK_170
to_rad:
  ld a, status2
  ldi b, 3
  and a, b
  jz tr_done
  ldi b, 1
  cmp a, b
  jz tr_grad
  ldi a, t_180
  jmp tr_set
tr_grad:
  ldi a, t_200
tr_set:
  st a, const_ptr
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, tr_ret1
  jmp do_call
tr_ret1:
  ldi a, 168
  ldi b, t_load_temp
  ldi c, tr_ret2
  jmp do_call
tr_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, tr_ret3
  jmp do_call
tr_ret3:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, tr_ret4
  jmp do_call
tr_ret4:
  ldi a, t_pi
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_entry
  ldi c, tr_ret5
  jmp do_call
tr_ret5:
  ldi a, 37
  ldi b, mul_main
  ldi c, tr_ret6
  jmp do_call
tr_ret6:
tr_done:
  jmp do_return

.bank MK61_BANK_171
atan_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, atn_ret1
  jmp do_call
atn_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, atn_ret2
  jmp do_call
atn_ret2:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz atn_zero
  ldi a, 173
  ldi b, atan_eval
  ldi c, atn_ret3
  jmp do_call
atn_ret3:
  ldi a, 169
  ldi b, from_rad
  ldi c, atn_ret4
  jmp do_call
atn_ret4:
  jmp atn_end
atn_zero:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
atn_end:
  ldi a, 130
  ldi b, sci_end
  ldi c, atn_ret5
  jmp do_call
atn_ret5:
  jmp do_return

.bank MK61_BANK_172
trig_dispatch:
  ld a, data_value
  ldi b, 0x19
  cmp a, b
  jc td_done
  ldi b, 0x1F
  cmp a, b
  jnc td_done
  ldi b, 0x19
  sub a, b
  st a, td_idx
  ldi b, td_banks
  add b, a
  ld a, b
  test a
  jz td_done
  st a, td_bank
  ld a, td_idx
  ldi b, td_addrs
  add b, a
  ld a, b
  st a, td_addr
  ld a, td_bank
  ld b, td_addr
  ldi c, td_ret
  jmp do_call
td_ret:
  jmp do_return
td_done:
  jmp do_return
td_idx db 0
td_bank db 0
td_addr db 0
; index = code - 0x19: asin, acos, atan, sin, cos, tan
td_banks db 176,177,171,188,189,185
td_addrs db asin_entry,acos_entry,atan_entry,sin_entry,cos_entry,tan_entry

.bank MK61_BANK_173
atan_eval:
  ; nonzero input; |X| > 1?
  ld a, numX+1
  test a
  js ae_notbig
  jz ae_e0
  jmp ae_big
ae_e0:
  ld a, numX+2
  ldi b, 0x10
  cmp a, b
  jnz ae_big
  ld a, numX+3
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz ae_big
  jmp ae_notbig
ae_notbig:
  ldi a, 0x10
  st a, spare
  ldi a, 124
  ldi b, gl_eval
  ldi c, ae_ret1
  jmp do_call
ae_ret1:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, ae_ret2
  jmp do_call
ae_ret2:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, ae_ret3
  jmp do_call
ae_ret3:
  ldi a, 45
  ldi b, div_main
  ldi c, ae_ret4
  jmp do_call
ae_ret4:
  jmp do_return
ae_big:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, ae_ret5
  jmp do_call
ae_ret5:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, ae_ret6
  jmp do_call
ae_ret6:
  ldi a, 45
  ldi b, div_main
  ldi c, ae_ret7
  jmp do_call
ae_ret7:
  ldi a, 174
  ldi b, atan_big
  ldi c, ae_ret8
  jmp do_call
ae_ret8:
  jmp do_return

.bank MK61_BANK_174
atan_big:
  ldi a, 0x10
  st a, spare
  ldi a, 124
  ldi b, gl_eval
  ldi c, ab_ret1
  jmp do_call
ab_ret1:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, ab_ret2
  jmp do_call
ab_ret2:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, ab_ret3
  jmp do_call
ab_ret3:
  ldi a, 45
  ldi b, div_main
  ldi c, ab_ret4
  jmp do_call
ab_ret4:
  ld a, numX
  st a, ab_sign
  ldi a, t_halfpi
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_entry
  ldi c, ab_ret5
  jmp do_call
ab_ret5:
  ld a, ab_sign
  test a
  jz ab_ret6
  ld a, entry
  ldi b, 1
  xor a, b
  st a, entry
ab_ret6:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, ab_ret7
  jmp do_call
ab_ret7:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, ab_ret8
  jmp do_call
ab_ret8:
  jmp do_return
ab_sign db 0

.bank MK61_BANK_175
asin_core:
  ldi a, 150
  ldi b, ks_save_x
  ldi c, asc_ret1
  jmp do_call
asc_ret1:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, asc_ret2
  jmp do_call
asc_ret2:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, asc_ret3
  jmp do_call
asc_ret3:
  ldi a, 37
  ldi b, mul_main
  ldi c, asc_ret4
  jmp do_call
asc_ret4:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, asc_ret5
  jmp do_call
asc_ret5:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, asc_ret6
  jmp do_call
asc_ret6:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, asc_ret7
  jmp do_call
asc_ret7:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, asc_ret8
  jmp do_call
asc_ret8:
  ldi a, 181
  ldi b, sqrt_raw
  ldi c, asc_ret9
  jmp do_call
asc_ret9:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, asc_ret10
  jmp do_call
asc_ret10:
  ldi a, 150
  ldi b, ks_load_x_entry
  ldi c, asc_ret11
  jmp do_call
asc_ret11:
  ldi a, 45
  ldi b, div_main
  ldi c, asc_ret12
  jmp do_call
asc_ret12:
  ldi a, 173
  ldi b, atan_eval
  ldi c, asc_ret13
  jmp do_call
asc_ret13:
  jmp do_return

.bank MK61_BANK_176
asin_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, asn_ret1
  jmp do_call
asn_ret1:
  ldi a, 178
  ldi b, classify_unit
  ldi c, asn_ret2
  jmp do_call
asn_ret2:
  ld a, const_ptr
  ldi b, 1
  cmp a, b
  jz asn_error
  ldi a, 130
  ldi b, sci_begin
  ldi c, asn_ret3
  jmp do_call
asn_ret3:
  ld a, const_ptr
  test a
  jz asn_zero
  ldi b, 2
  cmp a, b
  jz asn_pos1
  ldi b, 3
  cmp a, b
  jz asn_neg1
  ldi a, 180
  ldi b, asin_interior
  ldi c, asn_end
  jmp do_call
asn_zero:
  ldi a, 178
  ldi b, zero_numx
  ldi c, asn_end
  jmp do_call
asn_pos1:
  ldi a, 179
  ldi b, load_halfpi_mode_numx
  ldi c, asn_end
  jmp do_call
asn_neg1:
  ldi a, 179
  ldi b, load_halfpi_mode_numx
  ldi c, asn_ret4
  jmp do_call
asn_ret4:
  ld a, numX
  ldi b, 1
  xor a, b
  st a, numX
  jmp asn_end
asn_end:
  ldi a, 130
  ldi b, sci_end
  ldi c, asn_ret5
  jmp do_call
asn_ret5:
  jmp do_return
asn_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_177
acos_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, acs_ret1
  jmp do_call
acs_ret1:
  ldi a, 178
  ldi b, classify_unit
  ldi c, acs_ret2
  jmp do_call
acs_ret2:
  ld a, const_ptr
  ldi b, 1
  cmp a, b
  jz acs_error
  ldi a, 130
  ldi b, sci_begin
  ldi c, acs_ret3
  jmp do_call
acs_ret3:
  ld a, const_ptr
  test a
  jz acs_zero
  ldi b, 2
  cmp a, b
  jz acs_pos1
  ldi b, 3
  cmp a, b
  jz acs_neg1
  ldi a, 180
  ldi b, acos_interior
  ldi c, acs_end
  jmp do_call
acs_zero:
  ldi a, 179
  ldi b, load_halfpi_mode_numx
  ldi c, acs_end
  jmp do_call
acs_pos1:
  ldi a, 178
  ldi b, zero_numx
  ldi c, acs_end
  jmp do_call
acs_neg1:
  ldi a, 179
  ldi b, load_pi_mode_numx
  ldi c, acs_end
  jmp do_call
acs_end:
  ldi a, 130
  ldi b, sci_end
  ldi c, acs_ret4
  jmp do_call
acs_ret4:
  jmp do_return
acs_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return

.bank MK61_BANK_178
classify_unit:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz cu_nonzero
  ldi a, 0
  st a, const_ptr
  jmp do_return
cu_nonzero:
  ld a, numX+1
  test a
  js cu_interior
  jz cu_e0
  ldi a, 1
  st a, const_ptr
  jmp do_return
cu_e0:
  ld a, numX+2
  ldi b, 0x10
  cmp a, b
  jnz cu_error
  ld a, numX+3
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz cu_error
  ld a, numX
  test a
  jnz cu_neg1
  ldi a, 2
  st a, const_ptr
  jmp do_return
cu_neg1:
  ldi a, 3
  st a, const_ptr
  jmp do_return
cu_interior:
  ldi a, 4
  st a, const_ptr
  jmp do_return
cu_error:
  ldi a, 1
  st a, const_ptr
  jmp do_return
zero_numx:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
  jmp do_return

.bank MK61_BANK_179
load_halfpi_mode_numx:
  ld a, status2
  ldi b, 3
  and a, b
  jz lh_rad
  ldi b, 1
  cmp a, b
  jz lh_grad
  ldi a, t_90
  jmp lh_set
lh_grad:
  ldi a, t_100
  jmp lh_set
lh_rad:
  ldi a, t_halfpi
lh_set:
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_numx
  ldi c, lh_ret
  jmp do_call
lh_ret:
  jmp do_return
load_pi_mode_numx:
  ld a, status2
  ldi b, 3
  and a, b
  jz lp_rad
  ldi b, 1
  cmp a, b
  jz lp_grad
  ldi a, t_180
  jmp lp_set
lp_grad:
  ldi a, t_200
  jmp lp_set
lp_rad:
  ldi a, t_pi
lp_set:
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_numx
  ldi c, lp_ret
  jmp do_call
lp_ret:
  jmp do_return

.bank MK61_BANK_180
asin_interior:
  ldi a, 175
  ldi b, asin_core
  ldi c, asi_ret1
  jmp do_call
asi_ret1:
  ldi a, 169
  ldi b, from_rad
  ldi c, asi_ret2
  jmp do_call
asi_ret2:
  jmp do_return
acos_interior:
  ldi a, 175
  ldi b, asin_core
  ldi c, aci_ret1
  jmp do_call
aci_ret1:
  ldi a, t_halfpi
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_entry
  ldi c, aci_ret2
  jmp do_call
aci_ret2:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, aci_ret3
  jmp do_call
aci_ret3:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, aci_ret4
  jmp do_call
aci_ret4:
  ldi a, 169
  ldi b, from_rad
  ldi c, aci_ret5
  jmp do_call
aci_ret5:
  jmp do_return

.bank MK61_BANK_181
sqrt_raw:
  ldi a, 108
  ldi b, sqrt_init
  ldi c, sraw_ret1
  jmp do_call
sraw_ret1:
  ldi a, 3
  st a, sraw_count
sraw_loop:
  ldi a, 109
  ldi b, sqrt_newton
  ldi c, sraw_ret2
  jmp do_call
sraw_ret2:
  ld a, sraw_count
  dec a
  st a, sraw_count
  jnz sraw_loop
  ldi a, 112
  ldi b, sqrt_correct
  ldi c, sraw_ret3
  jmp do_call
sraw_ret3:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
sraw_count db 0

.bank MK61_BANK_182
trig_reduce:
  ldi a, 150
  ldi b, ks_save_x
  ldi c, tr1_ret1
  jmp do_call
tr1_ret1:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, tr1_ret2
  jmp do_call
tr1_ret2:
  ldi a, t_pi
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_temp
  ldi c, tr1_ret3
  jmp do_call
tr1_ret3:
  ldi a, 45
  ldi b, div_main
  ldi c, tr1_ret4
  jmp do_call
tr1_ret4:
  ld a, numX
  st a, red_qneg
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, tr1_ret5
  jmp do_call
tr1_ret5:
  ldi a, t_half
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_temp
  ldi c, tr1_ret6
  jmp do_call
tr1_ret6:
  ld a, red_qneg
  test a
  jz tr1_ret7
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
tr1_ret7:
  ldi a, 13
  ldi b, align
  ldi c, tr1_ret8
  jmp do_call
tr1_ret8:
  ldi a, 102
  ldi b, k_int
  ldi c, tr1_ret9
  jmp do_call
tr1_ret9:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, tr1_ret10
  jmp do_call
tr1_ret10:
  ldi a, 183
  ldi b, trig_reduce2
  ldi c, tr1_ret11
  jmp do_call
tr1_ret11:
  jmp do_return
red_qneg db 0

.bank MK61_BANK_183
trig_reduce2:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, tr2_ret1
  jmp do_call
tr2_ret1:
  ldi a, t_pi
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_entry
  ldi c, tr2_ret2
  jmp do_call
tr2_ret2:
  ldi a, 37
  ldi b, mul_main
  ldi c, tr2_ret3
  jmp do_call
tr2_ret3:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, tr2_ret4
  jmp do_call
tr2_ret4:
  ldi a, 150
  ldi b, ks_load_x_entry
  ldi c, tr2_ret5
  jmp do_call
tr2_ret5:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, tr2_ret6
  jmp do_call
tr2_ret6:
  ld a, numX
  st a, const_ptr
  ldi a, 184
  ldi b, trig_reduce3
  ldi c, tr2_ret7
  jmp do_call
tr2_ret7:
  jmp do_return

.bank MK61_BANK_184
trig_reduce3:
  ldi a, 0
  st a, red_par
  ld a, numZ+1
  test a
  js tr3_done
  ldi b, 8
  cmp a, b
  jnc tr3_done
  mov c, a
  shr a
  ldi b, numZ+2
  add b, a
  ld a, b
  ldi b, 1
  and c, b
  test c
  jz tr3_high
  ldi b, 0x0F
  and a, b
  jmp tr3_par
tr3_high:
  shr a
  shr a
  shr a
  shr a
tr3_par:
  ldi b, 1
  and a, b
  st a, red_par
tr3_done:
  ld b, const_ptr
  ld a, red_par
  st a, const_ptr
  test b
  jz tr3_ret
  ld a, const_ptr
  ldi b, 2
  or a, b
  st a, const_ptr
  ; check |r| == 1.5707963
  ld a, numX+1
  test a
  jnz tr3_ret
  ld a, numX+2
  ldi b, 0x15
  cmp a, b
  jnz tr3_ret
  ld a, numX+3
  ldi b, 0x70
  cmp a, b
  jnz tr3_ret
  ld a, numX+4
  ldi b, 0x79
  cmp a, b
  jnz tr3_ret
  ld a, numX+5
  ldi b, 0x63
  cmp a, b
  jnz tr3_ret
  ld a, const_ptr
  ldi b, 4
  or a, b
  st a, const_ptr
tr3_ret:
  jmp do_return
red_par db 0

.bank MK61_BANK_185
tan_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, tan_ret1
  jmp do_call
tan_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, tan_ret2
  jmp do_call
tan_ret2:
  ldi a, 170
  ldi b, to_rad
  ldi c, tan_ret3
  jmp do_call
tan_ret3:
  ldi a, 182
  ldi b, trig_reduce
  ldi c, tan_ret4
  jmp do_call
tan_ret4:
  ; r==0 -> tan=0
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz tan_zero
  ld a, const_ptr
  ldi b, 4
  and a, b
  jnz tan_error
  ldi a, 0x20
  st a, spare
  ldi a, 124
  ldi b, gl_eval
  ldi c, tan_ret5
  jmp do_call
tan_ret5:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, tan_ret6
  jmp do_call
tan_ret6:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, tan_ret7
  jmp do_call
tan_ret7:
  ldi a, 45
  ldi b, div_main
  ldi c, tan_ret8
  jmp do_call
tan_ret8:
  jmp tan_end
tan_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp tan_end
tan_zero:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
tan_end:
  ldi a, 130
  ldi b, sci_end
  ldi c, tan_ret9
  jmp do_call
tan_ret9:
  jmp do_return

.bank MK61_BANK_186
MK61_DUMMY_186 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank MK61_BANK_187
MK61_DUMMY_187 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank MK61_BANK_188
sin_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, sin_ret1
  jmp do_call
sin_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, sin_ret2
  jmp do_call
sin_ret2:
  ldi a, 170
  ldi b, to_rad
  ldi c, sin_ret3
  jmp do_call
sin_ret3:
  ldi a, 182
  ldi b, trig_reduce
  ldi c, sin_ret4
  jmp do_call
sin_ret4:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz sin_zero_call
  ld a, const_ptr
  ldi b, 4
  and a, b
  jnz sin_half_call
  ldi a, 190
  ldi b, sin_post
  ldi c, sin_end
  jmp do_call
sin_half_call:
  ldi a, 192
  ldi b, sin_halfpi
  ldi c, sin_end
  jmp do_call
sin_zero_call:
  ldi a, 178
  ldi b, zero_numx
  ldi c, sin_end
  jmp do_call
sin_end:
  ldi a, 130
  ldi b, sci_end
  ldi c, sin_ret5
  jmp do_call
sin_ret5:
  jmp do_return

.bank MK61_BANK_189
cos_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cos_ret1
  jmp do_call
cos_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, cos_ret2
  jmp do_call
cos_ret2:
  ldi a, 170
  ldi b, to_rad
  ldi c, cos_ret3
  jmp do_call
cos_ret3:
  ldi a, 182
  ldi b, trig_reduce
  ldi c, cos_ret4
  jmp do_call
cos_ret4:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz cos_zero_call
  ld a, const_ptr
  ldi b, 4
  and a, b
  jnz cos_half_call
  ldi a, 191
  ldi b, cos_post
  ldi c, cos_end
  jmp do_call
cos_zero_call:
  ldi a, 192
  ldi b, cos_zero
  ldi c, cos_end
  jmp do_call
cos_half_call:
  ldi a, 178
  ldi b, zero_numx
  ldi c, cos_end
  jmp do_call
cos_end:
  ldi a, 130
  ldi b, sci_end
  ldi c, cos_ret5
  jmp do_call
cos_ret5:
  jmp do_return

.bank MK61_BANK_190
sin_post:
  ldi a, 0x20
  st a, spare
  ldi a, 124
  ldi b, gl_eval
  ldi c, sp_ret1
  jmp do_call
sp_ret1:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, sp_ret2
  jmp do_call
sp_ret2:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, sp_ret3
  jmp do_call
sp_ret3:
  ldi a, 37
  ldi b, mul_main
  ldi c, sp_ret4
  jmp do_call
sp_ret4:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, sp_ret5
  jmp do_call
sp_ret5:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, sp_ret6
  jmp do_call
sp_ret6:
  ldi a, 13
  ldi b, align
  ldi c, sp_ret7
  jmp do_call
sp_ret7:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, sp_ret8
  jmp do_call
sp_ret8:
  ldi a, 181
  ldi b, sqrt_raw
  ldi c, sp_ret9
  jmp do_call
sp_ret9:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, sp_ret10
  jmp do_call
sp_ret10:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, sp_ret11
  jmp do_call
sp_ret11:
  ldi a, 45
  ldi b, div_main
  ldi c, sp_ret12
  jmp do_call
sp_ret12:
  ld a, const_ptr
  ldi b, 1
  and a, b
  mov c, a
  ld a, const_ptr
  ldi b, 2
  and a, b
  shr a
  xor a, c
  test a
  jz sp_done
  ld a, numX
  ldi b, 1
  xor a, b
  st a, numX
sp_done:
  jmp do_return

.bank MK61_BANK_191
cos_post:
  ldi a, 0x20
  st a, spare
  ldi a, 124
  ldi b, gl_eval
  ldi c, cpost_ret1
  jmp do_call
cpost_ret1:
  ldi a, 150
  ldi b, ks_save_x
  ldi c, cpost_ret2
  jmp do_call
cpost_ret2:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, cpost_ret3
  jmp do_call
cpost_ret3:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, cpost_ret4
  jmp do_call
cpost_ret4:
  ldi a, 37
  ldi b, mul_main
  ldi c, cpost_ret5
  jmp do_call
cpost_ret5:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, cpost_ret6
  jmp do_call
cpost_ret6:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, cpost_ret7
  jmp do_call
cpost_ret7:
  ldi a, 13
  ldi b, align
  ldi c, cpost_ret8
  jmp do_call
cpost_ret8:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, cpost_ret9
  jmp do_call
cpost_ret9:
  ldi a, 181
  ldi b, sqrt_raw
  ldi c, cpost_ret10
  jmp do_call
cpost_ret10:
  ldi a, 193
  ldi b, cos_post2
  ldi c, cpost_ret11
  jmp do_call
cpost_ret11:
  jmp do_return

.bank MK61_BANK_192
sin_halfpi:
  ld a, const_ptr
  st a, sh_flags
  ldi a, t_one
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_numx
  ldi c, sh_ret1
  jmp do_call
sh_ret1:
  ld a, sh_flags
  ldi b, 1
  and a, b
  mov c, a
  ld a, sh_flags
  ldi b, 2
  and a, b
  shr a
  xor a, c
  test a
  jz sh_done
  ld a, numX
  ldi b, 1
  xor a, b
  st a, numX
sh_done:
  jmp do_return
cos_zero:
  ld a, const_ptr
  st a, cz_flags
  ldi a, t_one
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_numx
  ldi c, cz_ret1
  jmp do_call
cz_ret1:
  ld a, cz_flags
  ldi b, 1
  and a, b
  test a
  jz cz_done
  ld a, numX
  ldi b, 1
  xor a, b
  st a, numX
cz_done:
  jmp do_return
sh_flags db 0
cz_flags db 0

.bank MK61_BANK_193
cos_post2:
  ldi a, 150
  ldi b, ks_load_x_entry
  ldi c, cpost2_ret1
  jmp do_call
cpost2_ret1:
  clr a
  st a, entry
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, cpost2_ret2
  jmp do_call
cpost2_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, cpost2_ret3
  jmp do_call
cpost2_ret3:
  ld a, const_ptr
  ldi b, 1
  and a, b
  test a
  jz cpost2_done
  ld a, numX
  ldi b, 1
  xor a, b
  st a, numX
cpost2_done:
  jmp do_return

.bank MK61_BANK_194
display4:
  ld a, ptr1
  st a, d4_ptr1
  ld a, ptr2
  st a, d4_ptr2
  ldi a, 0x0C
  st a, 0x3C
  ld a, status
  ldi b, ST_MODE
  and a, b
  jnz d4_prg
  ld a, status
  st a, d4_status
  ldi a, 195
  ldi b, d4_save_x
  ldi c, d4_ret_savex
  jmp do_call
d4_ret_savex:
  ld a, status
  ldi b, ST_ERROR
  not b
  and a, b
  st a, status
  ldi a, numT
  st a, ptr1
  ldi a, 195
  ldi b, d4_print_reg
  ldi c, d4_ret_t
  jmp do_call
d4_ret_t:
  ldi a, numZ
  st a, ptr1
  ldi a, 195
  ldi b, d4_print_reg
  ldi c, d4_ret_z
  jmp do_call
d4_ret_z:
  ldi a, numY
  st a, ptr1
  ldi a, 195
  ldi b, d4_print_reg
  ldi c, d4_ret_y
  jmp do_call
d4_ret_y:
  ld a, d4_status
  st a, status
  ldi a, 195
  ldi b, d4_restore_x
  ldi c, d4_ret_restx
  jmp do_call
d4_ret_restx:
  ldi a, 195
  ldi b, d4_bottom
  ldi c, d4_ret_bottom
  jmp do_call
d4_ret_bottom:
  ld a, d4_ptr1
  st a, ptr1
  ld a, d4_ptr2
  st a, ptr2
  jmp do_return
d4_prg:
  ldi a, 198
  ldi b, display_prg12
  ldi c, d4_ret_prg
  jmp do_call
d4_ret_prg:
  ld a, d4_ptr1
  st a, ptr1
  ld a, d4_ptr2
  st a, ptr2
  jmp do_return
d4_status db 0
d4_ptr1 db 0
d4_ptr2 db 0

.bank MK61_BANK_195
d4_print_reg:
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, d4pp_ret1
  jmp do_call
d4pp_ret1:
  ldi a, 53
  ldi b, print_number
  ldi c, d4pp_ret2
  jmp do_call
d4pp_ret2:
  ldi a, 0x0A
  st a, 0x3C
  jmp do_return
d4_save_x:
  ldi a, numX
  st a, ptr1
  ldi a, pow_xsave
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, d4sx_ret
  jmp do_call
d4sx_ret:
  jmp do_return
d4_restore_x:
  ldi a, pow_xsave
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, d4rx_ret
  jmp do_call
d4rx_ret:
  jmp do_return
d4_bottom:
  ld a, status
  ldi b, ST_ENTRY_ACTIVE
  and a, b
  jnz d4b_entry
  ldi a, 53
  ldi b, print_number
  ldi c, d4b_ret1
  jmp do_call
d4b_ret1:
  jmp do_return
d4b_entry:
  ldi a, 35
  ldi b, print_entry
  ldi c, d4b_ret2
  jmp do_call
d4b_ret2:
  jmp do_return

.bank MK61_BANK_196
print_scientific12:
  clr a
  st a, data_value
  ld a, data_addr
  inc a
  ; 6 цифр + точка + два знака + порядок = максимум 11 символов:
  ; строка должна помещаться в терминал 12×4 без переноса.
  ldi b, 6
  cmp a, b
  jc ps12_count_ok
  ldi a, 6
ps12_count_ok:
  st a, ps12_count
  ; Первая цифра мантиссы.
  ldi a, 56
  ldi b, print_x_digit
  ldi c, ps12_ret_first
  jmp do_call
ps12_ret_first:
  ldi a, "."
  st a, 0x3C
  ld a, ps12_count
  dec a
  st a, ps12_count
  jz ps12_exponent
  ld a, data_value
  inc a
  st a, data_value
ps12_mant:
  ldi a, 56
  ldi b, print_x_digit
  ldi c, ps12_ret1
  jmp do_call
ps12_ret1:
  ld a, data_value
  inc a
  st a, data_value
  ld a, ps12_count
  dec a
  st a, ps12_count
  jnz ps12_mant
ps12_exponent:
  ld a, numX+1
  test a
  js ps12_neg
  ldi a, "+"
  st a, 0x3C
  ld a, numX+1
  jmp ps12_exp
ps12_neg:
  ldi a, "-"
  st a, 0x3C
  ld a, numX+1
  not a
  inc a
ps12_exp:
  st a, data_value
  ldi a, 34
  ldi b, print_2digit
  ldi c, ps12_ret2
  jmp do_call
ps12_ret2:
  jmp do_return
ps12_count db 0

.bank MK61_BANK_197
print_entry_compact:
  ld a, status
  ldi b, ST_ENTRY_NEG
  and a, b
  jz pec_pos
  ldi a, "-"
  st a, 0x3C
  jmp pec_sign_done
pec_pos:
  ldi a, " "
  st a, 0x3C
pec_sign_done:
  ld a, entry_count_point
  ldi b, ENTRY_COUNT_MASK
  and a, b
  ; Показываем не более 7 цифр мантиссы и в компактном вводе с порядком.
  ldi b, 7
  cmp a, b
  jc pec_count_ok
  ldi a, 7
pec_count_ok:
  mov c, a
  ldi b, prod
  test c
  jz pec_exp
pec_loop:
  ld a, b
  ldi d, 48
  add a, d
  st a, 0x3C
  inc b
  dec c
  test c
  jnz pec_loop
pec_exp:
  ld a, status
  ldi b, ST_ENTRY_EXPNEG
  and a, b
  jz pec_exp_pos
  ldi a, "-"
  st a, 0x3C
  jmp pec_exp_sign_done
pec_exp_pos:
  ldi a, "+"
  st a, 0x3C
pec_exp_sign_done:
  ld a, entry_exp
  st a, data_value
  ldi a, 34
  ldi b, print_2digit
  ldi c, pec_ret
  jmp do_call
pec_ret:
  jmp do_return

.bank MK61_BANK_198
display_prg12:
  ld a, pc
  st a, dp_addr
  ldi a, 3
  st a, dp_count
dpp_loop:
  ldi a, 198
  ldi b, dp_print_field
  ldi c, dpp_ret
  jmp do_call
dpp_ret:
  ldi a, " "
  st a, 0x3C
  ld a, dp_addr
  dec a
  st a, dp_addr
  ld a, dp_count
  dec a
  st a, dp_count
  jnz dpp_loop
  ld a, pc
  ldi b, 100
  cmp a, b
  jc dpp_addr_small
  ldi a, "L"
  st a, 0x3C
  ld a, pc
  ldi b, 100
  sub a, b
  ldi b, 48
  add a, b
  st a, 0x3C
  jmp do_return
dpp_addr_small:
  ld a, pc
  st a, data_value
  ldi a, 34
  ldi b, print_2digit
  ldi c, dpp_ret_addr
  jmp do_call
dpp_ret_addr:
  jmp do_return

dp_print_field:
  ld a, dp_addr
  test a
  jz dpf_blank
  ldi b, 105
  cmp a, b
  jnc dpf_blank
  ld a, dp_addr
  ldi b, progmem
  add a, b
  st a, data_addr
  ldi a, 111
  ldi b, prog_read_stub
  ldi c, dpf_ret_read
  jmp do_call
dpf_ret_read:
  ldi a, 199
  ldi b, dp_print_byte
  ldi c, dpf_ret_byte
  jmp do_call
dpf_ret_byte:
  jmp do_return
dpf_blank:
  ldi a, " "
  st a, 0x3C
  st a, 0x3C
  jmp do_return
dp_addr db 0
dp_count db 0

.bank MK61_BANK_199
dp_print_byte:
  ld a, data_value
  st a, dp_byte
  shr a
  shr a
  shr a
  shr a
  ldi b, 0x0F
  cmp a, b
  jz dpb_highF
  ldi b, dp_symbols
  add b, a
  ld a, b
  st a, 0x3C
  jmp dpb_low
dpb_highF:
  ldi a, "L"
  st a, 0x3C
dpb_low:
  ld a, dp_byte
  ldi b, 0x0F
  and a, b
  ldi b, dp_symbols
  add b, a
  ld a, b
  st a, 0x3C
  jmp do_return
dp_byte db 0
dp_symbols db 48,49,50,51,52,53,54,55,56,57,45,76,67,68,69,32
