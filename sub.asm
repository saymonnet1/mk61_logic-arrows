.bank 11
sub_mant:
  ldi a, entry+5
  st a, ar_ptrA
  ldi a, temp+5
  st a, ar_ptrB
  ldi a, prod+3
  st a, ar_ptrR
  clr a
  st a, ar_carry
sub_byte_loop:
  ld a, ar_ptrA
  ld d, a
  st d, ar_byteA
  ld a, ar_ptrB
  ld d, a
  st d, ar_byteB
  ldi a, 2
  st a, ar_inner
sub_digit_loop:
  ; A = digitA + 10
  ld a, ar_byteA
  ldi b, 0x0F
  and a, b
  ldi d, 10
  add a, d
  ; C = digitB
  ld c, ar_byteB
  and c, b
  sub a, c
  ; subtract borrow
  ld d, ar_carry
  sub a, d
  ; A is in 0..19
  clr b
  st b, ar_carry
  ldi d, 10
  cmp a, d
  jnc sub_no_borrow
  inc b
  st b, ar_carry
  jmp sub_after_borrow
sub_no_borrow:
  sub a, d
sub_after_borrow:
  ld b, ar_inner
  ldi d, 2
  cmp b, d
  jnz sub_high_pass
  st a, ar_low
  jmp sub_pass_done
sub_high_pass:
  shl a
  shl a
  shl a
  shl a
  mov c, a
  ld a, ar_low
  or a, c
  ld b, ar_ptrR
  st a, b
sub_pass_done:
  ld a, ar_byteA
  shr a
  shr a
  shr a
  shr a
  st a, ar_byteA
  ld a, ar_byteB
  shr a
  shr a
  shr a
  shr a
  st a, ar_byteB
  ld a, ar_inner
  dec a
  st a, ar_inner
  jnz sub_digit_loop
  ld a, ar_ptrA
  dec a
  st a, ar_ptrA
  ld a, ar_ptrB
  dec a
  st a, ar_ptrB
  ld a, ar_ptrR
  dec a
  st a, ar_ptrR
  ld a, ar_ptrA
  ldi b, entry+1
  cmp a, b
  jnz sub_byte_loop
  jmp do_return
