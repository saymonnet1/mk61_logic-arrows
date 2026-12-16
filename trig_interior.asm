.bank 180
asin_interior:
  ldi a, 175
  ldi b, asin_core
  ldi c, asi_ret1
  jmp do_call
asi_ret1:
  ldi a, 169
  ldi b, from_rad
  ldi c, asi_ret2
  jmp do_call
asi_ret2:
  jmp do_return
acos_interior:
  ldi a, 175
  ldi b, asin_core
  ldi c, aci_ret1
  jmp do_call
aci_ret1:
  ldi a, t_halfpi
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_entry
  ldi c, aci_ret2
  jmp do_call
aci_ret2:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, aci_ret3
  jmp do_call
aci_ret3:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, aci_ret4
  jmp do_call
aci_ret4:
  ldi a, 169
  ldi b, from_rad
  ldi c, aci_ret5
  jmp do_call
aci_ret5:
  jmp do_return
