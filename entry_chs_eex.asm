.bank 21
entry_chs:
  ld a, status
  ldi b, ST_ENTRY_ACTIVE
  and a, b
  jz chs_not_active
  ld a, status
  ldi b, ST_ENTRY_PHASE
  and a, b
  jnz chs_exp
  ld a, status
  ldi b, ST_ENTRY_NEG
  xor a, b
  st a, status
  jmp chs_active_update
chs_exp:
  ld a, status
  ldi b, ST_ENTRY_EXPNEG
  xor a, b
  st a, status
  jmp chs_active_update
chs_active_update:
  ldi a, 97
  ldi b, entry_update_x
  ldi c, chs_ret_update
  jmp do_call
chs_ret_update:
  jmp do_return
chs_not_active:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz chs_done
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, chs_ret1
  jmp do_call
chs_ret1:
  ld a, numX
  ldi b, 1
  xor a, b
  st a, numX
chs_done:
  jmp do_return

entry_eex:
  ldi a, 16
  ldi b, entry_begin
  ldi c, eex_ret
  jmp do_call
eex_ret:
  ld a, status
  ldi b, ST_ENTRY_PHASE
  or a, b
  st a, status
  jmp do_return
