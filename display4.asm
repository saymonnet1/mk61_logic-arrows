.bank 194
display4:
  ld a, ptr1
  st a, d4_ptr1
  ld a, ptr2
  st a, d4_ptr2
  ldi a, 0x0C
  st a, 0x3C
  ld a, status
  ldi b, ST_MODE
  and a, b
  jnz d4_prg
  ld a, status
  st a, d4_status
  ldi a, 195
  ldi b, d4_save_x
  ldi c, d4_ret_savex
  jmp do_call
d4_ret_savex:
  ld a, status
  ldi b, ST_ERROR
  not b
  and a, b
  st a, status
  ldi a, numT
  st a, ptr1
  ldi a, 195
  ldi b, d4_print_reg
  ldi c, d4_ret_t
  jmp do_call
d4_ret_t:
  ldi a, numZ
  st a, ptr1
  ldi a, 195
  ldi b, d4_print_reg
  ldi c, d4_ret_z
  jmp do_call
d4_ret_z:
  ldi a, numY
  st a, ptr1
  ldi a, 195
  ldi b, d4_print_reg
  ldi c, d4_ret_y
  jmp do_call
d4_ret_y:
  ld a, d4_status
  st a, status
  ldi a, 195
  ldi b, d4_restore_x
  ldi c, d4_ret_restx
  jmp do_call
d4_ret_restx:
  ldi a, 195
  ldi b, d4_bottom
  ldi c, d4_ret_bottom
  jmp do_call
d4_ret_bottom:
  ld a, d4_ptr1
  st a, ptr1
  ld a, d4_ptr2
  st a, ptr2
  jmp do_return
d4_prg:
  ldi a, 198
  ldi b, display_prg12
  ldi c, d4_ret_prg
  jmp do_call
d4_ret_prg:
  ld a, d4_ptr1
  st a, ptr1
  ld a, d4_ptr2
  st a, ptr2
  jmp do_return
d4_status db 0
d4_ptr1 db 0
d4_ptr2 db 0

.bank 195
d4_print_reg:
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, d4pp_ret1
  jmp do_call
d4pp_ret1:
  ldi a, 53
  ldi b, print_number
  ldi c, d4pp_ret2
  jmp do_call
d4pp_ret2:
  ldi a, 0x0A
  st a, 0x3C
  jmp do_return
d4_save_x:
  ldi a, numX
  st a, ptr1
  ldi a, pow_xsave
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, d4sx_ret
  jmp do_call
d4sx_ret:
  jmp do_return
d4_restore_x:
  ldi a, pow_xsave
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, d4rx_ret
  jmp do_call
d4rx_ret:
  jmp do_return
d4_bottom:
  ld a, status
  ldi b, ST_ENTRY_ACTIVE
  and a, b
  jnz d4b_entry
  ldi a, 53
  ldi b, print_number
  ldi c, d4b_ret1
  jmp do_call
d4b_ret1:
  jmp do_return
d4b_entry:
  ldi a, 35
  ldi b, print_entry
  ldi c, d4b_ret2
  jmp do_call
d4b_ret2:
  jmp do_return
