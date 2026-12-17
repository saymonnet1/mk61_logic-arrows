.bank 32
classify_command:
  ldi b, addr_cmds
  ld a, data_value
cc_addr_loop:
  ld c, b
  ldi d, 0xFF
  cmp c, d
  jz cc_check_reg
  cmp a, c
  jz cc_is_addr
  inc b
  jmp cc_addr_loop
cc_is_addr:
  ldi a, 2
  st a, data_addr
  jmp do_return
cc_check_reg:
  ldi b, reg_cmds
  ld a, data_value
cc_reg_loop:
  ld c, b
  ldi d, 0xFF
  cmp c, d
  jz cc_normal
  cmp a, c
  jz cc_is_reg
  inc b
  jmp cc_reg_loop
cc_is_reg:
  ldi a, 1
  st a, data_addr
  jmp do_return
cc_normal:
  clr a
  st a, data_addr
  jmp do_return
addr_cmds db 0x51,0x53,0x57,0x58,0x59,0x5A,0x5B,0x5C,0x5D,0x5E,0xFF
reg_cmds db 0x40,0x60,0x70,0x80,0x90,0xA0,0xB0,0xC0,0xD0,0xE0,0xFF
