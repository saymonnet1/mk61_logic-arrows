.bank 25
pending_reg:
  ld a, data_value
  ldi b, 10
  cmp a, b
  jc pr_valid
  ldi b, 10
  cmp a, b
  jz pr_reg10
  ldi b, 17
  cmp a, b
  jz pr_reg11
  ldi b, 16
  cmp a, b
  jz pr_reg12
  ldi b, 18
  cmp a, b
  jz pr_reg13
  ldi b, 15
  cmp a, b
  jz pr_reg14
  jmp do_return
pr_reg10:
  ldi a, 10
  jmp pr_valid
pr_reg11:
  ldi a, 11
  jmp pr_valid
pr_reg12:
  ldi a, 12
  jmp pr_valid
pr_reg13:
  ldi a, 13
  jmp pr_valid
pr_reg14:
  ldi a, 14
pr_valid:
  ld b, pending_base
  or a, b
  st a, data_value
  ld a, status2
  ldi b, ST2_PENDING_CLEAR
  and a, b
  st a, status2
  ld a, status
  ldi b, ST_MODE
  and a, b
  jz pr_exec
  ldi a, 69
  ldi b, program_store_command
  ldi c, pr_ret
  jmp do_call
pr_exec:
  ldi a, 43
  ldi b, execute_command
  ldi c, pr_ret
  jmp do_call
pr_ret:
  jmp do_return
