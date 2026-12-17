.bank 97
entry_update_x:
  ld a, status
  st a, eu_saved
  ldi a, 19
  ldi b, entry_finalize
  ldi c, eu_ret1
  jmp do_call
eu_ret1:
  ld a, status
  ldi b, 0x7A
  not b
  and a, b
  st a, eu_work
  ld a, eu_saved
  ldi b, 0x7A
  and a, b
  ld b, eu_work
  or a, b
  st a, status
  jmp do_return
eu_saved db 0
eu_work db 0
