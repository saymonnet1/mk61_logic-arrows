.bank 65
reg_set_addr:
  ld a, reg_idx
  mov b, a
  shl b
  shl a
  shl a
  add a, b
  ldi b, regmem
  add a, b
  st a, data_addr
  jmp do_return

reg_read6:
  ldi a, 6
  st a, reg_count
rr_loop:
  ldi a, 110
  ldi b, reg_read_stub
  ldi c, rr_ret
  jmp do_call
rr_ret:
  ld a, data_value
  ld b, ptr1
  st a, b
  ld a, ptr1
  inc a
  st a, ptr1
  ld a, data_addr
  inc a
  st a, data_addr
  ld a, reg_count
  dec a
  st a, reg_count
  test a
  jnz rr_loop
  jmp do_return

reg_write6:
  ldi a, 6
  st a, reg_count
rw_loop:
  ld b, ptr1
  ld a, b
  st a, data_value
  ld a, ptr1
  inc a
  st a, ptr1
  ldi a, 110
  ldi b, reg_write_stub
  ldi c, rw_ret
  jmp do_call
rw_ret:
  ld a, data_addr
  inc a
  st a, data_addr
  ld a, reg_count
  dec a
  st a, reg_count
  test a
  jnz rw_loop
  jmp do_return
