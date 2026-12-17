.bank 1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 1
  st a, 0x3E
  clr a
  st a, temp
  st a, temp+1
  ldi a, 0x12
  st a, temp+2
  ldi a, 0x34
  st a, temp+3
  ldi a, 0x56
  st a, temp+4
  ldi a, 0x78
  st a, temp+5
  ldi a, temp+2
  st a, ptr1
  ldi a, 9
  ldi b, shift_right
  ldi c, ret1
  jmp do_call
ret1:
  ldi b, temp+2
  ldi c, numX+2
  ldi d, 4
cp2:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz cp2
  ldi a, 2
  ldi b, print_digits
  ldi c, ret2
  jmp do_call
ret2:
  hlt
