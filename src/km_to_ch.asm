.bank 157
; H.M.S -> H (0x2A), part A
km_to_ch:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, kmc_ret1
  jmp do_call
kmc_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, kmc_ret2
  jmp do_call
kmc_ret2:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, kmc_ret3
  jmp do_call
kmc_ret3:
  ldi a, 103
  ldi b, k_frac
  ldi c, kmc_ret4
  jmp do_call
kmc_ret4:
  ldi a, 122
  ldi b, copy_numx_numt
  ldi c, kmc_ret5
  jmp do_call
kmc_ret5:
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, kmc_ret6
  jmp do_call
kmc_ret6:
  ldi a, 121
  ldi b, copy_numt_temp
  ldi c, kmc_ret7
  jmp do_call
kmc_ret7:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, kmc_ret8
  jmp do_call
kmc_ret8:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, kmc_ret9
  jmp do_call
kmc_ret9:
  ldi a, 121
  ldi b, copy_numt_temp
  ldi c, kmc_ret10
  jmp do_call
kmc_ret10:
  ldi a, cn_hundred
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_entry
  ldi c, kmc_ret11
  jmp do_call
kmc_ret11:
  ldi a, 37
  ldi b, mul_main
  ldi c, kmc_ret12
  jmp do_call
kmc_ret12:
  ldi a, 122
  ldi b, copy_numx_numt
  ldi c, kmc_ret13
  jmp do_call
kmc_ret13:
  ldi a, 158
  ldi b, kmc_part_b1
  ldi c, kmc_ret14
  jmp do_call
kmc_ret14:
  jmp do_return
