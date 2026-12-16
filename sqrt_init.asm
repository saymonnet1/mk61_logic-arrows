.bank 108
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
