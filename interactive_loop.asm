.bank 95
interactive_loop:
  ldi a, 96
  ldi b, save_entry_state
  ldi c, il_ret1
  jmp do_call
il_ret1:
  ld a, pending_base
  ldi b, 0x58
  sub a, b
  ldi b, 6
  cmp a, b
  jnc il_restore
  ldi b, if_loop_map
  add b, a
  ld a, b
  st a, data_value
  ldi a, 80
  ldi b, decrement_reg_first
  ldi c, il_ret2
  jmp do_call
il_ret2:
  ld a, data_value
  test a
  jz il_restore
  ld a, addr_first
  st a, pc
il_restore:
  ldi a, 96
  ldi b, restore_entry_state
  ldi c, il_ret3
  jmp do_call
il_ret3:
  jmp do_return
if_loop_map db 2,0,3,1,0,0
