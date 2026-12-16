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
call_bank_stack db 0,0,0,0,0,0
call_addr_stack db 0,0,0,0,0,0
scratch0 db 0
scratch1 db 0
ptr1 db 0
ptr2 db 0

; ---- scratch aliases used by arithmetic routines ----
ar_ptrA equ entry_exp
ar_ptrB equ entry_count_point
ar_ptrR equ tmp
ar_loop equ pending_base
ar_byteA equ data_addr
ar_byteB equ data_value
ar_carry equ scratch0
ar_low equ scratch1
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
  hlt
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
  st a, scratch0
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
  st b, scratch0
  jmp do_return
cm_less:
  ldi b, 0xFF
  st b, scratch0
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
.bank 8
add_mant:
  ldi a, entry+5
  st a, ar_ptrA
  ldi a, temp+5
  st a, ar_ptrB
  ldi a, prod+3
  st a, ar_ptrR
  ldi a, 4
  st a, ar_loop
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
  ld a, ar_loop
  dec a
  st a, ar_loop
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
