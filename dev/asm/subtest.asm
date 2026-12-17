.bank 1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 1
  st a, 0x3E
  ldi a, 0x12
  st a, entry+2
  ldi a, 0x34
  st a, entry+3
  ldi a, 0x56
  st a, entry+4
  ldi a, 0x78
  st a, entry+5
  clr a
  st a, temp+2
  st a, temp+3
  st a, temp+4
  ldi a, 0x05
  st a, temp+5
  ldi a, 11
  ldi b, sub_mant
  ldi c, ret1
  jmp do_call
ret1:
  ldi b, prod
  ldi c, numX+2
  ldi d, 4
cp:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz cp
  ldi a, 2
  ldi b, print_digits
  ldi c, ret2
  jmp do_call
ret2:
  hlt
