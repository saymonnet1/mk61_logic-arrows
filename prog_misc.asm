.bank 70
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
