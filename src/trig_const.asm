.bank 168
t_load_entry:
  ld b, const_ptr
  ldi c, entry
  ldi d, 6
t_le_loop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz t_le_loop
  jmp do_return
t_load_temp:
  ld b, const_ptr
  ldi c, temp
  ldi d, 6
t_lt_loop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz t_lt_loop
  jmp do_return
t_pi db 0,0,0x31,0x41,0x59,0x26
t_halfpi db 0,0,0x15,0x70,0x79,0x63
t_180 db 0,2,0x18,0,0,0
t_200 db 0,2,0x20,0,0,0
t_half db 0,0xFF,0x50,0,0,0
t_90 db 0,1,0x90,0,0,0
t_100 db 0,2,0x10,0,0,0
t_one db 0,0,0x10,0,0,0
t_load_numx:
  ld b, const_ptr
  ldi c, numX
  ldi d, 6
t_ln_loop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz t_ln_loop
  jmp do_return
