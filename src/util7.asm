; ---- pointer helpers ----
.bank 7
copy6:
  ld a, ptr1
  ld b, ptr2
  ldi c, 6
cp_loop:
  ld d, a
  st d, b
  inc a
  inc b
  dec c
  jnz cp_loop
  jmp do_return
clear6:
  ld a, ptr1
  ldi b, 6
  clr c
cl_loop:
  st c, a
  inc a
  dec b
  jnz cl_loop
  jmp do_return
compare_mant:
  ldi a, 0
  st a, numY+5
  ldi a, 4
  st a, n_count
cm_loop:
  ld a, ptr1
  ld d, a
  ld a, ptr2
  ld a, a
  cmp d, a
  jz cm_equal
  jc cm_less
  ldi b, 1
  st b, numY+5
  jmp do_return
cm_less:
  ldi b, 0xFF
  st b, numY+5
  jmp do_return
cm_equal:
  ld a, ptr1
  inc a
  st a, ptr1
  ld a, ptr2
  inc a
  st a, ptr2
  ld a, n_count
  dec a
  st a, n_count
  jnz cm_loop
  jmp do_return

; ---- packed BCD shifts, ptr1 points at a mantissa byte ----
swap6:
  ld a, ptr1
  ld b, ptr2
  ldi c, 6
swap_loop:
  ld d, a
  st d, tmp
  ld d, b
  st d, a
  ld d, tmp
  st d, b
  inc a
  inc b
  dec c
  jnz swap_loop
  jmp do_return
