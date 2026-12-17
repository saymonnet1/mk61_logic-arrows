.bank 91
indirect_flow_program:
indirect_flow_interactive:
  ld a, data_value
  st a, if_cmd
  ldi b, 0xF0
  and a, b
  st a, if_base
  ld a, if_cmd
  ldi b, 0x0F
  and a, b
  st a, if_reg
  ld a, pc
  st a, if_pc
  ld a, if_base
  ldi b, 0xA0
  cmp a, b
  jz if_call
  ldi b, 0x80
  cmp a, b
  jz if_goto
  ld a, if_base
  st a, pending_base
  ldi a, 92
  ldi b, if_cond_eval
  ldi c, if_ret_cond
  jmp do_call
if_ret_cond:
  ld a, data_value
  test a
  jnz if_branch_common
  ld a, if_pc
  inc a
  st a, pc
  jmp do_return
if_call:
  ld a, if_pc
  inc a
  st a, data_value
  ldi a, 82
  ldi b, push_return
  ldi c, if_ret_push
  jmp do_call
if_ret_push:
if_goto:
if_branch_common:
  ld a, if_reg
  st a, data_value
  ldi a, 88
  ldi b, branch_ptr
  ldi c, if_ret_branch
  jmp do_call
if_ret_branch:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jnz if_done
  ld a, data_value
  st a, pc
if_done:
  jmp do_return
if_cmd db 0
if_base db 0
if_reg db 0
if_pc db 0
