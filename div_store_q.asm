.bank 47
div_store_q:
  ld a, div_step
  test a
  jnz dsq_nonzero_step
  ld a, data_addr
  st a, div_q0
  test a
  jz dsq_done
  ld a, data_addr
  st a, div_tmp
  clr a
  st a, div_ridx
  ldi a, 50
  ldi b, div_put_digit
  ldi c, dsq_ret_put0
  jmp do_call
dsq_ret_put0:
  ldi a, 1
  st a, div_ridx
  jmp dsq_done
dsq_nonzero_step:
  ld a, div_ridx
  ldi b, 8
  cmp a, b
  jnc dsq_done
  ld a, data_addr
  st a, div_tmp
  ldi a, 50
  ldi b, div_put_digit
  ldi c, dsq_ret_put
  jmp do_call
dsq_ret_put:
  ld a, div_ridx
  inc a
  st a, div_ridx
dsq_done:
  jmp do_return
