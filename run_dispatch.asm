.bank 93
dispatch_command:
  ; input data_value = command; returns stop flag in data_value
  ld a, data_value
  st a, disp_cmd
  ldi b, 0xF0
  and a, b
  ldi b, 0x50
  cmp a, b
  jz disp_direct_flow
  ldi b, 0x70
  cmp a, b
  jc disp_normal
  ldi b, 0xB0
  cmp a, b
  jc disp_indirect_flow
  ldi b, 0xC0
  cmp a, b
  jz disp_indirect_flow
  ldi b, 0xE0
  cmp a, b
  jz disp_indirect_flow
  jmp disp_normal
disp_direct_flow:
  ld a, disp_cmd
  st a, data_value
  ldi a, 76
  ldi b, flow_handler
  ldi c, disp_ret_flow
  jmp do_call
disp_ret_flow:
  jmp do_return
disp_indirect_flow:
  ld a, disp_cmd
  st a, data_value
  ldi a, 91
  ldi b, indirect_flow_program
  ldi c, disp_ret_ind
  jmp do_call
disp_ret_ind:
  clr a
  st a, data_value
  jmp do_return
disp_normal:
  ld a, disp_cmd
  st a, data_value
  ldi a, 43
  ldi b, execute_command
  ldi c, disp_ret_norm
  jmp do_call
disp_ret_norm:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jnz disp_norm_done
  ld a, pc
  inc a
  st a, pc
disp_norm_done:
  clr a
  st a, data_value
  jmp do_return
disp_cmd db 0
