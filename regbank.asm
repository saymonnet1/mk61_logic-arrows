.bank 110
reg_read_stub:
  ld a, data_addr
  ld b, a
  st b, data_value
  jmp do_return
reg_write_stub:
  ld a, data_addr
  ld b, data_value
  st b, a
  jmp do_return
regmem db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
