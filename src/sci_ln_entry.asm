.bank 138
ln_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, lne_ret1
  jmp do_call
lne_ret1:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz lne_error
  ld a, numX
  test a
  jnz lne_error
  ldi a, 130
  ldi b, sci_begin
  ldi c, lne_ret2
  jmp do_call
lne_ret2:
  ldi a, 136
  ldi b, ln_flow
  ldi c, lne_ret3
  jmp do_call
lne_ret3:
  ldi a, 130
  ldi b, sci_end
  ldi c, lne_ret4
  jmp do_call
lne_ret4:
  jmp do_return
lne_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return
.bank 139
lg_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, lge_ret1
  jmp do_call
lge_ret1:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz lge_error
  ld a, numX
  test a
  jnz lge_error
  ldi a, 130
  ldi b, sci_begin
  ldi c, lge_ret2
  jmp do_call
lge_ret2:
  ldi a, 136
  ldi b, ln_flow
  ldi c, lge_ret3
  jmp do_call
lge_ret3:
  ldi a, 123
  ldi b, load_ln10_temp
  ldi c, lge_ret4
  jmp do_call
lge_ret4:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, lge_ret5
  jmp do_call
lge_ret5:
  ldi a, 45
  ldi b, div_main
  ldi c, lge_ret6
  jmp do_call
lge_ret6:
  ldi a, 130
  ldi b, sci_end
  ldi c, lge_ret7
  jmp do_call
lge_ret7:
  jmp do_return
lge_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return
