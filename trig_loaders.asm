.bank 179
load_halfpi_mode_numx:
  ld a, status2
  ldi b, 3
  and a, b
  jz lh_rad
  ldi b, 1
  cmp a, b
  jz lh_grad
  ldi a, t_90
  jmp lh_set
lh_grad:
  ldi a, t_100
  jmp lh_set
lh_rad:
  ldi a, t_halfpi
lh_set:
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_numx
  ldi c, lh_ret
  jmp do_call
lh_ret:
  jmp do_return
load_pi_mode_numx:
  ld a, status2
  ldi b, 3
  and a, b
  jz lp_rad
  ldi b, 1
  cmp a, b
  jz lp_grad
  ldi a, t_180
  jmp lp_set
lp_grad:
  ldi a, t_200
  jmp lp_set
lp_rad:
  ldi a, t_pi
lp_set:
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_numx
  ldi c, lp_ret
  jmp do_call
lp_ret:
  jmp do_return
