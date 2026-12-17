.bank 29
handle_prefix:
  ldi a, 31
  ldi b, get_command
  ldi c, hp_ret_gc
  jmp do_call
hp_ret_gc:
  ld a, status2
  ldi b, ST2_PREFIX_CLEAR
  and a, b
  st a, status2
  ld a, data_value
  ldi b, CMD_CANCEL
  cmp a, b
  jz hp_done
  ldi b, CMD_MODE_RUN
  cmp a, b
  jz hp_mode_run
  ldi b, CMD_MODE_PRG
  cmp a, b
  jz hp_mode_prg
  ldi b, CMD_INVALID
  cmp a, b
  jz hp_done
  ldi a, 30
  ldi b, dispatch_code
  ldi c, hp_ret_dc
  jmp do_call
hp_ret_dc:
hp_done:
  jmp do_return
hp_mode_run:
  ld a, status
  ldi b, ST_MODE
  not b
  and a, b
  st a, status
  jmp do_return
hp_mode_prg:
  ld a, status
  ldi b, ST_MODE
  or a, b
  st a, status
  jmp do_return
