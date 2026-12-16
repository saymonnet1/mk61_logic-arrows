.bank 1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 1
  st a, 0x3E
  ; temp: sign 0, exp 0, mantissa 00123456
  clr a
  st a, temp
  st a, temp+1
  st a, temp+2
  ldi a, 0x12
  st a, temp+3
  ldi a, 0x34
  st a, temp+4
  ldi a, 0x56
  st a, temp+5
  ldi a, 10
  ldi b, normalize_temp
  ldi c, ret1
  jmp do_call
ret1:
  ; print exponent hex
  ld a, temp+1
  st a, tmp
  ldi a, 2
  ldi b, print_hex
  ldi c, ret2
  jmp do_call
ret2:
  ldi a, " "
  st a, 0x3C
  ; copy temp+2..5 to numX+2..5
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
  ldi c, ret3
  jmp do_call
ret3:
  hlt
