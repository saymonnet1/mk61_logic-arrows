.bank 23
entry_enter:
  ld a, status
  ldi b, ST_ENTRY_ACTIVE
  and a, b
  jz ent_push
  ldi a, 19
  ldi b, entry_finalize
  ldi c, enter_ret1
  jmp do_call
enter_ret1:
ent_push:
  ldi a, 6
  ldi b, lift_stack
  ldi c, enter_ret2
  jmp do_call
enter_ret2:
  ld a, status
  ldi b, ST_LIFT
  not b
  and a, b
  st a, status
  jmp do_return
