.set_terminal_w 16
.set_terminal_h 4
jmp main

; common data chunk 1 (56 bytes)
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

.bank 1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 1
  st a, 0x3E
  ldi a, 0
  st a, numX
  ldi a, 1
  st a, numX+1
  ldi a, 0x50
  st a, numX+2
  ldi a, 0
  st a, numX+3
  st a, numX+4
  st a, numX+5
  ldi a, 2
  ldi b, print_digits
  ldi c, ret1
  jmp do_call
ret1:
  hlt

.bank 2
print_digits:
  ldi d, numX+2
  ldi b, 4
loop4:
  ld c, d
  ; high nibble
  mov a, c
  shr a
  shr a
  shr a
  shr a
  ; ascii digit
  ldi c, "0"
  add a, c
  st a, 0x3C
  ; low nibble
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
