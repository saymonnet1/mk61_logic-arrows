.bank 149
execute_k_extra:
  ld a, data_value
  ldi b, 0x26
  cmp a, b
  jc kx_done
  ldi b, 0x3C
  cmp a, b
  jnc kx_done
  ldi b, 0x26
  sub a, b
  st a, kx_idx
  ldi b, kx_banks
  add b, a
  ld a, b
  test a
  jz kx_done
  st a, kx_bank
  ld a, kx_idx
  ldi b, kx_addrs
  add b, a
  ld a, b
  st a, kx_addr
  ld a, kx_bank
  ld b, kx_addr
  ldi c, kx_ret
  jmp do_call
kx_ret:
  jmp do_return
kx_done:
  jmp do_return
kx_idx db 0
kx_bank db 0
kx_addr db 0
; index = code - 0x26, codes 0x26..0x3B
kx_banks db 151,0,0,0,157,0,0,0,0,0,153,0,0,152,0,0,0,161,162,163,164,166
kx_addrs db km_to_g,0,0,0,km_to_ch,0,0,0,0,0,kch_to_m,0,0,kg_to_m,0,0,0,kand,kor,kxor,knot,rnd_entry
