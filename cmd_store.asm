.bank 66
cmd_store:
  ld a, data_value
  ldi b, 0x0F
  and a, b
  st a, pending_base
  ldi a, 19
  ldi b, entry_finalize
  ldi c, regs_ret1
  jmp do_call
regs_ret1:
  ld a, pending_base
  st a, reg_idx
  ldi a, 65
  ldi b, reg_set_addr
  ldi c, regs_ret2
  jmp do_call
regs_ret2:
  ldi a, numX
  st a, ptr1
  ldi a, 65
  ldi b, reg_write6
  ldi c, regs_ret3
  jmp do_call
regs_ret3:
  jmp do_return

