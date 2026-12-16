.bank 176
asin_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, asn_ret1
  jmp do_call
asn_ret1:
  ldi a, 178
  ldi b, classify_unit
  ldi c, asn_ret2
  jmp do_call
asn_ret2:
  ld a, const_ptr
  ldi b, 1
  cmp a, b
  jz asn_error
  ldi a, 130
  ldi b, sci_begin
  ldi c, asn_ret3
  jmp do_call
asn_ret3:
  ld a, const_ptr
  test a
  jz asn_zero
  ldi b, 2
  cmp a, b
  jz asn_pos1
  ldi b, 3
  cmp a, b
  jz asn_neg1
  ldi a, 180
  ldi b, asin_interior
  ldi c, asn_end
  jmp do_call
asn_zero:
  ldi a, 178
  ldi b, zero_numx
  ldi c, asn_end
  jmp do_call
asn_pos1:
  ldi a, 179
  ldi b, load_halfpi_mode_numx
  ldi c, asn_end
  jmp do_call
asn_neg1:
  ldi a, 179
  ldi b, load_halfpi_mode_numx
  ldi c, asn_ret4
  jmp do_call
asn_ret4:
  ld a, numX
  ldi b, 1
  xor a, b
  st a, numX
  jmp asn_end
asn_end:
  ldi a, 130
  ldi b, sci_end
  ldi c, asn_ret5
  jmp do_call
asn_ret5:
  jmp do_return
asn_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return
