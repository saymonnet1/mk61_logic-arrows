.bank 104
compare_xy:
  ldi a, 60
  ldi b, save_x
  ldi c, kcp_ret1
  jmp do_call
kcp_ret1:
  ldi a, 60
  ldi b, save_y
  ldi c, kcp_ret2
  jmp do_call
kcp_ret2:
  ldi a, numY
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kcp_ret3
  jmp do_call
kcp_ret3:
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kcp_ret4
  jmp do_call
kcp_ret4:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, kcp_ret5
  jmp do_call
kcp_ret5:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz kcp_nz
  clr a
  st a, kcp_result
  jmp kcp_restore
kcp_nz:
  ld a, numX
  test a
  jnz kcp_x_greater
  ldi a, 0xFF
  st a, kcp_result
  jmp kcp_restore
kcp_x_greater:
  ldi a, 1
  st a, kcp_result
kcp_restore:
  ldi a, 60
  ldi b, restore_y
  ldi c, kcp_ret6
  jmp do_call
kcp_ret6:
  ldi a, 60
  ldi b, restore_x
  ldi c, kcp_ret7
  jmp do_call
kcp_ret7:
  ld a, kcp_result
  st a, data_value
  jmp do_return
kcp_result db 0
