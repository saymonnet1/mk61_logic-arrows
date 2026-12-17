.bank 147
pow_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, pw_ret1
  jmp do_call
pw_ret1:
  ; X1 = old X (exponent), as for other binary operations
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, pw_ret2
  jmp do_call
pw_ret2:
  ; check base Y > 0: positive and non-zero
  ld a, numY+2
  ld b, numY+3
  or a, b
  ld b, numY+4
  or a, b
  ld b, numY+5
  or a, b
  jz pw_error
  ld a, numY
  test a
  jnz pw_error
  ; save exponent X in pow_xsave
  ldi a, numX
  st a, ptr1
  ldi a, pow_xsave
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, pw_ret3
  jmp do_call
pw_ret3:
  ldi a, 130
  ldi b, sci_begin
  ldi c, pw_ret4
  jmp do_call
pw_ret4:
  ; base Y -> numX
  ldi a, numY
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, pw_ret5
  jmp do_call
pw_ret5:
  ldi a, 136
  ldi b, ln_flow
  ldi c, pw_ret6
  jmp do_call
pw_ret6:
  ldi a, 148
  ldi b, pow_cont
  ldi c, pw_ret7
  jmp do_call
pw_ret7:
  jmp do_return
pw_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return
