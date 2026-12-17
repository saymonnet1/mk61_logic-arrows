.bank 150
ks_save_x:
  ldi a, numX
  st a, ptr1
  ldi a, k_save
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ksx_ret
  jmp do_call
ksx_ret:
  jmp do_return

ks_load_x_entry:
  ldi a, k_save
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ksle_ret
  jmp do_call
ksle_ret:
  jmp do_return

ks_load_x_temp:
  ldi a, k_save
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kslt_ret
  jmp do_call
kslt_ret:
  jmp do_return

ks_restore_x1:
  ldi a, k_save
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ksrx_ret
  jmp do_call
ksrx_ret:
  jmp do_return

ks_frac_to_temp:
  ldi a, 103
  ldi b, k_frac
  ldi c, ksft_ret1
  jmp do_call
ksft_ret1:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, ksft_ret2
  jmp do_call
ksft_ret2:
  jmp do_return

ks_frac_to_ktmp:
  ldi a, 103
  ldi b, k_frac
  ldi c, ksfk_ret1
  jmp do_call
ksfk_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, k_tmp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ksfk_ret2
  jmp do_call
ksfk_ret2:
  jmp do_return
