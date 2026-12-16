.bank 153
; H -> H.M.S (0x30), part 1
kch_to_m:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, kcm_ret1
  jmp do_call
kcm_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, kcm_ret2
  jmp do_call
kcm_ret2:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, kcm_ret3
  jmp do_call
kcm_ret3:
  ldi a, 103
  ldi b, k_frac
  ldi c, kcm_ret4
  jmp do_call
kcm_ret4:
  ldi a, 122
  ldi b, copy_numx_numt
  ldi c, kcm_ret5
  jmp do_call
kcm_ret5:
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, kcm_ret6
  jmp do_call
kcm_ret6:
  ldi a, 121
  ldi b, copy_numt_temp
  ldi c, kcm_ret7
  jmp do_call
kcm_ret7:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, kcm_ret8
  jmp do_call
kcm_ret8:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, kcm_ret9
  jmp do_call
kcm_ret9:
  ldi a, 121
  ldi b, copy_numt_temp
  ldi c, kcm_ret10
  jmp do_call
kcm_ret10:
  ldi a, cn_sixty
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_entry
  ldi c, kcm_ret11
  jmp do_call
kcm_ret11:
  ldi a, 37
  ldi b, mul_main
  ldi c, kcm_ret12
  jmp do_call
kcm_ret12:
  ldi a, 122
  ldi b, copy_numx_numt
  ldi c, kcm_ret13
  jmp do_call
kcm_ret13:
  ldi a, 154
  ldi b, kch_part2
  ldi c, kcm_ret14
  jmp do_call
kcm_ret14:
  jmp do_return
