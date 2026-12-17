.bank 177
acos_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, acs_ret1
  jmp do_call
acs_ret1:
  ldi a, 178
  ldi b, classify_unit
  ldi c, acs_ret2
  jmp do_call
acs_ret2:
  ld a, const_ptr
  ldi b, 1
  cmp a, b
  jz acs_error
  ldi a, 130
  ldi b, sci_begin
  ldi c, acs_ret3
  jmp do_call
acs_ret3:
  ld a, const_ptr
  test a
  jz acs_zero
  ldi b, 2
  cmp a, b
  jz acs_pos1
  ldi b, 3
  cmp a, b
  jz acs_neg1
  ldi a, 180
  ldi b, acos_interior
  ldi c, acs_end
  jmp do_call
acs_zero:
  ldi a, 179
  ldi b, load_halfpi_mode_numx
  ldi c, acs_end
  jmp do_call
acs_pos1:
  ldi a, 178
  ldi b, zero_numx
  ldi c, acs_end
  jmp do_call
acs_neg1:
  ldi a, 179
  ldi b, load_pi_mode_numx
  ldi c, acs_end
  jmp do_call
acs_end:
  ldi a, 130
  ldi b, sci_end
  ldi c, acs_ret4
  jmp do_call
acs_ret4:
  jmp do_return
acs_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return
