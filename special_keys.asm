.bank 71
handle_special_key:
  ld a, data_value
  ldi b, 21
  cmp a, b
  jz hsk_run
  ldi b, 22
  cmp a, b
  jz hsk_home
  ldi b, 28
  cmp a, b
  jz hsk_stepleft
  ldi b, 29
  cmp a, b
  jz hsk_stepright
  jmp do_return
hsk_run:
  ld a, status
  ldi b, ST_MODE
  and a, b
  jz hsk_run_runmode
  ldi a, 0x50
  st a, data_value
  ldi a, 69
  ldi b, program_store_command
  ldi c, hsk_ret1
  jmp do_call
hsk_ret1:
  jmp do_return
hsk_run_runmode:
  ldi a, 74
  ldi b, run_program
  ldi c, hsk_ret_run
  jmp do_call
hsk_ret_run:
  jmp do_return
hsk_home:
  ld a, status
  ldi b, ST_MODE
  and a, b
  jz hsk_home_runmode
  ldi a, 0x52
  st a, data_value
  ldi a, 69
  ldi b, program_store_command
  ldi c, hsk_ret2
  jmp do_call
hsk_ret2:
  jmp do_return
hsk_home_runmode:
  clr a
  st a, pc
  jmp do_return
hsk_stepleft:
  ld a, pc
  test a
  jz hsk_done
  dec a
  st a, pc
  jmp do_return
hsk_stepright:
  ld a, status
  ldi b, ST_MODE
  and a, b
  jz hsk_stepright_runmode
  ld a, pc
  ldi b, 104
  cmp a, b
  jnc hsk_done
  inc a
  st a, pc
  jmp do_return
hsk_stepright_runmode:
  ldi a, 74
  ldi b, single_step
  ldi c, hsk_ret_step
  jmp do_call
hsk_ret_step:
  jmp do_return
hsk_done:
  jmp do_return
