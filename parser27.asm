.bank 27
process_key:
  ld a, status2
  ldi b, ST2_PENDING_MASK
  and a, b
  jz pk_no_pending
  ldi b, PENDING_ADDR
  and a, b
  jnz pk_pending_addr
  ldi a, 25
  ldi b, pending_reg
  ldi c, pk_ret_pr
  jmp do_call
pk_ret_pr:
  jmp do_return
pk_pending_addr:
  ldi a, 24
  ldi b, pending_addr
  ldi c, pk_ret_pa
  jmp do_call
pk_ret_pa:
  jmp do_return
pk_no_pending:
  ld a, data_value
  ldi b, 19
  cmp a, b
  jz pk_setF
  ldi b, 20
  cmp a, b
  jz pk_setK
  ldi b, 30
  cmp a, b
  jz pk_angle
  ld a, status2
  ldi b, ST2_PREFIX_MASK
  and a, b
  jnz pk_prefix
  ldi a, 28
  ldi b, handle_normal
  ldi c, pk_ret_hn
  jmp do_call
pk_ret_hn:
  jmp do_return
pk_prefix:
  ldi a, 29
  ldi b, handle_prefix
  ldi c, pk_ret_hp
  jmp do_call
pk_ret_hp:
  jmp do_return
pk_setF:
  ld a, status2
  ldi b, ST2_PREFIX_CLEAR
  and a, b
  ldi b, PREFIX_F
  or a, b
  st a, status2
  jmp do_return
pk_setK:
  ld a, status2
  ldi b, ST2_PREFIX_CLEAR
  and a, b
  ldi b, PREFIX_K
  or a, b
  st a, status2
  jmp do_return
pk_angle:
  ldi a, 28
  ldi b, cycle_angle
  ldi c, pk_ret_angle
  jmp do_call
pk_ret_angle:
  jmp do_return
