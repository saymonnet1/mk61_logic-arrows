.bank 19
entry_finalize:
  ld a, status
  ldi b, ST_ENTRY_ACTIVE
  and a, b
  jz ef_done
  ; p = digits before point, or count if no point
  ld a, entry_count_point
  ldi b, ENTRY_COUNT_MASK
  and a, b
  ld c, entry_count_point
  ldi d, ENTRY_POINT_MASK
  and c, d
  ldi b, ENTRY_POINT_NONE
  cmp c, b
  jz ef_point_none
  shr c
  shr c
  shr c
  shr c
  mov a, c
  jmp ef_base
ef_point_none:
ef_base:
  dec a
  st a, data_value
  ; sign
  ld a, status
  ldi b, ST_ENTRY_NEG
  and a, b
  jz ef_sign_pos
  ldi a, 1
  jmp ef_sign_store
ef_sign_pos:
  clr a
ef_sign_store:
  st a, entry
  ; exponent = base +/- entry_exp
  ld a, data_value
  ld b, entry_exp
  ld c, status
  ldi d, ST_ENTRY_EXPNEG
  and c, d
  jz ef_exp_add
  sub a, b
  jmp ef_exp_store
ef_exp_add:
  add a, b
ef_exp_store:
  st a, entry+1
  ; pack prod digits into entry mantissa
  ld a, prod
  shl a
  shl a
  shl a
  shl a
  ld b, prod+1
  or a, b
  st a, entry+2
  ld a, prod+2
  shl a
  shl a
  shl a
  shl a
  ld b, prod+3
  or a, b
  st a, entry+3
  ld a, prod+4
  shl a
  shl a
  shl a
  shl a
  ld b, prod+5
  or a, b
  st a, entry+4
  ld a, prod+6
  shl a
  shl a
  shl a
  shl a
  ld b, prod+7
  or a, b
  st a, entry+5
  ; normalize via temp
  ldi a, entry
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ef_ret_copy1
  jmp do_call
ef_ret_copy1:
  ldi a, 10
  ldi b, normalize_temp
  ldi c, ef_ret_norm
  jmp do_call
ef_ret_norm:
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ef_ret_copy2
  jmp do_call
ef_ret_copy2:
  ld a, status
  ldi b, ST_FIN_CLEAR
  and a, b
  ldi b, ST_LIFT
  or a, b
  st a, status
ef_done:
  jmp do_return
