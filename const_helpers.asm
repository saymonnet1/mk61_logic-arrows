.bank 123
load_one_entry:
  ldi b, cn_one
  ldi c, entry
  jmp cn_copy
load_one_temp:
  ldi b, cn_one
  ldi c, temp
  jmp cn_copy
load_two_entry:
  ldi b, cn_two
  ldi c, entry
  jmp cn_copy
load_two_temp:
  ldi b, cn_two
  ldi c, temp
  jmp cn_copy
load_ln10_entry:
  ldi b, cn_ln10
  ldi c, entry
  jmp cn_copy
load_ln10_temp:
  ldi b, cn_ln10
  ldi c, temp
  jmp cn_copy
load_const_entry:
  ld b, const_ptr
  ldi c, entry
  jmp cn_copy
load_const_temp:
  ld b, const_ptr
  ldi c, temp
  jmp cn_copy
cn_copy:
  ldi d, 6
cn_copy_loop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz cn_copy_loop
  jmp do_return
cn_one db 0,0,0x10,0,0,0
cn_two db 0,0,0x20,0,0,0
cn_ln10 db 0,0,0x23,0x02,0x58,0x51
cn_three db 0,0,0x30,0,0,0
cn_forty db 0,1,0x40,0,0,0
cn_sixty db 0,1,0x60,0,0,0
cn_hundred db 0,2,0x10,0,0,0
cn_ten db 0,1,0x10,0,0,0
cn_rnd db 0,0xFF,0x40,0x40,0x67,0x00
