.bank 89
indirect_store_cmd:
  ld a, data_value
  ldi b, 0x0F
  and a, b
  st a, ind_n
  ldi a, 19
  ldi b, entry_finalize
  ldi c, isc_ret1
  jmp do_call
isc_ret1:
  ld a, ind_n
  st a, data_value
  ldi a, 88
  ldi b, indirect_ptr
  ldi c, isc_ret2
  jmp do_call
isc_ret2:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jnz isc_error
  ld a, data_value
  ldi b, 0x40
  or a, b
  st a, data_value
  ldi a, 66
  ldi b, cmd_store
  ldi c, isc_ret3
  jmp do_call
isc_ret3:
  jmp do_return
isc_error:
  jmp do_return
ind_n db 0

indirect_recall_cmd:
  ld a, data_value
  ldi b, 0x0F
  and a, b
  st a, irc_n
  ldi a, 19
  ldi b, entry_finalize
  ldi c, irc_ret1
  jmp do_call
irc_ret1:
  ld a, irc_n
  st a, data_value
  ldi a, 88
  ldi b, indirect_ptr
  ldi c, irc_ret2
  jmp do_call
irc_ret2:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jnz irc_error
  ld a, data_value
  ldi b, 0x60
  or a, b
  st a, data_value
  ldi a, 67
  ldi b, cmd_recall
  ldi c, irc_ret3
  jmp do_call
irc_ret3:
  jmp do_return
irc_error:
  jmp do_return
irc_n db 0
