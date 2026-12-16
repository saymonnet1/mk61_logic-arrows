.bank 72
complete_addr:
  ld a, status
  ldi b, ST_MODE
  and a, b
  jz ca_run
  ld a, data_addr
  st a, prog_addr
  ldi a, 69
  ldi b, program_store_address
  ldi c, ca_ret1
  jmp do_call
ca_ret1:
  jmp do_return
ca_run:
  ld a, data_addr
  st a, data_value
  ldi a, 70
  ldi b, decode_addr
  ldi c, ca_ret_dec
  jmp do_call
ca_ret_dec:
  ld a, data_value
  st a, addr_first
  ldi a, 94
  ldi b, interactive_flow
  ldi c, ca_ret_flow
  jmp do_call
ca_ret_flow:
  jmp do_return
