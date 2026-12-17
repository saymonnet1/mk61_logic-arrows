.bank 131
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
