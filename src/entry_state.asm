.bank 96
save_entry_state:
  ld a, prod
  st a, ps0
  ld a, prod+1
  st a, ps1
  ld a, prod+2
  st a, ps2
  ld a, prod+3
  st a, ps3
  ld a, prod+4
  st a, ps4
  ld a, prod+5
  st a, ps5
  ld a, prod+6
  st a, ps6
  ld a, prod+7
  st a, ps7
  ld a, entry_exp
  st a, ps_exp
  ld a, entry_count_point
  st a, ps_cnt
  ld a, status
  ldi b, 0x7A
  and a, b
  st a, ps_st
  jmp do_return
restore_entry_state:
  ld a, ps0
  st a, prod
  ld a, ps1
  st a, prod+1
  ld a, ps2
  st a, prod+2
  ld a, ps3
  st a, prod+3
  ld a, ps4
  st a, prod+4
  ld a, ps5
  st a, prod+5
  ld a, ps6
  st a, prod+6
  ld a, ps7
  st a, prod+7
  ld a, ps_exp
  st a, entry_exp
  ld a, ps_cnt
  st a, entry_count_point
  ld a, status
  ldi b, 0x7A
  not b
  and a, b
  ld b, ps_st
  or a, b
  st a, status
  jmp do_return
ps0 db 0
ps1 db 0
ps2 db 0
ps3 db 0
ps4 db 0
ps5 db 0
ps6 db 0
ps7 db 0
ps_exp db 0
ps_cnt db 0
ps_st db 0
