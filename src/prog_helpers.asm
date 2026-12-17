.bank 69
prog_read_pc:
  ld a, pc
  ldi b, progmem
  add a, b
  st a, data_addr
  ldi a, 111
  ldi b, prog_read_stub
  ldi c, prp_ret
  jmp do_call
prp_ret:
  jmp do_return

prog_write_pc:
  ld a, pc
  ldi b, progmem
  add a, b
  st a, data_addr
  ldi a, 111
  ldi b, prog_write_stub
  ldi c, pwp_ret
  jmp do_call
pwp_ret:
  jmp do_return

program_store_command:
  ld a, pc
  ldi b, 104
  cmp a, b
  jnc psc_ret
  inc a
  st a, pc
  ldi a, 69
  ldi b, prog_write_pc
  ldi c, psc_ret
  jmp do_call
psc_ret:
  jmp do_return

program_store_address:
  ld a, pc
  ldi b, 104
  cmp a, b
  jnc psa_ret
  inc a
  st a, pc
  ld a, prog_addr
  st a, data_value
  ldi a, 69
  ldi b, prog_write_pc
  ldi c, psa_ret
  jmp do_call
psa_ret:
  jmp do_return

prog_read_next:
  ld a, pc
  inc a
  ldi b, progmem
  add a, b
  st a, data_addr
  ldi a, 111
  ldi b, prog_read_stub
  ldi c, prn_ret
  jmp do_call
prn_ret:
  jmp do_return
