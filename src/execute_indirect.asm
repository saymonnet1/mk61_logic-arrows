.bank 90
execute_indirect:
  ld a, data_value
  st a, ei_cmd
  ldi b, 0xF0
  and a, b
  ldi b, 0xB0
  cmp a, b
  jz ei_store
  ldi b, 0xD0
  cmp a, b
  jz ei_recall
  ldi b, 0x70
  cmp a, b
  jz ei_flow
  ldi b, 0x80
  cmp a, b
  jz ei_flow
  ldi b, 0x90
  cmp a, b
  jz ei_flow
  ldi b, 0xA0
  cmp a, b
  jz ei_flow
  ldi b, 0xC0
  cmp a, b
  jz ei_flow
  ldi b, 0xE0
  cmp a, b
  jz ei_flow
  jmp do_return
ei_store:
  ld a, ei_cmd
  st a, data_value
  ldi a, 89
  ldi b, indirect_store_cmd
  ldi c, ei_ret1
  jmp do_call
ei_ret1:
  jmp do_return
ei_recall:
  ld a, ei_cmd
  st a, data_value
  ldi a, 89
  ldi b, indirect_recall_cmd
  ldi c, ei_ret2
  jmp do_call
ei_ret2:
  jmp do_return
ei_flow:
  ld a, ei_cmd
  st a, data_value
  ldi a, 91
  ldi b, indirect_flow_interactive
  ldi c, ei_ret3
  jmp do_call
ei_ret3:
  jmp do_return
ei_cmd db 0
