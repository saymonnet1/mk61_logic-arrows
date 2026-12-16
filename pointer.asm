.bank 88
indirect_ptr:
  clr a
  st a, ptr_mode
  jmp ptr_common
branch_ptr:
  ldi a, 1
  st a, ptr_mode
ptr_common:
  ld a, data_value
  st a, ptr_n
  ldi a, 87
  ldi b, pointer_read
  ldi c, ptr_ret1
  jmp do_call
ptr_ret1:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jnz ptr_error
  ld a, data_value
  st a, ptr_v
  ld a, ptr_n
  ldi b, 4
  cmp a, b
  jc ptr_dec
  ldi b, 7
  cmp a, b
  jc ptr_inc
  ld a, ptr_mode
  test a
  jz ptr_ge7_simple
  ld a, ptr_v
  inc a
  st a, data_value
  jmp do_return
ptr_ge7_simple:
  ld a, ptr_v
  st a, data_value
  jmp do_return
ptr_dec:
  ld a, ptr_v
  test a
  jz ptr_dec_wrap
  dec a
  jmp ptr_dec_done
ptr_dec_wrap:
  ldi a, 14
ptr_dec_done:
  mov b, a
  ld c, ptr_mode
  test c
  jz ptr_setup_write
  ld b, ptr_v
  jmp ptr_setup_write
ptr_inc:
  ld a, ptr_v
  ldi b, 14
  cmp a, b
  jz ptr_inc_wrap
  inc a
  jmp ptr_inc_done
ptr_inc_wrap:
  clr a
ptr_inc_done:
  mov b, a
ptr_setup_write:
  st a, data_value
  mov a, b
  st a, ptr_target
  ld a, ptr_n
  st a, pending_base
  ldi a, 86
  ldi b, write_reg_small
  ldi c, ptr_ret2
  jmp do_call
ptr_ret2:
  ld a, ptr_target
  st a, data_value
  jmp do_return
ptr_error:
  jmp do_return
ptr_mode db 0
ptr_n db 0
ptr_v db 0
ptr_target db 0
