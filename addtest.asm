
.set_terminal_w 16
.set_terminal_h 4
jmp main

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

tmp db 0
data_addr db 0
data_value db 0
call_bank_t db 0
call_addr_t db 0
call_sp db 0
call_bank_stack db 0,0,0,0,0,0
call_addr_stack db 0,0,0,0,0,0
rnd_lo db 0
rnd_hi db 0
scratch0 db 0
scratch1 db 0

ar_ptrA equ entry_exp
ar_ptrB equ entry_count_point
ar_ptrR equ tmp
ar_loop equ pending_base
ar_byteA equ data_addr
ar_byteB equ data_value
ar_carry equ scratch0
ar_low equ scratch1
ar_high equ rnd_lo

.bank 1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 1
  st a, 0x3E
  ; entry mantissa = 12 34 56 78
  ldi a, 0x12
  st a, entry+2
  ldi a, 0x34
  st a, entry+3
  ldi a, 0x56
  st a, entry+4
  ldi a, 0x78
  st a, entry+5
  ; temp mantissa = 00 00 00 05
  ldi a, 0x00
  st a, temp+2
  st a, temp+3
  st a, temp+4
  ldi a, 0x05
  st a, temp+5
  ldi a, 8
  ldi b, add_mant
  ldi c, ret1
  jmp do_call
ret1:
  ; copy prod[0..3] to numX+2..5
  ldi b, prod
  ldi c, numX+2
  ldi d, 4
copyloop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz copyloop
  ldi a, 2
  ldi b, print_digits
  ldi c, ret2
  jmp do_call
ret2:
  hlt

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
  ldi a, 0
  st a, ar_carry
loop:
  ld a, ar_ptrA
  ld d, a
  st d, ar_byteA
  ld a, ar_ptrB
  ld d, a
  st d, ar_byteB
  ; low nibbles
  ld a, ar_byteA
  ldi b, 0x0F
  and a, b
  st a, ar_low
  ld a, ar_byteB
  and a, b
  mov c, a
  ld a, ar_low
  add a, c
  ld b, ar_carry
  add a, b
  ldi b, 10
  cmp a, b
  jc low_no_carry
  sub a, b
  ldi b, 1
  st b, ar_carry
  jmp low_store
low_no_carry:
  ldi b, 0
  st b, ar_carry
low_store:
  st a, ar_low
  ; high nibbles
  ld a, ar_byteA
  shr a
  shr a
  shr a
  shr a
  st a, ar_high
  ld a, ar_byteB
  shr a
  shr a
  shr a
  shr a
  mov c, a
  ld a, ar_high
  add a, c
  ld b, ar_carry
  add a, b
  ldi b, 10
  cmp a, b
  jc high_no_carry
  sub a, b
  ldi b, 1
  st b, ar_carry
  jmp high_store
high_no_carry:
  ldi b, 0
  st b, ar_carry
high_store:
  shl a
  shl a
  shl a
  shl a
  mov c, a
  ld a, ar_low
  or a, c
  ld b, ar_ptrR
  st a, b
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
  jnz loop
  jmp do_return

.bank 2
print_digits:
  ldi d, numX+2
  ldi b, 4
loop4:
  ld c, d
  mov a, c
  shr a
  shr a
  shr a
  shr a
  ldi c, "0"
  add a, c
  st a, 0x3C
  ld a, d
  ldi c, 0x0F
  and a, c
  ldi c, "0"
  add a, c
  st a, 0x3C
  inc d
  dec b
  jnz loop4
  ldi a, 10
  st a, 0x3C
  jmp do_return
