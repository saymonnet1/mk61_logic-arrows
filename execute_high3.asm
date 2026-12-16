.bank 68
execute_high3:
  ld a, data_value
  ldi b, 0x40
  cmp a, b
  jc eh3_none
  ldi b, 0x4F
  cmp a, b
  jc eh3_store
  ldi b, 0x60
  cmp a, b
  jc eh3_none
  ldi b, 0x6F
  cmp a, b
  jc eh3_recall
  ldi b, 0x70
  cmp a, b
  jc eh3_none
  ldi b, 0xF0
  cmp a, b
  jc eh3_indirect
eh3_none:
  jmp do_return
eh3_store:
  ldi a, 66
  ldi b, cmd_store
  ldi c, eh3_ret1
  jmp do_call
eh3_ret1:
  jmp do_return
eh3_recall:
  ldi a, 67
  ldi b, cmd_recall
  ldi c, eh3_ret2
  jmp do_call
eh3_ret2:
  jmp do_return
eh3_indirect:
  ldi a, 90
  ldi b, execute_indirect
  ldi c, eh3_ret3
  jmp do_call
eh3_ret3:
  jmp do_return
