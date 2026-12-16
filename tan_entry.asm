.bank 185
tan_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, tan_ret1
  jmp do_call
tan_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, tan_ret2
  jmp do_call
tan_ret2:
  ldi a, 170
  ldi b, to_rad
  ldi c, tan_ret3
  jmp do_call
tan_ret3:
  ldi a, 182
  ldi b, trig_reduce
  ldi c, tan_ret4
  jmp do_call
tan_ret4:
  ; r==0 -> tan=0
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz tan_zero
  ld a, const_ptr
  ldi b, 4
  and a, b
  jnz tan_error
  ldi a, 0x20
  st a, spare
  ldi a, 124
  ldi b, gl_eval
  ldi c, tan_ret5
  jmp do_call
tan_ret5:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, tan_ret6
  jmp do_call
tan_ret6:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, tan_ret7
  jmp do_call
tan_ret7:
  ldi a, 45
  ldi b, div_main
  ldi c, tan_ret8
  jmp do_call
tan_ret8:
  jmp tan_end
tan_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp tan_end
tan_zero:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
tan_end:
  ldi a, 130
  ldi b, sci_end
  ldi c, tan_ret9
  jmp do_call
tan_ret9:
  jmp do_return
