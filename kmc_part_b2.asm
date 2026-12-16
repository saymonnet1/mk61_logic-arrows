.bank 159
kmc_part_b2:
  ldi a, 117
  ldi b, copy_x1_entry
  ldi c, kmcb2_ret1
  jmp do_call
kmcb2_ret1:
  ldi a, cn_sixty
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, kmcb2_ret2
  jmp do_call
kmcb2_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, kmcb2_ret3
  jmp do_call
kmcb2_ret3:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, kmcb2_ret4
  jmp do_call
kmcb2_ret4:
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, kmcb2_ret5
  jmp do_call
kmcb2_ret5:
  ldi a, 13
  ldi b, align
  ldi c, kmcb2_ret6
  jmp do_call
kmcb2_ret6:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, kmcb2_ret7
  jmp do_call
kmcb2_ret7:
  ldi a, 160
  ldi b, kmc_part_c
  ldi c, kmcb2_ret8
  jmp do_call
kmcb2_ret8:
  jmp do_return
