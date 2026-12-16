.bank 120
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
