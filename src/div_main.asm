.bank 45
div_main:
  ld a, temp+2
  ld b, temp+3
  or a, b
  ld b, temp+4
  or a, b
  ld b, temp+5
  or a, b
  jz dm_divzero
  ld a, entry+2
  ld b, entry+3
  or a, b
  ld b, entry+4
  or a, b
  ld b, entry+5
  or a, b
  jz dm_zeroresult
  ldi a, temp+2
  st a, ptr1
  ldi a, div_dvs
  st a, ptr2
  ldi a, 40
  ldi b, mul_unpack
  ldi c, dm_ret_unpack1
  jmp do_call
dm_ret_unpack1:
  ldi a, entry+2
  st a, ptr1
  ldi a, div_rem+1
  st a, ptr2
  ldi a, 40
  ldi b, mul_unpack
  ldi c, dm_ret_unpack2
  jmp do_call
dm_ret_unpack2:
  clr a
  st a, div_rem
  st a, temp+2
  st a, temp+3
  st a, temp+4
  st a, temp+5
  st a, div_step
  st a, div_q0
  st a, div_ridx
dm_loop:
  ldi a, 46
  ldi b, div_do_step
  ldi c, dm_ret_step
  jmp do_call
dm_ret_step:
  ld a, div_step
  ldi b, 9
  cmp a, b
  jc dm_loop
  ldi a, 51
  ldi b, div_finish
  ldi c, dm_ret_finish
  jmp do_call
dm_ret_finish:
  jmp do_return
dm_divzero:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp dm_zeroresult
dm_zeroresult:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
  jmp do_return
