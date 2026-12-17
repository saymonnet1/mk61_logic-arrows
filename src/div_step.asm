.bank 46
div_do_step:
  ld a, div_step
  test a
  jz ds_no_shift
  ldi b, div_rem
  ldi c, div_rem+1
  ldi d, 8
ds_shift_loop:
  ld a, c
  st a, b
  inc b
  inc c
  dec d
  mov a, d
  test a
  jnz ds_shift_loop
  clr a
  st a, div_rem+8
ds_no_shift:
  clr a
  st a, data_addr
ds_sub_loop:
  ldi a, 48
  ldi b, div_cmp
  ldi c, ds_ret_cmp
  jmp do_call
ds_ret_cmp:
  ld a, data_value
  test a
  jz ds_sub_done
  ldi a, 49
  ldi b, div_sub
  ldi c, ds_ret_sub
  jmp do_call
ds_ret_sub:
  ld a, data_addr
  inc a
  st a, data_addr
  jmp ds_sub_loop
ds_sub_done:
  ldi a, 47
  ldi b, div_store_q
  ldi c, ds_ret_store
  jmp do_call
ds_ret_store:
  ld a, div_step
  inc a
  st a, div_step
  jmp do_return
