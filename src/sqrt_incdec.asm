.bank 119
sqrt_load_s_entry:
  clr a
  st a, entry
  ldi a, 7
  st a, entry+1
  ldi a, sqrt_s
  st a, ptr1
  ldi a, entry+2
  st a, ptr2
  ldi a, 117
  ldi b, copy4
  ldi c, sid_ret0
  jmp do_call
sid_ret0:
  jmp do_return

sqrt_inc_s:
  ldi a, 119
  ldi b, sqrt_load_s_entry
  ldi c, sid_ret1
  jmp do_call
sid_ret1:
  clr a
  st a, temp
  st a, temp+1
  ldi a, 0x10
  st a, temp+2
  clr a
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 13
  ldi b, align
  ldi c, sid_ret2
  jmp do_call
sid_ret2:
  ldi a, 117
  ldi b, copy_numx_s
  ldi c, sid_ret3
  jmp do_call
sid_ret3:
  jmp do_return

sqrt_dec_s:
  ldi a, 119
  ldi b, sqrt_load_s_entry
  ldi c, sid_ret4
  jmp do_call
sid_ret4:
  ldi a, 1
  st a, temp
  clr a
  st a, temp+1
  ldi a, 0x10
  st a, temp+2
  clr a
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 13
  ldi b, align
  ldi c, sid_ret5
  jmp do_call
sid_ret5:
  ldi a, 117
  ldi b, copy_numx_s
  ldi c, sid_ret6
  jmp do_call
sid_ret6:
  jmp do_return
